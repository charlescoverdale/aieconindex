# Figures and numbers for the draft paper.
#
# Run from the package root:
#   Rscript paper/make_figures.R
#
# Reads the pinned release v1.0 / release-2026-10 and the September 2025
# release through the package itself, draws three figures into
# paper/rj/figures and writes every number the text quotes to
# paper/rj/numbers.csv and paper/rj/releases.csv, which paper.Rmd reads.
# The stopifnot() calls are the statements made in words: if one fails,
# the text needs changing. The files are kept in the package's cache, or in
# AEI_PRECOMPUTE_CACHE if that is set.

suppressPackageStartupMessages({
  devtools::load_all(".", quiet = TRUE)
  library(ggplot2)
})

cache <- Sys.getenv("AEI_PRECOMPUTE_CACHE")
if (nzchar(cache)) options(aieconindex.cache_dir = cache)

fig_dir <- "paper/rj/figures"
if (!dir.exists(fig_dir)) dir.create(fig_dir, recursive = TRUE)

blue <- "#0072B2"
red <- "#D55E00"
grey <- "grey45"
fam <- "Helvetica"

theme_paper <- function() {
  theme_minimal(base_size = 9, base_family = fam) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(linewidth = 0.25, colour = "grey88"),
      axis.text = element_text(colour = "grey20"),
      axis.title = element_text(colour = "grey20"),
      plot.margin = margin(6, 6, 6, 6)
    )
}
save_fig <- function(plot, name, height) {
  ggsave(file.path(fig_dir, name), plot, width = 5.5, height = height,
         device = cairo_pdf)
  cat(name, "written\n")
}

numbers <- c()
keep <- function(...) numbers <<- c(numbers, c(...))
one <- function(x, d = 1) formatC(x, format = "f", digits = d, big.mark = ",")

panel <- function(...) {
  suppressMessages(aei_panel("claude_ai", ..., version = "v1.0",
                             release = "2026-10"))
}

# Figure 1: conversations that hand the task over, by month --------------

auto <- panel(geo_id = c("GLOBAL", "GBR", "USA"), category_name = "overall",
              metric_id = "collaboration_bucket_automation_pct")
place <- c(GLOBAL = "World", GBR = "UK", USA = "US")
auto$place <- factor(place[auto$geo_id], levels = place)
bands <- attr(auto, "aei_query")$breaks
bands <- bands[bands$type == "break", ]
last <- auto[auto$date_start == max(auto$date_start), ]
nudge <- c(World = 0, UK = -0.7, US = 0.7)

fig1 <- ggplot(auto, aes(date_start, value, colour = place)) +
  geom_rect(data = bands, inherit.aes = FALSE, fill = "grey92",
            aes(xmin = date_start - 15, xmax = date_start + 15,
                ymin = -Inf, ymax = Inf)) +
  geom_line(linewidth = 0.6) +
  geom_text(data = last, aes(label = paste0(place, " ", one(value)),
                             y = value + nudge[as.character(place)]),
            hjust = 0, nudge_x = 22, size = 2.8, family = fam) +
  scale_colour_manual(values = c(World = grey, UK = blue, US = red),
                      guide = "none") +
  scale_x_date(breaks = as.Date(c("2024-07-01", "2025-01-01", "2025-07-01",
                                  "2026-01-01", "2026-07-01")),
               labels = c("Jul 2024", "Jan 2025", "Jul 2025", "Jan 2026", "Jul 2026"),
               expand = expansion(mult = c(0.02, 0.14))) +
  labs(x = NULL, y = "Per cent of conversations") +
  theme_paper()
save_fig(fig1, "fig1.pdf", 2.9)

at <- function(geo, month) {
  auto$value[auto$geo_id == geo & format(auto$date_start, "%Y-%m") == month]
}
stopifnot(all(last$value > 50), at("GBR", "2024-04") < 45, at("USA", "2024-04") < 45)
keep(uk_first = one(at("GBR", "2024-04")), uk_last = one(at("GBR", "2026-10")),
     us_first = one(at("USA", "2024-04")), us_last = one(at("USA", "2026-10")),
     us_mar = one(at("USA", "2026-03")), us_apr = one(at("USA", "2026-04")),
     us_aug = one(at("USA", "2026-08")),
     us_sep = one(at("USA", "2026-08") - at("USA", "2026-09")),
     us_oct = one(at("USA", "2026-10") - at("USA", "2026-09")))
# "the largest change in a month for the US since the series began"
steps <- function(geo) diff(auto$value[auto$geo_id == geo][order(auto$date_start[auto$geo_id == geo])])
stopifnot(which.max(abs(steps("USA"))) == length(steps("USA")), at("USA", "2026-09") < at("USA", "2026-08"),
          format(bands$date_start, "%Y-%m") == c("2026-04", "2026-09", "2026-10"))

# Figure 2: usage index in the members of the OECD, October 2026 ---------

