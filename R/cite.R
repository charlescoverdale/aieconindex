#' Citation strings for the Anthropic Economic Index
#'
#' Returns a citation for the index as a whole, for one dated release or
#' for one release of the monthly series, in the format asked for. The
#' index is published under Creative Commons Attribution 4.0
#' International (CC BY 4.0), which requires attribution.
#'
#' @details
#' **A dated release** gives an entry for the data on Hugging Face and one
#' for the report that came with it, with the authors and title that
#' Anthropic's data card gives. The first release came with the paper by
#' Handa et al. (2025), so its report is that paper. The entry for the data
#' is this package's own wording: Anthropic gives citations for the
#' reports and not for the files of a dated release.
#'
#' **A release of the monthly series** gives the entry in the form that
#' Anthropic's data card gives. Pass the version and release as
#' [aei_panel()] records them, `attr(x, "aei_query")$release` (for example
#' `"v1.0 release-2026-10"`), to cite the release read. A version alone
#' (`"v1.0"`) cites the newest release of it that this package knows.
#'
#' With `method = TRUE` (the default) the paper that introduced the index,
#' Handa et al. (2025), is added.
#'
#' @param release A release identifier, or `"all"` (the default) to cite
#'   the project rather than a specific release.
#' @param format One of `"text"`, `"bibtex"`, or `"bibentry"`.
#' @param method Logical. If `TRUE` (the default), add the paper that
#'   introduced the index (Handa et al. 2025). Set to `FALSE` to leave it
#'   out.
#'
#' @references
#' Handa, K., Tamkin, A., McCain, M., Huang, S., Durmus, E., Heck, S.,
#' Mueller, J., Hong, J., Ritchie, S., Belonax, T., Troy, K. K.,
#' Amodei, D., Kaplan, J., Clark, J., and Ganguli, D. (2025). Which
#' Economic Tasks are Performed with AI? Evidence from Millions of
#' Claude Conversations. arXiv:2503.04761. \url{https://arxiv.org/abs/2503.04761}
#'
#' Anthropic's citations for each release:
#' \url{https://huggingface.co/datasets/Anthropic/EconomicIndex}
#'
#' @return One character string for `"text"` and `"bibtex"`, with a blank
#'   line between entries; a `bibentry` object with one or more entries for
#'   `"bibentry"`.
#'
#' @family reproducibility
#' @export
#' @examples
#' cat(aei_cite("2025-09-15"))
#' cat(aei_cite("2026-03-24", format = "bibtex", method = FALSE))
#' aei_cite("2025-02-10", format = "bibentry")
#' cat(aei_cite("v1.0 release-2026-10", format = "bibtex", method = FALSE))
aei_cite <- function(release = "all",
                     format = c("text", "bibtex", "bibentry"),
                     method = TRUE) {
  format <- match.arg(format)
  if (length(release) != 1L || is.na(release)) {
    cli::cli_abort("{.arg release} must be a single release, or {.val all}.")
  }
  entries <- .aei_cite_entries(release)
  if (isTRUE(method)) entries <- c(entries, list(.aei_handa))
  entries <- entries[!duplicated(vapply(entries, function(e) e$key, ""))]
  switch(format,
    text     = paste(vapply(entries, .aei_cite_text, ""), collapse = "\n\n"),
    bibtex   = paste(vapply(entries, .aei_cite_bibtex, ""), collapse = "\n\n"),
    bibentry = do.call(c, lapply(entries, .aei_cite_bibentry))
  )
}

# The entries for one release, without the method paper.
.aei_cite_entries <- function(release) {
  if (identical(release, "all")) {
    return(list(list(
      key = "aei", author = "{Anthropic}", year = "2025",
      title = "The Anthropic Economic Index",
      note = "Hugging Face dataset. CC BY 4.0.",
      url = .aei_hf_base
    )))
  }
  version_form <- "^(v\\d+\\.\\d+)([ /]release-(\\d{4}-\\d{2}))?$"
  if (is.character(release) && grepl(version_form, release)) {
    version <- sub(version_form, "\\1", release)
    month <- sub(version_form, "\\3", release)
    known <- .aei_known_versions[.aei_known_versions$version == version, ]
    if (!nzchar(month)) {
      if (nrow(known) == 0L) {
        cli::cli_abort("No release of {.val {version}} is known to this version of the package; pass one, such as {.val {paste(version, 'release-2026-10')}}.")
      }
      month <- max(known$release)
    }
    row <- known[known$release == month, ]
    # The year of publication, about 45 days after the month ends
    year <- if (nrow(row)) format(row$published[1L], "%Y")
            else format(as.Date(paste0(month, "-01")) + 75, "%Y")
    return(list(list(
      key = sprintf("aei-release-%s-%s", month, version),
      author = "{Anthropic}", year = year,
      title = sprintf("Anthropic Economic Index data (release-%s, %s)", month, version),
      note = "CC BY 4.0.", url = "https://www.anthropic.com/economic-index"
    )))
  }
  release_id <- .aei_resolve_release(release)
  date <- sub("^release_", "", release_id)
  out <- list(list(
    key = paste0("aei_", date), author = "{Anthropic}",
    year = substr(date, 1L, 4L),
    title = sprintf("Anthropic Economic Index data, release of %s", gsub("_", "-", date)),
    note = "Hugging Face dataset. CC BY 4.0.",
    url = paste0(.aei_hf_base, "/tree/main/", release_id)
  ))
  c(out, .aei_reports[names(.aei_reports) == release_id])
}

