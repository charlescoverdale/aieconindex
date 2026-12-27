# Cut the test fixtures from Anthropic's own files.
#
#   Rscript data-raw/test_fixtures.R <folder>
#
# <folder> is a copy of https://huggingface.co/datasets/Anthropic/EconomicIndex
# (the files named below are enough) with tree.json, the listing from
# https://huggingface.co/api/datasets/Anthropic/EconomicIndex/tree/main?recursive=true
#
# Rows are copied as they stand, line by line. The copies have short names
# (a package cannot hold paths over 100 characters) and files.csv says which
# file each came from, so that the tests can lay them out as a cache. The
# numbers the tests expect were read from the full files with Python, not
# with this package.
#
# tests/testthat/fixtures/panel-v1.csv is different: it is made up, to hold
# awkward cells (a task id with leading zeros, a name that is "NA", an empty
# id) for the tests of the reader. Nothing is concluded from its values.

from <- commandArgs(trailingOnly = TRUE)[1L]
to <- "tests/testthat/fixtures/real"
unlink(to, recursive = TRUE)
dir.create(to, recursive = TRUE)
index <- data.frame(name = character(0L), path = character(0L))

# A short name for a copy, noted in the index
copy_of <- function(path, name) {
  index[nrow(index) + 1L, ] <<- list(name, path)
  file.path(to, name)
}

read <- function(f) {
  utils::read.csv(f, colClasses = "character", na.strings = character(0L),
                  check.names = FALSE, encoding = "UTF-8")
}

# Keep the lines of `path` for which keep(table) is TRUE.
cut_csv <- function(path, name, keep) {
  f <- file.path(from, path)
  lines <- readLines(f, encoding = "UTF-8", warn = FALSE)
  x <- read(f)
  # A cell with a line break would put rows and lines out of step
  stopifnot(length(lines) == nrow(x) + 1L)
  k <- keep(x)
  stopifnot(sum(k) > 0L)
  con <- file(copy_of(path, name), "wb")
  writeLines(lines[c(TRUE, k)], con, useBytes = TRUE)
  close(con)
  message(path, ": ", sum(k), " of ", nrow(x), " rows")
}

# Tasks followed across releases: the most common, and one in few places
tasks <- c(
  "modify existing software to correct errors, to adapt it to new hardware, or to upgrade interfaces and improve performance.",
  "write new programs or modify existing programs to meet customer requirements, using current programming languages and technologies.",
  "correct errors by making appropriate changes and rechecking the program to ensure that the desired results are produced.",
  "none", "not_classified"
)
cut_csv("release_2025_02_10/onet_task_mappings.csv", "tasks-2025-02.csv",
        function(x) x$task_name %in% tasks | seq_len(nrow(x)) %% 50 == 0)
cut_csv("release_2025_03_27/task_pct_v2.csv", "tasks-2025-03.csv",
        function(x) x$task_name %in% tasks | seq_len(nrow(x)) %% 50 == 0)

# Places: the world, the UK and England, Namibia, the US and California
places <- function(x) {
  x$geo_id %in% c("GLOBAL", "GB", "GBR", "NA", "NAM", "US", "USA",
                  "GB-ENG", "GB-SCT", "US-CA", "ZA-not_classified", "NA-KH")
}
long <- function(x) {
  total <- x$facet %in% c("country", "country-state", "state_us")
  task <- x$facet == "onet_task" & x$variable %in% c("onet_task_pct", "onet_task_count")
  uk <- x$geo_id %in% c("GB", "GBR") & x$variable == "onet_task_pct"
  ca <- x$geography == "state_us" & x$geo_id == "CA"
  (places(x) | ca) & (total | (task & (x$cluster_name %in% tasks | uk)))
}
cut_csv("release_2025_09_15/data/intermediate/aei_raw_claude_ai_2025-08-04_to_2025-08-11.csv",
        "raw-2025-09.csv", long)
cut_csv("release_2025_09_15/data/output/aei_enriched_claude_ai_2025-08-04_to_2025-08-11.csv",
        "enriched-2025-09.csv", long)
cut_csv("release_2025_09_15/data/intermediate/aei_raw_1p_api_2025-08-04_to_2025-08-11.csv",
        "api-2025-09.csv", long)
cut_csv("release_2026_01_15/data/intermediate/aei_raw_claude_ai_2025-11-13_to_2025-11-20.csv",
        "raw-2026-01.csv", long)
cut_csv("release_2026_03_24/data/aei_raw_claude_ai_2026-02-05_to_2026-02-12.csv",
        "raw-2026-03.csv", long)
cut_csv("release_2026_03_24/data/aei_raw_1p_api_2026-02-05_to_2026-02-12.csv",
        "api-2026-03.csv", long)
monthly <- function(x) {
  places(x) & (x$metric_id %in% c("usage_pct", "usage_per_capita_index", "use_case_work_pct") &
                 x$category_name == "overall" |
                 x$category_name == "soc_occupation" & x$hierarchy_level == "1" &
                 x$metric_id == "pct")
}
cut_csv("release_2026_06_26/data/aei_claude_ai_2026-06-26.csv", "monthly-2026-06.csv", monthly)

cut_csv("release_2025_09_15/data/intermediate/onet_task_statements.csv",
        "statements-2025-09.csv",
        function(x) tolower(x$Task) %in% tasks | seq_len(nrow(x)) %% 400 == 0)

# The US Bureau of Economic Analysis table, which is not a plain CSV
bea <- "release_2025_09_15/data/input/bea_us_state_gdp_2024.csv"
file.copy(file.path(from, bea), copy_of(bea, "bea.csv"))

# Two of the 25 broadest request clusters, two clusters deep
tree_file <- "release_2025_09_15/data/output/request_hierarchy_tree_claude_ai.json"
tree <- jsonlite::fromJSON(file.path(from, tree_file), simplifyVector = FALSE)
cut <- function(x) {
  x$children <- lapply(utils::head(x$children, 2L), cut)
  x
}
tree$request_hierarchy <- lapply(tree$request_hierarchy[1:2], cut)
jsonlite::write_json(tree, copy_of(tree_file, "tree-2025-09.json"), auto_unbox = TRUE)

# Exposure scores and robot ratings
occ <- c("15-1251", "15-1252", "53-3054", "35-2021", "11-1011", "11-1021")
for (v in c("2026_03", "2026_12")) {
  cut_csv(sprintf("labor_market_impacts/%s/job_exposure.csv", v), paste0("exposure-", v, ".csv"),
          function(x) x$occ_code %in% occ)
}
cut_csv("robot_exposure/robot_exposure_occupations.csv", "robots.csv",
        function(x) substr(x$onetsoc_code, 1, 7) %in% occ)

# What is in each release's folder
listing <- jsonlite::fromJSON(file.path(from, "tree.json"))
listing <- listing[grepl("^release_", listing$path), c("type", "path", "size")]
utils::write.csv(listing, file.path(to, "listing.csv"), row.names = FALSE,
                 quote = FALSE, eol = "\n")
utils::write.csv(index, file.path(to, "files.csv"), row.names = FALSE,
                 quote = FALSE, eol = "\n")
