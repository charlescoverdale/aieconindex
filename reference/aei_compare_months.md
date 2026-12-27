# Compare two months of the versioned monthly panel

Month-on-month difference of every metric in one source of a versioned
release, with the documented changes in measurement between the two
months flagged. Because each versioned release carries the full history,
this is the natural comparison for the monthly panel;
[`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md)
compares the dated releases.

## Usage

``` r
aei_compare_months(
  month_a,
  month_b,
  source = c("claude_ai", "claude_code", "1p_api"),
  geo_id = NULL,
  geo_level = NULL,
  category_name = NULL,
  hierarchy_level = NULL,
  metric_id = NULL,
  version = "latest",
  release = "latest",
  format = c("auto", "parquet", "csv"),
  use_cache = TRUE
)
```

## Arguments

- month_a, month_b:

  The baseline and comparison months, as `"YYYY-MM"`, `"YYYY-MM-DD"`, or
  a `Date`.

- source:

  Character. One of `"claude_ai"` (the default), `"claude_code"`, or
  `"1p_api"`.

- geo_id, geo_level:

  Optional character vectors of geography ids (`"GLOBAL"`, ISO 3166-1
  alpha-3 such as `"GBR"`, or ISO 3166-2 such as `"US-CA"`) and levels
  (`"global"`, `"country"`, `"subregion"`) to keep.

- category_name:

  Optional character vector of categories to keep: `"overall"` (all
  conversations together), `"onet"` (O\*NET tasks and work activities),
  `"request"` (request topics) or `"soc_occupation"`.

- hierarchy_level:

  Optional integer vector of hierarchy levels to keep, from 0, the most
  detailed: 0 to 3 for `"onet"`, 0 to 2 for `"request"`, 0 and 1 for
  `"soc_occupation"`.

- metric_id:

  Optional character vector of metrics to keep, for example
  `"usage_pct"` or `"use_case_work_pct"`.

- version:

  A version such as `"v1.0"`, or `"latest"` (the default).

- release:

  A release within the version, as `"2026-10"` or `"release-2026-10"`,
  or `"latest"` (the default).

- format:

  One of `"auto"` (the default), `"parquet"` (requires the 'arrow'
  package and the newest release), or `"csv"`.

- use_cache:

  Logical. If `TRUE` (the default), use verified files already in the
  local cache.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with the key columns plus `node_name`, `value_a`, `value_b`, `delta`,
and `pct_change`.

## Details

Rows are matched on the release's primary key without the month:
`geo_level`, `geo_id`, `category_name`, `hierarchy_level`,
`node_external_id`, and `metric_id`. Cells published in only one of the
two months are dropped. Filters are applied while reading, as in
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).

Lasting breaks and partial months are flagged when they fall after
`month_a` and on or before `month_b`; caveats and partial months are
also flagged when they fall on either month. Re-issued months are not
flagged: every month of a version is on the same footing. Flags are
reported in a message of class `aei_comparability_message` and stored in
`attr(x, "aei_query")$breaks`.

`pct_change` is `(value_b - value_a) / value_a * 100` and is `NA` where
`value_a` is zero.

## See also

Other analysis:
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md),
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md),
[`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md),
[`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md),
[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)

## Examples

``` r
if (FALSE) { # interactive()
# Work share of conversations by country, May vs October 2026. Prints
# a message: the sampling of chat and Cowork changed in between.
d <- aei_compare_months("2026-05", "2026-10", source = "claude_ai",
                        geo_level = "country", category_name = "overall",
                        metric_id = "use_case_work_pct")
head(d[order(-abs(d$delta)), ])
}
```
