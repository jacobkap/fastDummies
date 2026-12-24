load(test_path("testdata", "fastDummies_data.rda"))

cols_inputs <- list(
  crime               = crime,
  crime_city          = crime[, "city", drop = FALSE],
  crime_year          = crime[, "year", drop = FALSE],
  crime_full          = crime_full,
  fastDummies_example = fastDummies_example,
  fastDummies_full    = fastDummies_full,
  no_dummies_needed   = no_dummies_needed
)
rows_inputs <- cols_inputs[c("crime", "crime_full", "fastDummies_example",
                             "fastDummies_full", "no_dummies_needed")]

test_that("dummy_cols returns the class it was given", {
  for (name in names(cols_inputs)) {
    for (type in names(input_classes)) {
      expect_identical(class(dummy_cols(as_type(cols_inputs[[name]], type))),
                       input_classes[[type]],
                       info = paste(name, type))
    }
  }
})

test_that("dummy_rows returns the class it was given", {
  for (name in names(rows_inputs)) {
    for (type in names(input_classes)) {
      expect_identical(class(dummy_rows(as_type(rows_inputs[[name]], type))),
                       input_classes[[type]],
                       info = paste(name, type))
    }
  }
})

test_that("dummy_cols returns a data.frame for a vector", {
  expect_identical(class(dummy_cols(crime$city)), "data.frame")
  expect_identical(class(dummy_cols(crime$year)), "data.frame")
  expect_identical(class(dummy_cols(as.character(crime$city))), "data.frame")
})

test_that("grouped_df input returns grouped_df with same groups", {
  skip_if_not_installed("dplyr")
  crime_grouped <- dplyr::group_by(
    data.frame(city = c("SF", "SF", "NYC"), year = c(1990, 2000, 1990), crime = 1:3),
    city
  )

  result_cols <- dummy_cols(crime_grouped, select_columns = "year")
  expect_true(dplyr::is_grouped_df(result_cols))
  expect_equal(dplyr::group_vars(result_cols), "city")

  result_rows <- dummy_rows(crime_grouped, select_columns = "year")
  expect_true(dplyr::is_grouped_df(result_rows))
  expect_equal(dplyr::group_vars(result_rows), "city")
})
