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
#'   cache when present. If `FALSE`, force a fresh download: do so once if
#'   your copy of 2026-03-24 is from before 21 May 2026, when Anthropic
#'   added rows to it.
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
  source  <- .aei_choice(source, c("claude_ai", "1p_api"), "source")
  variant <- .aei_choice(variant, c("raw", "enriched"), "variant")
  .aei_flag(use_cache, "use_cache")
  release_id <- .aei_resolve_release(release)
  schema <- .aei_release_schema(release_id)
  .aei_index_available(release_id, schema, source, variant)
  files <- .aei_find_files(release_id, .aei_index_pattern(schema, variant, source),
                           use_cache)
  if (nrow(files) != 1L) {
    cli::cli_abort(c(
      "Release {.val {release_id}} has {nrow(files)} files that could be the {.field {source}} usage table, where one was expected.",
      "x" = if (nrow(files)) "{.path {files$path}}",
      "i" = "List its files with {.code aei_files(\"{release_id}\")} and read one with {.fn aei_download}."
    ), class = "aei_error_not_found", call = NULL)
  }
  relpath <- sub(paste0("^", release_id, "/"), "", files$path)
  dest <- .aei_cache_path(release_id, relpath)
  size <- files$size_bytes
  if (!is.na(size) && size > 50 * 1024^2 &&
      !(use_cache && file.exists(dest) && file.info(dest)$size > 0)) {
    size_human <- .aei_format_bytes(size)
    cli::cli_inform("This file is {size_human}; the download may take a while and will be cached for reuse.")
  }
  usage <- .aei_read_csv(.aei_fetch_file(release_id, relpath, use_cache = use_cache))
  .aei_check_columns(names(usage), .aei_index_columns[[schema]], basename(relpath))
  new_aei_tbl(usage, list(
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
    ), class = "aei_error_not_available", call = NULL)
  }
  if (identical(schema, "long") && identical(variant, "enriched") &&
      !(identical(release_id, .aei_enriched_release) && identical(source, "claude_ai"))) {
    cli::cli_abort(c(
      "There is no enriched {.val {source}} table in release {.val {release_id}}.",
      "i" = "Anthropic published one for {.val claude_ai} in {.val {(.aei_enriched_release)}} only.",
      "i" = "Use {.code variant = \"raw\"}."
    ), class = "aei_error_not_available", call = NULL)
  }
  invisible(NULL)
}

# The columns that every usage table of a layout has.
.aei_index_columns <- list(
  wide = c("task_name", "pct"),
  long = c("geo_id", "geography", "facet", "level", "variable", "cluster_name",
           "value"),
  monthly = c("date_start", "geo_id", "geo_level", "category_name",
              "hierarchy_level", "metric_id", "node_name", "node_external_id",
              "value")
)

# The one release with an enriched table.
.aei_enriched_release <- "release_2025_09_15"

