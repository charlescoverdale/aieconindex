# Filter a dated release to country or subregion rows

Reads the usage table of a dated release, from 2025-09-15 on, and keeps
the countries, US states or subregions, for all countries or the ones
named. For the monthly series published since December 2026, use the
`geo_id` and `geo_level` arguments of
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).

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
  Defaults to `"latest"`, the newest dated release.

- source:

  Character. Only `"claude_ai"` has geographic data; `"1p_api"` gives an
  error that says so.

- geography:

  Character. One of `"country"`, `"state_us"` (US states) or
  `"subregion"` (the subregions of every country, from 2026-01-15).

- country:

  Optional ISO 3166-1 country codes, two or three letters, in either
  case (`"GBR"` or `"gb"`). With `geography = "subregion"`, the
  subregions of those countries are returned. `NULL` (the default)
  returns every row at the requested level.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
containing the geographic rows of the usage table. See
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
for the columns.

## Details

**What each release holds.** The 2025-09-15 release has countries and US
states, and is read from its enriched table, which adds the per-capita
index and usage tiers. The 2026-01-15 and 2026-03-24 releases have
countries and the subregions of every country, as counts and percentages
only. The 2026-06-26 release has countries and subregions with the
metrics of the monthly series, for April and May 2026.

**Codes.** `geo_id` is returned as Anthropic published it:

- 2025-09-15: three-letter country codes (`"GBR"`) and two-letter state
  codes (`"CA"`).

- 2026-01-15 and 2026-03-24: two-letter country codes (`"GB"`) and ISO
  3166-2 subregion codes (`"US-CA"`, `"GB-ENG"`).

- 2026-06-26: three-letter country codes and ISO 3166-2 subregion codes.

The `country` argument takes either form of country code and works in
every release.

In releases up to 2026-03-24, conversations whose place could not be
told, or was withheld, are counted under a `geo_id` of
`"not_classified"`, or one such as `"ZA-not_classified"` within a
country. They are returned with the rest: leave them out before ranking
places.

The first-party API has no country data in any release.

Rows from different releases are not a consistent panel: the plans,
products, sample window and suppression rule behind them have changed.
Run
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
if (FALSE) { # interactive()
# Downloads 26 MB
uk <- aei_geography("2025-09-15", country = "GBR")
uk[uk$variable == "usage_per_capita_index", c("geo_id", "value")]

# The four nations of the UK, February 2026 (downloads 99 MB)
nations <- aei_geography("2026-03-24", geography = "subregion",
                         country = "GBR")
nations[nations$variable == "usage_pct", c("geo_id", "value")]
}
```
