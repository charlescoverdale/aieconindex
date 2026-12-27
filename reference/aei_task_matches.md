# Fetch the O\*NET task crosswalk behind the labor market tables

Returns `task_matches`, the crosswalk Anthropic built to link Claude
usage classified against O\*NET 20.1 tasks to O\*NET 27.2 tasks for the
2026_12 vintage of the labor market impacts tables (see
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)).

## Usage

``` r
aei_task_matches(vintage = "latest", use_cache = TRUE)
```

## Arguments

- vintage:

  Character. `"latest"` (the default) or a vintage from `"2026_12"` on.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with columns `onetsoc_code_20_1`, `task_id_20_1`, `task_20_1`,
`task_27_2`, `onetsoc_code_27_2`, and `match`.

## Details

Each row is an O\*NET 20.1 occupation-task pair, linked to at most one
O\*NET 27.2 task text. Because occupations share task texts in both
editions, occupation-task pairs can map many-to-many. The `match` column
records how each pair was linked, using the first rule that applies:

- `"exact"`: the same task text, regardless of occupation.

- `"punctuation"`: the same text once punctuation is removed, within
  occupations linked by the O\*NET-SOC 2010 to 2019 crosswalk (as are
  the next two rules).

- `"task_id"`: the same O\*NET task id.

- `"embedding"`: the closest task in a text embedding space, above a
  similarity threshold.

- `"unmatched"`: no link; `task_27_2` and `onetsoc_code_27_2` are `NA`.

`onetsoc_code_27_2` lists every O\*NET-SOC 2019 occupation with the
matched text, separated by semicolons. Codes and task ids are kept as
character. The crosswalk was first published in the 2026_12 vintage.

## See also

Other core data:
[`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md),
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md),
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
try({
  matches <- aei_task_matches()
  table(matches$match)
})
options(op)
# }
```
