# Compare two dated releases

Matches the same figure in two dated releases and returns both values
and the change. To compare months of the monthly series, use
[`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md).

## Usage

``` r
aei_compare(
  release_a,
  release_b,
  source = c("claude_ai", "1p_api"),
  variant = c("raw", "enriched"),
  by = NULL,
  value_col = NULL,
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

  Character. `"raw"` (the default). The enriched table exists for one
  release only, so there is nothing to compare it with.

- by:

  Character vector of columns to match on, or `NULL` (the default) to
  use the ones above. Together they must identify a row in each release.

- value_col:

  Character. Name of the number column to compare. `NULL` (the default)
  means `"value"`, or `"pct"` for the first two releases.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with the matching columns plus `value_a`, `value_b`, `delta`
(`value_b - value_a`), and `pct_change`, sorted by the matching columns.

## Details

The function reads both releases with
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
and keeps the rows found in both. When `by` is `NULL` (the default) it
matches on every column that identifies a row:

- 2025-02-10 and 2025-03-27: `task_name`.

- 2025-09-15 to 2026-03-24: `geo_id`, `geography`, `facet`, `level`,
  `variable` and `cluster_name`.

Releases with different layouts cannot be compared, and 2026-06-26 is
the only one of its kind among the dated releases.

**Pick a variable before ranking changes.** From 2025-09-15 the tables
hold counts and percentages in one `value` column, so the largest
`delta` is nearly always a count. Filter on `variable` first, as in the
example.

**Rows in one release only are left out**, including tasks and places
that passed Anthropic's minimum size in one release and not the other.
Request clusters were built again between 2025-09-15 and 2026-01-15, so
hardly any `facet == "request"` rows match across those two; from
2026-01-15 to 2026-03-24 a little over half of the most detailed ones
do.

**US states.** The 2025-09-15 release calls California `"CA"` and later
ones `"US-CA"`. They are matched, and the result uses the later form.

**Differences in method.** Releases that share a layout can still differ
in what was sampled and how. Max-plan conversations, for example, are in
the 2026-03-24 release and not in 2025-09-15, and the classifier changed
between 2025-09-15 and 2026-01-15, so a comparison across them mixes
changes in use with changes in measurement. The documented differences
are listed in a message of class `aei_comparability_message` and stored
in `attr(x, "aei_query")$comparability`. See
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
for the fields checked; silence the message with
[`suppressMessages()`](https://rdrr.io/r/base/message.html).

`pct_change` is `(value_b - value_a) / value_a * 100`, and `NA` where
`value_a` is zero.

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
# Which tasks gained most after the launch of Claude 3.7 Sonnet?
try({
  d <- aei_compare("2025-02-10", "2025-03-27")
  d <- d[d$task_name != "none", ]
  head(d[order(-d$delta), c("task_name", "value_a", "value_b")], 3)
})
options(op)
# }
if (FALSE) { # interactive()
# Task shares worldwide, August 2025 and February 2026 (downloads 117 MB)
d <- aei_compare("2025-09-15", "2026-03-24")
world <- d[d$geo_id == "GLOBAL" & d$variable == "onet_task_pct", ]
head(world[order(-abs(world$delta)), c("cluster_name", "value_a", "value_b")])
}
```
