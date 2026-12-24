# dummy_rows() against expand.grid() on seeded made-up data. Every key value
# here is one letter, so two different rows never paste to the same text; the
# paste bug has its own tests.

test_that("dummy_rows adds every missing combination once", {
  set.seed(20261224)
  for (case in 1:30) {
    n <- sample(c(1, 3, 8, 20), 1)
    n_keys <- sample(2:3, 1)
    df <- as.data.frame(lapply(seq_len(n_keys), function(k) {
      values <- sample(letters[seq_len(sample(1:4, 1))], n, replace = TRUE)
      if (runif(1) < 0.3) values[sample(n, 1)] <- NA
      values
    }), stringsAsFactors = FALSE)
    keys <- paste0("k", seq_len(n_keys))
    names(df) <- keys
    df$value <- seq_len(n)
    dummy_value <- sample(list(NA, 0L), 1)[[1]]

    for (type in names(input_classes)) {
      info <- paste("case", case, type)
      result <- as.data.frame(dummy_rows(as_type(df, type),
                                         select_columns = keys,
                                         dummy_value = dummy_value,
                                         dummy_indicator = TRUE))
      old <- result[seq_len(n), ]
      new <- result[-seq_len(n), ]

      # The original rows come first, unchanged, marked 0.
      expect_identical(as.list(old[names(df)]), as.list(df), info = info)
      expect_identical(old$dummy_indicator, rep(0L, n), info = info)

      # The added rows are exactly the missing combinations, each once.
      all_keys <- combination_keys(expand.grid(lapply(df[keys], unique),
                                               stringsAsFactors = FALSE), keys)
      expect_setequal(combination_keys(result, keys), all_keys)
      expect_false(anyDuplicated(combination_keys(new, keys)) > 0, info = info)
      expect_false(any(combination_keys(new, keys) %in% combination_keys(df, keys)),
                   info = info)
      expect_identical(nrow(new),
                       length(setdiff(all_keys, combination_keys(df, keys))),
                       info = info)

      # Added rows hold dummy_value in the other columns, marked 1.
      expect_true(all(new$value %in% dummy_value), info = info)
      expect_identical(new$dummy_indicator, rep(1L, nrow(new)), info = info)
    }
  }
})