oecd <- c(AUS = "Australia", AUT = "Austria", BEL = "Belgium", CAN = "Canada",
          CHL = "Chile", COL = "Colombia", CRI = "Costa Rica", CZE = "Czechia",
          DNK = "Denmark", EST = "Estonia", FIN = "Finland", FRA = "France",
          DEU = "Germany", GRC = "Greece", HUN = "Hungary", ISL = "Iceland",
          IRL = "Ireland", ISR = "Israel", ITA = "Italy", JPN = "Japan",
          KOR = "Korea", LVA = "Latvia", LTU = "Lithuania", LUX = "Luxembourg",
          MEX = "Mexico", NLD = "Netherlands", NZL = "New Zealand",
          NOR = "Norway", POL = "Poland", PRT = "Portugal", SVK = "Slovakia",
          SVN = "Slovenia", ESP = "Spain", SWE = "Sweden", CHE = "Switzerland",
          TUR = "Türkiye", GBR = "United Kingdom", USA = "United States")
index <- panel(geo_level = "country", category_name = "overall",
               metric_id = "usage_per_capita_index",
               month = c("2025-08", "2026-10"))
now <- index[format(index$date_start, "%Y-%m") == "2026-10", ]
members <- now[now$geo_id %in% names(oecd), ]
stopifnot(length(oecd) == 38, nrow(members) == 38)
members <- members[order(members$value), ]
members$name <- factor(oecd[members$geo_id], levels = oecd[members$geo_id])

fig2 <- ggplot(members, aes(value, name)) +
  geom_vline(xintercept = 1, linewidth = 0.4, colour = grey, linetype = "dashed") +
  geom_segment(aes(x = 0, xend = value, yend = name), linewidth = 0.35,
               colour = "grey75") +
  geom_point(aes(colour = geo_id == "GBR"), size = 1.6) +
  geom_label(aes(label = one(value, 2)), hjust = 0, nudge_x = 0.06, size = 2.3,
             family = fam, colour = "grey20", fill = "white", border.colour = NA,
             label.padding = unit(1, "pt")) +
  scale_colour_manual(values = c(`FALSE` = blue, `TRUE` = red), guide = "none") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.1))) +
  labs(x = "Usage index (1 = in proportion to working-age population)", y = NULL) +
  theme_paper() +
  theme(panel.grid.major.y = element_blank(), axis.text.y = element_text(size = 7))
save_fig(fig2, "fig2.pdf", 5.2)

rank_of <- function(geo) sum(members$value > members$value[members$geo_id == geo]) + 1L
top3 <- rev(as.character(members$name))[1:3]
keep(n_countries = nrow(now), top1 = top3[1], top2 = top3[2], top3 = top3[3],
     top1_value = one(max(members$value), 2),
     bottom = as.character(members$name)[1],
     bottom_value = one(min(members$value), 2),
     uk_rank = rank_of("GBR"),
     uk_index = one(members$value[members$geo_id == "GBR"], 2),
     n_below = sum(members$value < 1))

# Figure 3: the same month in two series ---------------------------------

sept <- suppressMessages(aei_geography("2025-09-15"))
old <- sept[sept$variable == "usage_per_capita_index" &
              sept$geography == "country", c("geo_id", "value")]
new <- index[format(index$date_start, "%Y-%m") == "2025-08", c("geo_id", "value")]
both <- merge(as.data.frame(old), as.data.frame(new), by = "geo_id",
              suffixes = c("_old", "_new"))
stopifnot(!anyDuplicated(both$geo_id))
shown <- c(ISR = "Israel", SGP = "Singapore", AUS = "Australia",
           USA = "United States", GBR = "United Kingdom", KOR = "Korea",
           FRA = "France")
marked <- both[both$geo_id %in% names(shown), ]
marked$name <- shown[marked$geo_id]
high <- both[both$value_old >= 1, ]
ratio <- high$value_new / high$value_old

# The older index divides by every conversation, also those without a location.
# Rebuild it from the counts to show that, then put it on the later base. The
# release leaves places with fewer than 200 conversations out of the base.
counts <- sept[sept$geography == "country" & sept$variable == "usage_count", c("geo_id", "value")]
people <- sept[sept$geography == "country" & sept$variable == "working_age_pop", c("geo_id", "value")]
base <- merge(as.data.frame(counts), as.data.frame(people), by = "geo_id", suffixes = c("_n", "_pop"))
base <- base[base$value_n >= 200, ]
unlocated <- counts$value[counts$geo_id == "not_classified"]
factor <- (sum(base$value_n) + unlocated) / sum(base$value_n)
rebuilt <- (base$value_n / (sum(base$value_n) + unlocated)) / (base$value_pop / sum(base$value_pop))
published <- old$value[match(base$geo_id, old$geo_id)]
stopifnot(max(abs(rebuilt - published)) < 1e-9)
both$located <- both$value_old * factor
ratio_located <- high$value_new / (high$value_old * factor)
stopifnot(abs(stats::median(ratio_located) - 1) < 0.01)
marked$located <- marked$value_old * factor
# A country's hollow point is level with its solid one and to the left, so no
# label may go there. Each has its own place, from the solid point.
place_at <- data.frame(
  geo_id = c("ISR", "SGP", "AUS", "USA", "GBR", "KOR", "FRA"),
  dx = c(-0.15, 0, 0, 0.12, 0.12, 0, 0.45), dy = c(0, 0.4, 0.4, -0.25, -0.3, 0.38, -0.75),
  hjust = c(1, 0.5, 1, 0, 0, 0.5, 0)
)
marked <- merge(marked, place_at, by = "geo_id")

