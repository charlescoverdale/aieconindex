# Documented breaks in the versioned monthly panel

Lists the months in which Anthropic documents a change in how a source
of the versioned monthly panel was sampled or scoped, so that a
month-on-month change is not read as a change in usage when it partly
reflects a change in measurement. The dates suit plot shading; for
regression dummies see
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md).

## Usage

``` r
aei_breaks(version = "latest", source = NULL, month = NULL)
```

## Arguments

- version:

  A version such as `"v1.0"`, or `"latest"` (the default).

- source:

  Optional source to keep: `"claude_ai"`, `"claude_code"`, or
  `"1p_api"`. `NULL` (the default) returns all.

- month:

  Optional months, as in
  [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md):
  only changes within their range are returned. Pass the `date_start`
  column of a panel to get the changes that fall inside it.

## Value

An
[aei_tbl](https://charlescoverdale.github.io/aieconindex/reference/aei_tbl.md)
with columns `version`, `source`, `date_start`, `date_end` (both
`Date`), `type`, `field`, `label`, and `note`.

## Details

Each row is one documented change. `type` is one of:

- `"break"`: sampling or scope changed from that month on.

- `"partial"`: the series, or part of it, starts partway through that
  month.

- `"caveat"`: values for that month are affected (for example by lower
  geolocation coverage) without a lasting change.

- `"reissued"`: the month was rebuilt in this version, so its values
  differ from an earlier release. This matters only when comparing with
  the dated releases.

For `v1.0` the changes are: lower geolocation coverage in April and May
2024 (`claude_ai`); a new `claude_ai` sampling method and classifier
transcript format in April 2026, when `claude_code`, `1p_api` and the
Cowork share of `claude_ai` also begin partway through the month; April
and May 2026 re-issued for `claude_ai`; automated background calls
dropped from `1p_api` in August 2026; long-running sessions added to
Cowork and `claude_code` in September 2026; and chat and Cowork sampled
together from October 2026.

The table is transcribed from the version README ("Changelog" and "Known
Issues and Limitations") and bundled with the package. For a version
published after this package was built, the function returns no rows and
says so; read that version's README with
`aei_download(version, "README.md")`.

`date_start` is the first day of the affected month and `date_end` the
first day of the next, matching
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).
Draw a lasting break as a vertical line at `date_start`, and shade
one-off months from `date_start` to `date_end`.

## See also

Other analysis:
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md),
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md),
[`aei_compare()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare.md),
[`aei_compare_months()`](https://charlescoverdale.github.io/aieconindex/reference/aei_compare_months.md),
[`aei_concentration()`](https://charlescoverdale.github.io/aieconindex/reference/aei_concentration.md),
[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)

## Examples

``` r
aei_breaks("v1.0")
aei_breaks("v1.0", source = "claude_ai", month = c("2026-06", "2026-10"))
```
