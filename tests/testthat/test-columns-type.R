load(test_path("testdata", "fastDummies_data.rda"))

fastDummies_example_character <- fastDummies_example
fastDummies_example_character$animals <- as.character(fastDummies_example_character$animals)

test_that("Original columns keep same type", {

  expect_type(dummy_cols(fastDummies_example)$numbers, "integer")
  expect_s3_class(dummy_cols(fastDummies_example)$animals, "factor", exact = TRUE)
  expect_type(dummy_cols(fastDummies_example_character)$animals, "character")
  expect_s3_class(dummy_cols(fastDummies_example)$dates, "Date", exact = TRUE)
  expect_type(dummy_cols(fastDummies_example,
                         remove_first_dummy = TRUE)$numbers, "integer")
  expect_s3_class(dummy_cols(fastDummies_example,
                             remove_first_dummy = TRUE)$animals, "factor", exact = TRUE)
  expect_s3_class(dummy_cols(fastDummies_example,
                             remove_first_dummy = TRUE)$dates, "Date", exact = TRUE)
  expect_type(dummy_cols(c("a", "b", "c"))$.data, "character")
  expect_type(dummy_cols(c(1.1, 1.2, 1.3))$.data, "double")

})

test_that("New columns are integer", {
  expect_type(dummy_cols(fastDummies_example)$gender_male, "integer")
  expect_type(dummy_cols(fastDummies_example,
                         select_columns = "numbers")$numbers_1, "integer")
  expect_type(dummy_cols(fastDummies_example,
                         select_columns = "dates")[, "dates_2012-01-01"], "integer")
  expect_type(dummy_cols(c("a", "b", "c"))$.data_a, "integer")
  expect_type(dummy_cols(c(1.1, 1.2, 1.3))$.data_1.1, "integer")

})