# The paper that introduced the index and came with the first release.
.aei_handa <- list(
  key = "handa2025economic",
  author = c("Kunal Handa", "Alex Tamkin", "Miles McCain", "Saffron Huang",
             "Esin Durmus", "Sarah Heck", "Jared Mueller", "Jerry Hong",
             "Stuart Ritchie", "Tim Belonax", "Kevin K. Troy", "Dario Amodei",
             "Jared Kaplan", "Jack Clark", "Deep Ganguli"),
  year = "2025",
  title = "Which Economic Tasks are Performed with AI? Evidence from Millions of Claude Conversations",
  note = "arXiv:2503.04761", url = "https://arxiv.org/abs/2503.04761"
)

# The report that came with each dated release: authors, titles and
# addresses as given on the data card
# (https://huggingface.co/datasets/Anthropic/EconomicIndex, checked
# 2026-12-27). For the second release the data card gives Handa et al.
# (2025) again; the entry here is for the report page that came with it.
.aei_reports <- list(
  release_2025_02_10 = .aei_handa,
  release_2025_03_27 = list(
    key = "anthropic2025aeiv2", author = "{Anthropic}", year = "2025",
    title = "Anthropic Economic Index: Insights from Claude 3.7 Sonnet",
    url = "https://www.anthropic.com/news/anthropic-economic-index-insights-from-claude-sonnet-3-7"
  ),
  release_2025_09_15 = list(
    key = "appelmccrorytamkin2025geoapi", year = "2025",
    author = c("Ruth Appel", "Peter McCrory", "Alex Tamkin", "Michael Stern",
               "Miles McCain", "Tyler Neylon"),
    title = "Anthropic Economic Index Report: Uneven Geographic and Enterprise AI Adoption",
    url = "https://www.anthropic.com/research/anthropic-economic-index-september-2025-report"
  ),
  release_2026_01_15 = list(
    key = "anthropic2026aeiv4", year = "2026",
    author = c("Ruth Appel", "Maxim Massenkoff", "Peter McCrory", "Miles McCain",
               "Ryan Heller", "Tyler Neylon", "Alex Tamkin"),
    title = "Anthropic Economic Index report: economic primitives",
    url = "https://www.anthropic.com/research/anthropic-economic-index-january-2026-report"
  ),
  release_2026_03_24 = list(
    key = "anthropic2026aeiv5", year = "2026",
    author = c("Maxim Massenkoff", "Eva Lyubich", "Peter McCrory", "Ruth Appel",
               "Ryan Heller"),
    title = "Anthropic Economic Index report: Learning curves",
    url = "https://www.anthropic.com/research/economic-index-march-2026-report"
  ),
  release_2026_06_26 = list(
    key = "anthropic2026aeiv6", year = "2026",
    author = c("Maxim Massenkoff", "Eva Lyubich", "Szymon Sacher", "Zoe Hitzig",
               "Shaoyi Zhang", "Ryan Heller", "Peter McCrory"),
    title = "Anthropic Economic Index report: Cadences",
    url = "https://www.anthropic.com/research/economic-index-june-2026-report"
  )
)

.aei_cite_text <- function(e) {
  who <- gsub("[{}]", "", e$author)
  if (length(who) > 3L) who <- c(who[1L], "et al.")
  who <- if (length(who) == 2L && who[2L] == "et al.") paste(who, collapse = " ")
         else paste(who, collapse = ", ")
  stop_after <- function(x) if (grepl("[.?!]$", x)) x else paste0(x, ".")
  paste(c(sprintf("%s (%s).", who, e$year), stop_after(e$title),
          if (!is.null(e$note)) stop_after(e$note), e$url), collapse = " ")
}

.aei_cite_bibtex <- function(e) {
  fields <- c(author = paste(e$author, collapse = " and "), title = e$title,
              year = e$year, note = e$note, url = e$url)
  paste0("@misc{", e$key, ",\n",
         paste0("  ", names(fields), " = {", fields, "}", collapse = ",\n"),
         "\n}")
}

.aei_cite_bibentry <- function(e) {
  person <- function(name) {
    if (grepl("^\\{", name)) return(utils::person(family = gsub("[{}]", "", name)))
    parts <- strsplit(name, " ")[[1L]]
    utils::person(given = parts[-length(parts)], family = parts[length(parts)])
  }
  args <- list(bibtype = "Misc", key = e$key, title = e$title,
               author = do.call(c, lapply(e$author, person)),
               year = e$year, url = e$url)
  if (!is.null(e$note)) args$note <- e$note
  do.call(utils::bibentry, args)
}
