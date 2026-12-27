fixture_csv <- function() test_path("fixtures", "panel-v1.csv")

# A fake target for release 2026-10 of v1.0 whose manifest describes the
# fixture, so that the reader can be exercised without the network.
fixture_target <- function(rows = 16L, is_head = TRUE) {
  m <- aieconindex:::.aei_bundled_target("v1.0", "2026-10")$manifest
  m$files[["claude_code.csv"]]$rows <- rows
  list(version = "v1.0", release = "2026-10",
       revision = "031142af9fc9bc0bf3178a4e39fe02beaf93ff78",
       manifest = m, is_head = is_head)
}

# Put the fixture in a temporary cache as release 2026-10 of v1.0.
local_fixture_cache <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(aieconindex.cache_dir = dir, .local_envir = env)
  dest <- file.path(dir, "v1.0", "2026-10", "claude_code.csv")
  dir.create(dirname(dest), recursive = TRUE)
  file.copy(fixture_csv(), dest)
  dir
}

# The table without its provenance attribute, to compare two reads.
strip_query <- function(x) {
  attr(x, "aei_query") <- NULL
  class(x) <- "data.frame"
  x
}

# Write the fixture as a single Parquet shard, as Hugging Face does.
fixture_parquet <- function(path) {
  df <- aieconindex:::.aei_read_panel_csv(fixture_csv())
  arrow::write_parquet(df, path)
  path
}

test_that("months are normalised to date_start form", {
  m <- aieconindex:::.aei_months
  expect_equal(m("2026-10"), "2026-10-01")
  expect_equal(m("2026-10-17"), "2026-10-01")
  expect_equal(m(as.Date(c("2026-10-17", "2026-10-02", "2026-11-30"))),
               c("2026-10-01", "2026-11-01"))
  expect_null(m(NULL))
  expect_error(m("Oct 2026"), "Could not parse month")
  expect_error(m(as.Date(NA)), "must not be missing")
})

test_that("filters are validated and keyed by column", {
  f <- aieconindex:::.aei_panel_filters(geo_id = "GBR", hierarchy_level = 0,
                                        month = c("2026-04", "2026-10"))
  expect_named(f, c("geo_id", "hierarchy_level", "date_start"))
  expect_type(f$hierarchy_level, "integer")
  expect_equal(f$date_start, c("2026-04-01", "2026-10-01"))
  expect_length(aieconindex:::.aei_panel_filters(), 0L)
  expect_error(aieconindex:::.aei_panel_filters(geo_id = 1), "character vector")
  expect_error(aieconindex:::.aei_panel_filters(hierarchy_level = 0.5), "whole numbers")
})

test_that("the chunked CSV reader filters without changing types", {
  all <- aieconindex:::.aei_read_panel_csv(fixture_csv())
  expect_equal(nrow(all), 16L)
  expect_type(all$node_external_id, "character")
  expect_true("007" %in% all$node_external_id)
  # A literal "NA" stays text; an empty field is missing
  expect_true("NA" %in% all$node_name)
  expect_equal(sum(is.na(all$node_external_id)), 1L)
  expect_type(all$hierarchy_level, "integer")
  f <- aieconindex:::.aei_panel_filters(geo_level = "country",
                                        month = c("2026-05", "2026-10"))
  out <- aieconindex:::.aei_read_panel_csv(fixture_csv(), f, chunk_rows = 5L)
  expect_equal(nrow(out), 6L)
  expect_setequal(out$geo_id, c("GBR", "USA"))
  none <- aieconindex:::.aei_read_panel_csv(
    fixture_csv(), aieconindex:::.aei_panel_filters(geo_id = "FRA"),
    chunk_rows = 5L)
  expect_equal(nrow(none), 0L)
  expect_named(none, names(all))
  # A chunk size equal to the row count still terminates
  same <- aieconindex:::.aei_read_panel_csv(
    fixture_csv(), aieconindex:::.aei_panel_filters(geo_id = "GBR"),
    chunk_rows = 16L)
  expect_equal(nrow(same), 7L)
})

