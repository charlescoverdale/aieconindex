# Checks of what the user passes in. Each stops with a message that names the
# argument and says what it takes.

# One of a set of choices. The full set, a function's default, is the first.
.aei_choice <- function(x, choices, arg) {
  if (identical(x, choices)) return(choices[1L])
  if (!is.character(x) || length(x) != 1L || is.na(x) || !x %in% choices) {
    cli::cli_abort(c(
      "{.arg {arg}} must be one of {.or {.val {choices}}}.",
      "x" = if (length(x)) "You supplied {.val {x}}."
    ), call = NULL)
  }
  x
}

# TRUE or FALSE.
.aei_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.", call = NULL)
  }
  x
}

# One piece of text.
.aei_string <- function(x, arg, such_as) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x)) {
    cli::cli_abort("{.arg {arg}} must be a single piece of text, such as {.val {such_as}}.",
                   call = NULL)
  }
  x
}

# The columns a table has to have. A missing one means that Anthropic has
# changed the layout, and a result without it would mislead.
.aei_check_columns <- function(found, needed, file) {
  missing <- setdiff(needed, found)
  if (length(missing) == 0L) return(invisible(NULL))
  cli::cli_abort(c(
    "{.file {file}} no longer has the column{?s} {.val {missing}}.",
    "i" = "Anthropic has changed its layout. Read it as it stands with {.fn aei_download}.",
    "i" = "Please report this at {.url https://github.com/charlescoverdale/aieconindex/issues}."
  ), class = c("aei_error_changed", "aei_error_source"), call = NULL)
}
