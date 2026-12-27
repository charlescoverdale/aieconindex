# Fetch the AEI labor market impacts tables

Alongside the dated releases, the Anthropic Economic Index publishes a
standalone `labor_market_impacts` directory on Hugging Face with two
tables from Anthropic's labor market research: occupation-level job
exposure and task-level penetration. This function fetches either table.
The directory keeps Anthropic's US spelling.

## Usage

``` r
aei_labor_market(
  table = c("job_exposure", "task_penetration"),
  vintage = "latest",
  use_cache = TRUE
)
```

## Arguments

- table:

  Character. Either `"job_exposure"` (the default) or
  `"task_penetration"`.

- vintage:

  Character. `"latest"` (the default) or a vintage such as `"2026_12"`
  or `"2026_03"` (`"2026-12"` is also accepted).

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
containing the requested table.

## Details

The tables are:

- `"job_exposure"`: occupation-level observed exposure of jobs to AI
  usage, keyed on SOC occupation codes (`occ_code`).

- `"task_penetration"`: task-level penetration of AI usage, keyed on
  O\*NET 27.2 task text.

The directory is split into vintages, one subdirectory per update:

- `"2026_03"`: the scores used in the March 2026 labor market impacts
  report, which merged usage classified against O\*NET 20.1 onto O\*NET
  27.2 by exact task text. Versions 0.2.2 and earlier of this package
  read these scores.

- `"2026_12"`: the same usage data (August and November 2025) re-merged
  with an improved O\*NET 20.1 to 27.2 crosswalk, which
  [`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md)
  returns. Used by the December 2026 report. Anthropic reports that the
  scores are highly correlated with the 2026_03 vintage and that
  employment-weighted average exposure is somewhat higher.

`vintage = "latest"` (the default) resolves to the newest vintage on
Hugging Face, falling back to the newest known at package build time
when offline. Pass a vintage explicitly to reproduce a specific report.
The vintage read is stored in `attr(x, "aei_query")$release`. See
<https://www.anthropic.com/research/labor-market-impacts> for the
accompanying research.

## See also

Other core data:
[`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md),
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md),
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md),
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
try({
  exposure <- aei_labor_market("job_exposure", vintage = "2026_12")
  head(exposure)
  # The scores behind the March 2026 report
  march <- aei_labor_market("job_exposure", vintage = "2026_03")
})
options(op)
# }
```
