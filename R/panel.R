#' Read the versioned monthly Anthropic Economic Index panel
#'
#' Reads one source of a versioned release of the Anthropic Economic
#' Index: the monthly series, from April 2024, that Anthropic has
#' published since December 2026. Each release carries the full history,
#' so one call returns a panel of months by geography, category and
#' metric. Filters are applied while reading, so one country's series
#' costs little memory.
#'
#' @details
#' **Versions and releases.** A version (`"v1.0"`) is a directory on
#' Hugging Face that Anthropic updates in place each month with a new
#' release (`"2026-10"`, which Anthropic calls `release-2026-10`). The
#' version changes only when Anthropic revises months already published
#' or changes how the data are produced. `version = "latest"` and
#' `release = "latest"` read the newest of each. To reproduce a result,
#' pin both: a pinned release is read from the Hugging Face commit that
#' published it, so it can still be read after the directory has moved
#' on. The version, release and commit read are stored in
#' `attr(x, "aei_query")`.
#'
#' **Verification.** Every downloaded file is checked before it is used.
#' A CSV is checked against the SHA-256 in the release's `manifest.json`,
#' which is bundled with the package for releases known when it was
#' built. Parquet files are checked against the SHA-256 Hugging Face
#' records for them, and their row count and columns against the
#' manifest, so a conversion that lags behind the release is never read.
#' A file that fails is discarded.
#'
#' **Without the internet.** A pinned release that is already in the cache is
#' read from there. For `"latest"`, the newest release in the cache is used,
#' and a message says which one it is and why.
#'
#' **Formats.** The `claude_ai` CSV of `v1.0` is about 1.9 GB (15
#' million rows). Hugging Face also publishes a Parquet conversion of the
#' newest release, about 400 MB for `claude_ai`, which is downloaded
#' instead when the 'arrow' package is installed and filtered without
#' reading the whole file into memory. `format = "auto"` (the default)
#' uses Parquet when 'arrow' is installed and the conversion matches the
#' release, and the CSV otherwise; the CSV is read in chunks, keeping
#' only matching rows. A pinned release that is no longer the newest has
#' no conversion and is read from the CSV. Both formats return the same
#' table. Downloads are cached by version and release.
#'
#' **Sources.** `"claude_ai"` (Claude chat and Cowork, from April 2024,
#' global, country and subregion rows), `"claude_code"` (user-initiated
#' Claude Code sessions, from April 2026, global only) and `"1p_api"`
#' (first-party API excluding Claude Code, from April 2026, global
#' only).
#'
#' **Comparability.** Months within a version are not all comparable.
#' Anthropic documents changes to sampling and scope in April, August,
#' September and October 2026, and lower geolocation coverage in April
#' and May 2024 (re-issued months are not flagged: within a version every
#' month is on the same footing). When the months read include one, a
#' message of class
#' `aei_comparability_message` says so and the changes are stored in
#' `attr(x, "aei_query")$breaks`, a data frame with the dates each change
#' starts and ends. [aei_comparability()] lists them too. Values are shares
#' or averages of sampled usage within a source, geography and month.
#' They do not measure total usage or its growth. For categories other
#' than `"overall"`, also filter to one `hierarchy_level`.
#'
#' @param source Character. One of `"claude_ai"` (the default),
#'   `"claude_code"`, or `"1p_api"`.
#' @param geo_id,geo_level Optional character vectors of geography ids
#'   (`"GLOBAL"`, ISO 3166-1 alpha-3 such as `"GBR"`, or ISO 3166-2 such
#'   as `"US-CA"`) and levels (`"global"`, `"country"`, `"subregion"`)
#'   to keep.
#' @param category_name Optional character vector of categories to keep:
#'   `"overall"` (all conversations together), `"onet"` (O&ast;NET tasks and
#'   work activities), `"request"` (request topics) or `"soc_occupation"`.
#' @param hierarchy_level Optional integer vector of hierarchy levels to
#'   keep, from 0, the most detailed: 0 to 3 for `"onet"`, 0 to 2 for
#'   `"request"`, 0 and 1 for `"soc_occupation"`.
#' @param metric_id Optional character vector of metrics to keep, for
#'   example `"usage_pct"` or `"use_case_work_pct"`.
#' @param month Optional months to keep, as `"YYYY-MM"`, `"YYYY-MM-DD"`
#'   or `Date` values; any day within a month selects that month. Pass a
#'   sequence of dates for a range.
#'
#'   Filters match exactly, capitals included. A value that matches nothing
#'   gives a warning of class `aei_warning_no_rows`.
#' @param version A version such as `"v1.0"`, or `"latest"` (the
#'   default).
#' @param release A release within the version, as `"2026-10"` or
#'   `"release-2026-10"`, or `"latest"` (the default).
#' @param format One of `"auto"` (the default), `"parquet"` (requires
#'   the 'arrow' package and the newest release), or `"csv"`.
#' @param use_cache Logical. If `TRUE` (the default), use verified files
#'   already in the local cache.
#'
#' @return An [aei_tbl] with columns `date_start` and `date_end` (`Date`;
#'   `date_end` is exclusive), `geo_id`, `geo_level`, `category_name`,
#'   `hierarchy_level` (integer), `metric_id`, `value`, `node_name`, and
#'   `node_external_id` (character), sorted by the release's primary key.
#'
#' @family core data
#' @export
#' @examplesIf interactive()
#' # Share of Claude Code sessions that are for work, by month
#' # (downloads about 7 MB with 'arrow' installed, 90 MB without)
#' code <- aei_panel("claude_code", category_name = "overall",
#'                   metric_id = "use_case_work_pct")
#' code[, c("date_start", "value")]
#'
#' # The monthly share of UK Claude.ai conversations that are for work
#' # (downloads about 400 MB with 'arrow' installed, 1.9 GB without)
#' uk <- aei_panel("claude_ai", geo_id = "GBR", category_name = "overall",
#'                 metric_id = "use_case_work_pct")
#'
#' # Pin the version and release to reproduce a result later
#' uk <- aei_panel("claude_ai", geo_id = "GBR", category_name = "overall",
#'                 metric_id = "use_case_work_pct",
#'                 version = "v1.0", release = "2026-10")
aei_panel <- function(source = c("claude_ai", "claude_code", "1p_api"),
                      geo_id = NULL, geo_level = NULL, category_name = NULL,
                      hierarchy_level = NULL, metric_id = NULL, month = NULL,
                      version = "latest", release = "latest",
                      format = c("auto", "parquet", "csv"),
                      use_cache = TRUE) {
  source <- .aei_choice(source, c("claude_ai", "claude_code", "1p_api"), "source")
  format <- .aei_choice(format, c("auto", "parquet", "csv"), "format")
  .aei_flag(use_cache, "use_cache")
  filters <- .aei_panel_filters(geo_id = geo_id, geo_level = geo_level,
                                category_name = category_name,
                                hierarchy_level = hierarchy_level,
                                metric_id = metric_id, month = month)
  target <- .aei_panel_target(version, release)
  .aei_panel_read(target, source, filters, format = format,
                  use_cache = use_cache)
}

