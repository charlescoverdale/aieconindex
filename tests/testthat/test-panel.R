# The monthly series. fixtures/panel-v1.csv is made up, to hold awkward cells:
# an id with leading zeros, a name that is "NA", an empty id.

fixture <- function() test_path("fixtures", "panel-v1.csv")

# The table as the Claude Code file of release 2026-10, already downloaded.
local_panel <- function(env = parent.frame()) {
  dir <- local_empty_cache(env)
  dest <- file.path(dir, "v1.0", "2026-10", "claude_code.csv")
  dir.create(dirname(dest), recursive = TRUE)
  file.copy(fixture(), dest)
  local_mocked_bindings(.aei_version_head = function(version) NULL, .env = env)
  dir
}
code <- function(..., format = "csv") {
  aei_panel("claude_code", ..., version = "v1.0", release = "2026-10", format = format)
}

test_that("filters pick the rows asked for and leave the cells as published", {
  local_panel()
  expect_message(uk <- code(geo_id = "GBR", category_name = "overall"),
                 class = "aei_comparability_message")
  expect_equal(uk$date_start, as.Date(c("2026-04-01", "2026-05-01", "2026-10-01")))
  expect_equal(uk$value, c(42, 43, 52.25))
  q <- attr(uk, "aei_query")
  expect_equal(q$revision, "031142af9fc9bc0bf3178a4e39fe02beaf93ff78")
  expect_equal(q$breaks$field, c("series_start", "session_scope"))
  all <- quiet(code())
  expect_equal(nrow(all), 16L)
  expect_true(all(c("007", "4.A.1.a.1") %in% all$node_external_id))
  expect_true("NA" %in% all$node_name)
  expect_equal(sum(is.na(all$node_external_id)), 1L)
  expect_equal(nrow(quiet(code(month = as.Date("2026-10-17"), hierarchy_level = 0))), 5L)
  # A month without a documented change is read without a message
  expect_no_message(code(month = "2026-05"))
})

test_that("a large file read in pieces gives the same rows", {
  f <- .aei_panel_filters(geo_id = "GBR")
  whole <- .aei_read_panel_csv(fixture(), f)
  expect_equal(nrow(whole), 7L)
  for (n in c(1L, 5L, 16L)) {
    expect_equal(.aei_read_panel_csv(fixture(), f, chunk_rows = n), whole)
  }
})

test_that("a filter that matches nothing gives a warning with the reason, and the same columns", {
  local_panel()
  expect_warning(none <- code(geo_id = "UK"), "three-letter country code",
                 class = "aei_warning_no_rows")
  expect_equal(nrow(none), 0L)
  type <- function(x) vapply(x, function(z) class(z)[1L], "")
  expect_equal(type(none), type(quiet(code())))
  expect_warning(some <- quiet(code(geo_id = c("GBR", "usa"))), "\"usa\"",
                 class = "aei_warning_no_rows")
  expect_equal(unique(some$geo_id), "GBR")
  expect_warning(code(category_name = "occupation"), "category_name is",
                 class = "aei_warning_no_rows")
  # A range of months that runs past the data is only noted
  expect_message(code(month = c("2026-05", "2027-03")), "2027-03",
                 class = "aei_message_no_rows")
  expect_warning(code(month = "2027-03"), "2027-03", class = "aei_warning_no_rows")
})

test_that("a filter of the wrong kind is an error that names it", {
  expect_error(aei_panel("claude"), "`source`")
  expect_error(aei_panel(geo_id = 5), "`geo_id`")
  expect_error(aei_panel(metric_id = NA), "`metric_id`")
  expect_error(aei_panel(hierarchy_level = 0.5), "`hierarchy_level`")
  for (m in list("2026-13", "Oct 2026", 202610, NA, character())) {
    expect_error(aei_panel(month = m), "`month`")
  }
  expect_error(aei_panel(version = "two"), "`version`")
  expect_error(aei_panel(release = "October"), "`release`")
  expect_error(aei_panel(format = "xlsx"), "`format`")
  expect_error(aei_panel(use_cache = "no"), "`use_cache`")
})

