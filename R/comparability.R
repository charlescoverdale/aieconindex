#' Check whether Anthropic Economic Index releases are comparable
#'
#' Lists the documented differences in sample and method between
#' releases, so that a change in a metric across releases is not read
#' as a change in usage when it partly reflects a change in what was
#' sampled or how.
#'
#' @details
#' The dated releases are not a consistent time series. Between them
#' Anthropic has changed:
#' \itemize{
#'   \item the plans sampled: Max-plan conversations are in the
#'         `claude_ai` data by the 2026-03-24 release and absent from
#'         2025-09-15, and the sources disagree on 2026-01-15;
#'   \item the model that classifies conversations;
#'   \item the products sampled: Cowork from 2026-06-26;
#'   \item the sample window: a week or so up to 2026-03-24, calendar
#'         months from 2026-06-26;
#'   \item which conversations are left out: those not relevant to an
#'         occupation in 2025-02-10, those flagged by safety checks after
#'         that;
#'   \item the rule that leaves out small geographies or rare tasks, or how
#'         it is described;
#'   \item the edition of O&ast;NET whose tasks are used: 20.1 up to
#'         2026-03-24, 30.2 from 2026-06-26;
#'   \item how a conversation is matched to a task: from 2026-06-26 the
#'         classifier picks one of O&ast;NET's detailed work activities and
#'         then a task within it, in place of a tree of tasks made for the
#'         purpose, and reads much more of each conversation;
#'   \item the list of topics that requests are sorted into: a new one in
#'         each release up to 2026-06-26;
#'   \item the total behind the usage index: every conversation in 2025-09-15,
#'         and only those with a location from 2026-06-26. This alone makes the
#'         index of every country 16 percent lower in the older release;
#'   \item what happens to tasks with too few conversations to publish: from
#'         2025-09-15 to 2026-03-24 they are in the total, as the row
#'         `not_classified`, which is larger for smaller places;
#'   \item the layout of the files.
#' }
#'
#' For each pair of releases, the function compares the fields that
#' apply to `source` and returns one row per field that differs or is
#' undocumented. With more than two releases, releases are sorted by
#' date and each adjacent pair is checked, which is the set of breaks
#' that matter for a panel built from those releases.
#'
#' A field is `"undocumented"` when neither the release's documentation
#' nor its report states it for at least one of the two releases
#' (including releases published after this package version was built).
#' Undocumented is not the same as unchanged: check the release's
#' `data_documentation.md`, found with [aei_files()] and read with
#' [aei_download()]. The
#' first two releases have no such file, so theirs come from the reports.
#'
#' A field is `"conflicting"` when Anthropic's own sources disagree for
#' at least one of the releases. The one known case is the 2026-01-15
#' release: its data documentation describes the November 2025
#' Claude.ai sample as Free and Pro, while the January 2026 report
#' describes the same sample as Free, Pro and Max. The Max-plan entry
#' therefore falls at either the 2025-09-15 to 2026-01-15 transition or
#' the 2026-01-15 to 2026-03-24 one, and both are flagged.
#'
#' The classifier model is the model Anthropic used to assign
#' conversations to tasks and interaction modes. It is documented for
#' 2025-02-10 (Claude 3.5 Sonnet), 2025-03-27 (Claude 3.7 Sonnet),
#' 2025-09-15 (Claude Sonnet 4), 2026-01-15 (Claude Sonnet 4.5) and the
#' versioned series `v1.0` (Claude Sonnet 4.6, every month) and not
#' stated for 2026-03-24 or 2026-06-26. It is not the `model` column of
#' [aei_releases()], the headline model of the report, which is not
#' compared.
#'
#' The first-party API is covered from 2025-09-15, so earlier releases
#' cannot be compared for `source = "1p_api"`.
#'
#' **The versioned monthly series.** A versioned release such as
#' `"v1.0"` can be compared with the dated releases. Anthropic states
#' that data from the dated releases is not directly comparable with the
#' versioned series, so the `series` field is always flagged between
#' them; `v1.0` also re-issues April and May 2026 with values that
#' differ from the 2026-06-26 release.
#'
#' Within a version, pass `months` instead of `releases` to check months
#' of [aei_panel()] against each other. Months are sorted and each
#' adjacent pair is checked against the changes Anthropic documents for
#' the version. For `v1.0` these are:
#' \itemize{
#'   \item April and May 2024: fewer conversations could be located, so the
#'         shares of countries may be too low (`claude_ai`);
#'   \item April 2026: a new sampling method and a new format of transcript
#'         for the classifier (`claude_ai`). The Cowork part of `claude_ai`,
#'         `claude_code` and `1p_api` begin partway through the month;
#'   \item August 2026: some automated background calls left out (`1p_api`);
#'   \item September 2026: a subset of long sessions added (Cowork and
#'         `claude_code`);
#'   \item October 2026: chat and Cowork sampled together (`claude_ai`).
#' }
#' A lasting change is flagged for the pair of months it falls between;
#' a one-off month is flagged for any pair that includes it. The list was
#' made from the README of the version. There is a warning for months
#' published since this version of the package was built.
#'
#' @param releases A character vector of two or more release
#'   identifiers: dated releases (see [aei_files()]) or versions such as
#'   `"v1.0"`. Leave `NULL` when passing `months`.
#' @param source Character. One of `"claude_ai"` (the default),
#'   `"1p_api"`, or `"claude_code"`. Only the fields that apply to that
#'   source are checked. `"claude_code"` is in the versioned series only.
#' @param months Months of the versioned monthly series to check against
#'   each other, as `"YYYY-MM"`, `"YYYY-MM-DD"` or `Date` values. The
#'   series starts in April 2024 for `"claude_ai"` and in April 2026 for the
#'   other two sources.
#' @param version The version `months` refer to: `"v1.0"` or `"latest"`
#'   (the default).
#'
#' @return An [aei_tbl] with one row per flagged field and columns
#'   `release_a`, `release_b`, `field`, `label`, `value_a`, `value_b`,
#'   `status`, and `note`. Between releases, `status` is `"differs"`,
#'   `"conflicting"`, or `"undocumented"`. Between months, `release_a`
#'   and `release_b` name the version and month (`"v1.0 2026-05"`),
#'   `value_a` and `value_b` are `NA`, and `status` is the type of
#'   change: `"break"` (from that month on), `"partial"` (a series, or part
#'   of one, starts partway through the month) or `"caveat"` (that month
#'   only). A table with zero rows means no documented differences.
#'
#' @family analysis
#' @export
#' @examples
#' # What changed between two releases
#' aei_comparability(c("2026-03-24", "2026-06-26"))
#'
#' # The breaks in a panel of three country releases
#' aei_comparability(c("2025-09-15", "2026-01-15", "2026-03-24"))
#'
#' # The dated June 2026 release against the versioned series
#' aei_comparability(c("2026-06-26", "v1.0"))
#'
#' # Months of the versioned series: May against October 2026
#' aei_comparability(months = c("2026-05", "2026-10"), version = "v1.0")
aei_comparability <- function(releases = NULL,
                              source = c("claude_ai", "1p_api", "claude_code"),
                              months = NULL, version = "latest") {
  source <- .aei_choice(source, c("claude_ai", "1p_api", "claude_code"), "source")
  if (!is.null(months)) {
    if (!is.null(releases)) {
      cli::cli_abort("Pass {.arg releases} or {.arg months}, not both.")
    }
    return(.aei_comparability_months(months, source, version))
  }
  if (!is.character(releases) || length(releases) < 2L || anyNA(releases)) {
    cli::cli_abort(c(
      "{.arg releases} must name at least two releases.",
      "i" = "For example {.code c(\"2026-03-24\", \"2026-06-26\")}. For months, use {.arg months}."
    ), call = NULL)
  }
  folder <- releases[releases %in% .aei_folders]
  if (length(folder)) {
    cli::cli_abort("{.val {folder[1L]}} is a folder of other tables, not a release.", call = NULL)
  }
  ids <- unique(vapply(releases, .aei_resolve_release, character(1L),
                       any_folder = TRUE, USE.NAMES = FALSE))
  if (length(ids) < 2L) {
    cli::cli_abort("{.arg releases} must name at least two different releases.")
  }
  if (identical(source, "claude_code") && !all(.aei_is_versioned(ids))) {
    cli::cli_abort(c(
      "{.val claude_code} is a source of the versioned series only.",
      "i" = "Compare it across versions, or use {.arg months}."
    ))
  }
  if (identical(source, "1p_api")) {
    none <- ids[!.aei_is_versioned(ids)]
    none <- none[vapply(none, function(id) identical(.aei_release_schema(id), "wide"), NA)]
    if (length(none)) {
      cli::cli_abort(c(
        "{.val {none}} {?has/have} no first-party API data.",
        "i" = "They start with {.val release_2025_09_15}."
      ), class = "aei_error_not_available")
    }
  }
  ids <- ids[.aei_release_order(ids)]
  pairs <- lapply(seq_len(length(ids) - 1L), function(i) {
    .aei_comparability_pair(ids[i], ids[i + 1L], source)
  })
  out <- do.call(rbind, pairs)
  rownames(out) <- NULL
  new_aei_tbl(out, list(
    endpoint   = "comparability",
    release    = paste(ids, collapse = ", "),
    facet      = source,
    fetched_at = Sys.time()
  ))
}

