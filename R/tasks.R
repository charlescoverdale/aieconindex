#' Fetch the O&ast;NET task statements bundled with a release
#'
#' Returns the O&ast;NET task statements that the first three releases ship:
#' one row per occupation and task, with occupation codes, titles and the
#' full task text.
#'
#' @details
#' `onet_task_statements.csv` is in the 2025-02-10, 2025-03-27 and
#' 2025-09-15 releases. It holds the same 19,530 occupation-task pairs in
#' all three, those of O&ast;NET 20.1, and 2025-09-15 adds a
#' `soc_major_group` column. The 2026-01-15 and 2026-03-24 releases use the
#' same tasks without shipping them. Releases from 2026-06-26, and the
#' monthly series, use O&ast;NET 30.2, whose tasks differ and are not in this
#' file: see `node_external_id` in [aei_panel()].
#'
#' To link the usage tables up to 2026-03-24 to occupations, match on the
#' task text in lower case: usage tables hold `tolower(Task)` in
#' `cluster_name` (where `facet == "onet_task"`) or, in the first two
#' releases, `task_name`. Several occupations can share a task, so one
#' usage row can match several statements.
#'
#' @param release A release identifier: `"2025-02-10"`, `"2025-03-27"`
#'   (the default) or `"2025-09-15"`.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @references
#' U.S. Department of Labor, Employment and Training Administration.
#' O&ast;NET Database. \url{https://www.onetonline.org/}
#'
#' Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
#' Evidence from Millions of Claude Conversations. arXiv:2503.04761.
#' \url{https://arxiv.org/abs/2503.04761}
#'
#' @return An [aei_tbl] containing the task statements.
#'
#' @family core data
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' try({
#'   statements <- aei_tasks()
#'   usage <- aei_index("2025-03-27")
#'   # Occupations whose O*NET tasks include the most common one
#'   top <- usage$task_name[which.max(usage$pct)]
#'   statements[tolower(statements$Task) == top, c("O*NET-SOC Code", "Title")]
#' })
#' options(op)
#' }
aei_tasks <- function(release = "2025-03-27", use_cache = TRUE) {
  .aei_flag(use_cache, "use_cache")
  release_id <- .aei_resolve_release(release)
  files <- .aei_find_files(release_id, "/onet_task_statements\\.csv$", use_cache)
  if (nrow(files) != 1L) {
    cli::cli_abort(c(
      "Release {.val {release_id}} does not have the O*NET task statements.",
      "i" = "They are in {.val 2025-02-10}, {.val 2025-03-27} and {.val 2025-09-15}."
    ), class = "aei_error_not_available", call = NULL)
  }
  relpath <- sub(paste0("^", release_id, "/"), "", files$path)
  tasks <- .aei_read_csv(.aei_fetch_file(release_id, relpath, use_cache = use_cache))
  .aei_check_columns(names(tasks), c("O*NET-SOC Code", "Title", "Task"), basename(relpath))
  new_aei_tbl(tasks, list(
    endpoint   = "tasks",
    release    = release_id,
    source_url = .aei_resolve_url(release_id, relpath),
    fetched_at = Sys.time()
  ))
}
