# Fetch the main usage table for an Anthropic Economic Index release

Convenience wrapper that locates the canonical usage CSV for a release
and returns it as a tidy data frame. The shape and exact filename of the
canonical table varies across releases (the AEI refactored its directory
layout in late 2025); this function papers over that variation by
matching against well-known filename patterns.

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
  or `"1p_api"` (first-party API traffic). Not all releases include
  both.

- variant:

  Character. Either `"raw"` (counts and percentages straight from
  Anthropic's pipeline) or `"enriched"` (joined to O\*NET / SOC
  metadata, with derived per-capita and tier metrics). Older releases
  may only ship one variant. Ignored for releases from 2026-06-26
  onwards, which ship a single file per source.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present. If
  `FALSE`, force a fresh download.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
containing the usage table.

## Details

File discovery matches well-known filename patterns against the
recursive file listing for a release: releases up to 2026-03-24 use
`aei_<variant>_<source>.*\.csv$`, and releases from 2026-06-26 onwards
use `aei_<source>_<date>.csv` (the raw/enriched variant was dropped from
filenames with the monthly schema). When more than one match exists
(because a release may ship multiple date windows or revisions), the
matches are sorted lexicographically descending and the first is used.
Because the AEI uses ISO dates in filenames, lexicographic sort
approximates "most recent date window" but is not guaranteed to be
correct if Anthropic changes its filename convention. Use
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
to inspect available files for a release if the heuristic surprises you,
then use
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
to fetch a specific path.

Schema differs across releases:

- Releases up to and including 2025-03-27 ship wide-format tables (one
  row per occupation/task, columns for shares).

- Releases from 2025-09-15 to 2026-03-24 ship long-format tables (one
  row per geography-facet-variable combination, with a single `value`
  column).

- Releases from 2026-06-26 onwards ship calendar-month aggregates (one
  row per date window, geography, category, and metric, with
  `geo_level`, `category_name`, `hierarchy_level`, `metric_id`,
  `node_name`, and `value` columns). These releases ship a single file
  per source, so the `variant` argument is ignored. A release can
  contain more than one calendar month; filter on `date_start` if you
  need a single window.

See `data_documentation.md` in each release directory for the
authoritative schema.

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
aei_index("2025-09-15", variant = "enriched")
options(op)
# }
```