fig3 <- ggplot(both, aes(located, value_new)) +
  geom_abline(slope = 1, intercept = 0, linewidth = 0.4, colour = grey,
              linetype = "dashed") +
  geom_point(aes(x = value_old), colour = "grey70", shape = 1, size = 1.2) +
  geom_point(colour = blue, alpha = 0.45, size = 1.3) +
  geom_segment(data = marked[marked$geo_id == "FRA", ], linewidth = 0.25, colour = "grey50",
               aes(xend = located + dx - 0.03, yend = value_new + dy + 0.12)) +
  geom_point(data = marked, aes(x = value_old), colour = red, shape = 1, size = 1.5) +
  geom_point(data = marked, colour = red, size = 1.6) +
  geom_text(data = marked, aes(x = located + dx, y = value_new + dy, label = name, hjust = hjust),
            size = 2.6, family = fam, colour = "grey20") +
  labs(x = "Dated release 2025-09-15 (one week from 4 August 2025)",
       y = "Monthly series v1.0 (August 2025)") +
  theme_paper()
save_fig(fig3, "fig3.pdf", 3.4)

val <- function(geo, col) both[both$geo_id == geo, col]
stopifnot(mean(ratio > 1) > 0.5)
keep(n_both = nrow(both),
     r_both = one(cor(both$value_old, both$value_new), 2),
     uk_old = one(val("GBR", "value_old"), 2), uk_new = one(val("GBR", "value_new"), 2),
     n_high = nrow(high), n_high_up = sum(ratio > 1),
     ratio_median = one(100 * (stats::median(ratio) - 1), 0),
     unlocated = one(100 * unlocated / sum(counts$value)),
     factor = one(factor, 4), uk_located = one(val("GBR", "located"), 2),
     ratio_located = one(100 * abs(stats::median(ratio_located) - 1), 1),
     n_high_located = sum(ratio_located > 1))

# Other numbers in the text -----------------------------------------------

uk <- suppressMessages(aei_geography("2025-09-15", country = "GBR"))
tasks <- uk[uk$variable == "onet_task_pct", ]
named <- tasks[!tasks$cluster_name %in% c("not_classified", "none"), ]
withheld <- function(geo) {
  x <- sept[sept$geo_id == geo & sept$variable == "onet_task_pct" & sept$cluster_name == "not_classified", ]
  one(x$value)
}
# Over all conversations, as if every one without a published task had a task of
# its own; and over the conversations with a published task
hhi <- sum(named$value^2)
hhi_named <- sum((100 * named$value / sum(named$value))^2)
hhi_all <- sum(tasks$value^2)
stopifnot(hhi < hhi_named, hhi_all > 5 * hhi_named)
keep(uk_rows = one(nrow(uk), 0), uk_tasks = nrow(named),
     uk_unclassified = one(sum(tasks$value[tasks$cluster_name %in%
                                             c("not_classified", "none")])),
     uk_withheld = withheld("GBR"), us_withheld = withheld("USA"),
     hhi = one(hhi, 0), hhi_named = one(hhi_named, 0), hhi_all = one(hhi_all, 0))
world <- suppressMessages(aei_index("2025-09-15"))
world <- world[world$geo_id == "GLOBAL" & world$variable == "onet_task_pct" &
                 world$cluster_name == "not_classified", ]
stopifnot(nrow(world) == 1L)
keep(world_withheld = one(world$value))

exposure <- suppressMessages(aei_download("labor_market_impacts", "2026_12/job_exposure.csv"))
keep(n_occ = nrow(exposure),
     zero_pct = one(100 * mean(exposure$observed_exposure == 0), 0))

changes <- aei_comparability(c("2025-02-10", "2025-03-27", "2025-09-15",
                               "2026-01-15", "2026-03-24", "2026-06-26"))
pairs <- unique(paste(changes$release_a, changes$release_b))
stopifnot(length(pairs) == 5,
          setequal(changes$status, c("differs", "conflicting", "undocumented")))

write.csv(data.frame(name = names(numbers), value = unname(numbers)),
          "paper/rj/numbers.csv", row.names = FALSE)

rel <- as.data.frame(aei_releases(live = FALSE))
rel <- rel[order(rel$release_date), ]
undoc <- function(x) ifelse(is.na(x), "not stated", x)
write.csv(data.frame(
  Release = gsub("_", "-", sub("^release_", "", rel$release_id)),
  Window = rel$sample_window,
  Classifier = undoc(rel$classifier_model),
  ONET = undoc(rel$onet_version)
), "paper/rj/releases.csv", row.names = FALSE)

cat("numbers.csv and releases.csv written\n")
print(utils::read.csv("paper/rj/numbers.csv"))
print(utils::read.csv("paper/rj/releases.csv"))
