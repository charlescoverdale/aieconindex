# What the package knows about each release, and how a release is found.

# Hugging Face base URLs for the Anthropic Economic Index dataset.
.aei_dataset_id  <- "Anthropic/EconomicIndex"
.aei_api_base    <- "https://huggingface.co/api/datasets/Anthropic/EconomicIndex/tree/main"
.aei_resolve_base <- "https://huggingface.co/datasets/Anthropic/EconomicIndex/resolve/main"
.aei_hf_base      <- "https://huggingface.co/datasets/Anthropic/EconomicIndex"
.aei_hf_api       <- "https://huggingface.co/api/datasets/Anthropic/EconomicIndex"

# Releases known at package build time.
#
# Sources for each row:
#   - release_id and release_date come from the directory listing on
#     Hugging Face (https://huggingface.co/datasets/Anthropic/EconomicIndex).
#   - model is taken from each release's blog post on
#     https://www.anthropic.com/economic-index and the README inside the
#     release directory on Hugging Face.
#   - report_url points to the Anthropic report (PDF or web report) for
#     that release when one exists; NA when the release is
#     documentation-only.
#   - The comparability columns are transcribed from each release's
#     report, data_documentation.md and data filenames on Hugging Face,
#     checked 2026-12-29. NA means neither the documentation nor the
#     report states it; it is never read as "same as other releases".
#   - conversation_filter: Handa et al. (2025), appendix B, kept only
#     conversations relevant to an occupation. The March 2025 report
#     ("Additional methodological details") dropped that and left out
#     conversations flagged by safety classifiers instead, as did the
#     reports of September 2025 and January 2026 (footnotes). The March
#     and June 2026 reports do not say.
#   - min_obs_rule: the reports of September 2025 and January 2026 leave
#     out cells with fewer than 15 conversations and 5 accounts, and
#     request topics with fewer than 500 and 250. Their
#     data_documentation.md adds the rule for places. The June 2026
#     documentation gives no numbers.
#   - request_topics: each release from September 2025 to March 2026 has
#     a list of its own in the data. The June 2026 appendix gives 20 new
#     top-level topics, whose ids and names are the same in v1.0.
#   - The first two releases have no data documentation, so theirs come
#     from the reports, checked 2026-12-27. Handa et al. (2025): Free and
#     Pro conversations, 7-day samples from December 2024 and January
#     2025, tasks with at least 15 conversations from 5 accounts. The
#     March 2025 report: one million Free and Pro conversations from the
#     11 days after the launch of Claude 3.7 Sonnet.
#   - Where Anthropic's own sources disagree, the value starts with
#     "Conflicting sources:" and is reported as such. The 2026-01-15
#     data documentation says its Claude.ai sample is Free and Pro,
#     while the January 2026 report (footnote 2) describes the same
#     November 2025 sample as Free, Pro and Max.
#   - classifier_model is the model Anthropic used to classify
#     conversations, from the release reports: the March 2025 report says
#     Claude 3.7 Sonnet replaced Claude 3.5 Sonnet; the September 2025
#     report (footnote 4) says Sonnet 4; the January 2026 report
#     (footnote 7) says it moved to Sonnet 4.5. Later reports do not
#     state it. `model` is the headline model of the report and is not
#     compared directly.
#   - onet_version is the edition of the O*NET database whose tasks are
#     used. The README of labor_market_impacts says 20.1 for the 2025
#     data and 30.2 from 2026-06-26, and the June 2026 appendix says the
#     switch came with that release. The task statements in the first
#     three releases are the 19,530 of O*NET 20.1, and every task in
#     2026-01-15 and 2026-03-24 is one of them.
#   - task_method is from chapter 1 of the June 2026 appendix, as is the
#     note that the classifier now reads more of each conversation.
#   - usage_index_base is documented for v1.0 only (README, "Geography"). For
#     2025-09-15 it is in Anthropic's own notebook
#     (calculate_usage_per_capita_index) and for 2026-06-26 it was worked out:
#     the index times the share of population adds up to 1.000 over the countries
#     published, and to 0.843 in 2025-09-15, where 15.7% of conversations have no
#     location. 1 / 0.843 = 1.1865.
#   - withheld_tasks was read off the files. In the first two releases the shares
#     and the row `none` add up to 100. From 2025-09-15 to 2026-03-24 they do so
#     with the row not_classified. Later files have no such row.
#     The fields compared, and the note shown for each, live in
#     .aei_comparability_fields below.
#
# Used as a fallback when the live Hugging Face API listing cannot be
# reached.
.aei_known_releases <- data.frame(
  release_id   = c("release_2025_02_10", "release_2025_03_27",
                   "release_2025_09_15", "release_2026_01_15",
                   "release_2026_03_24", "release_2026_06_26"),
  release_date = as.Date(c("2025-02-10", "2025-03-27",
                           "2025-09-15", "2026-01-15",
                           "2026-03-24", "2026-06-26")),
  model        = c("Claude 3.5 Sonnet", "Claude 3.7 Sonnet",
                   "Claude Sonnet 4", "Claude Sonnet 4.5",
                   "Claude Opus 4.5/4.6", "All Claude models"),
  report_url   = c("https://assets.anthropic.com/m/2e23255f1e84ca97/original/Economic_Tasks_AI_Paper.pdf",
                   "https://www.anthropic.com/news/anthropic-economic-index-insights-from-claude-sonnet-3-7",
                   "https://assets.anthropic.com/m/218c82b858610fac/original/Economic-Index.pdf",
                   "https://www-cdn.anthropic.com/096d94c1a91c6480806d8f24b2344c7e2a4bc666.pdf",
                   "https://www.anthropic.com/research/economic-index-march-2026-report",
                   "https://www.anthropic.com/research/economic-index-june-2026-report"),
  notes        = c("Initial release with O*NET task mappings and automation vs augmentation splits.",
                   "Cluster-level insights with the v2 report replication notebook.",
                   "Geographic and first-party API data added.",
                   "Economic primitives added.",
                   "Learning curves added.",
                   "Monthly cadence (April and May 2026 data); Artifacts metrics; new geo/category/metric schema."),
  claude_ai_plans    = c("Free and Pro", "Free and Pro",
                         "Free and Pro",
                         "Conflicting sources: Free and Pro (data documentation); Free, Pro and Max (January 2026 report)",
                         "Free, Pro and Max", "Free, Pro and Max"),
  claude_ai_products = c("Claude chat", "Claude chat",
                         "Claude chat", "Claude chat",
                         "Claude chat", "Claude chat and Cowork"),
  sample_window      = c("one week", "11 days",
                         "one week", "one week",
                         "one week", "calendar month"),
  conversation_filter = c("Conversations not relevant to an occupation",
                          rep("Conversations flagged by safety checks", 3L), NA, NA),
  min_obs_rule       = c("15 conversations and 5 accounts per task", NA,
                         "15 conversations and 5 accounts per cell, 500 and 250 per request topic; in the enriched table also 200 conversations per country and 100 per US state",
                         "15 conversations and 5 accounts per cell, 500 and 250 per request topic; in the enriched table also 200 conversations per country and 100 per region",
                         NA,
                         "Thresholds per cell and a minimum sample per place, without the numbers"),
  api_scope          = c("No API data", "No API data",
                         "1P API: customers with about half of its use", "1P API", "1P API",
                         "1P API excluding Claude Code"),
  classifier_model   = c("Claude 3.5 Sonnet", "Claude 3.7 Sonnet",
                         "Claude Sonnet 4", "Claude Sonnet 4.5",
                         NA, NA),
  onet_version       = c("20.1", "20.1", "20.1", "20.1", "20.1", "30.2"),
  task_method        = c(rep("Walks down a tree of O*NET tasks", 5L),
                         "Picks an O*NET detailed work activity, then a task within it"),
  request_topics     = c("No request topics", "Own list of 630 topics, in a separate file",
                         "List of the September 2025 release", "List of the January 2026 release",
                         "List of the March 2026 release",
                         "List under 20 broad topics, new in June 2026"),
  usage_index_base   = c("No usage index", "No usage index",
                         "All conversations, also those without a location",
                         "No usage index", "No usage index",
                         "Conversations with a location"),
  withheld_tasks     = c(rep("Left out of the total", 2L),
                         rep("In the total, as the row not_classified", 3L),
                         "No row for them, so shares of tasks add up to less than 100"),
  stringsAsFactors = FALSE
)

