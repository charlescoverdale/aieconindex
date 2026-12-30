# What changed between releases and months, against Anthropic's documentation.

all_dated <- c("2025-02-10", "2025-03-27", "2025-09-15", "2026-01-15", "2026-03-24", "2026-06-26")
field <- function(x, name) x[x$field == name, ]

test_that("the documented changes are flagged where they fall", {
  x <- aei_comparability(c(all_dated, "v1.0"))
  onet <- field(x, "onet_version")
  expect_equal(c(onet$release_b, onet$value_a, onet$value_b),
               c("release_2026_06_26", "20.1", "30.2"))
  model <- field(x, "classifier_model")
  expect_equal(model$value_b[1:3], c("Claude 3.7 Sonnet", "Claude Sonnet 4", "Claude Sonnet 4.5"))
  # The sources disagree about January 2026, so both sides of it are flagged
  plans <- field(x, "claude_ai_plans")
  expect_equal(plans$status, c("conflicting", "conflicting"))
  expect_equal(plans$release_b, c("release_2026_01_15", "release_2026_03_24"))
  series <- field(x, "series")
  expect_match(series$note, "not directly comparable.*April 2026 and May 2026")
})

test_that("what is left out, and how requests are sorted, are compared", {
  x <- aei_comparability(c(all_dated, "v1.0"))
  # "In contrast to our last report, we do not filter based on whether conversations
  # are relevant to an occupational category" (report of 27 March 2025)
  kept <- field(x, "conversation_filter")
  expect_equal(kept$status[1:2], c("differs", "undocumented"))
  expect_equal(kept$value_a[1], "Conversations not relevant to an occupation")
  expect_equal(kept$release_b[2], "release_2026_03_24")
  # Each release up to June 2026 has a list of its own. v1.0 keeps that of June
  topics <- field(x, "request_topics")
  expect_equal(topics$release_b, .aei_known_releases$release_id[-1])
  expect_true(all(topics$status == "differs"))
  # Footnote 1 of the reports of September 2025 and January 2026
  rule <- .aei_known_releases$min_obs_rule[3:4]
  expect_match(rule, "15 conversations and 5 accounts per cell, 500 and 250 per request topic")
  expect_match(rule, "200 conversations per country")
  expect_match(field(x, "task_method")$note, "reads much more of each conversation")
})

test_that("the base of the usage index and the withheld tasks are compared", {
  x <- aei_comparability(c(all_dated, "v1.0"))
  base <- field(x, "usage_index_base")
  expect_equal(base$release_b, .aei_known_releases$release_id[c(3, 4, 6)])
  jump <- field(aei_comparability(c("2025-09-15", "v1.0")), "usage_index_base")
  expect_match(jump$value_a, "without a location")
  expect_equal(jump$value_b, "Conversations with a location")
  expect_match(jump$note, "1.1865", fixed = TRUE)
  expect_equal(field(x, "withheld_tasks")$release_b, .aei_known_releases$release_id[c(3, 6)])
  # The usage index is for claude_ai only
  expect_equal(nrow(field(aei_comparability(c("2025-09-15", "v1.0"), source = "1p_api"), "usage_index_base")), 0)
})

test_that("a field that is not documented is never read as unchanged", {
  early <- aei_comparability(all_dated[1:2])
  expect_equal(field(early, "min_obs_rule")$status, "undocumented")
  # A release published after the package was built
  new <- .aei_comparability_pair("release_2026_06_26", "release_2027_09_30", "claude_ai")
  expect_true(all(new$status[new$field != "schema"] == "undocumented"))
})

test_that("only the fields of the source are compared", {
  api <- aei_comparability(all_dated[5:6], source = "1p_api")
  expect_true("api_scope" %in% api$field)
  expect_false(any(grepl("^claude_ai_", api$field)))
  expect_error(aei_comparability(all_dated[2:3], source = "1p_api"),
               class = "aei_error_not_available")
  expect_error(aei_comparability(c("2026-06-26", "v1.0"), source = "claude_code"),
               "versioned series only")
})

test_that("months are compared in order, pair by pair", {
  x <- aei_comparability(months = c("2026-10", "2026-05", "2024-04"), version = "v1.0")
  late <- x[x$release_a == "v1.0 2026-05", ]
  expect_equal(late$field, c("session_scope", "products_sampling"))
  expect_equal(late$status, c("break", "break"))
  expect_true(all(c("geolocation", "sampling_method") %in% x$field))
  api <- aei_comparability(months = c("2026-07", "2026-08"), source = "1p_api", version = "v1.0")
  expect_equal(api$field, "api_scope")
  none <- aei_comparability(months = c("2026-06", "2026-07"), version = "v1.0")
  expect_equal(nrow(none), 0L)
  expect_equal(vapply(none, class, ""), vapply(x, class, ""))
})

test_that("months newer than the package are not passed off as unchanged", {
  expect_warning(aei_comparability(months = c("2026-10", "2027-01"), version = "v1.0"),
                 "2027-01", class = "aei_warning_unknown_changes")
})

test_that("questions that cannot be answered are errors", {
  expect_error(aei_comparability(), "at least two")
  expect_error(aei_comparability(c("2025-09-15", "2025-09-15")), "two different")
  expect_error(aei_comparability(c("2025-09-15", NA)), "at least two")
  expect_error(aei_comparability(all_dated, months = "2026-05"), "not both")
  expect_error(aei_comparability(months = "2026-05", version = "v1.0"), "two different months")
  expect_error(aei_comparability(months = c("2023-05", "2026-05"), version = "v1.0"), "April 2024")
  # These two sources start two years later: no rows would read as "nothing changed"
  for (source in c("1p_api", "claude_code")) {
    expect_error(aei_comparability(months = c("2024-10", "2025-10"), version = "v1.0", source = source), "April 2026")
    expect_no_error(aei_comparability(months = c("2026-04", "2026-05"), version = "v1.0", source = source))
  }
  expect_error(aei_comparability(all_dated, source = "x"), "`source`")
})