test_that("tidying gives Date months, schema order and a sorted key", {
  raw <- aieconindex:::.aei_read_panel_csv(fixture_csv())
  out <- aieconindex:::.aei_panel_tidy(raw[nrow(raw):1L, rev(names(raw))])
  expect_named(out, names(aieconindex:::.aei_panel_classes))
  expect_s3_class(out$date_start, "Date")
  expect_s3_class(out$date_end, "Date")
  expect_false(is.unsorted(out$date_start))
  expect_equal(out$date_start[1L], as.Date("2026-04-01"))
  expect_equal(nrow(out), 16L)
})

test_that("the Parquet reader returns the same table as the CSV reader", {
  skip_if_not_installed("arrow")
  pq <- fixture_parquet(withr::local_tempfile(fileext = ".parquet"))
  f <- aieconindex:::.aei_panel_filters(geo_id = c("GBR", "USA"),
                                        category_name = "overall",
                                        hierarchy_level = 0,
                                        month = "2026-10")
  a <- aieconindex:::.aei_panel_tidy(aieconindex:::.aei_read_parquet(pq, f))
  b <- aieconindex:::.aei_panel_tidy(aieconindex:::.aei_read_panel_csv(fixture_csv(), f))
  expect_equal(nrow(a), 2L)
  expect_equal(a, b)
  all_pq <- aieconindex:::.aei_panel_tidy(aieconindex:::.aei_read_parquet(pq))
  all_csv <- aieconindex:::.aei_panel_tidy(aieconindex:::.aei_read_panel_csv(fixture_csv()))
  expect_equal(all_pq, all_csv)
})

test_that("versions and releases are parsed", {
  rv <- aieconindex:::.aei_resolve_version
  expect_equal(rv("v1.0"), "v1.0")
  expect_equal(rv("1.0"), "v1.0")
  expect_equal(rv("latest", live = character(0L)), "v1.0")
  expect_equal(rv("latest", live = c("v1.0", "v1.10", "v1.2")), "v1.10")
  expect_equal(rv("v1.1", live = c("v1.0", "v1.1")), "v1.1")
  expect_error(rv("v9.9", live = character(0L)), "Unknown version")
  expect_error(rv("one"), "Could not parse version")
  nr <- aieconindex:::.aei_normalise_release
  expect_equal(nr("2026-10"), "2026-10")
  expect_equal(nr("release-2026-10"), "2026-10")
  expect_equal(nr("2026_10"), "2026-10")
  expect_equal(nr("latest"), "latest")
  expect_error(nr("October"), "Could not parse release")
})

test_that("release-2026-10 of v1.0 is bundled with its manifest and commit", {
  t <- aieconindex:::.aei_bundled_target("v1.0", "2026-10")
  expect_equal(t$release, "2026-10")
  expect_equal(t$manifest$release, "2026-10")
  expect_equal(t$manifest$data_through, "2026-10-31")
  expect_equal(t$revision, "031142af9fc9bc0bf3178a4e39fe02beaf93ff78")
  expect_equal(t$manifest$files[["claude_ai.csv"]]$rows, 15168807)
  expect_match(t$manifest$files[["claude_ai.csv"]]$sha256, "^[0-9a-f]{64}$")
  expect_null(aieconindex:::.aei_bundled_target("v1.0", "2025-01"))
})

test_that("a pinned release reads from its commit", {
  url <- aieconindex:::.aei_resolve_url("v1.0", "claude_ai.csv",
                                        "031142af9fc9bc0bf3178a4e39fe02beaf93ff78")
  expect_equal(url, paste0("https://huggingface.co/datasets/Anthropic/EconomicIndex/",
                           "resolve/031142af9fc9bc0bf3178a4e39fe02beaf93ff78/",
                           "v1.0/claude_ai.csv"))
  expect_equal(aieconindex:::.aei_resolve_url("v1.0", "claude_ai.csv"),
               paste0(aieconindex:::.aei_resolve_base, "/v1.0/claude_ai.csv"))
})