# Versioned monthly releases known at package build time, one row per
# release. From December 2026 Anthropic publishes the index as a
# versioned series: a `v<major>.<minor>` directory on Hugging Face that
# carries the full monthly history and is updated in place each month,
# with a manifest.json giving the release month, the last date covered
# and each file's SHA-256 and row count. The version changes only when
# Anthropic revises published months or changes how the data are
# produced.
#
#   - release is the manifest's `release` ("2026-10"); Anthropic names
#     it "release-2026-10".
#   - revision is the Hugging Face commit that published the release,
#     so a pinned release can still be read after the version directory
#     moves on. Its manifest is bundled in inst/manifests/<version>/.
#   - The comparability columns mirror .aei_known_releases and are
#     transcribed from the version README, checked 2026-12-29. The
#     README states the classifier (Claude Sonnet 4.6, every month).
.aei_known_versions <- data.frame(
  version            = "v1.0",
  release            = "2026-10",
  data_through       = as.Date("2026-10-31"),
  published          = as.Date("2026-12-15"),
  revision           = "031142af9fc9bc0bf3178a4e39fe02beaf93ff78",
  onet_version       = "30.2",
  claude_ai_plans    = "Free, Pro and Max",
  claude_ai_products = "Claude chat and Cowork",
  sample_window      = "calendar month",
  conversation_filter = "Conversations flagged as possible policy violations, and some from banned or deleted accounts",
  min_obs_rule       = "Thresholds per cell and a minimum sample per place, without the numbers",
  api_scope          = "1P API excluding Claude Code",
  classifier_model   = "Claude Sonnet 4.6",
  task_method        = "Picks an O*NET detailed work activity, then a task within it",
  request_topics     = "List under 20 broad topics, new in June 2026",
  usage_index_base   = "Conversations with a location",
  withheld_tasks     = "No row for them, so shares of tasks add up to less than 100",
  stringsAsFactors   = FALSE
)

