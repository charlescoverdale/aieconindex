test_that("aei_breaks lists the documented v1.0 changes with dates", {
  b <- aei_breaks("v1.0")
  expect_s3_class(b, "aei_tbl")
  expect_named(b, c("version", "source", "date_start", "date_end", "type",
                    "field", "label", "note"))
  expect_s3_class(b$date_start, "Date")
  expect_true(all(b$date_end > b$date_start))
  expect_equal(b$date_end[b$date_start == as.Date("2026-10-01")],
               as.Date("2026-11-01"))
  expect_setequal(unique(b$type), c("break", "partial", "caveat", "reissued"))
  # The README's known issues, one by one
  lasting <- b[b$type == "break", c("source", "date_start", "field")]
  expect_equal(nrow(lasting), 5L)
  expect_true(any(lasting$source == "claude_ai" & lasting$date_start == as.Date("2026-04-01") &
                    lasting$field == "sampling_method"))
  expect_true(any(lasting$source == "1p_api" & lasting$date_start == as.Date("2026-08-01")))
  expect_equal(sum(lasting$date_start == as.Date("2026-09-01")), 2L)
  expect_true(any(lasting$field == "products_sampling" &
                    lasting$date_start == as.Date("2026-10-01")))
  expect_equal(b$date_start[b$type == "reissued"],
               as.Date(c("2026-04-01", "2026-05-01")))
})

test_that("aei_breaks filters by source and by the range of months", {
  ai <- aei_breaks("v1.0", source = "claude_ai", month = c("2026-06", "2026-10"))
  expect_equal(ai$date_start, as.Date(c("2026-09-01", "2026-10-01")))
  # A panel's date column works as the month argument
  dates <- seq(as.Date("2026-07-01"), as.Date("2026-09-01"), by = "month")
  api <- aei_breaks("v1.0", source = "1p_api", month = dates)
  expect_equal(api$field, "api_scope")
  expect_error(aei_breaks("v1.0", source = "x"), "should be one of")
})

test_that("breaks between two months pick the right rows", {
  between <- aieconindex:::.aei_breaks_between
  # May to October 2026 on claude_ai: the September and October breaks
  b <- between("v1.0", "claude_ai", "2026-05-01", "2026-10-01")
  expect_setequal(b$month, c("2026-09-01", "2026-10-01"))
  # Order of months does not matter
  expect_equal(between("v1.0", "claude_ai", "2026-10-01", "2026-05-01"), b)
  # A break in the baseline month itself is not between the months
  expect_equal(nrow(between("v1.0", "1p_api", "2026-08-01", "2026-09-01")), 0L)
  # A partial month on either side is flagged
  b3 <- between("v1.0", "claude_code", "2026-04-01", "2026-06-01")
  expect_equal(b3$type, "partial")
  # Re-issued months are on the same footing within a version
  expect_false("reissued" %in% between("v1.0", "claude_ai", "2026-04-01",
                                       "2026-05-01")$type)
  # A caveat month is flagged when it is one of the months
  expect_equal(between("v1.0", "claude_ai", "2024-04-01", "2024-12-01")$month,
               "2024-04-01")
})

test_that("breaks are reported with the comparability message class", {
  b <- aieconindex:::.aei_breaks_between("v1.0", "claude_ai",
                                         "2026-05-01", "2026-10-01")
  expect_message(aieconindex:::.aei_breaks_inform(b, "v1.0", "claude_ai"),
                 class = "aei_comparability_message")
  expect_silent(aieconindex:::.aei_breaks_inform(b[0L, ], "v1.0", "claude_ai"))
})

test_that("unknown versions say no breaks are bundled", {
  expect_message(out <- aieconindex:::.aei_breaks_in("v9.9"),
                 "No breaks are bundled")
  expect_equal(nrow(out), 0L)
})

test_that("break dummies are steps for breaks and pulses for one-off months", {
  panel <- data.frame(date_start = seq(as.Date("2024-03-01"),
                                       as.Date("2026-10-01"), by = "month"))
  d <- aei_break_dummies(panel, version = "v1.0", source = "claude_ai")
  expect_true(all(c("caveat_2024_04", "caveat_2024_05", "break_2026_04",
                    "partial_2026_04", "break_2026_09", "break_2026_10") %in% names(d)))
  expect_false(any(grepl("^reissued_", names(d))))
  expect_equal(sum(d$caveat_2024_04), 1L)
  expect_equal(d$break_2026_09, as.integer(d$date_start >= as.Date("2026-09-01")))
  expect_equal(sum(d$break_2026_10), 1L)
  only <- aei_break_dummies(panel, types = "break", version = "v1.0",
                            source = "1p_api")
  expect_equal(setdiff(names(only), "date_start"), "break_2026_08")
  # Character dates work too
  chr <- data.frame(date_start = c("2026-08-01", "2026-09-01"))
  expect_equal(aei_break_dummies(chr, types = "break", version = "v1.0",
                                 source = "1p_api")$break_2026_08, c(1L, 1L))
})

test_that("break dummies take version and source from an aei_panel result", {
  x <- aieconindex:::new_aei_tbl(
    data.frame(date_start = as.Date(c("2026-08-01", "2026-10-01"))),
    list(endpoint = "panel", version = "v1.0", facet = "claude_ai")
  )
  d <- aei_break_dummies(x, types = "break")
  expect_s3_class(d, "aei_tbl")
  expect_equal(d$break_2026_10, c(0L, 1L))
  expect_error(aei_break_dummies(data.frame(date_start = Sys.Date())),
               "Could not tell")
  expect_error(aei_break_dummies(data.frame(x = 1)), "date_start")
})
