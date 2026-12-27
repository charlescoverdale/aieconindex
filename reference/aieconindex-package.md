# aieconindex: Access the Anthropic Economic Index dataset

Reads the Anthropic Economic Index (AEI), published on Hugging Face,
into data frames. Start with
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
for the monthly series, from April 2024, and
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md)
for the months where its measurement changed.
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
and
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md)
read the dated releases of 2025 and 2026, and
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
lists how they differ.
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md)
and
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md)
read the exposure scores. Files are kept in a local cache.

## Details

The Anthropic Economic Index is released by Anthropic under Creative
Commons Attribution 4.0 International (CC BY 4.0), which requires
attribution to Anthropic when the data are used or passed on. See
[`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
for citation strings. This package is not affiliated with or endorsed by
Anthropic.

Task and occupation names come from the O\*NET Database of the U.S.
Department of Labor, Employment and Training Administration (USDOL/ETA),
used under the CC BY 4.0 licence. O\*NET is a trademark of USDOL/ETA.
Anthropic has modified some of this information, and USDOL/ETA has not
approved, endorsed or tested the modifications.

## References

Handa, K., Tamkin, A., McCain, M., Huang, S., Durmus, E., Heck, S.,
Mueller, J., Hong, J., Ritchie, S., Belonax, T., Troy, K. K., Amodei,
D., Kaplan, J., Clark, J., and Ganguli, D. (2025). Which Economic Tasks
are Performed with AI? Evidence from Millions of Claude Conversations.
arXiv:2503.04761. <https://arxiv.org/abs/2503.04761>

Tamkin, A. et al. (2024). Clio: Privacy-Preserving Insights into
Real-World AI Use. arXiv:2412.13678. <https://arxiv.org/abs/2412.13678>

U.S. Department of Labor, Employment and Training Administration. O\*NET
Database. <https://www.onetonline.org/>

## See also

Useful links:

- <https://github.com/charlescoverdale/aieconindex>

- <https://charlescoverdale.github.io/aieconindex/>

- Report bugs at
  <https://github.com/charlescoverdale/aieconindex/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153))

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153))
