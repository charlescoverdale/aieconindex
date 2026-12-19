# Add break dummies to a monthly panel

Adds one 0/1 column per documented change in measurement to a panel read
with
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
for use as controls in a regression.

## Usage

``` r
aei_break_dummies(
  x,
  types = c("break", "partial", "caveat"),
  version = NULL,
  source = NULL
)
```

## Arguments

- x:

  A data frame with a `date_start` column (`Date` or `"YYYY-MM-DD"`),
  usually from
  [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).

- types:

  Character vector of break types to add. Defaults to
  `c("break", "partial", "caveat")`.

- version, source:

  The version and source the panel was read from. Taken from `x` when it
  came from
  [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).

## Value

`x` with the dummy columns added.

## Details

A lasting `"break"` gets a step dummy, 1 from the month of the break on.
A `"partial"` or `"caveat"` month gets a pulse dummy, 1 in that month
only. Columns are named for the type and month, such as `break_2026_10`
or `caveat_2024_04`. `"reissued"` months are left out by default:
re-issue matters when comparing with a dated release, not within the
panel. See
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md)
for the changes themselves.

## See also

Other analysis:
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md),
[`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md),
[`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md),
[`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md),
[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)

## Examples

``` r
panel <- data.frame(date_start = seq(as.Date("2026-01-01"),
                                     as.Date("2026-10-01"), by = "month"),
                    value = 1:10)
aei_break_dummies(panel, version = "v1.0", source = "claude_ai")
```
