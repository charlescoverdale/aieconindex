#' Fetch the versioned monthly Anthropic Economic Index series
#'
#' From December 2026 the Anthropic Economic Index is published as a
#' versioned monthly series (`v1.0` onwards). Each release carries the
#' full history, so the newest release is the only one needed. This
#' function fetches one source file of a versioned release and,
#' optionally, filters it while reading so that only the requested rows
#' are held in memory.
#'
#' @details
#' A versioned release lives in a `v<major>.<minor>` directory on
#' Hugging Face with one CSV per source and a `manifest.json` listing
#' the release month, the last date covered, each file's SHA-256 and
#' row count, and the schema. A version directory is updated in place
#' each month; the version only changes when the methodology does. The
#' package reads the manifest on each call (once per session), caches
#' each file under its release month, and verifies the SHA-256 of a
#' fresh download against the manifest when the 'digest' package is
#' installed.
#'
#' The `claude_ai` file of `v1.0` is about 1.9 GB (15 million rows),
#' `1p_api` about 150 MB and `claude_code` about 90 MB. With no filters
#' the whole file is read into memory. With any filter the file is read
#' in chunks and only matching rows are kept, which keeps memory use
#' low but still reads the whole file once.
#'
#' Sources: `"claude_ai"` (Claude chat and Cowork, from April 2024,
#' global, country and subregion rows), `"claude_code"` (user-initiated
#' Claude Code sessions, from April 2026, global only) and `"1p_api"`
#' (first-party API excluding Claude Code, from April 2026, global
#' only).
#'
#' Months within the series are not all comparable: Anthropic documents
#' changes to sampling and scope in April, August, September and
#' October 2026, and re-issued April and May 2026 with values that
#' differ from the 2026-06-26 release. When the requested months touch
#' a documented break, a message of class `aei_comparability_message`
#' lists them; they are also stored in `attr(x, "aei_query")$breaks`.
#' See [aei_series_breaks()].
#'
#' Values are shares or averages of sampled usage within a source,
#' geography and month. They do not measure total usage or its growth.
#'
#' @param release A versioned release such as `"v1.0"`, or `"latest"`
#'   (the default).
#' @param source Character. One of `"claude_ai"`, `"claude_code"`, or
#'   `"1p_api"`.
#' @param geo_level,geo_id Optional character vectors to keep only these
#'   geography levels (`"global"`, `"country"`, `"subregion"`) or
#'   geography ids (`"GLOBAL"`, ISO 3166-1 alpha-3 such as `"GBR"`, or
#'   ISO 3166-2 such as `"US-CA"`).
#' @param category Optional character vector of `category_name` values
#'   (`"overall"`, `"onet"`, `"request"`, `"soc_occupation"`).
#' @param hierarchy_level Optional integer vector of hierarchy levels.
#' @param metric Optional character vector of `metric_id` values, for
#'   example `"usage_pct"` or `"use_case_work_pct"`.
#' @param from,to Optional first and last month to keep, as `"YYYY-MM"`,
#'   `"YYYY-MM-DD"`, or a `Date`. Matched on `date_start`.
#' @param use_cache Logical. If `TRUE` (the default), use the local
#'   cache when present.
#'
#' @return An [aei_tbl] with the columns of the release schema
#'   (`date_start`, `date_end`, `geo_id`, `geo_level`, `category_name`,
#'   `hierarchy_level`, `metric_id`, `value`, `node_name`,
#'   `node_external_id`). `node_external_id` is kept as character.
#'
#' @family core data
#' @export
#' @examples
#' \dontrun{
#' # Downloads about 90 MB on first use
#' code <- aei_series("v1.0", source = "claude_code",
#'                    category = "overall")
#'
#' # The monthly share of UK Claude.ai conversations that are for work
#' # (downloads about 1.9 GB on first use, then reads from the cache)
#' uk <- aei_series(source = "claude_ai", geo_id = "GBR",
#'                  category = "overall", metric = "use_case_work_pct")
#' uk[order(uk$date_start), c("date_start", "value")]
#' }
aei_series <- function(release = "latest",
                       source = c("claude_ai", "claude_code", "1p_api"),
                       geo_level = NULL, geo_id = NULL, category = NULL,
                       hierarchy_level = NULL, metric = NULL,
                       from = NULL, to = NULL, use_cache = TRUE) {
  source <- match.arg(source)
  version <- .aei_resolve_versioned(release)
  filters <- .aei_series_filters(geo_level = geo_level, geo_id = geo_id,
                                 category_name = category,
                                 hierarchy_level = hierarchy_level,
                                 metric_id = metric,
                                 from = from, to = to)
  .aei_series_read(version, source, filters, use_cache = use_cache,
                   endpoint = "series")
}

