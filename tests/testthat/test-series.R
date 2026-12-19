# A tiny versioned-series file for offline tests of the chunked reader.
series_fixture <- function() {
  df <- data.frame(
    date_start = rep(c("2026-04-01", "2026-05-01", "2026-10-01"), each = 4),
    date_end   = rep(c("2026-05-01", "2026-06-01", "2026-11-01"), each = 4),
    geo_id     = rep(c("GLOBAL", "GBR", "USA", "US-CA"), 3),
    geo_level  = rep(c("global", "country", "country", "subregion"), 3),
    category_name = "overall",
    hierarchy_level = 0L,
    metric_id  = "use_case_work_pct",
    value      = c(40, 42, 44, 46, 41, 43, 45, 47, 50, 52, 54, 56),
    node_name  = "Overall, with a comma",
    node_external_id = "007",
    stringsAsFactors = FALSE
  )
  path <- tempfile(fileext = ".csv")
  utils::write.csv(df, path, row.names = FALSE)
  path
}

test_that("versioned ids are recognised and ordered after legacy releases", {
  expect_true(aieconindex:::.aei_is_versioned("v1.0"))
  expect_true(aieconindex:::.aei_is_versioned("v12.3"))
  expect_false(aieconindex:::.aei_is_versioned("release_2026_06_26"))
  ids <- c("v1.1", "release_2026_06_26", "v1.0", "release_2025_02_10", "v2.0")
  expect_equal(ids[aieconindex:::.aei_release_order(ids)],
               c("release_2025_02_10", "release_2026_06_26", "v1.0", "v1.1", "v2.0"))
})

test_that("months are normalised to date_start form", {
  m <- aieconindex:::.aei_month
  expect_equal(m("2026-10"), "2026-10-01")
  expect_equal(m("2026-10-17"), "2026-10-01")
  expect_equal(m(as.Date("2026-10-17")), "2026-10-01")
  expect_null(m(NULL))
  expect_error(m("Oct 2026"), "Could not parse month")
})

test_that("the chunked reader filters without changing types", {
  path <- series_fixture()
  on.exit(unlink(path))
  all <- aieconindex:::.aei_read_series_csv(path)
  expect_equal(nrow(all), 12L)
  expect_type(all$node_external_id, "character")
  expect_equal(all$node_external_id[1L], "007")
  f <- aieconindex:::.aei_series_filters(geo_level = "country", from = "2026-05")
  out <- aieconindex:::.aei_read_series_csv(path, f, chunk_rows = 5L)
  expect_equal(nrow(out), 4L)
  expect_setequal(out$geo_id, c("GBR", "USA"))
  expect_true(all(out$date_start >= "2026-05-01"))
  expect_type(out$hierarchy_level, "integer")
  none <- aieconindex:::.aei_read_series_csv(
    path, aieconindex:::.aei_series_filters(geo_id = "FRA"), chunk_rows = 5L)
  expect_equal(nrow(none), 0L)
  expect_named(none, names(all))
  # Chunk size equal to the row count still terminates
  same <- aieconindex:::.aei_read_series_csv(
    path, aieconindex:::.aei_series_filters(geo_id = "GBR"), chunk_rows = 12L)
  expect_equal(nrow(same), 3L)
})

test_that("aei_series_breaks lists documented changes offline", {
  b <- aei_series_breaks("v1.0")
  expect_s3_class(b, "aei_tbl")
  expect_named(b, c("version", "month", "source", "type", "note"))
  expect_true(all(c("break", "partial", "caveat", "reissued") %in% b$type))
  ai <- aei_series_breaks("v1.0", source = "claude_ai", from = "2026-06")
  expect_setequal(ai$month, c("2026-09-01", "2026-10-01"))
  expect_error(aei_series_breaks("v1.0", source = "x"), "should be one of")
})

test_that("breaks between two months pick the right rows", {
  between <- aieconindex:::.aei_breaks_between
  # May to October 2026 on claude_ai: Sept and Oct breaks, May re-issue
  b <- between("v1.0", "claude_ai", "2026-05-01", "2026-10-01")
  expect_setequal(b$month, c("2026-05-01", "2026-09-01", "2026-10-01"))
  # Order of months does not matter
  expect_equal(nrow(between("v1.0", "claude_ai", "2026-10-01", "2026-05-01")),
               nrow(b))
  # A break in the baseline month itself is not between the months
  b2 <- between("v1.0", "1p_api", "2026-08-01", "2026-09-01")
  expect_equal(nrow(b2), 0L)
  # Partial month on either side is flagged
  b3 <- between("v1.0", "claude_code", "2026-04-01", "2026-06-01")
  expect_equal(b3$type, "partial")
})

test_that("breaks are reported with the comparability message class", {
  b <- aieconindex:::.aei_breaks_between("v1.0", "claude_ai",
                                         "2026-05-01", "2026-10-01")
  expect_message(aieconindex:::.aei_breaks_inform(b, "v1.0", "claude_ai"),
                 class = "aei_comparability_message")
  expect_silent(aieconindex:::.aei_breaks_inform(b[0L, ], "v1.0", "claude_ai"))
})

test_that("unknown versions say no breaks are bundled", {
  expect_message(out <- aieconindex:::.aei_breaks_in("v9.9"),
                 "No breaks are bundled")
  expect_equal(nrow(out), 0L)
})

test_that("legacy releases are refused by the series functions", {
  expect_error(aei_series("2026-06-26"), "dated legacy release")
  expect_error(aei_compare_months("2026-04", "2026-04"), "with itself")
})

test_that("sha256 verification discards a mismatched download", {
  skip_if_not_installed("digest")
  path <- series_fixture()
  expect_error(aieconindex:::.aei_verify_sha256(path, "deadbeef", "x.csv"),
               "does not match")
  expect_false(file.exists(path))
  path2 <- series_fixture()
  on.exit(unlink(path2))
  good <- digest::digest(path2, algo = "sha256", file = TRUE)
  expect_true(aieconindex:::.aei_verify_sha256(path2, good, "x.csv"))
})

test_that("the v1.0 manifest is readable and lists every source (network)", {
  skip_on_cran()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = file.path(tempdir(), "aei-test-man"))
  on.exit(unlink(file.path(tempdir(), "aei-test-man"), recursive = TRUE), add = TRUE)
  m <- aieconindex:::.aei_manifest("v1.0")
  expect_true(all(c("claude_ai.csv", "claude_code.csv", "1p_api.csv") %in%
                    names(m$files)))
  expect_match(m$release, "^\\d{4}-\\d{2}$")
})
