test_that("aei_geography validates source and geography", {
  expect_error(aei_geography("2025-09-15", source = "not_a_source"),
               regexp = "should be one of")
  expect_error(aei_geography("2025-09-15", geography = "not_a_geography"),
               regexp = "should be one of")
})

test_that("aei_geography errors informatively for pre-geographic releases", {
  expect_error(aei_geography("2025-02-10"),
               regexp = "does not contain geographic data")
  expect_error(aei_geography("2025-03-27"),
               regexp = "does not contain geographic data")
})

test_that("aei_geography reads the full files (network, slow)", {
  skip_on_cran()
  skip_if_not_slow()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = withr::local_tempdir())
  # Row counts of each file, from a separate read with Python
  expect_equal(nrow(aei_geography("2025-09-15")), 80541L)
  expect_equal(nrow(aei_geography("2025-09-15", geography = "state_us")), 26623L)
  expect_equal(nrow(aei_geography("2026-03-24")), 62486L)
  expect_equal(nrow(aei_geography("2026-03-24", geography = "state_us")), 23028L)
  expect_equal(nrow(aei_geography("2026-03-24", geography = "subregion")), 143918L)
})

test_that(".aei_geography_filter errors when no geographic column exists", {
  df <- data.frame(a = 1)
  expect_error(aieconindex:::.aei_geography_filter(df, "country", NULL),
               regexp = "geo_level")
})
