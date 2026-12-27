# Pre-render the vignette, the pkgdown articles and README.md, which read
# data from Hugging Face.
#
# Run from the package root (it loads the source with pkgload):
#   Rscript vignettes/precompute.R
#   Rscript vignettes/precompute.R five-charts.Rmd.orig   # just one
#   Rscript vignettes/precompute.R README.Rmd
#
# This knits each .Rmd.orig into the .Rmd beside it, so neither R CMD check
# nor the pkgdown build makes a network call. Commit the .Rmd files, their
# figures/ directories and README.md. An error in a page stops the script.
#
# README.md needs pandoc. Outside RStudio, set RSTUDIO_PANDOC to its folder.
#
# The monthly claude_ai file is large (about 400 MB as Parquet). To reuse a
# cache you already hold, point AEI_PRECOMPUTE_CACHE at it:
#   AEI_PRECOMPUTE_CACHE=~/aei-cache Rscript vignettes/precompute.R

library(knitr)

# Use the source tree, so the pages show the version being released.
pkgload::load_all(".", quiet = TRUE)

cache <- Sys.getenv("AEI_PRECOMPUTE_CACHE")
if (nzchar(cache)) options(aieconindex.cache_dir = path.expand(cache))

# Knit from each file's own folder so figures land beside it:
# vignettes/figures/ for the CRAN vignette, vignettes/articles/figures/ for
# the pkgdown-only articles (which are .Rbuildignored).
args <- commandArgs(trailingOnly = TRUE)
orig_files <- list.files("vignettes", pattern = "\\.Rmd\\.orig$",
                         full.names = TRUE, recursive = TRUE)
if (length(args)) orig_files <- orig_files[basename(orig_files) %in% args]

for (orig in orig_files) {
  message("Rendering ", orig)
  withr::with_dir(dirname(orig), {
    dir.create("figures", showWarnings = FALSE)
    knit(basename(orig), output = sub("\\.orig$", "", basename(orig)),
         envir = new.env())
  })
}

if (length(args) == 0L || "README.Rmd" %in% args) {
  message("Rendering README.Rmd")
  rmarkdown::render("README.Rmd", quiet = TRUE)
}

message("Done. Commit the .Rmd files, their figures/ directories and README.md.")
