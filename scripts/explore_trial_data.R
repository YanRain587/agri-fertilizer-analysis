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
response <- args[["response"]]
treatment <- args[["treatment"]]
block <- args[["block"]]
output_dir <- args[["output-dir"]]
if (is.null(input) || is.null(response) || is.null(treatment) || is.null(output_dir)) {
  stop("Usage: explore_trial_data.R --input FILE --response NAME --treatment NAME [--block NAME] --output-dir DIR",
       call. = FALSE)
}
if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("The explore_trial_data.R script requires ggplot2.", call. = FALSE)
}
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

d <- read.csv(
  input, check.names = FALSE, stringsAsFactors = FALSE,
  na.strings = c("", "NA", "N/A", "na", "null", "NULL", "-")
)
needed <- c(response, treatment, if (!is.null(block)) block)
missing_cols <- setdiff(needed, names(d))
if (length(missing_cols)) {
  stop("Columns not found: ", paste(missing_cols, collapse = ", "), call. = FALSE)
}

d$.response <- suppressWarnings(as.numeric(as.character(d[[response]])))
d$.treatment <- factor(as.character(d[[treatment]]))
if (!is.null(block)) d$.block <- factor(as.character(d[[block]]))

dat <- d[!is.na(d$.response) & !is.na(d$.treatment), , drop = FALSE]
if (!nrow(dat)) stop("No complete response/treatment observations.", call. = FALSE)

overall_means <- tapply(dat$.response, dat$.treatment, mean, na.rm = TRUE)
lev <- names(sort(overall_means))
dat$.treatment <- factor(dat$.treatment, levels = lev)

summarise_group <- function(x, g) {
  sp <- split(x, g, drop = TRUE)
  do.call(rbind, lapply(names(sp), function(nm) {
    v <- sp[[nm]]
    n <- length(v)
    m <- mean(v)
    s <- if (n > 1L) sd(v) else NA_real_
    se <- if (n > 1L) s / sqrt(n) else NA_real_
    half <- if (n > 1L) qt(0.975, df = n - 1L) * se else NA_real_
    data.frame(
      treatment = nm, n = n, mean = m, sd = s, se = se,
      lower_95 = m - half, upper_95 = m + half,
      stringsAsFactors = FALSE
    )
  }))
}

stats <- summarise_group(dat$.response, dat$.treatment)
stats$.treatment <- factor(stats$treatment, levels = lev)
write.csv(
  stats, file.path(output_dir, "descriptive_summary.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

theme_use <- ggplot2::theme_minimal(base_size = 11)

p1 <- ggplot2::ggplot(
  dat, ggplot2::aes(x = .treatment, y = .response)
) +
  ggplot2::geom_jitter(
    width = 0.12, height = 0, alpha = 0.55, size = 2,
    ggplot2::aes(color = .treatment)
  ) +
  ggplot2::geom_errorbar(
    data = stats,
    ggplot2::aes(x = .treatment, ymin = lower_95, ymax = upper_95),
    inherit.aes = FALSE, width = 0.16, linewidth = 0.5
  ) +
  ggplot2::geom_point(
    data = stats,
    ggplot2::aes(x = .treatment, y = mean),
    inherit.aes = FALSE, size = 2.8, shape = 18
  ) +
  ggplot2::labs(
    x = treatment, y = response,
    title = paste("Observed", response, "by", treatment),
    subtitle = "Points are experimental units; symbol and error bar show mean and 95% t interval"
  ) +
  theme_use +
  ggplot2::theme(legend.position = "none",
                 axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))
ggplot2::ggsave(
  file.path(output_dir, "treatment_effects_raw.png"),
  p1, width = 9, height = 5.5, dpi = 300
)

p2 <- ggplot2::ggplot(
  dat, ggplot2::aes(x = .treatment, y = .response)
) +
  ggplot2::geom_boxplot(outlier.shape = NA, alpha = 0.15) +
  ggplot2::geom_jitter(width = 0.12, height = 0, alpha = 0.55, size = 2) +
  ggplot2::labs(
    x = treatment, y = response,
    title = paste("Distribution of", response, "by", treatment)
  ) +
  theme_use +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))
ggplot2::ggsave(
  file.path(output_dir, "response_distribution.png"),
  p2, width = 9, height = 5.5, dpi = 300
)

if (!is.null(block) && !all(is.na(dat$.block))) {
  p3 <- ggplot2::ggplot(
    dat, ggplot2::aes(x = .treatment, y = .response, color = .block)
  ) +
    ggplot2::geom_point(
      position = ggplot2::position_jitter(width = 0.12, height = 0),
      alpha = 0.65, size = 2
    ) +
    ggplot2::facet_wrap(~ .block) +
    ggplot2::labs(
      x = treatment, y = response,
      title = paste("Treatment profile by", block)
    ) +
    theme_use +
    ggplot2::theme(legend.position = "none",
                   axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))
  ggplot2::ggsave(
    file.path(output_dir, "block_treatment_profile.png"),
    p3, width = 10, height = 6.5, dpi = 300
  )
}

missing_note <- data.frame(
  response_total = nrow(d),
  complete_response = nrow(dat),
  missing_or_invalid_response = nrow(d) - nrow(dat),
  treatment_levels = length(levels(dat$.treatment))
)
write.csv(
  missing_note, file.path(output_dir, "eda_scope.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)
message("Exploratory analysis complete: ", output_dir)
