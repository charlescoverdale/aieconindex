# CRAN submission comments: aieconindex 0.3.0

## Reason for this submission

Adds the monthly series that the publisher began on 15 December 2026, and
corrects results. In 0.2.2 `aei_index()` failed for the first two releases and
`aei_geography()` for two later ones. The package goes from 15 functions to
eight.

NEWS.md lists every change, and what to use instead of each function that has
gone.

## R CMD check results

0 errors | 0 warnings | 0 notes about the package itself

* macOS, R 4.5.2: `R CMD check --as-cran`
* GitHub Actions: Windows (R release) and Ubuntu (R devel, release and oldrel)
* Notes on macOS: orcid.org refuses automated requests, though the links open in a
  browser; that computer could not check the time online; and its HTML Tidy is too
  old to check the manual.

## Internet use

* Tests need no internet. The few that call the real service run only if an
  environment variable is set, so never on CRAN.
* Examples that download are in `\donttest{}` and wrapped in `try()`, and save
  their files under `tempdir()`. Those with large files run only in an
  interactive session.

## Reverse dependencies

None on CRAN.
