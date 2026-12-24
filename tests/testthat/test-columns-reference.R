# dummy_cols() against the plain reference in helper-reference.R, on seeded
# made-up data. The values avoid cases with known open bugs (text "NA" next
# to a real NA, numbers that print alike, names that clash), which have
# their own tests.

make_column <- function(n, n_values, factor, na) {
  values <- sample(letters[seq_len(n_values)], n, replace = TRUE)
  if (na) values[sample(n, max(1, n %/% 5))] <- NA
  if (factor) {
    # Levels in a shuffled order, with one unused level.
    values <- factor(values, levels = sample(c(letters[seq_len(n_values)], "zz")))
  }
  values
}

make_split_column <- function(n, n_values, na) {
  values <- vapply(seq_len(n), function(i) {
    parts <- sample(letters[seq_len(n_values)], sample(seq_len(min(3, n_values)), 1))
    paste(parts, collapse = sample(c(";", "; "), 1))
  }, character(1))
  if (na) values[sample(n, max(1, n %/% 5))] <- NA
  values
}

check_against_reference <- function(df, columns, result, split = NULL,
                                    ignore_na = FALSE, info = "") {
  expect_identical(names(result)[seq_along(df)], names(df), info = info)
  for (column in columns) {
    values <- reference_values(df[[column]], split, ignore_na)
    expected_names <- paste0(column, "_", values)
    made <- setdiff(names(result), names(df))
    made <- made[startsWith(made, paste0(column, "_"))]
    expect_setequal(made, expected_names)
    for (i in seq_along(values)) {
      expect_identical(as.integer(result[[expected_names[i]]]),
                       reference_dummy(df[[column]], values[i], split),
                       info = paste(info, expected_names[i]))
    }
  }
}

test_that("dummy_cols matches the reference on made-up data", {
  set.seed(20261223)
  for (case in 1:40) {
    n <- sample(c(1, 2, 5, 30), 1)
    df <- data.frame(
      id = seq_len(n),
      a  = make_column(n, sample(1:4, 1), factor = runif(1) < 0.5, na = runif(1) < 0.5),
      b  = make_column(n, sample(1:6, 1), factor = runif(1) < 0.5, na = runif(1) < 0.5),
      stringsAsFactors = FALSE
    )
    ignore_na <- runif(1) < 0.3
    for (type in names(input_classes)) {
      result <- dummy_cols(as_type(df, type), ignore_na = ignore_na)
      check_against_reference(df, c("a", "b"), result, ignore_na = ignore_na,
                              info = paste("case", case, type))
    }
  }
})

test_that("dummy_cols with split matches the reference on made-up data", {
  set.seed(1223)
  for (case in 1:25) {
    n <- sample(c(1, 3, 20), 1)
    df <- data.frame(id = seq_len(n),
                     pets = make_split_column(n, sample(2:5, 1), na = runif(1) < 0.5),
                     stringsAsFactors = FALSE)
    for (type in names(input_classes)) {
      result <- dummy_cols(as_type(df, type), select_columns = "pets", split = ";")
      check_against_reference(df, "pets", result, split = ";",
                              info = paste("split case", case, type))
    }
  }
})

test_that("remove_first_dummy drops only the first dummy of each column", {
  # Every column has two values or more. A column left with no dummy has
  # its own test.
  two_or_more <- function(n, factor) {
    values <- make_column(n, sample(2:4, 1), factor = FALSE, na = FALSE)
    values[1:2] <- c("a", "b")
    if (factor) values <- factor(values, levels = sample(unique(c(values, "zz"))))
    values
  }
  set.seed(7)
  for (case in 1:20) {
    n <- sample(c(2, 10), 1)
    df <- data.frame(a = two_or_more(n, factor = runif(1) < 0.5),
                     b = two_or_more(n, factor = runif(1) < 0.5),
                     stringsAsFactors = FALSE)
    all_dummies <- dummy_cols(df, return_generated_variables = TRUE)
    fewer <- dummy_cols(df, remove_first_dummy = TRUE, return_generated_variables = TRUE)
    first_of <- function(col) all_dummies[startsWith(all_dummies, paste0(col, "_"))][1]
    expect_identical(fewer, setdiff(all_dummies, c(first_of("a"), first_of("b"))),
                     info = paste("case", case))
  }
})

test_that("return_generated_variables gives the names of the new columns", {
  df <- data.frame(id = 1:6,
                   pets = c("cat", "dog;cat", NA, "dog", "bird", "cat"),
                   size = factor(c("s", "m", "l", "m", NA, "s"), levels = c("s", "m", "l")),
                   stringsAsFactors = FALSE)
  settings <- list(
    list(),
    list(select_columns = "size"),
    list(ignore_na = TRUE),
    list(remove_first_dummy = TRUE),
    list(remove_most_frequent_dummy = TRUE),
    list(select_columns = "pets", split = ";"),
    list(remove_selected_columns = TRUE)
  )
  for (setting in settings) {
    full <- do.call(dummy_cols, c(list(df), setting))
    names_only <- do.call(dummy_cols, c(list(df), setting,
                                        list(return_generated_variables = TRUE)))
    expect_identical(names_only, setdiff(names(full), names(df)),
                     info = paste(names(setting), collapse = ", "))
  }
})

test_that("a data.table given to dummy_cols is not changed", {
  dt <- data.table::data.table(a = c("x", "y", NA), n = 1:3)
  before <- data.table::copy(dt)
  dummy_cols(dt)
  dummy_cols(dt, remove_selected_columns = TRUE)
  dummy_cols(dt, select_columns = "a", split = ";")
  expect_identical(names(dt), names(before))
  expect_identical(as.data.frame(dt), as.data.frame(before))
})

test_that("dummy_cols makes dummies from logical, Date, integer and ordered columns", {
  df <- data.frame(l = c(TRUE, FALSE, NA),
                   d = as.Date(c("2020-01-01", "2021-05-01", "2020-01-01")),
                   i = c(3L, 1L, 3L),
                   o = factor(c("lo", "hi", "lo"), levels = c("lo", "hi"), ordered = TRUE))
  result <- dummy_cols(df, select_columns = c("l", "d", "i", "o"))
  expect_identical(setdiff(names(result), names(df)),
                   c("l_FALSE", "l_TRUE", "l_NA",
                     "d_2020-01-01", "d_2021-05-01",
                     "i_1", "i_3",
                     "o_lo", "o_hi"))
  expect_identical(result$l_TRUE, c(1L, 0L, NA))
  expect_identical(result$l_NA, c(0L, 0L, 1L))
  expect_identical(result$`d_2020-01-01`, c(1L, 0L, 1L))
  expect_identical(result$i_3, c(1L, 0L, 1L))
  expect_identical(result$o_hi, c(0L, 1L, 0L))

  # Ordered factors are picked by default.
  expect_identical(dummy_cols(df["o"], return_generated_variables = TRUE),
                   c("o_lo", "o_hi"))
})

test_that("dummy_cols takes a bare factor vector", {
  result <- dummy_cols(factor(c("b", "a", "b"), levels = c("b", "a")))
  expect_identical(names(result), c(".data", ".data_b", ".data_a"))
  expect_identical(result$.data_a, c(0L, 1L, 0L))
})