test_that("offline, the newest release known here is used and named", {
  local_panel()
  local_site(down)
  local_new_session()
  local_mocked_bindings(.aei_live_versions = function() character())
  expect_message(out <- aei_panel("claude_code", month = "2026-05", format = "csv"),
                 "using release \"2026-10\"")
  expect_equal(attr(out, "aei_query")$data_release, "2026-10")
  expect_error(aei_panel("claude_code", version = "v1.0", release = "2027-05"),
               class = "aei_error_source")
})

test_that("a download that is not the published file is thrown away", {
  dir <- local_empty_cache()
  local_mocked_bindings(.aei_version_head = function(version) NULL)
  local_site(function(req) {
    httr2::response(200L, body = readBin(fixture(), "raw", 1e5))
  })
  expect_error(quiet(code()), "SHA-256", class = "aei_error_changed")
  expect_length(list.files(dir, pattern = "csv", recursive = TRUE), 0L)
  # The check itself, on the example in the standard (FIPS 180-2)
  f <- withr::local_tempfile()
  writeBin(charToRaw("abc"), f)
  expect_equal(.aei_sha256(f),
               "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
})

test_that("a file that has lost a column is an error", {
  dir <- local_panel()
  f <- file.path(dir, "v1.0", "2026-10", "claude_code.csv")
  writeLines(sub("metric_id", "metric", readLines(f)), f)
  expect_error(quiet(code()), "metric_id", class = "aei_error_changed")
})

test_that("Parquet gives the same table as CSV, and is not used if it lags behind", {
  skip_if_not_installed("arrow")
  dir <- local_panel()
  src <- withr::local_tempfile(fileext = ".parquet")
  arrow::write_parquet(.aei_read_panel_csv(fixture()), src)
  rows <- 16L
  target <- .aei_bundled_target("v1.0", "2026-10")
  target$manifest$files[["claude_code.csv"]]$rows <- rows
  target$is_head <- TRUE
  local_mocked_bindings(
    .aei_panel_target = function(...) target,
    .aei_parquet_listing = function(...) {
      data.frame(path = "v1.0/claude_code/0000.parquet", sha256 = .aei_sha256(src))
    },
    .aei_download = function(url, dest) {
      file.copy(src, dest, overwrite = TRUE)
      dest
    }
  )
  pq <- quiet(code(format = "parquet"))
  expect_equal(attr(pq, "aei_query")$format, "parquet")
  expect_equal(pq, quiet(code(format = "csv")), ignore_attr = "aei_query")
  some <- quiet(code(geo_id = c("GBR", "USA"), month = "2026-10", format = "parquet"))
  expect_equal(some, quiet(code(geo_id = c("GBR", "USA"), month = "2026-10")),
               ignore_attr = "aei_query")
  target$manifest$files[["claude_code.csv"]]$rows <- 999L
  expect_error(quiet(aei_panel("claude_code", use_cache = FALSE, format = "parquet")),
               "does not match release")
})

test_that("versions are ordered as versions, not as text", {
  local_mocked_bindings(.aei_live_versions = function() c("v1.0", "v1.10", "v1.2"))
  expect_equal(.aei_resolve_version("latest"), "v1.10")
  expect_equal(.aei_resolve_version("1.2"), "v1.2")
  expect_error(.aei_resolve_version("v9.9"), "no version")
})

test_that("an older release is found in the history of its manifest", {
  local_empty_cache()
  manifests <- list(c3 = "2026-12", c2 = "2026-11", c1 = "2026-10")
  local_mocked_bindings(
    .aei_hf_commits = function(...) c("c4", "c3", "c2b", "c2", "c1b", "c1", "c0"),
    .aei_hf_last_commit = function(path, revision = "main") {
      switch(revision, main = "c3", c2b = "c2", c1b = "c1", NULL)
    },
    .aei_fetch_manifest = function(version, revision) {
      list(release = manifests[[revision]], files = list())
    }
  )
  expect_equal(.aei_find_release("v1.0", "2026-11")$revision, "c2")
  expect_error(.aei_find_release("v1.0", "2026-05"), "was not found")
})
