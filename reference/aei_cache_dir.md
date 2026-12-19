# Locate the aieconindex cache directory

Returns the directory used to store downloaded AEI files. Defaults to
`tools::R_user_dir("aieconindex", "cache")`. Override by setting
`options(aieconindex.cache_dir = "/your/path")`.

## Usage

``` r
aei_cache_dir()
```

## Value

A character string giving the absolute path.

## Details

During an `R CMD check` run (including `--run-donttest`) the cache is
redirected to a session-temporary directory that R removes on exit, so
checks never write to persistent storage.
