#' aieconindex: read the Anthropic Economic Index
#'
#' The Anthropic Economic Index says what people use Claude for: which tasks
#' and occupations, in which countries, and how far they hand the work over.
#' [aei_releases()] lists what has been published. [aei_panel()] reads the
#' monthly series, from April 2024. [aei_index()] and [aei_geography()] read
#' the dated releases of 2025 and 2026. [aei_download()] reads any other
#' file. [aei_comparability()] lists what changed in how the data are
#' measured. Files are kept on your computer after the first download: see
#' [aei_cache_clear()].
#'
#' The Anthropic Economic Index is released by Anthropic under
#' Creative Commons Attribution 4.0 International (CC BY 4.0), which
#' requires attribution to Anthropic when the data are used or passed on.
#' `citation("aieconindex")` gives a reference for the data and for the
#' package. This package is not affiliated with or endorsed by Anthropic.
#'
#' The data include information from the O&ast;NET 20.1, 27.2, 29.3 and 30.2
#' Databases by the U.S. Department of Labor, Employment and Training
#' Administration (USDOL/ETA), used under the CC BY 4.0 licence. O&ast;NET® is a
#' trademark of USDOL/ETA. Anthropic has modified all or some of this
#' information. USDOL/ETA has not approved, endorsed, or tested these
#' modifications.
#'
#' @references
#' Handa, K., Tamkin, A., McCain, M., Huang, S., Durmus, E., Heck, S.,
#' Mueller, J., Hong, J., Ritchie, S., Belonax, T., Troy, K. K.,
#' Amodei, D., Kaplan, J., Clark, J., and Ganguli, D. (2025). Which
#' Economic Tasks are Performed with AI? Evidence from Millions of
#' Claude Conversations. arXiv:2503.04761.
#' \url{https://arxiv.org/abs/2503.04761}
#'
#' Tamkin, A. et al. (2024). Clio: Privacy-Preserving Insights into
#' Real-World AI Use. arXiv:2412.13678.
#' \url{https://arxiv.org/abs/2412.13678}
#'
#' U.S. Department of Labor, Employment and Training Administration.
#' O&ast;NET Database. \url{https://www.onetonline.org/}
#'
#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only suggests
#' @importFrom rlang abort %||%
NULL
