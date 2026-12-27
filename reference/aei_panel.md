# Read the versioned monthly Anthropic Economic Index panel

Reads one source of a versioned release of the Anthropic Economic Index:
the monthly series, from April 2024, that Anthropic has published since
December 2026. Each release carries the full history, so one call
returns a panel of months by geography, category and metric. Filters are
applied while reading, so one country's series costs little memory.

## Usage

``` r
aei_panel(
  source = c("claude_ai", "claude_code", "1p_api"),
  geo_id = NULL,
  geo_level = NULL,
  category_name = NULL,
  hierarchy_level = NULL,
  metric_id = NULL,
  month = NULL,
  version = "latest",
  release = "latest",
  format = c("auto", "parquet", "csv"),
  use_cache = TRUE
)
```

## Arguments

- source:

  Character. One of `"claude_ai"` (the default), `"claude_code"`, or
  `"1p_api"`.

- geo_id, geo_level:

  Optional character vectors of geography ids (`"GLOBAL"`, ISO 3166-1
  alpha-3 such as `"GBR"`, or ISO 3166-2 such as `"US-CA"`) and levels
  (`"global"`, `"country"`, `"subregion"`) to keep.

- category_name:

  Optional character vector of categories to keep: `"overall"` (all
  conversations together), `"onet"` (O\*NET tasks and work activities),
  `"request"` (request topics) or `"soc_occupation"`.

- hierarchy_level:

  Optional integer vector of hierarchy levels to keep, from 0, the most
  detailed: 0 to 3 for `"onet"`, 0 to 2 for `"request"`, 0 and 1 for
  `"soc_occupation"`.

- metric_id:

  Optional character vector of metrics to keep, for example
  `"usage_pct"` or `"use_case_work_pct"`.

- month:

  Optional months to keep, as `"YYYY-MM"`, `"YYYY-MM-DD"` or `Date`
  values; any day within a month selects that month. Pass a sequence of
  dates for a range.

  Filters match exactly, capitals included. A value that matches nothing
  gives a warning of class `aei_warning_no_rows`.

- version:

  A version such as `"v1.0"`, or `"latest"` (the default).

- release:

  A release within the version, as `"2026-10"` or `"release-2026-10"`,
  or `"latest"` (the default).

- format:

  One of `"auto"` (the default), `"parquet"` (requires the 'arrow'
  package and the newest release), or `"csv"`.

- use_cache:

  Logical. If `TRUE` (the default), use verified files already in the
  local cache.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with columns `date_start` and `date_end` (`Date`; `date_end` is
exclusive), `geo_id`, `geo_level`, `category_name`, `hierarchy_level`
(integer), `metric_id`, `value`, `node_name`, and `node_external_id`
(character), sorted by the release's primary key.

## Details

**Versions and releases.** A version (`"v1.0"`) is a directory on
Hugging Face that Anthropic updates in place each month with a new
release (`"2026-10"`, which Anthropic calls `release-2026-10`). The
version changes only when Anthropic revises months already published or
changes how the data are produced. `version = "latest"` and
`release = "latest"` read the newest of each. To reproduce a result, pin
both: a pinned release is read from the Hugging Face commit that
published it, so it can still be read after the directory has moved on.
The version, release and commit read are stored in
`attr(x, "aei_query")`.

**Verification.** Every downloaded file is checked before it is used. A
CSV is checked against the SHA-256 in the release's `manifest.json`,
which is bundled with the package for releases known when it was built.
Parquet files are checked against the SHA-256 Hugging Face records for
them, and their row count and columns against the manifest, so a
conversion that lags behind the release is never read. A file that fails
is discarded. Hashes use
[`tools::sha256sum()`](https://rdrr.io/r/tools/sha256sum.html) (R 4.5.0
or later) or, on older R, the 'digest' package; with neither, files are
read unverified and a warning says so.

**Formats.** The `claude_ai` CSV of `v1.0` is about 1.9 GB (15 million
rows). Hugging Face also publishes a Parquet conversion of the newest
release, about 400 MB for `claude_ai`, which is downloaded instead when
the 'arrow' package is installed and filtered without reading the whole
file into memory. `format = "auto"` (the default) uses Parquet when
'arrow' is installed and the conversion matches the release, and the CSV
otherwise; the CSV is read in chunks, keeping only matching rows. A
pinned release that is no longer the newest has no conversion and is
read from the CSV. Both formats return the same table. Downloads are
cached by version and release.

**Sources.** `"claude_ai"` (Claude chat and Cowork, from April 2024,
global, country and subregion rows), `"claude_code"` (user-initiated
Claude Code sessions, from April 2026, global only) and `"1p_api"`
(first-party API excluding Claude Code, from April 2026, global only).

**Comparability.** Months within a version are not all comparable.
Anthropic documents changes to sampling and scope in April, August,
September and October 2026, and lower geolocation coverage in April and
May 2024 (re-issued months are not flagged: within a version every month
is on the same footing). When the months read include one, a message of
class `aei_comparability_message` says so and the changes are stored in
`attr(x, "aei_query")$breaks`; see
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md).
Values are shares or averages of sampled usage within a source,
geography and month. They do not measure total usage or its growth. For
categories other than `"overall"`, also filter to one `hierarchy_level`.

## See also

Other core data:
[`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md),
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md),
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md),
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md),
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
if (FALSE) { # interactive()
# Share of Claude Code sessions that are for work, by month
# (downloads about 7 MB with 'arrow' installed, 90 MB without)
code <- aei_panel("claude_code", category_name = "overall",
                  metric_id = "use_case_work_pct")
code[, c("date_start", "value")]

# The monthly share of UK Claude.ai conversations that are for work
# (downloads about 400 MB with 'arrow' installed, 1.9 GB without)
uk <- aei_panel("claude_ai", geo_id = "GBR", category_name = "overall",
                metric_id = "use_case_work_pct")

# Pin the version and release to reproduce a result later
uk <- aei_panel("claude_ai", geo_id = "GBR", category_name = "overall",
                metric_id = "use_case_work_pct",
                version = "v1.0", release = "2026-10")
}
```
