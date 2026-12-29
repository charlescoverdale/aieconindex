# Rows cut from Anthropic's own files (see data-raw/test_fixtures.R), laid out
# as if they had been downloaded. The numbers in the tests were read from the
# full files with Python, not with this package.

# No test writes to the user's own cache.
options(aieconindex.cache_dir = file.path(tempdir(), "aieconindex-tests"))

real <- function(name) test_path("fixtures", "real", name)

local_real_files <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(aieconindex.cache_dir = dir, .local_envir = env)
  index <- utils::read.csv(real("files.csv"))
  for (i in seq_len(nrow(index))) {
    dest <- file.path(dir, index$path[i])
    dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
    file.copy(real(index$name[i]), dest)
  }
  listing <- utils::read.csv(real("listing.csv"))
  local_mocked_bindings(
    .aei_hf_list = function(subpath = "") {
      listing[dirname(listing$path) == if (nzchar(subpath)) subpath else ".", ]
    },
    .aei_perform = function(...) stop("this test should not use the internet"),
    .env = env
  )
  dir
}

# The package remembers what Hugging Face said. Forget it, and forget what a
# test made it remember.
local_new_session <- function(env = parent.frame()) {
  live <- .aei_live_cache
  old <- as.list(live)
  rm(list = ls(live), envir = live)
  withr::defer({
    rm(list = ls(live), envir = live)
    list2env(old, envir = live)
  }, envir = env)
}

local_empty_cache <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(aieconindex.cache_dir = dir, .local_envir = env)
  local_new_session(env)
  dir
}

# Answer every request with `reply`, and write the answer to a file where one was
# asked for, which httr2 leaves out for replies that are made up.
local_site <- function(reply, env = parent.frame()) {
  httr2::local_mocked_responses(reply, env = env)
  perform <- .aei_perform
  local_mocked_bindings(.aei_perform = function(req, url, path = NULL) {
    resp <- perform(req, url, path)
    if (!is.null(path) && httr2::resp_has_body(resp)) {
      writeBin(httr2::resp_body_raw(resp), path)
    }
    resp
  }, .env = env)
}

# Stand-ins for Hugging Face
down <- function(req) httr2::response(503L, headers = list(`Retry-After` = "3600"))
page <- function(req) {
  httr2::response(200L, headers = list(`Content-Type` = "text/html"),
                  body = charToRaw("<!DOCTYPE html><html><body>Maintenance</body></html>"))
}
empty <- function(req) httr2::response(200L)

quiet <- function(expr) suppressMessages(expr)

one <- function(x, ...) {
  where <- list(...)
  x$value[Reduce(`&`, Map(function(col, v) x[[col]] == v, names(where), where))]
}

bug_fixing <- paste("modify existing software to correct errors, to adapt it",
                    "to new hardware, or to upgrade interfaces and improve",
                    "performance.")
