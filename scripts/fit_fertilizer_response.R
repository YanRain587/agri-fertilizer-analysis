#!/usr/bin/env Rscript

parse_args <- function(args) {
  out <- list()
  i <- 1L
  while (i <= length(args)) {
    if (startsWith(args[[i]], "--")) {
      key <- sub("^--", "", args[[i]])
      if (i == length(args) || startsWith(args[[i + 1L]], "--")) {
        out[[key]] <- "true"
        i <- i + 1L
      } else {
        out[[key]] <- args[[i + 1L]]
        i <- i + 2L
      }
    } else {
      stop("Unexpected argument: ", args[[i]], call. = FALSE)
    }
  }
  out
}

args <- parse_args(commandArgs(trailingOnly = TRUE))
input <- args[["input"]]
x_name <- args[["x"]]
y_name <- args[["y"]]
output_dir <- args[["output-dir"]]
bootstrap_n <- as.integer(ifelse(is.null(args[["bootstrap"]]), "0", args[["bootstrap"]]))

if (is.null(input) || is.null(x_name) || is.null(y_name) || is.null(output_dir)) {
  stop("Usage: fit_fertilizer_response.R --input FILE --x NAME --y NAME --output-dir DIR",
       call. = FALSE)
}
required <- c("nlraa", "ggplot2")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Missing packages: ", paste(missing, collapse = ", "), call. = FALSE)
}
suppressPackageStartupMessages(library(nlraa))
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

d0 <- read.csv(
  input, check.names = FALSE, stringsAsFactors = FALSE,
  na.strings = c("", "NA", "N/A", "na", "null", "NULL", "-")
)
if (!all(c(x_name, y_name) %in% names(d0))) {
  stop("Requested x/y columns were not found.", call. = FALSE)
}
d <- data.frame(
  x_value = suppressWarnings(as.numeric(as.character(d0[[x_name]]))),
  y_value = suppressWarnings(as.numeric(as.character(d0[[y_name]])))
)
d <- d[complete.cases(d), , drop = FALSE]
if (nrow(d) < 6L || length(unique(d$x_value)) < 4L) {
  stop("At least 6 complete observations and 4 unique x values are required for plateau fitting.",
       call. = FALSE)
}

fit_lp <- tryCatch(
  nls(y_value ~ SSlinp(x_value, a, b, xs), data = d),
  error = function(e) e
)
fit_qp <- tryCatch(
  nls(y_value ~ SSquadp3(x_value, a, b, c), data = d),
  error = function(e) e
)

ok <- list(
  linear_plateau = !inherits(fit_lp, "error"),
  quadratic_plateau = !inherits(fit_qp, "error")
)
if (!any(unlist(ok))) {
  writeLines(c(
    "# Fertilizer Response Fit",
    "",
    "Neither plateau model converged.",
    paste("Linear-plateau:", conditionMessage(fit_lp)),
    paste("Quadratic-plateau:", conditionMessage(fit_qp))
  ), file.path(output_dir, "response_fit_report.md"), useBytes = TRUE)
  stop("Neither plateau model converged.", call. = FALSE)
}

models <- list()
if (ok$linear_plateau) models$linear_plateau <- fit_lp
if (ok$quadratic_plateau) models$quadratic_plateau <- fit_qp

ic <- do.call(nlraa::IC_tab, c(models, list(criteria = "AICc", sort = TRUE)))
write.csv(
  ic, file.path(output_dir, "information_criteria.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

param_rows <- list()
for (nm in names(models)) {
  fit <- models[[nm]]
  co <- coef(fit)
  ci <- tryCatch(confint(fit), error = function(e) NULL)
  if (!is.null(ci)) {
    for (p in rownames(ci)) {
      param_rows[[length(param_rows) + 1L]] <- data.frame(
        model = nm, parameter = p, estimate = co[[p]],
        lower_95 = ci[p, 1], upper_95 = ci[p, 2],
        stringsAsFactors = FALSE
      )
    }
  }
}
if (length(param_rows)) {
  write.csv(
    do.call(rbind, param_rows),
    file.path(output_dir, "parameter_estimates.csv"),
    row.names = FALSE, fileEncoding = "UTF-8"
  )
}

x_grid <- seq(min(d$x_value), max(d$x_value), length.out = 250L)
curve_rows <- lapply(names(models), function(nm) {
  data.frame(
    model = nm,
    x_value = x_grid,
    fitted = as.numeric(predict(models[[nm]], newdata = data.frame(x_value = x_grid)))
  )
})
curves <- do.call(rbind, curve_rows)
write.csv(
  curves, file.path(output_dir, "fitted_curves.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

p <- ggplot2::ggplot() +
  ggplot2::geom_point(
    data = d, ggplot2::aes(x_value, y_value),
    alpha = 0.65, size = 2
  ) +
  ggplot2::geom_line(
    data = curves,
    ggplot2::aes(x_value, fitted, color = model),
    linewidth = 0.8
  ) +
  ggplot2::labs(
    x = x_name, y = y_name,
    title = "Fertilizer-rate response models",
    subtitle = "Curves are shown only within the observed x range"
  ) +
  ggplot2::theme_minimal(base_size = 11)
ggplot2::ggsave(
  file.path(output_dir, "fertilizer_response.png"),
  p, width = 8.5, height = 5.5, dpi = 300
)

report <- c(
  "# Fertilizer Rate Response",
  "",
  paste0("- Observations used: ", nrow(d)),
  paste0("- Unique x values: ", length(unique(d$x_value))),
  paste0("- Tested x range: ", min(d$x_value), " to ", max(d$x_value)),
  paste0("- Converged linear-plateau: ", ok$linear_plateau),
  paste0("- Converged quadratic-plateau: ", ok$quadratic_plateau),
  "- Candidate models were compared using nlraa::IC_tab(). Model selection must also consider convergence, residuals, range coverage, and biological plausibility.",
  "- Do not infer an optimum outside the tested range."
)

if (bootstrap_n > 0L) {
  boot_text <- list()
  for (nm in names(models)) {
    bt <- tryCatch(
      nlraa::boot_nls(models[[nm]], R = bootstrap_n),
      error = function(e) e
    )
    if (inherits(bt, "error")) {
      boot_text[[nm]] <- paste(nm, "bootstrap failed:", conditionMessage(bt))
    } else {
      saveRDS(bt, file.path(output_dir, paste0(nm, "_bootstrap.rds")))
      ci <- tryCatch(confint(bt, type = "perc"), error = function(e) e)
      if (inherits(ci, "error")) {
        boot_text[[nm]] <- paste(nm, "bootstrap ran but percentile CI failed:",
                                  conditionMessage(ci))
      } else {
        boot_text[[nm]] <- c(
          paste0(nm, " percentile bootstrap intervals (R=", bootstrap_n, "):"),
          capture.output(print(ci))
        )
      }
    }
  }
  report <- c(report, "", "## Bootstrap", "", unlist(boot_text))
}
writeLines(report, file.path(output_dir, "response_fit_report.md"), useBytes = TRUE)
saveRDS(models, file.path(output_dir, "response_models.rds"))
capture.output(sessionInfo(), file = file.path(output_dir, "sessionInfo.txt"))
message("Response-curve analysis complete: ", output_dir)
