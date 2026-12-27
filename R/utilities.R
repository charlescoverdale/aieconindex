# Internal helpers shared across aieconindex.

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
#   - The comparability columns (claude_ai_plans, claude_ai_products,
#     sample_window, min_obs_rule, api_scope) are transcribed from each
#     release's data_documentation.md and data filenames on Hugging
#     Face, checked 2026-12-16. NA means neither the documentation nor
#     the report states it; it is never read as "same as other releases".
#   - The first two releases have no data documentation, so theirs come
#     from the reports, checked 2026-12-27. Handa et al. (2025): Free and
#     Pro conversations, 7-day samples from December 2024 and January
#     2025, tasks with at least 15 conversations from 5 accounts. The
#     March 2025 report: one million Free and Pro conversations from the
#     11 days after the launch of Claude 3.7 Sonnet.
#   - Where Anthropic's own sources disagree, the value starts with
#     "Conflicting sources:" and is reported as such. The 2026-01-15
#     data documentation says its Claude.ai sample is Free and Pro,
#     while the January 2026 report (footnote 1) describes the same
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
#   - task_method is from chapter 1 of the June 2026 appendix.
#     The fields compared, and the note shown for each, live in
#     .aei_comparability_fields below.
#
# Used as a fallback when the live Hugging Face API listing cannot be
# reached, and as the lookup for citation metadata in `aei_cite()`.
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
  min_obs_rule       = c("15 conversations from 5 accounts per task", NA,
                         "200 conversations per country, 100 per state (enrichment step)",
                         "200 conversations per country, 100 per state (enrichment step)",
                         NA,
                         "Cell-level aggregation thresholds plus a per-geography sample floor"),
  api_scope          = c("No API data", "No API data",
                         "1P API", "1P API", "1P API",
                         "1P API excluding Claude Code"),
  classifier_model   = c("Claude 3.5 Sonnet", "Claude 3.7 Sonnet",
                         "Claude Sonnet 4", "Claude Sonnet 4.5",
                         NA, NA),
  onet_version       = c("20.1", "20.1", "20.1", "20.1", "20.1", "30.2"),
  task_method        = c(rep("Walks down a tree of O*NET tasks", 5L),
                         "Picks an O*NET detailed work activity, then a task within it"),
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
#     transcribed from the version README, checked 2026-12-19. The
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
  min_obs_rule       = "Cell-level aggregation thresholds plus a per-geography sample floor",
  api_scope          = "1P API excluding Claude Code",
  classifier_model   = "Claude Sonnet 4.6",
  task_method        = "Picks an O*NET detailed work activity, then a task within it",
  stringsAsFactors   = FALSE
)

