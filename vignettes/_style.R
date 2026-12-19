# Shared knitr setup and chart style for the aieconindex vignettes and
# articles.
#
# Sourced from a hidden chunk at the top of each vignettes/**/*.Rmd.orig
# when it is precomputed (see vignettes/precompute.R). Needs ggplot2, ragg
# and the Lato font locally; readers of the knitted pages need none of
# them. House style from showcase-kit/theme_showcase.R.

`%||%` <- function(a, b) if (is.null(a)) b else a

vignette_setup <- function(prefix, fig.height = 4.6, dpi = 200) {
  knitr::opts_chunk$set(
    collapse = TRUE, comment = "#>", fig.width = 8, fig.height = fig.height,
    fig.align = "center", fig.path = paste0("figures/", prefix, "-"),
    dev = "ragg_png", dpi = dpi, out.width = "100%",
    warning = FALSE, message = FALSE, error = FALSE
  )
  # Plain full-width images with real alt text, no "plot of chunk" captions.
  knitr::knit_hooks$set(plot = function(x, options) {
    sprintf('\n<img src="%s" alt="%s" width="100%%" />\n', x,
            htmltools::htmlEscape(options$fig.alt %||% "", attribute = TRUE))
  })
  options(width = 80)
}

ink    <- "#1d2733"   # titles, strong labels
muted  <- "#6b7684"   # subtitles, axes, captions
accent <- "#1f5c99"   # the one series that matters
warm   <- "#c4442f"   # the contrast series
grid_c <- "#e8ebef"
shade  <- "#eef0f3"   # break months

# Typographic minus for negative numbers in labels.
minus <- function(x) gsub("-", "\u2212", x)

# Wrap subtitles to the 8-inch figure width.
wrap <- function(x, width = 92) paste(strwrap(x, width), collapse = "\n")

# Percentages and index values for prose and labels.
pct1 <- function(x) paste0(formatC(x, format = "f", digits = 1), "%")
num2 <- function(x) formatC(x, format = "f", digits = 2)
num1 <- function(x) formatC(x, format = "f", digits = 1)

theme_aei <- function(base = 11) {
  ggplot2::theme_minimal(base_size = base, base_family = "Lato") +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", size = ggplot2::rel(1.35),
                                         colour = ink, margin = ggplot2::margin(b = 4)),
      plot.subtitle = ggplot2::element_text(colour = muted, lineheight = 1.15,
                                            margin = ggplot2::margin(b = 14)),
      plot.caption = ggplot2::element_text(colour = muted, size = ggplot2::rel(0.75),
                                           hjust = 0, margin = ggplot2::margin(t = 12)),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      axis.text = ggplot2::element_text(colour = muted),
      axis.title = ggplot2::element_text(colour = muted, size = ggplot2::rel(0.85)),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(colour = grid_c, linewidth = 0.4),
      strip.text = ggplot2::element_text(face = "bold", colour = ink, hjust = 0),
      legend.position = "top",
      legend.justification = "left",
      legend.title = ggplot2::element_text(colour = muted, size = ggplot2::rel(0.85)),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.margin = ggplot2::margin(18, 22, 14, 18)
    )
}

# Months are plotted at mid-month so that a shaded break month,
# [date_start, date_end), sits centred on its point.
mid_month <- function(d) d + 14

# Shaded bands for the documented breaks in a source, from aei_breaks().
break_bands <- function(breaks, types = "break") {
  b <- breaks[breaks$type %in% types, c("date_start", "date_end", "label")]
  b <- b[!duplicated(b$date_start), , drop = FALSE]
  ggplot2::annotate("rect", xmin = b$date_start, xmax = b$date_end,
                    ymin = -Inf, ymax = Inf, fill = shade)
}
