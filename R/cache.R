# Local cache management for aieconindex.
#
# Cached files live under tools::R_user_dir("aieconindex", "cache"). The
# `aieconindex.cache_dir` option overrides this for testing. During an
# `R CMD check` run the cache is redirected to a session-temporary
# directory so the package never leaves files in persistent storage
# while CRAN checks it (CRAN Repository Policy).

#' Locate the aieconindex cache directory
#'
#' Returns the directory used to store downloaded AEI files. Defaults to
#' `tools::R_user_dir("aieconindex", "cache")`. Override by setting
#' `options(aieconindex.cache_dir = "/your/path")`.
#'
#' During an `R CMD check` run (including `--run-donttest`) the cache is
#' redirected to a session-temporary directory that R removes on exit,
#' so checks never write to persistent storage.
#'
#' @return A character string giving the absolute path.
#' @export
aei_cache_dir <- function() {
  override <- getOption("aieconindex.cache_dir")
  if (!is.null(override) && nzchar(override)) {
    return(normalizePath(override, mustWork = FALSE))
  }
  # Under `R CMD check` never touch the persistent user cache: write to a
  # session-temporary directory that R removes on exit. CRAN policy
  # forbids leaving files outside tempdir() once a check completes.
  if (nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_"))) {
    return(file.path(tempdir(), "aieconindex-cache"))
  }
  tools::R_user_dir("aieconindex", "cache")
}

# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(aieconindex.cache_dir = )
# may also hold the user's work, so there only files in the folders this
# package makes count.
.aei_cache_files <- function(dir) {
  if (.aei_own_cache(dir)) {
    return(list.files(dir, full.names = TRUE, recursive = TRUE))
  }
  releases <- "^(release_[0-9]{4}_[0-9]{2}_[0-9]{2}|labor_market_impacts|robot_exposure)$"
  top <- list.files(dir, pattern = releases)
  versions <- list.files(dir, pattern = "^v[0-9]+\\.[0-9]+$")
  months <- unlist(lapply(versions, function(v) {
    file.path(v, list.files(file.path(dir, v), pattern = "^[0-9]{4}-[0-9]{2}$"))
  }))
  folders <- file.path(dir, c(top, months))
  list.files(folders[dir.exists(folders)], full.names = TRUE, recursive = TRUE)
}

# Is this the package's own cache folder?
.aei_own_cache <- function(dir) {
  own <- tools::R_user_dir("aieconindex", "cache")
  normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)
}

#' Clear the aieconindex cache
#'
#' Deletes all locally cached AEI files. The next call to any data
#' function will re-download from Hugging Face.
#'
#' In a folder set with `options(aieconindex.cache_dir = )`, only files that
#' aieconindex downloaded are deleted. Anything else there is left alone.
#'
#' @return Invisible `NULL`.
#' @family configuration
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = file.path(tempdir(), "aieconindex"))
#' aei_cache_clear()
#' options(op)
#' }
aei_cache_clear <- function() {
  cdir <- aei_cache_dir()
  if (dir.exists(cdir)) {
    unlink(.aei_cache_files(cdir))
    cli::cli_inform("Cache cleared.")
  } else {
    cli::cli_inform("No cache to clear.")
  }
  invisible(NULL)
}

#' Inspect the local aieconindex cache
#'
#' Returns information about the local cache: where it lives, how many
#' files it contains, and how much disk space they take.
#'
#' @return A list with elements `dir`, `n_files`, `size_bytes`,
#'   `size_human`, and `files` (a data frame with `name`, `size_bytes`,
#'   and `modified` columns).
#' @family configuration
#' @export
#' @examples
#' \donttest{
#' op <- options(aieconindex.cache_dir = file.path(tempdir(), "aieconindex"))
#' aei_cache_info()
#' options(op)
#' }
aei_cache_info <- function() {
  cdir <- aei_cache_dir()
  empty_files <- data.frame(
    name = character(0L),
    size_bytes = numeric(0L),
    modified = as.POSIXct(character(0L)),
    stringsAsFactors = FALSE
  )
  if (!dir.exists(cdir)) {
    return(list(dir = cdir, n_files = 0L, size_bytes = 0,
                size_human = "0 B", files = empty_files))
  }
  cdir_real <- normalizePath(cdir, mustWork = TRUE)
  paths <- .aei_cache_files(cdir_real)
  if (length(paths) == 0L) {
    return(list(dir = cdir, n_files = 0L, size_bytes = 0,
                size_human = "0 B", files = empty_files))
  }
  info <- file.info(paths)
  files <- data.frame(
    name = substring(paths, nchar(cdir_real) + 2L),
    size_bytes = info$size,
    modified = info$mtime,
    stringsAsFactors = FALSE
  )
  files <- files[order(-files$size_bytes), , drop = FALSE]
  rownames(files) <- NULL
  total <- sum(files$size_bytes)
  list(dir = cdir, n_files = nrow(files), size_bytes = total,
       size_human = .aei_format_bytes(total), files = files)
}

# Construct the on-disk path where a release/file pair should be cached.
.aei_cache_path <- function(release_id, relpath) {
  cdir <- aei_cache_dir()
  out <- file.path(cdir, release_id, relpath)
  dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
  out
}
