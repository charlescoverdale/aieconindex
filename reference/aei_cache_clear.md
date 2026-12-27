# Clear the aieconindex cache

Deletes all locally cached AEI files. The next call to any data function
will re-download from Hugging Face.

## Usage

``` r
aei_cache_clear()
```

## Value

Invisible `NULL`.

## Details

In a folder set with `options(aieconindex.cache_dir = )`, only files
that aieconindex downloaded are deleted. Anything else there is left
alone.

## See also

Other configuration:
[`aei_cache_info()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_info.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = file.path(tempdir(), "aieconindex"))
aei_cache_clear()
options(op)
# }
```
