check_type <- function(.data) {
  if (data.table::is.data.table(.data)) {
    data_type <- "is_data_table"
  } else if (tibble::is_tibble(.data)) {
    data_type <- "is_tibble"
  } else {
    data_type <- "is_data_frame"
  }

  return(data_type)
}

fix_data_type <- function(.data, data_type) {
  if (data_type == "is_data_frame") {
    .data <- as.data.frame(.data, stringsAsFactors = FALSE)
  } else if (data_type == "is_tibble") {
    .data <- tibble::as_tibble(.data)
  }

  return(.data)
}

# Rows of x that equal each of values, as a list in the order of values.
# A value that repeats gets its rows only at its first position. NA in
# x matches NA in values.
rows_by_value <- function(x, values) {
  first_match <- data.table::chmatch(x, values, nomatch = 0L)
  split(seq_along(x), factor(first_match, levels = seq_along(values)))
}
