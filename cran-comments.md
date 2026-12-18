# CRAN submission comments: aieconindex 0.2.2

## Reason for this submission

Bug-fix release. On 2026-12-16 the data publisher moved the labour
market tables on Hugging Face into dated vintage folders, so
`aei_labor_market()` in 0.2.1 failed for every user with "File not
found on Hugging Face". It now reads the `2026_03/` folder, whose files
are byte-identical to the ones 0.2.1 read, so results are unchanged.
CRAN's checks did not catch this because the example is in
`\donttest{}`. Details in NEWS.md.

## R CMD check results

0 errors | 0 warnings | NOTES (`R CMD check --as-cran --run-donttest`
with the remote incoming checks, R 4.5.2, macOS):

* Examples with CPU or elapsed time over 5 s. The `\donttest{}` example
  for `aei_compare()` downloads two full releases of the index from
  Hugging Face and compares them; that is why it is in `\donttest{}`,
  and it is unchanged from 0.2.1.
* The ORCID URL in DESCRIPTION returns 403 to automated URL checks; it
  resolves in a browser.
* "checking for future file timestamps ... unable to verify current
  time": the check machine could not reach the time server.

All network-dependent tests skip on CRAN, the vignette evaluates no
chunks, all examples redirect the download cache to `tempdir()`, and
`aei_cache_dir()` additionally redirects to a session-temporary
directory whenever `_R_CHECK_PACKAGE_NAME_` is set, so checks cannot
write to persistent storage.

## Possibly misspelled words

The DESCRIPTION mentions proper nouns and acronyms that `aspell` may
flag, all intentional and correctly spelled: Anthropic, Hugging Face,
Claude, O*NET, Clio, AEI, Handa, Tamkin, Herfindahl, Hirschman, et,
al. `inst/WORDLIST` carries the full list.

## Downstream dependencies

None on CRAN.
