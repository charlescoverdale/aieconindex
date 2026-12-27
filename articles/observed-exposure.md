# What observed exposure measures

There are two ways to ask how exposed a job is to AI. The first asks
what AI *could* do. Eloundou and co-authors (2023) rated every task in
the US O\*NET database for whether a large language model, alone or with
added software, could at least halve the time it takes. That is
theoretical exposure, and it says nothing about whether anyone uses AI
that way.

The second asks what people *are* doing with it. The Anthropic Economic
Index is this kind: it samples real conversations with Claude and
records what they were about. Anthropic calls exposure measured this way
*observed exposure*. It is closer to behaviour, and narrower: it sees
one company’s products and only the uses people bring to them.

This article explains what that means for the numbers aieconindex
returns. All of them come from Anthropic’s documentation of version
`v1.0` and its labour market research, and every figure quoted is
computed from the data when the page is built.

## Conversations, not people

Each month Anthropic samples a fixed number of conversations every hour.
For `claude_ai` the unit is a chat or Cowork session active in a given
hour (until September 2026, a day of a session for Cowork). A classifier
model (Claude Sonnet 4.6, for every month of `v1.0`) reads each
transcript and assigns it to a task in O\*NET’s hierarchy of work
activities.

The occupation comes from the task, not from the user. In Anthropic’s
words, occupations “describe what the person was doing, not who was
doing it”. A student who asks for help with a regression is likely to
count towards the tasks of statisticians, and a shop owner drafting a
contract towards those of lawyers. When O\*NET lists the same task under
several occupations, the conversation is split equally among them, so
each conversation counts once in total.

Two things follow. An occupation’s share is not a count of workers in
that occupation who use Claude. And the occupation codes are American:
O\*NET-SOC describes US jobs, and every country’s conversations are
mapped onto it. A UK analysis that joins these shares to UK employment
needs a crosswalk from SOC 2018 (US) to SOC 2020 (UK), and inherits its
imperfections.

## Shares, not volumes

Every value is a share or an average within one source, one geography
and one month. Anthropic is explicit that the values “do not measure
total usage or its growth”. If use of Claude doubled everywhere and
nothing else changed, every number in the file would stay the same.

The usage index for countries is relative twice over. It is a country’s
share of located conversations divided by its share of the working-age
population, and the shares are taken among the countries published that
month. 102 countries were published in June 2024 and 118 in October
2026. The UK’s index fell from 3.70 to 2.89 over that time. That says
the UK’s share of conversations shrank relative to its share of the
population among the countries published. UK use may still have grown,
if use elsewhere grew faster, and the set of countries changed too. The
index cannot tell these apart, and it says nothing about volumes.

Hours are sampled equally, so quiet hours carry more weight than their
traffic would give them: nights and weekends count for more than they
would in a sample of all conversations.

## Missing is not zero

A value is published only if the cell passes Anthropic’s aggregation
thresholds and a minimum sample for that geography. A missing row means
the cell was not published, not that nobody did that task. In October
2026 the file publishes 730 detailed occupations for the world, 609 for
the US and 418 for the UK. Rare tasks, small countries and subregions
are the most affected, and their values are the noisiest.

Shares within a category need not sum to 100: rounding, unpublished
cells and conversations that could not be classified all take a little
away.

## Where a conversation comes from

Locations come from IP addresses. Conversations from VPNs, proxies and
data centres are not located: they count towards the global figures but
no country’s. Anthropic warns that subregions are less accurate than
countries. For the UK the subregions are the four nations, and England
had 93.7% of located UK use in October 2026. Against population shares
that leaves Scotland, Wales and Northern Ireland well below England per
person, which may say as much about geolocation as about use. In April
and May 2024 a smaller share of conversations could be located at all,
so country shares of usage in those months may be too low.

## From conversations to jobs: the exposure score

Anthropic’s labour market research turns the usage into one score per
occupation, published as `job_exposure` and read by
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md).
Massenkoff and McCrory (March 2026) build it in four steps:

1.  Start from the tasks a language model could theoretically speed up,
    using the Eloundou et al. ratings.
2.  Count a task as covered if it has seen enough work-related use in
    Claude traffic. The usage comes from the August and November 2025
    samples.
3.  Give fully automated use full weight and augmentative use, where the
    person stays in the loop, half weight.
4.  Average task coverage to the occupation, weighting each task by the
    share of working time spent on it.

The score runs from 0 to 1. Across the 756 occupations in the December
2026 scores, 391 (51.7%) score zero: none of their tasks was both in
reach of a language model on those ratings and seen often enough in work
use to pass the threshold. The most exposed are:

| Occupation                       | SOC code | Observed exposure |
|:---------------------------------|:---------|------------------:|
| Computer Programmers             | 15-1251  |              0.75 |
| Data Entry Keyers                | 43-9021  |              0.74 |
| Customer Service Representatives | 43-4051  |              0.70 |
| Software Developers              | 15-1252  |              0.69 |
| Database Architects              | 15-1243  |              0.67 |

