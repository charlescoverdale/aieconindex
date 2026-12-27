# Fetch the main usage table of a dated release

Finds the main usage table of a dated release and returns it as a data
frame. The table's layout changed twice between February 2025 and June
2026, and the columns are returned as Anthropic published them: this
function finds the right file, it does not put releases into one layout.
For the monthly series published since December 2026 use
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).

## Usage

``` r
aei_index(
  release = "latest",
  source = c("claude_ai", "1p_api"),
  variant = c("raw", "enriched"),
  use_cache = TRUE
)
```

## Arguments

- release:

  A release identifier. See
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  for the list of valid forms.

- source:

  Character. Either `"claude_ai"` (Claude.ai consumer product traffic)
  or `"1p_api"` (first-party API traffic, from 2025-09-15).

- variant:

  Character. Either `"raw"` (counts and percentages straight from
  Anthropic's pipeline) or `"enriched"` (2025-09-15, `"claude_ai"`
  only). Ignored for releases that ship one table per source.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present. If
  `FALSE`, force a fresh download.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
containing the usage table.

## Details

**2025-02-10 and 2025-03-27.** One row per O\*NET task, with its share
of Claude.ai conversations: columns `task_name` (the task text in lower
case, or `"none"`) and `pct`. The files are `onet_task_mappings.csv` and
`task_pct_v2.csv`. `variant` is ignored, and there are no API data.
These releases hold other tables too, such as the split between
automation and augmentation: list them with
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
and read them with
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md).

**2025-09-15, 2026-01-15 and 2026-03-24.** One row per geography,
`facet`, hierarchy `level`, `variable` and `cluster_name`, with a single
`value` column that holds counts as well as percentages, so filter on
`variable` first. Countries have two-letter codes (`"GB"`). The
`"enriched"` variant exists for `"claude_ai"` in 2025-09-15 only: it has
three-letter country codes and adds the per-capita index, usage tiers
and occupation shares.

**2026-06-26.** One row per month, geography, category, metric and node
(`date_start`, `geo_id`, `geo_level`, `category_name`,
`hierarchy_level`, `metric_id`, `node_name`, `node_external_id`,
`value`), for April and May 2026. Countries have three-letter codes.
`variant` is ignored.

In the first two layouts some conversations are counted under
`"not_classified"` (filtered for privacy, or not classified) or `"none"`
(no task or pattern applies). They are not tasks: leave them out before
ranking or adding up tasks.

Each release's `data_documentation.md` has the full schema; read it with
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md).

## References

Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
Evidence from Millions of Claude Conversations. arXiv:2503.04761.
<https://arxiv.org/abs/2503.04761>

## See also

Other core data:
[`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md),
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md),
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md),
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
try({
  tasks <- aei_index("2025-03-27")
  head(tasks[order(-tasks$pct), ], 3)
})
options(op)
# }
if (FALSE) { # interactive()
# Larger files: 8 to 220 MB
sept <- aei_index("2025-09-15", variant = "enriched")
june <- aei_index("2026-06-26", source = "1p_api")
}
```
