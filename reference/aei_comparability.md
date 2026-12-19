# Check whether Anthropic Economic Index releases are comparable

Lists the documented differences in sample and method between releases,
so that a change in a metric across releases is not read as a change in
usage when it partly reflects a change in what was sampled or how.

## Usage

``` r
aei_comparability(
  releases = NULL,
  source = c("claude_ai", "1p_api", "claude_code"),
  months = NULL,
  version = "latest"
)
```

## Arguments

- releases:

  A character vector of two or more release identifiers: dated releases
  (see
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md))
  or versions such as `"v1.0"`. Leave `NULL` when passing `months`.

- source:

  Character. One of `"claude_ai"` (the default), `"1p_api"`, or
  `"claude_code"`. Only the fields that apply to that source are
  checked. `"claude_code"` is in the versioned series only.

- months:

  Months of the versioned monthly series to check against each other, as
  `"YYYY-MM"`, `"YYYY-MM-DD"` or `Date` values.

- version:

  The version `months` refer to: `"v1.0"` or `"latest"` (the default).

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with one row per flagged field and columns `release_a`, `release_b`,
`field`, `label`, `value_a`, `value_b`, `status`, and `note`. Between
releases, `status` is `"differs"`, `"conflicting"`, or `"undocumented"`.
Between months, `release_a` and `release_b` name the version and month
(`"v1.0 2026-05"`), `value_a` and `value_b` are `NA`, and `status` is
the type of change: `"break"`, `"partial"`, `"caveat"`, or `"reissued"`.
A table with zero rows means no documented differences.

## Details

AEI releases are not a consistent time series. Between releases
Anthropic has changed which subscription plans are sampled (Max-plan
conversations are in the `claude_ai` data by the 2026-03-24 release and
absent from 2025-09-15; the sources disagree on 2026-01-15), the model
used to classify conversations, which products are sampled (Cowork from
2026-06-26), the length of the sample window (one week up to 2026-03-24,
calendar months from 2026-06-26), the rule that suppresses small
geographies, and the file schema.

For each pair of releases, the function compares the fields that apply
to `source` and returns one row per field that differs or is
undocumented. With more than two releases, releases are sorted by date
and each adjacent pair is checked, which is the set of breaks that
matter for a panel built from those releases.

A field is `"undocumented"` when the release documentation does not
state it for at least one of the two releases (including releases
published after this package version was built). Undocumented is not the
same as unchanged: check the release's `data_documentation.md` with
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
and
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md).

A field is `"conflicting"` when Anthropic's own sources disagree for at
least one of the releases. The one known case is the 2026-01-15 release:
its data documentation describes the November 2025 Claude.ai sample as
Free and Pro, while the January 2026 report describes the same sample as
Free, Pro and Max. The Max-plan entry therefore falls at either the
2025-09-15 to 2026-01-15 transition or the 2026-01-15 to 2026-03-24 one,
and both are flagged.

The classifier model is the model Anthropic used to assign conversations
to tasks and interaction modes. It is documented for 2025-09-15 (Claude
Sonnet 4), 2026-01-15 (Claude Sonnet 4.5) and the versioned series
`v1.0` (Claude Sonnet 4.6, every month) and not stated for 2026-03-24 or
2026-06-26. It differs from the headline model in
[`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md),
which is not compared.

**The versioned monthly series.** A versioned release such as `"v1.0"`
can be compared with the dated releases. Anthropic states that data from
the dated releases is not directly comparable with the versioned series,
so the `series` field is always flagged between them; `v1.0` also
re-issues April and May 2026 with values that differ from the 2026-06-26
release.

Within a version, pass `months` instead of `releases` to check months of
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
against each other. Months are sorted and each adjacent pair is checked
against the changes Anthropic documents for the version (see
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md)):
for `v1.0`, the new `claude_ai` sampling method in April 2026, `1p_api`
dropping automated background calls in August 2026, long-running Cowork
and `claude_code` sessions added in September 2026, chat and Cowork
sampled together from October 2026, partial months when sources begin,
lower geolocation coverage in April and May 2024, and the re-issued
April and May 2026. A lasting change is flagged for the pair of months
it falls between; a one-off month is flagged for any pair that includes
it.

## See also

Other analysis:
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md),
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
[`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md),
[`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md),
[`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md),
[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)

## Examples

``` r
# Max-plan conversations are in 2026-03-24 but documented as absent
# from 2026-01-15
aei_comparability(c("2026-01-15", "2026-03-24"))

# The breaks in a three-wave country panel
aei_comparability(c("2025-09-15", "2026-01-15", "2026-03-24"))

# The dated June 2026 release against the versioned series
aei_comparability(c("2026-06-26", "v1.0"))

# Months of the versioned series: May against October 2026
aei_comparability(months = c("2026-05", "2026-10"), version = "v1.0")
```
