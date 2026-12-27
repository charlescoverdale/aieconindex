#' How concentrated is usage?
#'
#' Computes the Herfindahl-Hirschman Index (HHI), the share of the largest
#' N (CR4 by default) and Shannon entropy from a column of shares: how
#' concentrated is Claude usage across tasks, occupations or countries?
#'
#' @details
#' Three measures are returned:
#'
#' \itemize{
#'   \item \strong{HHI}: the sum of squared shares. Percentages (0 to 100)
#'     give an index from 0 to 10,000, proportions (0 to 1) one from 0 to 1.
#'   \item \strong{CR_n}: the sum of the n largest shares, in the units
#'     supplied.
#'   \item \strong{Entropy}: Shannon entropy in bits, from the shares
#'     rescaled to sum to one. It is largest, `log2(n)`, when all n shares
#'     are equal.
#' }
#'
#' **Rows that are not categories.** The usage tables up to 2026-03-24
#' count some conversations under `"not_classified"` (filtered for privacy,
#' or not classified) and `"none"` (no task applies). In the UK they are 29
#' per cent of conversations in the 2025-09-15 release, and counting them
#' as two very large tasks makes the HHI twelve times too high. They are
#' left out by default, with a message. Rows are left out when a name or
#' place column (`cluster_name`, `node_name`, `task_name` or `geo_id`)
#' holds one of the `exclude` labels, unless every row does: tables of
#' totals carry one label throughout.
#'
#' **Rows that do not sum to 100.** Once those rows are gone, or when `x` is
#' a subset, the shares no longer sum to 100 and the HHI and CR_n
#' understate concentration among the rows supplied. Set `rescale = TRUE`
#' to rescale them to 100 first; entropy is the same either way. Shares
#' that sum to more than 100 usually mean that `x` mixes several
#' variables, months, places or hierarchy levels, and give a warning.
#'
#' Rows with missing, zero or negative shares are dropped.
#'
#' @param x A `data.frame` (or [aei_tbl]) with a column of shares.
#' @param share_col Character. Name of the share column. Defaults to
#'   `"value"` if present, otherwise `"pct"`.
#' @param group_cols Optional character vector of grouping columns. If
#'   supplied, returns one row of metrics per group.
#' @param top_n Whole number. The n for the CR_n share. Default 4.
#' @param rescale Logical. If `TRUE`, rescale the shares to sum to 100
#'   (within each group) before computing the HHI and CR_n. Default
#'   `FALSE`.
#' @param exclude Character vector of labels to leave out, or `NULL` to keep
#'   every row.
#'
#' @references
#' Hirschman, A. O. (1964). "The Paternity of an Index". \emph{The
#' American Economic Review}, 54(5), 761-762.
#'
#' Shannon, C. E. (1948). "A Mathematical Theory of Communication".
#' \emph{Bell System Technical Journal}, 27(3), 379-423.
#' \doi{10.1002/j.1538-7305.1948.tb01338.x}
#'
#' @return A `data.frame` with columns `n` (number of non-zero shares),
#'   `hhi`, `cr_n` (named after `top_n`, e.g. `cr_4`), `entropy_bits`,
#'   `entropy_max_bits` (`log2(n)`), and `entropy_normalised`
#'   (`entropy_bits / entropy_max_bits`, from 0 to 1). When `group_cols` is
#'   supplied, the grouping columns come first.
#'
#' @family analysis
#' @export
#' @examples
#' aei_concentration(data.frame(value = c(40, 30, 20, 10)))
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' # Did usage become more spread out between the first two releases?
#' try({
#'   first <- aei_index("2025-02-10")
#'   second <- aei_index("2025-03-27")
#'   rbind(aei_concentration(first), aei_concentration(second))
#' })
#' options(op)
#' }
#' @examplesIf interactive()
#' # Across O*NET tasks in the UK, August 2025 (downloads 26 MB)
#' uk <- aei_geography("2025-09-15", country = "GBR")
#' uk_tasks <- uk[uk$variable == "onet_task_pct", ]
#' aei_concentration(uk_tasks, rescale = TRUE)
aei_concentration <- function(x,
                              share_col = NULL,
                              group_cols = NULL,
                              top_n = 4L,
                              rescale = FALSE,
                              exclude = c("not_classified", "none")) {
  if (!is.data.frame(x)) {
    cli::cli_abort("`x` must be a data.frame. Got {.cls {class(x)[1L]}}.")
  }
  if (is.null(share_col)) {
    share_col <- if ("value" %in% names(x)) "value"
                 else if ("pct" %in% names(x)) "pct"
                 else NULL
    if (is.null(share_col)) {
      cli::cli_abort(c(
        "Could not find a share column.",
        "i" = "Pass {.arg share_col} explicitly."
      ))
    }
  }
  if (!is.character(share_col) || length(share_col) != 1L) {
    cli::cli_abort("{.arg share_col} must be one column name.")
  }
  if (!share_col %in% names(x)) {
    cli::cli_abort("Column {.val {share_col}} not found in {.field x}.")
  }
  if (!is.numeric(x[[share_col]])) {
    cli::cli_abort("Column {.val {share_col}} is not numeric.")
  }
  if (!is.numeric(top_n) || length(top_n) != 1L || is.na(top_n) ||
      top_n < 1 || top_n != round(top_n)) {
    cli::cli_abort("{.arg top_n} must be a whole number of 1 or more.")
  }
  miss <- setdiff(group_cols, names(x))
  if (length(miss)) {
    cli::cli_abort("Group column(s) not found: {.val {miss}}")
  }
  x <- as.data.frame(x)
  x <- .aei_drop_unclassified(x, share_col, exclude, rescale)
  one <- function(sub) .aei_concentration_one(sub[[share_col]], top_n = top_n,
                                              rescale = rescale)
  if (length(group_cols)) {
    # Groups in the order they first appear
    g <- do.call(paste, c(unname(as.list(x[group_cols])), sep = "\r"))
    parts <- split(x, factor(g, levels = unique(g)))
    out <- do.call(rbind, lapply(parts, function(sub) {
      cbind(sub[1L, group_cols, drop = FALSE], one(sub))
    }))
    totals <- vapply(parts, function(sub) .aei_share_total(sub[[share_col]]), 0)
    if (is.null(out)) out <- cbind(x[group_cols], one(x)[0L, ])
    rownames(out) <- NULL
  } else {
    out <- one(x)
    totals <- .aei_share_total(x[[share_col]])
  }
  # Rounding can take a set of shares a little over 100
  if (!isTRUE(rescale) && any(totals > 101)) {
    cli::cli_warn(c(
      "The shares sum to {round(max(totals), 1)}, more than 100.",
      "i" = "{.arg x} may mix several variables, months, places or hierarchy levels, or hold counts. Filter it to one set of shares, or use {.arg group_cols}."
    ), class = "aei_warning_share_total")
  }
  out
}

