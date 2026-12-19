# Fetch the request-hierarchy tree for a release

The Anthropic Economic Index groups Claude requests into a multi-level
hierarchy of clusters using the Clio privacy-preserving system. From the
2025-09-15 release onwards each release ships these trees as JSON files.
This function fetches the relevant tree as a parsed nested list.

## Usage

``` r
aei_clusters(
  release = "latest",
  source = c("claude_ai", "1p_api"),
  use_cache = TRUE
)
```

## Arguments

- release:

  A release identifier. See
  [`aei_files()`](https://charlescoverdale.github.io/aieconindex/reference/aei_files.md).

- source:

  Character. Either `"claude_ai"` or `"1p_api"`.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

The parsed request hierarchy as a nested list.

## Details

Clusters are produced by the Clio system (Tamkin et al. 2024), which
summarises requests into facets, then groups them into a tree where each
level represents a coarser grouping. The JSON returned has one entry per
top-level cluster, each with `name`, optional `description`, optional
`count`, and a list of `children` mirroring the same shape. Cluster
summaries that fail Clio's privacy checks (low cell counts, identifying
information) are dropped before the tree is published.

Releases before 2025-09-15 do not contain request-hierarchy trees.

## References

Tamkin, A. et al. (2024). Clio: Privacy-Preserving Insights into
Real-World AI Use. arXiv:2412.13678. <https://arxiv.org/abs/2412.13678>

## See also

Other core data:
[`aei_download()`](https://charlescoverdale.github.io/aieconindex/reference/aei_download.md),
[`aei_geography()`](https://charlescoverdale.github.io/aieconindex/reference/aei_geography.md),
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md),
[`aei_labor_market()`](https://charlescoverdale.github.io/aieconindex/reference/aei_labor_market.md),
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md),
[`aei_robot_exposure()`](https://charlescoverdale.github.io/aieconindex/reference/aei_robot_exposure.md),
[`aei_task_matches()`](https://charlescoverdale.github.io/aieconindex/reference/aei_task_matches.md),
[`aei_tasks()`](https://charlescoverdale.github.io/aieconindex/reference/aei_tasks.md)

## Examples

``` r
# \donttest{
op <- options(aieconindex.cache_dir = tempdir())
tree <- aei_clusters("2025-09-15")
length(tree)
options(op)
# }
```
