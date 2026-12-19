# Usage concentration metrics for an Anthropic Economic Index slice

Computes Herfindahl-Hirschman Index (HHI), top-N concentration ratios
(CR4 by default), and Shannon entropy on a vector of usage shares.
Useful for asking "how concentrated is Claude usage across tasks /
occupations / countries?" against the same data the AEI reports for
percentage shares.

## Usage

``` r
aei_concentration(
  x,
  share_col = NULL,
  group_cols = NULL,
  top_n = 4L,
  rescale = FALSE
)
```

## Arguments

- x:

  A `data.frame` (or
  [aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md))
  with a column of shares.

- share_col:

  Character. Name of the share column. Defaults to `"value"` (the
  long-format AEI column name) if present, otherwise `"pct"`.

- group_cols:

  Optional character vector of grouping columns. If supplied, returns
  one row of metrics per group.

- top_n:

  Integer. The N for the CR_n top-share metric. Default 4.

- rescale:

  Logical. If `TRUE`, normalise the (positive) shares to percentages
  summing to 100 before computing HHI and CR_n, so the metrics measure
  concentration within the rows supplied. Default `FALSE` (use shares as
  supplied).

## Value

A `data.frame` with columns `n` (number of non-zero shares), `hhi`,
`cr_n` (named after `top_n`, e.g. `cr_4`), `entropy_bits`,
`entropy_max_bits` (= `log2(n)`), and `entropy_normalised`
(`entropy_bits / entropy_max_bits`, on the unit interval). When
`group_cols` is supplied, the grouping columns are prepended.

## Details

Three measures are produced for each call:

- **HHI** = sum of squared shares. Shares are used as supplied:
  percentages (0 to 100) give an HHI on the 0 to 10,000 scale,
  proportions (0 to 1) give an HHI on the 0 to 1 scale.

- **CR_n** = sum of the top-n shares. Defaults to CR4. Same units as the
  input.

- **Entropy** = Shannon entropy in bits, computed on the normalised
  proportions (so it is invariant to the input scale). Maximum entropy
  at uniform distribution is `log2(n)` where `n` is the number of
  non-zero shares.

When `x` is a filtered subset whose shares no longer total 100 (or 1),
the raw HHI and CR_n understate within-subset concentration. Set
`rescale = TRUE` to normalise shares to percentages summing to 100
before computing HHI and CR_n; entropy is unaffected.

Rows with `NA`, zero, or negative shares are dropped before computation.
If a `group_cols` argument is supplied, the metrics are computed within
each group.

## References

Hirschman, A. O. (1964). "The Paternity of an Index". *The American
Economic Review*, 54(5), 761-762.

Shannon, C. E. (1948). "A Mathematical Theory of Communication". *Bell
System Technical Journal*, 27(3), 379-423.
[doi:10.1002/j.1538-7305.1948.tb01338.x](https://doi.org/10.1002/j.1538-7305.1948.tb01338.x)

## See also

Other analysis:
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md),
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md),
[`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md),
[`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md),
[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
uk <- aei_geography("2025-09-15", country = "GBR")
uk_tasks <- uk[uk$facet == "onet_task" & uk$variable == "onet_task_pct", ]
aei_concentration(uk_tasks)
options(op)
# }
```