# What a row of a release's usage table is. The monthly series has the
# layout of the June 2026 release.
.aei_layout_name <- function(id) {
  switch(.aei_release_schema(id),
    wide = "One row per task",
    long = "One row per place, facet, variable and cluster",
    monthly = , versioned = "One row per month, place, category, metric and node",
    NA_character_
  )
}

# Order release ids oldest to newest: dated releases by date, then
# versioned releases by version number (every version post-dates the
# dated releases).
.aei_release_order <- function(ids) {
  ver <- .aei_is_versioned(ids)
  num <- rep(NA_real_, length(ids))
  num[!ver] <- as.numeric(.aei_release_id_date(ids[!ver]))
  if (any(ver)) {
    v <- numeric_version(sub("^v", "", ids[ver]))
    num[ver] <- 1e6 + rank(v, ties.method = "first")
  }
  order(num, na.last = FALSE)
}

# Check months of a versioned release against each other.
.aei_comparability_months <- function(months, source, version) {
  version <- .aei_resolve_version(version)
  m <- sort(.aei_months(months, "months"))
  if (length(m) < 2L) {
    cli::cli_abort("{.arg months} must name at least two different months.")
  }
  .aei_check_known_months(version, m, source)
  pairs <- lapply(seq_len(length(m) - 1L), function(i) {
    b <- .aei_breaks_between(version, source, m[i], m[i + 1L])
    data.frame(
      release_a = rep(paste(version, substr(m[i], 1L, 7L)), nrow(b)),
      release_b = rep(paste(version, substr(m[i + 1L], 1L, 7L)), nrow(b)),
      field     = b$field,
      label     = b$label,
      value_a   = rep(NA_character_, nrow(b)),
      value_b   = rep(NA_character_, nrow(b)),
      status    = b$type,
      note      = if (nrow(b)) paste0(substr(b$month, 1L, 7L), ": ", b$note)
                  else character(0L),
      stringsAsFactors = FALSE
    )
  })
  out <- do.call(rbind, pairs)
  rownames(out) <- NULL
  new_aei_tbl(out, list(
    endpoint   = "comparability",
    release    = paste(version, paste(substr(m, 1L, 7L), collapse = ", ")),
    facet      = source,
    fetched_at = Sys.time()
  ))
}

