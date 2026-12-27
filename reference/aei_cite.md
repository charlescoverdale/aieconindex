# Citation strings for the Anthropic Economic Index

Returns a citation for the index as a whole, for one dated release or
for one release of the monthly series, in the format asked for. The
index is published under Creative Commons Attribution 4.0 International
(CC BY 4.0), which requires attribution.

## Usage

``` r
aei_cite(
  release = "all",
  format = c("text", "bibtex", "bibentry"),
  method = TRUE
)
```

## Arguments

- release:

  A release identifier, or `"all"` (the default) to cite the project
  rather than a specific release.

- format:

  One of `"text"`, `"bibtex"`, or `"bibentry"`.

- method:

  Logical. If `TRUE` (the default), add the paper that introduced the
  index (Handa et al. 2025). Set to `FALSE` to leave it out.

## Value

One character string for `"text"` and `"bibtex"`, with a blank line
between entries; a `bibentry` object with one or more entries for
`"bibentry"`.

## Details

**A dated release** gives an entry for the data on Hugging Face and one
for the report that came with it, with the authors and title that
Anthropic's data card gives. The first release came with the paper by
Handa et al. (2025), so its report is that paper. The entry for the data
is this package's own wording: Anthropic gives citations for the reports
and not for the files of a dated release.

**A release of the monthly series** gives the entry in the form that
Anthropic's data card gives. Pass the version and release as
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
records them, `attr(x, "aei_query")$release` (for example
`"v1.0 release-2026-10"`), to cite the release read. A version alone
(`"v1.0"`) cites the newest release of it that this package knows.

With `method = TRUE` (the default) the paper that introduced the index,
Handa et al. (2025), is added.

## References

Handa, K., Tamkin, A., McCain, M., Huang, S., Durmus, E., Heck, S.,
Mueller, J., Hong, J., Ritchie, S., Belonax, T., Troy, K. K., Amodei,
D., Kaplan, J., Clark, J., and Ganguli, D. (2025). Which Economic Tasks
are Performed with AI? Evidence from Millions of Claude Conversations.
arXiv:2503.04761. <https://arxiv.org/abs/2503.04761>

Anthropic's citations for each release:
<https://huggingface.co/datasets/Anthropic/EconomicIndex>

## Examples

``` r
cat(aei_cite("2025-09-15"))
cat(aei_cite("2026-03-24", format = "bibtex", method = FALSE))
aei_cite("2025-02-10", format = "bibentry")
cat(aei_cite("v1.0 release-2026-10", format = "bibtex", method = FALSE))
```
