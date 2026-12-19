# Citation strings for the Anthropic Economic Index

Returns a citation for either the Anthropic Economic Index project as a
whole or a specific release, in the requested format. The Anthropic
Economic Index data is released under Creative Commons Attribution 4.0
International (CC-BY-4.0); attribution is required when redistributing
the data.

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

  Logical. If `TRUE` (the default), include the methodological source
  paper (Handa et al. 2025) in the BibTeX or bibentry output. Set to
  `FALSE` to return the dataset citation only.

## Value

A character vector for `"text"` and `"bibtex"`; a `bibentry` object
(possibly with multiple entries) for `"bibentry"`.

## Details

For `release = "all"` (the default), the citation refers to the
methodological source paper: Handa, K. et al. (2025), "Which Economic
Tasks are Performed with AI? Evidence from Millions of Claude
Conversations" (arXiv:2503.04761). For a specific release, the citation
refers to the dataset snapshot at that release on Hugging Face, with the
headline model and the Anthropic report PDF included when one is
bundled.

For the versioned monthly series, pass the version and release as
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
records them, `attr(x, "aei_query")$release` (for example
`"v1.0 release-2026-10"`), to cite the release read, in the form
Anthropic's version README gives. A version alone (`"v1.0"`) cites the
newest release of it bundled with the package.

Hugging Face datasets do not currently issue DOIs by default; the `url`
field is the stable Hugging Face path. The methodological source paper
is on arXiv and has a permanent identifier (arXiv:2503.04761).

## References

Handa, K., Tamkin, A., McCain, M., Huang, S., Durmus, E., Heck, S.,
Mueller, J., Hong, J., Ritchie, S., Belonax, T., Troy, K. K., Amodei,
D., Kaplan, J., Clark, J., and Ganguli, D. (2025). Which Economic Tasks
are Performed with AI? Evidence from Millions of Claude Conversations.
arXiv:2503.04761. <https://arxiv.org/abs/2503.04761>

Tamkin, A. et al. (2024). Clio: Privacy-Preserving Insights into
Real-World AI Use. arXiv:2412.13678. <https://arxiv.org/abs/2412.13678>

## Examples

``` r
aei_cite()
aei_cite("2026-03-24", format = "bibtex")
aei_cite("2025-09-15", format = "bibentry")
aei_cite(format = "text", method = FALSE)
aei_cite("v1.0 release-2026-10", format = "bibtex", method = FALSE)
```
