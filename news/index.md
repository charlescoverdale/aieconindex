# Changelog

## aieconindex (development version)

Planned as 0.3.0. Adds the monthly series that Anthropic began
publishing on 2026-12-15, the robot exposure ratings and the December
2026 labour market scores. It also corrects most of the functions for
the dated releases, so results change.

### Results that change

- [`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md)
  matches rows on every column that identifies them. It matched on
  `cluster_name`, `facet` and `variable` alone, and so paired each value
  with every country’s: comparing 2025-09-15 with 2026-03-24 gave
  4,772,560 rows, where 34,266 are true matches. Discard comparisons
  made with 0.2.2 or earlier between releases from 2025-09-15 on. US
  states now match although Anthropic renamed them in January 2026, and
  rows come back in a set order.
- [`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md)
  leaves out the rows `"not_classified"` and `"none"`, and says so. They
  were counted as if they were tasks: for UK tasks in September 2025 the
  index was 669 and is now 56. Pass `exclude = NULL` for the old
  behaviour.
- Rows for Namibia are kept. Its two-letter code is `"NA"`, which was
  read as a missing value.
- [`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
  reads the December 2026 scores by default. Pass `vintage = "2026_03"`
  for the scores 0.2.2 returned.
- [`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)
  keeps the order of your rows and no longer matches a missing key to a
  missing key.