#' Documented breaks within the versioned monthly series
#'
#' Lists the months in which Anthropic documents a change to how a
#' source of the versioned series was sampled or scoped, so that a
#' month-on-month change is not read as a change in usage when it
#' partly reflects a change in measurement.
#'
#' @details
#' Each row is one documented change. `type` is one of:
#' \itemize{
#'   \item `"break"`: sampling or scope changed from that month on.
#'   \item `"partial"`: the series or part of it starts partway through
#'         that month.
#'   \item `"caveat"`: values for that month are affected (for example
#'         lower geolocation coverage) without a lasting change.
#'   \item `"reissued"`: the month was rebuilt in this version, so its
#'         values differ from an earlier release.
#' }
#' The table is transcribed from the release README ("Known Issues and
#' Limitations" and "Changelog") and is bundled with the package. For a
#' version published after this package was built, the function
#' returns no rows and says so; read that version's README with
#' [aei_download()].
#'
#' @param release A versioned release such as `"v1.0"`, or `"latest"`
#'   (the default).
#' @param source Optional source to filter to: `"claude_ai"`,
#'   `"claude_code"`, or `"1p_api"`. `NULL` (the default) returns all.
#' @param from,to Optional first and last month to keep, as `"YYYY-MM"`,
#'   `"YYYY-MM-DD"`, or a `Date`.
#'
#' @return An [aei_tbl] with columns `version`, `month`, `source`,
#'   `type`, and `note`.
#'
#' @family analysis
#' @export
#' @examples
#' aei_series_breaks("v1.0")
#' aei_series_breaks("v1.0", source = "claude_ai", from = "2026-06")
aei_series_breaks <- function(release = "latest", source = NULL,
                              from = NULL, to = NULL) {
  version <- .aei_resolve_versioned(release)
  if (!is.null(source)) {
    source <- match.arg(source, c("claude_ai", "claude_code", "1p_api"))
  }
  out <- .aei_breaks_in(version, source = source,
                        from = .aei_month(from), to = .aei_month(to))
  new_aei_tbl(out, list(
    endpoint   = "series_breaks",
    release    = version,
    facet      = source,
    fetched_at = Sys.time()
  ))
}

