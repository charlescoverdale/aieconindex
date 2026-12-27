# List files in an Anthropic Economic Index release

Returns the file tree for a single release directory on Hugging Face,
descending into subdirectories. Pass any `path` it returns to
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
to read that file.

## Usage

``` r
aei_files(release = "latest", recursive = TRUE)
```

## Arguments

- release:

  A release identifier. Either `"latest"` (the latest dated release), a
  release id such as `"release_2026_03_24"`, a date string
  `"2026-03-24"`, or a version of the monthly series such as `"v1.0"`.

- recursive:

  Logical. If `TRUE` (the default), recurse into subdirectories. If
  `FALSE`, list only the top level of the release.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with columns `path` (starting with the release's own directory), `type`
(`"file"` or `"directory"`), and `size_bytes`.

## See also

Other release discovery:
[`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
try(aei_files("2026-03-24", recursive = FALSE))
options(op)
# }
```
