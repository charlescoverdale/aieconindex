# Changelog

## aieconindex (development version)

Planned as 0.3.0. Support for the versioned monthly releases Anthropic
began publishing on 2026-12-15, and for the new robot exposure and
labour market tables.

### The versioned monthly panel

- New
  [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
  reads the versioned monthly series (`v1.0` onwards: monthly from April
  2024 for `claude_ai`, from April 2026 for `claude_code` and `1p_api`,
  every month in each release). It filters by `geo_id`, `geo_level`,
  `category_name`, `hierarchy_level`, `metric_id` and `month` while
  reading, so one country’s series no longer means holding a 1.9 GB file
  in memory. With the ‘arrow’ package installed it downloads Hugging
  Face’s Parquet conversion (about 400 MB for `claude_ai`) instead of
  the CSV; otherwise it reads the CSV in chunks. Both return the same
  table.
- `version` and `release` can be pinned
  (`version = "v1.0", release = "2026-10"`). Anthropic updates a version
  directory in place each month, so a pinned release is read from the
  Hugging Face commit that published it and stays reproducible after the
  directory moves on.
- Every download is verified before use: CSVs against the SHA-256 in the
  release manifest, Parquet shards against Hugging Face’s SHA-256 and
  their row count against the manifest, so a conversion that has not
  caught up with a new release is never read. Partial downloads are
  never mistaken for cached files.
- The manifest and commit of release-2026-10 (`v1.0`, data through
  2026-10-31) are bundled, so that release can be pinned and verified
  offline.
  [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
  lists `v1.0` alongside the dated releases, and `aei_files("v1.0")` and
  `aei_download("v1.0", ...)` work.
- [`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
  cites a versioned release in the form of Anthropic’s version README:
  pass `attr(x, "aei_query")$release` from a panel
  (`"v1.0 release-2026-10"`).
- New
  [`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md)
  diffs two months of the panel.
- New
  [`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md)
  returns the changes in measurement Anthropic documents within the
  series (April 2026 `claude_ai` sampling method; August 2026 `1p_api`
  background calls; September 2026 long-running sessions; October 2026
  chat and Cowork sampled together; partial months when sources begin;
  lower geolocation coverage in April and May 2024; April and May 2026
  re-issued) as dates for plot shading. New
  [`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md)
  adds them to a panel as step and pulse dummies for regressions.
  [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
  and
  [`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md)
  message when the months read include one.

### Comparability

- New
  [`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
  lists the documented sample and method breaks between releases, so
  that cross-release changes are not read as changes in usage when they
  partly reflect a change in what was sampled. It checks the plans
  sampled (Max-plan conversations are in the `claude_ai` data by
  2026-03-24 and absent from 2025-09-15; for 2026-01-15 the data
  documentation says Free and Pro while the January 2026 report says
  Free, Pro and Max, so both transitions are flagged as
  `"conflicting"`), the classifier model (Claude Sonnet 4 to Sonnet 4.5
  between 2025-09-15 and 2026-01-15), the products sampled (Cowork from
  2026-06-26), the sample window (one week up to 2026-03-24, calendar
  months from 2026-06-26), the rule that suppresses small geographies,
  the API traffic scope, and the file schema. With more than two
  releases it checks each adjacent pair, the breaks that matter for a
  panel. Fields the release documentation does not state are reported as
  `"undocumented"` rather than assumed unchanged. Thanks to Utku Kosman,
  whose cross-country convergence analysis raised the Max-plan break and
  the conflicting sources.
- [`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md)
  previously returned deltas between releases with no indication that
  the samples differed, including in its own example (2025-09-15 vs
  2026-03-24, which spans the Max-plan entry). It now prints a message
  of class `aei_comparability_message` when the two releases differ, and
  stores the flags in `attr(x, "aei_query")$comparability`;
  [`print()`](https://rdrr.io/r/base/print.html) shows the flag count.
- [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md)
  returns the comparability fields (`claude_ai_plans`,
  `claude_ai_products`, `sample_window`, `min_obs_rule`, `api_scope`,
  `classifier_model`) alongside the existing metadata.
- [`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
  also covers the versioned series. Between a dated release and `v1.0`
  it flags the change of series (Anthropic states that the dated
  releases are not directly comparable with it, and `v1.0` re-issues
  April and May 2026) and schema; `v1.0`’s classifier (Claude Sonnet
  4.6) is recorded. With `months =` it checks months of a version
  against each other using the same documented breaks as
  [`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
  for `claude_code` as well as `claude_ai` and `1p_api`.
- New vignette section, “Comparing across releases”.

### Labour market and robot exposure

- [`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
  gains `vintage`. Anthropic split the labour market tables into vintage
  folders on 2026-12-16: `"2026_03"` holds the scores of the March 2026
  report (what 0.2.2 and earlier returned) and `"2026_12"` the scores
  re-merged with an improved O\*NET 20.1 to 27.2 crosswalk, used by the
  December 2026 report. The default, `"latest"`, now reads `"2026_12"`,
  so results change from 0.2.2; pass `vintage = "2026_03"` to keep the
  old scores. The vintage read is recorded in
  `attr(x, "aei_query")$release`.
- New
  [`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md)
  returns that crosswalk
  (`labor_market_impacts/2026_12/task_matches.csv`) with the match type
  for each O\*NET 20.1 occupation-task pair.
- New
  [`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md)
  reads the robot exposure ratings released with “What work can robots
  do?” (2026-09-30): an occupation index (923 occupations) and task
  ratings (18,796 tasks), keyed on O\*NET-SOC 2019 codes.

### Fixes

- [`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md)
  now joins long-format releases on `geo_id`, `geography`, `facet`,
  `level`, `variable` and `cluster_name`. It used `cluster_name`,
  `facet` and `variable` alone, which match many rows in every release
  file since 2025-09-15 (each file carries country, state and global
  rows and repeats clusters across levels), so the join paired each
  value with every geography: `aei_compare("2025-09-15", "2026-03-24")`
  returned 4.8 million rows where 30,170 are true matches, and the
  comparison of 2026-01-15 with 2026-03-24 ran out of memory. Results
  from 0.2.2 and earlier for these releases should be discarded.

### Other changes

- A pkgdown site, at <https://charlescoverdale.github.io/aieconindex/>,
  with a showcase article (“The Economic Index in five charts”) and a
  concepts article (“What observed exposure measures”). The getting
  started vignette is rewritten around the monthly panel and is now
  precomputed, so neither R CMD check nor the site build reads from
  Hugging Face.
- ‘arrow’ (for Parquet) and ‘digest’ (to verify downloads on R before
  4.5.0) are suggested; Imports are unchanged.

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
