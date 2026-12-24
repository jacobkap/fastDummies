# Slow, plain versions of what dummy_cols() and dummy_rows() should give.
# The tests compare the real functions with these on many made-up inputs.

# The dummy column for `value` made from vector `x`: 1 where x is `value`,
# 0 where it is not, and NA where x is NA. The dummy for NA itself is 1 where
# x is NA and 0 elsewhere. With `split`, a row counts if any of its parts,
# with spaces trimmed, is `value`.
reference_dummy <- function(x, value, split = NULL) {
  x <- as.character(x)
  if (is.na(value)) {
    return(as.integer(is.na(x)))
  }
  if (is.null(split)) {
    hit <- x == value
  } else {
    hit <- vapply(strsplit(x, split, fixed = TRUE),
                  function(parts) any(trimws(parts) == value),
                  logical(1))
  }
  out <- as.integer(hit)
  out[is.na(x)] <- NA_integer_
  out
}

# The distinct values of `x` that dummy_cols() should make columns for,
# in no particular order.
reference_values <- function(x, split = NULL, ignore_na = FALSE) {
  if (is.factor(x)) {
    values <- levels(x)
    if (anyNA(x)) values <- c(values, NA)
  } else {
    values <- unique(as.character(x))
  }
  if (!is.null(split)) {
    values <- unique(trimws(unlist(strsplit(values, split, fixed = TRUE))))
  }
  if (ignore_na) values <- values[!is.na(values)]
  values
}

# Every combination of the distinct values of `columns` in `df`, as
# one string per row with a separator that the made-up data never holds.
combination_keys <- function(df, columns) {
  df <- as.data.frame(df)
  do.call(paste, c(lapply(df[columns], as.character), sep = "\r"))
}
