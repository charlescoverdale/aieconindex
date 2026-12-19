test_that("aei_labor_market validates the table argument", {
  expect_error(aei_labor_market("not_a_table"),
               regexp = "should be one of")
})

test_that("labor market vintages resolve offline", {
  r <- aieconindex:::.aei_resolve_lm_vintage
  expect_equal(r("latest", live = character(0L)), "2026_12")
  expect_equal(r("latest", live = c("2026_03", "2027_06")), "2027_06")
  expect_equal(r("2026-03", live = character(0L)), "2026_03")
  expect_equal(r("2026_12", live = character(0L)), "2026_12")
  expect_error(r("2025_01", live = character(0L)), "Unknown labor market vintage")
  expect_error(r("march", live = character(0L)), "Could not parse vintage")
})

test_that("aei_labor_market reads inside the vintage folder", {
  expect_equal(aieconindex:::.aei_lm_relpath("job_exposure", "2026_03"),
               "2026_03/job_exposure.csv")
  url <- aieconindex:::.aei_resolve_url(
    "labor_market_impacts",
    aieconindex:::.aei_lm_relpath("task_penetration", "2026_03"))
  expect_match(url, "labor_market_impacts/2026_03/task_penetration.csv",
               fixed = TRUE)
})

test_that("the task crosswalk has its own function and needs 2026_12", {
  expect_error(aei_labor_market("task_matches"), "aei_task_matches")
  expect_error(aei_task_matches(vintage = "2026_03"),
               regexp = "not available in vintage")
})

test_that("aei_labor_market fetches each vintage (network)", {
  skip_on_cran()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = file.path(tempdir(), "aei-test-lm"))
  on.exit(unlink(file.path(tempdir(), "aei-test-lm"), recursive = TRUE), add = TRUE)
  out <- aei_labor_market("job_exposure")
  expect_s3_class(out, "aei_tbl")
  expect_true(nrow(out) > 0L)
  q <- attr(out, "aei_query")
  expect_equal(q$endpoint, "labor_market")
  expect_match(q$release, "^labor_market_impacts/\\d{4}_\\d{2}$")
  old <- aei_labor_market("job_exposure", vintage = "2026_03")
  expect_true(nrow(old) > 0L)
  expect_equal(attr(old, "aei_query")$release, "labor_market_impacts/2026_03")
  new <- aei_labor_market("job_exposure", vintage = "2026_12")
  expect_equal(nrow(new), nrow(old))
  expect_false(isTRUE(all.equal(new$observed_exposure, old$observed_exposure)))
})

test_that("aei_task_matches reads the 2026_12 crosswalk (network)", {
  skip_on_cran()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = file.path(tempdir(), "aei-test-tm"))
  on.exit(unlink(file.path(tempdir(), "aei-test-tm"), recursive = TRUE), add = TRUE)
  m <- aei_task_matches(vintage = "2026_12")
  expect_s3_class(m, "aei_tbl")
  expect_named(m, c("onetsoc_code_20_1", "task_id_20_1", "task_20_1",
                    "task_27_2", "onetsoc_code_27_2", "match"))
  expect_type(m$task_id_20_1, "character")
  expect_true(all(m$match %in% c("exact", "punctuation", "task_id",
                                 "embedding", "unmatched")))
  expect_true(all(is.na(m$task_27_2[m$match == "unmatched"])))
})

test_that("aei_robot_exposure validates and fetches occupations (network)", {
  expect_error(aei_robot_exposure("x"), "should be one of")
  skip_on_cran()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = file.path(tempdir(), "aei-test-robot"))
  on.exit(unlink(file.path(tempdir(), "aei-test-robot"), recursive = TRUE), add = TRUE)
  out <- aei_robot_exposure("occupations")
  expect_s3_class(out, "aei_tbl")
  expect_true(all(c("onetsoc_code", "robot_exposure_index") %in% names(out)))
  expect_type(out$onetsoc_code, "character")
  expect_equal(nrow(out), 923L)
  expect_true(all(out$robot_exposure_index >= 0 & out$robot_exposure_index <= 3))
})

test_that("aei_robot_exposure reads the task ratings (network, slow)", {
  skip_on_cran()
  skip_if_not_slow()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = file.path(tempdir(), "aei-test-robot2"))
  on.exit(unlink(file.path(tempdir(), "aei-test-robot2"), recursive = TRUE), add = TRUE)
  tasks <- aei_robot_exposure("tasks")
  expect_equal(nrow(tasks), 18796L)
  expect_type(tasks$task_id, "character")
  expect_true(all(is.na(tasks$exposure_tier[tasks$physical == "No"]) |
                    tasks$exposure_tier[tasks$physical == "No"] %in% c("E0", "E1", "E2", "E3")))
  expect_true(all(tasks$exposure_tier %in% c(NA, "E0", "E1", "E2", "E3")))
})
