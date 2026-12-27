test_that("releases with identical documented fields raise no flags", {
  known <- aieconindex:::.aei_known_releases
  twin <- known[known$release_id == "release_2025_09_15", , drop = FALSE]
  twin$release_id <- "release_2025_12_01"
  out <- aieconindex:::.aei_comparability_pair(
    "release_2025_09_15", "release_2025_12_01", "claude_ai",
    known = rbind(known, twin)
  )
  expect_equal(nrow(out), 0L)
  expect_named(out, c("release_a", "release_b", "field", "label",
                      "value_a", "value_b", "status", "note"))
})

test_that("the Max-plan entry is flagged at both candidate transitions", {
  # Data documentation and January 2026 report disagree on 2026-01-15
  later <- aei_comparability(c("2026-01-15", "2026-03-24"))
  expect_s3_class(later, "aei_tbl")
  expect_equal(later$status[later$field == "claude_ai_plans"], "conflicting")
  expect_equal(later$value_b[later$field == "claude_ai_plans"], "Free, Pro and Max")
  earlier <- aei_comparability(c("2025-09-15", "2026-01-15"))
  expect_equal(earlier$status[earlier$field == "claude_ai_plans"], "conflicting")
  expect_match(earlier$note[earlier$field == "claude_ai_plans"], "sources disagree")
  # The 2026-03-24 documentation does not restate the minimum rule
  expect_equal(later$status[later$field == "min_obs_rule"], "undocumented")
})

test_that("the classifier change between 2025-09-15 and 2026-01-15 is flagged", {
  out <- aei_comparability(c("2025-09-15", "2026-01-15"))
  cls <- out[out$field == "classifier_model", , drop = FALSE]
  expect_equal(cls$status, "differs")
  expect_equal(c(cls$value_a, cls$value_b), c("Claude Sonnet 4", "Claude Sonnet 4.5"))
  expect_false("model" %in% out$field)
})

test_that("the 2026-06-26 method change is flagged", {
  out <- aei_comparability(c("2026-03-24", "2026-06-26"))
  flagged <- out$field[out$status == "differs"]
  expect_true(all(c("schema", "claude_ai_products", "sample_window") %in% flagged))
  expect_false("claude_ai_plans" %in% out$field)
})

test_that("the change of O*NET edition and task method is flagged once", {
  all <- aei_comparability(c("2025-02-10", "2025-03-27", "2025-09-15",
                             "2026-01-15", "2026-03-24", "2026-06-26", "v1.0"))
  onet <- all[all$field %in% c("onet_version", "task_method"), ]
  expect_equal(unique(onet$release_b), "release_2026_06_26")
  expect_equal(onet$value_a[onet$field == "onet_version"], "20.1")
  expect_equal(onet$value_b[onet$field == "onet_version"], "30.2")
  expect_error(aei_comparability(c("2025-03-27", "2025-09-15"), source = "1p_api"),
               class = "aei_error_not_available")
})

test_that("source selects the fields checked", {
  api <- aei_comparability(c("2026-03-24", "2026-06-26"), source = "1p_api")
  expect_true("api_scope" %in% api$field)
  expect_false(any(grepl("^claude_ai_", api$field)))
  ai <- aei_comparability(c("2026-03-24", "2026-06-26"), source = "claude_ai")
  expect_false("api_scope" %in% ai$field)
})

test_that("panels are checked pairwise in date order", {
  out <- aei_comparability(c("2026-03-24", "2025-09-15", "2026-01-15"))
  pairs <- unique(paste(out$release_a, out$release_b))
  expect_equal(pairs, c("release_2025_09_15 release_2026_01_15",
                        "release_2026_01_15 release_2026_03_24"))
})

test_that("undocumented fields are never read as unchanged", {
  known <- aieconindex:::.aei_known_releases
  # A release missing from the bundled table, e.g. published after build
  out <- aieconindex:::.aei_comparability_pair(
    "release_2026_06_26", "release_2026_09_30", "claude_ai", known = known
  )
  expect_true(nrow(out) > 0L)
  expect_true(all(out$status[out$field != "schema"] == "undocumented"))
  # The March 2025 report does not give a minimum number of conversations
  early <- aei_comparability(c("2025-02-10", "2025-03-27"))
  expect_equal(early$status[early$field == "min_obs_rule"], "undocumented")
  expect_equal(early$value_a[early$field == "classifier_model"], "Claude 3.5 Sonnet")
  expect_equal(early$value_b[early$field == "classifier_model"], "Claude 3.7 Sonnet")
  expect_false("claude_ai_plans" %in% early$field)
})

test_that("aei_comparability validates its input", {
  expect_error(aei_comparability("2025-09-15"), "at least two")
  expect_error(aei_comparability(c("2025-09-15", "2025-09-15")), "two different")
  expect_error(aei_comparability(c("2025-09-15", "2026-01-15"), source = "x"),
               "should be one of")
  expect_error(aei_comparability(c("2026-06-26", "v1.0"), months = "2026-05"),
               "not both")
  expect_error(aei_comparability(c("2026-06-26", "v1.0"), source = "claude_code"),
               "versioned series only")
  expect_error(aei_comparability(months = "2026-05", version = "v1.0"),
               "two different months")
})