# Comparability fields checked by aei_comparability(), with the source
# each applies to and the note shown
# when two releases differ on it. `schema` and `series` are derived
# from the release id by .aei_release_schema() and
# .aei_release_series() rather than stored above.
.aei_comparability_fields <- data.frame(
  field  = c("series", "schema", "claude_ai_plans", "claude_ai_products",
             "sample_window", "conversation_filter", "min_obs_rule", "api_scope",
             "classifier_model", "onet_version", "task_method", "request_topics",
             "usage_index_base", "withheld_tasks"),
  label  = c("Series", "File layout", "Plans sampled", "Products sampled",
             "Sample window", "Conversations left out", "Minimum-observation rule",
             "API traffic scope", "Classifier model", "O*NET version",
             "Task classification", "Request topics",
             "Base of the usage index", "Tasks withheld for privacy"),
  source = c("both", "both", "claude_ai", "claude_ai", "both", "claude_ai",
             "claude_ai", "1p_api", "both", "both", "both", "both",
             "claude_ai", "both"),
  note   = c(
    "The releases belong to different series or versions.",
    "Tables use different layouts and cannot be joined directly.",
    "The user population differs, so changes partly reflect who is sampled, not only how usage moved.",
    "The products covered differ, so changes partly reflect what is sampled.",
    "Windows of different length have different sampling noise and seasonality. From 2026-06-26 a fixed number of conversations is sampled every hour, so quiet hours count for more.",
    "Different conversations are left out before the shares are worked out, so shares can shift for reasons unrelated to usage.",
    "Suppression rules differ, so which geographies and tasks appear can change for reasons unrelated to usage.",
    "The API traffic covered differs, so changes partly reflect what is sampled.",
    "Conversations were classified by different models, so task and interaction-mode shares can shift for reasons unrelated to usage.",
    "Tasks come from different editions of O*NET, so task texts, and the occupations they belong to, differ.",
    "Conversations are matched to tasks in a different way, so task and occupation shares can shift for reasons unrelated to usage. From 2026-06-26 the classifier also reads much more of each conversation.",
    "Requests are sorted into a different list of topics, so topics and their shares do not line up.",
    "The usage index is worked out on a different total, or is not published. The 2025-09-15 release counts conversations without a location, which makes the index of every country 16% lower than on later data. Multiply it by 1.1865 to compare.",
    "Tasks with too few conversations to publish are treated differently, so shares of tasks and occupations do not line up. As the row not_classified they are 2% of the world's conversations and 24% of the UK's in 2025-09-15: a smaller sample has more of them. Leave out not_classified and none, and rescale the rest to 100, before you compare places or releases."
  ),
  stringsAsFactors = FALSE
)

