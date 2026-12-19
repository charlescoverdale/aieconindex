# aieconindex: Access the Anthropic Economic Index dataset

Provides clean, tidy access to the Anthropic Economic Index (AEI)
dataset hosted on Hugging Face. Functions list available releases, read
the versioned monthly panel
([`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md))
with releases pinned and downloads verified, list documented breaks in
sample and method
([`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md),
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)),
fetch the dated releases' raw and enriched usage tables, task
statements, request hierarchies and country-level breakdowns, and fetch
the labor market and robot exposure tables. Data is cached locally for
subsequent calls.

## Details

The Anthropic Economic Index is released by Anthropic under Creative
Commons Attribution 4.0 International (CC-BY-4.0). When using this
package to retrieve or redistribute that data, attribution to Anthropic
is required. See
[`aei_cite()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cite.md)
for citation strings.

This product uses the Anthropic Economic Index data but is not endorsed
or certified by Anthropic.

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

U.S. Bureau of Labor Statistics. Standard Occupational Classification
(SOC) System.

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
