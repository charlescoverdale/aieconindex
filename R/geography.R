#' Filter a dated release to country or subregion rows
#'
#' Reads the usage table of a dated release, from 2025-09-15 on, and keeps
#' the countries, US states or subregions, for all countries or the ones
#' named. For the monthly series published since December 2026, use the
#' `geo_id` and `geo_level` arguments of [aei_panel()].
#'
#' @details
#' **What each release holds.** The 2025-09-15 release has countries and
#' US states, and is read from its enriched table, which adds the
#' per-capita index and usage tiers. The 2026-01-15 and 2026-03-24
#' releases have countries and the subregions of every country, as counts
#' and percentages only. The 2026-06-26 release has countries and
#' subregions with the metrics of the monthly series, for April and May
#' 2026.
#'
#' **Codes.** `geo_id` is returned as Anthropic published it:
#' \itemize{
#'   \item 2025-09-15: three-letter country codes (`"GBR"`) and two-letter
#'         state codes (`"CA"`).
#'   \item 2026-01-15 and 2026-03-24: two-letter country codes (`"GB"`)
#'         and ISO 3166-2 subregion codes (`"US-CA"`, `"GB-ENG"`).
#'   \item 2026-06-26: three-letter country codes and ISO 3166-2 subregion
#'         codes.
#' }
#' The `country` argument takes either form of country code and works in
#' every release.
#'
#' In releases up to 2026-03-24, conversations whose place could not be
#' told, or was withheld, are counted under a `geo_id` of
#' `"not_classified"`, or one such as `"ZA-not_classified"` within a
#' country. They are returned with the rest: leave them out before ranking
#' places.
#'
#' The first-party API has no country data in any release.
#'
#' Rows from different releases are not a consistent panel: the plans,
#' products, sample window and suppression rule behind them have changed.
#' Run [aei_comparability()] on the releases before stacking them.
#'
#' @param release A release identifier. See [aei_files()]. Defaults to
#'   `"latest"`, the newest dated release.
#' @param source Character. Only `"claude_ai"` has geographic data;
#'   `"1p_api"` gives an error that says so.
#' @param geography Character. One of `"country"`, `"state_us"` (US states)
#'   or `"subregion"` (the subregions of every country, from 2026-01-15).
#' @param country Optional ISO 3166-1 country codes, two or three letters,
#'   in either case (`"GBR"` or `"gb"`). With `geography = "subregion"`,
#'   the subregions of those countries are returned. `NULL` (the default)
#'   returns every row at the requested level.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @references
#' Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
#' Evidence from Millions of Claude Conversations. arXiv:2503.04761.
#' \url{https://arxiv.org/abs/2503.04761}
#'
#' @return An [aei_tbl] containing the geographic rows of the usage
#'   table. See [aei_index()] for the columns.
#'
#' @family core data
#' @export
#' @examplesIf interactive()
#' # Downloads 26 MB
#' uk <- aei_geography("2025-09-15", country = "GBR")
#' uk[uk$variable == "usage_per_capita_index", c("geo_id", "value")]
#'
#' # The four nations of the UK, February 2026 (downloads 99 MB)
#' nations <- aei_geography("2026-03-24", geography = "subregion",
#'                          country = "GBR")
#' nations[nations$variable == "usage_pct", c("geo_id", "value")]
aei_geography <- function(release = "latest",
                          source = c("claude_ai", "1p_api"),
                          geography = c("country", "state_us", "subregion"),
                          country = NULL,
                          use_cache = TRUE) {
  source    <- match.arg(source)
  geography <- match.arg(geography)
  if (!is.null(country)) .aei_country_codes(country)
  release_id <- .aei_resolve_release(release)
  if (identical(source, "1p_api")) {
    cli::cli_abort(c(
      "The first-party API data have no geography: every release gives global figures only.",
      "i" = "Read them with {.fn aei_index} or {.fn aei_panel}."
    ), class = "aei_error_not_available")
  }
  if (identical(.aei_release_schema(release_id), "wide")) {
    cli::cli_abort(c(
      "Release {.val {release_id}} does not contain geographic data.",
      "i" = "Countries were introduced in {.val release_2025_09_15}."
    ), class = "aei_error_not_available")
  }
  if (identical(geography, "subregion") && identical(release_id, .aei_enriched_release)) {
    cli::cli_abort(c(
      "Release {.val {release_id}} has US states and no other subregions.",
      "i" = "Use {.code geography = \"state_us\"}, or a release from {.val 2026-01-15} on."
    ), class = "aei_error_not_available")
  }
  variant <- if (identical(release_id, .aei_enriched_release)) "enriched" else "raw"
  usage <- aei_index(release_id, source = source, variant = variant,
                     use_cache = use_cache)
  out <- .aei_geography_filter(usage, geography, country, release_id)
  rownames(out) <- NULL
  new_aei_tbl(out, list(
    endpoint   = "geography",
    release    = release_id,
    facet      = paste(source, geography, sep = "/"),
    country    = if (!is.null(country)) paste(country, collapse = ","),
    source_url = attr(usage, "aei_query")$source_url,
    fetched_at = Sys.time()
  ))
}

# Filter a usage table to the requested geographic level, dispatching
# on whichever geographic schema the table carries. Split out from
# aei_geography() so the logic can be tested without downloading the
# (large) usage tables.
.aei_geography_filter <- function(df, geography, country, release_id = "?") {
  id <- as.character(df$geo_id)
  us <- grepl("^US-", id)
  if ("geo_level" %in% names(df)) {
    # From 2026-06-26: geo_level, with ISO 3166-2 subregion codes.
    keep <- switch(geography,
      country   = df$geo_level == "country",
      state_us  = df$geo_level == "subregion" & us,
      subregion = df$geo_level == "subregion"
    )
  } else if ("geography" %in% names(df)) {
    # 2025-09-15 has "state_us" rows ("CA"); 2026-01-15 and 2026-03-24
    # have "country-state" rows with ISO 3166-2 codes ("US-CA").
    keep <- switch(geography,
      country   = df$geography == "country",
      state_us  = df$geography == "state_us" | (df$geography == "country-state" & us),
      subregion = df$geography == "country-state"
    )
  } else {
    cli::cli_abort(c(
      "The table for release {.val {release_id}} has no {.field geography} or {.field geo_level} column.",
      "i" = "The layout may have changed; list the files with {.code aei_files(\"{release_id}\")}."
    ))
  }
  if (!is.null(country)) {
    codes <- .aei_country_codes(country)
    in_country <- if (identical(geography, "country")) {
      id %in% c(codes$iso2, codes$iso3)
    } else {
      # State codes without a country ("CA") are in the US.
      home <- ifelse(grepl("-", id), sub("-.*$", "", id), "US")
      home %in% codes$iso2
    }
    keep <- keep & in_country
    found <- if (identical(geography, "country")) {
      codes$iso2 %in% id[keep] | codes$iso3 %in% id[keep]
    } else {
      codes$iso2 %in% unique(home[keep])
    }
    if (any(!found)) {
      cli::cli_warn(c(
        "Release {.val {release_id}} has no {geography} rows for {.val {codes$asked[!found]}}.",
        "i" = "Places with too few conversations are not published."
      ), class = "aei_warning_no_rows")
    }
  }
  df[keep, , drop = FALSE]
}
