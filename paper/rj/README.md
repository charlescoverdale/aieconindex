Draft paper on the package, never submitted. To rebuild it, from the package
root:

1. `Rscript paper/make_figures.R` draws the figures and writes the numbers.
2. `rmarkdown::render("paper/rj/paper.Rmd")` makes `paper.tex`. It leaves the
   author line blank and overwrites `RJwrapper.tex`. Make the line
   `\author{by Charles Coverdale\\ London, United Kingdom}`, and restore
   `RJwrapper.tex` with `git checkout`.
3. `latexmk -pdf RJwrapper.tex` in `paper/rj`.
