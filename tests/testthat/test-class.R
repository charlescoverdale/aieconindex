# What a table prints, and what it keeps when rows or columns are picked.

test_that("picking rows or columns keeps the record of the source, and printing shows it", {
  x <- new_aei_tbl(data.frame(a = 1:3, b = 4:6), list(release = "release_2025_09_15"))
  expect_equal(attr(x[1:2, ], "aei_query"), attr(x, "aei_query"))
  expect_equal(attr(x["a"], "aei_query"), attr(x, "aei_query"))
  expect_equal(x[2, "b"], 5L)
  expect_output(print(x), "release_2025_09_15")
  expect_output(summary(x), "release_2025_09_15")
})

test_that("tables join as the help of aei_download() says", {
  x <- new_aei_tbl(data.frame(a = c("p", NA, "q"), b = c(1, 2, NA), v = 1:3), list(release = "r"))
  y <- data.frame(a = c("p", NA, "q"), b = c(1, 2, NA), w = c(10, 20, 30))
  one <- merge(x, y[c("a", "w")], by = "a", all.x = TRUE, incomparables = NA)
  expect_equal(one$w[match(1:3, one$v)], c(10, NA, 30))
  by <- c("a", "b")
  two <- merge(x, y[complete.cases(y[by]), ], by = by, all.x = TRUE)
  expect_equal(two$w[match(1:3, two$v)], c(10, NA, NA))
})