# Parse the date embedded in a release_id ("release_2026_06_26" ->
# as.Date("2026-06-26")). Returns NA for ids without an embedded date
# (e.g. "labor_market_impacts").
.aei_release_id_date <- function(ids) {
  as.Date(sub("^release_", "", ids), format = "%Y_%m_%d")
}

# Classify a release into one of the three schema epochs the AEI has
# shipped so far. Date-based so that future releases default to the
# newest known schema rather than failing outright.
#   - "wide"    : up to 2025-03-27. Several small tables, the main one
#                 with a row per O*NET task and its share.
#   - "long"    : 2025-09-15 to 2026-03-24. One row per
#                 geography-facet-variable combination, single `value`
#                 column. Filenames carry the raw/enriched variant.
#   - "monthly" : 2026-06-26 onwards. Calendar-month aggregates with
#                 `geo_level`, `category_name`, `metric_id` columns and
#                 one file per source (no raw/enriched variant).
# Versioned releases ("v1.0") return "versioned": one file per source
# holding every month, read with aei_panel().
.aei_release_schema <- function(release_id) {
  if (.aei_is_versioned(release_id)) return("versioned")
  d <- .aei_release_id_date(release_id)
  if (is.na(d)) return("unknown")
  if (d < as.Date("2025-09-15")) return("wide")
  if (d < as.Date("2026-06-26")) return("long")
  "monthly"
}

# Versioned release directories look like "v1.0", "v1.1", "v2.0".
.aei_is_versioned <- function(ids) {
  grepl("^v\\d+\\.\\d+$", ids)
}

# The series a release belongs to, for aei_comparability().
.aei_release_series <- function(release_id) {
  if (.aei_is_versioned(release_id)) {
    return(paste0("versioned monthly series (", release_id, ")"))
  }
  "dated release"
}

# Session-level memo of the live release directories on Hugging Face,
# so that release resolution costs at most one network round trip per
# session. Failures are not memoised, and offline use degrades to the
# bundled release list.
.aei_live_cache <- new.env(parent = emptyenv())

.aei_live_root <- function() {
  if (!is.null(.aei_live_cache$root)) return(.aei_live_cache$root)
  listing <- tryCatch(.aei_hf_list(""), aei_error_source = .aei_keep_reason)
  if (is.null(listing)) return(NULL)
  .aei_live_cache$root <- listing
  listing
}

.aei_live_release_ids <- function() {
  listing <- .aei_live_root()
  if (is.null(listing)) return(character(0L))
  listing$path[listing$type == "directory" &
               grepl("^release_\\d{4}_\\d{2}_\\d{2}$", listing$path)]
}

# Versioned release directories on Hugging Face ("v1.0", ...).
.aei_live_versions <- function() {
  listing <- .aei_live_root()
  if (is.null(listing)) return(character(0L))
  listing$path[listing$type == "directory" & .aei_is_versioned(listing$path)]
}

# Folders that sit beside the releases and hold tables of their own. Only
# aei_files() and aei_download() read them.
.aei_folders <- c("labor_market_impacts", "robot_exposure")

