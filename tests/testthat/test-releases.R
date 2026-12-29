# The dated releases, on rows cut from each.

test_that("the usage table of all six dated releases can be read", {
  local_real_files()
  feb <- aei_index("2025-02-10")
  mar <- aei_index("2025-03-27")
  expect_named(feb, c("task_name", "pct"))
  expect_equal(feb$pct[feb$task_name == bug_fixing], 4.794204635770218)
  expect_equal(mar$pct[mar$task_name == bug_fixing], 6.650740112321237)
  uk <- function(r, ...) one(aei_index(r, ...), geo_id = "GB", cluster_name = bug_fixing,
                             variable = "onet_task_pct")
  expect_equal(uk("2025-09-15"), 1.8080987070945724)
  expect_equal(uk("2026-03-24"), 1.1653516964509745)
  expect_equal(one(aei_index("2026-01-15"), geo_id = "GB", facet = "country",
                   variable = "usage_pct"), 3.0710838854856854)
  june <- aei_index()
  expect_equal(attr(june, "aei_query")$release, "release_2026_06_26")
  expect_equal(one(june, geo_id = "GBR", metric_id = "usage_per_capita_index",
                   date_start = "2026-05-01"), 3.35)
  expect_equal(unique(aei_index("2025-09-15", source = "1p_api")$geo_id), "GLOBAL")
})

test_that("what a release does not have is an error that says so", {
  local_real_files()
  expect_error(aei_index("2025-02-10", source = "1p_api"), class = "aei_error_not_available")
  expect_error(aei_index("2026-01-15", variant = "enriched"), class = "aei_error_not_available")
  expect_error(aei_geography("2025-02-10"), class = "aei_error_not_available")
  expect_error(aei_geography("2026-03-24", source = "1p_api"), class = "aei_error_not_available")
  expect_error(aei_geography("2025-09-15", geography = "subregion"),
               class = "aei_error_not_available")
  expect_error(aei_tasks("2026-01-15"), class = "aei_error_not_available")
  expect_error(aei_index("v1.0"), "aei_panel")
  expect_error(aei_index("robot_exposure"), "aei_download")
  expect_error(aei_index("2025-02-11"), "no release")
})

test_that("a table that has lost a column is an error", {
  dir <- local_real_files()
  f <- file.path(dir, "release_2025_03_27", "task_pct_v2.csv")
  writeLines(sub("pct", "share", readLines(f)), f)
  expect_error(aei_index("2025-03-27"), "no longer has the column", class = "aei_error_changed")
})

test_that("Namibia is a country, not a missing value", {
  local_real_files()
  raw <- aei_index("2026-03-24")
  expect_false(anyNA(raw$geo_id))
  expect_equal(one(raw, geo_id = "NA", facet = "country", variable = "usage_count"), 151)
  expect_equal(unique(aei_geography("2026-03-24", country = "NAM")$geo_id), "NA")
  expect_equal(unique(aei_geography("2026-03-24", country = "NA")$geo_id), "NA")
})

test_that("a country is found in every release, under either code", {
  local_real_files()
  sept <- aei_geography("2025-09-15", country = "GBR")
  expect_equal(unique(sept$geo_id), "GBR")
  expect_equal(one(sept, variable = "usage_per_capita_index"), 2.6652636438018495)
  mar <- aei_geography("2026-03-24", country = "GBR")
  expect_equal(one(mar, facet = "country", variable = "usage_pct"), 3.5869)
  for (code in c("GB", "gb", "gbr")) {
    expect_equal(aei_geography("2026-03-24", country = code), mar, ignore_attr = TRUE)
  }
  june <- aei_geography("2026-06-26", country = "GB")
  expect_equal(unique(june$geo_id), "GBR")
  both <- aei_geography("2025-09-15", country = c("USA", "GBR"))
  expect_equal(nrow(both), nrow(sept) + nrow(aei_geography("2025-09-15", country = "USA")))
})

test_that("states and subregions are found in each layout", {
  local_real_files()
  expect_equal(one(aei_geography("2025-09-15", geography = "state_us"), facet = "state_us",
                   variable = "usage_count"), 52617)
  mar <- aei_geography("2026-03-24", geography = "state_us")
  expect_equal(unique(mar$geo_id), "US-CA")
  expect_equal(one(mar, facet = "country-state", variable = "usage_count"), 41038)
  uk <- aei_geography("2026-01-15", geography = "subregion", country = "GBR")
  expect_setequal(uk$geo_id, c("GB-ENG", "GB-SCT"))
  june <- aei_geography("2026-06-26", geography = "subregion", country = "gb")
  expect_equal(one(june, geo_id = "GB-ENG", metric_id = "usage_pct",
                   date_start = "2026-05-01"), 95.22)
})

test_that("a place that is not there is never passed over in silence", {
  local_real_files()
  expect_error(aei_geography("2026-03-24", country = "UK"), "United Kingdom")
  expect_error(aei_geography("2026-03-24", country = "Germany"), "Unknown country")
  expect_error(aei_geography("2026-03-24", country = NA), "Namibia")
  expect_warning(out <- aei_geography("2026-03-24", country = c("GBR", "PRK")), "PRK",
                 class = "aei_warning_no_rows")
  expect_equal(unique(out$geo_id), "GB")
  expect_warning(none <- aei_geography("2026-03-24", country = "PRK"),
                 class = "aei_warning_no_rows")
  expect_equal(vapply(none, class, ""), vapply(out, class, ""))
})

test_that("each country has both of its codes", {
  expect_equal(anyDuplicated(.aei_iso2), 0L)
  expect_equal(anyDuplicated(.aei_iso3), 0L)
  expect_length(.aei_iso3, 252L)
  expect_equal(.aei_iso2[match(c("GBR", "NAM", "CHE", "KOR", "PRK"), .aei_iso3)],
               c("GB", "NA", "CH", "KR", "KP"))
})

test_that("the task statements link the usage table to occupations", {
  local_real_files()
  st <- aei_tasks("2025-09-15")
  hit <- st[tolower(st$Task) == bug_fixing, ]
  expect_true("Software Developers, Systems Software" %in% hit$Title)
})

test_that("releases are listed newest first, with new ones from Hugging Face", {
  r <- aei_releases(live = FALSE)
  expect_equal(r$release_id[c(1L, 2L, 7L)], c("v1.0", "release_2026_06_26", "release_2025_02_10"))
  expect_equal(r$release_date[7L], as.Date("2025-02-10"))
  local_empty_cache()
  known <- c("v1.0", "v1.1", "release_2025_02_10", "release_2027_02_01", "robot_exposure")
  local_mocked_bindings(.aei_hf_list = function(...) {
    data.frame(type = "directory", path = known, size = 0)
  })
  live <- aei_releases()
  expect_equal(live$release_id, c("v1.1", "v1.0", "release_2027_02_01", "release_2025_02_10"))
  expect_true(is.na(live$sample_window[3L]))
  expect_equal(vapply(live, function(x) class(x)[1L], ""), vapply(r, function(x) class(x)[1L], ""))
  expect_message(id <- .aei_resolve_release("latest"), "newer than this version")
  expect_equal(id, "release_2027_02_01")
  # Folders under other names: the list that comes with the package, and a warning
  known <- "something_else"
  local_new_session()
  expect_warning(aei_releases(), "No releases were found", class = "aei_warning_bundled")
})