#' Read any file of the index
#'
#' Reads one file by name, from any release, from the monthly series or from
#' the two folders of exposure scores. Find the name with [aei_files()].
#'
#' @details
#' A CSV file comes back as a data frame with its columns as published, and a
#' JSON file as a list. For any other file (a README, a figure, a notebook)
#' you get the path of the copy on your computer.
#'
#' Text is kept as it stands. `"NA"` is the two-letter code of Namibia, and
#' an empty cell in a column of text stays empty. A few files that end in
#' `.csv` are not plain tables, such as the US Bureau of Economic Analysis file
#' in 2025-09-15, which starts with a title. They give an error with the
#' path of the file, so that you can read it another way.
#'
#' **Exposure scores.** Anthropic publishes three sets of scores beside the
#' releases:
#' \itemize{
#'   \item `"labor_market_impacts"`, `"2026_12/job_exposure.csv"`: how far
#'         Claude is already used, at work, for the tasks of each US occupation
#'         that a language model could do faster, from 0 to 1. `"2026_03/job_exposure.csv"` has the scores of the report of
#'         March 2026;
#'   \item `"labor_market_impacts"`, `"2026_12/task_penetration.csv"`: the
#'         same by task;
#'   \item `"robot_exposure"`, `"robot_exposure_occupations.csv"`: how far
#'         robots could do the work of each occupation, from 0 to 3. It is an average
#'         over all of its working time, and tasks that are not physical count as 0.
#' }
#' Each folder has a `README.md` that says how the scores were made.
#'
#' **Files that change.** Dated releases seldom change, but they can: on 21
#' May 2026 Anthropic added rows for countries and regions to the Claude.ai
#' file of 2026-03-24. `use_cache = FALSE` reads the present file. The files of
#' the monthly series are replaced each month, so `"v1.0"` reads the newest
#' release and keeps it apart from older ones. The robot scores have no
#' version either.
#'
#' @section Joining a file to your own data:
#' Use [base::merge()] and name the key:
#' `merge(x, y, by = "key", all.x = TRUE, incomparables = NA)`. `all.x = TRUE` keeps
#' every row of the first table, and `incomparables = NA` stops a missing key from
#' matching another missing key. R allows that last argument with one key only. With
#' several, first leave out the rows of `y` where one is missing:
#' `y[complete.cases(y[by]), ]`.
#'
#' Check the second table with `anyDuplicated()` first: a key that it repeats
#' repeats rows of the first, which double counts them in a sum. `merge()` sorts the
#' rows by the key, and its result has no record of the source. The first table still
#' has it, in `attr(x, "aei_query")`.
#'
#' **Countries.** Codes have three letters (`"GBR"`) in [aei_panel()], in
#' the 2026-06-26 release and in [aei_geography()] for 2025-09-15, and two
#' (`"GB"`) in the raw tables of 2025-09-15, 2026-01-15 and 2026-03-24. The
#' \pkg{countrycode} package converts between them.
#'
#' **Occupations.** In [aei_panel()], rows with
#' `category_name == "soc_occupation"` have O&ast;NET-SOC codes such as
#' `"15-1252.00"` in `node_external_id` at `hierarchy_level` 0, and SOC
#' major groups such as `"15"` at level 1. The exposure scores have SOC codes such
#' as `"15-1252"` in `occ_code`. To go from the first to the second take the first
#' seven characters, and add up the shares of the O&ast;NET occupations that then
#' share a code. The dated releases up to 2026-03-24 give no occupation codes. The
#' enriched table of 2025-09-15 has shares by major group, by title, where
#' `facet == "soc_occupation"`.
#'
#' **Tasks.** The file `onet_task_statements.csv` in the releases of 2025-02-10,
#' 2025-03-27 and 2025-09-15 (there under `data/intermediate/`) links the text of a task to its occupations. It holds
#' the same 19,530 occupation-task pairs in all three, those of O&ast;NET 20.1, and the
#' releases of 2026-01-15 and 2026-03-24 use the same tasks. Match on the text in
#' lower case: usage tables hold `tolower(Task)` in `cluster_name` (where
#' `facet == "onet_task"`) or, in the first two releases, `task_name`. Several
#' occupations can share a task. Releases from 2026-06-26, and the monthly series, use
#' O&ast;NET 30.2, whose tasks differ: join those on `node_external_id` and not on
#' `node_name`, because a few tasks share the same text.
#'
#' @param release A dated release, `"v1.0"`, `"labor_market_impacts"` or
#'   `"robot_exposure"`. See [aei_files()].
#' @param path The file, as [aei_files()] gives it, with or without the name of
#'   the release at the front: `"automation_vs_augmentation_v2.csv"`.
#' @param use_cache If `TRUE` (the default), a file that was downloaded before
#'   is read from your computer.
#'
#' @return For a CSV file, an [aei_tbl]. For a JSON file, a list. For any other
#'   file, its path.
#'
#' @family core data
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' try(aei_download("2025-03-27", "automation_vs_augmentation_v2.csv"))
#'
#' # The occupations where Claude is used for most of the work
#' try({
#'   jobs <- aei_download("labor_market_impacts", "2026_12/job_exposure.csv")
#'   head(jobs[order(-jobs$observed_exposure), ], 3)
#' })
#'
#' # The tasks of each occupation
#' try(head(aei_download("2025-03-27", "onet_task_statements.csv"), 3))
#' options(op)
#' }
aei_download <- function(release, path, use_cache = TRUE) {
  if (missing(release) || missing(path)) {
    cli::cli_abort(c(
      "Both {.arg release} and {.arg path} are needed.",
      "i" = "For example {.code aei_download(\"2025-03-27\", \"task_pct_v2.csv\")}."
    ), call = NULL)
  }
  .aei_string(path, "path", "task_pct_v2.csv")
  .aei_flag(use_cache, "use_cache")
  release_id <- .aei_resolve_release(release, any_folder = TRUE)
  if (startsWith(path, paste0(release_id, "/"))) {
    path <- substring(path, nchar(release_id) + 2L)
  }
  if (grepl("^/|(^|/)\\.\\.(/|$)", path)) {
    cli::cli_abort("{.arg path} must be a file inside {.val {release_id}}, as {.fn aei_files} gives it.",
                   call = NULL)
  }
  if (.aei_is_versioned(release_id)) {
    target <- .aei_panel_target(release_id)
    revision <- target$revision
    is_table <- grepl("\\.csv$", path) && path %in% names(target$manifest$files)
    # The large tables are checked against their published hash, as in aei_panel()
    local <- if (is_table) {
      .aei_panel_csv(target, sub("\\.csv$", "", path), target$manifest$files[[path]],
                     use_cache = use_cache)
    } else {
      .aei_fetch_file(release_id, path, use_cache = use_cache, revision = revision,
                      cache_id = file.path(release_id, target$release))
    }
  } else {
    revision <- "main"
    local <- .aei_fetch_file(release_id, path, use_cache = use_cache)
  }
  ext <- tolower(tools::file_ext(path))
  if (ext == "csv") {
    return(new_aei_tbl(.aei_read_csv(local), list(
      endpoint   = "download",
      release    = release_id,
      source_url = .aei_resolve_url(release_id, path, revision),
      fetched_at = Sys.time()
    )))
  }
  if (ext == "json") {
    return(tryCatch(
      jsonlite::fromJSON(local, simplifyVector = FALSE),
      error = function(e) {
        cli::cli_abort(c("{.file {basename(path)}} could not be read as JSON.",
                         "i" = "The file is at {.path {local}}."),
                       class = "aei_error_parse", call = NULL)
      }
    ))
  }
  local
}
