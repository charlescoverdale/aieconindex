# Fetch the O\*NET task statements bundled with a release

Returns the table of O\*NET task statements that the Anthropic Economic
Index uses as its task taxonomy.

## Usage

``` r
aei_tasks(release = "2025-03-27", use_cache = TRUE)
```

## Arguments

- release:

  A release identifier. See
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md).

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
containing the task statements.

## Details

The O\*NET task statements file (`onet_task_statements.csv`) is shipped
alongside the 2025-03-27 release; later releases reference O\*NET
through the enriched index file rather than redistributing the
statements separately. The default `release` argument is set to
`"2025-03-27"` for that reason. For later releases, the same task
identifiers can be joined back from
`aei_index(release, variant = "enriched")` where the `cluster_name`
column carries the O\*NET task identifier when `facet == "onet_task"`.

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
aei_tasks("2025-03-27")
options(op)
# }
```
