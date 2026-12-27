# Tests on rows cut from Anthropic's own files (data-raw/test_fixtures.R).

real <- function(name) test_path("fixtures", "real", name)

# Lay the cut files out as a cache, and answer directory listings from the
# saved one, so that every function runs as it would with the files already
# downloaded. Any other request fails the test.
local_real_releases <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(aieconindex.cache_dir = dir, .local_envir = env)
  index <- utils::read.csv(real("files.csv"))
  for (i in seq_len(nrow(index))) {
    dest <- file.path(dir, index$path[i])
    dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
    file.copy(real(index$name[i]), dest)
  }
  listing <- utils::read.csv(real("listing.csv"))
  local_mocked_bindings(
    .aei_hf_list = function(subpath = "") {
      listing[dirname(listing$path) == if (nzchar(subpath)) subpath else ".", ]
    },
    .aei_perform = function(...) stop("this test should not use the network"),
    .env = env
  )
  dir
}

# The O*NET task behind much of the coding in the index
bug_fixing <- paste("modify existing software to correct errors, to adapt it",
                    "to new hardware, or to upgrade interfaces and improve",
                    "performance.")