# Turn the `release` argument into the name of a folder on Hugging Face.
# Accepts:
#   - "latest": the newest dated release, including one published after this
#     version of the package was built;
#   - "2026-03-24", "2026_03_24", "release_2026_03_24" or a Date;
#   - with any_folder = TRUE, a version of the monthly series ("v1.0") or one
#     of .aei_folders. The functions that read dated releases refuse them.
.aei_resolve_release <- function(release, any_folder = FALSE) {
  if (inherits(release, "Date")) release <- as.character(release)
  .aei_string(release, "release", "2026-03-24")
  if (release %in% .aei_folders) {
    if (any_folder) return(release)
    cli::cli_abort(c(
      "{.val {release}} is a folder of other tables, not a release.",
      "i" = "Read them with {.fn aei_download}."
    ), call = NULL)
  }
  if (.aei_is_versioned(release)) {
    if (!any_folder) {
      cli::cli_abort(c(
        "{.val {release}} is a version of the monthly series, which this function does not read.",
        "i" = "Read it with {.fn aei_panel}."
      ), call = NULL)
    }
    return(.aei_resolve_version(release))
  }
  bundled <- .aei_known_releases$release_id
  if (identical(release, "latest")) {
    ids <- union(bundled, .aei_live_release_ids())
    latest <- ids[which.max(.aei_release_id_date(ids))]
    if (!latest %in% bundled) {
      cli::cli_inform(c(
        "{.val latest} is {.val {latest}}, which is newer than this version of the package.",
        "i" = "Its layout may be new. List its files with {.code aei_files({.val {latest}})}."
      ))
    }
    return(latest)
  }
  id <- paste0("release_", gsub("-", "_", sub("^release_", "", release)))
  if (id %in% bundled) return(id)
  # Releases published since are found from the list on Hugging Face.
  live <- .aei_live_release_ids()
  if (id %in% live) return(id)
  offline <- length(live) == 0L
  cli::cli_abort(c(
    "There is no release {.val {release}}.",
    if (offline) .aei_reason(),
    "i" = "Known releases: {.val {sort(union(bundled, live), decreasing = TRUE)}}",
    "i" = if (offline) "Hugging Face could not be read, so a newer release would not be found."
  ), call = NULL)
}

# Filename pattern for the main usage CSV of a release. The first two
# releases name their table of task shares differently; 2025-03-27 ships
# the February shares again as task_pct_v1.csv beside its own. The AEI
# dropped the raw/enriched variant from filenames with the monthly
# schema (release_2026_06_26 onwards): files are now named
# aei_<source>_<date>.csv rather than aei_<variant>_<source>_<dates>.csv.
.aei_index_pattern <- function(schema, variant, source) {
  if (identical(schema, "wide")) {
    "/(onet_task_mappings|task_pct_v2)\\.csv$"
  } else if (identical(schema, "monthly")) {
    sprintf("aei_%s_\\d{4}-\\d{2}-\\d{2}.*\\.csv$", source)
  } else {
    sprintf("aei_%s_%s.*\\.csv$", variant, source)
  }
}

# Build a raw resolve URL for a given release + relative path. A
# `revision` (a Hugging Face commit id or ref) reads the file as it was
# at that commit rather than on the main branch.
.aei_resolve_url <- function(release_id, relpath, revision = "main") {
  base <- if (identical(revision, "main")) .aei_resolve_base
          else paste0(.aei_hf_base, "/resolve/",
                      utils::URLencode(revision, reserved = TRUE))
  paste(base, release_id, relpath, sep = "/")
}

# Format bytes as a human-readable string (B / KB / MB / GB / TB).
.aei_format_bytes <- function(x) {
  if (is.na(x)) return("NA")
  units <- c("B", "KB", "MB", "GB", "TB")
  i <- 1L
  while (x >= 1024 && i < length(units)) {
    x <- x / 1024
    i <- i + 1L
  }
  if (i == 1L) return(paste0(as.integer(x), " B"))
  sprintf("%.1f %s", x, units[i])
}
