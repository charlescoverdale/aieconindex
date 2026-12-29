# Everything that is fetched from Hugging Face goes through this file. No key
# is needed. Errors about the source have the class "aei_error_source".

# A request with the package's settings. It gives up on a connection that
# takes over 20 seconds to open, or a download that stalls for 60, and does not
# limit how long a large file may take. A busy server is asked three times. One
# that asks for a wait of over 20 seconds is reported, not waited for.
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
  # The status is read in .aei_check_status(), so that a page that is missing
  # is not taken for a connection that failed.
  httr2::req_error(req, is_error = function(resp) FALSE)
}

.aei_user_agent <- function() {
  paste0("aieconindex/", utils::packageVersion("aieconindex"),
         " (https://github.com/charlescoverdale/aieconindex)")
}

.aei_perform <- function(req, url, path = NULL) {
  tryCatch(
    if (is.null(path)) httr2::req_perform(req)
    else httr2::req_perform(req, path = path),
    error = function(e) {
      cli::cli_abort(c(
        "Could not read {.url {url}}.",
        "x" = "{conditionMessage(e)}",
        "i" = "Check that you are online, or try again later."
      ), class = c("aei_error_connection", "aei_error_source"), call = NULL)
    }
  )
}

.aei_check_status <- function(resp, url) {
  status <- httr2::resp_status(resp)
  if (status < 400L) return(invisible(resp))
  wait <- httr2::resp_retry_after(resp)
  hint <- if (status == 429L && !is.na(wait)) {
    "Hugging Face limits how often it can be asked. Try again in {ceiling(wait)} seconds."
  } else if (status == 429L) {
    "Hugging Face limits how often it can be asked. Try again in a few minutes."
  } else if (status >= 500L) {
    "The fault is at Hugging Face. Try again later."
  }
  cli::cli_abort(c("Hugging Face returned HTTP {status} for {.url {url}}.", "i" = hint),
                 class = c(if (status == 404L) "aei_error_not_found",
                           "aei_error_http", "aei_error_source"),
                 call = NULL)
}

# An answer of the wrong kind, such as a web page in place of a table.
.aei_abort_changed <- function(url, what) {
  cli::cli_abort(c(
    "{.url {url}} did not return {what}.",
    "i" = "Hugging Face may be having trouble, or may have changed. Try again later."
  ), class = c("aei_error_changed", "aei_error_source"), call = NULL)
}

.aei_get_json <- function(req, url, what) {
  resp <- .aei_check_status(.aei_perform(req, url), url)
  body <- tryCatch(httr2::resp_body_json(resp, check_type = FALSE),
                   error = function(e) NULL)
  if (!is.list(body)) .aei_abort_changed(url, what)
  list(body = body, resp = resp)
}

# What is in a folder: a data frame with `type` ("file" or "directory"), `path`
# and `size`. Long lists come in pages.
.aei_hf_list <- function(subpath = "") {
  first <- url <- if (nzchar(subpath)) paste0(.aei_api_base, "/", subpath) else .aei_api_base
  body <- list()
  while (!is.null(url) && !is.na(url)) {
    page <- .aei_get_json(.aei_request(url), url, "a list of files")
    body <- c(body, page$body)
    url <- httr2::resp_link_url(page$resp, "next")
  }
  is_entry <- function(x) is.list(x) && is.character(x$type) && is.character(x$path)
  if (length(body) == 0L || !all(vapply(body, is_entry, NA))) {
    .aei_abort_changed(first, "a list of files")
  }
  data.frame(
    type = vapply(body, function(x) x$type, ""),
    path = vapply(body, function(x) x$path, ""),
    size = vapply(body, function(x) as.numeric(x$size %||% NA), 0),
    stringsAsFactors = FALSE
  )
}

