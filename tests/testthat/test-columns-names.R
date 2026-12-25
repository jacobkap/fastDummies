# How dummy_cols() adds the new columns to the data: names, order,
# attributes, and leaving the caller's data alone.

test_that("new columns go after the old ones, in value order", {
  df <- data.frame(g = c("b", "a", "b"), n = 1:3)
  result <- dummy_cols(df)
  expect_named(result, c("g", "n", "g_a", "g_b"))
  expect_identical(result$g_a, c(0L, 1L, 0L))
  expect_identical(result$g_b, c(1L, 0L, 1L))
})

test_that("a data.table keeps its key, index and attributes", {
  keyed <- data.table::data.table(g = c("a", "b", "a"), n = 1:3)
  data.table::setkey(keyed, g)
  expect_identical(data.table::key(dummy_cols(keyed)), "g")

  indexed <- data.table::data.table(g = c("a", "b", "a"), n = 1:3)
  data.table::setindex(indexed, n)
  expect_identical(data.table::indices(dummy_cols(indexed)), "n")

  noted <- data.table::data.table(g = c("a", "b", "a"), n = 1:3)
  data.table::setattr(noted, "note", "kept")
  expect_identical(attr(dummy_cols(noted), "note"), "kept")
})

test_that("a data.frame keeps its attributes and column attributes", {
  df <- data.frame(g = c("a", "b", "a"), n = 1:3)
  attr(df, "note") <- "kept"
  attr(df$g, "label") <- "Group"
  result <- dummy_cols(df)
  expect_identical(attr(result, "note"), "kept")
  expect_identical(attr(result$g, "label"), "Group")
})

test_that("a list column passes through", {
  df <- data.frame(g = c("a", "b"))
  df$l <- list(1, 2:3)
  result <- dummy_cols(df)
  expect_identical(result$l, list(1, 2:3))
  expect_named(result, c("g", "l", "g_a", "g_b"))
})

test_that("remove_selected_columns drops only the source column", {
  # A one-column input takes its own path through the code.
  expect_named(dummy_cols(c("b", "a", NA), remove_selected_columns = TRUE),
               c(".data_a", ".data_b", ".data_NA"))
  expect_named(dummy_cols(data.frame(g = c("b", "a")),
                          remove_selected_columns = TRUE),
               c("g_a", "g_b"))
  expect_named(dummy_cols(data.frame(g = c("b", "a"), n = 1:2),
                          remove_selected_columns = TRUE),
               c("n", "g_a", "g_b"))
})

test_that("the caller's data.table is never changed", {
  fresh <- data.table::data.table(g = c("a", "b", "a"), n = 1:3)
  # Read back from disk: no spare column slots.
  path <- tempfile(fileext = ".rds")
  saveRDS(fresh, path)
  from_disk <- readRDS(path)
  # Many spare column slots, so new columns could be added in place.
  spare <- data.table::alloc.col(data.table::copy(fresh), 2000)

  for (dt in list(fresh, from_disk, spare)) {
    before <- data.table::copy(dt)
    result <- dummy_cols(dt)
    expect_identical(names(dt), c("g", "n"))
    expect_identical(as.list(dt), as.list(before))
    expect_named(result, c("g", "n", "g_a", "g_b"))
  }
})

test_that("a column with any name is kept, even one used inside the code", {
  # dummy_cols() adds new columns under temporary names first.
  df <- data.frame(g = c("a", "b"), .fastDummies_new_column = 7:8,
                   .fastDummies_new_column1 = 5:6)
  result <- dummy_cols(df)
  expect_named(result, c("g", ".fastDummies_new_column",
                         ".fastDummies_new_column1", "g_a", "g_b"))
  expect_identical(result$.fastDummies_new_column, 7:8)
  expect_identical(result$.fastDummies_new_column1, 5:6)
})

test_that("a key or index on a column that gets new values is dropped", {
  # Otherwise data.table would trust a sort order that is no longer true.
  keyed <- data.table::data.table(g = c("b", "a"), g_a = c(5L, 9L))
  data.table::setkey(keyed, g_a)
  result <- dummy_cols(keyed)
  expect_identical(result$g_a, c(0L, 1L))
  expect_null(data.table::key(result))

  indexed <- data.table::data.table(g = c("b", "a"), g_a = c(5L, 9L))
  data.table::setindex(indexed, g_a)
  result <- dummy_cols(indexed)
  expect_identical(result$g_a, c(0L, 1L))
  expect_null(data.table::indices(result))
})

