# Every reader on rows cut from Anthropic's files. The numbers were read
# from the full files with Python (see data-raw/test_fixtures.R).

one <- function(x, ...) {
  where <- list(...)
  keep <- Reduce(`&`, Map(function(col, v) x[[col]] == v, names(where), where))
  x$value[keep]
}

test_that("aei_index reads all six dated releases", {
  local_real_releases()
  feb <- aei_index("2025-02-10")
  mar <- aei_index("2025-03-27")
  expect_named(feb, c("task_name", "pct"))
  expect_named(mar, c("task_name", "pct"))
  expect_equal(feb$pct[feb$task_name == bug_fixing], 4.794204635770218)
  expect_equal(mar$pct[mar$task_name == bug_fixing], 6.650740112321237)
  for (r in c("2025-09-15", "2026-01-15", "2026-03-24")) {
    x <- aei_index(r)
    expect_true(all(c("geo_id", "geography", "facet", "variable", "value") %in% names(x)))
    expect_match(attr(x, "aei_query")$source_url, "aei_raw_claude_ai")
  }
  june <- aei_index("2026-06-26")
  expect_true(all(c("geo_id", "geo_level", "metric_id", "value") %in% names(june)))
  api <- aei_index("2025-09-15", source = "1p_api")
  expect_equal(unique(api$geo_id), "GLOBAL")
  # "latest" is the newest dated release
  expect_equal(attr(aei_index(), "aei_query")$release, "release_2026_06_26")
})

test_that("aei_index says what a release does not have", {
  local_real_releases()
  expect_error(aei_index("2025-02-10", source = "1p_api"),
               class = "aei_error_not_available")
  expect_error(aei_index("2026-01-15", variant = "enriched"),
               class = "aei_error_not_available")
  expect_error(aei_index("2025-09-15", source = "1p_api", variant = "enriched"),
               class = "aei_error_not_available")
  expect_match(attr(aei_index("2025-09-15", variant = "enriched"), "aei_query")$source_url,
               "aei_enriched_claude_ai")
})

test_that("Namibia is a country, not a missing value", {
  local_real_releases()
  raw <- aei_index("2026-03-24")
  expect_false(anyNA(raw$geo_id))
  expect_equal(one(raw, geo_id = "NA", facet = "country", variable = "usage_count"), 151)
  expect_equal(one(aei_index("2026-01-15"), geo_id = "NA", facet = "country",
                   variable = "usage_count"), 92)
  # and the country of a subregion ("NA-KH") is Namibia too
  expect_equal(unique(aei_geography("2026-03-24", country = "NAM")$geo_id), "NA")
})

test_that("aei_geography works in every release with countries", {
  local_real_releases()
  sept <- aei_geography("2025-09-15", country = "GBR")
  expect_equal(unique(sept$geo_id), "GBR")
  expect_equal(one(sept, variable = "usage_per_capita_index"), 2.6652636438018495)
  jan <- aei_geography("2026-01-15", country = "GBR")
  expect_equal(unique(jan$geo_id), "GB")
  expect_equal(one(jan, facet = "country", variable = "usage_pct"), 3.0710838854856854)
  mar <- aei_geography("2026-03-24", country = "GBR")
  expect_equal(one(mar, facet = "country", variable = "usage_pct"), 3.5869)
  june <- aei_geography("2026-06-26", country = "GBR")
  expect_equal(unique(june$geo_id), "GBR")
  expect_equal(one(june, metric_id = "usage_per_capita_index",
                   date_start = "2026-05-01"), 3.35)
})

test_that("either form of country code, in either case, gives the same rows", {
  local_real_releases()
  a <- aei_geography("2026-03-24", country = "GBR")
  for (code in c("GB", "gb", "gbr")) {
    expect_equal(as.data.frame(aei_geography("2026-03-24", country = code)),
                 as.data.frame(a), ignore_attr = TRUE)
  }
  # Several countries: every row of each, whatever the order
  both <- aei_geography("2025-09-15", country = c("USA", "GBR"))
  expect_equal(nrow(both), nrow(aei_geography("2025-09-15", country = "GBR")) +
                 nrow(aei_geography("2025-09-15", country = "USA")))
})

