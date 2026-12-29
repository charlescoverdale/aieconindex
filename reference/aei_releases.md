# List the releases of the index

Returns one row for each release, newest first, with what is known about
its sample and method. Start here to see what there is.

## Usage

``` r
aei_releases(live = TRUE)
```

## Arguments

- live:

  If `TRUE` (the default), ask Hugging Face which releases there are. If
  that fails there is a warning, and you get the list that comes with
  the package. `FALSE` gives that list without asking.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with columns `release_id`, `release_date`, `model` (the model the report
is about), `report_url`, `notes`, `claude_ai_plans`,
`claude_ai_products`, `sample_window`, `conversation_filter`,
`min_obs_rule`, `api_scope`, `classifier_model`, `onet_version`,
`task_method`, `request_topics`, `usage_index_base` and
`withheld_tasks`. A cell is `NA` where Anthropic does not state it. The
columns from `claude_ai_plans` on are what
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
compares.

## Details

There are two kinds. The dated releases (`release_2025_02_10` to
`release_2026_06_26`) each cover a short period: read them with
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
and
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md).
The monthly series (`v1.0`) covers every month from April 2024 and is
updated each month: read it with
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).
The `release_date` of `v1.0` is the day it first appeared.

The names come from Hugging Face. The other columns were written down
from Anthropic's documentation when this version of the package was
built, so they are `NA` for a release published since.

## See also

Other release discovery:
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)

## Examples

``` r
aei_releases(live = FALSE)[, c("release_id", "sample_window")]
# \donttest{
try(aei_releases())
# }
```