test_that("SHA-256 verification discards a mismatched download", {
  path <- withr::local_tempfile(fileext = ".csv")
  file.copy(fixture_csv(), path)
  fake_hash <- function(p) strrep("a", 64L)
  expect_error(aieconindex:::.aei_check_sha256(path, strrep("b", 64L), "x.csv",
                                               hash = fake_hash),
               "does not match")
  expect_false(file.exists(path))
  file.copy(fixture_csv(), path)
  expect_true(aieconindex:::.aei_check_sha256(path, strrep("A", 64L), "x.csv",
                                              hash = fake_hash))
  expect_warning(aieconindex:::.aei_check_sha256(path, strrep("a", 64L), "y.csv",
                                                 hash = function(p) NA_character_),
                 "not verified")
})

test_that("the SHA-256 helper matches a known digest", {
  path <- withr::local_tempfile()
  writeBin(charToRaw("abc"), path)
  got <- aieconindex:::.aei_sha256(path)
  skip_if(is.na(got), "No SHA-256 implementation available")
  expect_equal(got, "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
})

test_that("aei_panel reads a cached pinned release offline", {
  local_fixture_cache()
  local_mocked_bindings(.aei_version_head = function(version) NULL)
  expect_message(
    out <- aei_panel("claude_code", geo_id = "GBR", category_name = "overall",
                     version = "v1.0", release = "2026-10", format = "csv"),
    class = "aei_comparability_message"
  )
  expect_s3_class(out, "aei_tbl")
  expect_equal(out$date_start, as.Date(c("2026-04-01", "2026-05-01", "2026-10-01")))
  expect_equal(out$value, c(42, 43, 52.25))
  q <- attr(out, "aei_query")
  expect_equal(q$version, "v1.0")
  expect_equal(q$data_release, "2026-10")
  expect_equal(q$revision, "031142af9fc9bc0bf3178a4e39fe02beaf93ff78")
  expect_equal(q$format, "csv")
  expect_s3_class(q$breaks$date_start, "Date")
  expect_true(all(q$breaks$source == "claude_code"))
  expect_output(print(out), "documented break")
  # One month without a documented change reads without a message
  expect_no_message(
    aei_panel("claude_code", month = "2026-05", version = "v1.0",
              release = "2026-10", format = "csv")
  )
})

test_that("offline, latest falls back to the newest cached or bundled release", {
  local_fixture_cache()
  local_mocked_bindings(.aei_version_head = function(version) NULL,
                        .aei_live_versions = function() character(0L))
  expect_message(
    out <- aei_panel("claude_code", month = "2026-05", format = "csv"),
    "newest known here"
  )
  expect_equal(attr(out, "aei_query")$data_release, "2026-10")
})

test_that("Parquet is refused for a release that may not be the newest", {
  local_fixture_cache()
  local_mocked_bindings(.aei_version_head = function(version) NULL)
  expect_error(
    aei_panel("claude_code", version = "v1.0", release = "2026-10",
              format = "parquet"),
    "only the newest release|arrow"
  )
})

test_that("cached verified Parquet shards are read and match the CSV", {
  skip_if_not_installed("arrow")
  dir <- local_fixture_cache()
  pdir <- file.path(dir, "v1.0", "2026-10", "parquet", "claude_code")
  dir.create(pdir, recursive = TRUE)
  fixture_parquet(file.path(pdir, "0000.parquet"))
  jsonlite::write_json(list(release = "2026-10", shards = "0000.parquet"),
                       file.path(pdir, "verified.json"))
  local_mocked_bindings(.aei_version_head = function(version) NULL)
  pq <- suppressMessages(aei_panel("claude_code", version = "v1.0",
                                   release = "2026-10", format = "parquet"))
  csv <- suppressMessages(aei_panel("claude_code", version = "v1.0",
                                    release = "2026-10", format = "csv"))
  expect_equal(attr(pq, "aei_query")$format, "parquet")
  expect_equal(strip_query(pq), strip_query(csv))
})

test_that("a Parquet conversion that does not match the manifest is not used", {
  skip_if_not_installed("arrow")
  local_fixture_cache()
  src <- fixture_parquet(withr::local_tempfile(fileext = ".parquet"))
  sha <- aieconindex:::.aei_sha256(src)
  skip_if(is.na(sha), "No SHA-256 implementation available")
  local_mocked_bindings(
    .aei_parquet_listing = function(version, source) {
      data.frame(path = "v1.0/claude_code/0000.parquet", size = 1,
                 sha256 = sha, stringsAsFactors = FALSE)
    },
    .aei_download = function(url, dest, quiet = FALSE) {
      file.copy(src, dest, overwrite = TRUE)
      dest
    }
  )
  stale <- fixture_target(rows = 999L)
  info <- stale$manifest$files[["claude_code.csv"]]
  expect_message(
    res <- aieconindex:::.aei_parquet_shards(stale, "claude_code", info,
                                             use_cache = FALSE),
    "does not match release"
  )
  expect_null(res)
  expect_error(
    aieconindex:::.aei_parquet_shards(stale, "claude_code", info,
                                      use_cache = FALSE, strict = TRUE),
    "does not match release"
  )
  good <- fixture_target(rows = 16L)
  paths <- aieconindex:::.aei_parquet_shards(good, "claude_code",
                                             good$manifest$files[["claude_code.csv"]],
                                             use_cache = FALSE)
  expect_length(paths, 1L)
  expect_true(file.exists(file.path(dirname(paths), "verified.json")))
})

test_that("an older release is found by walking back through the manifest's commits", {
  manifests <- list(c3 = "2026-12", c2 = "2026-11", c1 = "2026-10")
  local_mocked_bindings(
    .aei_hf_commits = function(max_pages = 20L) c("c4", "c3", "c2b", "c2", "c1b", "c1", "c0"),
    .aei_hf_last_commit = function(path, revision = "main") {
      switch(revision, main = "c3", c2b = "c2", c1b = "c1", c0 = NULL, NULL)
    },
    .aei_fetch_manifest = function(version, revision) {
      list(release = manifests[[revision]], files = list())
    }
  )
  withr::local_options(aieconindex.cache_dir = withr::local_tempdir())
  found <- aieconindex:::.aei_find_release("v1.0", "2026-11")
  expect_equal(found$revision, "c2")
  expect_false(found$is_head)
  expect_error(aieconindex:::.aei_find_release("v1.0", "2026-05"),
               "was not found")
})

test_that("legacy readers refuse a versioned release", {
  expect_error(aieconindex:::.aei_resolve_release("v1.0"), "aei_panel")
  expect_equal(aieconindex:::.aei_resolve_release("v1.0", allow_versioned = TRUE),
               "v1.0")
  expect_error(aei_compare_months("2026-04", "2026-04"), "with itself")
  expect_error(aei_compare_months(c("2026-04", "2026-05"), "2026-06"),
               "single month")
})

test_that("aei_compare_months diffs two cached months and flags breaks", {
  local_fixture_cache()
  local_mocked_bindings(.aei_version_head = function(version) NULL)
  expect_message(
    d <- aei_compare_months("2026-04", "2026-10", source = "claude_code",
                            category_name = "overall", version = "v1.0",
                            release = "2026-10", format = "csv"),
    class = "aei_comparability_message"
  )
  expect_equal(nrow(d), 4L)
  expect_equal(d$delta[d$geo_id == "GBR"], 52.25 - 42)
  expect_equal(attr(d, "aei_query")$breaks$field,
               c("series_start", "session_scope"))
})

test_that("a filter that matches nothing gives a warning, with the reason", {
  local_fixture_cache()
  local_mocked_bindings(.aei_version_head = function(version) NULL)
  read <- function(...) {
    aei_panel("claude_code", ..., version = "v1.0", release = "2026-10", format = "csv")
  }
  expect_warning(out <- read(geo_id = "UK"), "three-letter country code",
                 class = "aei_warning_no_rows")
  expect_equal(nrow(out), 0L)
  # Some values match and one does not
  expect_warning(out <- suppressMessages(read(geo_id = c("GBR", "usa"))), "\"usa\"",
                 class = "aei_warning_no_rows")
  expect_equal(unique(out$geo_id), "GBR")
  expect_warning(read(geo_level = "state"), "geo_level is", class = "aei_warning_no_rows")
  expect_warning(read(category_name = "occupation"), "category_name is",
                 class = "aei_warning_no_rows")
  # A range of months that runs past the data is only noted
  expect_message(read(month = c("2026-05", "2027-03")), "2027-03",
                 class = "aei_message_no_rows")
  expect_warning(read(month = "2027-03"), "2027-03", class = "aei_warning_no_rows")
})

test_that("the reason Hugging Face could not be read is passed on", {
  local_fixture_cache()
  httr2::local_mocked_responses(function(req) httr2::response(status_code = 503L))
  local_mocked_bindings(.aei_request = function(url) {
    httr2::req_error(httr2::request(url), is_error = function(resp) FALSE)
  })
  live <- aieconindex:::.aei_live_cache
  old <- as.list(live)
  rm(list = ls(live), envir = live)
  withr::defer({
    rm(list = ls(live), envir = live)
    list2env(old, envir = live)
  })
  expect_message(aei_panel("claude_code", month = "2026-05", format = "csv"), "HTTP 503")
  expect_error(aei_panel("claude_code", version = "v1.0", release = "2027-05"),
               "HTTP 503", class = "aei_error_connection")
})

test_that("the newest v1.0 release resolves and its manifest is complete (network)", {
  skip_on_cran()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = withr::local_tempdir())
  t <- aieconindex:::.aei_panel_target("v1.0", "latest")
  expect_true(all(c("claude_ai.csv", "claude_code.csv", "1p_api.csv") %in%
                    names(t$manifest$files)))
  expect_match(t$release, "^\\d{4}-\\d{2}$")
  expect_match(t$revision, "^[0-9a-f]{40}$")
  expect_true(t$is_head)
})

