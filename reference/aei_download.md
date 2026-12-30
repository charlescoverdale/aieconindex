# Read any file of the index

Reads one file by name, from any release, from the monthly series or
from the two folders of exposure scores. Find the name with
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md).

## Usage

``` r
aei_download(release, path, use_cache = TRUE)
```

## Arguments

- release:

  A dated release, `"v1.0"`, `"labor_market_impacts"` or
  `"robot_exposure"`. See
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md).

- path:

  The file, as
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  gives it, with or without the name of the release at the front:
  `"automation_vs_augmentation_v2.csv"`.

- use_cache:

  If `TRUE` (the default), a file that was downloaded before is read
  from your computer.

## Value

For a CSV file, an
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md).
For a JSON file, a list. For any other file, its path.

## Details

A CSV file comes back as a data frame with its columns as published, and
a JSON file as a list. For any other file (a README, a figure, a
notebook) you get the path of the copy on your computer.

Text is kept as it stands. `"NA"` is the two-letter code of Namibia, and
an empty cell in a column of text stays empty. A few files that end in
`.csv` are not plain tables, such as the US Bureau of Economic Analysis
file in 2025-09-15, which starts with a title. They give an error with
the path of the file, so that you can read it another way.

**Exposure scores.** Anthropic publishes three sets of scores beside the
releases:

- `"labor_market_impacts"`, `"2026_12/job_exposure.csv"`: how far Claude
  is already used, at work, for the tasks of each US occupation that a
  language model could do faster, from 0 to 1.
  `"2026_03/job_exposure.csv"` has the scores of the report of March
  2026;

- `"labor_market_impacts"`, `"2026_12/task_penetration.csv"`: the same
  by task;

- `"robot_exposure"`, `"robot_exposure_occupations.csv"`: how far robots
  could do the work of each occupation, from 0 to 3. It is an average
  over all of its working time, and tasks that are not physical count as
  0.

Each folder has a `README.md` that says how the scores were made.

**Files that change.** Dated releases seldom change, but they can: on 21
May 2026 Anthropic added rows for countries and regions to the Claude.ai
file of 2026-03-24. `use_cache = FALSE` reads the present file. The
files of the monthly series are replaced each month, so `"v1.0"` reads
the newest release and keeps it apart from older ones. The robot scores
have no version either.

## See also

Other core data:
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
try(aei_download("2025-03-27", "automation_vs_augmentation_v2.csv"))

# The occupations where Claude is used for most of the work
try({
  jobs <- aei_download("labor_market_impacts", "2026_12/job_exposure.csv")
  head(jobs[order(-jobs$observed_exposure), ], 3)
})
options(op)
# }
```
