# aieconindex

An R package for the [Anthropic Economic
Index](https://www.anthropic.com/economic-index): what people use Claude
for, by task, occupation, country and month.

## What is the Anthropic Economic Index?

Anthropic samples conversations with Claude, has a model classify each
one against the tasks in the US Department of Labor’s
[O\*NET](https://www.onetonline.org/) database, and publishes the shares
on [Hugging
Face](https://huggingface.co/datasets/Anthropic/EconomicIndex) under a
CC BY 4.0 licence. The data also say how people work with Claude
(handing a task over, or working through it together), whether the use
is for work, and, from the September 2025 release, which country it came
from. [Handa et al. (2025)](https://arxiv.org/abs/2503.04761) describe
the method and [Tamkin et al. (2024)](https://arxiv.org/abs/2412.13678)
the system that keeps conversations private.

The index has come in two forms:

- **The monthly series**, since December 2026. Version `v1.0` covers
  every month from April 2024, and a new release adds a month about 45
  days after it ends.
- **Dated releases**, six of them from February 2025 to June 2026, each
  a snapshot of one sample.

Anthropic also publishes scores of how exposed each occupation is to use
of Claude, and ratings of how far robots could do its physical tasks.

## Why does this package exist?

The files can be downloaded by hand. The hard parts come after that:

- **The layout changed twice** across the dated releases. The package
  finds the right file in each and reads it.
- **The measurement changed too.** The plans and products sampled, the
  sample window, the model that classifies conversations and the edition
  of O\*NET have all changed. The package lists the changes from
  Anthropic’s documentation, as dates and as flags on any comparison.
- **The files are large and are updated in place.** The main monthly
  file is 1.9 GB. The package reads the rows asked for, checks each
  monthly file against its published hash, and can pin a release so that
  results do not move.

## Guides

Full documentation:
**[charlescoverdale.github.io/aieconindex](https://charlescoverdale.github.io/aieconindex/)**

| Article | What it covers |
|:---|:---|
| [Getting started](https://charlescoverdale.github.io/aieconindex/articles/aieconindex.html) | Reading the monthly series and its breaks, the dated releases, and the exposure tables |
| [The Economic Index in five charts](https://charlescoverdale.github.io/aieconindex/articles/five-charts.html) | Five findings from the monthly series, each starting from the calls that fetch its data |
| [What observed exposure measures](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.html) | What the numbers are and are not: shares not volumes, missing is not zero, and the two sets of exposure scores |

## Installation

``` r

install.packages("aieconindex")

# or the development version, which this page describes
# install.packages("pak")
pak::pak("charlescoverdale/aieconindex")
```

The version on CRAN (0.2.2) has none of the monthly functions, and
several of its functions for the dated releases do not work or give
wrong results: see the [change
log](https://charlescoverdale.github.io/aieconindex/news/).

No API key is needed. Installing
[arrow](https://arrow.apache.org/docs/r/) as well makes the monthly
series quicker to read: about 400 MB to download in place of 1.9 GB.

## Quick start

``` r

library(aieconindex)

# The share of UK conversations that are for work, by month
uk <- aei_panel("claude_ai", geo_id = "GBR", category_name = "overall",
                metric_id = "use_case_work_pct",
                version = "v1.0", release = "2026-10")
#> The months read from "v1.0" / "claude_ai" include 6 documented changes in measurement.
#> ℹ See `attr(x, "aei_query")$breaks` or `aei_breaks()`.
tail(uk[, c("date_start", "value")], 3)
#> # AEI: panel · release=v1.0 release-2026-10 · facet=claude_ai · 6 documented breaks · 3 rows
#>    date_start value
#> 29 2026-08-01 41.47
#> 30 2026-09-01 42.84
#> 31 2026-10-01 45.64
```

The message says that Anthropic changed how it samples or locates
conversations in some of these months.
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md)
lists the changes:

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

## Examples

### Use by country

The usage index divides a country’s share of conversations by its share
of the working-age population, among the countries published. Above 1
means more use than its population would suggest.

``` r

index <- aei_panel("claude_ai", geo_level = "country", category_name = "overall",
                   metric_id = "usage_per_capita_index", month = "2026-10",
                   version = "v1.0", release = "2026-10")
head(index[order(-index$value), c("geo_id", "value")], 5)
#> # AEI: panel · release=v1.0 release-2026-10 · facet=claude_ai · 1 documented break · 5 rows
#>    geo_id value
#> 98    SGP  5.85
#> 6     AUS  5.64
#> 65    LUX  5.37
#> 19    CHE  5.29
#> 50    ISL  4.49
```

### Use by occupation

``` r

groups <- aei_panel("claude_ai", geo_id = "GBR", category_name = "soc_occupation",
                    hierarchy_level = 1, metric_id = "pct", month = "2026-10",
                    version = "v1.0", release = "2026-10")
head(groups[order(-groups$value), c("node_name", "value")], 5)
#> # AEI: panel · release=v1.0 release-2026-10 · facet=claude_ai · 1 documented break · 5 rows
#>                                         node_name value
#> 3                       Computer and Mathematical 22.47
#> 8             Educational Instruction and Library 12.99
#> 9  Arts, Design, Entertainment, Sports, and Media 12.36
#> 16                              Sales and Related 10.16
#> 17              Office and Administrative Support  9.21
```

The occupation is that of the task, not of the person asking.

### Two months compared

``` r

change <- aei_compare_months("2026-05", "2026-10", geo_id = "GBR",
                             category_name = "soc_occupation", hierarchy_level = 1,
                             metric_id = "pct", version = "v1.0", release = "2026-10")
head(change[order(-abs(change$delta)), c("node_name", "value_a", "value_b", "delta")], 3)
#> # AEI: compare_months · release=v1.0 release-2026-10 · facet=claude_ai/2026-05 vs 2026-10 · 2 documented breaks · 3 rows
#>                              node_name value_a value_b delta
#> 8  Educational Instruction and Library   14.83   12.99 -1.84
#> 3            Computer and Mathematical   20.66   22.47  1.81
#> 17   Office and Administrative Support    7.54    9.21  1.67
```

### A dated release

``` r

sept <- aei_geography("2025-09-15", country = "GBR")
tasks <- sept[sept$variable == "onet_task_pct", ]
tasks <- tasks[!tasks$cluster_name %in% c("none", "not_classified"), ]
top <- tasks[order(-tasks$value), ][1:3, c("cluster_name", "value")]
top$cluster_name <- substr(top$cluster_name, 1, 70)
top
#> # AEI: geography · release=release_2025_09_15 · facet=claude_ai/country · country=GBR · 3 rows
#>                                                               cluster_name    value
#> 977 write new programs or modify existing programs to meet customer requir 3.353679
#> 559 modify existing software to correct errors, allow it to adapt to new h 2.582529
#> 415 diagnose, troubleshoot, and resolve hardware, software, or other netwo 2.192033
```

### What changed between releases

``` r

aei_comparability(c("2026-03-24", "2026-06-26"))[, c("label", "value_a", "value_b", "status")]
#> # AEI: comparability · release=release_2026_03_24, release_2026_06_26 · facet=claude_ai · 7 rows
#>                      label                                        value_a
#> 1              File layout One row per place, facet, variable and cluster
#> 2         Products sampled                                    Claude chat
#> 3            Sample window                                       one week
#> 4 Minimum-observation rule                                           <NA>
#> 5         Classifier model                                           <NA>
#> 6            O*NET version                                           20.1
#> 7      Task classification               Walks down a tree of O*NET tasks
#>                                                               value_b       status
#> 1                 One row per month, place, category, metric and node      differs
#> 2                                              Claude chat and Cowork      differs
#> 3                                                      calendar month      differs
#> 4 Cell-level aggregation thresholds plus a per-geography sample floor undocumented
#> 5                                                                <NA> undocumented
#> 6                                                                30.2      differs
#> 7        Picks an O*NET detailed work activity, then a task within it      differs
```

### Exposure of jobs

``` r

exposure <- aei_labor_market("job_exposure", vintage = "2026_12")
head(exposure[order(-exposure$observed_exposure), ], 3)
#> # AEI: labor_market · release=labor_market_impacts/2026_12 · facet=job_exposure · 3 rows
#>     occ_code                            title observed_exposure
#> 74   15-1251             Computer Programmers            0.7451
#> 489  43-9021                Data Entry Keyers            0.7406
#> 462  43-4051 Customer Service Representatives            0.7011
```

### How concentrated use is

``` r

feb <- aei_index("2025-02-10")
mar <- aei_index("2025-03-27")
rbind(aei_concentration(feb), aei_concentration(mar))
#> Left out 1 row that is not a category ("none"), 0.5 of the total 100.
#> ℹ Use `rescale = TRUE` for concentration among the rows that remain, or `exclude = NULL`
#>   to keep them.
#> Left out 1 row that is not a category ("none"), 1.8 of the total 100.
#> ℹ Use `rescale = TRUE` for concentration among the rows that remain, or `exclude = NULL`
#>   to keep them.
#>      n      hhi     cr_4 entropy_bits entropy_max_bits entropy_normalised
#> 1 3513 71.90264 12.31997     9.302617         11.77849          0.7897972
#> 2 3364 98.33238 14.60043     8.985787         11.71596          0.7669696
```

## Functions

**Monthly series**

| Function | What it returns |
|:---|:---|
| [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md) | The monthly series for Claude chat and Cowork (`"claude_ai"`), Claude Code or the first-party API, for the places, categories, metrics and months asked for |
| [`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md) | Two months side by side, with any change in measurement between them |
| [`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md) | The months where measurement changed, with dates for shading a chart |
| [`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md) | A panel with dummy variables for those months added |

**Dated releases**

| Function | What it returns |
|:---|:---|
| [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md), [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md) | What Anthropic has published, and the files in a release |
| [`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md) | The main usage table of a release |
| [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md) | Its rows for countries, US states or subregions |
| [`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md) | The O\*NET task statements shipped with the first three releases |
| [`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md) | The tree of request topics shipped with September 2025 |
| [`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md) | Two releases side by side |
| [`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md) | The documented differences between releases, or between months |
| [`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md) | Any file in a release |

**Exposure scores**

| Function | What it returns |
|:---|:---|
| [`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md) | Observed exposure by occupation, and penetration by task, in the March or December 2026 version |
| [`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md) | The match between O\*NET 20.1 and 27.2 tasks behind the December 2026 scores |
| [`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md) | The robot exposure index by occupation, or ratings by task |

**Working with the data**

| Function | What it returns |
|:---|:---|
| [`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md) | An index table joined to your own data, with a warning when keys do not match |
| [`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md) | Herfindahl-Hirschman index, top-n share and entropy |
| [`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md) | Citations as text, BibTeX or `bibentry` |
| [`aei_cache_dir()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_dir.md), [`aei_cache_info()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_info.md), [`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md) | Where files are kept, what is there, and removing them |

Every table is a data frame that also records the release, file and time
it was read, in `attr(x, "aei_query")`.

## Releases

| Release | What it added |
|:---|:---|
| `v1.0` (December 2026 on) | Monthly from April 2024: Claude chat by country and subregion, and Claude Code and the API from April 2026. Every month is classified by Claude Sonnet 4.6 against O\*NET 30.2 |
| `2026-06-26` | April and May 2026, the first monthly data |
| `2026-03-24` | February 2026, “Learning curves” |
| `2026-01-15` | November 2025, “Economic primitives”: purpose, autonomy, success, time taken and more. Subregions outside the US |
| `2025-09-15` | August 2025: countries, US states and the first-party API |
| `2025-03-27` | The 11 days after the launch of Claude 3.7 Sonnet |
| `2025-02-10` | The first release, with the paper by Handa et al. |

The dated releases are not directly comparable with `v1.0`, or in
several ways with each other. Releases published after this version of
the package was built are found from the listing on Hugging Face.

## Limitations

- The data are shares of sampled conversations. They do not measure how
  much Claude is used, or whether use is growing.
- A cell with too few conversations is not published, so a missing row
  is not a zero.
- They cover Claude only, not other AI tools.

[What observed exposure
measures](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.html)
goes through these in detail.

## Related work

- [Handa et al. (2025)](https://arxiv.org/abs/2503.04761), the paper
  that introduced the index, and [Tamkin et
  al. (2024)](https://arxiv.org/abs/2412.13678) on Clio.
- [Felten, Raj and Seamans (2021)](https://doi.org/10.1002/smj.3286),
  who measure occupations’ exposure from what AI can do.
- [Acemoglu and Restrepo (2018)](https://doi.org/10.1257/aer.20160696),
  a model of automation built on tasks.
- Anthropic’s own replication notebooks, in Python, inside the February,
  March and September 2025 releases.

## Related packages

| Package | What it covers |
|:---|:---|
| [`ons`](https://github.com/charlescoverdale/ons) | UK official statistics, including employment, unemployment and pay |
| [`fred`](https://github.com/charlescoverdale/fred) | US and other series from the Federal Reserve Bank of St. Louis |
| [`readoecd`](https://github.com/charlescoverdale/readoecd) | OECD statistics, including productivity, unemployment and education |
| [`inequality`](https://github.com/charlescoverdale/inequality) | Measures of inequality and poverty |
| [`evaluatellm`](https://github.com/charlescoverdale/evaluatellm) | Statistical inference for evaluations of language models |

## Citation

Cite the release you used, which
[`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
writes out:

``` r
cat(aei_cite("v1.0 release-2026-10", format = "bibtex", method = FALSE))
@misc{aei-release-2026-10-v1.0,
  author = {{Anthropic}},
  title = {Anthropic Economic Index data (release-2026-10, v1.0)},
  year = {2026},
  note = {CC BY 4.0.},
  url = {https://www.anthropic.com/economic-index}
}
```

`citation("aieconindex")` gives the citation for the package.

## Issues

Please report problems or request features at
<https://github.com/charlescoverdale/aieconindex/issues>. If Anthropic
changes a file and a function stops working, the output of
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
for that release helps.

## Licence and attribution

The package is released under the [MIT
licence](https://charlescoverdale.github.io/aieconindex/LICENSE.md).

The data are published by Anthropic under [CC BY
4.0](https://creativecommons.org/licenses/by/4.0/), which requires
attribution. Task and occupation names come from the O*NET Database of
the U.S. Department of Labor, Employment and Training Administration
(USDOL/ETA), used under the CC BY 4.0 licence. O*NET® is a trademark of
USDOL/ETA. Anthropic has modified some of this information, and
USDOL/ETA has not approved, endorsed or tested the modifications.

This package is not affiliated with or endorsed by Anthropic.
