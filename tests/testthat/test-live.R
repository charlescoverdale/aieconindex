# The real files. They run once a week on GitHub, or with the environment
# variable LIVE_CHECKS set to "true". Values come from files that Anthropic does
# not change once they are out.

test_that("the releases and their files are listed", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  r <- aei_releases()
  expect_true(all(aei_releases(live = FALSE)$release_id %in% r$release_id))
  files <- aei_files("labor_market_impacts")
  expect_equal(files$size_bytes[files$path == "labor_market_impacts/2026_12/job_exposure.csv"], 37231)
})

test_that("the first two releases and the task statements can be read", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  feb <- quiet(aei_index("2025-02-10"))
  expect_equal(nrow(feb), 3514L)
  expect_equal(feb$pct[feb$task_name == bug_fixing], 4.794204635770218)
  expect_equal(nrow(quiet(aei_download("2025-03-27", "onet_task_statements.csv"))), 19530L)
})

test_that("the countries of September 2025 can be read", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  uk <- quiet(aei_geography("2025-09-15", country = "GBR"))
  expect_equal(one(uk, variable = "usage_per_capita_index"), 2.6652636438018495)
})

test_that("the exposure scores can be read", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  jobs <- quiet(aei_download("labor_market_impacts", "2026_12/job_exposure.csv"))
  expect_equal(jobs$observed_exposure[jobs$occ_code == "15-1251"], 0.7451)
})

test_that("the monthly series is there, pinned and up to date", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_empty_cache()
  x <- quiet(aei_panel("claude_code", category_name = "overall",
                       metric_id = "use_case_work_pct", version = "v1.0", release = "2026-10"))
  expect_equal(range(x$date_start), as.Date(c("2026-04-01", "2026-10-01")))
  # A month is added about 45 days after it ends. Allow for a late one.
  newest <- quiet(.aei_panel_target())$manifest$data_through
  expect_gt(as.Date(newest), Sys.Date() - 120)
})