test_that("the dated releases are flagged against the versioned series", {
  out <- aei_comparability(c("v1.0", "2026-06-26"))
  expect_equal(unique(paste(out$release_a, out$release_b)),
               "release_2026_06_26 v1.0")
  series <- out[out$field == "series", , drop = FALSE]
  expect_equal(series$status, "differs")
  expect_match(series$note, "not directly comparable")
  expect_match(series$note, "April 2026 and May 2026")
  # The monthly series has the columns of the June 2026 release
  expect_false("schema" %in% out$field)
  # v1.0 states its classifier; 2026-06-26 does not
  cls <- out[out$field == "classifier_model", , drop = FALSE]
  expect_equal(cls$status, "undocumented")
  expect_equal(cls$value_b, "Claude Sonnet 4.6")
  # Same plans, products, window and suppression rule as 2026-06-26
  expect_false(any(c("claude_ai_plans", "claude_ai_products", "sample_window",
                     "min_obs_rule") %in% out$field))
  # Versions sort after every dated release
  ord <- aieconindex:::.aei_release_order(c("v1.10", "release_2026_06_26", "v1.2",
                                            "release_2025_02_10"))
  expect_equal(ord, c(4L, 2L, 3L, 1L))
})

test_that("months of the versioned series are checked pairwise", {
  out <- aei_comparability(months = c("2026-10", "2026-05", "2024-04"),
                           version = "v1.0")
  expect_equal(unique(paste(out$release_a, out$release_b)),
               c("v1.0 2024-04 v1.0 2026-05", "v1.0 2026-05 v1.0 2026-10"))
  late <- out[out$release_a == "v1.0 2026-05", , drop = FALSE]
  expect_equal(late$field, c("session_scope", "products_sampling"))
  expect_equal(late$status, c("break", "break"))
  expect_true(all(is.na(out$value_a)))
  expect_match(late$note[2L], "^2026-10: Chat and Cowork")
  early <- out[out$release_a == "v1.0 2024-04", , drop = FALSE]
  expect_true(all(c("geolocation", "sampling_method", "cowork_start") %in% early$field))
  # The API change in August 2026 matters only for 1p_api
  api <- aei_comparability(months = c("2026-07", "2026-08"), source = "1p_api",
                           version = "v1.0")
  expect_equal(api$field, "api_scope")
  none <- aei_comparability(months = c("2026-06", "2026-07"), version = "v1.0")
  expect_equal(nrow(none), 0L)
  expect_named(none, names(out))
})

test_that("the compare message has a class and lists each difference", {
  flags <- aieconindex:::.aei_comparability_pair(
    "release_2026_01_15", "release_2026_03_24", "claude_ai"
  )
  expect_message(
    aieconindex:::.aei_comparability_inform(flags, "release_2026_01_15",
                                            "release_2026_03_24", "claude_ai"),
    class = "aei_comparability_message"
  )
  msg <- tryCatch(
    aieconindex:::.aei_comparability_inform(flags, "release_2026_01_15",
                                            "release_2026_03_24", "claude_ai"),
    message = function(m) conditionMessage(m)
  )
  expect_match(msg, "Free, Pro and Max")
  expect_match(msg, "not documented")
  # No flags, no message
  none <- flags[0L, , drop = FALSE]
  expect_silent(aieconindex:::.aei_comparability_inform(
    none, "release_2025_09_15", "release_2026_01_15", "claude_ai"
  ))
})

test_that("print shows the comparability flag count", {
  df <- aieconindex:::new_aei_tbl(
    data.frame(a = 1),
    list(endpoint = "compare",
         comparability = aieconindex:::.aei_comparability_pair(
           "release_2026_01_15", "release_2026_03_24", "claude_ai"))
  )
  expect_output(print(df), "3 comparability flags")
})

test_that("aei_releases carries the comparability fields", {
  out <- aei_releases(live = FALSE)
  expect_true(all(c("claude_ai_plans", "claude_ai_products", "sample_window",
                    "min_obs_rule", "api_scope", "classifier_model") %in% names(out)))
})

test_that("aei_compare messages and stores flags across the Max break (network)", {
  skip_on_cran()
  skip_if_offline()
  withr::local_options(aieconindex.cache_dir = file.path(tempdir(), "aei-test-cmp3"))
  on.exit(unlink(file.path(tempdir(), "aei-test-cmp3"), recursive = TRUE), add = TRUE)
  expect_message(
    out <- aei_compare("2026-01-15", "2026-03-24"),
    class = "aei_comparability_message"
  )
  flags <- attr(out, "aei_query")$comparability
  expect_true("claude_ai_plans" %in% flags$field)
})
