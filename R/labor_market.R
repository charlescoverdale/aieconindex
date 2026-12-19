#' Fetch the AEI labor market impacts tables
#'
#' Alongside the dated releases, the Anthropic Economic Index publishes
#' a standalone `labor_market_impacts` directory on Hugging Face with
#' tables from Anthropic's labor market research: occupation-level job
#' exposure, task-level penetration, and (from the 2026-12 vintage) the
#' O*NET task crosswalk behind them. This function fetches any of them.
#' The directory keeps Anthropic's US spelling.
#'
#' @details
#' The tables are:
#' \itemize{
#'   \item `"job_exposure"`: occupation-level exposure of jobs to AI
#'         usage, keyed on SOC occupation codes.
#'   \item `"task_penetration"`: task-level penetration of AI usage,
#'         keyed on O*NET task identifiers.
#'   \item `"task_matches"`: the crosswalk linking O*NET 20.1
#'         occupation-task pairs to O*NET 27.2 task texts, with the type
#'         of match (`"exact"`, `"punctuation"`, `"task_id"`,
#'         `"embedding"`, or `"unmatched"`). Available from the 2026-12
#'         vintage only.
#' }
#'
#' The directory is split into vintages, one subdirectory per update:
#' \itemize{
#'   \item `"2026_03"`: the scores used in the March 2026 labor market
#'         impacts report, which merged usage classified against O*NET
#'         20.1 onto O*NET 27.2 by exact task text.
#'   \item `"2026_12"`: the same usage data (August and November 2025)
#'         re-merged with the improved crosswalk in `task_matches`. Used
#'         by the December 2026 report. Scores are highly correlated
#'         with the 2026_03 vintage; employment-weighted average exposure
#'         is somewhat higher.
#' }
#' `vintage = "latest"` (the default) resolves to the newest vintage on
#' Hugging Face, falling back to the newest known at package build time
#' when offline. Pass a vintage explicitly to reproduce a specific
#' report. See
#' \url{https://www.anthropic.com/research/labor-market-impacts} for
#' the accompanying research.
#'
#' @param table Character. One of `"job_exposure"` (the default),
#'   `"task_penetration"`, or `"task_matches"`.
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
#' exposure <- aei_labor_market("job_exposure")
#' head(exposure)
#' # The scores behind the March 2026 report
#' march <- aei_labor_market("job_exposure", vintage = "2026_03")
#' options(op)
#' }
aei_labor_market <- function(table = c("job_exposure", "task_penetration",
                                       "task_matches"),
                             vintage = "latest",
                             use_cache = TRUE) {
  table <- match.arg(table)
  vintage <- .aei_resolve_lm_vintage(vintage)
  if (identical(table, "task_matches") && vintage < "2026_12") {
    cli::cli_abort(c(
      "{.val task_matches} is not available in vintage {.val {vintage}}.",
      "i" = "The crosswalk was first published in vintage {.val 2026_12}."
    ))
  }
  relpath <- .aei_lm_relpath(table, vintage)
  path <- .aei_fetch_file("labor_market_impacts", relpath,
                          use_cache = use_cache)
  df <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  new_aei_tbl(df, list(
    endpoint   = "labor_market",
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
#' do?" research: robot exposure ratings for physical O*NET tasks and
#' an occupation-level robot exposure index.
#'
#' @details
#' The tables are:
#' \itemize{
#'   \item `"occupations"`: one row per O*NET 29.3 occupation with task
#'         statements (923 rows), with `robot_exposure_index` on a 0 to 3
#'         scale: the time-share-weighted average of the occupation's
#'         task scores.
#'   \item `"tasks"`: one row per O*NET task (about 18,800 rows, roughly
#'         100 MB), with the exposure rating for each.
#' }
#' The tables join to each other on `onetsoc_code` (O*NET-SOC 2019),
#' and to [aei_labor_market()] tables on the same occupation codes.
#' Task ratings were produced by Claude Opus 5 with web search for the
#' tasks classified as physical. The directory is not versioned, so
#' Anthropic may update it in place; use `use_cache = FALSE` to force a
#' fresh download. See
#' \url{https://www.anthropic.com/research/what-work-can-robots-do}.
#'
#' @param table Character. Either `"occupations"` (the default) or
#'   `"tasks"`.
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
#' robots <- aei_robot_exposure("occupations")
#' head(robots[order(-robots$robot_exposure_index), ])
#' options(op)
#' }
aei_robot_exposure <- function(table = c("occupations", "tasks"),
                               use_cache = TRUE) {
  table <- match.arg(table)
  relpath <- paste0("robot_exposure_", table, ".csv")
  path <- .aei_fetch_file("robot_exposure", relpath, use_cache = use_cache)
  df <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
                        colClasses = c(onetsoc_code = "character"))
  new_aei_tbl(df, list(
    endpoint   = "robot_exposure",
    release    = "robot_exposure",
    facet      = table,
    source_url = .aei_resolve_url("robot_exposure", relpath),
    fetched_at = Sys.time()
  ))
}
