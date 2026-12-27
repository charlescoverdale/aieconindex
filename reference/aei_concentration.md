# How concentrated is usage?

Computes the Herfindahl-Hirschman Index (HHI), the share of the largest
N (CR4 by default) and Shannon entropy from a column of shares: how
concentrated is Claude usage across tasks, occupations or countries?

## Usage

``` r
aei_concentration(
  x,
  share_col = NULL,
  group_cols = NULL,
  top_n = 4L,
  rescale = FALSE,
  exclude = c("not_classified", "none")
)
```

## Arguments

- x:

  A `data.frame` (or
  [aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md))
  with a column of shares.

- share_col:

  Character. Name of the share column. Defaults to `"value"` if present,
  otherwise `"pct"`.

- group_cols:

  Optional character vector of grouping columns. If supplied, returns
  one row of metrics per group.

- top_n:

  Whole number. The n for the CR_n share. Default 4.

- rescale:

  Logical. If `TRUE`, rescale the shares to sum to 100 (within each
  group) before computing the HHI and CR_n. Default `FALSE`.

- exclude:

  Character vector of labels to leave out, or `NULL` to keep every row.

## Value

A `data.frame` with columns `n` (number of non-zero shares), `hhi`,
`cr_n` (named after `top_n`, e.g. `cr_4`), `entropy_bits`,
`entropy_max_bits` (`log2(n)`), and `entropy_normalised`
(`entropy_bits / entropy_max_bits`, from 0 to 1). When `group_cols` is
supplied, the grouping columns come first.

## Details

Three measures are returned:

- **HHI**: the sum of squared shares. Percentages (0 to 100) give an
  index from 0 to 10,000, proportions (0 to 1) one from 0 to 1.

- **CR_n**: the sum of the n largest shares, in the units supplied.

- **Entropy**: Shannon entropy in bits, from the shares rescaled to sum
  to one. It is largest, `log2(n)`, when all n shares are equal.

**Rows that are not categories.** The usage tables up to 2026-03-24
count some conversations under `"not_classified"` (filtered for privacy,
or not classified) and `"none"` (no task applies). In the UK they are 29
per cent of conversations in the 2025-09-15 release, and counting them
as two very large tasks makes the HHI twelve times too high. They are
left out by default, with a message. Rows are left out when a name or
place column (`cluster_name`, `node_name`, `task_name` or `geo_id`)
holds one of the `exclude` labels, unless every row does: tables of
totals carry one label throughout.

**Rows that do not sum to 100.** Once those rows are gone, or when `x`
is a subset, the shares no longer sum to 100 and the HHI and CR_n
understate concentration among the rows supplied. Set `rescale = TRUE`
to rescale them to 100 first; entropy is the same either way. Shares
that sum to more than 100 usually mean that `x` mixes several variables,
months, places or hierarchy levels, and give a warning.

Rows with missing, zero or negative shares are dropped.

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
aei_concentration(data.frame(value = c(40, 30, 20, 10)))
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
# Did usage become more spread out between the first two releases?
try({
  first <- aei_index("2025-02-10")
  second <- aei_index("2025-03-27")
  rbind(aei_concentration(first), aei_concentration(second))
})
options(op)
# }
if (FALSE) { # interactive()
# Across O*NET tasks in the UK, August 2025 (downloads 26 MB)
uk <- aei_geography("2025-09-15", country = "GBR")
uk_tasks <- uk[uk$variable == "onet_task_pct", ]
aei_concentration(uk_tasks, rescale = TRUE)
}
```
