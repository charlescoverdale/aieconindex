# aieconindex

> Tidy R access to the Anthropic Economic Index dataset.

[![CRAN
status](https://www.r-pkg.org/badges/version/aieconindex)](https://CRAN.R-project.org/package=aieconindex)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/aieconindex)](https://cran.r-project.org/package=aieconindex)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/aieconindex)](https://CRAN.R-project.org/package=aieconindex)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Data: CC-BY
4.0](https://img.shields.io/badge/data-CC--BY%204.0-blue.svg)](https://creativecommons.org/licenses/by/4.0/)

## Guides

Full documentation:
**[charlescoverdale.github.io/aieconindex](https://charlescoverdale.github.io/aieconindex/)**

| Article | What it covers |
|:---|:---|
| [Getting started](https://charlescoverdale.github.io/aieconindex/articles/aieconindex.html) | Reading the monthly panel and its breaks, the dated releases, and the labour market and robot exposure tables |
| [The Economic Index in five charts](https://charlescoverdale.github.io/aieconindex/articles/five-charts.html) | Five findings from the monthly series, each starting from the calls that fetch its data |
| [What observed exposure measures](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.html) | What the numbers are and are not: shares not volumes, missing is not zero, and the two exposure vintages |

The articles and the monthly panel examples below use the development
version (see [Installation](#installation)).

## Background

The [Anthropic Economic Index](https://www.anthropic.com/economic-index)
(AEI) is a recurring open dataset that maps real Claude conversations to
occupations and tasks. Anthropic classifies millions of conversations
against the U.S. Department of Labor’s
[O\*NET](https://www.onetonline.org/) task taxonomy and the Standard
Occupational Classification (SOC) system, and publishes the resulting
usage shares on [Hugging
Face](https://huggingface.co/datasets/Anthropic/EconomicIndex) under
CC-BY-4.0. Each release also splits conversations into automation-style
interactions (the user delegates to Claude) and augmentation-style
interactions (the user works through a task with Claude). From the
September 2025 release onwards, the data is broken down by country and
US state. Methodology is documented in [Handa et
al. (2025)](https://arxiv.org/abs/2503.04761); the privacy-preserving
classification pipeline is described in [Tamkin et
al. (2024)](https://arxiv.org/abs/2412.13678).

Six dated releases shipped between February 2025 and June 2026, covering
Claude 3.5 Sonnet through the current model family. Since December 2026
Anthropic has published the index as a versioned monthly series instead:
`v1.0` holds monthly data from April 2024 by country, subregion, O*NET
task, request topic and occupation, every release carries the full
history, and a new release follows about 45 days after each month ends.
Anthropic also publishes labor market impact tables (job exposure, task
penetration and the O*NET task crosswalk behind them, in dated vintages)
and robot exposure ratings for O\*NET tasks.

`aieconindex` reads the monthly panel with the release pinned and every
download checked against its published SHA-256, lists the documented
breaks in sample and method within and between releases, fetches the
dated releases’ usage tables, task statements, request hierarchies and
country slices, fetches the labor market and robot exposure tables,
caches downloads, and produces ready-made citations. Schema differences
across releases are handled internally, and releases published after
this package version was built still resolve via the live Hugging Face
listing. Three runtime dependencies (`cli`, `httr2`, `jsonlite`) plus
base R; with `arrow` installed, the monthly panel is read from Hugging
Face’s Parquet conversion, a fifth of the size of the CSV. No API key
needed.

## Table of contents

- [Guides](#guides)
- [Background](#background)
- [Installation](#installation)
- [Quick start](#quick-start)
- [Function reference](#function-reference)
  - [Monthly panel](#monthly-panel)
  - [Discovery](#discovery)
  - [Download](#download)
  - [Structured access](#structured-access)
  - [Analysis](#analysis)
  - [Reproducibility](#reproducibility)
  - [Cache management](#cache-management)
- [The aei_tbl class](#the-aei_tbl-class)
- [Common workflows](#common-workflows)
- [Releases covered](#releases-covered)
- [Caching](#caching)
- [Relationship to the Anthropic Python
  notebooks](#relationship-to-the-anthropic-python-notebooks)
- [Related work](#related-work)
- [Citation](#citation)
- [Contributing](#contributing)
- [Licensing and attribution](#licensing-and-attribution)

## Installation

``` r

install.packages("aieconindex")

# or the development version
# install.packages("remotes")
remotes::install_github("charlescoverdale/aieconindex")
```

R 4.1.0 or later. The monthly panel functions
([`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md),
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md),
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md))
and the
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md)
and
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md)
readers are in the development version only until 0.3.0 reaches CRAN;
CRAN’s 0.2.2 reads the dated releases.

## Quick start

``` r

library(aieconindex)

# 1. See what's available
aei_releases()
#> # AEI: releases · 7 rows
#>           release_id release_date               model
#> 1               v1.0   2026-12-15   All Claude models
#> 2 release_2026_06_26   2026-06-26   All Claude models
#> 3 release_2026_03_24   2026-03-24 Claude Opus 4.5/4.6
#> 4 release_2026_01_15   2026-01-15   Claude Sonnet 4.5
#> 5 release_2025_09_15   2025-09-15     Claude Sonnet 4
#> 6 release_2025_03_27   2025-03-27   Claude 3.7 Sonnet
#> 7 release_2025_02_10   2025-02-10   Claude 3.5 Sonnet
#> ...

# 2. Read the monthly panel: the share of UK Claude.ai conversations
#    that are for work, April 2024 to October 2026
uk <- aei_panel("claude_ai", geo_id = "GBR", category_name = "overall",
                metric_id = "use_case_work_pct",
                version = "v1.0", release = "2026-10")
tail(uk[, c("date_start", "value")])
#> # AEI: panel · release=v1.0 release-2026-10 · facet=claude_ai · 6 documented breaks · 6 rows
#>    date_start value
#> 26 2026-05-01 40.48
#> 27 2026-06-01 46.54
#> 28 2026-07-01 45.12
#> 29 2026-08-01 41.47
#> 30 2026-09-01 42.84
#> 31 2026-10-01 45.64

# 3. Look inside a dated release
aei_files("2025-09-15", recursive = TRUE)

# 4. Fetch a dated release's usage table
df <- aei_index("2025-09-15", source = "claude_ai", variant = "enriched")

# 5. Slice to a country
uk_2025 <- aei_geography("2025-09-15", country = "GBR")

# 6. Cite the dataset
aei_cite("2025-09-15", format = "bibtex")
```

## Function reference

### Monthly panel

| Function | Returns |
|----|----|
| `aei_panel(source, geo_id, geo_level, category_name, hierarchy_level, metric_id, month, version, release)` | The versioned monthly panel for one source, filtered while reading, as an `aei_tbl` with `Date` months |
| `aei_compare_months(month_a, month_b, ...)` | Month-on-month diff within a version, with the documented breaks between the months flagged |
| `aei_breaks(version, source, month)` | Documented changes in measurement within a version, with dates for plot shading |
| `aei_break_dummies(x, types)` | `x` with step dummies for lasting breaks and pulse dummies for one-off months, for regressions |

Sources are `"claude_ai"` (Claude chat and Cowork, from April 2024,
global, country and subregion rows), `"claude_code"` and `"1p_api"`
(from April 2026, global only). Every release carries the full history,
so the newest is the only one you need; pin `version` and `release` to
reproduce a result after Anthropic publishes the next month. A pinned
release is read from the Hugging Face commit that published it.

``` r

# The share of UK Claude.ai conversations that are for work, by month
uk <- aei_panel("claude_ai", geo_id = "GBR", category_name = "overall",
                metric_id = "use_case_work_pct",
                version = "v1.0", release = "2026-10")

# Documented breaks inside the panel, for shading a chart
aei_breaks("v1.0", source = "claude_ai", month = uk$date_start)

# Step and pulse dummies for a regression
uk <- aei_break_dummies(uk)

# Per-capita usage index, every country, October 2026
pc <- aei_panel("claude_ai", geo_level = "country", category_name = "overall",
                metric_id = "usage_per_capita_index", month = "2026-10")
```

The `claude_ai` CSV of `v1.0` is 1.9 GB. With the `arrow` package
installed,
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
downloads the Parquet conversion Hugging Face publishes for the newest
release (about 400 MB) and filters it without reading it all into
memory; otherwise it reads the CSV in chunks. CSVs are checked against
the SHA-256 in the release `manifest.json` and Parquet files against
Hugging Face’s SHA-256 and the manifest’s row count, so a conversion
that lags behind a new release is never read.

### Discovery

| Function | Returns |
|----|----|
| `aei_releases(live = TRUE)` | Available releases (live + bundled metadata) as an `aei_tbl` |
| `aei_files(release, recursive = TRUE)` | Recursive file tree for a release as an `aei_tbl` with `path`, `type`, `size_bytes` |

``` r

aei_releases(live = FALSE)        # offline-safe (uses bundled metadata)
aei_files("latest")               # tree of the most recent release
aei_files("2025-03-27", recursive = FALSE)  # top-level only
```

### Download

| Function | Returns |
|----|----|
| `aei_index(release, source, variant)` | Canonical usage table as an `aei_tbl` |
| `aei_download(release, path)` | CSVs as `aei_tbl`, JSON as parsed list, other extensions as local path |

[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
locates the canonical usage CSV by file-pattern matching. Arguments:

- `source`: `"claude_ai"` (consumer product traffic) or `"1p_api"`
  (first-party API). Not all releases include both.
- `variant`: `"raw"` (counts and percentages from Anthropic’s pipeline)
  or `"enriched"` (joined to O\*NET / SOC metadata, with derived
  per-capita and tier metrics). Older releases may only ship one
  variant. Ignored for releases from 2026-06-26 onwards, which ship a
  single file per source.

``` r

df_monthly  <- aei_index("2026-06-26", source = "claude_ai")
df_raw      <- aei_index("2026-03-24", source = "claude_ai", variant = "raw")
df_enriched <- aei_index("2025-09-15", source = "claude_ai", variant = "enriched")
df_api      <- aei_index("2026-06-26", source = "1p_api")
```

[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
fetches any path returned by
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md):

``` r

soc       <- aei_download("2025-03-27", "SOC_Structure.csv")
hierarchy <- aei_download("2025-09-15",
                          "data/output/request_hierarchy_tree_claude_ai.json")
report    <- aei_download("2026-01-15", "aei_v4_appendix.pdf")  # returns local path
```

### Structured access

| Function | Returns |
|----|----|
| `aei_clusters(release, source)` | Request-hierarchy tree (Clio output) as a parsed nested list |
| `aei_tasks(release)` | O\*NET task statements bundled with the release as an `aei_tbl` |
| `aei_geography(release, country, geography)` | Country, US-state, or subregion filter on the usage table |
| `aei_labor_market(table, vintage)` | Labor market impacts tables (`"job_exposure"`, `"task_penetration"`) from the `"2026_03"` or `"2026_12"` vintage |
| `aei_task_matches(vintage)` | The O\*NET 20.1 to 27.2 task crosswalk behind the 2026_12 vintage, with the match type |
| `aei_robot_exposure(table)` | Robot exposure index by occupation (`"occupations"`) or ratings by task (`"tasks"`) |

``` r

# Clio-derived request hierarchy (from 2025-09-15 onwards)
tree <- aei_clusters("2025-09-15", source = "claude_ai")

# Bundled O*NET task statements (ships in 2025-03-27)
tasks <- aei_tasks("2025-03-27")

# UK country slice (geographic facets ship from 2025-09-15 onwards)
uk <- aei_geography("2025-09-15", country = "GBR")

# Australia country slice
au <- aei_geography("2025-09-15", country = "AUS")

# US state-level breakdown
us_states <- aei_geography("2025-09-15", geography = "state_us")

# All subregions in the monthly schema (2026-06-26 onwards)
subs <- aei_geography("2026-06-26", geography = "subregion")

# Labor market impacts tables: the December 2026 scores, and the March
# 2026 scores that 0.2.2 and earlier returned
exposure    <- aei_labor_market("job_exposure", vintage = "2026_12")
exposure_03 <- aei_labor_market("job_exposure", vintage = "2026_03")
penetration <- aei_labor_market("task_penetration")
matches     <- aei_task_matches()

# Robot exposure index (0 to 3) by O*NET occupation
robots <- aei_robot_exposure("occupations")
```

Country codes are ISO-3 (`"GBR"`, `"AUS"`, `"USA"`). In the monthly
schema (2026-06-26 onwards) subregions carry ISO 3166-2 codes, so US
states appear as `"US-CA"`, `"US-NY"`, and so on. Releases before
2025-09-15 have no geographic data; the function errors informatively.

### Analysis

| Function | Returns |
|----|----|
| `aei_compare(release_a, release_b, ...)` | Release-on-release diff with `value_a`, `value_b`, `delta`, `pct_change`; join keys auto-detected from the shared schema; messages when the releases differ in sample or method |
| `aei_comparability(releases, source, months)` | Documented sample and method breaks between releases (plans, products, sample window, suppression rule, classifier, schema, series), or between months of the versioned series; run before building a panel |
| `aei_link(x, y, by, type)` | Generic merge that preserves the `aei_tbl` class; for splicing AEI to user-supplied data on a shared key |
| `aei_concentration(x, share_col, group_cols, top_n)` | HHI, top-N concentration ratio, Shannon entropy on usage shares |

``` r

# How did the cluster shares move between Sept 2025 and March 2026?
# (prints a message: the plans sampled and the classifier differ)
diff <- aei_compare("2025-09-15", "2026-03-24")
head(diff[order(-abs(diff$delta)), ])

# Which breaks sit inside a three-wave country panel?
aei_comparability(c("2025-09-15", "2026-01-15", "2026-03-24"))

# Is the dated June 2026 release comparable with the monthly series?
aei_comparability(c("2026-06-26", "v1.0"))

# And May against October 2026 within it?
aei_comparability(months = c("2026-05", "2026-10"), version = "v1.0")

# Splice AEI country shares to your own GDP-per-capita table
overlay <- data.frame(
  geo_id = c("GBR", "AUS", "USA"),
  gdp_pc = c(48000, 65000, 80000)
)
joined <- aei_link(aei_geography("2025-09-15"), overlay, by = "geo_id")

# How concentrated is UK Claude.ai usage across O*NET tasks?
uk <- aei_geography("2025-09-15", country = "GBR")
uk_tasks <- uk[uk$facet == "onet_task" & uk$variable == "onet_task_pct", ]
aei_concentration(uk_tasks)
```

[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)
is a thin wrapper over
[`base::merge()`](https://rdrr.io/r/base/merge.html) that preserves the
`aei_tbl` class and provenance metadata, supports left / inner / full
joins, and warns when a join produces zero rows. Use it to attach
occupational crosswalks (SOC, ANZSCO, ISCO, SOC2020 UK), national
labour-force data (ONS, BLS OEWS, ABS), or anything else keyed on
country code or task identifier.

### Reproducibility

| Function | Returns |
|----|----|
| `aei_cite(release, format, method = TRUE)` | Citation in plain text, BibTeX, or `bibentry` form |

By default
[`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
returns both the dataset citation and [Handa et
al. (2025)](https://arxiv.org/abs/2503.04761). Set `method = FALSE` for
the dataset only.

``` r

aei_cite()                                         # text, project-wide, with paper
aei_cite("2025-09-15", format = "bibtex")          # BibTeX, both refs
aei_cite("2026-03-24", format = "bibentry")        # bibentry object (multi-entry)
aei_cite(format = "text", method = FALSE)          # dataset only
aei_cite(attr(uk, "aei_query")$release)            # the monthly release read
```

### Cache management

| Function | Returns |
|----|----|
| [`aei_cache_dir()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_dir.md) | Path of the cache directory (override-aware) |
| [`aei_cache_info()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_info.md) | List with `dir`, `n_files`, `size_bytes`, `size_human`, `files` |
| [`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md) | Clears the cache; invisible NULL |

## The aei_tbl class

All data-returning functions emit an `aei_tbl`: a `data.frame` subclass
with provenance metadata stored in the `aei_query` attribute. The
metadata carries `endpoint`, the resolved release identifier, the source
URL, and the fetch timestamp; it is preserved across row and column
subsetting.

``` r

df <- aei_index("2025-09-15")
attr(df, "aei_query")
#> $endpoint   "index"
#> $release    "release_2025_09_15"
#> $facet      "raw/claude_ai"
#> $source_url "https://huggingface.co/datasets/Anthropic/EconomicIndex/.../aei_raw_claude_ai_*.csv"
#> $fetched_at "2026-04-28 18:34:00 BST"

# Custom print method shows the provenance header
print(df)
#> # AEI: index · release=release_2025_09_15 · facet=raw/claude_ai · 12345 rows
#> ...

# Subsetting preserves the class and attribute
sub <- df[df$value > 1, ]
class(sub)
#> [1] "aei_tbl" "data.frame"
```

The class inherits from `data.frame`, so any function that takes a data
frame works without conversion. Drop the class with
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) if you
need a plain frame.

## Common workflows

**Pin a release for production.** Default `release = "latest"` resolves
to the most recent release at call time, which is fine for exploration
but unsuitable for reproducible pipelines. Pin a release identifier
explicitly:

``` r

RELEASE <- "2025-09-15"  # or "release_2025_09_15"
df <- aei_index(RELEASE, source = "claude_ai", variant = "enriched")
```

**Replicate an Anthropic figure.** Anthropic ships Python replication
notebooks (`v2_report_replication.ipynb`) inside several releases. To
replicate the augmentation-vs-automation headline figure in R:

``` r

df <- aei_download("2025-03-27", "automation_vs_augmentation_v2.csv")
df$family <- ifelse(df$interaction_type %in% c("directive", "feedback loop"),
                    "Automation", "Augmentation")
```

**Country exposure ranking.** Top O\*NET tasks for the UK by share of
Claude.ai usage:

``` r

uk <- aei_geography("2025-09-15", country = "GBR")
top <- subset(uk, facet == "onet_task" & variable == "onet_task_pct")
top <- top[order(-top$value), ][1:15, c("cluster_name", "value")]
```

**Cross-country comparison.** Per-capita usage index for selected
economies:

``` r

df <- aei_index("2025-09-15", source = "claude_ai", variant = "enriched")
country_overall <- subset(df,
  geography == "country" &
  variable  == "usage_per_capita_index" &
  cluster_name == "not_classified" &
  level == 0
)
country_overall <- country_overall[order(-country_overall$value), ]
```

**Cite in a paper.** Drop the BibTeX form straight into your `.bib`:

``` r

cat(aei_cite("2025-09-15", format = "bibtex"), file = "refs.bib", append = TRUE)
```

## Releases covered

The package recognises every release published to Hugging Face up to
release-2026-10 of `v1.0`. Releases published after this package version
was built are discovered automatically via the Hugging Face API: dated
releases appear in
[`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md),
resolve in every data function (including `"latest"`), and default to
the newest known schema; new months of `v1.0`, and new versions, resolve
in
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).

| Version | First release | Coverage | Notes |
|----|----|----|----|
| `v1.0` | `release-2026-10` (2026-12-15) | `claude_ai` from April 2024; `claude_code` and `1p_api` from April 2026 | Monthly, full history in every release; classified by Claude Sonnet 4.6 against O\*NET 30.2; April and May 2026 re-issued; read with [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md) |

The dated releases:

| Release | Headline model | Notes |
|----|----|----|
| `release_2025_02_10` | Claude 3.5 Sonnet | Initial release; O\*NET task mappings; automation vs augmentation |
| `release_2025_03_27` | Claude 3.7 Sonnet | Cluster-level insights; v2 report replication notebook |
| `release_2025_09_15` | Claude Sonnet 4 | Geographic + first-party API data added; long-format schema |
| `release_2026_01_15` | Claude Sonnet 4.5 | Economic primitives added |
| `release_2026_03_24` | Claude Opus 4.5/4.6 | Learning curves added |
| `release_2026_06_26` | All Claude models | Monthly cadence (April + May 2026); Artifacts metrics; new geo/category/metric schema |

Each release ships its own `data_documentation.md` (or, for versions,
`README.md`) on Hugging Face. The package’s
[`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
blends bundled metadata (model, report URL) with a live Hugging Face
listing. Anthropic also publishes a `labor_market_impacts` directory
(job exposure and task penetration tables in vintages `2026_03` and
`2026_12`, and the task crosswalk), available via
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
and
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md),
and a `robot_exposure` directory, available via
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md).

## Caching

Downloaded files are cached under the path returned by
[`aei_cache_dir()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_dir.md),
which defaults to `tools::R_user_dir("aieconindex", "cache")`. Override
before the first call:

``` r

options(aieconindex.cache_dir = "/your/preferred/path")
```

Cache is keyed by release identifier and relative path, so re-downloads
are byte-identical to the original. Versioned releases are cached by
version and release month (`v1.0/2026-10/`), since the version directory
on Hugging Face changes every month.

``` r

aei_cache_info()
#> $dir         "/Users/.../aieconindex/cache"
#> $n_files     3
#> $size_bytes  126839425
#> $size_human  "121.0 MB"
#> $files       <data.frame: 3 rows>

aei_cache_clear()  # removes all cached files
```

The latest release usage CSVs are large (the June 2026 `claude_ai` file
exceeds 200 MB), so the first call to a fresh release is
bandwidth-heavy;
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
reports the file size before starting any download over 50 MB.
Subsequent calls are served from disk.

## Relationship to the Anthropic Python notebooks

Anthropic ships its own replication code as Jupyter notebooks inside
several releases
(e.g. `release_2025_03_27/v2_report_replication.ipynb`). For exact
figure replication, use those. `aieconindex` is the R-side equivalent of
Hugging Face’s Python `datasets` loader: typed, cached access to the
same source files, with downstream analysis left to you.

## Related work

- [Anthropic/EconomicIndex on Hugging
  Face](https://huggingface.co/datasets/Anthropic/EconomicIndex): the
  upstream dataset.
- [Handa et al. (2025),
  arXiv:2503.04761](https://arxiv.org/abs/2503.04761): the
  methodological source paper.
- [Tamkin et al. (2024),
  arXiv:2412.13678](https://arxiv.org/abs/2412.13678): the Clio system
  paper.
- [Felten, Raj, and Seamans (2021)](https://doi.org/10.1002/smj.3286):
  the AI Occupational Exposure (AIOE) measure.
- [Acemoglu and Restrepo (2018)](https://doi.org/10.1257/aer.20160696):
  a task-based model of automation, discussed by Handa et al. (2025).
- [O\*NET Database](https://www.onetonline.org/): the U.S. Department of
  Labor’s task taxonomy.
- Standard Occupational Classification (SOC): the U.S. Bureau of Labor
  Statistics’ occupational classification system.
- [Anthropic Economic
  Futures](https://www.anthropic.com/economic-futures): Anthropic’s
  broader economic research programme.

## Related packages

| Package | Description |
|----|----|
| [`inequality`](https://github.com/charlescoverdale/inequality) | Inequality and poverty measurement (labour-market distributional context) |
| [`ons`](https://github.com/charlescoverdale/ons) | UK labour market data (employment, wages by occupation) |
| [`fred`](https://github.com/charlescoverdale/fred) | US labour market data (employment, productivity, occupational wages) |
| [`readoecd`](https://github.com/charlescoverdale/readoecd) | OECD international labour and skills data |
| [`evaluatellm`](https://github.com/charlescoverdale/evaluatellm) | Statistical inference for LLM evaluations |

## Citation

Cite both the package and the underlying dataset:

``` r

citation("aieconindex")
aei_cite("2025-09-15", format = "bibtex")
```

[`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
returns the dataset citation alongside [Handa et
al. (2025)](https://arxiv.org/abs/2503.04761), the methodological source
paper.

## Contributing

Issues and pull requests welcome at
<https://github.com/charlescoverdale/aieconindex/issues>. Useful
contributions for v0.3 include:

- Occupational crosswalks (SOC ↔︎ ANZSCO ↔︎ ISCO ↔︎ SOC2010_UK)
- Joins to ONS Labour Force Survey, BLS OEWS, ABS Labour Force
- Replication helpers for specific Anthropic figures
- Vignettes demonstrating multi-release comparisons

For Anthropic-introduced schema changes that break
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
or
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
please open an issue with a sample of the new file structure (output of
`aei_files(<new_release>)`).

## Licensing and attribution

This package is released under the [MIT
License](https://charlescoverdale.github.io/aieconindex/LICENSE.md).

The underlying Anthropic Economic Index dataset is released by Anthropic
under [Creative Commons Attribution 4.0 International
(CC-BY-4.0)](https://creativecommons.org/licenses/by/4.0/). When using
this package to retrieve or redistribute that data, attribution to
Anthropic is required, and the dataset page gives the citation for each
release. [Handa et al. (2025)](https://arxiv.org/abs/2503.04761)
describes the method. Use
[`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
for ready-made citation strings.

The bundled O\*NET and SOC reference data (when accessed through the
AEI) inherit their respective licences. See the [O\*NET licensing
page](https://www.onetonline.org/help/license) and the BLS Standard
Occupational Classification documentation.

This product uses the Anthropic Economic Index data but is not endorsed
or certified by Anthropic.
