# dummy_cols() should take time close to the size of its output, not
# values times rows. Version 1.7.6 took about 2 s and 15 s on these.
# The limits leave room for slower machines. Skipped on CRAN, where
# timing tests are not wanted, and under covr, which slows the code.

test_that("dummy_cols is fast with split and many values", {
  skip_on_cran()
  skip_on_covr()
  set.seed(2)
  values <- sprintf("v%03d", 1:200)
  x <- vapply(seq_len(1e4), function(i) {
    paste(sample(values, 3), collapse = ";")
  }, character(1))
  # The first call in a session loads stringr's sorting rules. Keep that
  # out of the timing.
  dummy_cols(data.frame(x = c("a", "b")))
  elapsed <- system.time(result <- dummy_cols(data.frame(x = x),
                                              split = ";"))[["elapsed"]]
  expect_equal(ncol(result), 201)
  expect_lt(elapsed, 2)
})

test_that("dummy_cols is fast with many values", {
  skip_on_cran()
  skip_on_covr()
  set.seed(1)
  df <- data.frame(x = sample(sprintf("v%04d", 1:1000), 5e4, replace = TRUE))
  dummy_cols(data.frame(x = c("a", "b")))
  elapsed <- system.time(result <- dummy_cols(df))[["elapsed"]]
  expect_equal(ncol(result), 1001)
  expect_lt(elapsed, 1)
})