# Compare the comparability fields of two resolved release ids for one
# source. Returns a plain data frame (possibly with zero rows).
.aei_comparability_pair <- function(id_a, id_b, source,
                                    known = .aei_known_releases,
                                    fields = .aei_comparability_fields,
                                    versions = .aei_known_versions) {
  fields <- fields[fields$source %in% c("both", source), , drop = FALSE]
  value_of <- function(id, field) {
    if (identical(field, "schema")) return(.aei_layout_name(id))
    if (identical(field, "series")) return(.aei_release_series(id))
    row <- if (.aei_is_versioned(id)) {
      versions[versions$version == id, , drop = FALSE]
    } else {
      known[known$release_id == id, , drop = FALSE]
    }
    if (nrow(row) == 0L || !field %in% names(row)) return(NA_character_)
    as.character(row[[field]][1L])
  }
  value_a <- vapply(fields$field, function(f) value_of(id_a, f), character(1L))
  value_b <- vapply(fields$field, function(f) value_of(id_b, f), character(1L))
  undocumented <- is.na(value_a) | is.na(value_b) |
    value_a == "unknown" | value_b == "unknown"
  conflict_tag <- "^Conflicting sources:"
  conflicting <- !undocumented &
    (grepl(conflict_tag, value_a) | grepl(conflict_tag, value_b))
  differs <- !undocumented & !conflicting & value_a != value_b
  keep <- undocumented | conflicting | differs
  status <- ifelse(undocumented, "undocumented",
                   ifelse(conflicting, "conflicting", "differs"))
  note <- ifelse(undocumented,
                 "Not stated for at least one release; comparability cannot be confirmed.",
                 ifelse(conflicting,
                        paste("Anthropic's sources disagree for at least one release, so this may have changed.",
                              fields$note),
                        fields$note))
  if ("series" %in% fields$field) {
    i <- which(fields$field == "series")
    note[i] <- .aei_series_note(id_a, id_b)
  }
  data.frame(
    release_a = rep(id_a, sum(keep)),
    release_b = rep(id_b, sum(keep)),
    field     = fields$field[keep],
    label     = fields$label[keep],
    value_a   = unname(value_a[keep]),
    value_b   = unname(value_b[keep]),
    status    = status[keep],
    note      = note[keep],
    stringsAsFactors = FALSE
  )
}

