# Download an arbitrary file from an Anthropic Economic Index release

Lower-level fetcher than
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md).
Pass any path returned by
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
and get the file back as a data frame (CSV) or list (JSON), or as a
local path for any other type of file.

## Usage

``` r
aei_download(release, path, use_cache = TRUE)
```

## Arguments

- release:

  A release identifier. See
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md).

- path:

  Character. A path within the release directory, for example
  `"data/aei_raw_claude_ai_2026-02-05_to_2026-02-12.csv"`. A path as
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  returns it, with the release at the front, also works.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

For CSV files, an
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md).
For JSON files, the parsed list. For other extensions, the absolute
local path of the cached file.

## Details

CSV files are read with their column names as published. Text is kept as
it stands, including `"NA"`, the two-letter code of Namibia. JSON files
are parsed with `jsonlite::fromJSON(simplifyVector = FALSE)`, which
keeps the nested structure of the request hierarchies. For any other
type of file (such as PDF reports, PNG figures and Jupyter notebooks)
the function returns the path of the cached copy.

A few files with a `.csv` extension are not plain tables, such as the US
Bureau of Economic Analysis file in 2025-09-15, which has title and note
lines. They give an error that names the cached copy, so that it can be
read another way.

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
try(aei_download("2025-03-27", "automation_vs_augmentation_v2.csv"))
options(op)
# }
```
