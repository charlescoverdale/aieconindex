# Join an Anthropic Economic Index table to your own data

Adds the columns of another table to an
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md),
matching on one or more shared columns: for example countries to
employment counts from a labour force survey, or occupations to a
crosswalk between classifications. The result keeps the record of where
the index data came from.

## Usage

``` r
aei_link(
  x,
  y,
  by,
  type = c("left", "inner", "full"),
  suffixes = c(".aei", ".y")
)
```

## Arguments

- x:

  An
  [aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
  returned by any data-fetching function.

- y:

  A `data.frame` (or `aei_tbl`) to join.

- by:

  Character vector of column names present in both `x` and `y`. Pass a
  named vector (e.g. `c(node_external_id = "soc")`) to join columns with
  different names, the one in `x` first.

- type:

  One of `"left"` (the default; keep all rows of `x`), `"inner"` (keep
  only matched rows), or `"full"` (keep all rows of both, fill with
  `NA`).

- suffixes:

  Character vector of length two giving suffixes to append to
  overlapping column names.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with the joined columns: the key columns first, then the rest of `x` and
the rest of `y`.

## Details

A thin wrapper over [`base::merge()`](https://rdrr.io/r/base/merge.html)
with four differences:

- the `aei_tbl` class and its `aei_query` attribute are kept;

- rows stay in the order of `x`;

- missing keys never match, where
  [`merge()`](https://rdrr.io/r/base/merge.html) pairs a missing key
  with every other missing key;

- it warns when no key in `x` is found in `y`, and when `y` repeats a
  key, which repeats rows of `x` and so double counts them in a sum.

**Countries.** Codes have three letters (`"GBR"`) in
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
in the 2026-06-26 release and in
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
for 2025-09-15, and two (`"GB"`) in the raw tables of 2025-09-15,
2026-01-15 and 2026-03-24. The countrycode package converts between
them.

**Occupations.** In
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
rows with `category_name == "soc_occupation"` have O\*NET-SOC codes such
as `"15-1252.00"` in `node_external_id` at `hierarchy_level` 0, and SOC
major groups such as `"15"` at level 1.
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
has SOC codes such as `"15-1252"` in `occ_code`. To go from the first to
the second take the first seven characters, and add up the shares of the
O\*NET occupations that then share a code. The dated releases up to
2026-03-24 give no occupation codes. The enriched table of 2025-09-15
has shares by major group, by title, where `facet == "soc_occupation"`,
and
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)
links the text of a task to its occupations.

**Tasks.** In
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
join on `node_external_id` and not on `node_name`: a few O\*NET tasks
share the same text.

## See also

Other analysis:
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md),
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md),
[`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md),
[`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md),
[`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
# Occupation codes for the exposure scores, and the robot index
try({
  exposure <- aei_labor_market("job_exposure", vintage = "2026_12")
  robots <- aei_robot_exposure("occupations")
  robots$occ_code <- substr(robots$onetsoc_code, 1, 7)
  # Several O*NET occupations can share a SOC code, so average them first
  robots <- aggregate(robot_exposure_index ~ occ_code, robots, mean)
  joined <- aei_link(exposure, robots, by = "occ_code")
  head(joined, 3)
})
options(op)
# }
```
