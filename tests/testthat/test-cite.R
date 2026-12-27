test_that("aei_cite returns a text citation by default", {
  out <- aei_cite()
  expect_type(out, "character")
  expect_true(grepl("Anthropic", out))
  expect_true(grepl("CC BY 4.0", out, fixed = TRUE))
})

test_that("aei_cite includes Handa et al. by default and omits when method = FALSE", {
  with_method <- aei_cite("2026-03-24", format = "text", method = TRUE)
  expect_match(with_method, "Handa")
  expect_match(with_method, "2503\\.04761")
  no_method <- aei_cite("2026-03-24", format = "text", method = FALSE)
  expect_false(grepl("Handa", no_method))
})

test_that("aei_cite returns a BibTeX entry when asked", {
  out <- aei_cite("2026-03-24", format = "bibtex")
  expect_match(out, "@misc")
  expect_match(out, "release_2026_03_24", fixed = TRUE)
  expect_match(out, "url = ")
  expect_match(out, "handa2025economic")
})

test_that("aei_cite returns a bibentry object when asked, possibly multiple", {
  out <- aei_cite(format = "bibentry")
  expect_s3_class(out, "bibentry")
  expect_true(length(out) >= 2L)
})

test_that("each release is cited with the report that came with it", {
  # Titles and first authors from Anthropic's data card
  known <- list(
    "2025-02-10" = c("Kunal Handa", "Which Economic Tasks are Performed with AI"),
    "2025-03-27" = c("Anthropic", "Insights from Claude 3.7 Sonnet"),
    "2025-09-15" = c("Ruth Appel", "Uneven Geographic and Enterprise AI Adoption"),
    "2026-01-15" = c("Ruth Appel", "economic primitives"),
    "2026-03-24" = c("Maxim Massenkoff", "Learning curves"),
    "2026-06-26" = c("Maxim Massenkoff", "Cadences")
  )
  expect_setequal(names(known), format(aieconindex:::.aei_known_releases$release_date))
  for (r in names(known)) {
    out <- aei_cite(r, format = "bibentry", method = FALSE)
    expect_length(out, 2L)
    expect_match(out[2]$title, known[[r]][2L], fixed = TRUE)
    expect_match(format(out[2]$author[1], include = c("given", "family")),
                 known[[r]][1L], fixed = TRUE)
  }
})

test_that("the paper that introduced the index is cited once", {
  out <- aei_cite("2025-02-10", format = "bibtex")
  expect_length(gregexpr("handa2025economic", out)[[1L]], 1L)
  # Every entry is one BibTeX can read: braces balance
  for (r in c("all", "2025-09-15", "v1.0")) {
    b <- strsplit(aei_cite(r, format = "bibtex"), "")[[1L]]
    expect_equal(sum(b == "{"), sum(b == "}"))
  }
  expect_error(aei_cite(c("2025-09-15", "2026-01-15")), "single release")
})

test_that("aei_cite errors on unknown release", {
  expect_error(aei_cite("not_a_release", format = "text"),
               regexp = "Could not resolve release")
})
