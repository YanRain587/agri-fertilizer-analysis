#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
extended <- "--extended" %in% args
dry_run <- "--dry-run" %in% args

core <- c("lme4", "lmerTest", "emmeans", "DHARMa", "ggplot2")
extra <- c(
  "multcomp", "glmmTMB", "SpATS", "metan", "soiltestcorr",
  "nlraa", "piecewiseSEM", "metafor", "targets", "tidyverse"
)
packages <- if (extended) c(core, extra) else core
installed <- rownames(installed.packages())
missing <- packages[!packages %in% installed]

cat("Requested package set:", ifelse(extended, "extended", "core"), "\n")
cat("Already installed:", paste(intersect(packages, installed), collapse = ", "), "\n")
cat("Missing:", paste(missing, collapse = ", "), "\n")

if (!length(missing)) {
  cat("Nothing to install.\n")
  quit(status = 0L)
}

repos <- getOption("repos")
if (!nzchar(repos[["CRAN"]]) || identical(repos[["CRAN"]], "@CRAN@")) {
  repos <- c(CRAN = "https://cloud.r-project.org")
}

cmd <- paste0(
  "install.packages(c(",
  paste(sprintf('"%s"', missing), collapse = ", "),
  "), repos = c(CRAN = '",
  repos[["CRAN"]],
  "'))"
)

if (dry_run) {
  cat("\nDry run only. Run in R:\n", cmd, "\n", sep = "")
  quit(status = 0L)
}

install.packages(missing, repos = repos)
still_missing <- missing[!missing %in% rownames(installed.packages())]
if (length(still_missing)) {
  stop(
    "Installation did not complete for: ",
    paste(still_missing, collapse = ", "),
    call. = FALSE
  )
}
cat("Installation complete.\n")
