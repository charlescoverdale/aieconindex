#' Compare two Anthropic Economic Index releases
#'
#' Side-by-side diff of the same metric across two releases. Useful
#' for tracking how the share of conversations classified to a given
#' O&ast;NET task or country has shifted between two points in time.
#'
#' @details
#' The function fetches both releases via [aei_index()], inner-joins
#' them on the columns in `by`, and returns one row per shared key
#' with both values plus the absolute and percentage change. When `by`
#' is `NULL` (the default) the join keys are chosen from the columns
#' the two tables share: `c("geo_id", "geography", "facet", "level",
#' "variable", "cluster_name")` for the long-format schema (2025-09-15
#' to 2026-03-24), or `c("geo_id", "geo_level", "category_name",
#' "hierarchy_level", "metric_id", "node_name")` for the monthly schema
#' (2026-06-26 onwards). Those columns identify one row in each table,
#' so each key matches at most one row on each side. Long-format tables
#' without the geography and level columns fall back to
#' `c("cluster_name", "facet", "variable")`.
#'
#' Monthly-schema releases can contain more than one calendar month.
#' Before joining, each side is filtered to its most recent
#' `date_start` window so that keys stay unique; a message reports the
#' window used.
#'
#' Releases that ship in different schemas cannot be compared
#' directly. Use [aei_download()] and a hand-written join in that
#' case.
#'
#' Releases that share a schema can still differ in what was sampled
#' and how: for example, Max-plan conversations are in the `claude_ai`
#' data by the 2026-03-24 release but not in 2025-09-15, and the
#' classifier model changed between 2025-09-15 and 2026-01-15, so a
#' comparison across those releases mixes changes in usage with changes
#' in measurement. When the two releases differ in a documented
#' comparability field, `aei_compare()` prints a message of class
#' `aei_comparability_message` listing the differences, and stores them
#' in `attr(x, "aei_query")$comparability`. See [aei_comparability()]
#' for the fields checked; silence the message with
#' [suppressMessages()].
#'
#' Pct-change is calculated as `(value_b - value_a) / value_a * 100`
#' and is `NA` where `value_a` is zero.
#'
#' @param release_a,release_b Release identifiers. See [aei_files()].
#'   `release_a` is treated as the baseline.
#' @param source Character. Either `"claude_ai"` or `"1p_api"`.
#' @param variant Character. Either `"raw"` or `"enriched"`. Ignored
#'   for monthly-schema releases (2026-06-26 onwards).
#' @param by Character vector of join keys, or `NULL` (the default) to
#'   choose them automatically from the schema both releases share.
#' @param value_col Character. Name of the numeric column to compare.
#'   Default `"value"`.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @references
#' Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
#' Evidence from Millions of Claude Conversations. arXiv:2503.04761.
#' \url{https://arxiv.org/abs/2503.04761}
#'
#' @return An [aei_tbl] with the join keys plus `value_a`, `value_b`,
#'   `delta` (= `value_b - value_a`), and `pct_change`. Any
#'   comparability flags are stored in
#'   `attr(x, "aei_query")$comparability`.
#'
#' @family analysis
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' # Prints a message: the plans sampled and the classifier differ
#' diff <- aei_compare("2025-09-15", "2026-03-24")
#' head(diff[order(-abs(diff$delta)), ])
#' options(op)
#' }
aei_compare <- function(release_a, release_b,
                        source = c("claude_ai", "1p_api"),
                        variant = c("raw", "enriched"),
                        by = NULL,
                        value_col = "value",
                        use_cache = TRUE) {
  source  <- match.arg(source)
  variant <- match.arg(variant)
  release_a_id <- .aei_resolve_release(release_a)
  release_b_id <- .aei_resolve_release(release_b)
  if (identical(release_a_id, release_b_id)) {
    cli::cli_abort("Cannot compare a release with itself ({.val {release_a_id}}).")
  }
  a <- aei_index(release_a_id, source = source, variant = variant, use_cache = use_cache)
  b <- aei_index(release_b_id, source = source, variant = variant, use_cache = use_cache)
  a <- .aei_latest_window(a, release_a_id)
  b <- .aei_latest_window(b, release_b_id)
  if (is.null(by)) {
    by <- .aei_compare_by(names(a), names(b))
  }
  missing_a <- setdiff(c(by, value_col), names(a))
  missing_b <- setdiff(c(by, value_col), names(b))
  if (length(missing_a) || length(missing_b)) {
    cli::cli_abort(c(
      "Join keys not present in both releases.",
      "i" = "Missing in {.val {release_a_id}}: {.val {missing_a}}",
      "i" = "Missing in {.val {release_b_id}}: {.val {missing_b}}",
      "i" = "Wide-format and long-format releases cannot be compared directly."
    ))
  }
  a_sub <- a[, c(by, value_col), drop = FALSE]
  b_sub <- b[, c(by, value_col), drop = FALSE]
  names(a_sub)[length(by) + 1L] <- "value_a"
  names(b_sub)[length(by) + 1L] <- "value_b"
  out <- merge(a_sub, b_sub, by = by, all = FALSE)
  out$delta <- out$value_b - out$value_a
  out$pct_change <- ifelse(out$value_a == 0, NA_real_,
                           (out$value_b - out$value_a) / out$value_a * 100)
  rownames(out) <- NULL
  flags <- .aei_comparability_pair(release_a_id, release_b_id, source)
  .aei_comparability_inform(flags, release_a_id, release_b_id, source)
  new_aei_tbl(out, list(
    endpoint      = "compare",
    release       = paste(release_a_id, release_b_id, sep = " vs "),
    facet         = paste(variant, source, sep = "/"),
    comparability = flags,
    fetched_at    = Sys.time()
  ))
}

# Pick default join keys from the columns both releases share. The
# candidate sets are the natural composite keys of the long-format and
# monthly AEI schemas. Every long-format release file carries country,
# state and global rows, and repeats cluster names across hierarchy
# levels, so the long key must include geography and level: without
# them the join matches each key to every geography and returned
# millions of cross-matched rows (4.8 million for 2025-09-15 against
# 2026-03-24, against 30,170 true matches).
.aei_compare_by <- function(names_a, names_b) {
  monthly <- c("geo_id", "geo_level", "category_name",
               "hierarchy_level", "metric_id", "node_name")
  long_geo <- c("geo_id", "geography", "facet", "level",
                "variable", "cluster_name")
  long <- c("cluster_name", "facet", "variable")
  shared <- function(keys) all(keys %in% names_a) && all(keys %in% names_b)
  if (shared(monthly)) return(monthly)
  if (shared(long_geo)) return(long_geo)
  if (shared(long)) return(long)
  cli::cli_abort(c(
    "Could not choose default join keys for these releases.",
    "i" = "The releases may use different schemas, which cannot be compared directly.",
    "i" = "Pass {.arg by} explicitly, or use {.fn aei_download} and a hand-written join."
  ))
}

# Monthly-schema releases ship more than one calendar month in a single
# file. Reduce to the most recent date window so that the composite key
# is unique before joining.
.aei_latest_window <- function(x, release_id = "?") {
  if (!"date_start" %in% names(x)) return(x)
  ds <- as.character(x$date_start)
  latest <- max(ds, na.rm = TRUE)
  if (!all(ds == latest, na.rm = TRUE)) {
    cli::cli_inform("Release {.val {release_id}} ships multiple date windows; using {.val {latest}}.")
    x <- x[!is.na(ds) & ds == latest, , drop = FALSE]
  }
  x
}
