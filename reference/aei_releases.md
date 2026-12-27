# List available Anthropic Economic Index releases

Queries the Hugging Face dataset listing for the Anthropic Economic
Index and returns one row per release, augmented with the headline
Claude model and a short note when the release is recognised. When the
network is unavailable (or `live = FALSE`), the function returns the
bundled list of releases known at package build time.

## Usage

``` r
aei_releases(live = TRUE)
```

## Arguments

- live:

  Logical. If `TRUE` (the default), query Hugging Face for the current
  set of release directories and merge with the bundled metadata. If
  `FALSE`, return the bundled list only.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with columns `release_id`, `release_date`, `model`, `report_url`,
`notes`, and the comparability fields `claude_ai_plans`,
`claude_ai_products`, `sample_window`, `min_obs_rule`, `api_scope`,
`classifier_model`, `onet_version`, and `task_method` (`NA` where
neither the release's documentation nor its report states them). See
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md).

## Details

The dated releases (`release_2025_02_10` to `release_2026_06_26`) are
listed alongside the versioned monthly series (`v1.0`), which Anthropic
updates in place each month and which is read with
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).
A version's `release_date` is the date its first release was published.

## See also

Other release discovery:
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
try(aei_releases())
aei_releases(live = FALSE)
options(op)
# }
```
