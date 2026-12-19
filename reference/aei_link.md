# Join an Anthropic Economic Index table to your own data

Generic merge helper that preserves the
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
class and provenance metadata. Use it to splice the AEI to any external
data frame on a shared key column, for example joining country-level AEI
shares to working-age employment counts from a national labour-force
survey, or joining O\*NET task identifiers to a user-supplied
occupational crosswalk (SOC to ANZSCO, SOC to ISCO, SOC to SOC2020 UK,
etc.).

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
  named vector (e.g. `c(cluster_name = "onet_id")`) to join columns with
  different names.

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
with the joined columns. Provenance metadata from `x` is preserved.

## Details

The function is a thin wrapper over
[`base::merge()`](https://rdrr.io/r/base/merge.html) with two
differences. First, it preserves the `aei_tbl` class and the `aei_query`
provenance attribute on the returned object so that downstream code can
still see where the AEI side of the join came from. Second, it warns
when a join produces zero rows, which is usually a sign of a key
mismatch (typed differently, different code system, or different case).

For occupational crosswalks: the long-format AEI schema (from 2025-09-15
onwards) carries the O\*NET task identifier in the `cluster_name` column
when `facet == "onet_task"`, and SOC major group codes appear in
`cluster_name` when `facet == "onet_task"` and `variable == "soc_pct"`.
See `data_documentation.md` in each release on Hugging Face for the
authoritative schema.

For country joins: country codes are ISO-3 in the enriched data
(`"GBR"`, `"AUS"`, `"USA"`). If your external data uses ISO-2 codes, map
them first with a small lookup table or with the countrycode package on
CRAN.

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
# Join AEI country shares to a small external table of GDP per capita
country <- aei_geography("2025-09-15")
overlay <- data.frame(
  geo_id = c("GBR", "AUS", "USA"),
  gdp_pc = c(48000, 65000, 80000)
)
joined <- aei_link(country, overlay, by = "geo_id")
head(joined)
options(op)
# }
```