# ---------------------------------------------------------------------
# Resolving versions and releases
# ---------------------------------------------------------------------

# Resolve a version argument. "latest" is the highest version on Hugging
# Face, or the highest bundled one when offline.
.aei_resolve_version <- function(version, live = NULL) {
  .aei_string(version, "version", "v1.0")
  bundled <- .aei_known_versions$version
  if (identical(version, "latest")) {
    if (is.null(live)) live <- .aei_live_versions()
    known <- union(bundled, live)
    return(known[order(numeric_version(sub("^v", "", known)), decreasing = TRUE)[1L]])
  }
  v <- if (grepl("^\\d+\\.\\d+$", version)) paste0("v", version) else version
  if (!.aei_is_versioned(v)) {
    cli::cli_abort(c(
      "{.arg version} must be {.val latest} or a version such as {.val v1.0}.",
      "x" = "You supplied {.val {version}}."
    ), call = NULL)
  }
  if (v %in% bundled) return(v)
  if (is.null(live)) live <- .aei_live_versions()
  known <- union(bundled, live)
  if (!v %in% known) {
    cli::cli_abort(c(
      "There is no version {.val {version}} of the monthly series.",
      if (length(live) == 0L) .aei_reason(),
      "i" = "Known versions: {.val {sort(known)}}"
    ), call = NULL)
  }
  v
}

# Normalise a release argument to the manifest form "YYYY-MM".
.aei_normalise_release <- function(release) {
  .aei_string(release, "release", "2026-10")
  if (identical(release, "latest")) return(release)
  r <- sub("^release[-_]", "", release)
  r <- gsub("_", "-", r)
  if (!grepl("^\\d{4}-(0[1-9]|1[0-2])$", r)) {
    cli::cli_abort(c(
      "{.arg release} must be {.val latest} or a month such as {.val 2026-10}.",
      "x" = "You supplied {.val {release}}."
    ), call = NULL)
  }
  r
}