test_that("states and subregions are found in each layout", {
  local_real_releases()
  sept <- aei_geography("2025-09-15", geography = "state_us")
  expect_equal(unique(sept$geo_id), "CA")
  expect_equal(one(sept, facet = "state_us", variable = "usage_count"), 52617)
  for (r in c("2026-01-15", "2026-03-24")) {
    st <- aei_geography(r, geography = "state_us")
    expect_equal(unique(st$geo_id), "US-CA")
    uk <- aei_geography(r, geography = "subregion", country = "GBR")
    expect_setequal(unique(uk$geo_id), c("GB-ENG", "GB-SCT"))
  }
  mar <- aei_geography("2026-03-24", geography = "state_us")
  expect_equal(one(mar, geo_id = "US-CA", facet = "country-state",
                   variable = "usage_count"), 41038)
  june <- aei_geography("2026-06-26", geography = "subregion", country = "gb")
  expect_true(all(grepl("^GB-", june$geo_id)))
  expect_equal(one(june, geo_id = "GB-ENG", metric_id = "usage_pct",
                   date_start = "2026-05-01"), 95.22)
  expect_error(aei_geography("2025-09-15", geography = "subregion"),
               class = "aei_error_not_available")
})

test_that("aei_geography does not return an empty table in silence", {
  local_real_releases()
  expect_error(aei_geography("2026-03-24", country = "UK"), "United Kingdom")
  expect_error(aei_geography("2026-03-24", country = "Germany"), "Unknown country")
  expect_error(aei_geography("2026-03-24", country = NA), "Namibia")
  expect_warning(out <- aei_geography("2026-03-24", country = c("GBR", "PRK")),
                 class = "aei_warning_no_rows")
  expect_equal(unique(out$geo_id), "GB")
  expect_error(aei_geography("2026-03-24", source = "1p_api"),
               class = "aei_error_not_available")
  expect_error(aei_geography("2025-02-10"), class = "aei_error_not_available")
})

test_that("aei_compare matches each figure once", {
  local_real_releases()
  d <- suppressMessages(aei_compare("2025-09-15", "2026-03-24"))
  key <- c("geo_id", "geography", "facet", "level", "variable", "cluster_name")
  expect_equal(anyDuplicated(as.data.frame(d)[key]), 0L)
  task <- d[d$variable == "onet_task_pct" & d$cluster_name == bug_fixing, ]
  gb <- task[task$geo_id == "GB", ]
  expect_equal(c(gb$value_a, gb$value_b), c(1.8080987070945724, 1.1653516964509745))
  expect_equal(gb$delta, gb$value_b - gb$value_a)
  expect_equal(gb$pct_change, 100 * (1.1653516964509745 / 1.8080987070945724 - 1))
  # California is "CA" in one release and "US-CA" in the other
  ca <- task[task$geo_id == "US-CA", ]
  expect_equal(c(ca$value_a, ca$value_b), c(1.2239390311116178, 0.8674886690384522))
  total <- d[d$geo_id == "US-CA" & d$variable == "usage_count", ]
  expect_equal(c(total$value_a, total$value_b), c(52617, 41038))
  # Namibia is matched to itself and nothing else
  nam <- d[d$geo_id == "NA" & d$variable == "usage_count", ]
  expect_equal(c(nam$value_a, nam$value_b), c(179, 151))
})

test_that("aei_compare works for the first two releases", {
  local_real_releases()
  expect_message(d <- aei_compare("2025-02-10", "2025-03-27"),
                 class = "aei_comparability_message")
  row <- d[d$task_name == bug_fixing, ]
  expect_equal(c(row$value_a, row$value_b), c(4.794204635770218, 6.650740112321237))
  expect_equal(attr(d, "aei_query")$comparability$field,
               c("sample_window", "min_obs_rule", "classifier_model"))
})

