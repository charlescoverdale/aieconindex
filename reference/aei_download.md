# Download an arbitrary file from an Anthropic Economic Index release

Lower-level fetcher than
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md).
Pass any path returned by
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
and get the file back as a parsed data frame (CSV) or list (JSON), or as
a local path if the file extension is unrecognised.

## Usage

``` r
aei_download(release, path, use_cache = TRUE)
```

## Arguments

- release:

  A release identifier. See
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md).

- path:

  Character. A relative path within the release directory, for example
  `"data/aei_raw_claude_ai_2026-02-05_to_2026-02-12.csv"`.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

For CSV files, an
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md).
For JSON files, the parsed list. For other extensions, the absolute
local path of the cached file.

## Details

CSV files are read with
`utils::read.csv(stringsAsFactors = FALSE, check.names = FALSE)`, which
preserves the original column names verbatim (the AEI uses dots and
double colons in some column names that R would otherwise mangle). JSON
files are parsed with `jsonlite::fromJSON(simplifyVector = FALSE)` to
preserve the nested tree structure of the request hierarchies. For other
extensions (e.g. PDF reports, PNG figures, IPython notebooks) the
function returns the local cached path so that the caller can do
whatever they like with the file.

## See also

Other core data:
[`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md),
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md),
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
aei_download("2025-03-27", "task_pct_v2.csv")
options(op)
# }
```
