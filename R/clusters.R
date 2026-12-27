#' Fetch the request hierarchy of the September 2025 release
#'
#' Anthropic groups what people ask Claude for into a hierarchy of
#' clusters, using its Clio system. The 2025-09-15 release ships the
#' hierarchy as a tree, with a description of each cluster, for Claude.ai
#' and for the first-party API. This function fetches one of them as a
#' nested list. No other release ships a tree.
#'
#' @details
#' Clio (Tamkin et al. 2024) summarises conversations and then groups them
#' at several levels, leaving out clusters that fail its privacy checks.
#' The result is a list with one element, `request_hierarchy`, which holds
#' the broadest clusters (level 2: 25 for `"claude_ai"`, 31 for
#' `"1p_api"`). Each cluster has `level`, `cluster_name`,
#' `cluster_description` and `children`, a list of clusters one level
#' down, to level 0. The tree has no counts or shares. Those are in the
#' usage table, by name: rows of [aei_index()] with `facet == "request"`.
#'
#' The other releases with request clusters (2026-01-15, 2026-03-24,
#' 2026-06-26 and the monthly series) give their names, levels and shares
#' in the usage table and no tree. In the monthly series they are
#' `category_name = "request"` in [aei_panel()]. The clusters were built
#' again for most releases, so names seldom match from one to the next.
#'
#' @param release A release identifier. The default, `"2025-09-15"`, is
#'   the only release with a tree.
#' @param source Character. Either `"claude_ai"` or `"1p_api"`.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @references
#' Tamkin, A. et al. (2024). Clio: Privacy-Preserving Insights into
#' Real-World AI Use. arXiv:2412.13678.
#' \url{https://arxiv.org/abs/2412.13678}
#'
#' @return The request hierarchy as a nested list.
#'
#' @family core data
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' try({
#'   tree <- aei_clusters()
#'   top <- tree$request_hierarchy
#'   length(top)
#'   # The broadest clusters, and the ones inside the first of them
#'   head(vapply(top, function(x) x$cluster_name, ""), 3)
#'   vapply(top[[1]]$children, function(x) x$cluster_name, "")
#' })
#' options(op)
#' }
aei_clusters <- function(release = "2025-09-15",
                         source = c("claude_ai", "1p_api"),
                         use_cache = TRUE) {
  source <- match.arg(source)
  release_id <- .aei_resolve_release(release)
  files <- aei_files(release_id, recursive = TRUE)
  pattern <- sprintf("request_hierarchy_tree_%s\\.json$", source)
  candidates <- files$path[files$type == "file" & grepl(pattern, files$path)]
  if (length(candidates) == 0L) {
    cli::cli_abort(c(
      "Release {.val {release_id}} has no request hierarchy tree.",
      "i" = "Only {.val release_2025_09_15} ships one.",
      "i" = "Later releases give request clusters in the usage table: see {.fn aei_index} and {.fn aei_panel}."
    ), class = "aei_error_not_available")
  }
  relpath <- sub(paste0("^", release_id, "/"), "", candidates[1L])
  local <- .aei_fetch_file(release_id, relpath, use_cache = use_cache)
  jsonlite::fromJSON(local, simplifyVector = FALSE)
}
