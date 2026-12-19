# Getting started with aieconindex

The [Anthropic Economic Index](https://www.anthropic.com/economic-index)
measures what people use Claude for: which tasks and occupations, for
work or not, in which countries, and how much of the work they hand
over. Anthropic publishes the data on [Hugging
Face](https://huggingface.co/datasets/Anthropic/EconomicIndex).
aieconindex reads it into R as tidy data frames, caches every download,
verifies each file against the checksums Anthropic publishes, and keeps
track of where the data’s measurement changes.

This vignette covers the first steps. The
[showcase](https://charlescoverdale.github.io/aieconindex/articles/five-charts.html)
shows what the data can say, and [What observed exposure
measures](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.html)
explains what the numbers are and are not.

## Installation

``` r

install.packages("aieconindex")

# Or the development version from GitHub
# install.packages("remotes")
remotes::install_github("charlescoverdale/aieconindex")
```

``` r

library(aieconindex)
```

## What there is to read

Anthropic has published the Index in two forms. From February 2025 to
June 2026 it came as dated releases, each a snapshot of one sample.
Since December 2026 it has been a versioned monthly series: version
`v1.0` holds every month from April 2024, and a new release adds the
latest month about 45 days after it ends.
[`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
lists both.

``` r

aei_releases()[, c("release_id", "release_date", "sample_window")]
#> # AEI: releases · 7 rows
#>           release_id release_date  sample_window
#> 1               v1.0   2026-12-15 calendar month
#> 2 release_2026_06_26   2026-06-26 calendar month
#> 3 release_2026_03_24   2026-03-24       one week
#> 4 release_2026_01_15   2026-01-15       one week
#> 5 release_2025_09_15   2025-09-15       one week
#> 6 release_2025_03_27   2025-03-27           <NA>
#> 7 release_2025_02_10   2025-02-10           <NA>
```

## The monthly panel

The monthly series has one file per source: `claude_ai` (Claude chat and
Cowork, from April 2024), `1p_api` (Anthropic’s first-party API, from
April 2026) and `claude_code` (agentic coding sessions, from April
2026). Each row is one metric for one geography, month and category.
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
reads a source and filters it while reading, so you get only the rows
you ask for:

``` r

work <- aei_panel("claude_ai", geo_id = c("GBR", "USA"),
                  category_name = "overall", metric_id = "use_case_work_pct",
                  version = "v1.0", release = "2026-10")
#> The months read from "v1.0" / "claude_ai" include 6 documented changes in
#> measurement.
#> ℹ See `attr(x, "aei_query")$breaks` or `aei_breaks()`.
tail(work[, c("date_start", "geo_id", "metric_id", "value")], 4)
#> # AEI: panel · release=v1.0 release-2026-10 · facet=claude_ai · 6 documented breaks · 4 rows
#>    date_start geo_id         metric_id value
#> 59 2026-09-01    GBR use_case_work_pct 42.84
#> 60 2026-09-01    USA use_case_work_pct 37.75
#> 61 2026-10-01    GBR use_case_work_pct 45.64
#> 62 2026-10-01    USA use_case_work_pct 42.21
```

The message says that the months read cross documented changes in how
the data are measured. More on those below.

![Line chart of the share of Claude conversations that are for work, UK
and US, April 2024 to October 2026. Both rise to the mid 50s in the
second half of 2024, peaking at 57.6%, and drift down from 2025. The UK
ends at 45.6% and the US at 42.2%. Grey bands mark the three months in
2026 where Anthropic changed how the data are
sampled.](figures/start-panel-chart-1.png)

The `claude_ai` file is 1.9 GB as CSV. With the `arrow` package
installed,
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
reads the Parquet copy that Hugging Face makes of the newest release,
about 400 MB, without loading it all into memory. Without `arrow` it
reads the CSV in chunks. Both give the same table, and both are cached,
so the second call takes under a second.

Every file is checked before it is used: a CSV against the SHA-256 in
the release’s `manifest.json`, and Parquet files against the SHA-256
Hugging Face records and the row count in the manifest.

### Pinning a release

Without `version` and `release`,
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
reads the newest release, so results move when Anthropic adds a month.
Pin both to make an analysis reproducible. A pinned release is read from
the Hugging Face commit that published it:

``` r

attr(work, "aei_query")[c("version", "data_release", "data_through", "revision")]
#> $version
#> [1] "v1.0"
#> 
#> $data_release
#> [1] "2026-10"
#> 
#> $data_through
#> [1] "2026-10-31"
#> 
#> $revision
#> [1] "031142af9fc9bc0bf3178a4e39fe02beaf93ff78"
```

### Breaks in measurement

Months within a version are not all measured the same way. Anthropic
documents a new `claude_ai` sampling method in April 2026, long sessions
added in September 2026, and chat and Cowork sampled together from
October 2026.
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md)
returns these as dates, ready for shading a chart as above:

``` r

aei_breaks("v1.0", source = "claude_ai")[, c("date_start", "type", "label")]
#> # AEI: breaks · release=v1.0 · facet=claude_ai · 8 rows
#>   date_start     type                    label
#> 1 2024-04-01   caveat     Geolocation coverage
#> 2 2024-05-01   caveat     Geolocation coverage
#> 3 2026-04-01    break          Sampling method
#> 4 2026-04-01  partial          Cowork coverage
#> 5 2026-04-01 reissued          Re-issued month
#> 6 2026-05-01 reissued          Re-issued month
#> 7 2026-09-01    break            Session scope
#> 8 2026-10-01    break Chat and Cowork sampling
```

For a regression,
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md)
adds a step dummy for each lasting break, to sit alongside whatever else
the model controls for (here, a linear trend):

``` r

uk <- aei_break_dummies(work[work$geo_id == "GBR", ], types = "break")
uk$trend <- seq_len(nrow(uk))
coef(lm(value ~ trend + break_2026_04 + break_2026_09 + break_2026_10, data = uk))
#>   (Intercept)         trend break_2026_04 break_2026_09 break_2026_10 
#>   51.27368534   -0.01909483   -7.25612500   -0.60471552    2.81909483
```

[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
lists every documented difference between two months, or between
releases:

``` r

aei_comparability(months = c("2026-05", "2026-10"), version = "v1.0")[, c("field", "status")]
#> # AEI: comparability · release=v1.0 2026-05, 2026-10 · facet=claude_ai · 2 rows
#>               field status
#> 1     session_scope  break
#> 2 products_sampling  break
```

## The aei_tbl class

Every function returns an `aei_tbl`: a data frame that remembers where
it came from. The query is stored in an attribute, and subsetting keeps
it:

``` r

names(attr(work, "aei_query"))
#>  [1] "endpoint"     "release"      "version"      "data_release" "data_through"
#>  [6] "revision"     "facet"        "format"       "breaks"       "source_url"  
#> [11] "fetched_at"
```

## Dated releases

The dated releases from 2025-02-10 to 2026-06-26 remain available.
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
reads the main usage table of one, smoothing over the changes in file
layout between releases, and
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
slices it by country or US state.
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
lists a release’s files and
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
fetches any one of them:

``` r

aei_files("2025-03-27", recursive = FALSE)[, c("path", "size_bytes")]
#> # AEI: files · release=release_2025_03_27 · 14 rows
#>                                                            path size_bytes
#> 1  release_2025_03_27/automation_augmentation_by_occupation.png     672136
#> 2     release_2025_03_27/automation_augmentation_comparison.png     149993
#> 3     release_2025_03_27/automation_vs_augmentation_by_task.csv     561368
#> 4          release_2025_03_27/automation_vs_augmentation_v1.csv        197
#> 5          release_2025_03_27/automation_vs_augmentation_v2.csv        198
#> 6                         release_2025_03_27/cluster_level_data          0
#> 7      release_2025_03_27/normalized_automation_by_category.png     854296
#> 8                   release_2025_03_27/onet_task_statements.csv    3592256
#> 9                                  release_2025_03_27/README.md       3205
#> 10                         release_2025_03_27/SOC_Structure.csv      77176
#> 11                           release_2025_03_27/task_pct_v1.csv     461306
#> 12                           release_2025_03_27/task_pct_v2.csv     435372
#> 13               release_2025_03_27/task_thinking_fractions.csv     372332
#> 14               release_2025_03_27/v2_report_replication.ipynb    1897331
```

The dated releases and the monthly series are separate series. Anthropic
says the dated data are not directly comparable with `v1.0`, and between
dated releases the plans sampled, the classifier and the sample window
all changed.
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
flags the differences and
[`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md)
reports them when it compares two releases.

## Labour market exposure and robots

Anthropic also publishes scores from its labour market research.
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
reads occupation-level observed exposure and task-level penetration,
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md)
the crosswalk between O\*NET editions behind them, and
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md)
ratings of how far robots could do the physical tasks in each
occupation:

``` r

exposure <- aei_labor_market("job_exposure", vintage = "2026_12")
head(exposure[order(-exposure$observed_exposure), ], 5)
#> # AEI: labor_market · release=labor_market_impacts/2026_12 · facet=job_exposure · 5 rows
#>     occ_code                            title observed_exposure
#> 74   15-1251             Computer Programmers            0.7451
#> 489  43-9021                Data Entry Keyers            0.7406
#> 462  43-4051 Customer Service Representatives            0.7011
#> 75   15-1252              Software Developers            0.6894
#> 72   15-1243              Database Architects            0.6728
```

[What observed exposure
measures](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.html)
explains how these scores are built.

## Caching

Downloads are cached under `tools::R_user_dir("aieconindex", "cache")`.
Set `options(aieconindex.cache_dir = "/your/path")` before the first
call to use another folder.
[`aei_cache_info()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_info.md)
lists what is held and
[`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md)
removes it.

## Citing the data

The data are released under CC BY 4.0. Cite the release you used:

``` r

aei_cite("v1.0 release-2026-10", format = "bibtex")
#> [1] "@misc{aei-release-2026-10-v1.0,\n  author = {{Anthropic}},\n  title = {Anthropic Economic Index data (release-2026-10, v1.0)},\n  year = {2026},\n  note = {Versioned monthly series. CC-BY-4.0.},\n  url = {https://www.anthropic.com/economic-index}\n}\n\n@misc{handa2025economic,\n  author = {Handa, Kunal and Tamkin, Alex and McCain, Miles and Huang, Saffron and Durmus, Esin and Heck, Sarah and Mueller, Jared and Hong, Jerry and Ritchie, Stuart and Belonax, Tim and Troy, Kevin K. and Amodei, Dario and Kaplan, Jared and Clark, Jack and Ganguli, Deep},\n  title = {Which Economic Tasks are Performed with AI? Evidence from Millions of Claude Conversations},\n  year = {2025},\n  note = {arXiv:2503.04761},\n  url = {https://arxiv.org/abs/2503.04761}\n}"
```

aieconindex is not affiliated with or endorsed by Anthropic.