- [`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
  gives the authors and title that Anthropic’s dataset page gives for
  each release. The titles were our own wording.
- [`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md)
  deletes only files that aieconindex downloaded. If
  `options(aieconindex.cache_dir = )` pointed at a folder with other
  work in it, everything there was deleted, subfolders included. The
  default folder was never affected.
  [`aei_cache_info()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_info.md)
  counts the same files, and names in the result are relative to the
  cache folder.

### Functions that did not work

- [`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
  failed for the first two releases, 2025-02-10 and 2025-03-27. It now
  returns their task shares.
- [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
  failed for 2026-01-15 and 2026-03-24. It now reads all four dated
  releases that have countries. `country` takes two- or three-letter
  codes for any of them, and an unknown code is an error.
- [`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md)
  failed unless a release was named, because only 2025-09-15 has the
  tree of request topics. That release is now the default.
- [`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
  accepts a path as
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
  prints it, with the release folder in front.

### The monthly series

- New
  [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
  reads the monthly series, version `v1.0` on: Claude chat and Cowork
  (`"claude_ai"`) from April 2024, and Claude Code and the first-party
  API from April 2026. It filters while reading, so one country’s series
  does not need the whole 1.9 GB file in memory. With ‘arrow’ installed
  it downloads Hugging Face’s Parquet copy instead, about 400 MB. Both
  give the same table. A filter that matches nothing gives a warning
  that lists what there is.
- `version` and `release` can be pinned. Anthropic updates the files in
  place each month, so a pinned release is read from the Hugging Face
  commit that published it. Each file is checked against its published
  SHA-256 before it is used.
- New
  [`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md)
  puts two months side by side.
- New
  [`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md)
  lists the months where Anthropic says measurement changed, with dates
  for shading a chart, and
  [`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md)
  adds them to a panel as dummy variables.
  [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
  and
  [`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md)
  say when the months read include one.
- [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md),
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md),
  [`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
  and
  [`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
  work with `"v1.0"`.

### What differs between releases

- New
  [`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
  lists the documented differences between releases, or between months:
  the plans and products sampled, the sample window, the model that
  classifies conversations, the edition of O\*NET, how tasks are chosen,
  the rule for leaving out small places, and the layout of the file.
  Where Anthropic’s documents disagree the status is `"conflicting"`,
  and where they are silent it is `"undocumented"`. Thanks to Utku
  Kosman, whose work on convergence between countries raised the change
  in plans sampled and the conflicting sources.
- [`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md)
  says when the two releases differ in these ways and stores the list in
  `attr(x, "aei_query")$comparability`. It refuses to compare releases
  whose tables have different layouts, unless `by` names columns to
  match on, and tables whose keys repeat.
- [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
  returns the same facts for every release.

### Labour market and robots

- [`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
  gains `vintage`: `"2026_03"`, the scores in the March 2026 report, or
  `"2026_12"`, rebuilt with a better match between editions of O\*NET.
- New
  [`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md)
  returns that match, with how each task was matched.
- New
  [`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md)
  reads the ratings published with “What work can robots do?”: an index
  for 923 occupations and ratings for 18,796 tasks.

### Messages, errors and downloads

- The examples no longer stop with an error when Hugging Face is down or
  has changed, as CRAN’s policy on internet resources asks.

- [`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)
  warns when no key matches, or when a key repeated in `y` repeats your
  rows.

- [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
  warns when a place has no rows, and says when a source or release has
  no countries.

- Files are downloaded under a temporary name, so a failed download
  never damages a file already in the cache. If a file cannot be
  fetched, the message gives the reason, in place of “check your
  internet connection”. A server that asks for a wait of over 20 seconds
  gives an error at once.

- Errors and warnings have classes, such as `aei_error_not_found` and
  `aei_error_connection`, for use with
  [`tryCatch()`](https://rdrr.io/r/base/conditions.html).

### Documentation

- A website, <https://charlescoverdale.github.io/aieconindex/>, with two
  articles: “The Economic Index in five charts” and “What observed
  exposure measures”.
- The help pages, README and guide have been checked against Anthropic’s
  documentation for every release. Among the corrections: subregions of
  every country, not only US states, are published from January 2026,
  and the task statements ship with the first three releases. The
  numbers and output shown are now made by running the code.
- The tests now run on rows cut from Anthropic’s own files.
- ‘arrow’ and ‘digest’ are suggested, the second to check downloads on R
  before 4.5.0.

## aieconindex 0.2.2

CRAN release: 2026-12-18

- [`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
  works again. On 2026-12-16 Anthropic moved the labour market tables on
  Hugging Face into dated vintage folders, so every call in 0.2.1 failed
  with “File not found on Hugging Face”. The function now reads the
  `2026_03/` folder, whose files are byte-identical to the ones 0.2.1
  read, so results are unchanged.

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
- [`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md)
  chooses its default join keys from the schema the two releases share
  (`by = NULL` is the new default) and filters monthly releases, which
  can ship several calendar months in one file, to their most recent
  `date_start` window before joining.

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

- [`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
  fetches the standalone `labor_market_impacts` tables
  (`"job_exposure"`, `"task_penetration"`) that Anthropic publishes
  alongside the dated releases.

### Fixes

- [`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md)
  documentation claimed the input scale was detected automatically; it
  is not, and the docs now describe the actual behaviour. A new
  `rescale` argument normalises shares to percentages summing to 100
  before computing HHI and CR_n, for use on filtered subsets whose
  shares no longer total 100.
- [`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
  and
  [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
  now carry a report URL for the 2026-03-24 release (previously `NA`).

## aieconindex 0.1.1

CRAN release: 2026-06-01

CRAN maintenance release addressing a check-system issue raised by the
CRAN team on 2026-05-31.

- The `\donttest{}` example for
  [`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)
  fetched a release file into the persistent user cache
  ([`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html)) rather
  than a temporary directory, so it left data behind on the CRAN check
  machines. The example now redirects the cache to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html), matching every
  other example in the package.
- [`aei_cache_dir()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_dir.md)
  now redirects to a session-temporary directory when it detects an
  `R CMD check` run, so the package cannot write to persistent storage
  during checks even if an example, test, or vignette omits the
  redirect.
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

- [`aei_clusters()`](https://charlescoverdale.github.io/aieconindex/reference/aei_clusters.md)
  returns the request-hierarchy tree (Clio output) as a parsed nested
  list. Released from 2025-09-15 onwards.
- [`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)
  returns the bundled O\*NET task statements (released with the
  2025-03-27 snapshot).
- [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
  filters the long-format enriched table to country or US-state rows.
  Released from 2025-09-15 onwards.

### Analysis

- [`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md)
  produces a release-on-release diff of the same metric across two AEI
  snapshots, returning shared keys plus `value_a`, `value_b`, `delta`,
  and `pct_change`.
- [`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)
  is a generic merge helper that preserves the `aei_tbl` class and
  provenance metadata. Use it to splice the AEI to your own data on a
  shared key (country code, occupational identifier, cluster name,
  etc.). Supports left, inner, and full joins.
- [`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md)
  computes the Herfindahl-Hirschman Index, top-N concentration ratios
  (CR4 by default), and Shannon entropy on a vector of usage shares.
  Auto-detects the share column and supports per-group computation.

### Reproducibility

- [`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
  returns a citation in plain text, BibTeX, or `bibentry` form,
  including the methodological source paper of Handa et al.
  2025. by default.
- [`aei_cache_info()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_info.md),
  [`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md),
  and
  [`aei_cache_dir()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_dir.md)
  manage the local data cache.

### S3 class

- `aei_tbl` class with `print`, `summary`, and `[` methods that preserve
  the `aei_query` provenance attribute (release id, source URL, fetch
  timestamp) across subsetting.
