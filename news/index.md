# Changelog

## aieconindex (development version)

Planned as 0.3.0. Adds the monthly series that Anthropic began
publishing on 15 December 2026, and corrects the functions for the older
releases, so results change.

### Labels

- [`rbind()`](https://rdrr.io/r/base/cbind.html) of two tables kept only
  the first one’s heading, so months of one country under another’s were
  labelled with the first. The heading now names both. With rows from
  elsewhere the result is a plain data frame.
- An example of
  [`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
  called the occupations with the highest exposure score those “where
  Claude is used for most of the work”. The score does not measure that.

### Months before a source starts

- `aei_comparability(months = )` stops when the months are before the
  source starts: April 2026 for `"claude_code"` and `"1p_api"`. It gave
  a table with no rows, which means “no documented differences”.
- The README and the help say that the robot score is an average over
  all of an occupation’s working time, with tasks that are not physical
  as 0. The example in the README averages the finer codes of an
  occupation: 23 occupations had no robot score.

### Cut to eight functions

The package had 22 functions. Most of the faults were in the ones that
read a single file or wrapped a few lines of R. It now does one job:
find what Anthropic has published, read it, and say what can be
compared.
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
reads any file, including the exposure scores.

| Removed | Use instead |
|----|----|
| `aei_labor_market()` | `aei_download("labor_market_impacts", "2026_12/job_exposure.csv")`, and the same with `task_penetration.csv`. The scores that 0.2.2 returned are in the folder `2026_03` |
| `aei_clusters()` | `aei_download("2025-09-15", "data/output/request_hierarchy_tree_claude_ai.json")` |
| `aei_compare()` | Read both releases, then `merge(a, b, by = "task_name")` for the first two. For 2025-09-15 to 2026-03-24, `merge(a, b, by = c("geo_id", "geography", "facet", "level", "variable", "cluster_name"))`: leave out the dates, which differ |
| `aei_concentration()` | With `p` the shares in per cent, `sum(p^2)`. First leave out the rows called `none` and `not_classified` |
| `aei_cite()` | `citation("aieconindex")`, and for one release the [page of the dataset](https://huggingface.co/datasets/Anthropic/EconomicIndex) |
| `aei_tasks()` | `aei_download("2025-03-27", "onet_task_statements.csv")` |
| `aei_link()` | [`merge()`](https://rdrr.io/r/base/merge.html), as [`?aei_download`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md) shows, with how the keys differ between files |
| `aei_cache_dir()`, `aei_cache_info()` | `list.files(tools::R_user_dir("aieconindex", "cache"), recursive = TRUE)` |

Five more were only ever in the development version:

| Removed | Use instead |
|----|----|
| `aei_task_matches()` | `aei_download("labor_market_impacts", "2026_12/task_matches.csv")`. A task without a match is empty text, not `NA`, and task ids are numbers, not text |
| `aei_robot_exposure()` | `aei_download("robot_exposure", "robot_exposure_occupations.csv")`, or `robot_exposure_tasks.csv`, where a cell without a value is empty text and task ids are numbers |
| `aei_breaks()` | `attr(x, "aei_query")$breaks`, where `x` comes from [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md), or `aei_comparability(months = )` |
| `aei_break_dummies()` | `as.integer(x$date_start >= as.Date("2026-10-01"))`, for each month that [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md) lists |
| `aei_compare_months()` | Give [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md) both months, then [`merge()`](https://rdrr.io/r/base/merge.html) the two halves by every column but the dates and `value` |

### Results that were wrong

These faults are in version 0.2.2.

- [`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
  failed for the first two releases, 2025-02-10 and 2025-03-27. It now
  returns their task shares.
- [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
  failed for 2026-01-15 and 2026-03-24. It now reads all four releases
  that have countries. `country` takes two-letter or three-letter codes
  for any of them, and an unknown code is an error.
- Rows for Namibia were lost. Its two-letter code is `"NA"`, which was
  read as a missing value.

### The monthly series

- New
  [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
  reads the monthly series, version `v1.0` on: Claude chat and Cowork
  (`"claude_ai"`) from April 2024, and Claude Code and the first-party
  API from April 2026. It filters while reading, so one country’s series
  does not need the whole 1.9 GB file in memory. With ‘arrow’ installed
  it downloads Hugging Face’s Parquet copy, about 400 MB. Both give the
  same table.
- `version` and `release` can be pinned. Anthropic replaces the files
  each month, so a pinned release is read from the commit on Hugging
  Face that published it. Each file is checked against its published
  SHA-256 before it is used.
- It says when the months you read include one in which Anthropic
  changed the measurement, and when a month is newer than the changes
  that the package knows about.
- A filter that matches nothing gives a warning that lists what there
  is.
- [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md),
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  and
  [`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
  work with `"v1.0"`.

### What differs between releases

- New
  [`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
  lists the documented differences between releases, or between months:
  the plans and products sampled, the sample window, the conversations
  left out, the model that classifies them, the edition of O\*NET, how
  tasks are chosen, the list of request topics, the rule for leaving out
  small places, and the layout of the file. Where Anthropic’s documents
  disagree the status is `"conflicting"`, and where they are silent it
  is `"undocumented"`. Thanks to Utku Kosman, whose work on convergence
  between countries raised the change in plans sampled and the
  conflicting sources. Two of them are easy to miss. The usage index in
  the 2025-09-15 release counts conversations without a location, which
  makes every country 16 percent lower than in the monthly series. And
  tasks withheld for privacy are in the total of the older releases, as
  the row `not_classified`, which is larger for smaller places.
- [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
  gives the same facts for every release, newest first.

### Downloads

- [`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
  and
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  accept the folders `"labor_market_impacts"` and `"robot_exposure"`,
  and a path as
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  prints it.
- While Hugging Face is down, saved files are read.
  [`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
  and
  [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
  used to fail even when the file was already on the computer. They now
  use it, with a warning that gives its date.
- A web page, an empty reply or a download that was cut short is never
  saved as data, and never replaces a good copy. If the reply is not
  what was asked for, or a table has lost a column, you get an error
  that says so.
- Errors give the reason, in place of “check your internet connection”,
  and have classes such as `aei_error_not_found`, for use with
  [`tryCatch()`](https://rdrr.io/r/base/conditions.html). A server that
  asks for a wait of over 20 seconds gives an error at once.
- [`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md)
  deletes only files that aieconindex downloaded. If you had pointed
  `options(aieconindex.cache_dir = )` at a folder that held your own
  work, it deleted everything in it, including subfolders. The default
  folder was never affected.
- Arguments are checked before anything is downloaded.
- The packages ‘openssl’ and ‘rlang’ are now needed. ‘httr2’ already
  installs both.

### If you used a removed function

These faults are in version 0.2.2 too:

- `aei_compare()` matched rows on `cluster_name`, `facet` and `variable`
  alone, and so paired each value with every country’s. Comparing
  2025-09-15 with 2026-03-24 gave 4,772,560 rows, where matching the
  place and the level as well gives 30,170. Discard comparisons between
  releases from 2025-09-15 on.
- `aei_concentration()` counted the rows `"not_classified"` and `"none"`
  as if they were tasks. For UK tasks in September 2025 the index was
  669, and should have been 56.
- `aei_link()` matched a missing key to a missing key.
- `aei_clusters()` failed unless you named the release 2025-09-15.
- `aei_cite()` gave titles for the releases that were our own wording.

## aieconindex 0.2.2

CRAN release: 2026-12-18

- `aei_labor_market()` works again. On 2026-12-16 Anthropic moved the
  labour market tables on Hugging Face into dated vintage folders, so
  every call in 0.2.1 failed with “File not found on Hugging Face”. The
  function now reads the `2026_03/` folder, whose files are
  byte-identical to the ones 0.2.1 read, so results are unchanged.

## aieconindex 0.2.1

CRAN release: 2026-12-02

- An HTTP error status from Hugging Face (for example a 404 for a
  release path that does not exist, or a 403) is now reported with its
  status code and URL. Previously `req_perform()` raised on any 4xx
  inside a catch-all handler, so
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  told users to check their internet connection when the server had in
  fact answered, and the dedicated 404 messages were unreachable. A
  failed download no longer leaves a partial file in the cache.
- HTTP requests now time out. httr2 sets no transfer timeout, so a
  Hugging Face server that accepted the connection and then stalled
  would hang the R session indefinitely. Requests now abort if
  connecting takes over 20 seconds or the transfer stalls for 60
  seconds, and the stall is reported as a normal download error. Slow
  but progressing downloads of large files are unaffected.

## aieconindex 0.2.0

CRAN release: 2026-08-02

Support for the 2026-06-26 release and its new monthly-aggregate schema,
plus a live fallback so releases published after a package version was
built remain reachable.

### New release support

- Bundled metadata now includes `release_2026_06_26` (April and May 2026
  data, monthly cadence, Artifacts metrics, “Cadences” report).
- [`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
  recognises the monthly filename convention (`aei_<source>_<date>.csv`;
  the raw/enriched variant was dropped from filenames) and the new
  monthly schema. The `variant` argument is ignored for monthly
  releases. If a release breaks the filename convention expected for its
  epoch, the other epoch’s pattern is tried before erroring.
- [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
  understands the monthly schema’s `geo_level` column and ISO 3166-2
  subregion codes, gains a `"subregion"` level, maps `"state_us"` onto
  US subregions (`geo_id` starting `"US-"`) for monthly releases, and
  now defaults to `release = "latest"`.
- `aei_compare()` chooses its default join keys from the schema the two
  releases share (`by = NULL` is the new default) and filters monthly
  releases, which can ship several calendar months in one file, to their
  most recent `date_start` window before joining.

### Live release resolution

- Release resolution (`"latest"`, ids, and dates) now falls back to the
  live Hugging Face directory listing when an identifier is not in the
  bundled table, so releases published after this package version was
  built resolve instead of erroring. The listing is fetched at most once
  per session; offline use degrades to the bundled list.
- [`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
  reports the file size before starting a download larger than 50 MB
  (the monthly usage CSVs exceed 200 MB).

### New functions

- `aei_labor_market()` fetches the standalone `labor_market_impacts`
  tables (`"job_exposure"`, `"task_penetration"`) that Anthropic
  publishes alongside the dated releases.

### Fixes

- `aei_concentration()` documentation claimed the input scale was
  detected automatically; it is not, and the docs now describe the
  actual behaviour. A new `rescale` argument normalises shares to
  percentages summing to 100 before computing HHI and CR_n, for use on
  filtered subsets whose shares no longer total 100.
- `aei_cite()` and
  [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
  now carry a report URL for the 2026-03-24 release (previously `NA`).

## aieconindex 0.1.1

CRAN release: 2026-06-01

CRAN maintenance release addressing a check-system issue raised by the
CRAN team on 2026-05-31.

- The `\donttest{}` example for `aei_link()` fetched a release file into
  the persistent user cache
  ([`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html)) rather
  than a temporary directory, so it left data behind on the CRAN check
  machines. The example now redirects the cache to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html), matching every
  other example in the package.
- `aei_cache_dir()` now redirects to a session-temporary directory when
  it detects an `R CMD check` run, so the package cannot write to
  persistent storage during checks even if an example, test, or vignette
  omits the redirect.
- Removed the `bls.gov/soc/` reference link from the help page and
  README. The page returns HTTP 403 to automated URL checkers; the
  Standard Occupational Classification is still cited by name.

## aieconindex 0.1.0

CRAN release: 2026-05-13

Initial release.

### Discovery and download

- [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
  lists available Anthropic Economic Index releases on Hugging Face,
  blending bundled metadata with a live listing.
- [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  returns the recursive file tree of a release.
- [`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
  fetches the canonical usage CSV for a release, handling the
  wide-to-long schema change between the 2025-03-27 and 2025-09-15
  releases automatically.
- [`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
  is the lower-level escape hatch for fetching any file from a release
  by path.

### Structured access

- `aei_clusters()` returns the request-hierarchy tree (Clio output) as a
  parsed nested list. Released from 2025-09-15 onwards.
- `aei_tasks()` returns the bundled O\*NET task statements (released
  with the 2025-03-27 snapshot).
- [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
  filters the long-format enriched table to country or US-state rows.
  Released from 2025-09-15 onwards.

### Analysis

- `aei_compare()` produces a release-on-release diff of the same metric
  across two AEI snapshots, returning shared keys plus `value_a`,
  `value_b`, `delta`, and `pct_change`.
- `aei_link()` is a generic merge helper that preserves the `aei_tbl`
  class and provenance metadata. Use it to splice the AEI to your own
  data on a shared key (country code, occupational identifier, cluster
  name, etc.). Supports left, inner, and full joins.
- `aei_concentration()` computes the Herfindahl-Hirschman Index, top-N
  concentration ratios (CR4 by default), and Shannon entropy on a vector
  of usage shares. Auto-detects the share column and supports per-group
  computation.

### Reproducibility

- `aei_cite()` returns a citation in plain text, BibTeX, or `bibentry`
  form, including the methodological source paper of Handa et al.
  2025. by default.
- `aei_cache_info()`,
  [`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md),
  and `aei_cache_dir()` manage the local data cache.

### S3 class

- `aei_tbl` class with `print`, `summary`, and `[` methods that preserve
  the `aei_query` provenance attribute (release id, source URL, fetch
  timestamp) across subsetting.
