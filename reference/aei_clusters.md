# Fetch the request hierarchy of the September 2025 release

Anthropic groups what people ask Claude for into a hierarchy of
clusters, using its Clio system. The 2025-09-15 release ships the
hierarchy as a tree, with a description of each cluster, for Claude.ai
and for the first-party API. This function fetches one of them as a
nested list. No other release ships a tree.

## Usage

``` r
aei_clusters(
  release = "2025-09-15",
  source = c("claude_ai", "1p_api"),
  use_cache = TRUE
)
```

## Arguments

- release:

  A release identifier. The default, `"2025-09-15"`, is the only release
  with a tree.

- source:

  Character. Either `"claude_ai"` or `"1p_api"`.

- use_cache:

  Logical. If `TRUE` (the default), use the local cache when present.

## Value

The request hierarchy as a nested list.

## Details

Clio (Tamkin et al. 2024) summarises conversations and then groups them
at several levels, leaving out clusters that fail its privacy checks.
The result is a list with one element, `request_hierarchy`, which holds
the broadest clusters (level 2: 25 for `"claude_ai"`, 31 for
`"1p_api"`). Each cluster has `level`, `cluster_name`,
`cluster_description` and `children`, a list of clusters one level down,
to level 0. The tree has no counts or shares. Those are in the usage
table, by name: rows of
[`aei_index()`](https://charlescoverdale.github.io/aieconindex/reference/aei_index.md)
with `facet == "request"`.

The other releases with request clusters (2026-01-15, 2026-03-24,
2026-06-26 and the monthly series) give their names, levels and shares
in the usage table and no tree. In the monthly series they are
`category_name = "request"` in
[`aei_panel()`](https://charlescoverdale.github.io/aieconindex/reference/aei_panel.md).
The clusters were built again for most releases, so names seldom match
from one to the next.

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
try({
  tree <- aei_clusters()
  top <- tree$request_hierarchy
  length(top)
  # The broadest clusters, and the ones inside the first of them
  head(vapply(top, function(x) x$cluster_name, ""), 3)
  vapply(top[[1]]$children, function(x) x$cluster_name, "")
})
options(op)
# }
```
