#!/usr/bin/env Rscript

core <- c("lme4", "lmerTest", "emmeans", "DHARMa", "ggplot2")
extended <- c(
  "multcomp", "glmmTMB", "SpATS", "metan", "soiltestcorr",
  "nlraa", "piecewiseSEM", "metafor", "targets", "tidyverse"
)

installed <- rownames(installed.packages())
cat("R version:", R.version.string, "\n")
cat("Platform:", R.version$platform, "\n")
cat("R library paths:\n")
cat(paste0("  ", .libPaths()), sep = "\n")
cat("\nCore analysis packages:\n")
for (pkg in core) {
  cat(sprintf("  %-14s %s\n", pkg, ifelse(pkg %in% installed, "OK", "MISSING")))
}
cat("\nExtended analysis packages:\n")
for (pkg in extended) {
  cat(sprintf("  %-14s %s\n", pkg, ifelse(pkg %in% installed, "OK", "MISSING")))
}

quarto <- Sys.which("quarto")
cat("\nQuarto executable:", ifelse(nzchar(quarto), quarto, "NOT FOUND"), "\n")

missing <- c(core, extended)[!c(core, extended) %in% installed]
if (length(missing) > 0L) {
  cat("\nInstall the missing CRAN packages with:\n")
  cat(
    "install.packages(c(",
    paste(sprintf('"%s"', missing), collapse = ", "),
    "))\n",
    sep = ""
  )
}
