# Fetch the AEI robot exposure tables

Fetches the data released with Anthropic's "What work can robots do?"
research (Legate-Yang and Massenkoff, 2026): robot exposure ratings for
physical O\*NET tasks and an occupation-level robot exposure index.

## Usage

``` r
aei_robot_exposure(table = c("occupations", "tasks"), use_cache = TRUE)
```

## Arguments

- table:

  Character. Either `"occupations"` (the default) or `"tasks"`.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
containing the requested table. Codes and task ids are character.

## Details

The tables are:

- `"occupations"`: one row per O\*NET 29.3 occupation with task
  statements (923 rows), with `robot_exposure_index` on a 0 to 3 scale:
  the average of the occupation's task scores (tier `E1` = 1, `E2` = 2,
  `E3` = 3, otherwise 0), weighted by each task's share of working time.

- `"tasks"`: one row per task of each occupation (18,796 rows, about 100
  MB), with `time_share`, whether the task is `physical`, its
  `exposure_tier` (`E0` to `E3`; `NA` for tasks that are not physical),
  Claude's `reasoning`, and the rated `instances` and cited `sources` as
  JSON text (parse with
  [`jsonlite::fromJSON()`](https://rdrr.io/pkg/jsonlite/man/fromJSON.html)).

Exposure tiers describe the environment in which a robot could do the
task: `E1` a purpose-built robotic work environment, `E2` a structured
human work facility, `E3` an unstructured environment, and `E0` none.
Claude Opus 5 with web search rated the tasks classified as physical.

The tables join to each other on `onetsoc_code` (O\*NET-SOC 2019, such
as `"53-3054.00"`); its first seven characters are the SOC code used as
`occ_code` by
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md).
The directory is not versioned, so Anthropic may update it in place; use
`use_cache = FALSE` to force a fresh download. See
<https://www.anthropic.com/research/what-work-can-robots-do>.

## See also

Other core data:
[`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md),
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md),
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
try({
  robots <- aei_robot_exposure("occupations")
  head(robots[order(-robots$robot_exposure_index), ])
})
options(op)
# }
```
