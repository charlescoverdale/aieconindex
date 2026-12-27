#' Fetch the main usage table of a dated release
#'
#' Finds the main usage table of a dated release and returns it as a data
#' frame. The table's layout changed twice between February 2025 and June
#' 2026, and the columns are returned as Anthropic published them: this
#' function finds the right file, it does not put releases into one
#' layout. For the monthly series published since December 2026 use
#' [aei_panel()].
#'
#' @details
#' **2025-02-10 and 2025-03-27.** One row per O&ast;NET task, with its share
#' of Claude.ai conversations: columns `task_name` (the task text in lower
#' case, or `"none"`) and `pct`. The files are `onet_task_mappings.csv` and
#' `task_pct_v2.csv`. `variant` is ignored, and there are no API data.
#' These releases hold other tables too, such as the split between
#' automation and augmentation: list them with [aei_files()] and read them
#' with [aei_download()].
#'
#' **2025-09-15, 2026-01-15 and 2026-03-24.** One row per geography,
#' `facet`, hierarchy `level`, `variable` and `cluster_name`, with a single
#' `value` column that holds counts as well as percentages, so filter on
#' `variable` first. Countries have two-letter codes (`"GB"`). The
#' `"enriched"` variant exists for `"claude_ai"` in 2025-09-15 only: it has
#' three-letter country codes and adds the per-capita index, usage tiers
#' and occupation shares.
#'
#' **2026-06-26.** One row per month, geography, category, metric and node
#' (`date_start`, `geo_id`, `geo_level`, `category_name`,
#' `hierarchy_level`, `metric_id`, `node_name`, `node_external_id`,
#' `value`), for April and May 2026. Countries have three-letter codes.
#' `variant` is ignored.
#'
#' In the first two layouts some conversations are counted under
#' `"not_classified"` (filtered for privacy, or not classified) or
#' `"none"` (no task or pattern applies). They are not tasks: leave them
#' out before ranking or adding up tasks.
#'
#' Each release's `data_documentation.md` has the full schema; read it with
#' [aei_download()].
#'
#' @param release A release identifier. See [aei_files()] for the list
#'   of valid forms.
#' @param source Character. Either `"claude_ai"` (Claude.ai consumer
#'   product traffic) or `"1p_api"` (first-party API traffic, from
#'   2025-09-15).
#' @param variant Character. Either `"raw"` (counts and percentages
#'   straight from Anthropic's pipeline) or `"enriched"` (2025-09-15,
#'   `"claude_ai"` only). Ignored for releases that ship one table per
#'   source.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present. If `FALSE`, force a fresh download.
#'
#' @references
#' Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
#' Evidence from Millions of Claude Conversations. arXiv:2503.04761.
#' \url{https://arxiv.org/abs/2503.04761}
#'
#' @return An [aei_tbl] containing the usage table.
#'
#' @family core data
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' try({
#'   tasks <- aei_index("2025-03-27")
#'   head(tasks[order(-tasks$pct), ], 3)
#' })
#' options(op)
#' }
#' @examplesIf interactive()
#' # Larger files: 8 to 220 MB
#' sept <- aei_index("2025-09-15", variant = "enriched")
#' june <- aei_index("2026-06-26", source = "1p_api")
aei_index <- function(release = "latest",
                      source = c("claude_ai", "1p_api"),
                      variant = c("raw", "enriched"),
                      use_cache = TRUE) {
  source  <- match.arg(source)
  variant <- match.arg(variant)
  release_id <- .aei_resolve_release(release)
  schema <- .aei_release_schema(release_id)
  .aei_index_available(release_id, schema, source, variant)
  files <- aei_files(release_id, recursive = TRUE)
  pattern <- .aei_index_pattern(schema, variant, source)
  candidates <- files$path[files$type == "file" & grepl(pattern, files$path)]
  if (length(candidates) == 0L) {
    cli::cli_abort(c(
      "No {.field {source}} usage table was found in release {.val {release_id}}.",
      "i" = "List what is there with {.code aei_files(\"{release_id}\")}."
    ), class = "aei_error_not_found")
  }
  if (length(candidates) > 1L) {
    candidates <- candidates[order(candidates, decreasing = TRUE)]
    cli::cli_inform("Release {.val {release_id}} has several usage tables; reading {.path {candidates[1L]}}.")
  }
  relpath <- sub(paste0("^", release_id, "/"), "", candidates[1L])
  dest <- .aei_cache_path(release_id, relpath)
  size <- files$size_bytes[match(candidates[1L], files$path)]
  if (!is.na(size) && size > 50 * 1024^2 &&
      !(use_cache && file.exists(dest) && file.info(dest)$size > 0)) {
    size_human <- .aei_format_bytes(size)
    cli::cli_inform("This file is {size_human}; the download may take a while and will be cached for reuse.")
  }
  path <- .aei_fetch_file(release_id, relpath, use_cache = use_cache)
  new_aei_tbl(.aei_read_csv(path), list(
    endpoint   = "index",
    release    = release_id,
    facet      = if (schema == "long") paste(variant, source, sep = "/") else source,
    source_url = .aei_resolve_url(release_id, relpath),
    fetched_at = Sys.time()
  ))
}