# Comparability fields checked by aei_comparability() and
# aei_compare(), with the source each applies to and the note shown
# when two releases differ on it. `schema` and `series` are derived
# from the release id by .aei_release_schema() and
# .aei_release_series() rather than stored above.
.aei_comparability_fields <- data.frame(
  field  = c("series", "schema", "claude_ai_plans", "claude_ai_products",
             "sample_window", "min_obs_rule", "api_scope",
             "classifier_model", "onet_version", "task_method"),
  label  = c("Series", "File schema", "Plans sampled", "Products sampled",
             "Sample window", "Minimum-observation rule", "API traffic scope",
             "Classifier model", "O*NET version", "Task classification"),
  source = c("both", "both", "claude_ai", "claude_ai", "both", "claude_ai",
             "1p_api", "both", "both", "both"),
  note   = c(
    "The releases belong to different series or versions.",
    "Tables use different layouts and cannot be joined directly.",
    "The user population differs, so changes partly reflect who is sampled, not only how usage moved.",
    "The products covered differ, so changes partly reflect what is sampled.",
    "Windows of different length have different sampling noise and seasonality. From 2026-06-26 a fixed number of conversations is sampled every hour, so quiet hours count for more.",
    "Suppression rules differ, so which geographies and tasks appear can change for reasons unrelated to usage.",
    "The API traffic covered differs, so changes partly reflect what is sampled.",
    "Conversations were classified by different models, so task and interaction-mode shares can shift for reasons unrelated to usage.",
    "Tasks come from different editions of O*NET, so task texts, and the occupations they belong to, differ.",
    "Conversations are matched to tasks in a different way, so task and occupation shares can shift for reasons unrelated to usage."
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
  listing <- tryCatch(.aei_hf_list(""), error = function(e) NULL)
  if (is.null(listing) || nrow(listing) == 0L) return(NULL)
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

# Resolve a user-supplied release argument to a canonical release_id.
# Accepts:
#   - "latest"  : returns the most recent release_id by date, consulting
#                 the live Hugging Face listing so that releases published
#                 after this package version was built still resolve
#                 (offline use degrades to the bundled list)
#   - "2026_03_24" or "release_2026_03_24" : exact id (with or without prefix)
#   - a Date or coercible string ("2026-03-24")
#   - a versioned release ("v1.0"), only when `allow_versioned = TRUE`;
#     functions that read the dated-release files refuse it and point to
#     aei_panel(). "latest" always means the latest dated release.
.aei_resolve_release <- function(release, releases = NULL,
                                 allow_versioned = FALSE) {
  if (is.null(releases)) {
    releases <- .aei_known_releases
  }
  if (length(release) != 1L) {
    cli::cli_abort("`release` must be a single value, got length {length(release)}.")
  }
  if (is.character(release) && .aei_is_versioned(release)) {
    if (!allow_versioned) {
      cli::cli_abort(c(
        "{.val {release}} is a versioned monthly release, which this function does not read.",
        "i" = "Read it with {.fn aei_panel}."
      ))
    }
    known <- .aei_known_versions$version
    if (!release %in% known) known <- union(known, .aei_live_versions())
    if (!release %in% known) {
      cli::cli_abort(c(
        "Unknown versioned release {.val {release}}.",
        "i" = "Known versions: {.val {sort(known)}}"
      ))
    }
    return(release)
  }
  if (identical(release, "latest")) {
    ids <- union(releases$release_id, .aei_live_release_ids())
    latest <- ids[which.max(.aei_release_id_date(ids))]
    if (!latest %in% releases$release_id) {
      cli::cli_inform(c(
        "Resolved {.val latest} to {.val {latest}}, published after this aieconindex version was built.",
        "i" = "Schema support may be partial; inspect with {.code aei_files({.val {latest}})}."
      ))
    }
    return(latest)
  }
  rel <- as.character(release)
  if (rel %in% releases$release_id) return(rel)
  candidate <- if (grepl("^release_", rel)) rel
               else paste0("release_", gsub("-", "_", rel))
  if (candidate %in% releases$release_id) return(candidate)
  d <- tryCatch(suppressWarnings(as.Date(rel)),
                error = function(e) as.Date(NA_character_))
  if (length(d) == 1L && !is.na(d) && d %in% releases$release_date) {
    return(releases$release_id[releases$release_date == d][1L])
  }
  # Releases published after this package version was built are not in
  # the bundled table; fall back to the live Hugging Face listing.
  live <- .aei_live_release_ids()
  if (candidate %in% live) return(candidate)
  if (length(d) == 1L && !is.na(d)) {
    hit <- live[!is.na(.aei_release_id_date(live)) & .aei_release_id_date(live) == d]
    if (length(hit)) return(hit[1L])
  }
  cli::cli_abort(c(
    "Could not resolve release {.val {release}}.",
    "i" = "Known releases: {.val {sort(union(releases$release_id, live), decreasing = TRUE)}}",
    "i" = "Use {.code aei_releases()} to see what is currently available on Hugging Face."
  ))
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

# Compose a short user-agent string for HTTP requests.
.aei_user_agent <- function() {
  ver <- tryCatch(as.character(utils::packageVersion("aieconindex")),
                  error = function(e) "0.0.0")
  paste0("aieconindex/", ver, " (https://github.com/charlescoverdale/aieconindex)")
}
