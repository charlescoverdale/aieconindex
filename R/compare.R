#' Compare two dated releases
#'
#' Matches the same figure in two dated releases and returns both values
#' and the change. To compare months of the monthly series, use
#' [aei_compare_months()].
#'
#' @details
#' The function reads both releases with [aei_index()] and keeps the rows
#' found in both. When `by` is `NULL` (the default) it matches on every
#' column that identifies a row:
#' \itemize{
#'   \item 2025-02-10 and 2025-03-27: `task_name`.
#'   \item 2025-09-15 to 2026-03-24: `geo_id`, `geography`, `facet`,
#'         `level`, `variable` and `cluster_name`.
#' }
#' Releases with different layouts cannot be compared, and 2026-06-26 is
#' the only one of its kind among the dated releases.
#'
#' **Pick a variable before ranking changes.** From 2025-09-15 the tables
#' hold counts and percentages in one `value` column, so the largest
#' `delta` is nearly always a count. Filter on `variable` first, as in the
#' example.
#'
#' **Rows in one release only are left out**, including tasks and places
#' that passed Anthropic's minimum size in one release and not the other.
#' Request clusters were built again between 2025-09-15 and 2026-01-15, so
#' hardly any `facet == "request"` rows match across those two; from
#' 2026-01-15 to 2026-03-24 a little over half of the most detailed ones
#' do.
#'
#' **US states.** The 2025-09-15 release calls California `"CA"` and later
#' ones `"US-CA"`. They are matched, and the result uses the later form.
#'
#' **Differences in method.** Releases that share a layout can still
#' differ in what was sampled and how. Max-plan conversations, for
#' example, are in the 2026-03-24 release and not in 2025-09-15, and the
#' classifier changed between 2025-09-15 and 2026-01-15, so a comparison
#' across them mixes changes in use with changes in measurement. The
#' documented differences are listed in a message of class
#' `aei_comparability_message` and stored in
#' `attr(x, "aei_query")$comparability`. See [aei_comparability()] for the
#' fields checked; silence the message with [suppressMessages()].
#'
#' `pct_change` is `(value_b - value_a) / value_a * 100`, and `NA` where
#' `value_a` is zero.
#'
#' @param release_a,release_b Release identifiers. See [aei_files()].
#'   `release_a` is treated as the baseline.
#' @param source Character. Either `"claude_ai"` or `"1p_api"`.
#' @param variant Character. `"raw"` (the default). The enriched table
#'   exists for one release only, so there is nothing to compare it with.
#' @param by Character vector of columns to match on, or `NULL` (the
#'   default) to use the ones above. Together they must identify a row in
#'   each release.
#' @param value_col Character. Name of the number column to compare. `NULL`
#'   (the default) means `"value"`, or `"pct"` for the first two releases.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @references
#' Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
#' Evidence from Millions of Claude Conversations. arXiv:2503.04761.
#' \url{https://arxiv.org/abs/2503.04761}
#'
#' @return An [aei_tbl] with the matching columns plus `value_a`,
#'   `value_b`, `delta` (`value_b - value_a`), and `pct_change`, sorted by
#'   the matching columns.
#'
#' @family analysis
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' # Which tasks gained most after the launch of Claude 3.7 Sonnet?
#' try({
#'   d <- aei_compare("2025-02-10", "2025-03-27")
#'   d <- d[d$task_name != "none", ]
#'   head(d[order(-d$delta), c("task_name", "value_a", "value_b")], 3)
#' })
#' options(op)
#' }
#' @examplesIf interactive()
#' # Task shares worldwide, August 2025 and February 2026 (downloads 117 MB)
#' d <- aei_compare("2025-09-15", "2026-03-24")
#' world <- d[d$geo_id == "GLOBAL" & d$variable == "onet_task_pct", ]
#' head(world[order(-abs(world$delta)), c("cluster_name", "value_a", "value_b")])
aei_compare <- function(release_a, release_b,
                        source = c("claude_ai", "1p_api"),
                        variant = c("raw", "enriched"),
                        by = NULL,
                        value_col = NULL,
                        use_cache = TRUE) {
  source  <- match.arg(source)
  variant <- match.arg(variant)
  release_a_id <- .aei_resolve_release(release_a)
  release_b_id <- .aei_resolve_release(release_b)
  if (identical(release_a_id, release_b_id)) {
    cli::cli_abort("Cannot compare a release with itself ({.val {release_a_id}}).")
  }
  schemas <- c(.aei_release_schema(release_a_id), .aei_release_schema(release_b_id))
  if (schemas[1L] != schemas[2L] && is.null(by)) {
    cli::cli_abort(c(
      "{.val {release_a_id}} and {.val {release_b_id}} have different layouts and cannot be compared.",
      "i" = "Releases that share a layout: 2025-02-10 and 2025-03-27; 2025-09-15, 2026-01-15 and 2026-03-24.",
      "i" = "For April 2024 onwards on one basis, use {.fn aei_panel}."
    ), class = "aei_error_not_comparable")
  }
  a <- aei_index(release_a_id, source = source, variant = variant, use_cache = use_cache)
  b <- aei_index(release_b_id, source = source, variant = variant, use_cache = use_cache)
  a <- .aei_common_places(.aei_latest_window(a, release_a_id))
  b <- .aei_common_places(.aei_latest_window(b, release_b_id))
  if (is.null(by)) by <- .aei_compare_by(names(a), names(b))
  if (is.null(value_col)) value_col <- if ("value" %in% names(a)) "value" else "pct"
  out <- .aei_compare_join(a, b, by, value_col, release_a_id, release_b_id)
  flags <- .aei_comparability_pair(release_a_id, release_b_id, source)
  .aei_comparability_inform(flags, release_a_id, release_b_id, source)
  new_aei_tbl(out, list(
    endpoint      = "compare",
    release       = paste(release_a_id, release_b_id, sep = " vs "),
    facet         = source,
    comparability = flags,
    fetched_at    = Sys.time()
  ))
}