test_that("aei_compare refuses comparisons that would mislead", {
  local_real_releases()
  expect_error(aei_compare("2025-03-27", "2025-09-15"),
               class = "aei_error_not_comparable")
  expect_error(aei_compare("2026-03-24", "2026-06-26"),
               class = "aei_error_not_comparable")
  expect_error(aei_compare("2025-09-15", "2026-03-24",
                           by = c("cluster_name", "variable")),
               "do not identify a row")
  expect_error(aei_compare("2025-09-15", "2026-03-24", by = c("geo_id", "nope")),
               "not in both")
})

test_that("concentration across UK tasks leaves out unclassified conversations", {
  local_real_releases()
  uk <- aei_geography("2025-09-15", country = "GBR")
  tasks <- uk[uk$variable == "onet_task_pct", ]
  expect_equal(sum(tasks$value), 100)
  expect_message(out <- aei_concentration(tasks), class = "aei_message_excluded")
  expect_equal(out$n, 327L)
  expect_equal(out$hhi, 55.865019248347075)
  expect_equal(out$cr_4, 9.936339174378158)
  expect_equal(out$entropy_bits, 7.435071620353142)
  out <- suppressMessages(aei_concentration(tasks, rescale = TRUE))
  expect_equal(out$hhi, 110.14361806289294)
  # Counting them as tasks makes the index twelve times higher
  all_rows <- aei_concentration(tasks, exclude = NULL)
  expect_equal(all_rows$n, 329L)
  expect_equal(all_rows$hhi, 669.0286559365161)
  # Mixing every variable of the table is not a set of shares
  expect_warning(suppressMessages(aei_concentration(uk)),
                 class = "aei_warning_share_total")
})

test_that("aei_clusters works with its defaults and has the shape described", {
  local_real_releases()
  tree <- aei_clusters()
  expect_named(tree, "request_hierarchy")
  top <- tree$request_hierarchy[[1L]]
  expect_true(all(c("level", "cluster_name", "cluster_description", "children") %in%
                    names(top)))
  expect_equal(top$cluster_name, paste("Provide technical and academic assistance",
                                       "across scientific research and educational domains"))
  expect_equal(top$children[[1L]]$level, 1L)
  for (r in c("2025-02-10", "2026-01-15", "2026-06-26")) {
    expect_error(aei_clusters(r), class = "aei_error_not_available")
  }
})

test_that("aei_tasks reads the statements and links them to usage", {
  local_real_releases()
  st <- aei_tasks("2025-09-15")
  expect_true(all(c("O*NET-SOC Code", "Title", "Task", "soc_major_group") %in% names(st)))
  expect_true(bug_fixing %in% tolower(st$Task))
  expect_error(aei_tasks("2026-01-15"), class = "aei_error_not_available")
})

test_that("aei_download reads any file and explains one it cannot", {
  local_real_releases()
  long <- "release_2025_02_10/onet_task_mappings.csv"
  expect_equal(aei_download("2025-02-10", long)$pct,
               aei_download("2025-02-10", "onet_task_mappings.csv")$pct)
  expect_error(aei_download("2025-09-15", "data/input/bea_us_state_gdp_2024.csv"),
               "bea_us_state_gdp_2024.csv", class = "aei_error_parse")
})

test_that("occupation codes join exposure to robot ratings", {
  local_real_releases()
  exposure <- aei_labor_market("job_exposure", vintage = "2026_12")
  expect_equal(exposure$observed_exposure[exposure$occ_code == "15-1251"], 0.7451)
  robots <- aei_robot_exposure("occupations")
  expect_equal(robots$robot_exposure_index[robots$onetsoc_code == "53-3054.00"], 2.2235)
  # The codes of the two tables differ in form
  expect_warning(aei_link(exposure, robots, by = c(occ_code = "onetsoc_code")),
                 class = "aei_warning_no_match")
  robots$occ_code <- substr(robots$onetsoc_code, 1, 7)
  expect_warning(twice <- aei_link(exposure, robots, by = "occ_code"),
                 class = "aei_warning_repeated_keys")
  expect_equal(nrow(twice), nrow(exposure) + 1L)
  out <- aei_link(exposure, robots[!duplicated(robots$occ_code), ], by = "occ_code")
  expect_equal(out$occ_code, exposure$occ_code)
})
