# The Economic Index in five charts

Since December 2026 Anthropic has published the Economic Index as a
monthly series: what people used Claude for in each month since April
2024, by country, occupation and task. This article tells five stories
with it. Each starts from the aieconindex calls that fetch its data; the
chart code is left out to keep the page readable, and the [full
source](https://github.com/charlescoverdale/aieconindex/blob/main/vignettes/articles/five-charts.Rmd.orig)
has every line.

Every number is a share of sampled conversations, not a count: the data
say what Claude is used for, not how much. [What observed exposure
measures](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.md)
explains why that matters.

All five charts read release-2026-10 of version `v1.0`, pinned so that
the numbers here do not move when Anthropic adds a month.

``` r

library(aieconindex)
```

## 1. Coding’s share of Claude use peaked in 2025

O\*NET assigns every task to an occupation, and the Index reports the
share of conversations whose task belongs to each major occupation
group. For the world and for each country, one call gets them all:

``` r

groups <- aei_panel("claude_ai", geo_id = c("GLOBAL", "GBR"),
                    category_name = "soc_occupation", hierarchy_level = 1,
                    metric_id = "pct", version = "v1.0", release = "2026-10")
coding <- groups[groups$node_name == "Computer and Mathematical", ]
breaks <- attr(groups, "aei_query")$breaks    # months in which the measurement changed
```

![Line chart of the share of Claude conversations whose task belongs to
computer and mathematical occupations, world and UK, April 2024 to
October 2026. The world share rises from 23.6% in April 2024 to a peak
of 37.1% in March 2025 and falls back to 23.9% in October 2026. The UK
line follows the same shape a little lower. Grey bands mark the months
in 2026 when Anthropic changed its sampling; most of the fall came
before them.](figures/five-coding-chart-1.png)

The jump in July 2024, from 22.2% to 31.3%, came in the first full month
after Anthropic [released Claude 3.5
Sonnet](https://www.anthropic.com/news/claude-3-5-sonnet) in late June
2024. The share then held above 30% for over a year, peaking at 37.1% in
March 2025, before falling back. The UK followed the same path, peaking
at 32.7% in March 2025.

The grey bands are the months where Anthropic changed how `claude_ai` is
sampled, which come with every table that
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md)
returns. A series that moves across one of them may be moving because
the measurement changed. Here most of the decline is already in place by
March 2026, so the breaks are not the story, but they are the first
thing to rule out.

## 2. Much of Europe has caught up with Britain

The Anthropic AI Usage Index divides a country’s share of located
conversations by its share of the working-age population, among the
countries published that month. A value of 1 means use in proportion to
population. Here it is for the UK, the US and every member of the EU and
EFTA but Liechtenstein, which has never been published:

``` r

countries <- c("GBR", "USA",
               "AUT", "BEL", "BGR", "CYP", "CZE", "DEU", "DNK", "ESP", "EST",
               "FIN", "FRA", "GRC", "HRV", "HUN", "IRL", "ITA", "LTU", "LUX",
               "LVA", "MLT", "NLD", "POL", "PRT", "ROU", "SVK", "SVN", "SWE",
               "CHE", "ISL", "NOR")
index <- aei_panel("claude_ai", geo_id = countries, category_name = "overall",
                   metric_id = "usage_per_capita_index",
                   month = c("2025-01", "2026-03", "2026-10"),
                   version = "v1.0", release = "2026-10")
wide <- reshape(index[, c("geo_id", "date_start", "value")],
                idvar = "geo_id", timevar = "date_start", direction = "wide")
names(wide) <- c("geo_id", "jan_2025", "mar_2026", "oct_2026")
```

The months were chosen with care. Claude.ai has been open in the UK
since [July 2023](https://www.anthropic.com/news/claude-2), but in the
EU only since [May 2024](https://www.anthropic.com/news/claude-europe),
so a chart that starts in 2024 shows a launch. And March 2026 is the
last month before the sampling changed.

![Chart of the Anthropic AI Usage Index in January 2025, March 2026 and
October 2026 for the UK, the US and 30 EU and EFTA countries. The UK
falls from 3.65 to 3.48 and then 2.89. Four European countries were
above it in January 2025, eight in March 2026 and thirteen in October
2026, led by Luxembourg and
Switzerland.](figures/five-europe-chart-1.png)

In January 2025 the UK’s index was 3.65, and four of the 30 European
countries were above it: Estonia, Iceland, Luxembourg and Malta. By
March 2026 there were eight, France and Switzerland among them. By
October 2026 there were thirteen.

How much of that is real? The UK’s own fall came late. Its index was
still 3.48 in March 2026, and 2.89 seven months and three changes in
sampling later. France climbed from 2.32 to 3.65 before any of them. So
the catching up is there in the older data, but the drop in Britain’s
own line may be partly measurement.

This is relative, not absolute. The index cannot say whether British use
rose or fell, only how it compares. A country’s index can fall because
use grew faster elsewhere.

## 3. Creative work’s share has halved

The same call as chart 1, without the filter to one group, gives the
whole mix:

``` r

world <- groups[groups$geo_id == "GLOBAL", ]
top <- names(sort(tapply(world$value, world$node_name, mean), decreasing = TRUE))[1:8]
mix <- world[world$node_name %in% top, ]
```

![Small multiples of the share of Claude conversations in the eight
largest occupation groups, April 2024 to October 2026. Between the first
and last three months, arts, design and media falls from 26.4% to 12.4%.
Office and administrative support rises from 5.9% to 9.6%, and sales
from 5.7% to 9.5%. Computer and mathematical rises and falls
back.](figures/five-mix-chart-1.png)

Arts, design and media, which includes writers and editors, was the
largest group in June 2024. It averaged 26.4% over April to June 2024
and 12.4% over August to October 2026. Office and administrative support
went from 5.9% to 9.6% and sales from 5.7% to 9.5%, the two largest
gains. Education fell by more than a third in the second half of 2024
and has since come back to where it began.

The sampling changed in April 2026, and the three moves look different
across that line. About 71% of the fall in creative work and 63% of the
gain in sales came before it. For office work it was none: its share
averaged 5.9% from January to March 2026, the same as two years earlier.
So the rise of office work may be real, or may come from the new sample,
and these data cannot tell.

These are shares, so a group can shrink while its conversations grow, if
the rest grow faster.

## 4. About half of conversations now hand the task over

The Index sorts each conversation by how the person works with Claude.
In *automation* Claude does the task: the person directs it, or loops
back only with feedback. In *augmentation* they work through it
together, by iterating, learning or checking.
`collaboration_bucket_automation_pct` is the automated share, leaving
out the few conversations with no clear pattern:

``` r

auto <- aei_panel("claude_ai", geo_id = c("GLOBAL", "GBR", "USA"),
                  category_name = "overall",
                  metric_id = c("collaboration_bucket_automation_pct",
                                "ai_autonomy_mean"),
                  version = "v1.0", release = "2026-10")
share <- auto[auto$metric_id == "collaboration_bucket_automation_pct", ]
```

![Line chart of the share of Claude conversations where Claude does the
task rather than working through it with the person, April 2024 to
October 2026. The UK rises from 40.9% to 50.1%, the US from 44.6% to
52.0% and the world from 46.6% to 50.8%. All three end at or just above
half. The UK first passed half in July 2026. Grey bands mark the
sampling changes of April, September and October
2026.](figures/five-auto-chart-1.png)

The UK started lowest, at 40.9% in April 2024, and passed half for the
first time in July 2026. The world had been there before, in May to July
2025, and slipped back. Part of the latest rise may be measurement: when
the sampling method changed in April 2026, the US share rose by 1.95
points in a month and the UK’s by 0.33. The average autonomy Claude is
given, on Anthropic’s 1 to 5 scale, rose in the UK from 2.34 to 2.95
over the same period.

## 5. Britain and America use Claude for the same work

Below the major groups, each country’s conversations are spread across
several hundred detailed occupations. Averaging six months, May to
October 2026, smooths out some of the noise in the smaller ones:

``` r

months <- seq(as.Date("2026-05-01"), as.Date("2026-10-01"), by = "month")
occ <- aei_panel("claude_ai", geo_id = c("GBR", "USA"),
                 category_name = "soc_occupation", hierarchy_level = 0,
                 metric_id = "pct", month = months,
                 version = "v1.0", release = "2026-10")
avg <- aggregate(value ~ geo_id + node_name, data = occ, FUN = mean)
both <- merge(avg[avg$geo_id == "GBR", -1], avg[avg$geo_id == "USA", -1],
              by = "node_name", suffixes = c("_uk", "_us"))
cor(both$value_uk, both$value_us)
#> [1] 0.9964399
```

To judge whether that is high, the same can be done for the UK against
every other country:

``` r

world_occ <- aei_panel("claude_ai", geo_level = "country",
                       category_name = "soc_occupation", hierarchy_level = 0,
                       metric_id = "pct", month = months,
                       version = "v1.0", release = "2026-10")
all_avg <- aggregate(value ~ geo_id + node_name, data = world_occ, FUN = mean)
uk_avg <- all_avg[all_avg$geo_id == "GBR", ]
pairs <- lapply(setdiff(all_avg$geo_id, "GBR"), function(g) {
  x <- merge(uk_avg, all_avg[all_avg$geo_id == g, ], by = "node_name")
  data.frame(geo_id = g, shared = nrow(x), r = cor(x$value.x, x$value.y))
})
pairs <- do.call(rbind, pairs)
pairs <- pairs[pairs$shared >= 300, ]
pairs <- pairs[order(-pairs$r), ]
rbind(head(pairs, 4), tail(pairs, 3))
#>    geo_id shared         r
#> 9     CAN    452 0.9973460
#> 57    USA    475 0.9964399
#> 38    NLD    329 0.9925227
#> 3     AUS    446 0.9894556
#> 42    PAK    327 0.8088712
#> 43    PER    314 0.8077795
#> 25    IDN    409 0.7867375
```

![Scatter on log scales of the mean share of Claude conversations for
detailed occupations, UK against US, May to October 2026. It shows 473
of the 475: the others have a share of zero in one country. The points
hug the 45-degree line; the correlation is 0.996. Labelled above the
line, relatively more common in the UK: actuaries, agents and business
managers of artists, performers, and athletes, compliance officers,
interpreters and translators. Below it, relatively more common in the
US: English language and literature teachers (postsecondary),
mathematicians, pharmacists, nurse
practitioners.](figures/five-match-chart-1.png)

Across 475 occupations published for both countries the correlation is
0.996, and the rank correlation, which the largest occupations cannot
drive, is 0.98. Put another way, about 5 in every 100 conversations
would have to move to another occupation for the two to match. Of the 23
countries with at least 300 occupations in common with the UK, only
Canada is closer. The gaps that remain are small in level. Among
occupations with at least 0.1% of conversations in both countries,
relatively more common in the UK are actuaries (1.57x), agents and
business managers of artists, performers, and athletes (1.40x),
compliance officers (1.40x), interpreters and translators (1.38x);
relatively more common in the US are English language and literature
teachers (postsecondary) (0.65x), mathematicians (0.67x), pharmacists
(0.75x), nurse practitioners (0.76x).

So the mix of work that people bring to Claude is nearly the same in the
two countries. How much each country uses it, and what happens in the
jobs themselves, are other questions, and need other data.

## Where next

- [The front
  page](https://charlescoverdale.github.io/aieconindex/index.md) covers
  the functions used here.
- [What observed exposure
  measures](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.md)
  explains what these shares are, and are not.
- [`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
  describes the measurement changes shaded in charts 1 and 4 and marked
  in chart 2.
