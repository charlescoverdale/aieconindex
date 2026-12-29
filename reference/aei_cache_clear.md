# Delete the downloaded files

Deletes every file that aieconindex has downloaded. The next call that
needs one downloads it again.

## Usage

``` r
aei_cache_clear()
```

## Value

`NULL`, invisibly.

## Details

Files are kept in `tools::R_user_dir("aieconindex", "cache")`. To keep
them somewhere else, run
`options(aieconindex.cache_dir = "/your/folder")` first. Only files that
aieconindex downloaded are deleted from a folder set that way. Anything
else in it is left alone.

## Examples

``` r
op <- options(aieconindex.cache_dir = file.path(tempdir(), "aieconindex"))
aei_cache_clear()
options(op)
```
