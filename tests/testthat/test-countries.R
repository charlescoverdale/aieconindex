test_that("the country table holds both codes of every country", {
  iso2 <- aieconindex:::.aei_iso2
  iso3 <- aieconindex:::.aei_iso3
  expect_length(iso3, 252L)
  expect_equal(anyDuplicated(iso2), 0L)
  expect_equal(anyDuplicated(iso3), 0L)
  expect_true(all(grepl("^[A-Z]{2}$", iso2)) && all(grepl("^[A-Z]{3}$", iso3)))
  pair <- function(x) iso2[match(x, iso3)]
  expect_equal(pair(c("GBR", "USA", "NAM", "CHE", "XKX", "KOR", "PRK")),
               c("GB", "US", "NA", "CH", "XK", "KR", "KP"))
})

test_that("country codes are looked up in either form", {
  f <- aieconindex:::.aei_country_codes
  expect_equal(f(c("GBR", "gb", " NA "))$iso3, c("GBR", "GBR", "NAM"))
  expect_error(f("UK"), "United Kingdom")
  expect_error(f(c("GBR", "Narnia")), "Narnia")
  expect_error(f(NA_character_), "Namibia")
  expect_error(f(character(0L)), "one or more")
  expect_error(f(44), "one or more")
})
