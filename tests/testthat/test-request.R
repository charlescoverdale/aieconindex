test_that("a 404 on the listing reports the status, not a connection failure", {
  httr2::local_mocked_responses(function(req) httr2::response(status_code = 404L))
  err <- tryCatch(.aei_hf_list("no_such_release"), error = function(e) e)
  expect_s3_class(err, "error")
  msg <- conditionMessage(err)
  expect_match(msg, "404")
  expect_match(msg, "no_such_release", fixed = TRUE)
  expect_s3_class(err, "aei_error_http")
})

test_that("a 403 on the listing reports the status and URL", {
  httr2::local_mocked_responses(function(req) httr2::response(status_code = 403L))
  err <- tryCatch(.aei_hf_list("x"), error = function(e) e)
  expect_match(conditionMessage(err), "HTTP 403")
  expect_s3_class(err, "aei_error_http")
})

test_that("a 404 on a file download reports file not found and leaves no cache file", {
  cdir <- withr::local_tempdir()
  withr::local_options(aieconindex.cache_dir = cdir)
  httr2::local_mocked_responses(function(req) httr2::response(status_code = 404L))
  err <- tryCatch(
    .aei_fetch_file("release_2025_03_27", "missing.csv", quiet = TRUE),
    error = function(e) e
  )
  expect_match(conditionMessage(err), "File not found")
  expect_false(file.exists(file.path(cdir, "release_2025_03_27", "missing.csv")))
})

test_that("a transport failure says what was read and why it failed", {
  httr2::local_mocked_responses(function(req) stop("Could not resolve host"))
  err <- tryCatch(.aei_hf_list("release_2025_02_10"), error = function(e) e)
  expect_s3_class(err, "aei_error_connection")
  expect_match(conditionMessage(err), "Could not resolve host")
  expect_match(conditionMessage(err), "release_2025_02_10", fixed = TRUE)
})

test_that("a failed refresh keeps the copy already in the cache", {
  cdir <- withr::local_tempdir()
  withr::local_options(aieconindex.cache_dir = cdir)
  dest <- file.path(cdir, "release_2025_03_27", "x.csv")
  dir.create(dirname(dest))
  writeLines("a,b\n1,2", dest)
  # The server fails, or the connection drops part way through
  httr2::local_mocked_responses(function(req) httr2::response(status_code = 404L))
  expect_error(.aei_fetch_file("release_2025_03_27", "x.csv", use_cache = FALSE,
                               quiet = TRUE), class = "aei_error_not_found")
  local_mocked_bindings(.aei_perform = function(req, url, path = NULL) {
    writeLines("a,b\n1", path)
    cli::cli_abort("Transferred a partial file", class = "aei_error_connection")
  })
  expect_error(.aei_fetch_file("release_2025_03_27", "x.csv", use_cache = FALSE,
                               quiet = TRUE), class = "aei_error_connection")
  expect_equal(readLines(dest), c("a,b", "1,2"))
  expect_equal(list.files(dirname(dest)), "x.csv")
})

test_that("an empty reply is reported, not cached", {
  cdir <- withr::local_tempdir()
  withr::local_options(aieconindex.cache_dir = cdir)
  httr2::local_mocked_responses(function(req) httr2::response(status_code = 200L))
  expect_error(.aei_fetch_file("release_2025_03_27", "x.csv", quiet = TRUE),
               class = "aei_error_http")
  expect_length(list.files(cdir, recursive = TRUE), 0L)
  expect_equal(nrow(.aei_hf_list("x")), 0L)
})

test_that("a long wait asked for by the server is reported, not waited for", {
  busy <- function(wait) {
    httr2::response(status_code = 429L, headers = list(`Retry-After` = wait))
  }
  transient <- .aei_request("https://example.org")$policies$retry_is_transient
  expect_true(transient(busy("5")))
  expect_false(transient(busy("3600")))
  expect_true(transient(httr2::response(status_code = 503L)))
  expect_false(transient(httr2::response(status_code = 404L)))
  httr2::local_mocked_responses(function(req) busy("3600"))
  expect_error(.aei_hf_list("x"), "3600 seconds")
})

test_that("requests carry connect and stall timeouts", {
  req <- .aei_request("https://example.org/file.csv")
  expect_identical(req$options$connecttimeout, 20L)
  expect_identical(req$options$low_speed_limit, 1L)
  expect_identical(req$options$low_speed_time, 60L)
})
