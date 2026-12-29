# List the files of a release

Lists every file that Anthropic published in one release, with its size.
Pass a `path` from the result to
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
to read that file.

## Usage

``` r
aei_files(release = "latest", recursive = TRUE)
```

## Arguments

- release:

  One of:

  - `"latest"` (the default), the newest dated release;

  - a dated release, as `"2026-03-24"`, `"release_2026_03_24"` or a
    `Date`;

  - a version of the monthly series, such as `"v1.0"`;

  - `"labor_market_impacts"` or `"robot_exposure"`, the two folders of
    exposure scores.

- recursive:

  If `TRUE` (the default), list the files in every folder of the
  release. If `FALSE`, only the top level.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with columns `path` (starting with the name of the release), `type`
(`"file"` or `"directory"`) and `size_bytes` (0 for a directory), in
order of `path`.

## See also

Other release discovery:
[`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)

## Examples

``` r
# \donttest{
try(aei_files("2026-03-24"))
try(aei_files("labor_market_impacts"))
# }
```
