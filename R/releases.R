#' List the releases of the index
#'
#' Returns one row for each release, newest first, with what is known about
#' its sample and method. Start here to see what there is.
#'
#' There are two kinds. The dated releases (`release_2025_02_10` to
#' `release_2026_06_26`) each cover a short period: read them with
#' [aei_index()] and [aei_geography()]. The monthly series (`v1.0`) covers
#' every month from April 2024 and is updated each month: read it with
#' [aei_panel()]. The `release_date` of `v1.0` is the day it first appeared.
#'
#' The names come from Hugging Face. The other columns were written down
#' from Anthropic's documentation when this version of the package was built,
#' so they are `NA` for a release published since.
#'
#' @param live If `TRUE` (the default), ask Hugging Face which releases there
#'   are. If that fails there is a warning, and you get the list that comes
#'   with the package. `FALSE` gives that list without asking.
#'
#' @return An [aei_tbl] with columns `release_id`, `release_date`,
#'   `model` (the model the report is about), `report_url`, `notes`,
#'   `claude_ai_plans`, `claude_ai_products`, `sample_window`,
#'   `conversation_filter`, `min_obs_rule`, `api_scope`,
#'   `classifier_model`, `onet_version`, `task_method`, `request_topics`,
#'   `usage_index_base` and `withheld_tasks`. A cell is `NA` where Anthropic does
#'   not state it. The
#'   columns from `claude_ai_plans` on are what [aei_comparability()]
#'   compares.
#'
#' @family release discovery
#' @export
#' @examples
#' aei_releases(live = FALSE)[, c("release_id", "sample_window")]
#' \donttest{
#' try(aei_releases())
#' }
aei_releases <- function(live = TRUE) {
  .aei_flag(live, "live")
  bundled <- .aei_known_releases
  dated <- versions <- character(0L)
  if (live) {
    listing <- tryCatch(.aei_hf_list(""), aei_error_source = function(e) {
      cli::cli_warn(c(
        "Hugging Face could not be read, so this is the list that comes with the package. There may be newer releases.",
        "x" = "{(.aei_first_line(e))}"
      ), class = "aei_warning_bundled")
      NULL
    })
    if (!is.null(listing)) {
      .aei_live_cache$root <- listing
      dated <- .aei_live_release_ids()
      versions <- .aei_live_versions()
      if (length(dated) == 0L) {
        cli::cli_warn(c(
          "No releases were found on Hugging Face, so this is the list that comes with the package.",
          "i" = "The names of the folders may have changed. See {.url {(.aei_hf_base)}}."
        ), class = "aei_warning_bundled")
      }
    }
  }
  from_live <- length(dated) > 0L
  out <- if (from_live) {
    rows <- bundled[match(dated, bundled$release_id), , drop = FALSE]
    rows$release_id <- dated
    rows$release_date <- .aei_release_id_date(dated)
    rows$model[is.na(rows$model)] <- "(unknown)"
    rows$notes[is.na(rows$notes)] <- "(metadata not bundled in this aieconindex version)"
    rows
  } else {
    bundled
  }
  out <- rbind(.aei_version_rows(out, versions),
               out[order(out$release_date, decreasing = TRUE), , drop = FALSE])
  rownames(out) <- NULL
  new_aei_tbl(out, list(
    endpoint   = "releases",
    source_url = if (from_live) .aei_api_base else NA_character_,
    fetched_at = Sys.time()
  ))
}

# One aei_releases() row per versioned release: the newest bundled
# release of each bundled version, plus any version found on Hugging
# Face that this package version does not know.
.aei_version_rows <- function(template, live_versions = character(0L)) {
  kv <- .aei_known_versions
  kv <- kv[order(kv$version, kv$release, decreasing = TRUE), , drop = FALSE]
  kv <- kv[!duplicated(kv$version), , drop = FALSE]
  extra <- setdiff(live_versions, kv$version)
  ids <- c(extra, kv$version)
  rows <- template[rep(NA_integer_, length(ids)), , drop = FALSE]
  rows$release_id <- ids
  if (nrow(kv)) {
    i <- match(kv$version, ids)
    rows$release_date[i] <- kv$published
    rows$model[i] <- "All Claude models"
    rows$report_url[i] <- "https://www.anthropic.com/economic-index"
    rows$notes[i] <- sprintf(
      "Versioned monthly series with full history, updated in place each month; release %s (data through %s) at package build. Read with aei_panel().",
      kv$release, format(kv$data_through, "%Y-%m-%d"))
    for (f in intersect(names(kv), names(rows))) {
      if (!f %in% c("release_id", "release_date")) rows[[f]][i] <- kv[[f]]
    }
  }
  if (length(extra)) {
    i <- match(extra, ids)
    rows$model[i] <- "(unknown)"
    rows$notes[i] <- "(metadata not bundled in this aieconindex version)"
  }
  ord <- order(numeric_version(sub("^v", "", ids)), decreasing = TRUE)
  rows[ord, , drop = FALSE]
}

#' List the files of a release
#'
#' Lists every file that Anthropic published in one release, with its size.
#' Pass a `path` from the result to [aei_download()] to read that file.
#'
#' @param release One of:
#'   \itemize{
#'     \item `"latest"` (the default), the newest dated release;
#'     \item a dated release, as `"2026-03-24"`, `"release_2026_03_24"` or a
#'           `Date`;
#'     \item a version of the monthly series, such as `"v1.0"`;
#'     \item `"labor_market_impacts"` or `"robot_exposure"`, the two folders of
#'           exposure scores.
#'   }
#' @param recursive If `TRUE` (the default), list the files in every folder of
#'   the release. If `FALSE`, only the top level.
#'
#' @return An [aei_tbl] with columns `path` (starting with the name of the
#'   release), `type` (`"file"` or `"directory"`) and `size_bytes` (0 for a
#'   directory), in order of `path`.
#'
#' @family release discovery
#' @export
#' @examples
#' \donttest{
#' try(aei_files("2026-03-24"))
#' try(aei_files("labor_market_impacts"))
#' }
aei_files <- function(release = "latest", recursive = TRUE) {
  .aei_flag(recursive, "recursive")
  release_id <- .aei_resolve_release(release, any_folder = TRUE)
  files <- .aei_hf_list(release_id)
  dirs <- if (recursive) files$path[files$type == "directory"]
  while (length(dirs)) {
    found <- do.call(rbind, lapply(dirs, .aei_hf_list))
    files <- rbind(files, found)
    dirs <- found$path[found$type == "directory"]
  }
  out <- data.frame(path = files$path, type = files$type,
                    size_bytes = files$size, stringsAsFactors = FALSE)
  out <- out[order(out$path), , drop = FALSE]
  rownames(out) <- NULL
  new_aei_tbl(out, list(
    endpoint   = "files",
    release    = release_id,
    source_url = paste0(.aei_api_base, "/", release_id),
    fetched_at = Sys.time()
  ))
}
