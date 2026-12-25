# dummy_cols() should take time close to the size of its output, not
# values times rows times split parts. Version 1.7.6 took about 15 s on
# this. The limit leaves room for slower machines. Skipped on CRAN,
# where timing tests are not wanted.

test_that("dummy_cols is fast with split and many values", {
  skip_on_cran()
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
