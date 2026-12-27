# Inspect the local aieconindex cache

Returns information about the local cache: where it lives, how many
files it contains, and how much disk space they take.

## Usage

``` r
aei_cache_info()
```

## Value

A list with elements `dir`, `n_files`, `size_bytes`, `size_human`, and
`files` (a data frame with `name`, `size_bytes`, and `modified`
columns).

## See also

Other configuration:
[`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = file.path(tempdir(), "aieconindex"))
aei_cache_info()
options(op)
# }
```
