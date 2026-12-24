load(test_path("testdata", "fastDummies_data.rda"))

test_that("Columns keep same type", {

  expect_s3_class(dummy_rows(no_dummies_needed)$animals, "factor", exact = TRUE)
  expect_s3_class(dummy_rows(no_dummies_needed,
                             dummy_indicator = TRUE)$animals, "factor", exact = TRUE)
  expect_s3_class(dummy_rows(no_dummies_needed,
                             select_columns = "animals",
                             dummy_indicator = TRUE)$animals, "factor", exact = TRUE)

  expect_s3_class(dummy_rows(crime)$city, "factor", exact = TRUE)
  expect_type(dummy_rows(crime)$year, "double")
  expect_type(dummy_rows(crime)$crime, "integer")
  expect_s3_class(dummy_rows(crime,
                             dummy_indicator = TRUE)$city, "factor", exact = TRUE)
  expect_type(dummy_rows(crime,
                         dummy_indicator = TRUE)$dummy_indicator, "integer")
  expect_type(dummy_rows(crime,
                         dummy_indicator = TRUE)$year, "double")
  expect_s3_class(dummy_rows(crime,
                             select_columns = "city",
                             dummy_indicator = TRUE)$city, "factor", exact = TRUE)
  expect_type(dummy_rows(crime,
                         select_columns = "year",
                         dummy_indicator = TRUE)$year, "double")

  expect_s3_class(dummy_rows(fastDummies_example)$dates, "Date", exact = TRUE)
  expect_s3_class(dummy_rows(fastDummies_example,
                             select_columns = "dates")$dates, "Date", exact = TRUE)
  expect_s3_class(dummy_rows(fastDummies_example,
                             select_columns = "dates",
                             dummy_indicator = TRUE)$dates, "Date", exact = TRUE)


})
