#' Fetch the AEI labor market impacts tables
#'
#' Alongside the dated releases, the Anthropic Economic Index publishes
#' a standalone `labor_market_impacts` directory on Hugging Face with
#' two tables from Anthropic's labor market research: occupation-level
#' job exposure and task-level penetration. This function fetches either
#' table. The directory keeps Anthropic's US spelling.
#'
#' @details
#' The tables are:
#' \itemize{
#'   \item `"job_exposure"`: occupation-level observed exposure of jobs
#'         to AI usage, keyed on SOC occupation codes (`occ_code`).
#'   \item `"task_penetration"`: task-level penetration of AI usage,
#'         keyed on O&ast;NET 27.2 task text.
#' }
#'
#' The directory is split into vintages, one subdirectory per update:
#' \itemize{
#'   \item `"2026_03"`: the scores used in the March 2026 labor market
#'         impacts report, which merged usage classified against O&ast;NET
#'         20.1 onto O&ast;NET 27.2 by exact task text. Versions 0.2.2 and
#'         earlier of this package read these scores.
#'   \item `"2026_12"`: the same usage data (August and November 2025)
#'         re-merged with an improved O&ast;NET 20.1 to 27.2 crosswalk, which
#'         [aei_task_matches()] returns. Used by the December 2026 report.
#'         Anthropic reports that the scores are highly correlated with
#'         the 2026_03 vintage and that employment-weighted average
#'         exposure is somewhat higher.
#' }
#' `vintage = "latest"` (the default) resolves to the newest vintage on
#' Hugging Face, falling back to the newest known at package build time
#' when offline. Pass a vintage explicitly to reproduce a specific
#' report. The vintage read is stored in `attr(x, "aei_query")$release`.
#' See \url{https://www.anthropic.com/research/labor-market-impacts} for
#' the accompanying research.
#'
#' @param table Character. Either `"job_exposure"` (the default) or
#'   `"task_penetration"`.
#' @param vintage Character. `"latest"` (the default) or a vintage such
#'   as `"2026_12"` or `"2026_03"` (`"2026-12"` is also accepted).
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @return An [aei_tbl] containing the requested table.
#'
#' @family core data
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' exposure <- aei_labor_market("job_exposure", vintage = "2026_12")
#' head(exposure)
#' # The scores behind the March 2026 report
#' march <- aei_labor_market("job_exposure", vintage = "2026_03")
#' options(op)
#' }
aei_labor_market <- function(table = c("job_exposure", "task_penetration"),
                             vintage = "latest",
                             use_cache = TRUE) {
  if (identical(table, "task_matches")) {
    cli::cli_abort(c(
      "The task crosswalk has its own function.",
      "i" = "Use {.fn aei_task_matches}."
    ))
  }
  table <- match.arg(table)
  vintage <- .aei_resolve_lm_vintage(vintage)
  .aei_read_lm(table, vintage, use_cache = use_cache)
}

#' Fetch the O&ast;NET task crosswalk behind the labor market tables
#'
#' Returns `task_matches`, the crosswalk Anthropic built to link Claude
#' usage classified against O&ast;NET 20.1 tasks to O&ast;NET 27.2 tasks for the
#' 2026_12 vintage of the labor market impacts tables (see
#' [aei_labor_market()]).
#'
#' @details
#' Each row is an O&ast;NET 20.1 occupation-task pair, linked to at most one
#' O&ast;NET 27.2 task text. Because occupations share task texts in both
#' editions, occupation-task pairs can map many-to-many. The `match`
#' column records how each pair was linked, using the first rule that
#' applies:
#' \itemize{
#'   \item `"exact"`: the same task text, regardless of occupation.
#'   \item `"punctuation"`: the same text once punctuation is removed,
#'         within occupations linked by the O&ast;NET-SOC 2010 to 2019
#'         crosswalk (as are the next two rules).
#'   \item `"task_id"`: the same O&ast;NET task id.
#'   \item `"embedding"`: the closest task in a text embedding space,
#'         above a similarity threshold.
#'   \item `"unmatched"`: no link; `task_27_2` and `onetsoc_code_27_2`
#'         are `NA`.
#' }
#' `onetsoc_code_27_2` lists every O&ast;NET-SOC 2019 occupation with the
#' matched text, separated by semicolons. Codes and task ids are kept as
#' character. The crosswalk was first published in the 2026_12 vintage.
#'
#' @inheritParams aei_labor_market
#' @param vintage Character. `"latest"` (the default) or a vintage from
#'   `"2026_12"` on.
#'
#' @return An [aei_tbl] with columns `onetsoc_code_20_1`, `task_id_20_1`,
#'   `task_20_1`, `task_27_2`, `onetsoc_code_27_2`, and `match`.
#'
#' @family core data
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' matches <- aei_task_matches()
#' table(matches$match)
#' options(op)
#' }
aei_task_matches <- function(vintage = "latest", use_cache = TRUE) {
  vintage <- .aei_resolve_lm_vintage(vintage)
  if (vintage < "2026_12") {
    cli::cli_abort(c(
      "The task crosswalk is not available in vintage {.val {vintage}}.",
      "i" = "It was first published in vintage {.val 2026_12}."
    ))
  }
  .aei_read_lm("task_matches", vintage, use_cache = use_cache,
               endpoint = "task_matches",
               col_classes = c(onetsoc_code_20_1 = "character",
                               task_id_20_1 = "character",
                               onetsoc_code_27_2 = "character"),
               na_strings = "")
}

