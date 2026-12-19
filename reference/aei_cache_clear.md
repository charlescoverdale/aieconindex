# Clear the aieconindex cache

Deletes all locally cached AEI files. The next call to any data function
will re-download from Hugging Face.

## Usage

``` r
aei_cache_clear()
```

## Value

Invisible `NULL`.

## See also

Other configuration:
[`aei_cache_info()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_info.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
aei_cache_clear()
options(op)
# }
```
