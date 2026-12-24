# Helpers shared by the test files. testthat runs this file before the tests.

# The class each input type should come back as.
input_classes <- list(
  data.frame = "data.frame",
  tibble     = c("tbl_df", "tbl", "data.frame"),
  data.table = c("data.table", "data.frame")
)

# Returns `df` as a data.frame, a tibble or a data.table.
as_type <- function(df, type) {
  switch(type,
         data.frame = as.data.frame(df),
         tibble     = tibble::as_tibble(df),
         data.table = data.table::as.data.table(df),
         stop("Unknown type: ", type))
}