# Read one table from a labour market vintage folder.
.aei_read_lm <- function(table, vintage, use_cache = TRUE,
                         endpoint = "labor_market", col_classes = NA,
                         na_strings = "NA") {
  relpath <- .aei_lm_relpath(table, vintage)
  path <- .aei_fetch_file("labor_market_impacts", relpath,
                          use_cache = use_cache)
  df <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
                        colClasses = col_classes, na.strings = na_strings,
                        encoding = "UTF-8")
  new_aei_tbl(df, list(
    endpoint   = endpoint,
    release    = paste0("labor_market_impacts/", vintage),
    facet      = table,
    source_url = .aei_resolve_url("labor_market_impacts", relpath),
    fetched_at = Sys.time()
  ))
}

# Path of a labour market table inside its Hugging Face vintage folder.
# Anthropic moved the tables into vintage folders on 2026-12-16; the
# 2026_03 files are byte-identical to the unversioned files that
# 0.2.1 and earlier read.
.aei_lm_relpath <- function(table, vintage) {
  paste0(vintage, "/", table, ".csv")
}

# Labor market vintages known at package build time, newest first.
.aei_lm_vintages <- c("2026_12", "2026_03")

# Resolve a labor market vintage. "latest" consults the live listing
# so later vintages resolve without a package update; offline it falls
# back to the bundled list.
.aei_resolve_lm_vintage <- function(vintage, live = NULL) {
  if (length(vintage) != 1L || !is.character(vintage)) {
    cli::cli_abort("{.arg vintage} must be a single character value.")
  }
  if (identical(vintage, "latest")) {
    if (is.null(live)) live <- .aei_live_lm_vintages()
    all_v <- sort(union(.aei_lm_vintages, live), decreasing = TRUE)
    return(all_v[1L])
  }
  v <- gsub("-", "_", vintage)
  if (!grepl("^\\d{4}_\\d{2}$", v)) {
    cli::cli_abort(c(
      "Could not parse vintage {.val {vintage}}.",
      "i" = "Use {.val latest} or a vintage such as {.val 2026_12}."
    ))
  }
  if (!v %in% .aei_lm_vintages) {
    if (is.null(live)) live <- .aei_live_lm_vintages()
    if (!v %in% live) {
      cli::cli_abort(c(
        "Unknown labor market vintage {.val {vintage}}.",
        "i" = "Known vintages: {.val {sort(union(.aei_lm_vintages, live), decreasing = TRUE)}}"
      ))
    }
  }
  v
}

.aei_live_lm_vintages <- function() {
  if (!is.null(.aei_live_cache$lm_vintages)) return(.aei_live_cache$lm_vintages)
  listing <- tryCatch(.aei_hf_list("labor_market_impacts"),
                      error = function(e) NULL)
  if (is.null(listing) || nrow(listing) == 0L) return(character(0L))
  v <- basename(listing$path[listing$type == "directory"])
  v <- v[grepl("^\\d{4}_\\d{2}$", v)]
  .aei_live_cache$lm_vintages <- v
  v
}

#' Fetch the AEI robot exposure tables
#'
#' Fetches the data released with Anthropic's "What work can robots
#' do?" research (Legate-Yang and Massenkoff, 2026): robot exposure
#' ratings for physical O&ast;NET tasks and an occupation-level robot
#' exposure index.
#'
#' @details
#' The tables are:
#' \itemize{
#'   \item `"occupations"`: one row per O&ast;NET 29.3 occupation with task
#'         statements (923 rows), with `robot_exposure_index` on a 0 to 3
#'         scale: the average of the occupation's task scores (tier `E1`
#'         = 1, `E2` = 2, `E3` = 3, otherwise 0), weighted by each task's
#'         share of working time.
#'   \item `"tasks"`: one row per task of each occupation (18,796 rows,
#'         about 100 MB), with `time_share`, whether the task is
#'         `physical`, its `exposure_tier` (`E0` to `E3`; `NA` for tasks
#'         that are not physical), Claude's `reasoning`, and the rated
#'         `instances` and cited `sources` as JSON text (parse with
#'         [jsonlite::fromJSON()]).
#' }
#' Exposure tiers describe the environment in which a robot could do the
#' task: `E1` a purpose-built robotic work environment, `E2` a
#' structured human work facility, `E3` an unstructured environment, and
#' `E0` none. Claude Opus 5 with web search rated the tasks classified
#' as physical.
#'
#' The tables join to each other on `onetsoc_code` (O&ast;NET-SOC 2019, such
#' as `"53-3054.00"`); its first seven characters are the SOC code used
#' as `occ_code` by [aei_labor_market()]. The directory is not versioned,
#' so Anthropic may update it in place; use `use_cache = FALSE` to force
#' a fresh download. See
#' \url{https://www.anthropic.com/research/what-work-can-robots-do}.
#'
#' @param table Character. Either `"occupations"` (the default) or
#'   `"tasks"`.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @return An [aei_tbl] containing the requested table. Codes and task
#'   ids are character.
#'
#' @family core data
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' robots <- aei_robot_exposure("occupations")
#' head(robots[order(-robots$robot_exposure_index), ])
#' options(op)
#' }
aei_robot_exposure <- function(table = c("occupations", "tasks"),
                               use_cache = TRUE) {
  table <- match.arg(table)
  relpath <- paste0("robot_exposure_", table, ".csv")
  path <- .aei_fetch_file("robot_exposure", relpath, use_cache = use_cache)
  classes <- c(onetsoc_code = "character")
  if (identical(table, "tasks")) classes <- c(classes, task_id = "character")
  df <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
                        colClasses = classes, na.strings = "",
                        encoding = "UTF-8")
  new_aei_tbl(df, list(
    endpoint   = "robot_exposure",
    release    = "robot_exposure",
    facet      = table,
    source_url = .aei_resolve_url("robot_exposure", relpath),
    fetched_at = Sys.time()
  ))
}