#' Compare two months of the versioned monthly series
#'
#' Month-on-month diff of every metric in one source of a versioned
#' release, with the documented breaks between the two months flagged.
#' Because each versioned release carries the full history, this is
#' the natural comparison for the series; [aei_compare()] compares the
#' legacy dated releases.
#'
#' @details
#' Rows are matched on the release's primary key without the month:
#' `geo_level`, `geo_id`, `category_name`, `hierarchy_level`,
#' `node_external_id`, and `metric_id`. Cells published in only one of
#' the two months are dropped. The filters are applied while reading,
#' so narrowing by geography, category or metric keeps memory use low.
#'
#' Breaks are flagged when they fall after `month_a` and on or before
#' `month_b`; caveats and re-issues are flagged when they fall on
#' either month. Flags are reported in a message of class
#' `aei_comparability_message` and stored in
#' `attr(x, "aei_query")$breaks`.
#'
#' Pct-change is `(value_b - value_a) / value_a * 100` and is `NA`
#' where `value_a` is zero.
#'
#' @inheritParams aei_series
#' @param month_a,month_b The baseline and comparison months, as
#'   `"YYYY-MM"`, `"YYYY-MM-DD"`, or a `Date`.
#'
#' @return An [aei_tbl] with the key columns plus `node_name`,
#'   `value_a`, `value_b`, `delta`, and `pct_change`.
#'
#' @family analysis
#' @export
#' @examples
#' \dontrun{
#' # Work share of conversations by country, May vs October 2026
#' # (downloads about 1.9 GB on first use). Prints a message: the
#' # sampling of chat and Cowork changed in between.
#' d <- aei_compare_months("2026-05", "2026-10", source = "claude_ai",
#'                         geo_level = "country", category = "overall",
#'                         metric = "use_case_work_pct")
#' head(d[order(-abs(d$delta)), ])
#' }
aei_compare_months <- function(month_a, month_b, release = "latest",
                               source = c("claude_ai", "claude_code", "1p_api"),
                               geo_level = NULL, geo_id = NULL,
                               category = NULL, hierarchy_level = NULL,
                               metric = NULL, use_cache = TRUE) {
  source <- match.arg(source)
  ma <- .aei_month(month_a)
  mb <- .aei_month(month_b)
  if (is.null(ma) || is.null(mb)) {
    cli::cli_abort("{.arg month_a} and {.arg month_b} must both be supplied.")
  }
  if (identical(ma, mb)) {
    cli::cli_abort("Cannot compare a month with itself ({.val {ma}}).")
  }
  version <- .aei_resolve_versioned(release)
  filters <- .aei_series_filters(geo_level = geo_level, geo_id = geo_id,
                                 category_name = category,
                                 hierarchy_level = hierarchy_level,
                                 metric_id = metric)
  filters$months <- c(ma, mb)
  df <- .aei_series_read(version, source, filters, use_cache = use_cache,
                         endpoint = "compare_months", inform = FALSE)
  key <- c("geo_level", "geo_id", "category_name", "hierarchy_level",
           "node_external_id", "metric_id")
  a <- df[df$date_start == ma, c(key, "node_name", "value"), drop = FALSE]
  b <- df[df$date_start == mb, c(key, "value"), drop = FALSE]
  if (nrow(a) == 0L || nrow(b) == 0L) {
    cli::cli_abort(c(
      "No rows for {.val {if (nrow(a) == 0L) ma else mb}} in {.val {version}} / {.val {source}} with these filters.",
      "i" = "Check the months covered with {.code aei_series()} or the manifest's {.field data_through}."
    ))
  }
  names(a)[names(a) == "value"] <- "value_a"
  names(b)[names(b) == "value"] <- "value_b"
  out <- merge(a, b, by = key, all = FALSE, sort = FALSE)
  out$delta <- out$value_b - out$value_a
  out$pct_change <- ifelse(out$value_a == 0, NA_real_,
                           (out$value_b - out$value_a) / out$value_a * 100)
  rownames(out) <- NULL
  flags <- .aei_breaks_between(version, source, ma, mb)
  .aei_breaks_inform(flags, version, source)
  q <- attr(df, "aei_query")
  new_aei_tbl(out, list(
    endpoint     = "compare_months",
    release      = version,
    data_release = q$data_release,
    facet        = paste(source, paste(ma, mb, sep = " vs "), sep = "/"),
    breaks       = flags,
    source_url   = q$source_url,
    fetched_at   = Sys.time()
  ))
}

# ---------------------------------------------------------------------
# Internals
# ---------------------------------------------------------------------

# Versioned release directories look like "v1.0", "v1.1", "v2.0".
.aei_is_versioned <- function(ids) {
  grepl("^v\\d+\\.\\d+$", ids)
}

# Order release ids oldest to newest: dated legacy releases by date,
# then versioned releases by version number (all versioned releases
# post-date the legacy ones).
.aei_release_order <- function(ids) {
  ver <- .aei_is_versioned(ids)
  d <- .aei_release_id_date(ids)
  num <- suppressWarnings(numeric_version(ifelse(ver, sub("^v", "", ids), "0.0")))
  rank_ver <- rank(num, ties.method = "first")
  key <- ifelse(ver, 1e6 + rank_ver, as.numeric(d))
  order(key, na.last = FALSE)
}

# Resolve a release argument that must point at a versioned release.
.aei_resolve_versioned <- function(release) {
  id <- .aei_resolve_release(release)
  if (!.aei_is_versioned(id)) {
    cli::cli_abort(c(
      "Release {.val {id}} is a dated legacy release, not part of the versioned monthly series.",
      "i" = "Use {.fn aei_index} or {.fn aei_geography} for legacy releases, or pass {.val latest} or {.val v1.0}."
    ))
  }
  id
}

# Normalise a month argument to "YYYY-MM-01" (the form of date_start).
.aei_month <- function(x) {
  if (is.null(x)) return(NULL)
  if (length(x) != 1L) cli::cli_abort("Months must be single values.")
  if (inherits(x, "Date")) return(format(x, "%Y-%m-01"))
  x <- as.character(x)
  if (grepl("^\\d{4}-\\d{2}$", x)) return(paste0(x, "-01"))
  if (grepl("^\\d{4}-\\d{2}-\\d{2}$", x)) return(paste0(substr(x, 1L, 7L), "-01"))
  cli::cli_abort("Could not parse month {.val {x}}; use {.val YYYY-MM}.")
}