# Work out what to read: a list with version, release, revision (the
# Hugging Face commit), manifest, and is_head (whether the release is
# the newest in its version, so that a Parquet conversion exists; NA
# when Hugging Face could not be reached).
.aei_panel_target <- function(version = "latest", release = "latest") {
  version <- .aei_resolve_version(version)
  release <- .aei_normalise_release(release)
  head <- .aei_version_head(version)
  if (identical(release, "latest")) {
    if (!is.null(head)) return(head)
    return(.aei_offline_target(version))
  }
  bundled <- .aei_bundled_target(version, release)
  if (!is.null(bundled)) {
    bundled$is_head <- if (is.null(head)) NA else identical(head$release, release)
    return(bundled)
  }
  if (!is.null(head) && identical(head$release, release)) return(head)
  cached <- .aei_cached_target(version, release)
  if (is.null(head)) {
    if (!is.null(cached)) return(cached)
    cli::cli_abort(c(
      "Could not read Hugging Face to find release {.val {release}} of {.val {version}}.",
      .aei_reason(),
      "i" = "This package knows how to find: {.val {(.aei_known_versions$release[.aei_known_versions$version == version])}}."
    ), class = c("aei_error_connection", "aei_error_source"), call = NULL)
  }
  if (!is.null(cached)) {
    cached$is_head <- FALSE
    return(cached)
  }
  .aei_find_release(version, release)
}

# The newest release of a version on Hugging Face: the commit that last
# changed its manifest, and the manifest at that commit. Memoised for
# the session; NULL when Hugging Face cannot be reached.
.aei_version_head <- function(version) {
  key <- paste0("head_", version)
  if (!is.null(.aei_live_cache[[key]])) return(.aei_live_cache[[key]])
  path <- paste0(version, "/manifest.json")
  revision <- tryCatch(.aei_hf_last_commit(path, "main"),
                       aei_error_source = .aei_keep_reason)
  # If the commit lookup fails, read from the main branch instead.
  if (is.null(revision)) revision <- "main"
  manifest <- tryCatch(.aei_fetch_manifest(version, revision),
                       aei_error_source = .aei_keep_reason)
  if (is.null(manifest)) return(NULL)
  out <- list(version = version, release = manifest$release,
              revision = revision, manifest = manifest, is_head = TRUE)
  .aei_save_target(out)
  .aei_live_cache[[key]] <- out
  out
}

# Remember why Hugging Face could not be read, so that the message about
# falling back can say so.
.aei_keep_reason <- function(e) {
  .aei_live_cache$reason <- .aei_first_line(e)
  NULL
}

.aei_reason <- function() {
  r <- .aei_live_cache$reason
  if (is.null(r)) return(NULL)
  c("x" = gsub("\\}", "}}", gsub("\\{", "{{", r)))
}

# A bundled release: revision from .aei_known_versions, manifest from
# inst/manifests/<version>/<release>.json.
.aei_bundled_target <- function(version, release) {
  row <- .aei_known_versions[.aei_known_versions$version == version &
                             .aei_known_versions$release == release, ,
                             drop = FALSE]
  if (nrow(row) == 0L) return(NULL)
  file <- system.file("manifests", version, paste0(release, ".json"),
                      package = "aieconindex")
  if (!nzchar(file)) return(NULL)
  list(version = version, release = release, revision = row$revision[1L],
       manifest = jsonlite::fromJSON(file, simplifyVector = FALSE),
       is_head = NA)
}

# A release seen in an earlier session, from the record kept in the
# cache next to its files.
.aei_cached_target <- function(version, release) {
  file <- file.path(.aei_cache_dir(), version, release, "release.json")
  if (!file.exists(file)) return(NULL)
  rec <- tryCatch(jsonlite::fromJSON(file, simplifyVector = FALSE),
                  error = function(e) NULL)
  if (is.null(rec) || is.null(rec$manifest)) return(NULL)
  list(version = version, release = release,
       revision = rec$revision %||% "main", manifest = rec$manifest,
       is_head = NA)
}

# Keep a record of a resolved release in the cache so that it can be
# read offline later.
.aei_save_target <- function(target) {
  dest <- .aei_cache_path(file.path(target$version, target$release),
                          "release.json")
  rec <- list(version = target$version, release = target$release,
              revision = target$revision, manifest = target$manifest)
  tryCatch(jsonlite::write_json(rec, dest, auto_unbox = TRUE, digits = NA,
                                pretty = TRUE),
           error = function(e) NULL)
  invisible(dest)
}

