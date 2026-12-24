load(test_path("testdata", "fastDummies_data.rda"))

error_data <- data.frame(numbers = 1:10,
                         number2 = 11:20,
                         stringsAsFactors = FALSE)

# 427 rows of factors from GitHub issue #15 (see fixtures/README.md).
theory_format <- readRDS(test_path("fixtures", "theory_format.rds"))

all_example_data <- list(
  no_dummies_needed          = no_dummies_needed,
  no_dummies_needed_DT       = no_dummies_needed_DT,
  no_dummies_needed_tibble   = no_dummies_needed_tibble,
  crime                      = crime,
  crime_full                 = crime_full,
  crime_DT                   = crime_DT,
  crime_full_DT              = crime_full_DT,
  crime_tibble               = crime_tibble,
  crime_full_tibble          = crime_full_tibble,
  fastDummies_example        = fastDummies_example,
  fastDummies_example_DT     = fastDummies_example_DT,
  fastDummies_example_tibble = fastDummies_example_tibble,
  fastDummies_full           = fastDummies_full,
  fastDummies_full_DT        = fastDummies_full_DT,
  fastDummies_full_tibble    = fastDummies_full_tibble
)

test_that("Error on stop conditions", {
  expect_error(dummy_cols(error_data),
               paste0("No character or factor columns found. ",
                      "Please use select_columns to choose columns."),
               fixed = TRUE)
})

test_that("Including non-existing in select_columns leads to warning", {
  gender_only <- fastDummies_example[, "gender", drop = FALSE]
  missing_column <- "The following select_columns input(s) is not a column in data."

  expect_warning(dummy_cols(gender_only, select_columns = c("gender", "fake")),
                 missing_column, fixed = TRUE)
  expect_warning(dummy_cols(gender_only, select_columns = c("fake", "gender")),
                 missing_column, fixed = TRUE)
  expect_warning(dummy_cols(gender_only, select_columns = c("fake", "gender", "fake")),
                 missing_column, fixed = TRUE)
})

test_that("Only having non-existing column in select_columns returns error", {
  not_in_data <- "select_columns is/are not in data. Please check data and spelling."
  empty_name  <- 'select_columns != "" is not TRUE'

  expect_error(dummy_cols(fastDummies_example, select_columns = "number"),
               not_in_data, fixed = TRUE)
  expect_error(dummy_cols(fastDummies_example[, "numbers", drop = FALSE],
                          select_columns = "number"),
               not_in_data, fixed = TRUE)
  expect_error(dummy_cols(fastDummies_example[, "gender", drop = FALSE],
                          select_columns = "gen"),
               not_in_data, fixed = TRUE)
  expect_error(dummy_cols(fastDummies_example, select_columns = ""),
               empty_name, fixed = TRUE)
  expect_error(dummy_cols(no_dummies_needed, select_columns = ""),
               empty_name, fixed = TRUE)
  expect_error(dummy_cols(crime, select_columns = ""),
               empty_name, fixed = TRUE)
  expect_error(dummy_cols(fastDummies_example[, "gender", drop = FALSE],
                          select_columns = ""),
               empty_name, fixed = TRUE)
})

test_that("no errors or warnings", {
  for (name in names(all_example_data)) {
    expect_silent(dummy_cols(all_example_data[[name]]))
  }

  # Vectors become a one-column data.frame.
  expect_silent(dummy_cols(crime$city))
  expect_silent(dummy_cols(crime$year))
  expect_silent(dummy_cols(crime_DT$city))
  expect_silent(dummy_cols(crime_DT$year))
  expect_silent(dummy_cols(crime_tibble$city))
  expect_silent(dummy_cols(crime_tibble$year))

  expect_silent(dummy_cols(theory_format, select_columns = "Theory", split = ", "))
  expect_silent(dummy_cols(theory_format, select_columns = "Theory", split = ","))
})

test_that("error if both remove options are true", {
  both_removes <- "Select either 'remove_first_dummy' or 'remove_most_frequent_dummy'"
  for (name in names(all_example_data)) {
    expect_error(dummy_cols(all_example_data[[name]],
                            remove_first_dummy = TRUE,
                            remove_most_frequent_dummy = TRUE),
                 both_removes, fixed = TRUE)
  }
})
