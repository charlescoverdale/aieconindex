# The aei_tbl class

Every table this package returns is an `aei_tbl`: a `data.frame` that
also records where it came from, in `attr(x, "aei_query")`: the release,
the address of the file and the time it was read. The record is kept
when rows or columns are picked out, and printing shows it on the first
line. Tables stacked with [`rbind()`](https://rdrr.io/r/base/cbind.html)
have one record that covers them all. `as.data.frame(x)` gives a plain
data frame.

## Value

An object of class `aei_tbl`, which inherits from `data.frame`.

## Examples

``` r
df <- data.frame(a = 1:3)
attr(df, "aei_query") <- list(endpoint = "demo", release = "rel")
class(df) <- c("aei_tbl", "data.frame")
print(df)
```