# Say what a release does not hold before looking for it.
.aei_index_available <- function(release_id, schema, source, variant) {
  if (identical(schema, "wide") && identical(source, "1p_api")) {
    cli::cli_abort(c(
      "Release {.val {release_id}} covers Claude.ai only.",
      "i" = "First-party API data start with {.val release_2025_09_15}."
    ), class = "aei_error_not_available")
  }
  if (identical(schema, "long") && identical(variant, "enriched") &&
      !(identical(release_id, .aei_enriched_release) && identical(source, "claude_ai"))) {
    cli::cli_abort(c(
      "There is no enriched {.val {source}} table in release {.val {release_id}}.",
      "i" = "Anthropic published one for {.val claude_ai} in {.val {(.aei_enriched_release)}} only.",
      "i" = "Use {.code variant = \"raw\"}."
    ), class = "aei_error_not_available")
  }
  invisible(NULL)
}

# The one release with an enriched table.
.aei_enriched_release <- "release_2025_09_15"

#' Download an arbitrary file from an Anthropic Economic Index release
#'
#' Lower-level fetcher than [aei_index()]. Pass any path returned by
#' [aei_files()] and get the file back as a data frame (CSV) or list
#' (JSON), or as a local path for any other type of file.
#'
#' @details
#' CSV files are read with their column names as published. Text is kept as
#' it stands, including `"NA"`, the two-letter code of Namibia. JSON files
#' are parsed with `jsonlite::fromJSON(simplifyVector = FALSE)`, which
#' keeps the nested structure of the request hierarchies. For any other
#' type of file (such as PDF reports, PNG figures and Jupyter notebooks)
#' the function returns the path of the cached copy.
#'
#' A few files with a `.csv` extension are not plain tables, such as the
#' US Bureau of Economic Analysis file in 2025-09-15, which has title and
#' note lines. They give an error that names the cached copy, so that it
#' can be read another way.
#'
#' @param release A release identifier. See [aei_files()].
#' @param path Character. A path within the release directory, for example
#'   `"data/aei_raw_claude_ai_2026-02-05_to_2026-02-12.csv"`. A path as
#'   [aei_files()] returns it, with the release at the front, also works.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @return For CSV files, an [aei_tbl]. For JSON files, the parsed
#'   list. For other extensions, the absolute local path of the cached
#'   file.
#'
#' @family core data
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' try(aei_download("2025-03-27", "automation_vs_augmentation_v2.csv"))
#' options(op)
#' }
aei_download <- function(release, path, use_cache = TRUE) {
  release_id <- .aei_resolve_release(release, allow_versioned = TRUE)
  if (is.character(path)) path <- sub(paste0("^", release_id, "/"), "", path)
  local <- .aei_fetch_file(release_id, path, use_cache = use_cache)
  ext <- tolower(tools::file_ext(path))
  if (ext == "csv") {
    return(new_aei_tbl(.aei_read_csv(local), list(
      endpoint   = "download",
      release    = release_id,
      source_url = .aei_resolve_url(release_id, path),
      fetched_at = Sys.time()
    )))
  }
  if (ext == "json") {
    return(jsonlite::fromJSON(local, simplifyVector = FALSE))
  }
  local
}