There are two vintages. The March 2026 scores matched the usage,
classified against O*NET 20.1, to O*NET 27.2 tasks by exact text. The
December 2026 scores re-match it through a new crosswalk, which
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md)
returns: of its 19,530 task rows, 16,687 match on exact text, 866 once
punctuation is removed, 441 on task ID, 427 by text similarity, and
1,109 not at all. The two vintages correlate at 0.97 across occupations,
and 90 occupations score higher in December, one lower and the rest the
same. Pass `vintage = "2026_03"` to reproduce the March report.

## What observed exposure does not measure

**Displacement.** A high score says that people use Claude for an
occupation’s tasks, not that its workers are losing their jobs.
Anthropic’s March research found no systematic rise in unemployment for
highly exposed workers since late 2022, and suggestive evidence that
hiring of 22 to 25 year olds into exposed occupations has slowed.

**Adoption by workers or firms.** The data see conversations, not who
employs the person having them, and only on Anthropic’s products. Use of
other AI tools is invisible.

**Physical work.** A language model cannot lay bricks. Anthropic rates
physical tasks separately, in its robot exposure data, read by
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md).
Claude Opus 5, with web search, placed each physical O\*NET 29.3 task in
a tier from E0 (no robot could do it) to E3, and each occupation’s index
is the time-weighted average of its task tiers, from 0 to 3. The two
measures pick out different jobs:

![Scatter of 756 occupations, observed exposure to Claude use on the
horizontal axis from 0 to 0.75 and robot exposure index on the vertical
axis from 0 to 2.2. Most points sit close to one of the two axes:
occupations high on one score are low on the other. The correlation is
-0.40. No occupation has observed exposure above 0.3 and a robot index
above 1. Computer programmers score highest on observed exposure; taxi
drivers highest on robot exposure.](figures/exposure-robots-chart-1.png)

**The capability frontier.** The theoretical ratings that gate step 1
date from early 2023. Tasks that models have learned since then can only
enter the score once the ratings are updated.

## When measurement changes

Within `v1.0` Anthropic documents several months where how the data are
produced changed. A change in a series across one of these months may be
a change in measurement, not in use.
[`aei_breaks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_breaks.md)
returns them as dates, and
[`aei_break_dummies()`](https://charlescoverdale.github.io/aieconindex/reference/aei_break_dummies.md)
turns them into regression dummies:

| Month          | Source      | Type    | Change                   |
|:---------------|:------------|:--------|:-------------------------|
| April 2024     | claude_ai   | caveat  | Geolocation coverage     |
| May 2024       | claude_ai   | caveat  | Geolocation coverage     |
| April 2026     | claude_ai   | break   | Sampling method          |
| April 2026     | claude_ai   | partial | Cowork coverage          |
| April 2026     | claude_code | partial | Series start             |
| April 2026     | 1p_api      | partial | Series start             |
| August 2026    | 1p_api      | break   | API traffic scope        |
| September 2026 | claude_ai   | break   | Session scope            |
| September 2026 | claude_code | break   | Session scope            |
| October 2026   | claude_ai   | break   | Chat and Cowork sampling |

April and May 2026 were also rebuilt in `v1.0`, so their values differ
from the dated release of 2026-06-26. More broadly, Anthropic says the
dated releases of 2025 and 2026 are not directly comparable with `v1.0`.
[`aei_comparability()`](https://charlescoverdale.github.io/aieconindex/reference/aei_comparability.md)
lists every documented difference between two releases, or two months.

## In R

``` r

library(aieconindex)

# Shares of conversations, by month, country and category
aei_panel("claude_ai", geo_id = "GBR", category_name = "soc_occupation",
          hierarchy_level = 1, metric_id = "pct")

# Observed exposure by occupation, and the task crosswalk behind it
aei_labor_market("job_exposure", vintage = "2026_12")
aei_task_matches()

# Robot exposure, by occupation or task
aei_robot_exposure("occupations")

# Where measurement changes
aei_breaks("v1.0")
```

## Sources

- Anthropic, [Anthropic Economic Index data
  documentation](https://huggingface.co/datasets/Anthropic/EconomicIndex/blob/main/v1.0/README.md),
  release-2026-10, version v1.0.
- Massenkoff, M. and McCrory, P. (2026), [Labor market impacts of AI: A
  new measure and early
  evidence](https://www.anthropic.com/research/labor-market-impacts),
  Anthropic, 5 March.
- Anthropic,
  [labor_market_impacts](https://huggingface.co/datasets/Anthropic/EconomicIndex/tree/main/labor_market_impacts)
  and
  [robot_exposure](https://huggingface.co/datasets/Anthropic/EconomicIndex/tree/main/robot_exposure)
  on Hugging Face.
- Eloundou, T., Manning, S., Mishkin, P. and Rock, D. (2023), [GPTs are
  GPTs: An early look at the labor market impact potential of large
  language models](https://arxiv.org/abs/2303.10130).
