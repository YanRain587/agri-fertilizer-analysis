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

read_input <- function(path) {
  if (!file.exists(path)) stop("Input file does not exist: ", path, call. = FALSE)
  ext <- tolower(tools::file_ext(path))
  if (ext %in% c("csv", "txt")) {
    return(read.csv(
      path, check.names = FALSE, stringsAsFactors = FALSE,
      na.strings = c("", "NA", "N/A", "na", "null", "NULL", "-")
    ))
  }
  if (ext %in% c("tsv", "tab")) {
    return(read.delim(
      path, check.names = FALSE, stringsAsFactors = FALSE,
      na.strings = c("", "NA", "N/A", "na", "null", "NULL", "-")
    ))
  }
  if (ext %in% c("xlsx", "xls")) {
    if (!requireNamespace("readxl", quietly = TRUE)) {
      stop("Reading Excel requires the readxl package.", call. = FALSE)
    }
    return(as.data.frame(readxl::read_excel(path), check.names = FALSE))
  }
  stop("Unsupported input extension: ", ext, call. = FALSE)
}

normalize_name <- function(x) {
  x <- tolower(trimws(x))
  gsub("[[:space:]_/\\\\.-]+", "", x)
}

describe_column <- function(x) {
  vals <- x[!is.na(x)]
  data.frame(
    n = length(x),
    n_missing = sum(is.na(x)),
    pct_missing = round(100 * mean(is.na(x)), 2),
    n_unique = length(unique(vals)),
    class = paste(class(x), collapse = "/"),
    stringsAsFactors = FALSE
  )
}

numeric_like <- function(x) {
  vals <- x[!is.na(x)]
  if (length(vals) == 0L || is.numeric(x)) return(TRUE)
  parsed <- suppressWarnings(as.numeric(as.character(vals)))
  mean(!is.na(parsed)) >= 0.95
}

args <- parse_args(commandArgs(trailingOnly = TRUE))
input <- args[["input"]]
output_dir <- args[["output-dir"]]
if (is.null(input) || is.null(output_dir)) {
  stop("Usage: audit_trial_data.R --input FILE --output-dir DIR", call. = FALSE)
}
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

d <- read_input(input)
names_original <- names(d)
names_normalized <- vapply(names_original, normalize_name, character(1))

