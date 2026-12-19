# aieconindex (development version)

* New `aei_comparability()` lists the documented sample and method
  breaks between releases, so that cross-release changes are not read
  as changes in usage when they partly reflect a change in what was
  sampled. It checks the plans sampled (Max-plan conversations are in
  the `claude_ai` data by 2026-03-24 and absent from 2025-09-15; for
  2026-01-15 the data documentation says Free and Pro while the
  January 2026 report says Free, Pro and Max, so both transitions are
  flagged as `"conflicting"`), the classifier model (Claude Sonnet 4
  to Sonnet 4.5 between 2025-09-15 and 2026-01-15), the products sampled (Cowork
  from 2026-06-26), the sample window (one week up to 2026-03-24,
  calendar months from 2026-06-26), the rule that suppresses small
  geographies, the API traffic scope, and the file schema. With more
  than two releases it checks each adjacent pair, the breaks that
  matter for a panel. Fields the release documentation does not state
  are reported as `"undocumented"` rather than assumed unchanged.
  Thanks to Utku Kosman, whose cross-country convergence analysis
  raised the Max-plan break and the conflicting sources.
* `aei_compare()` previously returned deltas between releases with no
  indication that the samples differed, including in its own example
  (2025-09-15 vs 2026-03-24, which spans the Max-plan entry). It now
  prints a message of class `aei_comparability_message` when the two
  releases differ, and stores the flags in
  `attr(x, "aei_query")$comparability`; `print()` shows the flag count.
* `aei_releases()` returns the comparability fields (`claude_ai_plans`,
  `claude_ai_products`, `sample_window`, `min_obs_rule`, `api_scope`,
  `classifier_model`)
  alongside the existing metadata.
* New vignette section, "Comparing across releases".

# aieconindex 0.2.2

* `aei_labor_market()` works again. On 2026-12-16 Anthropic moved the
  labour market tables on Hugging Face into dated vintage folders, so
  every call in 0.2.1 failed with "File not found on Hugging Face". The
  function now reads the `2026_03/` folder, whose files are
  byte-identical to the ones 0.2.1 read, so results are unchanged.

# aieconindex 0.2.1

* An HTTP error status from Hugging Face (for example a 404 for a
  release path that does not exist, or a 403) is now reported with its
  status code and URL. Previously `req_perform()` raised on any 4xx
  inside a catch-all handler, so `aei_files()` told users to check
  their internet connection when the server had in fact answered, and the dedicated
  404 messages were unreachable. A failed download no longer leaves a
  partial file in the cache.
* HTTP requests now time out. httr2 sets no transfer timeout, so a
  Hugging Face server that accepted the connection and then stalled
  would hang the R session indefinitely. Requests now abort if
  connecting takes over 20 seconds or the transfer stalls for 60
  seconds, and the stall is reported as a normal download error. Slow
  but progressing downloads of large files are unaffected.

# aieconindex 0.2.0

Support for the 2026-06-26 release and its new monthly-aggregate
schema, plus a live fallback so releases published after a package
version was built remain reachable.

## New release support

* Bundled metadata now includes `release_2026_06_26` (April and May
  2026 data, monthly cadence, Artifacts metrics, "Cadences" report).
* `aei_index()` recognises the monthly filename convention
  (`aei_<source>_<date>.csv`; the raw/enriched variant was dropped
  from filenames) and the new monthly schema. The `variant` argument
  is ignored for monthly releases. If a release breaks the filename
  convention expected for its epoch, the other epoch's pattern is
  tried before erroring.
* `aei_geography()` understands the monthly schema's `geo_level`
  column and ISO 3166-2 subregion codes, gains a `"subregion"` level,
  maps `"state_us"` onto US subregions (`geo_id` starting `"US-"`)
  for monthly releases, and now defaults to `release = "latest"`.
* `aei_compare()` chooses its default join keys from the schema the
  two releases share (`by = NULL` is the new default) and filters
  monthly releases, which can ship several calendar months in one
  file, to their most recent `date_start` window before joining.