# The path of a file in the cache, after downloading it if it is not there.
# `cache_id` is the folder to keep it in, where that is not the folder it comes
# from: a version of the monthly series is updated in place, so its files are
# kept by release.
.aei_fetch_file <- function(release_id, relpath, use_cache = TRUE,
                            cache_id = release_id, revision = "main") {
  dest <- .aei_cache_path(cache_id, relpath)
  if (use_cache && file.exists(dest) && file.info(dest)$size > 0) return(dest)
  part <- tryCatch(
    .aei_download(.aei_resolve_url(release_id, relpath, revision), paste0(dest, ".part")),
    aei_error_not_found = function(e) {
      cli::cli_abort(c(
        "File not found on Hugging Face: {.path {relpath}} in {.val {release_id}}.",
        "i" = "List what is there with {.code aei_files(\"{release_id}\")}."
      ), class = c("aei_error_not_found", "aei_error_source"), call = NULL)
    }
  )
  .aei_move(part, dest)
}

# Download `url` to `dest`, and leave nothing behind if it fails. The caller
# moves the file into place, so a failure never damages a good copy.
.aei_download <- function(url, dest) {
  dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
  done <- FALSE
  on.exit(if (!done) unlink(dest), add = TRUE)
  cli::cli_inform("Downloading {.url {url}}")
  resp <- .aei_perform(.aei_request(url), url, path = dest)
  .aei_check_status(resp, url)
  if (!file.exists(dest) || file.info(dest)$size == 0) .aei_abort_changed(url, "anything")
  if (.aei_is_web_page(dest)) .aei_abort_changed(url, "the file, but a web page")
  done <- TRUE
  dest
}

# Does the file start as a web page does? None of the files of the index do.
.aei_is_web_page <- function(path) {
  start <- readBin(path, "raw", 400L)
  start <- rawToChar(start[start != 0L & start < 128L])
  grepl("^\\s*<(!doctype html|html)", start, ignore.case = TRUE)
}

.aei_move <- function(from, to) {
  if (!file.rename(from, to)) {
    unlink(from)
    cli::cli_abort("Could not write {.path {to}}.")
  }
  to
}

# The files of a release whose path matches `pattern`. If Hugging Face cannot
# be read, files already in the cache are found there, with a warning.
.aei_find_files <- function(release_id, pattern, use_cache) {
  hits <- function(files) {
    files[files$type == "file" & grepl(pattern, files$path), , drop = FALSE]
  }
  tryCatch(hits(aei_files(release_id)), aei_error_source = function(e) {
    dir <- .aei_cache_dir()
    saved <- list.files(file.path(dir, release_id), recursive = TRUE)
    saved <- data.frame(path = file.path(rep(release_id, length(saved)), saved),
                        type = rep("file", length(saved)))
    saved <- if (use_cache) hits(saved) else saved[0L, ]
    if (nrow(saved) == 0L) stop(e)
    day <- format(file.mtime(file.path(dir, saved$path[1L])), "%e %B %Y")
    cli::cli_warn(c(
      "Hugging Face could not be read, so this is the copy saved on {trimws(day)}.",
      "x" = "{(.aei_first_line(e))}"
    ), class = "aei_warning_saved_copy")
    saved$size_bytes <- rep(NA_real_, nrow(saved))
    saved
  })
}

# The first line of an error, without its formatting.
.aei_first_line <- function(e) {
  strsplit(cli::ansi_strip(conditionMessage(e)), "\n")[[1L]][1L]
}

# Read a CSV as published. Nothing stands for a missing value: the two-letter
# code of Namibia is "NA", which read.csv() would lose. Empty cells in columns
# of numbers are missing. In columns of text they stay empty.
.aei_read_csv <- function(path) {
  tryCatch(
    utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
                    na.strings = character(0L), encoding = "UTF-8"),
    error = function(e) {
      cli::cli_abort(c(
        "{.file {basename(path)}} is not a plain table.",
        "x" = "{conditionMessage(e)}",
        "i" = "The file is at {.path {path}}, to be read another way."
      ), class = "aei_error_parse", call = NULL)
    }
  )
}