# Offline, "latest" is the newest release cached or bundled.
.aei_offline_target <- function(version) {
  vdir <- file.path(.aei_cache_dir(), version)
  cached <- if (dir.exists(vdir)) {
    d <- basename(list.dirs(vdir, recursive = FALSE))
    d[file.exists(file.path(vdir, d, "release.json"))]
  } else character(0L)
  bundled <- .aei_known_versions$release[.aei_known_versions$version == version]
  candidates <- union(cached, bundled)
  if (length(candidates) == 0L) {
    cli::cli_abort(c(
      "Could not read Hugging Face to find the latest release of {.val {version}}.",
      .aei_reason()
    ), class = c("aei_error_connection", "aei_error_source"), call = NULL)
  }
  release <- max(candidates)
  cli::cli_inform(c(
    "Could not read Hugging Face; using release {.val {release}} of {.val {version}}, the newest known here.",
    .aei_reason(),
    "i" = "A newer release may have been published."
  ))
  if (release %in% cached) .aei_cached_target(version, release)
  else .aei_bundled_target(version, release)
}

# Find the commit that published an older release of a version by
# walking back through the commits that changed its manifest.
.aei_find_release <- function(version, release, max_steps = 60L) {
  path <- paste0(version, "/manifest.json")
  commits <- .aei_hf_commits()
  revision <- "main"
  seen <- character(0L)
  for (i in seq_len(max_steps)) {
    last <- .aei_hf_last_commit(path, revision)
    if (is.null(last) || last %in% seen) break
    seen <- c(seen, last)
    manifest <- .aei_fetch_manifest(version, last)
    if (identical(manifest$release, release)) {
      out <- list(version = version, release = release, revision = last,
                  manifest = manifest, is_head = FALSE)
      .aei_save_target(out)
      return(out)
    }
    if (!is.null(manifest$release) && manifest$release < release) break
    pos <- match(last, commits)
    if (is.na(pos) || pos >= length(commits)) break
    revision <- commits[pos + 1L]
  }
  cli::cli_abort(c(
    "Release {.val {release}} was not found in the history of {.val {version}} on Hugging Face.",
    "i" = "Releases are named for the latest month in their data, such as {.val 2026-10}."
  ))
}

# The last commit that changed `path` as of `revision`, or NULL if the
# file does not exist there. Errors if Hugging Face cannot be reached.
.aei_hf_last_commit <- function(path, revision = "main") {
  url <- paste0(.aei_hf_api, "/paths-info/",
                utils::URLencode(revision, reserved = TRUE))
  req <- httr2::req_body_json(.aei_request(url),
                              list(paths = list(path), expand = TRUE))
  body <- .aei_get_json(req, url, "the history of a file")$body
  if (length(body) == 0L) return(NULL)
  body[[1L]]$lastCommit$id %||% NULL
}

# Commit ids on the main branch, newest first. Memoised for the session.
.aei_hf_commits <- function(max_pages = 20L) {
  if (!is.null(.aei_live_cache$commits)) return(.aei_live_cache$commits)
  ids <- character(0L)
  for (p in seq_len(max_pages) - 1L) {
    url <- paste0(.aei_hf_api, "/commits/main?p=", p)
    page <- .aei_get_json(.aei_request(url), url, "a list of commits")$body
    if (length(page) == 0L) break
    ids <- c(ids, vapply(page, function(x) x$id %||% NA_character_,
                         character(1L)))
  }
  .aei_live_cache$commits <- ids
  ids
}

# Fetch and check a version's manifest as of a revision.
.aei_fetch_manifest <- function(version, revision) {
  url <- .aei_resolve_url(version, "manifest.json", revision)
  m <- .aei_get_json(.aei_request(url), url, "the manifest of a release")$body
  if (!is.character(m$release) || !is.list(m$files)) {
    .aei_abort_changed(url, "the manifest of a release")
  }
  m
}

# ---------------------------------------------------------------------
# Reading
# ---------------------------------------------------------------------

# Columns of the versioned schema, in order, and the read classes.
# node_external_id must stay character (O*NET element ids such as
# "4.A.1.a.1", SOC codes, request-topic UUIDs).
.aei_panel_classes <- c(
  date_start = "character", date_end = "character", geo_id = "character",
  geo_level = "character", category_name = "character",
  hierarchy_level = "integer", metric_id = "character", value = "numeric",
  node_name = "character", node_external_id = "character"
)

.aei_panel_key <- c("date_start", "geo_level", "geo_id", "category_name",
                    "hierarchy_level", "node_external_id", "metric_id")

