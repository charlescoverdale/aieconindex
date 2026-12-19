# Tests that download full release files (hundreds of MB) run only when
# AEI_SLOW_TESTS=true, so that routine checks finish in minutes. Run
# them before a release:
#   AEI_SLOW_TESTS=true Rscript -e 'devtools::test()'
skip_if_not_slow <- function() {
  if (!identical(tolower(Sys.getenv("AEI_SLOW_TESTS")), "true")) {
    testthat::skip("Slow download test; set AEI_SLOW_TESTS=true to run")
  }
  invisible(TRUE)
}
