# Filter the usage table to country or subregion rows

From the 2025-09-15 release onward the Anthropic Economic Index ships
geographic breakdowns as rows of its main usage table. This function
fetches that table via
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
and filters it to the requested geographic level, optionally to a single
country.

## Usage

``` r
aei_geography(
  release = "latest",
  source = c("claude_ai", "1p_api"),
  geography = c("country", "state_us", "subregion"),
  country = NULL,
  use_cache = TRUE
)
```

## Arguments

- release:

  A release identifier. See
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md).
  Defaults to `"latest"`.

- source:

  Character. Either `"claude_ai"` or `"1p_api"`. The 1P API data ships
  only `"global"` rows, so country filtering will typically return
  nothing for that source.

- geography:

  Character. One of `"country"`, `"state_us"`, or `"subregion"`.

- country:

  Optional ISO 3166-1 alpha-3 country code (for example `"GBR"`,
  `"AUS"`, `"USA"`). If `NULL` (the default), all rows at the requested
  level are returned.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
containing the geographic rows of the usage table.

## Details

Two geographic schemas exist:

- Releases from 2025-09-15 to 2026-03-24 (long format) carry a
  `geography` column with values `"country"`, `"state_us"`, and
  `"global"`, plus a `geo_id` column holding ISO-3 country codes or US
  state codes.

- Releases from 2026-06-26 onwards (monthly format) carry a `geo_level`
  column with values `"country"`, `"subregion"`, and `"global"`, plus a
  `geo_id` column holding ISO 3166-1 alpha-3 country codes or ISO 3166-2
  subregion codes (US states appear as `"US-CA"`, `"US-NY"`, and so on).

The `geography` argument is mapped onto whichever schema the release
uses: `"country"` selects country rows in both; `"state_us"` selects
`state_us` rows in the long schema and US subregion rows (`geo_id`
starting `"US-"`) in the monthly schema; `"subregion"` selects all
subregion rows and is only available from 2026-06-26 onwards.

Releases before 2025-09-15 do not contain geographic data; calling
`aei_geography()` on them returns an informative error.

Country rows from different releases are not a consistent panel: the
plans, products, sample window and suppression rule behind them have
changed between releases. Run
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
on the releases before stacking them.

## References

Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
Evidence from Millions of Claude Conversations. arXiv:2503.04761.
<https://arxiv.org/abs/2503.04761>

## See also

Other core data:
[`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md),
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md),
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
uk <- aei_geography("2025-09-15", country = "GBR")
head(uk)
options(op)
# }
```
