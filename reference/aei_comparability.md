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
  `"YYYY-MM"`, `"YYYY-MM-DD"` or `Date` values. The series starts in
  April 2024 for `"claude_ai"` and in April 2026 for the other two
  sources.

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
the type of change: `"break"` (from that month on), `"partial"` (a
series, or part of one, starts partway through the month) or `"caveat"`
(that month only). A table with zero rows means no documented
differences.

## Details

The dated releases are not a consistent time series. Between them
Anthropic has changed:

- the plans sampled: Max-plan conversations are in the `claude_ai` data
  by the 2026-03-24 release and absent from 2025-09-15, and the sources
  disagree on 2026-01-15;

- the model that classifies conversations;

- the products sampled: Cowork from 2026-06-26;

- the sample window: a week or so up to 2026-03-24, calendar months from
  2026-06-26;

- which conversations are left out: those not relevant to an occupation
  in 2025-02-10, those flagged by safety checks after that;

- the rule that leaves out small geographies or rare tasks, or how it is
  described;

- the edition of O\*NET whose tasks are used: 20.1 up to 2026-03-24,
  30.2 from 2026-06-26;

- how a conversation is matched to a task: from 2026-06-26 the
  classifier picks one of O\*NET's detailed work activities and then a
  task within it, in place of a tree of tasks made for the purpose, and
  reads much more of each conversation;

- the list of topics that requests are sorted into: a new one in each
  release up to 2026-06-26;

- the total behind the usage index: every conversation in 2025-09-15,
  and only those with a location from 2026-06-26. This alone makes the
  index of every country 16 percent lower in the older release;

- what happens to tasks with too few conversations to publish: from
  2025-09-15 to 2026-03-24 they are in the total, as the row
  `not_classified`, which is larger for smaller places;

- the layout of the files.

For each pair of releases, the function compares the fields that apply
to `source` and returns one row per field that differs or is
undocumented. With more than two releases, releases are sorted by date
and each adjacent pair is checked, which is the set of breaks that
matter for a panel built from those releases.

A field is `"undocumented"` when neither the release's documentation nor
its report states it for at least one of the two releases (including
releases published after this package version was built). Undocumented
is not the same as unchanged: check the release's
`data_documentation.md`, found with
[`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md)
and read with
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md).
The first two releases have no such file, so theirs come from the
reports.

A field is `"conflicting"` when Anthropic's own sources disagree for at
least one of the releases. The one known case is the 2026-01-15 release:
its data documentation describes the November 2025 Claude.ai sample as
Free and Pro, while the January 2026 report describes the same sample as
Free, Pro and Max. The Max-plan entry therefore falls at either the
2025-09-15 to 2026-01-15 transition or the 2026-01-15 to 2026-03-24 one,
and both are flagged.

The classifier model is the model Anthropic used to assign conversations
to tasks and interaction modes. It is documented for 2025-02-10 (Claude
3.5 Sonnet), 2025-03-27 (Claude 3.7 Sonnet), 2025-09-15 (Claude Sonnet
4), 2026-01-15 (Claude Sonnet 4.5) and the versioned series `v1.0`
(Claude Sonnet 4.6, every month) and not stated for 2026-03-24 or
2026-06-26. It is not the `model` column of
[`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md),
the headline model of the report, which is not compared.

The first-party API is covered from 2025-09-15, so earlier releases
cannot be compared for `source = "1p_api"`.

**The versioned monthly series.** A versioned release such as `"v1.0"`
can be compared with the dated releases. Anthropic states that data from
the dated releases is not directly comparable with the versioned series,
so the `series` field is always flagged between them; `v1.0` also
re-issues April and May 2026 with values that differ from the 2026-06-26
release.

Within a version, pass `months` instead of `releases` to check months of
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
against each other. Months are sorted and each adjacent pair is checked
against the changes Anthropic documents for the version. For `v1.0`
these are:

- April and May 2024: fewer conversations could be located, so the
  shares of countries may be too low (`claude_ai`);

- April 2026: a new sampling method and a new format of transcript for
  the classifier (`claude_ai`). The Cowork part of `claude_ai`,
  `claude_code` and `1p_api` begin partway through the month;

- August 2026: some automated background calls left out (`1p_api`);

- September 2026: a subset of long sessions added (Cowork and
  `claude_code`);

- October 2026: chat and Cowork sampled together (`claude_ai`).

A lasting change is flagged for the pair of months it falls between; a
one-off month is flagged for any pair that includes it. The list was
made from the README of the version. There is a warning for months
published since this version of the package was built.

## See also

Other analysis:
[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)

## Examples

``` r
# What changed between two releases
aei_comparability(c("2026-03-24", "2026-06-26"))

# The breaks in a panel of three country releases
aei_comparability(c("2025-09-15", "2026-01-15", "2026-03-24"))

# The dated June 2026 release against the versioned series
aei_comparability(c("2026-06-26", "v1.0"))

# Months of the versioned series: May against October 2026
aei_comparability(months = c("2026-05", "2026-10"), version = "v1.0")
```
