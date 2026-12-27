test_that("aei_clusters validates source", {
  expect_error(aei_clusters("2025-09-15", source = "not_a_source"),
               regexp = "should be one of")
})

test_that("aei_clusters reads both published trees (network)", {
  skip_on_cran()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = file.path(tempdir(), "aei-test-cl2"))
  on.exit(unlink(file.path(tempdir(), "aei-test-cl2"), recursive = TRUE), add = TRUE)
  # Broadest clusters, and the ones below them, counted in the files
  n <- function(source) {
    top <- aei_clusters(source = source)$request_hierarchy
    mid <- unlist(lapply(top, `[[`, "children"), recursive = FALSE)
    c(length(top), length(mid), sum(lengths(lapply(mid, `[[`, "children"))))
  }
  expect_equal(n("claude_ai"), c(25L, 107L, 587L))
  expect_equal(n("1p_api"), c(31L, 92L, 383L))
})
