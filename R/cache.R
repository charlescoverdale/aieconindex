# Local cache management for aieconindex.
#
# Cached files live under tools::R_user_dir("aieconindex", "cache"). The
# `aieconindex.cache_dir` option overrides this for testing. During an
# `R CMD check` run the cache is redirected to a session-temporary
# directory so the package never leaves files in persistent storage
# while CRAN checks it (CRAN Repository Policy).

# The folder that downloaded files are kept in.
.aei_cache_dir <- function() {
  override <- getOption("aieconindex.cache_dir")
  if (!is.null(override) && !identical(override, "")) {
    if (!is.character(override) || length(override) != 1L || is.na(override)) {
      cli::cli_abort("The option {.code aieconindex.cache_dir} must be the path of one folder.")
    }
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

#' Delete the downloaded files
#'
#' Deletes every file that aieconindex has downloaded. The next call that
#' needs one downloads it again.
#'
#' Files are kept in `tools::R_user_dir("aieconindex", "cache")`. To keep
#' them somewhere else, run
#' `options(aieconindex.cache_dir = "/your/folder")` first. Only files that
#' aieconindex downloaded are deleted from a folder set that way. Anything
#' else in it is left alone.
#'
#' @return `NULL`, invisibly.
#' @family configuration
#' @export
#' @examples
#' op <- options(aieconindex.cache_dir = file.path(tempdir(), "aieconindex"))
#' aei_cache_clear()
#' options(op)
aei_cache_clear <- function() {
  cdir <- .aei_cache_dir()
  if (dir.exists(cdir)) {
    unlink(.aei_cache_files(cdir))
    cli::cli_inform("Cache cleared.")
  } else {
    cli::cli_inform("No cache to clear.")
  }
  invisible(NULL)
}

# Construct the on-disk path where a release/file pair should be cached.
.aei_cache_path <- function(release_id, relpath) {
  cdir <- .aei_cache_dir()
  out <- file.path(cdir, release_id, relpath)
  dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
  out
}