# Turn months into "YYYY-MM-01", the form of date_start.
.aei_months <- function(x, arg = "month") {
  if (is.null(x)) return(NULL)
  m <- if (inherits(x, "Date")) format(x, "%Y-%m-%d") else as.character(x)
  day <- ifelse(grepl("^\\d{4}-\\d{2}$", m), paste0(m, "-01"), m)
  ok <- grepl("^\\d{4}-\\d{2}-\\d{2}$", day) &
    !is.na(as.Date(day, format = "%Y-%m-%d"))
  if (length(m) == 0L || !all(ok)) {
    cli::cli_abort(c(
      "{.arg {arg}} must be one or more months, such as {.val 2026-10}, or dates.",
      if (length(m)) c("x" = "You supplied {.val {m[!ok][1L]}}.")
    ), call = NULL)
  }
  unique(paste0(substr(day, 1L, 7L), "-01"))
}

# Collect the non-NULL filters, keyed by the column they apply to.
.aei_panel_filters <- function(geo_id = NULL, geo_level = NULL,
                               category_name = NULL, hierarchy_level = NULL,
                               metric_id = NULL, month = NULL) {
  chr <- list(geo_id = geo_id, geo_level = geo_level,
              category_name = category_name, metric_id = metric_id)
  for (nm in names(chr)) {
    v <- chr[[nm]]
    if (!is.null(v) && (!is.character(v) || length(v) == 0L || anyNA(v))) {
      such_as <- c(geo_id = "GBR", geo_level = "country",
                   category_name = "overall", metric_id = "usage_pct")[[nm]]
      cli::cli_abort("{.arg {nm}} must be one or more pieces of text, such as {.val {such_as}}.",
                     call = NULL)
    }
  }
  if (!is.null(hierarchy_level)) {
    if (!is.numeric(hierarchy_level) || length(hierarchy_level) == 0L ||
        !all(hierarchy_level %in% 0:3)) {
      cli::cli_abort("{.arg hierarchy_level} must be one or more whole numbers from 0 to 3.",
                     call = NULL)
    }
    hierarchy_level <- as.integer(hierarchy_level)
  }
  f <- c(chr, list(hierarchy_level = hierarchy_level,
                   date_start = .aei_months(month)))
  f[!vapply(f, is.null, logical(1L))]
}

# Logical index of rows in `df` that pass every filter.
.aei_apply_filters <- function(df, filters) {
  keep <- rep(TRUE, nrow(df))
  for (col in names(filters)) {
    keep <- keep & df[[col]] %in% filters[[col]]
  }
  keep
}

# Fetch (or find in the cache), verify and read one source of a release.
.aei_panel_read <- function(target, source, filters, format = "auto",
                            use_cache = TRUE) {
  relpath <- paste0(source, ".csv")
  info <- target$manifest$files[[relpath]]
  if (is.null(info)) {
    cli::cli_abort(c(
      "Release {.val {target$release}} of {.val {target$version}} has no {.file {relpath}}.",
      "i" = "Files in this release: {.file {names(target$manifest$files)}}"
    ))
  }
  shards <- NULL
  if (!identical(format, "csv")) {
    if (requireNamespace("arrow", quietly = TRUE)) {
      shards <- .aei_parquet_shards(target, source, info, use_cache = use_cache,
                                    strict = identical(format, "parquet"))
    } else if (identical(format, "parquet")) {
      cli::cli_abort("{.code format = \"parquet\"} needs the {.pkg arrow} package.")
    }
  }
  if (!is.null(shards)) {
    df <- .aei_read_parquet(shards, filters)
    used <- "parquet"
    url <- paste0(.aei_hf_base, "/tree/refs%2Fconvert%2Fparquet/",
                  target$version, "/", source)
  } else {
    path <- .aei_panel_csv(target, source, info, use_cache = use_cache)
    df <- .aei_read_panel_csv(path, filters)
    used <- "csv"
    url <- .aei_resolve_url(target$version, relpath, target$revision)
  }
  df <- .aei_panel_tidy(df)
  .aei_check_matched(df, filters, target, source)
  months <- filters$date_start
  breaks <- .aei_breaks_in(target$version, source,
                           from = if (length(months)) min(months),
                           to = if (length(months)) max(months))
  # Re-issued months are on the same footing as the rest of the version.
  breaks <- breaks[breaks$type != "reissued", , drop = FALSE]
  unknown <- if (nrow(df)) {
    substr(.aei_months_unknown(target$version, format(unique(df$date_start))), 1L, 7L)
  }
  if (nrow(df) > 0L && (nrow(breaks) > 0L || length(unknown))) {
    cli::cli_inform(
      c(if (nrow(breaks)) "The months read from {.val {target$version}} / {.val {source}} include {nrow(breaks)} documented change{?s} in measurement.",
        if (nrow(breaks)) c("i" = "See {.code attr(x, \"aei_query\")$breaks} or {.fn aei_comparability}."),
        if (length(unknown)) c("!" = "This version of the package does not know what changed in {.val {unknown}}."),
        if (length(unknown)) c("i" = "Read the list of changes in {.code aei_download(\"{target$version}\", \"README.md\")}.")),
      class = "aei_comparability_message"
    )
  }
  new_aei_tbl(df, list(
    endpoint     = "panel",
    release      = paste0(target$version, " release-", target$release),
    version      = target$version,
    data_release = target$release,
    data_through = target$manifest$data_through %||% NA_character_,
    revision     = target$revision,
    facet        = source,
    format       = used,
    breaks       = .aei_breaks_as_dates(breaks),
    source_url   = url,
    fetched_at   = Sys.time()
  ))
}

