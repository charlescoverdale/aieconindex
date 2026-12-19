# Subset method for aei_tbl

Preserves the `aei_tbl` class and `aei_query` attribute when subsetting.

## Usage

``` r
# S3 method for class 'aei_tbl'
x[i, j, ..., drop = TRUE]
```

## Arguments

- x:

  An `aei_tbl`.

- i:

  Row selector.

- j:

  Column selector.

- ...:

  Other arguments passed to `[.data.frame`.

- drop:

  Logical. As in `[.data.frame`.

## Value

An `aei_tbl` (or a vector if `drop` collapses the result).