## Live release resolution

* Release resolution (`"latest"`, ids, and dates) now falls back to
  the live Hugging Face directory listing when an identifier is not in
  the bundled table, so releases published after this package version
  was built resolve instead of erroring. The listing is fetched at
  most once per session; offline use degrades to the bundled list.
* `aei_index()` reports the file size before starting a download
  larger than 50 MB (the monthly usage CSVs exceed 200 MB).

## New functions

* `aei_labor_market()` fetches the standalone `labor_market_impacts`
  tables (`"job_exposure"`, `"task_penetration"`) that Anthropic
  publishes alongside the dated releases.

## Fixes

* `aei_concentration()` documentation claimed the input scale was
  detected automatically; it is not, and the docs now describe the
  actual behaviour. A new `rescale` argument normalises shares to
  percentages summing to 100 before computing HHI and CR_n, for use
  on filtered subsets whose shares no longer total 100.
* `aei_cite()` and `aei_releases()` now carry a report URL for the
  2026-03-24 release (previously `NA`).

# aieconindex 0.1.1

CRAN maintenance release addressing a check-system issue raised by the
CRAN team on 2026-05-31.

* The `\donttest{}` example for `aei_link()` fetched a release file into
  the persistent user cache (`tools::R_user_dir()`) rather than a
  temporary directory, so it left data behind on the CRAN check
  machines. The example now redirects the cache to `tempdir()`, matching
  every other example in the package.
* `aei_cache_dir()` now redirects to a session-temporary directory when
  it detects an `R CMD check` run, so the package cannot write to
  persistent storage during checks even if an example, test, or vignette
  omits the redirect.
* Removed the `bls.gov/soc/` reference link from the help page and
  README. The page returns HTTP 403 to automated URL checkers; the
  Standard Occupational Classification is still cited by name.

# aieconindex 0.1.0

Initial release.

## Discovery and download

* `aei_releases()` lists available Anthropic Economic Index releases on
  Hugging Face, blending bundled metadata with a live listing.
* `aei_files()` returns the recursive file tree of a release.
* `aei_index()` fetches the canonical usage CSV for a release, handling
  the wide-to-long schema change between the 2025-03-27 and 2025-09-15
  releases automatically.
* `aei_download()` is the lower-level escape hatch for fetching any
  file from a release by path.

## Structured access

* `aei_clusters()` returns the request-hierarchy tree (Clio output) as
  a parsed nested list. Released from 2025-09-15 onwards.
* `aei_tasks()` returns the bundled O*NET task statements (released
  with the 2025-03-27 snapshot).
* `aei_geography()` filters the long-format enriched table to country
  or US-state rows. Released from 2025-09-15 onwards.

## Analysis

* `aei_compare()` produces a release-on-release diff of the same metric
  across two AEI snapshots, returning shared keys plus `value_a`,
  `value_b`, `delta`, and `pct_change`.
* `aei_link()` is a generic merge helper that preserves the `aei_tbl`
  class and provenance metadata. Use it to splice the AEI to your own
  data on a shared key (country code, occupational identifier, cluster
  name, etc.). Supports left, inner, and full joins.
* `aei_concentration()` computes the Herfindahl-Hirschman Index, top-N
  concentration ratios (CR4 by default), and Shannon entropy on a
  vector of usage shares. Auto-detects the share column and supports
  per-group computation.

## Reproducibility

* `aei_cite()` returns a citation in plain text, BibTeX, or `bibentry`
  form, including the methodological source paper of Handa et al.
  (2025) by default.
* `aei_cache_info()`, `aei_cache_clear()`, and `aei_cache_dir()` manage
  the local data cache.

## S3 class

* `aei_tbl` class with `print`, `summary`, and `[` methods that
  preserve the `aei_query` provenance attribute (release id, source
  URL, fetch timestamp) across subsetting.
