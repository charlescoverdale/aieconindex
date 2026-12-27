# Fetch the O\*NET task statements bundled with a release

Returns the O\*NET task statements that the first three releases ship:
one row per occupation and task, with occupation codes, titles and the
full task text.

## Usage

``` r
aei_tasks(release = "2025-03-27", use_cache = TRUE)
```

## Arguments

- release:

  A release identifier: `"2025-02-10"`, `"2025-03-27"` (the default) or
  `"2025-09-15"`.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
containing the task statements.

## Details

`onet_task_statements.csv` is in the 2025-02-10, 2025-03-27 and
2025-09-15 releases. It holds the same 19,530 occupation-task pairs in
all three, those of O\*NET 20.1, and 2025-09-15 adds a `soc_major_group`
column. The 2026-01-15 and 2026-03-24 releases use the same tasks
without shipping them. Releases from 2026-06-26, and the monthly series,
use O\*NET 30.2, whose tasks differ and are not in this file: see
`node_external_id` in
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).

To link the usage tables up to 2026-03-24 to occupations, match on the
task text in lower case: usage tables hold `tolower(Task)` in
`cluster_name` (where `facet == "onet_task"`) or, in the first two
releases, `task_name`. Several occupations can share a task, so one
usage row can match several statements.

## References

U.S. Department of Labor, Employment and Training Administration. O\*NET
Database. <https://www.onetonline.org/>

Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
Evidence from Millions of Claude Conversations. arXiv:2503.04761.
<https://arxiv.org/abs/2503.04761>

## See also

Other core data:
[`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md),
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md),
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md),
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
try({
  statements <- aei_tasks()
  usage <- aei_index("2025-03-27")
  # Occupations whose O*NET tasks include the most common one
  top <- usage$task_name[which.max(usage$pct)]
  statements[tolower(statements$Task) == top, c("O*NET-SOC Code", "Title")]
})
options(op)
# }
```