# Say so when a value asked for matched nothing: a code typed another way
# ("UK", "gbr") otherwise gives a table with rows missing, or none. Months
# are treated more gently, since a range that runs past the data is
# normal.
.aei_check_matched <- function(df, filters, target, source) {
  missing <- lapply(names(filters), function(col) {
    setdiff(as.character(filters[[col]]), as.character(unique(df[[col]])))
  })
  names(missing) <- sub("^date_start$", "month", names(filters))
  missing$month <- substr(missing$month, 1L, 7L)
  missing <- missing[lengths(missing) > 0L]
  if (length(missing) == 0L) return(invisible(NULL))
  where <- paste0("{.val ", target$version, "} / {.val ", source, "}")
  if (nrow(df) == 0L) {
    asked <- vapply(names(filters), function(col) {
      v <- as.character(filters[[col]])
      if (col == "date_start") v <- substr(v, 1L, 7L)
      paste0(sub("^date_start$", "month", col), " = ", .aei_some(v))
    }, "")
    head <- paste0("No rows in ", where, " match ", paste(asked, collapse = ", "), ".")
  } else {
    if (identical(names(missing), "month")) {
      cli::cli_inform(paste0("No rows for ", .aei_some(missing$month), " in ", where,
                             ", which covers data through ",
                             target$manifest$data_through %||% target$release, "."),
                      class = "aei_message_no_rows")
      return(invisible(NULL))
    }
    asked <- paste0(names(missing), " = ", vapply(missing, .aei_some, ""))
    head <- paste0("No rows in ", where, " for ", paste(asked, collapse = ", "),
                   " with the other filters given.")
  }
  cli::cli_warn(c(head, .aei_filter_hints(missing, source)),
                class = "aei_warning_no_rows")
  invisible(NULL)
}

# A few values, quoted, for a message.
.aei_some <- function(v, n = 5L) {
  v <- gsub("\\}", "}}", gsub("\\{", "{{", v))
  shown <- paste0("\"", utils::head(v, n), "\"", collapse = ", ")
  if (length(v) > n) paste0(shown, " and ", length(v) - n, " more") else shown
}

.aei_filter_hints <- function(missing, source) {
  bad_id <- grep("^(GLOBAL|[A-Z]{3}|[A-Z]{2}-.+)$", missing$geo_id,
                 value = TRUE, invert = TRUE)
  levels <- c("global", "country", "subregion")
  categories <- c("overall", "onet", "request", "soc_occupation")
  hints <- c(
    if (source != "claude_ai" &&
        (any(missing$geo_id != "GLOBAL") || any(missing$geo_level != "global")))
      sprintf("The %s data are global only.", source),
    if (length(bad_id))
      "geo_id is \"GLOBAL\", a three-letter country code (\"GBR\") or a subregion code (\"US-CA\"), in capitals.",
    if (any(!missing$geo_level %in% levels))
      "geo_level is \"global\", \"country\" or \"subregion\".",
    if (any(!missing$category_name %in% categories))
      "category_name is \"overall\", \"onet\", \"request\" or \"soc_occupation\".",
    if (length(missing$metric_id))
      "Read one month without metric_id to see the metrics published.",
    if (length(missing$hierarchy_level))
      "hierarchy_level runs from 0, the most detailed, to 3 for \"onet\", 2 for \"request\", 1 for \"soc_occupation\" and 0 for \"overall\"."
  )
  if (length(hints) == 0L) {
    hints <- "Figures from too few conversations are not published, so a cell can be missing for a small place or a rare task."
  }
  stats::setNames(hints, rep("i", length(hints)))
}