test_that("split works when every value is empty", {
  df <- data.frame(x = factor(c("", ""), levels = c("", "b")))
  result <- dummy_cols(df, split = ",")
  expect_named(result, c("x", "x_b"))
  expect_identical(result$x_b, c(0L, 0L))
})

test_that("adding over 10,000 columns at once gives no warning", {
  # data.table warns when a table has more than 10,000 empty column slots.
  expect_no_warning(
    result <- add_zero_columns(data.table::data.table(a = 1L),
                               paste0("n", 1:10050))
  )
  expect_identical(ncol(result), 10051L)
  expect_identical(result$n10050, 0L)
})

test_that("a column whose name is NA is kept", {
  df <- data.frame(x = c("a", "b"), y = 1:2)
  names(df)[2] <- NA
  result <- dummy_cols(df)
  expect_identical(names(result), c("x", NA, "x_a", "x_b"))
  expect_identical(result[[2]], 1:2)
  expect_identical(result$x_a, c(1L, 0L))
})

# The tests below pin what dummy_cols() does today in odd cases. Each one
# is a bug or question on the review page. When a fix is decided, its
# test here changes with it.

test_that("today: a column with a new dummy's name is overwritten", {
  df <- data.frame(g = c("a", "b"), g_a = c(9L, 9L))
  result <- dummy_cols(df)
  expect_named(result, c("g", "g_a", "g_b"))
  expect_identical(result$g_a, c(1L, 0L))
})

test_that("today: two values with the same dummy name get .1", {
  # "NA" as text and a real NA both give the name g_NA.
  df <- data.frame(g = c("NA", NA, "b"))
  result <- dummy_cols(df)
  expect_named(result, c("g", "g_b", "g_NA", "g_NA.1"))
  expect_identical(result$g_b, c(0L, NA, 1L))
  expect_identical(result$g_NA, c(1L, 1L, 0L))
  expect_identical(result$g_NA.1, c(0L, 0L, 0L))
})

test_that("today: repeated column names in the input get .1", {
  df <- data.frame(g = c("a", "b"), g_a = 1:2, g_a = 3:4, check.names = FALSE)
  result <- dummy_cols(df)
  expect_named(result, c("g", "g_a", "g_a.1", "g_b"))
  expect_identical(result$g_a, c(1L, 0L))
  expect_identical(result$g_a.1, 3:4)
})

test_that("today: repeated input names stay when no dummy is new", {
  df <- data.frame(g = c("a", "a"), g_a = 1:2, g_a = 3:4, check.names = FALSE)
  result <- dummy_cols(df)
  expect_named(result, c("g", "g_a", "g_a"))
  expect_identical(result[[2]], c(1L, 1L))
  expect_identical(result[[3]], 3:4)
})

test_that("today: a column left with no dummies gets an empty one named g_", {
  df <- data.frame(g = c("a", "a"))
  result <- dummy_cols(df, remove_first_dummy = TRUE)
  expect_named(result, c("g", "g_"))
  expect_identical(result$g_, c(0L, 0L))
})

error_call <- function(expr) {
  conditionCall(tryCatch(expr, error = function(e) e))
}

test_that("today: zero rows give an error", {
  expect_error(dummy_cols(data.frame(g = character(0))),
               "replacement has 1 row, data has 0", fixed = TRUE)
  expect_identical(error_call(dummy_cols(data.frame(g = character(0)))),
                   quote(`[<-.data.frame`(x, i, j, value)))
  two_levels <- data.frame(g = factor(character(0), levels = c("a", "b")))
  expect_error(dummy_cols(two_levels), "subscript out of bounds", fixed = TRUE,
               class = "subscriptOutOfBoundsError")
  expect_identical(error_call(dummy_cols(two_levels)),
                   quote(value[[jvseq[[jjj]]]]))
})

test_that("today: an existing column named like a repeated dummy gives an error", {
  df <- data.frame(g = c("NA", NA, "b"), g_NA = 7L)
  expect_error(dummy_cols(df), "duplicate subscripts for columns", fixed = TRUE)
  expect_identical(error_call(dummy_cols(df)),
                   quote(`[<-.data.frame`(x, i, j, value)))
})
