#' Join an Anthropic Economic Index table to your own data
#'
#' Adds the columns of another table to an [aei_tbl], matching on one or
#' more shared columns: for example countries to employment counts from a
#' labour force survey, or occupations to a crosswalk between
#' classifications. The result keeps the record of where the index data
#' came from.
#'
#' @details
#' A thin wrapper over [base::merge()] with four differences:
#' \itemize{
#'   \item the `aei_tbl` class and its `aei_query` attribute are kept;
#'   \item rows stay in the order of `x`;
#'   \item missing keys never match, where `merge()` pairs a missing key
#'         with every other missing key;
#'   \item it warns when no key in `x` is found in `y`, and when `y` repeats a
#'         key, which repeats rows of `x` and so double counts them in a
#'         sum.
#' }
#'
#' **Countries.** Codes have three letters (`"GBR"`) in [aei_panel()], in
#' the 2026-06-26 release and in [aei_geography()] for 2025-09-15, and two
#' (`"GB"`) in the raw tables of 2025-09-15, 2026-01-15 and 2026-03-24. The
#' \pkg{countrycode} package converts between them.
#'
#' **Occupations.** In [aei_panel()], rows with
#' `category_name == "soc_occupation"` have O&ast;NET-SOC codes such as
#' `"15-1252.00"` in `node_external_id` at `hierarchy_level` 0, and SOC
#' major groups such as `"15"` at level 1. The exposure scores that
#' [aei_download()] reads have SOC codes such as `"15-1252"` in `occ_code`. To
#' go from the first to the
#' second take the first seven characters, and add up the shares of the
#' O&ast;NET occupations that then share a code. The dated releases up to
#' 2026-03-24 give no occupation codes. The enriched table of 2025-09-15
#' has shares by major group, by title, where `facet == "soc_occupation"`,
#' and [aei_tasks()] links the text of a task to its occupations.
#'
#' **Tasks.** In [aei_panel()], join on `node_external_id` and not on
#' `node_name`: a few O&ast;NET tasks share the same text.
#'
#' @param x An [aei_tbl] returned by any data-fetching function.
#' @param y A `data.frame` (or `aei_tbl`) to join.
#' @param by Character vector of column names present in both `x` and
#'   `y`. Pass a named vector (e.g. `c(node_external_id = "soc")`) to
#'   join columns with different names, the one in `x` first.
#' @param type One of `"left"` (the default; keep all rows of `x`),
#'   `"inner"` (keep only matched rows), or `"full"` (keep all rows of
#'   both, fill with `NA`).
#' @param suffixes Character vector of length two giving suffixes to
#'   append to overlapping column names.
#'
#' @return An [aei_tbl] with the joined columns: the key columns first,
#'   then the rest of `x` and the rest of `y`.
#'
#' @family analysis
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' # Occupation codes for the exposure scores, and the robot index
#' try({
#'   exposure <- aei_download("labor_market_impacts", "2026_12/job_exposure.csv")
#'   robots <- aei_download("robot_exposure", "robot_exposure_occupations.csv")
#'   robots$occ_code <- substr(robots$onetsoc_code, 1, 7)
#'   # Several O*NET occupations can share a SOC code, so average them first
#'   robots <- aggregate(robot_exposure_index ~ occ_code, robots, mean)
#'   joined <- aei_link(exposure, robots, by = "occ_code")
#'   head(joined, 3)
#' })
#' options(op)
#' }
aei_link <- function(x, y, by,
                     type = c("left", "inner", "full"),
                     suffixes = c(".aei", ".y")) {
  type <- .aei_choice(type, c("left", "inner", "full"), "type")
  if (missing(x) || !inherits(x, "aei_tbl")) {
    cli::cli_abort(c(
      "{.arg x} must be a table returned by this package.",
      "i" = "Join in the other order, or use {.fn merge}, if your own table comes first."
    ), call = NULL)
  }
  if (missing(y) || !is.data.frame(y)) {
    cli::cli_abort("{.arg y} must be a data frame.", call = NULL)
  }
  if (missing(by) || !is.character(by) || length(by) == 0L || anyNA(by) || anyDuplicated(by)) {
    cli::cli_abort(c(
      "{.arg by} must name one or more columns to match on, each once.",
      "i" = "For example {.code by = \"geo_id\"}, or {.code by = c(geo_id = \"iso3\")} if {.arg y} uses another name."
    ), call = NULL)
  }
  if (!is.character(suffixes) || length(suffixes) != 2L || anyNA(suffixes)) {
    cli::cli_abort("{.arg suffixes} must be two pieces of text, such as {.code c(\".aei\", \".y\")}.",
                   call = NULL)
  }
  # c("geo_id", occ_code = "soc"): an unnamed entry has the same name in both
  by_y <- unname(by)
  by_x <- if (is.null(names(by))) by_y else ifelse(nzchar(names(by)), names(by), by_y)
  miss_x <- setdiff(by_x, names(x))
  miss_y <- setdiff(by_y, names(y))
  if (length(miss_x) || length(miss_y)) {
    cli::cli_abort(c(
      "{.arg by} names columns that are not there.",
      if (length(miss_x)) c("x" = "{.arg x} has no {.val {miss_x}}. It has {.val {names(x)}}."),
      if (length(miss_y)) c("x" = "{.arg y} has no {.val {miss_y}}. It has {.val {names(y)}}.")
    ), call = NULL)
  }
  q <- attr(x, "aei_query")
  left <- as.data.frame(x)
  right <- as.data.frame(y)
  left$.aei_x <- seq_len(nrow(left))
  right$.aei_y <- seq_len(nrow(right))
  has_key <- stats::complete.cases(right[by_y])
  join <- function(a, b, all_x, all_y) {
    merge(a, b, by.x = by_x, by.y = by_y, all.x = all_x, all.y = all_y,
          suffixes = suffixes)
  }
  # Rows of y without a key can match nothing. A full join adds them after.
  out <- join(left, right[has_key, , drop = FALSE], type != "inner", type == "full")
  if (type == "full" && any(!has_key)) {
    out <- rbind(out, join(left[0L, , drop = FALSE],
                           right[!has_key, , drop = FALSE], TRUE, TRUE))
  }
  out <- out[order(out$.aei_x, out$.aei_y), , drop = FALSE]
  matched <- !is.na(out$.aei_x) & !is.na(out$.aei_y)
  extra <- sum(duplicated(out$.aei_x[matched]))
  if (nrow(left) > 0L && !any(matched)) {
    cli::cli_warn(c(
      "The join matched nothing: no key in {.arg x} is in {.arg y}.",
      "i" = "Keys in {.arg x} look like {.val {(.aei_key_sample(left, by_x))}}, in {.arg y} like {.val {(.aei_key_sample(right, by_y))}}."
    ), class = "aei_warning_no_match")
  } else if (extra > 0L) {
    cli::cli_warn(c(
      "{.arg y} has repeated keys, so rows of {.arg x} are repeated: {extra} extra row{?s}.",
      "i" = "Adding up a column of {.arg x} would count those rows more than once."
    ), class = "aei_warning_repeated_keys")
  }
  out$.aei_x <- NULL
  out$.aei_y <- NULL
  rownames(out) <- NULL
  q$endpoint <- paste0(q$endpoint %||% "table", "+link")
  q$linked_cols <- setdiff(names(y), by_y)
  new_aei_tbl(out, q)
}

# The first key of a table, to show in a message.
.aei_key_sample <- function(df, by) {
  k <- df[stats::complete.cases(df[by]), by, drop = FALSE]
  if (nrow(k) == 0L) return("(none)")
  paste(vapply(k[1L, , drop = FALSE], as.character, ""), collapse = " / ")
}