# Put a panel read from either format into one shape: schema column
# order, Date months, integer hierarchy_level, character ids, sorted by
# the primary key.
.aei_panel_tidy <- function(df) {
  df <- as.data.frame(df, stringsAsFactors = FALSE)
  class(df) <- "data.frame"
  cols <- c(intersect(names(.aei_panel_classes), names(df)),
            setdiff(names(df), names(.aei_panel_classes)))
  df <- df[, cols, drop = FALSE]
  if ("hierarchy_level" %in% names(df)) {
    df$hierarchy_level <- as.integer(df$hierarchy_level)
  }
  for (col in intersect(c("geo_id", "geo_level", "category_name", "metric_id",
                          "node_name", "node_external_id"), names(df))) {
    df[[col]] <- as.character(df[[col]])
  }
  if (all(.aei_panel_key %in% names(df)) && nrow(df) > 1L) {
    o <- do.call(order, c(unname(as.list(df[.aei_panel_key])),
                          list(method = "radix")))
    df <- df[o, , drop = FALSE]
  }
  for (col in intersect(c("date_start", "date_end"), names(df))) {
    df[[col]] <- as.Date(substr(as.character(df[[col]]), 1L, 10L))
  }
  rownames(df) <- NULL
  df
}

# Download the CSV of one source if it is not cached, verifying it
# against the manifest before it is kept. Partial downloads stay in a
# ".part" file, so an interrupted download is never mistaken for a
# cached one.
.aei_panel_csv <- function(target, source, info, use_cache = TRUE) {
  relpath <- paste0(source, ".csv")
  dest <- .aei_cache_path(file.path(target$version, target$release), relpath)
  if (use_cache && file.exists(dest) && file.info(dest)$size > 0) return(dest)
  if (!is.null(info$rows) && info$rows > 2e6) {
    hint <- if (!requireNamespace("arrow", quietly = TRUE)) {
      c("i" = "Install {.pkg arrow} to download the much smaller Parquet conversion instead.")
    }
    cli::cli_inform(c(
      "{.file {relpath}} has {format(info$rows, big.mark = ',')} rows; the first download may take a while and is cached for reuse.",
      hint
    ))
  }
  url <- .aei_resolve_url(target$version, relpath, target$revision)
  part <- .aei_download(url, paste0(dest, ".part"))
  .aei_check_sha256(part, info$sha256, relpath)
  .aei_move(part, dest)
}

# Read a panel CSV, in chunks when any filter is set so that only the
# matching rows are held in memory. na.strings is "" so that a literal
# "NA" in a text column is kept as text.
.aei_read_panel_csv <- function(path, filters = list(), chunk_rows = 500000L) {
  header <- names(utils::read.csv(path, nrows = 1L, check.names = FALSE,
                                  encoding = "UTF-8"))
  .aei_check_columns(header, names(.aei_panel_classes), basename(path))
  classes <- unname(.aei_panel_classes[header])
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
    # read.csv() fails at the end of a file, so look for a line first
    line <- readLines(con, n = 1L)
    if (length(line) == 0L) break
    pushBack(line, con)
    chunk <- do.call(utils::read.csv,
                     c(list(con, header = FALSE, nrows = chunk_rows,
                            col.names = header), read_args))
    pieces[[length(pieces) + 1L]] <- chunk[.aei_apply_filters(chunk, filters), ,
                                           drop = FALSE]
    if (nrow(chunk) < chunk_rows) break
  }
  if (length(pieces) == 0L) {
    return(do.call(utils::read.csv,
                   c(list(text = paste(header, collapse = ","), header = TRUE),
                     read_args)))
  }
  out <- do.call(rbind, pieces)
  rownames(out) <- NULL
  out
}

