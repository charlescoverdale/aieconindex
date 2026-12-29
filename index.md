# aieconindex

Read the Anthropic Economic Index, which shows what people use Claude
for, into R.

## What do people really ask an AI assistant to do?

You could ask them. Or you could look at the conversations, which is
what Anthropic does for its assistant, Claude. It takes a sample, has a
model match each conversation to one of the thousands of work tasks in
the US Department of Labor’s [O\*NET](https://www.onetonline.org/)
database, and publishes the shares. Nobody’s conversation is published,
only the totals.

The result is the [Anthropic Economic
Index](https://www.anthropic.com/economic-index): which tasks, for which
occupations, in which countries, for work or for something else. It
comes in two forms:

- **A monthly series** that starts in April 2024. A new month is added
  about 45 days after it ends
- **Six older releases**, from February 2025 to June 2026, each covering
  a short period

The files are free, but they are easy to misread:

- **The biggest “task” is not a task.** In the release of September
  2025, 24 per cent of British conversations are in a row called
  `not_classified`
- **A country goes missing.** The code for Namibia is `NA`, which R
  reads as a missing value
- **The same month has two answers.** In May 2026, 39.0 per cent of
  British conversations were for work according to the release of June
  2026, and 40.5 per cent according to the monthly series. The way
  conversations are sampled and sorted has changed several times

`aieconindex` finds the right file, reads only the rows you ask for, and
tells you when two numbers were not measured in the same way.

## How is this different from what already exists?

You can download the files yourself. For one line of a chart that looks
like this:

``` r

# Without aieconindex
download.file(address, "claude_ai.csv")            # 1.9 GB
all <- read.csv("claude_ai.csv", na.strings = "")  # more memory than many laptops have
uk <- all[all$geo_id == "GBR" & all$category_name == "overall" &
            all$metric_id == "use_case_work_pct", ]
# ... read the documentation to find out which months can be compared ...

# With aieconindex
uk <- aei_panel(geo_id = "GBR", category_name = "overall", metric_id = "use_case_work_pct")
```

A search of CRAN finds no other package for this index.
[hfhub](https://CRAN.R-project.org/package=hfhub) and
[huggingfaceR](https://CRAN.R-project.org/package=huggingfaceR) work
with everything on Hugging Face, the site where Anthropic publishes it,
but do not know what is in these files. Anthropic’s own code, in Python,
comes with the releases of February, March and September 2025.

## Installation

``` r

install.packages("aieconindex")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/aieconindex")
```

This page describes the development version. **The version on CRAN has
no monthly series, and some of its functions fail or give wrong
results**: the [change
log](https://charlescoverdale.github.io/aieconindex/news/) lists them.

You do not need a key. If you also install
[arrow](https://CRAN.R-project.org/package=arrow), the first download of
the monthly series is about 400 MB, not 1.9 GB.

## Examples

Five questions, from what people do with Claude to the jobs it may
reach.

### 1. Which work is it used for?

Each task belongs to an occupation, so the shares can be added up by
type of work. Naming the version and the release means that you get the
same numbers next year:

``` r

library(aieconindex)

work <- aei_panel(geo_id = "GLOBAL", category_name = "soc_occupation", hierarchy_level = 1,
                  metric_id = "pct", version = "v1.0", release = "2026-10")
latest <- work[work$date_start == as.Date("2026-10-01"), ]
latest <- latest[order(-latest$value), ]
head(data.frame(type_of_work = latest$node_name, percent = latest$value), 5)
#>                                     type_of_work percent
#> 1                      Computer and Mathematical   23.92
#> 2            Educational Instruction and Library   14.19
#> 3 Arts, Design, Entertainment, Sports, and Media   12.53
#> 4              Office and Administrative Support   10.29
#> 5                              Sales and Related    8.09
```

Computing comes first, with 24 per cent of conversations, then
education. This is the type of work, not the person’s job: a nurse who
asks for help with a broken web page counts under computing.

### 2. Has that changed?

``` r

types <- c("Computer and Mathematical" = "Computing", "Arts, Design, Entertainment, Sports, and Media" = "Arts and media",
           "Educational Instruction and Library" = "Education", "Office and Administrative Support" = "Office support")
colours <- c("#1f4e79", "#c0562f", "#3a7d44", "#8a6fa8")
changes <- attr(work, "aei_query")$breaks       # months in which the measurement changed

par(mar = c(2.5, 4, 2.5, 7), las = 1, bty = "l")
plot(range(work$date_start) + c(0, 20), c(0, 40), type = "n", xaxs = "i", yaxs = "i", xlab = "",
     ylab = "Per cent of conversations")
abline(v = changes$date_start[changes$date_start > min(work$date_start)], col = "grey75", lty = 2)
for (i in 1:4) {
  one <- work[work$node_name == names(types)[i], ]
  one <- one[order(one$date_start), ]
  lines(one$date_start, one$value, col = colours[i], lwd = 2.5)
  mtext(types[i], side = 4, at = tail(one$value, 1) + c(0, -0.3, 0.6, -0.4)[i], line = 0.4, col = colours[i])
}
title("What Claude is used for", adj = 0, font.main = 1)
```

![Line chart of the share of Claude conversations in four types of work,
each month from April 2024 to October 2026. Computing rises to a peak in
2025 and falls back. Arts and media falls. Office support
rises.](reference/figures/README-work-1.png)

Computing rose from 24 per cent to a peak of 37 per cent in March 2025,
then fell back to 24 per cent. Arts and media halved. Office work grew,
but 86 per cent of that growth came after March 2026. These are shares,
so a falling line does not mean that fewer people do it. The dashed
lines are months in which Anthropic changed how it measures: most of the
climb in office work comes after the first of them, so it may come from
the new sample. That is the next question.

### 3. Can I compare these two months?

``` r

changed <- aei_comparability(months = c("2025-10", "2026-10"), version = "v1.0")
changed[, c("label", "status")]
#> # AEI: comparability · release=v1.0 2025-10, 2026-10 · facet=claude_ai · 4 rows
#>                      label  status
#> 1          Sampling method   break
#> 2          Cowork coverage partial
#> 3            Session scope   break
#> 4 Chat and Cowork sampling   break
```

Not safely. Between October 2025 and October 2026 Anthropic changed how
it draws the sample and which products are in it, so part of any change
may come from that. `changed$note` explains each one.

### 4. Where is it used most?

The usage index divides a country’s share of the conversations that
could be located by its share of the working-age population, among the
countries published. Above 1 means more use than its population would
suggest:

``` r

index <- aei_panel(geo_level = "country", category_name = "overall", month = "2026-10",
                   metric_id = "usage_per_capita_index", version = "v1.0", release = "2026-10")
index <- index[order(-index$value), ]
head(data.frame(country = index$geo_id, index = index$value), 5)
#>   country index
#> 1     SGP  5.85
#> 2     AUS  5.64
#> 3     LUX  5.37
#> 4     CHE  5.29
#> 5     ISL  4.49
```

Singapore and Australia lead, at more than 5 times what their
populations would suggest. The lowest of the 118 places published is
Tanzania, at 0.07. A country with too few conversations is left out, so
a missing row is not a zero.

### 5. Which jobs are most exposed?

Anthropic also scores each occupation from 0 to 1. It takes the tasks
that a language model could do faster, and asks how far Claude is
already used for them at work, with more weight for tasks handed over in
full. It also rates how far robots could do its physical tasks, from 0
to 3.
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md)
reads any file, and
[`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md)
joins it to another table:

``` r

jobs <- aei_download("labor_market_impacts", "2026_12/job_exposure.csv")
robots <- aei_download("robot_exposure", "robot_exposure_occupations.csv")
robots <- robots[grepl("\\.00$", robots$onetsoc_code), ]    # one row for each occupation
robots$occ_code <- substr(robots$onetsoc_code, 1, 7)

both <- aei_link(jobs, robots, by = "occ_code")
both <- both[order(-both$observed_exposure), c("title", "observed_exposure", "robot_exposure_index")]
print(head(as.data.frame(both), 5), row.names = FALSE)
#>                             title observed_exposure robot_exposure_index
#>              Computer Programmers            0.7451               0.0000
#>                 Data Entry Keyers            0.7406               0.1045
#>  Customer Service Representatives            0.7011               0.0000
#>               Software Developers            0.6894               0.0000
#>               Database Architects            0.6728               0.0000
```

Programmers come first, and robots hardly touch any of the five. About
half of all occupations (52 per cent) score zero. The exposure scores
come from use of Claude in August and November 2025. They do not say
that a job will be lost. The [guide to
exposure](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.html)
explains what they can and cannot show.

## Functions

### Find and read files

| Function | What it does |
|----|----|
| [`aei_releases()`](https://charlescoverdale.github.io/aieconindex/reference/aei_releases.md) | Lists everything that Anthropic has published, newest first |
| [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md) | Lists the files in a release |
| [`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md) | Reads any file, including the exposure scores |

### Read the index

| Function | What it does |
|----|----|
| [`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md) | The monthly series: choose the places, months, categories and measures you want |
| [`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md) | The main table of one of the six older releases |
| [`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md) | The rows of that table for countries, US states or regions |
| [`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md) | The wording of each task and the occupations that do it, for the first three releases |

### Compare and join

| Function | What it does |
|----|----|
| [`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md) | Lists what changed in the measurement between two or more releases or months |
| [`aei_link()`](https://charlescoverdale.github.io/aieconindex/reference/aei_link.md) | Joins a table to your own data, and warns you if the keys do not match or rows are repeated |
| [`aei_cache_clear()`](https://charlescoverdale.github.io/aieconindex/reference/aei_cache_clear.md) | Deletes the files that the package has kept on your computer |

### Good to know

- **It is one company’s assistant.** The data say nothing about other AI
  tools, and nothing about how much Claude is used or whether use is
  growing
- **Every table remembers where it came from.** `attr(x, "aei_query")`
  holds the release, the file and the time it was read
- **Files are kept on your computer** after the first download, and the
  monthly ones are checked against their published fingerprints. If
  Hugging Face is down, saved files are used
- **Leave out `release` to get the newest month.** Give it, as above, to
  get the same numbers each time
- **Do not mix the older releases with the monthly series.** Anthropic
  says that they are not directly comparable
- **Two guides go further:** [the index in five
  charts](https://charlescoverdale.github.io/aieconindex/articles/five-charts.html)
  and [what observed exposure
  measures](https://charlescoverdale.github.io/aieconindex/articles/observed-exposure.html)

## Academic references

- Handa, K. et al. (2025). [Which Economic Tasks are Performed with AI?
  Evidence from Millions of Claude
  Conversations](https://arxiv.org/abs/2503.04761). *arXiv*. The paper
  that introduced the index: read it for the method
- Tamkin, A. et al. (2024). [Clio: Privacy-Preserving Insights into
  Real-World AI Use](https://arxiv.org/abs/2412.13678). *arXiv*. How
  conversations are summarised without people having to read them
- Felten, E., Raj, M. and Seamans, R. (2021). [Occupational, industry,
  and geographic exposure to artificial intelligence: A novel dataset
  and its potential uses](https://doi.org/10.1002/smj.3286). *Strategic
  Management Journal*, 42(12), 2195-2217. A measure of exposure that is
  not based on use, to compare with

## Related packages

| Package | What it adds |
|----|----|
| [ons](https://github.com/charlescoverdale/ons) | UK jobs and pay, from the Office for National Statistics |
| [fred](https://github.com/charlescoverdale/fred) | US employment, output and thousands of other series |
| [readoecd](https://github.com/charlescoverdale/readoecd) | Output, inflation, unemployment and tax for the 38 members of the OECD |
| [evaluatellm](https://github.com/charlescoverdale/evaluatellm) | Standard errors and sample sizes for tests of language models |
| [hfhub](https://CRAN.R-project.org/package=hfhub) | Downloads of any other dataset on Hugging Face |

## Licence

The package is under the MIT licence. Anthropic publishes the data under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), which asks
you to credit the source: the [page of the
dataset](https://huggingface.co/datasets/Anthropic/EconomicIndex) gives
the citation for each release.

The data include information from the [O\*NET 20.1, 27.2, 29.3 and 30.2
Databases](https://www.onetcenter.org/db_releases.html) by the U.S.
Department of Labor, Employment and Training Administration (USDOL/ETA),
used under the [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
licence. O\*NET® is a trademark of USDOL/ETA. Anthropic has modified all
or some of this information. USDOL/ETA has not approved, endorsed, or
tested these modifications. This package is not affiliated with or
endorsed by Anthropic.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/aieconindex/issues).

## Keywords

Anthropic Economic Index, Claude, artificial intelligence, labour
market, occupations, tasks, O\*NET, automation, augmentation, AI
exposure, robot exposure, technology adoption, Hugging Face, economics,
R
