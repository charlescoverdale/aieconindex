#' Documented breaks in the versioned monthly panel
#'
#' Lists the months in which Anthropic documents a change in how a
#' source of the versioned monthly panel was sampled or scoped, so that a
#' month-on-month change is not read as a change in usage when it partly
#' reflects a change in measurement. The dates suit plot shading; for
#' regression dummies see [aei_break_dummies()].
#'
#' @details
#' Each row is one documented change. `type` is one of:
#' \itemize{
#'   \item `"break"`: sampling or scope changed from that month on.
#'   \item `"partial"`: the series, or part of it, starts partway through
#'         that month.
#'   \item `"caveat"`: values for that month are affected (for example by
#'         lower geolocation coverage) without a lasting change.
#'   \item `"reissued"`: the month was rebuilt in this version, so its
#'         values differ from an earlier release. This matters only when
#'         comparing with the dated releases.
#' }
#' For `v1.0` the changes are: lower geolocation coverage in April and
#' May 2024 (`claude_ai`); a new `claude_ai` sampling method and
#' classifier transcript format in April 2026, when `claude_code`,
#' `1p_api` and the Cowork share of `claude_ai` also begin partway
#' through the month; April and May 2026 re-issued for `claude_ai`;
#' automated background calls dropped from `1p_api` in August 2026;
#' long-running sessions added to Cowork and `claude_code` in September
#' 2026; and chat and Cowork sampled together from October 2026.
#'
#' The table is transcribed from the version README ("Changelog" and
#' "Known Issues and Limitations") and bundled with the package. For a
#' version published after this package was built, the function returns
#' no rows and says so; read that version's README with
#' `aei_download(version, "README.md")`.
#'
#' `date_start` is the first day of the affected month and `date_end`
#' the first day of the next, matching [aei_panel()]. Draw a lasting
#' break as a vertical line at `date_start`, and shade one-off months
#' from `date_start` to `date_end`.
#'
#' @param version A version such as `"v1.0"`, or `"latest"` (the
#'   default).
#' @param source Optional source to keep: `"claude_ai"`, `"claude_code"`,
#'   or `"1p_api"`. `NULL` (the default) returns all.
#' @param month Optional months, as in [aei_panel()]: only changes
#'   within their range are returned. Pass the `date_start` column of a
#'   panel to get the changes that fall inside it.
#'
#' @return An [aei_tbl] with columns `version`, `source`, `date_start`,
#'   `date_end` (both `Date`), `type`, `field`, `label`, and `note`.
#'
#' @family analysis
#' @export
#' @examples
#' aei_breaks("v1.0")
#' aei_breaks("v1.0", source = "claude_ai", month = c("2026-06", "2026-10"))
aei_breaks <- function(version = "latest", source = NULL, month = NULL) {
  version <- .aei_resolve_version(version)
  if (!is.null(source)) {
    source <- match.arg(source, c("claude_ai", "claude_code", "1p_api"))
  }
  months <- .aei_months(month)
  out <- .aei_breaks_in(version, source = source,
                        from = if (length(months)) min(months),
                        to = if (length(months)) max(months))
  new_aei_tbl(.aei_breaks_as_dates(out), list(
    endpoint   = "breaks",
    release    = version,
    facet      = source,
    fetched_at = Sys.time()
  ))
}

#' Add break dummies to a monthly panel
#'
#' Adds one 0/1 column per documented change in measurement to a panel
#' read with [aei_panel()], for use as controls in a regression.
#'
#' @details
#' A lasting `"break"` gets a step dummy, 1 from the month of the break
#' on. A `"partial"` or `"caveat"` month gets a pulse dummy, 1 in that
#' month only. Columns are named for the type and month, such as
#' `break_2026_10` or `caveat_2024_04`. `"reissued"` months are left out
#' by default: re-issue matters when comparing with a dated release, not
#' within the panel. See [aei_breaks()] for the changes themselves.
#'
#' @param x A data frame with a `date_start` column (`Date` or
#'   `"YYYY-MM-DD"`), usually from [aei_panel()].
#' @param types Character vector of break types to add. Defaults to
#'   `c("break", "partial", "caveat")`.
#' @param version,source The version and source the panel was read from.
#'   Taken from `x` when it came from [aei_panel()].
#'
#' @return `x` with the dummy columns added.
#'
#' @family analysis
#' @export
#' @examples
#' panel <- data.frame(date_start = seq(as.Date("2026-01-01"),
#'                                      as.Date("2026-10-01"), by = "month"),
#'                     value = 1:10)
#' aei_break_dummies(panel, version = "v1.0", source = "claude_ai")
aei_break_dummies <- function(x, types = c("break", "partial", "caveat"),
                              version = NULL, source = NULL) {
  if (!is.data.frame(x) || !"date_start" %in% names(x)) {
    cli::cli_abort("{.arg x} must be a data frame with a {.field date_start} column.")
  }
  types <- match.arg(types, c("break", "partial", "caveat", "reissued"),
                     several.ok = TRUE)
  q <- attr(x, "aei_query")
  version <- version %||% q$version
  source <- source %||% q$facet
  if (is.null(version) || is.null(source)) {
    cli::cli_abort(c(
      "Could not tell which version and source {.arg x} was read from.",
      "i" = "Pass {.arg version} and {.arg source}."
    ))
  }
  version <- .aei_resolve_version(version)
  source <- match.arg(source, c("claude_ai", "claude_code", "1p_api"))
  months <- format(as.Date(substr(as.character(x$date_start), 1L, 10L)),
                   "%Y-%m-01")
  b <- .aei_breaks_in(version, source = source)
  b <- b[b$type %in% types, , drop = FALSE]
  for (i in seq_len(nrow(b))) {
    name <- paste0(b$type[i], "_", gsub("-", "_", substr(b$month[i], 1L, 7L)))
    if (name %in% names(x)) next
    x[[name]] <- if (identical(b$type[i], "break")) {
      as.integer(months >= b$month[i])
    } else {
      as.integer(months == b$month[i])
    }
  }
  x
}

