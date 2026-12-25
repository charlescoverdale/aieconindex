# Regression tests for the faults found by the December 2026 audit.

test_that("clearing the cache leaves the user's own files alone", {
  dir <- tempfile("project_")
  dir.create(file.path(dir, "results"), recursive = TRUE)
  op <- options(aieconindex.cache_dir = dir)
  on.exit({
    options(op)
    unlink(dir, recursive = TRUE)
  }, add = TRUE)
  cached <- c(
    "release_2026_06_26/data.csv",
    "labor_market_impacts/2026_03/x.csv",
    "v1.0/2026-10/release.json"
  )
  own <- c(
    "thesis.docx",
    "my_data.rds",
    "v1.0/notes.txt",
    "release_notes/draft.csv",
    "results/model.csv"
  )
  for (f in c(cached, own)) {
    dir.create(dirname(file.path(dir, f)), recursive = TRUE, showWarnings = FALSE)
    writeLines("x", file.path(dir, f))
  }
  expect_equal(suppressMessages(aei_cache_info())$n_files, length(cached))
  expect_setequal(aei_cache_info()$files$name, cached)
  suppressMessages(aei_cache_clear())
  expect_setequal(list.files(dir, recursive = TRUE), own)
})

test_that("the package's own cache folder is emptied whatever the file names", {
  # Under R CMD check the cache is a temporary folder instead.
  skip_if(nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_")))
  home <- tempfile("cache_home_")
  old_env <- Sys.getenv("R_USER_CACHE_DIR", unset = NA)
  Sys.setenv(R_USER_CACHE_DIR = home)
  op <- options(aieconindex.cache_dir = NULL)
  on.exit({
    options(op)
    if (is.na(old_env)) Sys.unsetenv("R_USER_CACHE_DIR") else Sys.setenv(R_USER_CACHE_DIR = old_env)
    unlink(home, recursive = TRUE)
  }, add = TRUE)
  dir <- tools::R_user_dir("aieconindex", "cache")
  dir.create(dir, recursive = TRUE)
  writeLines("x", file.path(dir, "file_from_an_old_version.rds"))
  suppressMessages(aei_cache_clear())
  expect_length(list.files(dir, recursive = TRUE), 0L)
})
