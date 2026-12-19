# The aei_tbl class

An `aei_tbl` is a `data.frame` returned by all data-fetching functions
in this package. It carries provenance metadata as the `aei_query`
attribute, and dispatches a custom
[`print()`](https://rdrr.io/r/base/print.html),
[`summary()`](https://rdrr.io/r/base/summary.html), and `[` method that
preserves the metadata when the table is subset.

## Value

An object of class `aei_tbl`, which inherits from `data.frame`.

## Details

Inspect the metadata directly with `attr(x, "aei_query")`.

## Examples

``` r
df <- data.frame(a = 1:3)
attr(df, "aei_query") <- list(endpoint = "demo", release = "rel")
class(df) <- c("aei_tbl", "data.frame")
print(df)
```