# Documented changes within each versioned release, transcribed from the
# version README ("Changelog" and "Known Issues and Limitations"),
# checked 2026-12-19. month is the first day of the affected month.
.aei_series_breaks_tbl <- data.frame(
  version = "v1.0",
  month = c("2024-04-01", "2024-05-01",
            "2026-04-01", "2026-04-01", "2026-04-01", "2026-04-01",
            "2026-04-01", "2026-05-01",
            "2026-08-01", "2026-09-01", "2026-09-01", "2026-10-01"),
  source = c("claude_ai", "claude_ai",
             "claude_ai", "claude_ai", "claude_code", "1p_api",
             "claude_ai", "claude_ai",
             "1p_api", "claude_ai", "claude_code", "claude_ai"),
  type = c("caveat", "caveat",
           "break", "partial", "partial", "partial",
           "reissued", "reissued",
           "break", "break", "break", "break"),
  field = c("geolocation", "geolocation",
            "sampling_method", "cowork_start", "series_start", "series_start",
            "reissue", "reissue",
            "api_scope", "session_scope", "session_scope", "products_sampling"),
  label = c("Geolocation coverage", "Geolocation coverage",
            "Sampling method", "Cowork coverage", "Series start", "Series start",
            "Re-issued month", "Re-issued month",
            "API traffic scope", "Session scope", "Session scope",
            "Chat and Cowork sampling"),
  note = c(
    "A smaller share of conversations could be located, so country usage_pct may be lower than expected.",
    "A smaller share of conversations could be located, so country usage_pct may be lower than expected.",
    "The sampling method and the format of transcripts shown to the classifier changed.",
    "The Cowork share begins partway through the month.",
    "The series begins partway through the month.",
    "The series begins partway through the month.",
    "Rebuilt and re-issued in v1.0, so values differ from the 2026-06-26 release.",
    "Rebuilt and re-issued in v1.0, so values differ from the 2026-06-26 release.",
    "Some automated background calls made by Anthropic's systems are no longer included.",
    "Cowork adds a subset of long-running sessions that cross midnight UTC, and chats can continue as Cowork sessions.",
    "Adds a subset of long-running sessions that cross midnight UTC.",
    "Chat and Cowork are sampled together, reflecting the unified Claude experience."
  ),
  stringsAsFactors = FALSE
)

# Breaks for one version, optionally one source and a month window
# ("YYYY-MM-01" bounds, inclusive).
.aei_breaks_in <- function(version, source = NULL, from = NULL, to = NULL,
                           tbl = .aei_series_breaks_tbl) {
  if (!version %in% tbl$version) {
    cli::cli_inform(c(
      "No breaks are bundled for {.val {version}}, which was published after this aieconindex version was built.",
      "i" = "Read its README with {.code aei_download({.val {version}}, {.val README.md})}."
    ))
  }
  out <- tbl[tbl$version == version, , drop = FALSE]
  if (!is.null(source)) out <- out[out$source == source, , drop = FALSE]
  if (!is.null(from))   out <- out[out$month >= from, , drop = FALSE]
  if (!is.null(to))     out <- out[out$month <= to, , drop = FALSE]
  rownames(out) <- NULL
  out
}

# The bundled table with months as Date columns, as returned to users.
.aei_breaks_as_dates <- function(b) {
  start <- as.Date(b$month)
  y <- as.integer(substr(b$month, 1L, 4L))
  m <- as.integer(substr(b$month, 6L, 7L))
  end <- as.Date(sprintf("%04d-%02d-01", ifelse(m == 12L, y + 1L, y),
                         ifelse(m == 12L, 1L, m + 1L)))
  data.frame(version = b$version, source = b$source,
             date_start = start, date_end = end, type = b$type,
             field = b$field, label = b$label, note = b$note,
             stringsAsFactors = FALSE)
}

# Breaks relevant to comparing month a with month b of the same
# version: lasting breaks and partial months after the earlier month up
# to the later one, plus caveats and partial months on either month.
# Re-issued months are left out: every month of a version is on the same
# footing, and re-issue matters only against a dated release.
.aei_breaks_between <- function(version, source, month_a, month_b,
                                tbl = .aei_series_breaks_tbl) {
  lo <- min(month_a, month_b)
  hi <- max(month_a, month_b)
  all <- .aei_breaks_in(version, source, tbl = tbl)
  lasting <- all$type %in% c("break", "partial") & all$month > lo & all$month <= hi
  on_month <- all$type %in% c("caveat", "partial") &
    all$month %in% c(month_a, month_b)
  out <- all[lasting | on_month, , drop = FALSE]
  out <- out[!duplicated(out), , drop = FALSE]
  rownames(out) <- NULL
  out
}

# Message listing breaks, class aei_comparability_message.
.aei_breaks_inform <- function(breaks, version, source) {
  if (is.null(breaks) || nrow(breaks) == 0L) return(invisible(NULL))
  lines <- sprintf("%s (%s): %s", substr(breaks$month, 1L, 7L),
                   breaks$type, breaks$note)
  lines <- gsub("\\}", "}}", gsub("\\{", "{{", lines))
  cli::cli_inform(
    c(
      "These months of {.val {version}} / {.val {source}} touch documented changes in measurement:",
      stats::setNames(lines, rep("!", length(lines))),
      "i" = "See {.fn aei_breaks}."
    ),
    class = "aei_comparability_message"
  )
  invisible(NULL)
}
