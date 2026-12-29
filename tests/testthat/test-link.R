# Joining the index to other tables.

tbl <- function(...) new_aei_tbl(data.frame(...), list(release = "release_2025_09_15"))

test_that("rows keep their order, missing keys never match, and the source is kept", {
  x <- tbl(k = c("b", NA, "a"), v = 1:3)
  y <- data.frame(k = c(NA, "a", "c"), w = 1:3)
  left <- aei_link(x, y, by = "k")
  expect_equal(left$k, c("b", NA, "a"))
  expect_equal(left$w, c(NA, NA, 2L))
  expect_equal(attr(left, "aei_query")$release, "release_2025_09_15")
  expect_equal(aei_link(x, y, by = "k", type = "inner")$v, 3L)
  full <- aei_link(x, y, by = "k", type = "full")
  expect_equal(full$v, c(1L, 2L, 3L, NA, NA))
  expect_setequal(full$w[4:5], c(1L, 3L))
})

test_that("keys can have different names, and shared names are told apart", {
  x <- tbl(g = c("A", "B"), m = 1:2, value = 3:4)
  y <- data.frame(g = c("A", "B"), month = c(1L, 9L), value = 5:6)
  out <- aei_link(x, y, by = c("g", m = "month"))
  expect_equal(out$value.aei, 3:4)
  expect_equal(out$value.y, c(5L, NA))
})

test_that("a join that finds nothing, or counts rows twice, gives a warning", {
  local_real_files()
  jobs <- aei_download("labor_market_impacts", "2026_12/job_exposure.csv")
  robots <- aei_download("robot_exposure", "robot_exposure_occupations.csv")
  # The codes of the two tables differ in form
  for (type in c("left", "inner", "full")) {
    expect_warning(aei_link(jobs, robots, by = c(occ_code = "onetsoc_code"), type = type),
                   class = "aei_warning_no_match")
  }
  robots$occ_code <- substr(robots$onetsoc_code, 1, 7)
  expect_warning(twice <- aei_link(jobs, robots, by = "occ_code"), "1 extra row",
                 class = "aei_warning_repeated_keys")
  expect_equal(nrow(twice), nrow(jobs) + 1L)
  expect_no_warning(out <- aei_link(jobs, robots[!duplicated(robots$occ_code), ], by = "occ_code"))
  expect_equal(out$occ_code, jobs$occ_code)
})

test_that("arguments of the wrong kind are errors that name them", {
  x <- tbl(a = 1:3)
  y <- data.frame(a = 1:3, z = 4:6)
  expect_error(aei_link(y, y, by = "a"), "`x`")
  expect_error(aei_link(x, list(a = 1), by = "a"), "`y`")
  expect_error(aei_link(x, y), "`by`")
  expect_error(aei_link(x, y, by = c("a", "a")), "`by`")
  expect_error(aei_link(x, y, by = "z"), "`x` has no")
  expect_error(aei_link(x, y, by = "a", type = "outer"), "`type`")
  expect_error(aei_link(x, y, by = "a", suffixes = "x"), "`suffixes`")
})

test_that("picking rows or columns keeps the record of the source, and printing shows it", {
  x <- tbl(a = 1:3, b = 4:6)
  expect_equal(attr(x[1:2, ], "aei_query"), attr(x, "aei_query"))
  expect_equal(attr(x["a"], "aei_query"), attr(x, "aei_query"))
  expect_equal(x[2, "b"], 5L)
  expect_output(print(x), "release_2025_09_15")
  expect_output(summary(x), "release_2025_09_15")
})