# Collect the non-NULL filters into a named list.
.aei_series_filters <- function(geo_level = NULL, geo_id = NULL,
                                category_name = NULL, hierarchy_level = NULL,
                                metric_id = NULL, from = NULL, to = NULL) {
  f <- list(geo_level = geo_level, geo_id = geo_id,
            category_name = category_name,
            hierarchy_level = if (!is.null(hierarchy_level)) as.integer(hierarchy_level),
            metric_id = metric_id,
            from = .aei_month(from), to = .aei_month(to))
  f[!vapply(f, is.null, logical(1L))]
}

# Logical index of rows in `df` that pass every filter.
.aei_apply_filters <- function(df, filters) {
  keep <- rep(TRUE, nrow(df))
  for (col in intersect(names(filters),
                        c("geo_level", "geo_id", "category_name",
                          "hierarchy_level", "metric_id"))) {
    keep <- keep & df[[col]] %in% filters[[col]]
  }
  if (!is.null(filters$from))   keep <- keep & df$date_start >= filters$from
  if (!is.null(filters$to))     keep <- keep & df$date_start <= filters$to
  if (!is.null(filters$months)) keep <- keep & df$date_start %in% filters$months
  keep
}

# Column classes of the versioned schema. node_external_id must stay
# character (O*NET element ids such as "4.A.1.a.1" and SOC codes).
.aei_series_classes <- c(
  date_start = "character", date_end = "character", geo_id = "character",
  geo_level = "character", category_name = "character",
  hierarchy_level = "integer", metric_id = "character", value = "numeric",
  node_name = "character", node_external_id = "character"
)

# Read a versioned-series CSV, filtering in chunks when any filter is
# set. na.strings is "" so that a literal "NA" in a text column (for
# example a node name) is not turned into a missing value.
.aei_read_series_csv <- function(path, filters = list(), chunk_rows = 500000L) {
  header <- names(utils::read.csv(path, nrows = 1L, check.names = FALSE,
                                  encoding = "UTF-8"))
  classes <- unname(.aei_series_classes[header])
  classes[is.na(classes)] <- "character"
  read_args <- list(colClasses = classes, check.names = FALSE,
                    stringsAsFactors = FALSE, na.strings = "",
                    encoding = "UTF-8")
  if (length(filters) == 0L) {
    return(do.call(utils::read.csv, c(list(path), read_args)))
  }
  con <- file(path, open = "r", encoding = "UTF-8")
  on.exit(close(con), add = TRUE)
  readLines(con, n = 1L)
  pieces <- list()
  repeat {
    chunk <- tryCatch(
      do.call(utils::read.csv,
              c(list(con, header = FALSE, nrows = chunk_rows,
                     col.names = header), read_args)),
      error = function(e) {
        if (grepl("no lines available", conditionMessage(e))) NULL
        else stop(e)
      }
    )
    if (is.null(chunk) || nrow(chunk) == 0L) break
    pieces[[length(pieces) + 1L]] <- chunk[.aei_apply_filters(chunk, filters), ,
                                           drop = FALSE]
    if (nrow(chunk) < chunk_rows) break
  }
  if (length(pieces) == 0L) {
    empty <- do.call(utils::read.csv,
                     c(list(text = paste(header, collapse = ","), header = TRUE),
                       read_args))
    return(empty)
  }
  out <- do.call(rbind, pieces)
  rownames(out) <- NULL
  out
}

# Fetch, verify and read one source file of a versioned release.
.aei_series_read <- function(version, source, filters, use_cache = TRUE,
                             endpoint = "series", inform = TRUE) {
  manifest <- .aei_manifest(version)
  relpath <- paste0(source, ".csv")
  info <- manifest$files[[relpath]]
  if (is.null(info)) {
    cli::cli_abort(c(
      "Release {.val {version}} has no {.file {relpath}}.",
      "i" = "Files in this release: {.file {names(manifest$files)}}"
    ))
  }
  data_release <- manifest$release %||% "unknown"
  cache_id <- paste(version, data_release, sep = "/")
  dest <- .aei_cache_path(cache_id, relpath)
  fresh <- !(use_cache && file.exists(dest) && file.info(dest)$size > 0)
  if (fresh && !is.null(info$rows) && info$rows > 2e6) {
    cli::cli_inform("{.file {relpath}} has {format(info$rows, big.mark = ',')} rows; the first download may take a while and is cached for reuse.")
  }
  path <- .aei_fetch_file(version, relpath, use_cache = use_cache,
                          cache_id = cache_id)
  if (fresh) .aei_verify_sha256(path, info$sha256, relpath)
  df <- .aei_read_series_csv(path, filters)
  breaks <- .aei_breaks_in(version, source,
                           from = filters$from %||% if (!is.null(filters$months)) min(filters$months),
                           to   = filters$to   %||% if (!is.null(filters$months)) max(filters$months))
  if (inform && nrow(breaks) > 0L) {
    cli::cli_inform(
      c("The months read from {.val {version}} / {.val {source}} include {nrow(breaks)} documented change{?s} in measurement.",
        "i" = "See {.code attr(x, \"aei_query\")$breaks} or {.fn aei_series_breaks}."),
      class = "aei_comparability_message"
    )
  }
  new_aei_tbl(df, list(
    endpoint     = endpoint,
    release      = version,
    data_release = data_release,
    facet        = source,
    breaks       = breaks,
    source_url   = .aei_resolve_url(version, relpath),
    fetched_at   = Sys.time()
  ))
}

