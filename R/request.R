# HTTP layer for fetching files from the Hugging Face mirror of the
# Anthropic Economic Index. No API key is required; everything is public.

# Build a request with the package's shared settings. HTTP error
# statuses do not raise inside req_perform(): callers inspect the status
# and report it with the URL, so a 4xx or 5xx is never mistaken for a
# connection failure. Only genuine transport errors (offline, DNS, TLS)
# reach the callers' error handlers. The curl options abort a connection
# that takes over 20 seconds to open, or a transfer that stalls below
# 1 byte/s for 60 seconds, without capping slow but progressing
# downloads of large release files. A busy server that asks for a wait of
# more than 20 seconds is reported rather than waited for in silence.
.aei_request <- function(url) {
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, .aei_user_agent())
  req <- httr2::req_retry(
    req, max_tries = 3L,
    is_transient = function(resp) {
      wait <- httr2::resp_retry_after(resp)
      httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L) &&
        (is.na(wait) || wait <= 20)
    },
    backoff = function(i) 2^i
  )
  req <- httr2::req_options(
    req, connecttimeout = 20L, low_speed_limit = 1L, low_speed_time = 60L
  )
  httr2::req_error(req, is_error = function(resp) FALSE)
}

# Perform a request, turning a transport error into an error that says
# what was being read and why it failed.
.aei_perform <- function(req, url, path = NULL) {
  tryCatch(
    if (is.null(path)) httr2::req_perform(req)
    else httr2::req_perform(req, path = path),
    error = function(e) {
      cli::cli_abort(c(
        "Could not read {.url {url}}.",
        "x" = "{conditionMessage(e)}"
      ), class = "aei_error_connection", call = NULL)
    }
  )
}

# Raise a classed error for an HTTP error status.
.aei_check_status <- function(resp, url) {
  status <- httr2::resp_status(resp)
  if (status < 400L) return(invisible(resp))
  hint <- if (status == 429L) {
    wait <- httr2::resp_retry_after(resp)
    c("i" = if (is.na(wait)) "Hugging Face limits how often it can be asked. Try again in a few minutes."
            else paste("Hugging Face limits how often it can be asked. Try again in",
                       ceiling(wait), "seconds."))
  }
  cli::cli_abort(c("Hugging Face returned HTTP {status} for {.url {url}}.", hint),
                 class = c(if (status == 404L) "aei_error_not_found", "aei_error_http"),
                 call = NULL)
}

# Fetch a Hugging Face directory listing. Returns a data frame with
# columns `type` ("file" or "directory"), `path`, and `size`. Long
# listings come in pages.
.aei_hf_list <- function(subpath = "") {
  url <- if (nzchar(subpath)) paste0(.aei_api_base, "/", subpath) else .aei_api_base
  body <- list()
  while (!is.null(url) && !is.na(url)) {
    resp <- .aei_perform(.aei_request(url), url)
    .aei_check_status(resp, url)
    if (!httr2::resp_has_body(resp)) break
    body <- c(body, httr2::resp_body_json(resp))
    url <- httr2::resp_link_url(resp, "next")
  }
  size <- function(x) if (is.null(x$size)) NA_real_ else as.numeric(x$size)
  data.frame(
    type = vapply(body, function(x) x$type %||% NA_character_, character(1L)),
    path = vapply(body, function(x) x$path %||% NA_character_, character(1L)),
    size = vapply(body, size, numeric(1L)),
    stringsAsFactors = FALSE
  )
}

# Fetch a raw file from Hugging Face into the cache and return the local
# path. If the file is already cached, the cached copy is returned and
# no network call is made. A download goes to a ".part" file first, so a
# failed one never replaces a good copy. `cache_id` sets the cache
# subdirectory when it should differ from the release directory
# (versioned releases are updated in place, so they are cached under
# their release month).
.aei_fetch_file <- function(release_id, relpath, use_cache = TRUE,
                            quiet = FALSE, cache_id = release_id) {
  if (!is.character(relpath) || length(relpath) != 1L || is.na(relpath) ||
      !nzchar(relpath)) {
    cli::cli_abort("{.arg path} must be a single file path.")
  }
  dest <- .aei_cache_path(cache_id, relpath)
  if (use_cache && file.exists(dest) && file.info(dest)$size > 0) {
    return(dest)
  }
  url <- .aei_resolve_url(release_id, relpath)
  part <- tryCatch(
    .aei_download(url, paste0(dest, ".part"), quiet = quiet),
    aei_error_not_found = function(e) {
      cli::cli_abort(c(
        "File not found on Hugging Face: {.path {relpath}} in {.val {release_id}}.",
        "i" = "List what is there with {.code aei_files(\"{release_id}\")}."
      ), class = "aei_error_not_found", call = NULL)
    }
  )
  .aei_move(part, dest)
}

# Download `url` to `dest`, removing the file on any failure.
.aei_download <- function(url, dest, quiet = FALSE) {
  dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
  done <- FALSE
  on.exit(if (!done) unlink(dest), add = TRUE)
  if (!quiet) cli::cli_inform("Downloading {.url {url}}")
  resp <- .aei_perform(.aei_request(url), url, path = dest)
  .aei_check_status(resp, url)
  if (!file.exists(dest) || file.info(dest)$size == 0) {
    cli::cli_abort("Hugging Face returned an empty file for {.url {url}}.",
                   class = "aei_error_http")
  }
  done <- TRUE
  dest
}

# Put a finished download in its place.
.aei_move <- function(from, to) {
  if (!file.rename(from, to)) {
    unlink(from)
    cli::cli_abort("Could not write {.path {to}}.")
  }
  to
}

# Read a CSV as published. Nothing is a missing-value code: the two-letter
# country code of Namibia is "NA", and read.csv() turns it into a missing
# value unless told otherwise. Empty cells in number columns are missing;
# in text columns they stay empty unless `na = ""`.
.aei_read_csv <- function(path, na = character(0L), ...) {
  tryCatch(
    utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
                    na.strings = na, encoding = "UTF-8", ...),
    error = function(e) {
      cli::cli_abort(c(
        "{.file {basename(path)}} could not be read as a table.",
        "x" = "{conditionMessage(e)}",
        "i" = "The file is at {.path {path}}."
      ), class = "aei_error_parse")
    }
  )
}

# Null-coalescing operator (avoids depending on rlang).
`%||%` <- function(a, b) if (is.null(a)) b else a