test_that("aei_panel reads Claude Code from Hugging Face (network)", {
  skip_on_cran()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = withr::local_tempdir())
  out <- suppressMessages(aei_panel("claude_code", category_name = "overall",
                                    metric_id = "use_case_work_pct",
                                    version = "v1.0", release = "2026-10"))
  expect_s3_class(out, "aei_tbl")
  expect_equal(min(out$date_start), as.Date("2026-04-01"))
  expect_equal(max(out$date_start), as.Date("2026-10-01"))
  expect_true(all(out$geo_id == "GLOBAL"))
  expect_equal(anyDuplicated(out$date_start), 0L)
})

test_that("Parquet and CSV give the same 1P API panel (network, slow)", {
  skip_on_cran()
  skip_if_not_slow()
  skip_if_offline()
  skip_if_not_installed("arrow")
  withr::local_options(aieconindex.cache_dir = withr::local_tempdir())
  pq <- suppressMessages(aei_panel("1p_api", category_name = "soc_occupation",
                                   hierarchy_level = 1, format = "parquet"))
  csv <- suppressMessages(aei_panel("1p_api", category_name = "soc_occupation",
                                    hierarchy_level = 1, format = "csv",
                                    release = attr(pq, "aei_query")$data_release))
  expect_equal(strip_query(pq), strip_query(csv))
})

test_that("a versioned release is cited in the form of its README", {
  b <- aei_cite("v1.0 release-2026-10", format = "bibtex", method = FALSE)
  expect_match(b, "@misc{aei-release-2026-10-v1.0,", fixed = TRUE)
  expect_match(b, "Anthropic Economic Index data (release-2026-10, v1.0)", fixed = TRUE)
  expect_match(aei_cite("v1.0", method = FALSE), "release-2026-10, v1.0", fixed = TRUE)
  expect_s3_class(aei_cite("v1.0 release-2026-10", format = "bibentry",
                           method = FALSE), "bibentry")
})
