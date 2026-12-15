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
stv_name <- args[["stv"]]
ry_name <- args[["ry"]]
method <- ifelse(is.null(args[["method"]]), "quadratic", args[["method"]])
bootstrap_n <- as.integer(ifelse(is.null(args[["bootstrap"]]), "0", args[["bootstrap"]]))
output_dir <- args[["output-dir"]]

if (is.null(input) || is.null(stv_name) || is.null(ry_name) || is.null(output_dir)) {
  stop("Usage: fit_soil_test_calibration.R --input FILE --stv NAME --ry NAME [--method linear|quadratic] --output-dir DIR",
       call. = FALSE)
}
if (!method %in% c("linear", "quadratic")) {
  stop("method must be 'linear' or 'quadratic'.", call. = FALSE)
}
required <- c("soiltestcorr", "ggplot2")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Missing packages: ", paste(missing, collapse = ", "), call. = FALSE)
}
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

d0 <- read.csv(
  input, check.names = FALSE, stringsAsFactors = FALSE,
  na.strings = c("", "NA", "N/A", "na", "null", "NULL", "-")
)
if (!all(c(stv_name, ry_name) %in% names(d0))) {
  stop("Requested STV/RY columns were not found.", call. = FALSE)
}
d <- data.frame(
  STV = suppressWarnings(as.numeric(as.character(d0[[stv_name]]))),
  RY = suppressWarnings(as.numeric(as.character(d0[[ry_name]])))
)
d <- d[complete.cases(d), , drop = FALSE]
if (nrow(d) < 6L) stop("At least 6 complete observations are required.", call. = FALSE)

fit_fun <- if (method == "linear") {
  soiltestcorr::linear_plateau
} else {
  soiltestcorr::quadratic_plateau
}
boot_fun <- if (method == "linear") {
  soiltestcorr::boot_linear_plateau
} else {
  soiltestcorr::boot_quadratic_plateau
}

fit_result <- fit_fun(d, STV, RY, plot = FALSE, tidy = TRUE, resid = FALSE)
write.csv(
  as.data.frame(fit_result),
  file.path(output_dir, "calibration_estimates.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)
capture.output(print(fit_result),
               file = file.path(output_dir, "calibration_output.txt"))

plot_result <- fit_fun(d, STV, RY, plot = TRUE, tidy = FALSE, resid = TRUE)
if (inherits(plot_result, "ggplot")) {
  ggplot2::ggsave(
    file.path(output_dir, "soil_test_calibration.png"),
    plot_result, width = 8.5, height = 5.5, dpi = 300
  )
}

report <- c(
  "# Soil Test Calibration",
  "",
  paste0("- Method: ", method, " plateau"),
  paste0("- STV column: ", stv_name),
  paste0("- Relative-yield column: ", ry_name),
  paste0("- Complete observations: ", nrow(d)),
  "- soiltestcorr official guidance recommends bootstrap confidence intervals for the critical soil test value."
)

if (bootstrap_n > 0L) {
  set.seed(123L)
  bt <- tryCatch(
    boot_fun(d, STV, RY, n = bootstrap_n),
    error = function(e) e
  )
  if (inherits(bt, "error")) {
    report <- c(report, paste("Bootstrap failed:", conditionMessage(bt)))
  } else {
    write.csv(
      as.data.frame(bt),
      file.path(output_dir, "bootstrap_replicates.csv"),
      row.names = FALSE, fileEncoding = "UTF-8"
    )
    if ("CSTV" %in% names(bt)) {
      qs <- quantile(bt$CSTV, probs = c(0.025, 0.5, 0.975), na.rm = TRUE)
      report <- c(
        report, "",
        paste0("- Bootstrap replicates: ", bootstrap_n),
        paste0("- CSTV median: ", signif(qs[[2]], 6)),
        paste0("- CSTV 95% percentile interval: ",
               signif(qs[[1]], 6), " to ", signif(qs[[3]], 6))
      )
    }
  }
}
writeLines(report, file.path(output_dir, "calibration_report.md"), useBytes = TRUE)
saveRDS(fit_result, file.path(output_dir, "calibration_model.rds"))
capture.output(sessionInfo(), file = file.path(output_dir, "sessionInfo.txt"))
message("Soil-test calibration complete: ", output_dir)
