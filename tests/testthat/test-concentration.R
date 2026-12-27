test_that("aei_concentration computes HHI correctly for known cases", {
  # Three equal shares of 1/3 each
  out <- aei_concentration(data.frame(value = c(1/3, 1/3, 1/3)))
  expect_equal(out$n, 3L)
  expect_equal(out$hhi, 3 * (1/3)^2, tolerance = 1e-10)

  # Single dominant share
  out2 <- aei_concentration(data.frame(value = c(1, 0, 0)))
  expect_equal(out2$n, 1L)
  expect_equal(out2$hhi, 1, tolerance = 1e-10)

  # Two equal shares
  out3 <- aei_concentration(data.frame(value = c(0.5, 0.5)))
  expect_equal(out3$hhi, 0.5, tolerance = 1e-10)
})

test_that("aei_concentration computes CR_n correctly", {
  out <- aei_concentration(
    data.frame(value = c(40, 30, 20, 5, 3, 2)),
    top_n = 4L
  )
  expect_equal(out$cr_4, 95)  # top 4 shares: 40 + 30 + 20 + 5
})

test_that("aei_concentration entropy is bounded by log2(n)", {
  out <- aei_concentration(data.frame(value = c(0.25, 0.25, 0.25, 0.25)))
  expect_equal(out$entropy_bits, 2, tolerance = 1e-10)         # log2(4)
  expect_equal(out$entropy_max_bits, 2, tolerance = 1e-10)
  expect_equal(out$entropy_normalised, 1, tolerance = 1e-10)
})

test_that("aei_concentration entropy is zero for a single dominant share", {
  out <- aei_concentration(data.frame(value = c(1, 0, 0, 0)))
  expect_equal(out$entropy_bits, 0, tolerance = 1e-10)
  expect_true(is.na(out$entropy_normalised) || out$entropy_normalised == 0)
})

test_that("aei_concentration drops NA, zero, and negative shares", {
  out <- aei_concentration(data.frame(value = c(0.5, NA, 0, -0.1, 0.5)))
  expect_equal(out$n, 2L)
  expect_equal(out$hhi, 0.5, tolerance = 1e-10)
})

test_that("aei_concentration auto-detects share column", {
  out_value <- aei_concentration(data.frame(value = c(50, 30, 20)))
  out_pct   <- aei_concentration(data.frame(pct = c(50, 30, 20)))
  expect_equal(out_value$hhi, out_pct$hhi)
})

test_that("aei_concentration errors when no share column found", {
  expect_error(aei_concentration(data.frame(other = 1:3)),
               regexp = "Could not find a share column")
})

test_that("aei_concentration supports group_cols", {
  df <- data.frame(
    facet = c("a", "a", "a", "b", "b"),
    value = c(0.5, 0.3, 0.2, 0.7, 0.3)
  )
  out <- aei_concentration(df, group_cols = "facet")
  expect_equal(nrow(out), 2L)
  expect_true("facet" %in% names(out))
  # HHI for facet "b" = 0.49 + 0.09 = 0.58
  expect_equal(out$hhi[out$facet == "b"], 0.58, tolerance = 1e-10)
})

test_that("aei_concentration handles all-zero shares without error", {
  out <- aei_concentration(data.frame(value = c(0, 0, 0)))
  expect_equal(out$n, 0L)
  expect_true(is.na(out$hhi))
})

test_that("rows that are not categories are left out, unless every row is", {
  x <- data.frame(cluster_name = c("a", "b", "none", "not_classified"),
                  value = c(30, 20, 10, 40))
  expect_message(out <- aei_concentration(x), "50 of the total 100")
  expect_equal(out$hhi, 30^2 + 20^2)
  expect_equal(aei_concentration(x, exclude = NULL)$n, 4L)
  expect_equal(suppressMessages(aei_concentration(x, exclude = "none"))$n, 3L)
  # Labels for two facets at once, and for places within a country
  two <- data.frame(cluster_name = c("a::directive", "a::not_classified"), value = 1:2)
  expect_equal(suppressMessages(aei_concentration(two))$n, 1L)
  place <- data.frame(geo_id = c("ZA-GP", "ZA-not_classified"), value = 1:2)
  expect_equal(suppressMessages(aei_concentration(place))$n, 1L)
  # A table of totals carries the label throughout
  totals <- data.frame(geo_id = c("GBR", "USA"), cluster_name = "not_classified",
                       value = c(60, 40))
  expect_no_message(expect_equal(aei_concentration(totals)$n, 2L))
})

test_that("shares over 100 give a warning, within each group", {
  x <- data.frame(g = c("a", "a", "b", "b"), value = c(60, 40, 50, 50))
  expect_warning(aei_concentration(x), class = "aei_warning_share_total")
  expect_no_warning(aei_concentration(x, group_cols = "g"))
  expect_no_warning(aei_concentration(x, rescale = TRUE))
  # Rounding is not a mistake
  expect_no_warning(aei_concentration(data.frame(value = c(50.04, 50.02))))
})

test_that("arguments are checked", {
  x <- data.frame(value = 1:3)
  expect_error(aei_concentration(x, top_n = 1.5), "whole number")
  expect_error(aei_concentration(x, top_n = c(1, 2)), "whole number")
  expect_error(aei_concentration(x, share_col = c("a", "b")), "one column")
  expect_equal(nrow(aei_concentration(x[0L, , drop = FALSE])), 1L)
})

test_that("groups come back in the order they appear", {
  x <- data.frame(geo_id = c("USA", "GBR", "USA"), value = c(60, 100, 40))
  expect_equal(aei_concentration(x, group_cols = "geo_id")$geo_id, c("USA", "GBR"))
})

test_that("aei_concentration rescale normalises shares before HHI and CR", {
  # Two equal shares that sum to 40: raw HHI is 800, rescaled 5000.
  df <- data.frame(value = c(20, 20))
  raw <- aei_concentration(df, top_n = 1L)
  expect_equal(raw$hhi, 800)
  expect_equal(raw$cr_1, 20)
  scaled <- aei_concentration(df, top_n = 1L, rescale = TRUE)
  expect_equal(scaled$hhi, 5000)
  expect_equal(scaled$cr_1, 50)
  # Entropy is scale-invariant
  expect_equal(raw$entropy_bits, scaled$entropy_bits)
})
