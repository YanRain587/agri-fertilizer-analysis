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
formula_text <- args[["formula"]]
emmeans_specs <- args[["emmeans"]]
output_dir <- args[["output-dir"]]
anova_type <- as.integer(ifelse(is.null(args[["anova-type"]]), "1", args[["anova-type"]]))
contrast_method <- ifelse(
  is.null(args[["contrast"]]), "pairwise", args[["contrast"]]
)
adjust <- ifelse(is.null(args[["adjust"]]), "tukey", args[["adjust"]])
emmeans_type <- ifelse(
  is.null(args[["emmeans-type"]]), "response", args[["emmeans-type"]]
)

if (is.null(input) || is.null(formula_text) || is.null(output_dir)) {
  stop("Usage: model_treatment_effects.R --input FILE --formula FORMULA [--emmeans FORMULA] --output-dir DIR",
       call. = FALSE)
}
required <- c("lme4", "lmerTest", "emmeans", "DHARMa")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Missing packages: ", paste(missing, collapse = ", "), call. = FALSE)
}
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

d <- read.csv(
  input, check.names = FALSE, stringsAsFactors = FALSE,
  na.strings = c("", "NA", "N/A", "na", "null", "NULL", "-")
)
form <- as.formula(formula_text)
vars <- all.vars(form)
missing_cols <- setdiff(vars, names(d))
if (length(missing_cols)) {
  stop("Formula columns not found: ", paste(missing_cols, collapse = ", "),
       call. = FALSE)
}
complete <- complete.cases(d[, vars, drop = FALSE])
d_model <- d[complete, , drop = FALSE]
if (!nrow(d_model)) stop("No complete model rows.", call. = FALSE)

model <- lmerTest::lmer(form, data = d_model, REML = TRUE)
capture.output(
  suppressWarnings(summary(model, ddf = "Kenward-Roger")),
  file = file.path(output_dir, "model_summary.txt")
)

anova_obj <- suppressWarnings(
  anova(model, ddf = "Kenward-Roger", type = anova_type)
)
anova_df <- as.data.frame(anova_obj)
anova_df <- cbind(term = rownames(anova_df), anova_df)
rownames(anova_df) <- NULL
write.csv(
  anova_df, file.path(output_dir, "anova.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

if (!is.null(emmeans_specs)) {
  specs <- as.formula(emmeans_specs)
  emm <- emmeans::emmeans(model, specs = specs)
  emm_summary <- summary(emm, adjust = adjust, type = emmeans_type)
  write.csv(
    as.data.frame(emm_summary), file.path(output_dir, "emmeans.csv"),
    row.names = FALSE, fileEncoding = "UTF-8"
  )
  con <- emmeans::contrast(emm, method = contrast_method)
  con_summary <- summary(con, adjust = adjust, type = emmeans_type)
  write.csv(
    as.data.frame(con_summary), file.path(output_dir, "contrasts.csv"),
    row.names = FALSE, fileEncoding = "UTF-8"
  )
}

diag_lines <- c(
  "# Model Diagnostics",
  "",
  paste0("- Formula: `", formula_text, "`"),
  paste0("- Input rows: ", nrow(d)),
  paste0("- Complete model rows: ", nrow(d_model)),
  paste0("- Rows omitted for missing formula variables: ", nrow(d) - nrow(d_model)),
  paste0("- Random seed for DHARMa: ", 123L)
)
set.seed(123L)
diag_result <- tryCatch({
  res <- DHARMa::simulateResiduals(fittedModel = model, plot = FALSE, seed = 123L)
  grDevices::png(
    file.path(output_dir, "diagnostics.png"),
    width = 1200, height = 1100, res = 150
  )
  try(plot(res), silent = TRUE)
  grDevices::dev.off()
  c(
    capture.output(print(DHARMa::testDispersion(res))),
    "",
    capture.output(print(DHARMa::testUniformity(res))),
    "",
    capture.output(print(DHARMa::testOutliers(res)))
  )
}, error = function(e) {
  paste("DHARMa diagnostic failed:", conditionMessage(e))
})
writeLines(c(diag_lines, "", diag_result),
           file.path(output_dir, "diagnostics.txt"), useBytes = TRUE)

saveRDS(model, file.path(output_dir, "model.rds"))
capture.output(sessionInfo(), file = file.path(output_dir, "sessionInfo.txt"))
message("Treatment-effect model complete: ", output_dir)