# The note for a change of series: dated releases against a version
# name the months the version re-issued; two versions point to the
# changelog.
.aei_series_note <- function(id_a, id_b) {
  ver <- .aei_is_versioned(c(id_a, id_b))
  if (all(ver)) {
    return("A new version revises months already published or changes how the data are produced; see the changelog in the version README.")
  }
  v <- c(id_a, id_b)[ver][1L]
  re <- .aei_series_breaks_tbl[.aei_series_breaks_tbl$version == v &
                               .aei_series_breaks_tbl$type == "reissued", ,
                               drop = FALSE]
  out <- "Anthropic states that data from the dated releases is not directly comparable with the versioned monthly series."
  if (nrow(re)) {
    months <- format(as.Date(re$month), "%B %Y")
    out <- paste0(out, " ", v, " also re-issues ",
                  paste(unique(months), collapse = " and "), " for ",
                  paste(unique(re$source), collapse = " and "),
                  ", so values for those months differ from the dated releases.")
  }
  out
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

# The list of changes above runs to the last month of the newest release known
# when the package was built. A later month may have changes that are not on
# it, and an empty answer would read as "nothing changed".
.aei_months_unknown <- function(version, months) {
  known <- .aei_known_versions[.aei_known_versions$version == version, ]
  if (nrow(known) == 0L) return(months)
  months[as.Date(months) > max(known$data_through)]
}

.aei_check_known_months <- function(version, months, source) {
  first <- if (source == "claude_ai") c("2024-04-01", "April 2024") else c("2026-04-01", "April 2026")
  if (min(months) < first[1L]) {
    cli::cli_abort("The monthly series for {.val {source}} starts in {first[2L]}, so {.arg months} cannot be earlier.",
                   call = NULL)
  }
  new <- substr(.aei_months_unknown(version, months), 1L, 7L)
  if (length(new)) {
    cli::cli_warn(c(
      "This version of the package does not know what changed in {.val {new}}.",
      "i" = "Read the list of changes in {.code aei_download(\"{version}\", \"README.md\")}."
    ), class = "aei_warning_unknown_changes")
  }
  invisible(NULL)
}

# Breaks for one version, optionally one source and a month window
# ("YYYY-MM-01" bounds, inclusive).
.aei_breaks_in <- function(version, source = NULL, from = NULL, to = NULL,
                           tbl = .aei_series_breaks_tbl) {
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
