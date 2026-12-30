# Hugging Face being down, changed or slow, and the files kept from before.

test_that("each way of failing stops with one clear message and keeps nothing", {
  dir <- local_empty_cache()
  get <- function() quiet(aei_download("2025-03-27", "task_pct_v2.csv"))
  local_site(down)
  expect_error(get(), "HTTP 503", class = "aei_error_http")
  local_site(function(req) httr2::response(404L))
  expect_error(get(), "File not found", class = "aei_error_not_found")
  local_site(function(req) stop("Could not resolve host"))
  expect_error(get(), "Could not resolve host", class = "aei_error_connection")
  local_site(page)
  expect_error(get(), "a web page", class = "aei_error_changed")
  local_site(empty)
  expect_error(get(), "did not return anything", class = "aei_error_changed")
  expect_length(list.files(dir, recursive = TRUE), 0L)
})

test_that("a list of files that is not one is an error, not an empty table", {
  local_empty_cache()
  reply <- function(text) {
    function(req) httr2::response(200L, headers = list(`Content-Type` = "application/json"),
                                  body = charToRaw(text))
  }
  for (f in list(page, empty, reply("[]"), reply('{"error": "x"}'), reply('[{"a": 1}]'))) {
    local_site(f)
    expect_error(aei_files("2025-03-27"), "a list of files", class = "aei_error_changed")
  }
  local_site(down)
  expect_error(aei_files("2025-03-27"), "HTTP 503", class = "aei_error_http")
})

test_that("a download that fails does not damage the copy from before", {
  dir <- local_empty_cache()
  dest <- file.path(dir, "release_2025_03_27", "x.csv")
  dir.create(dirname(dest))
  writeLines(c("a,b", "1,2"), dest)
  local_mocked_bindings(.aei_perform = function(req, url, path = NULL) {
    writeLines("a,b\n1", path)
    cli::cli_abort("Transferred a partial file", class = "aei_error_connection")
  })
  expect_error(quiet(aei_download("2025-03-27", "x.csv", use_cache = FALSE)),
               class = "aei_error_connection")
  expect_equal(aei_download("2025-03-27", "x.csv")$b, 2L)
  expect_equal(list.files(dirname(dest)), "x.csv")
})

test_that("with Hugging Face down, saved files are read and dated", {
  dir <- local_real_files()
  local_new_session()
  saved <- file.path(dir, "release_2025_03_27", "task_pct_v2.csv")
  Sys.setFileTime(saved, as.POSIXct("2026-12-05 12:00:00"))
  local_mocked_bindings(.aei_hf_list = function(...) {
    cli::cli_abort("Hugging Face returned HTTP 503", class = "aei_error_source")
  })
  expect_warning(x <- aei_index("2025-03-27"), "saved on 5 December 2026",
                 class = "aei_warning_saved_copy")
  expect_equal(x$pct[x$task_name == bug_fixing], 6.650740112321237)
  expect_warning(aei_geography("2025-09-15"), class = "aei_warning_saved_copy")
  # Not used when a fresh copy was asked for, or when there is none
  expect_error(aei_index("2025-03-27", use_cache = FALSE), "HTTP 503")
  expect_error(aei_index("2026-03-24", source = "1p_api"), "HTTP 503")
  expect_warning(r <- aei_releases(), "HTTP 503", class = "aei_warning_bundled")
  expect_equal(as.data.frame(r), as.data.frame(aei_releases(live = FALSE)),
               ignore_attr = TRUE)
  expect_error(aei_files("2027-01-01"), "a newer release would not be found")
})

test_that("a long wait asked for by a busy server is reported, not waited for", {
  busy <- function(wait) httr2::response(429L, headers = list(`Retry-After` = wait))
  transient <- .aei_request("https://example.org")$policies$retry_is_transient
  expect_true(transient(busy("5")))
  expect_false(transient(busy("3600")))
  expect_false(transient(httr2::response(404L)))
  local_site(function(req) busy("3600"))
  expect_error(aei_files("2025-03-27"), "3600 seconds")
})

test_that("any file can be read, and one that is no table is explained", {
  local_real_files()
  expect_equal(aei_download("2025-02-10", "release_2025_02_10/onet_task_mappings.csv"),
               aei_download("2025-02-10", "onet_task_mappings.csv"), ignore_attr = TRUE)
  jobs <- aei_download("labor_market_impacts", "2026_12/job_exposure.csv")
  expect_equal(jobs$observed_exposure[jobs$occ_code == "15-1251"], 0.7451)
  robots <- aei_download("robot_exposure", "robot_exposure_occupations.csv")
  expect_equal(robots$robot_exposure_index[robots$onetsoc_code == "53-3054.00"], 2.2235)
  tree <- aei_download("2025-09-15", "data/output/request_hierarchy_tree_claude_ai.json")
  expect_equal(tree$request_hierarchy[[1L]]$children[[1L]]$level, 1L)
  expect_error(aei_download("2025-09-15", "data/input/bea_us_state_gdp_2024.csv"),
               "bea_us_state_gdp_2024.csv", class = "aei_error_parse")
})

test_that("a path that leads out of the release is refused", {
  local_real_files()
  expect_error(aei_download("2025-02-10", "../../x.csv"), "inside")
  expect_error(aei_download("2025-02-10"), "are needed")
  expect_error(aei_download("2025-02-10", 1), "`path`")
  expect_error(aei_download("2025-02-10", "x.csv", use_cache = NA), "`use_cache`")
})

test_that("files of the monthly series are kept by release, since they change", {
  dir <- local_empty_cache()
  local_mocked_bindings(.aei_version_head = function(version) NULL)
  asked <- NULL
  local_site(function(req) {
    asked <<- req$url
    httr2::response(200L, body = charToRaw("# Data documentation"))
  })
  path <- quiet(aei_download("v1.0", "README.md"))
  expect_equal(readLines(path, warn = FALSE), "# Data documentation")
  expect_match(path, "v1.0/2026-10/README.md$")
  expect_match(asked, "resolve/031142af9fc9bc0bf3178a4e39fe02beaf93ff78/v1.0/README.md")
})

test_that("clearing the cache leaves the user's own files alone", {
  dir <- local_empty_cache()
  cached <- c("release_2026_06_26/data.csv", "labor_market_impacts/2026_03/x.csv",
              "robot_exposure/README.md", "v1.0/2026-10/release.json")
  own <- c("thesis.docx", "v1.0/notes.txt", "release_notes/draft.csv", "results/model.csv")
  for (f in file.path(dir, c(cached, own))) {
    dir.create(dirname(f), recursive = TRUE, showWarnings = FALSE)
    writeLines("x", f)
  }
  expect_null(quiet(aei_cache_clear()))
  expect_setequal(list.files(dir, recursive = TRUE), own)
  withr::local_options(aieconindex.cache_dir = 5)
  expect_error(aei_cache_clear(), "aieconindex.cache_dir")
})
