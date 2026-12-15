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

read_table <- function(path) {
  if (!file.exists(path)) stop("File does not exist: ", path, call. = FALSE)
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
      stop("Reading Excel requires readxl.", call. = FALSE)
    }
    return(as.data.frame(readxl::read_excel(path), check.names = FALSE))
  }
  stop("Unsupported extension: ", ext, call. = FALSE)
}

normalize_name <- function(x) {
  gsub("[[:space:]_/\\\\.-]+", "", tolower(trimws(x)))
}

args <- parse_args(commandArgs(trailingOnly = TRUE))
input <- args[["input"]]
mapping_file <- args[["mapping"]]
output_dir <- args[["output-dir"]]
if (is.null(input) || is.null(output_dir)) {
  stop("Usage: prepare_trial_data.R --input FILE [--mapping FILE] --output-dir DIR",
       call. = FALSE)
}
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

d <- read_table(input)

if (!is.null(mapping_file)) {
  mapping <- read_table(mapping_file)
} else {
  aliases <- list(
    trial_id = c("trial_id", "trial", "试验编号", "试验号"),
    plot_id = c("plot_id", "plot", "小区号", "小区编号"),
    block = c("block", "区组", "区组号"),
    rep = c("rep", "replicate", "重复", "重复号"),
    treatment = c("treatment", "trt", "处理", "施肥处理"),
    fertilizer_type = c("fertilizer_type", "fertiliser", "肥料类型", "肥料种类", "产品"),
    N_fertilizer = c("N_fertilizer", "nrate", "施氮量", "氮肥用量"),
    P_fertilizer = c("P_fertilizer", "施磷量", "磷肥用量"),
    K_fertilizer = c("K_fertilizer", "施钾量", "钾肥用量"),
    yield = c("yield", "grain_yield", "seed_yield", "产量", "籽粒产量", "油菜籽产量"),
    year = c("year", "年份"),
    season = c("season", "季别", "季次"),
    crop = c("crop", "species", "作物"),
    variety = c("variety", "cultivar", "品种")
  )
  norm_names <- vapply(names(d), normalize_name, character(1))
  rows <- list()
  used <- character()
  for (target in names(aliases)) {
    hit <- which(norm_names %in% vapply(aliases[[target]], normalize_name, character(1)))
    hit <- hit[!names(d)[hit] %in% used]
    if (length(hit)) {
      src <- names(d)[hit[[1]]]
      used <- c(used, src)
      rows[[length(rows) + 1L]] <- data.frame(
        source = src, target = target, scale = 1, offset = 0,
        unit = "", required = target %in% c("treatment", "yield"),
        stringsAsFactors = FALSE
      )
    }
  }
  mapping <- if (length(rows)) do.call(rbind, rows) else data.frame(
    source = character(), target = character(), scale = numeric(),
    offset = numeric(), unit = character(), required = logical()
  )
}

required_map_cols <- c("source", "target", "scale", "offset", "unit", "required")
missing_map_cols <- setdiff(required_map_cols, names(mapping))
if (length(missing_map_cols)) {
  stop("Mapping file is missing columns: ", paste(missing_map_cols, collapse = ", "),
       call. = FALSE)
}

if (anyDuplicated(mapping$target)) {
  stop("Mapping contains duplicate target names.", call. = FALSE)
}

numeric_targets <- c(
  "latitude", "longitude",
  "year", "N_fertilizer", "P_fertilizer", "K_fertilizer", "yield",
  "yield_moisture", "aboveground_biomass", "harvest_index", "N_content",
  "P_content", "K_content", "N_uptake", "P_uptake", "K_uptake",
  "oil_content", "protein_content", "lai", "spad", "plant_height",
  "soil_pH", "soil_organic_carbon", "soil_mineral_N", "soil_available_P",
  "soil_available_K", "soil_moisture", "air_temperature", "rainfall",
  "tree_age", "tree_distance", "canopy_cover", "shade_fraction",
  "citrus_yield", "citrus_quality"
)

out <- data.frame(.row_id = seq_len(nrow(d)), check.names = FALSE)
log_lines <- c(
  "# Data Preparation Log",
  "",
  paste0("- Input rows: ", nrow(d)),
  paste0("- Input columns: ", ncol(d)),
  paste0("- Output: `", normalizePath(
    file.path(output_dir, "analysis_ready.csv"), winslash = "/", mustWork = FALSE
  ), "`"),
  "",
  "## Applied mapping",
  ""
)

for (i in seq_len(nrow(mapping))) {
  src <- as.character(mapping$source[[i]])
  target <- as.character(mapping$target[[i]])
  if (!src %in% names(d)) {
    stop("Mapped source column not found: ", src, call. = FALSE)
  }
  scale <- suppressWarnings(as.numeric(mapping$scale[[i]]))
  offset <- suppressWarnings(as.numeric(mapping$offset[[i]]))
  if (is.na(scale) || is.na(offset)) {
    stop("Scale and offset must be numeric for target: ", target, call. = FALSE)
  }
  vals <- d[[src]]
  if (target %in% numeric_targets) {
    vals <- suppressWarnings(as.numeric(as.character(vals)))
  } else {
    vals <- as.character(vals)
  }
  if (scale != 1 || offset != 0) {
    vals <- vals * scale + offset
  }
  out[[target]] <- vals
  log_lines <- c(
    log_lines,
    paste0(
      "- `", src, "` -> `", target, "`; value = source * ", scale,
      " + ", offset, ifelse(
        nzchar(as.character(mapping$unit[[i]])),
        paste0("; unit ", mapping$unit[[i]]), ""
      )
    )
  )
}

required <- mapping$target[as.logical(mapping$required)]
missing_required <- required[!required %in% names(out)]
if (length(missing_required)) {
  stop("Required target columns were not produced: ",
       paste(missing_required, collapse = ", "), call. = FALSE)
}

out <- out[, setdiff(names(out), ".row_id"), drop = FALSE]
write.csv(
  out, file.path(output_dir, "analysis_ready.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

dictionary <- data.frame(
  column = names(out),
  class = vapply(out, function(x) paste(class(x), collapse = "/"), character(1)),
  n_missing = vapply(out, function(x) sum(is.na(x)), integer(1)),
  n_unique = vapply(out, function(x) length(unique(x[!is.na(x)])), integer(1)),
  stringsAsFactors = FALSE
)
write.csv(
  dictionary, file.path(output_dir, "data_dictionary.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)
write.csv(
  mapping, file.path(output_dir, "column_mapping_applied.csv"),
  row.names = FALSE, fileEncoding = "UTF-8"
)

checks <- c(
  "",
  "## Post-mapping checks",
  "",
  paste0("- Output rows: ", nrow(out)),
  paste0("- Exact duplicate rows: ", sum(duplicated(out))),
  paste0("- Required fields present: ", paste(required, collapse = ", "))
)
if ("yield" %in% names(out) && !"yield_moisture" %in% names(out)) {
  checks <- c(
    checks,
    "- WARNING: yield is present but yield_moisture is absent. Do not compare yields on different moisture bases without checking the source protocol."
  )
}
if ("yield" %in% names(out) && !"yield_isfresh" %in% names(out)) {
  checks <- c(
    checks,
    "- WARNING: yield_isfresh is absent. Confirm whether yield is fresh, air-dry, or dry-matter basis."
  )
}
writeLines(c(log_lines, checks), file.path(output_dir, "cleaning_log.md"), useBytes = TRUE)

message("Prepared data: ", output_dir)
