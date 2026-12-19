# Compare two Anthropic Economic Index releases

Side-by-side diff of the same metric across two releases. Useful for
tracking how the share of conversations classified to a given O\*NET
task or country has shifted between two points in time.

## Usage

``` r
aei_compare(
  release_a,
  release_b,
  source = c("claude_ai", "1p_api"),
  variant = c("raw", "enriched"),
  by = NULL,
  value_col = "value",
  use_cache = TRUE
)
```

## Arguments

- release_a, release_b:

  Release identifiers. See
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md).
  `release_a` is treated as the baseline.

- source:

  Character. Either `"claude_ai"` or `"1p_api"`.

- variant:

  Character. Either `"raw"` or `"enriched"`. Ignored for monthly-schema
  releases (2026-06-26 onwards).

- by:

  Character vector of join keys, or `NULL` (the default) to choose them
  automatically from the schema both releases share.

- value_col:

  Character. Name of the numeric column to compare. Default `"value"`.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with the join keys plus `value_a`, `value_b`, `delta` (=
`value_b - value_a`), and `pct_change`. Any comparability flags are
stored in `attr(x, "aei_query")$comparability`.

## Details

The function fetches both releases via
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
inner-joins them on the columns in `by`, and returns one row per shared
key with both values plus the absolute and percentage change. When `by`
is `NULL` (the default) the join keys are chosen from the columns the
two tables share:
`c("geo_id", "geography", "facet", "level", "variable", "cluster_name")`
for the long-format schema (2025-09-15 to 2026-03-24), or
`c("geo_id", "geo_level", "category_name", "hierarchy_level", "metric_id", "node_name")`
for the monthly schema (2026-06-26 onwards). Those columns identify one
row in each table, so each key matches at most one row on each side.
Long-format tables without the geography and level columns fall back to
`c("cluster_name", "facet", "variable")`.

Monthly-schema releases can contain more than one calendar month. Before
joining, each side is filtered to its most recent `date_start` window so
that keys stay unique; a message reports the window used.

Releases that ship in different schemas cannot be compared directly. Use
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
and a hand-written join in that case.

Releases that share a schema can still differ in what was sampled and
how: for example, Max-plan conversations are in the `claude_ai` data by
the 2026-03-24 release but not in 2025-09-15, and the classifier model
changed between 2025-09-15 and 2026-01-15, so a comparison across those
releases mixes changes in usage with changes in measurement. When the
two releases differ in a documented comparability field, `aei_compare()`
prints a message of class `aei_comparability_message` listing the
differences, and stores them in `attr(x, "aei_query")$comparability`.
See
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
for the fields checked; silence the message with
[`suppressMessages()`](https://rdrr.io/r/base/message.html).

Pct-change is calculated as `(value_b - value_a) / value_a * 100` and is
`NA` where `value_a` is zero.

## References

Handa, K. et al. (2025). Which Economic Tasks are Performed with AI?
Evidence from Millions of Claude Conversations. arXiv:2503.04761.
<https://arxiv.org/abs/2503.04761>

## See also

Other analysis:
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md),
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md),
[`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md),
[`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md),
[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
# Prints a message: the plans sampled and the classifier differ
diff <- aei_compare("2025-09-15", "2026-03-24")
head(diff[order(-abs(diff$delta)), ])
options(op)
# }
```