# Download the Parquet conversion of one source of the newest release,
# verify each shard and check the set against the manifest. Returns the
# local shard paths, or NULL (with a message) when the CSV should be
# read instead; with strict = TRUE it errors instead of returning NULL.
.aei_parquet_shards <- function(target, source, info, use_cache = TRUE,
                                strict = FALSE) {
  dir <- file.path(.aei_cache_dir(), target$version, target$release,
                   "parquet", source)
  record <- file.path(dir, "verified.json")
  if (use_cache && file.exists(record)) {
    rec <- tryCatch(jsonlite::fromJSON(record), error = function(e) NULL)
    paths <- file.path(dir, rec$shards)
    if (!is.null(rec) && length(paths) && all(file.exists(paths))) {
      return(paths)
    }
  }
  give_up <- function(msg) {
    if (strict) cli::cli_abort(msg)
    cli::cli_inform(c(msg, "i" = "Reading the CSV instead."))
    NULL
  }
  if (!isTRUE(target$is_head)) {
    return(give_up(paste0(
      "Hugging Face converts only the newest release to Parquet, and ",
      "release ", target$release, " of ", target$version,
      if (is.na(target$is_head)) " could not be checked against it." else " is not the newest."
    )))
  }
  listing <- tryCatch(.aei_parquet_listing(target$version, source),
                      aei_error_source = function(e) NULL)
  if (is.null(listing) || nrow(listing) == 0L) {
    return(give_up(paste0("No Parquet conversion of ", source, " ",
                          target$version, " was found on Hugging Face.")))
  }
  unlink(dir, recursive = TRUE)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  paths <- file.path(dir, basename(listing$path))
  for (i in seq_len(nrow(listing))) {
    url <- paste0(.aei_hf_base, "/resolve/refs%2Fconvert%2Fparquet/",
                  listing$path[i])
    part <- .aei_download(url, paste0(paths[i], ".part"))
    .aei_check_sha256(part, listing$sha256[i], listing$path[i])
    .aei_move(part, paths[i])
  }
  ds <- arrow::open_dataset(paths, format = "parquet")
  rows <- ds$num_rows
  cols <- names(ds$schema)
  expected_cols <- names(target$manifest$schema)
  if ((!is.null(info$rows) && !isTRUE(rows == info$rows)) ||
      (length(expected_cols) && !setequal(cols, expected_cols))) {
    unlink(dir, recursive = TRUE)
    return(give_up(paste0(
      "The Parquet conversion of ", source, " does not match release ",
      target$release, " (", format(rows, big.mark = ","), " rows against ",
      format(info$rows, big.mark = ","), " in the manifest); it may not ",
      "have caught up with the release yet."
    )))
  }
  jsonlite::write_json(list(release = target$release,
                            revision = target$revision,
                            rows = rows, shards = basename(paths),
                            sha256 = listing$sha256),
                       record, auto_unbox = FALSE, pretty = TRUE)
  paths
}

# Parquet shards of one source of a version on Hugging Face's
# conversion branch, with the SHA-256 Hugging Face records for each.
.aei_parquet_listing <- function(version, source) {
  url <- paste0(.aei_hf_api, "/tree/refs%2Fconvert%2Fparquet/", version,
                "/", source)
  body <- .aei_get_json(.aei_request(url), url, "a list of files")$body
  files <- Filter(function(x) identical(x$type, "file") &&
                    grepl("\\.parquet$", x$path %||% ""), body)
  if (length(files) == 0L) return(NULL)
  out <- data.frame(
    path = vapply(files, function(x) x$path, character(1L)),
    size = vapply(files, function(x) as.numeric(x$size %||% NA), numeric(1L)),
    sha256 = vapply(files, function(x) x$lfs$oid %||% NA_character_,
                    character(1L)),
    stringsAsFactors = FALSE
  )
  out[order(out$path), , drop = FALSE]
}

# Read Parquet shards, keeping only the rows that pass the filters.
.aei_read_parquet <- function(paths, filters = list()) {
  ds <- arrow::open_dataset(paths, format = "parquet")
  .aei_check_columns(names(ds$schema), names(.aei_panel_classes), basename(paths[1L]))
  expr <- NULL
  for (col in names(filters)) {
    type <- ds$schema[[col]]$type
    vals <- filters[[col]]
    if (grepl("^date", type$ToString())) vals <- as.Date(vals)
    e <- arrow::Expression$create(
      "is_in", arrow::Expression$field_ref(col),
      options = list(value_set = arrow::Array$create(vals, type = type),
                     skip_nulls = TRUE)
    )
    expr <- if (is.null(expr)) e
            else arrow::Expression$create("and_kleene", expr, e)
  }
  scanner <- if (is.null(expr)) arrow::Scanner$create(ds)
             else arrow::Scanner$create(ds, filter = expr)
  as.data.frame(scanner$ToTable())
}

# ---------------------------------------------------------------------
# Hashes
# ---------------------------------------------------------------------

.aei_sha256 <- function(path) {
  con <- file(path, open = "rb")
  on.exit(close(con))
  paste(as.character(unclass(openssl::sha256(con))), collapse = "")
}

# Check a downloaded file against its published SHA-256. A file that does not
# match is deleted.
.aei_check_sha256 <- function(path, expected, label) {
  if (is.null(expected) || is.na(expected)) {
    cli::cli_warn("No SHA-256 is published for {.file {label}}, so it was not checked.")
    return(invisible(NA))
  }
  if (!identical(tolower(.aei_sha256(path)), tolower(expected))) {
    unlink(path)
    cli::cli_abort(c(
      "The SHA-256 of {.file {label}} is not the published one, so the download was discarded.",
      "i" = "The file may have changed on Hugging Face while it was downloading. Try again."
    ), class = c("aei_error_changed", "aei_error_source"), call = NULL)
  }
  invisible(TRUE)
}
