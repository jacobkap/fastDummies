load(test_path("testdata", "fastDummies_data.rda"))

error_data <- data.frame(numbers = 1:10,
                         number2 = 11:20,
                         stringsAsFactors = FALSE)

test_that("Error on stop conditions", {
  expect_error(dummy_rows(error_data),
               paste0("No character, factor, or Date columns found.",
                      " Please use select_columns"),
               fixed = TRUE)
})

test_that("A vector or a one-column input is an error", {
  one_column <- "Cannot make dummy rows of a vector of one column data.frame/table."
  examples <- list(data.frame = fastDummies_example,
                   tibble     = fastDummies_example_tibble,
                   data.table = fastDummies_example_DT)
  for (type in names(examples)) {
    x <- examples[[type]]
    for (column in c("gender", "dates", "numbers")) {
      expect_error(dummy_rows(x[[column]]), one_column, fixed = TRUE,
                   info = paste(type, column, "vector"))
      expect_error(dummy_rows(as_type(as.data.frame(x)[, column, drop = FALSE], type)),
                   one_column, fixed = TRUE,
                   info = paste(type, column, "one column"))
    }
  }
})

test_that("There are no warnings or errors", {
  expect_silent(dummy_rows(crime))
  expect_silent(dummy_rows(crime_full))
  expect_silent(dummy_rows(fastDummies_example))
  expect_silent(dummy_rows(fastDummies_full))
  expect_silent(dummy_rows(no_dummies_needed))

  expect_silent(dummy_rows(crime_DT))
  expect_silent(dummy_rows(crime_full_DT))
  expect_silent(dummy_rows(fastDummies_example_DT))
  expect_silent(dummy_rows(fastDummies_full_DT))
  expect_silent(dummy_rows(no_dummies_needed_DT))

  expect_silent(dummy_rows(crime_tibble))
  expect_silent(dummy_rows(crime_full_tibble))
  expect_silent(dummy_rows(fastDummies_example_tibble))
  expect_silent(dummy_rows(fastDummies_full_tibble))
  expect_silent(dummy_rows(no_dummies_needed_tibble))
})
