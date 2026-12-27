#' List available Anthropic Economic Index releases
#'
#' Queries the Hugging Face dataset listing for the Anthropic Economic
#' Index and returns one row per release, augmented with the headline
#' Claude model and a short note when the release is recognised. When
#' the network is unavailable (or `live = FALSE`), the function returns
#' the bundled list of releases known at package build time.
#'
#' The dated releases (`release_2025_02_10` to `release_2026_06_26`)
#' are listed alongside the versioned monthly series (`v1.0`), which
#' Anthropic updates in place each month and which is read with
#' [aei_panel()]. A version's `release_date` is the date its first
#' release was published.
#'
#' @param live Logical. If `TRUE` (the default), query Hugging Face for
#'   the current set of release directories and merge with the bundled
#'   metadata. If `FALSE`, return the bundled list only.
#'
#' @return An [aei_tbl] with columns `release_id`, `release_date`,
#'   `model`, `report_url`, `notes`, and the comparability fields
#'   `claude_ai_plans`, `claude_ai_products`, `sample_window`,
#'   `min_obs_rule`, `api_scope`, `classifier_model`, `onet_version`, and
#'   `task_method` (`NA` where neither the release's documentation nor its
#'   report states them). See [aei_comparability()].
#'
#' @family release discovery
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' try(aei_releases())
#' aei_releases(live = FALSE)
#' options(op)
#' }
aei_releases <- function(live = TRUE) {
  bundled <- .aei_known_releases
  out <- bundled
  source_url <- NA_character_
  if (isTRUE(live)) {
    listing <- tryCatch(
      .aei_hf_list(""),
      error = function(e) {
        cli::cli_warn(c(
          "Could not reach Hugging Face; returning bundled release list.",
          "i" = conditionMessage(e)
        ))
        NULL
      }
    )
    if (!is.null(listing) && nrow(listing) > 0L) {
      live_ids <- listing$path[listing$type == "directory" &
                               grepl("^release_\\d{4}_\\d{2}_\\d{2}$", listing$path)]
      if (length(live_ids)) {
        live_dates <- as.Date(sub("release_", "", live_ids), format = "%Y_%m_%d")
        live_df <- data.frame(release_id = live_ids,
                              release_date = live_dates,
                              stringsAsFactors = FALSE)
        merged <- merge(live_df, bundled, by = c("release_id", "release_date"),
                        all.x = TRUE, sort = FALSE)
        merged$model[is.na(merged$model)] <- "(unknown)"
        merged$notes[is.na(merged$notes)] <- "(metadata not bundled in this aieconindex version)"
        out <- merged[order(merged$release_date, decreasing = TRUE), , drop = FALSE]
        rownames(out) <- NULL
        source_url <- .aei_api_base
      }
    }
  }
  live_versions <- if (isTRUE(live) && !is.na(source_url)) .aei_live_versions()
                   else character(0L)
  vrows <- .aei_version_rows(out, live_versions)
  # Newest first when the live listing was read; the bundled list runs
  # oldest first, so the versions go last there.
  out <- if (is.na(source_url)) rbind(out, vrows[rev(seq_len(nrow(vrows))), , drop = FALSE])
         else rbind(vrows, out)
  rownames(out) <- NULL
  new_aei_tbl(out, list(
    endpoint   = "releases",
    source_url = source_url,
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

#' List files in an Anthropic Economic Index release
#'
#' Returns the file tree for a single release directory on Hugging Face,
#' descending into subdirectories. Pass any `path` it returns to
#' [aei_download()] to read that file.
#'
#' @param release A release identifier. Either `"latest"` (the latest
#'   dated release), a release id such as `"release_2026_03_24"`, a date
#'   string `"2026-03-24"`, or a version of the monthly series such as
#'   `"v1.0"`.
#' @param recursive Logical. If `TRUE` (the default), recurse into
#'   subdirectories. If `FALSE`, list only the top level of the release.
#'
#' @return An [aei_tbl] with columns `path` (starting with the release's
#'   own directory), `type` (`"file"` or `"directory"`), and `size_bytes`.
#'
#' @family release discovery
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = tempdir())
#' try(aei_files("2026-03-24", recursive = FALSE))
#' options(op)
#' }
aei_files <- function(release = "latest", recursive = TRUE) {
  release_id <- .aei_resolve_release(release, allow_versioned = TRUE)
  files <- .aei_hf_list(release_id)
  if (recursive && nrow(files) > 0L) {
    dirs <- files$path[files$type == "directory"]
    while (length(dirs)) {
      next_listing <- do.call(rbind, lapply(dirs, .aei_hf_list))
      files <- rbind(files, next_listing)
      dirs <- next_listing$path[next_listing$type == "directory"]
    }
  }
  out <- data.frame(
    path = files$path,
    type = files$type,
    size_bytes = files$size,
    stringsAsFactors = FALSE
  )
  out <- out[order(out$path), , drop = FALSE]
  rownames(out) <- NULL
  new_aei_tbl(out, list(
    endpoint   = "files",
    release    = release_id,
    source_url = paste0(.aei_api_base, "/", release_id),
    fetched_at = Sys.time()
  ))
}
