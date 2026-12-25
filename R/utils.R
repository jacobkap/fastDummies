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

# Adds a column of zeros (integer) for each of new_names, with the same
# results as .data[, new_names] <- 0L on a data.frame, which is what
# dummy_cols() used before. That route is slow inside this package,
# because data.table sends `[<-` to the data.frame method here. The rules,
# from base R's `[<-.data.frame`:
# - A name that is already a column replaces that column (its first match).
# - Other names become new columns at the end, one for each, repeats too.
# - An existing column named twice is an error.
# - Zero rows is an error; the message depends on how many names.
#   For these errors the old route itself runs, so they stay the same.
# - After adding a column, all names are made unique (x, x.1, ...).
# - The table's own attributes, such as a key or index, are kept as is.
add_zero_columns <- function(.data, new_names) {
  positions <- match(new_names, names(.data))
  # Zero rows, or an existing column named twice, is an error on the old
  # route. Run the old route itself there, so the error is the same in
  # every detail (message, call and class).
  if (nrow(.data) == 0L || anyDuplicated(positions[!is.na(positions)])) {
    .data[, new_names] <- 0L
    return(.data)
  }
  n_rows <- nrow(.data)
  # The table's own attributes (key, index, any others and data.table's
  # self reference), in order. set() drops or edits a key or index when
  # its column is replaced, so keep true copies, not references.
  kept_attributes <- attributes(.data)
  kept_attributes <- kept_attributes[setdiff(names(kept_attributes),
                                             c("names", "class", "row.names"))]
  kept_attributes <- lapply(kept_attributes, data.table::copy)
  # Replace the columns that already exist. integer() makes a new vector
  # each time, so no two columns share memory.
  replaced <- which(!is.na(positions))
  if (length(replaced) > 0) {
    data.table::set(.data, j = positions[replaced],
                    value = lapply(replaced, function(k) integer(n_rows)))
  }
  # Add the others at the end under placeholder names, then rename them,
  # so a repeated name still gets a column of its own. No name in use
  # starts with the placeholder (a name can be NA). Columns are added in
  # batches, because data.table warns when a table has over 10,000 empty
  # column slots.
  added <- new_names[is.na(positions)]
  placeholder <- ".fastDummies_new_column"
  while (any(startsWith(c(names(.data), new_names), placeholder),
             na.rm = TRUE)) {
    placeholder <- paste0(placeholder, "_")
  }
  batch_size <- 5000L
  done <- 0L
  while (done < length(added)) {
    batch <- added[(done + 1L):min(done + batch_size, length(added))]
    .data <- data.table::alloc.col(.data, length(batch))
    first_new <- ncol(.data) + 1L
    data.table::set(.data, j = paste0(placeholder, seq_along(batch)),
                    value = lapply(batch, function(x) integer(n_rows)))
    data.table::setnames(.data, first_new:ncol(.data), batch)
    done <- done + length(batch)
  }
  if (length(added) > 0 && anyDuplicated(names(.data))) {
    data.table::setnames(.data, make.unique(names(.data)))
  }
  # Put the attributes back as the old route left them: the table's own
  # attributes in their first order, then class, then names. The self
  # reference gets one from another table, so the alloc.col() below sees
  # it as broken. It then makes a fresh shallow copy with names last and
  # the usual room for more columns, as the old route's own alloc.col()
  # did, and writes a true self reference in the same place.
  kept_attributes[[".internal.selfref"]] <-
    attr(data.table::data.table(), ".internal.selfref")
  for (a in names(kept_attributes)) {
    data.table::setattr(.data, a, NULL)
    data.table::setattr(.data, a, kept_attributes[[a]])
  }
  class_value <- class(.data)
  data.table::setattr(.data, "class", NULL)
  data.table::setattr(.data, "class", class_value)
  data.table::alloc.col(.data, getOption("datatable.alloccol"))
}
