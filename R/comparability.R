#' Check whether Anthropic Economic Index releases are comparable
#'
#' Lists the documented differences in sample and method between
#' releases, so that a change in a metric across releases is not read
#' as a change in usage when it partly reflects a change in what was
#' sampled or how.
#'
#' @details
#' AEI releases are not a consistent time series. Between releases
#' Anthropic has changed which subscription plans are sampled (Max-plan
#' conversations are in the `claude_ai` data by the 2026-03-24 release
#' and absent from 2025-09-15; the sources disagree on 2026-01-15),
#' the model used to classify conversations, which
#' products are sampled (Cowork from 2026-06-26), the length of the
#' sample window (one week up to 2026-03-24, calendar months from
#' 2026-06-26), the rule that suppresses small geographies, and the
#' file schema.
#'
#' For each pair of releases, the function compares the fields that
#' apply to `source` and returns one row per field that differs or is
#' undocumented. With more than two releases, releases are sorted by
#' date and each adjacent pair is checked, which is the set of breaks
#' that matter for a panel built from those releases.
#'
#' A field is `"undocumented"` when the release documentation does not
#' state it for at least one of the two releases (including releases
#' published after this package version was built). Undocumented is
#' not the same as unchanged: check the release's
#' `data_documentation.md` with [aei_files()] and [aei_download()].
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
#' 2025-09-15 (Claude Sonnet 4) and 2026-01-15 (Claude Sonnet 4.5) and
#' not stated for later releases. It differs from the headline model
#' in [aei_releases()], which is not compared.
#'
#' @param releases A character vector of two or more release
#'   identifiers. See [aei_files()].
#' @param source Character. Either `"claude_ai"` or `"1p_api"`. Only the
#'   fields that apply to that source are checked.
#'
#' @return An [aei_tbl] with one row per flagged field and columns
#'   `release_a`, `release_b`, `field`, `label`, `value_a`, `value_b`,
#'   `status` (`"differs"`, `"conflicting"`, or `"undocumented"`), and
#'   `note`. A table
#'   with zero rows means no documented differences.
#'
#' @family analysis
#' @export
#' @examples
#' # Max-plan conversations are in 2026-03-24 but documented as absent
#' # from 2026-01-15
#' aei_comparability(c("2026-01-15", "2026-03-24"))
#'
#' # The breaks in a three-wave country panel
#' aei_comparability(c("2025-09-15", "2026-01-15", "2026-03-24"))
aei_comparability <- function(releases, source = c("claude_ai", "1p_api")) {
  source <- match.arg(source)
  if (!is.character(releases) || length(releases) < 2L) {
    cli::cli_abort("{.arg releases} must be a character vector of at least two releases.")
  }
  ids <- unique(vapply(releases, .aei_resolve_release, character(1L),
                       USE.NAMES = FALSE))
  if (length(ids) < 2L) {
    cli::cli_abort("{.arg releases} must name at least two different releases.")
  }
  ids <- ids[order(.aei_release_id_date(ids))]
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

# Compare the comparability fields of two resolved release ids for one
# source. Returns a plain data frame (possibly with zero rows).
.aei_comparability_pair <- function(id_a, id_b, source,
                                    known = .aei_known_releases,
                                    fields = .aei_comparability_fields) {
  fields <- fields[fields$source %in% c("both", source), , drop = FALSE]
  value_of <- function(id, field) {
    if (identical(field, "schema")) return(.aei_release_schema(id))
    row <- known[known$release_id == id, , drop = FALSE]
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
                 "Not stated in the documentation for at least one release; comparability cannot be confirmed.",
                 ifelse(conflicting,
                        paste("Anthropic's sources disagree for at least one release, so this may have changed.",
                              fields$note),
                        fields$note))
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

# Tell the user, once per aei_compare() call, how two releases differ
# in sample or method. Signals a message of class
# "aei_comparability_message" so it can be muffled selectively.
.aei_comparability_inform <- function(flags, id_a, id_b, source) {
  if (is.null(flags) || nrow(flags) == 0L) return(invisible(NULL))
  na_text <- function(x) ifelse(is.na(x), "not documented", x)
  lines <- sprintf("%s: %s (a) vs %s (b).", flags$label,
                   na_text(flags$value_a), na_text(flags$value_b))
  # cli interprets braces in bullet text; release documentation does not
  # use them, but escape defensively.
  lines <- gsub("\\}", "}}", gsub("\\{", "{{", lines))
  cli::cli_inform(
    c(
      "Releases {.val {id_a}} and {.val {id_b}} are not fully comparable for {.val {source}}:",
      stats::setNames(lines, rep("!", length(lines))),
      "i" = "Changes partly reflect these differences. See {.fn aei_comparability} for details."
    ),
    class = "aei_comparability_message"
  )
  invisible(NULL)
}
