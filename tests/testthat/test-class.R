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

test_that("tables stacked with rbind() have a record that covers them all", {
  one <- function(release, url, v) {
    new_aei_tbl(data.frame(a = v, b = v), list(endpoint = "index", release = release, facet = "claude_ai", source_url = url))
  }
  both <- rbind(one("release_a", "u1", 1:2), one("release_b", "u2", 3L))
  expect_equal(attr(both, "aei_query"), list(endpoint = "index", release = "release_a, release_b", facet = "claude_ai"))
  expect_output(print(both), "release=release_a, release_b .* facet=claude_ai .* 3 rows")
  same <- one("release_a", "u1", 1:4)
  expect_equal(attr(rbind(same[1:2, ], same[3:4, ]), "aei_query"), attr(same, "aei_query"))
  expect_identical(rbind(same, data.frame(a = 9L, b = 9L)), data.frame(a = c(1:4, 9L), b = c(1:4, 9L)))
  expect_equal(attr(rbind(NULL, same), "aei_query"), attr(same, "aei_query"))
})
