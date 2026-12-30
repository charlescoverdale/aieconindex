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

## Joining a file to your own data

Use [`base::merge()`](https://rdrr.io/r/base/merge.html) and name the
key: `merge(x, y, by = "key", all.x = TRUE, incomparables = NA)`.
`all.x = TRUE` keeps every row of the first table, and
`incomparables = NA` stops a missing key from matching another missing
key. R allows that last argument with one key only. With several, first
leave out the rows of `y` where one is missing:
`y[complete.cases(y[by]), ]`.

Check the second table with
[`anyDuplicated()`](https://rdrr.io/r/base/duplicated.html) first: a key
that it repeats repeats rows of the first, which double counts them in a
sum. [`merge()`](https://rdrr.io/r/base/merge.html) sorts the rows by
the key, and its result has no record of the source. The first table
still has it, in `attr(x, "aei_query")`.

**Countries.** Codes have three letters (`"GBR"`) in
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
in the 2026-06-26 release and in
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
for 2025-09-15, and two (`"GB"`) in the raw tables of 2025-09-15,
2026-01-15 and 2026-03-24. The countrycode package converts between
them.

**Occupations.** In
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
rows with `category_name == "soc_occupation"` have O\*NET-SOC codes such
as `"15-1252.00"` in `node_external_id` at `hierarchy_level` 0, and SOC
major groups such as `"15"` at level 1. The exposure scores have SOC
codes such as `"15-1252"` in `occ_code`. To go from the first to the
second take the first seven characters, and add up the shares of the
O\*NET occupations that then share a code. The dated releases up to
2026-03-24 give no occupation codes. The enriched table of 2025-09-15
has shares by major group, by title, where `facet == "soc_occupation"`.

**Tasks.** The file `onet_task_statements.csv` in the releases of
2025-02-10, 2025-03-27 and 2025-09-15 (there under `data/intermediate/`)
links the text of a task to its occupations. It holds the same 19,530
occupation-task pairs in all three, those of O\*NET 20.1, and the
releases of 2026-01-15 and 2026-03-24 use the same tasks. Match on the
text in lower case: usage tables hold `tolower(Task)` in `cluster_name`
(where `facet == "onet_task"`) or, in the first two releases,
`task_name`. Several occupations can share a task. Releases from
2026-06-26, and the monthly series, use O\*NET 30.2, whose tasks differ:
join those on `node_external_id` and not on `node_name`, because a few
tasks share the same text.

## See also

Other core data:
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)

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

# The tasks of each occupation
try(head(aei_download("2025-03-27", "onet_task_statements.csv"), 3))
options(op)
# }
```