.aei_share_total <- function(share) sum(share[!is.na(share) & share > 0])

# Leave out rows whose name or place is a label for "not classified".
.aei_drop_unclassified <- function(x, share_col, exclude, rescale = FALSE) {
  if (length(exclude) == 0L || nrow(x) == 0L) return(x)
  drop <- rep(FALSE, nrow(x))
  labels <- character(0L)
  for (col in intersect(c("cluster_name", "node_name", "task_name", "geo_id"), names(x))) {
    v <- as.character(x[[col]])
    # "task::not_classified" in tables of two facets, "ZA-not_classified"
    # for places within a country
    last <- sub("^.*::", "", v)
    if (col == "geo_id") last <- sub("^[A-Z]{2}-", "", last)
    hit <- !is.na(v) & last %in% exclude
    if (!all(hit)) {
      drop <- drop | hit
      labels <- c(labels, last[hit])
    }
  }
  if (any(drop)) {
    labels <- unique(labels)
    cli::cli_inform(c(
      "Left out {sum(drop)} row{?s} that {?is/are} not {?a category/categories} ({.val {labels}}), {round(.aei_share_total(x[[share_col]][drop]), 1)} of the total {round(.aei_share_total(x[[share_col]]), 1)}.",
      "i" = if (!isTRUE(rescale)) "Use {.code rescale = TRUE} for concentration among the rows that remain, or {.code exclude = NULL} to keep them."
    ), class = "aei_message_excluded")
  }
  x[!drop, , drop = FALSE]
}

.aei_concentration_one <- function(share, top_n = 4L, rescale = FALSE) {
  s <- share[!is.na(share) & share > 0]
  if (isTRUE(rescale) && length(s)) s <- s / sum(s) * 100
  if (length(s) == 0L) {
    out <- data.frame(n = 0L, hhi = NA_real_, entropy_bits = NA_real_,
                      entropy_max_bits = NA_real_,
                      entropy_normalised = NA_real_,
                      stringsAsFactors = FALSE)
    out[[paste0("cr_", top_n)]] <- NA_real_
    out <- out[, c("n", "hhi", paste0("cr_", top_n),
                   "entropy_bits", "entropy_max_bits", "entropy_normalised"),
               drop = FALSE]
    return(out)
  }
  s_sorted <- sort(s, decreasing = TRUE)
  cr <- sum(s_sorted[seq_len(min(top_n, length(s_sorted)))])
  hhi <- sum(s ^ 2)
  p <- s / sum(s)
  ent_bits <- -sum(p * log2(p))
  ent_max <- log2(length(s))
  ent_norm <- if (ent_max > 0) ent_bits / ent_max else NA_real_
  out <- data.frame(
    n                  = length(s),
    hhi                = hhi,
    entropy_bits       = ent_bits,
    entropy_max_bits   = ent_max,
    entropy_normalised = ent_norm,
    stringsAsFactors   = FALSE
  )
  out[[paste0("cr_", top_n)]] <- cr
  out[, c("n", "hhi", paste0("cr_", top_n),
          "entropy_bits", "entropy_max_bits", "entropy_normalised"),
      drop = FALSE]
}