# Verify a downloaded file against the manifest's SHA-256 when the
# 'digest' package is available. A mismatch usually means the version
# directory was updated between reading the manifest and downloading.
.aei_verify_sha256 <- function(path, expected, relpath) {
  if (is.null(expected) || !requireNamespace("digest", quietly = TRUE)) {
    return(invisible(NA))
  }
  actual <- digest::digest(path, algo = "sha256", file = TRUE)
  if (!identical(tolower(actual), tolower(expected))) {
    unlink(path)
    cli::cli_abort(c(
      "SHA-256 of {.file {relpath}} does not match the release manifest; the download was discarded.",
      "i" = "The release may have been updated while downloading. Try again."
    ))
  }
  invisible(TRUE)
}

# Read the manifest of a versioned release. Fetched once per session;
# the last copy is kept in the cache so offline use still works.
.aei_manifest <- function(version) {
  key <- paste0("manifest_", version)
  if (!is.null(.aei_live_cache[[key]])) return(.aei_live_cache[[key]])
  dest <- .aei_cache_path(version, "manifest.json")
  url <- .aei_resolve_url(version, "manifest.json")
  tmp <- tempfile(fileext = ".json")
  on.exit(unlink(tmp), add = TRUE)
  ok <- tryCatch({
    resp <- httr2::req_perform(.aei_request(url), path = tmp)
    httr2::resp_status(resp) < 400L
  }, error = function(e) FALSE)
  if (ok) {
    file.copy(tmp, dest, overwrite = TRUE)
  } else if (file.exists(dest)) {
    cli::cli_inform("Could not reach Hugging Face; using the cached manifest for {.val {version}}.")
  } else {
    cli::cli_abort(c(
      "Could not read the manifest for release {.val {version}} at {.url {url}}.",
      "i" = "Check your internet connection or try again later."
    ))
  }
  m <- jsonlite::fromJSON(dest, simplifyVector = FALSE)
  .aei_live_cache[[key]] <- m
  m
}

# Documented changes within each versioned release, transcribed from
# the release README ("Changelog" and "Known Issues and Limitations"),
# checked 2026-12-16. month is the first day of the affected month.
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
  note = c(
    "A smaller share of conversations could be located, so country usage_pct may be lower than expected.",
    "A smaller share of conversations could be located, so country usage_pct may be lower than expected.",
    "Sampling method and the transcript format shown to the classifier changed.",
    "The Cowork share begins partway through the month.",
    "The series begins partway through the month.",
    "The series begins partway through the month.",
    "Rebuilt and re-issued in v1.0; values differ from the 2026-06-26 release.",
    "Rebuilt and re-issued in v1.0; values differ from the 2026-06-26 release.",
    "Stops including some automated background calls made by Anthropic's systems.",
    "Cowork adds a subset of long-running sessions that cross midnight UTC, and chats can continue as Cowork sessions.",
    "Adds a subset of long-running sessions that cross midnight UTC.",
    "Chat and Cowork are sampled together, reflecting the unified Claude experience."
  ),
  stringsAsFactors = FALSE
)

# Breaks for one version, optionally one source and a month window.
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

# Breaks relevant to comparing month a with month b: lasting breaks
# and partial months after the earlier month up to the later one, plus
# caveats and re-issues on either month.
.aei_breaks_between <- function(version, source, month_a, month_b,
                                tbl = .aei_series_breaks_tbl) {
  lo <- min(month_a, month_b)
  hi <- max(month_a, month_b)
  all <- .aei_breaks_in(version, source, tbl = tbl)
  lasting <- all$type %in% c("break", "partial") & all$month > lo & all$month <= hi
  on_month <- all$type %in% c("caveat", "reissued", "partial") &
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
      "i" = "See {.fn aei_series_breaks}."
    ),
    class = "aei_comparability_message"
  )
  invisible(NULL)
}