columns <- cbind(
  column = names_original,
  do.call(rbind, lapply(d, describe_column))
)
write.csv(
  columns, file.path(output_dir, "columns.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

missingness <- data.frame(
  column = names_original,
  n_missing = vapply(d, function(x) sum(is.na(x)), integer(1)),
  pct_missing = round(
    100 * vapply(d, function(x) mean(is.na(x)), numeric(1)), 2
  ),
  stringsAsFactors = FALSE
)
missingness <- missingness[order(-missingness$pct_missing), ]
write.csv(
  missingness, file.path(output_dir, "missingness.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

numeric_rows <- list()
outlier_rows <- list()
for (nm in names_original) {
  x <- d[[nm]]
  if (numeric_like(x)) {
    y <- suppressWarnings(as.numeric(as.character(x)))
    vals <- y[!is.na(y)]
    if (length(vals) == 0L) next
    qs <- quantile(vals, c(0.25, 0.75), na.rm = TRUE, names = FALSE)
    iqr <- qs[[2]] - qs[[1]]
    low <- qs[[1]] - 1.5 * iqr
    high <- qs[[2]] + 1.5 * iqr
    numeric_rows[[nm]] <- data.frame(
      column = nm,
      n = length(vals),
      min = min(vals),
      q1 = qs[[1]],
      median = median(vals),
      mean = mean(vals),
      q3 = qs[[2]],
      max = max(vals),
      sd = if (length(vals) > 1L) sd(vals) else NA_real_,
      cv_pct = if (length(vals) > 1L && mean(vals) != 0) {
        100 * sd(vals) / abs(mean(vals))
      } else {
        NA_real_
      },
      iqr_low = low,
      iqr_high = high,
      n_iqr_outliers = sum(vals < low | vals > high),
      stringsAsFactors = FALSE
    )
    if (any(y < low | y > high, na.rm = TRUE)) {
      idx <- which(y < low | y > high)
      outlier_rows[[nm]] <- data.frame(
        row = idx, column = nm, value = y[idx],
        iqr_low = low, iqr_high = high, stringsAsFactors = FALSE
      )
    }
  }
}
numeric_summary <- if (length(numeric_rows)) {
  do.call(rbind, numeric_rows)
} else {
  data.frame()
}
write.csv(
  numeric_summary, file.path(output_dir, "numeric_summary.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

outliers <- if (length(outlier_rows)) {
  do.call(rbind, outlier_rows)
} else {
  data.frame(row = integer(), column = character(), value = numeric())
}
rownames(outliers) <- NULL
write.csv(
  outliers, file.path(output_dir, "potential_outliers.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

alias_groups <- list(
  trial_id = c("trialid", "trial", "试验编号", "试验号"),
  plot_id = c("plotid", "plot", "小区号", "小区编号"),
  block = c("block", "区组", "区组号"),
  rep = c("rep", "replicate", "repeat", "重复", "重复号"),
  treatment = c("treatment", "trt", "处理", "施肥处理"),
  fertilizer_type = c("fertilizertype", "fertiliser", "肥料类型", "肥料种类", "产品"),
  N_fertilizer = c("nfertilizer", "nirrigation", "nrate", "施氮量", "氮肥用量"),
  P_fertilizer = c("pfertilizer", "prate", "施磷量", "磷肥用量"),
  K_fertilizer = c("kfertilizer", "krate", "施钾量", "钾肥用量"),
  yield = c("yield", "grainyield", "seedyield", "产量", "籽粒产量", "油菜籽产量"),
  year = c("year", "年份"),
  season = c("season", "季别", "季次"),
  crop = c("crop", "species", "作物"),
  variety = c("variety", "cultivar", "genotype", "品种")
)
potential_map <- list()
for (target in names(alias_groups)) {
  aliases <- alias_groups[[target]]
  hit <- which(names_normalized %in% vapply(aliases, normalize_name, character(1)))
  if (length(hit) > 0L) {
    for (j in hit) {
      potential_map[[length(potential_map) + 1L]] <- data.frame(
        source = names_original[[j]],
        target = target,
        confidence = ifelse(
          normalize_name(names_original[[j]]) == normalize_name(target),
          "high", "candidate"
        ),
        stringsAsFactors = FALSE
      )
    }
  }
}
potential_map <- if (length(potential_map)) {
  do.call(rbind, potential_map)
} else {
  data.frame(source = character(), target = character(), confidence = character())
}
write.csv(
  potential_map, file.path(output_dir, "potential_column_map.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

duplicate_rows <- sum(duplicated(d))
report <- c(
  "# Fertilizer Trial Data Audit",
  "",
  paste0("- Input: `", normalizePath(input, winslash = "/", mustWork = FALSE), "`"),
  paste0("- Audit time: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  paste0("- Rows: ", nrow(d)),
  paste0("- Columns: ", ncol(d)),
  paste0("- Exact duplicate rows: ", duplicate_rows),
  paste0("- Columns with at least one missing value: ", sum(missingness$n_missing > 0L)),
  paste0("- Columns with >20% missing: ", sum(missingness$pct_missing > 20)),
  "",
  "## Candidate column mapping",
  "",
  if (nrow(potential_map)) {
    paste0("- `", potential_map$source, "` -> `", potential_map$target, "` (",
           potential_map$confidence, ")")
  } else {
    "- No obvious candidates found."
  },
  "",
  "## Highest missingness",
  "",
  if (any(missingness$n_missing > 0L)) {
    paste0("- `", head(missingness$column, 10), "`: ",
           head(missingness$pct_missing, 10), "%")
  } else {
    "- No missing values detected."
  },
  "",
  "## Required follow-up",
  "",
  "- Confirm crop, treatment meanings, experimental design, block/split-plot strata, yield units and moisture basis.",
  "- Confirm that candidate mappings are correct before cleaning.",
  "- Investigate, but do not automatically delete, IQR-flagged observations.",
  "- Confirm whether repeated rows represent true subsamples or accidental duplicates."
)
writeLines(report, file.path(output_dir, "audit_report.md"), useBytes = TRUE)

message("Audit complete: ", output_dir)