# Match two usage tables on `by`, one row to one row.
.aei_compare_join <- function(a, b, by, value_col, id_a = "a", id_b = "b") {
  missing_a <- setdiff(c(by, value_col), names(a))
  missing_b <- setdiff(c(by, value_col), names(b))
  if (length(missing_a) || length(missing_b)) {
    lines <- c(
      if (length(missing_a)) sprintf("Not in %s: %s.", id_a, paste(missing_a, collapse = ", ")),
      if (length(missing_b)) sprintf("Not in %s: %s.", id_b, paste(missing_b, collapse = ", "))
    )
    cli::cli_abort(c("These columns are not in both releases.",
                     stats::setNames(lines, rep("x", length(lines)))))
  }
  a <- as.data.frame(a)[, c(by, value_col), drop = FALSE]
  b <- as.data.frame(b)[, c(by, value_col), drop = FALSE]
  if (!is.numeric(a[[value_col]]) || !is.numeric(b[[value_col]])) {
    cli::cli_abort("{.arg value_col} must be a number column.")
  }
  # A key that repeats would pair every copy with every other copy.
  repeats <- c(sum(duplicated(a[by])), sum(duplicated(b[by])))
  if (any(repeats > 0L)) {
    cli::cli_abort(c(
      "The {.arg by} columns do not identify a row: they repeat in {.val {c(id_a, id_b)[repeats > 0L]}}.",
      "i" = "Add columns to {.arg by}, or leave it out to use the full set."
    ))
  }
  names(a)[length(by) + 1L] <- "value_a"
  names(b)[length(by) + 1L] <- "value_b"
  out <- merge(a, b, by = by, all = FALSE)
  out <- out[do.call(order, c(unname(as.list(out[by])), list(method = "radix"))), ,
             drop = FALSE]
  out$delta <- out$value_b - out$value_a
  out$pct_change <- ifelse(out$value_a == 0, NA_real_,
                           (out$value_b - out$value_a) / out$value_a * 100)
  rownames(out) <- NULL
  out
}

# Put US states under one name. 2025-09-15 has geography "state_us" and
# "CA"; from 2026-01-15 it is "country-state" and "US-CA". The rows for a
# state's total also carry the level's name in `facet`.
.aei_common_places <- function(x) {
  if (!all(c("geography", "geo_id") %in% names(x))) return(x)
  old <- x$geography == "state_us"
  if (!any(old)) return(x)
  x$geo_id[old] <- paste0("US-", x$geo_id[old])
  x$geography[old] <- "country-state"
  if ("facet" %in% names(x)) x$facet[old & x$facet == "state_us"] <- "country-state"
  x
}

# Pick default join keys from the columns both releases share: the
# columns that identify a row in each layout. Long-format files carry
# country, state and global rows, and repeat cluster names across
# hierarchy levels, so geography and level must be in the key.
.aei_compare_by <- function(names_a, names_b) {
  keys <- list(
    # Node names repeat (a few O*NET tasks share one text); ids do not.
    monthly = c("geo_id", "geo_level", "category_name", "hierarchy_level",
                "metric_id", "node_external_id"),
    long = c("geo_id", "geography", "facet", "level", "variable", "cluster_name"),
    wide = "task_name"
  )
  for (k in keys) if (all(k %in% names_a) && all(k %in% names_b)) return(k)
  cli::cli_abort(c(
    "Could not choose columns to match these releases on.",
    "i" = "Pass {.arg by}, or read both with {.fn aei_index} and join them by hand."
  ))
}

# A release can ship more than one calendar month in a single file.
# Reduce to the most recent date window so that the key is unique.
.aei_latest_window <- function(x, release_id = "?") {
  if (!"date_start" %in% names(x)) return(x)
  ds <- as.character(x$date_start)
  latest <- max(ds, na.rm = TRUE)
  if (!all(ds == latest, na.rm = TRUE)) {
    cli::cli_inform("Release {.val {release_id}} holds several months; using the one that starts {.val {latest}}.")
    x <- x[!is.na(ds) & ds == latest, , drop = FALSE]
  }
  x
}
