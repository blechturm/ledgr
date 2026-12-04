# contracts.md#contract-documentation-indicators
# The contract permits one installed indicator teaching article.

test_that("indicators is the single installed indicator article with no retired article links", {
  root <- documentation_root()
  article <- readLines(file.path(root, "vignettes", "indicators.qmd"), warn = FALSE)
  expect_true(any(grepl("VignetteIndexEntry", article, fixed = TRUE)))
  retired <- file.path(root, "vignettes", "ttr-indicators.qmd")
  expect_false(file.exists(retired) && any(grepl("VignetteIndexEntry", readLines(retired, warn = FALSE), fixed = TRUE)))
  expect_false(any(grepl('vignette("ttr-indicators"', article, fixed = TRUE)))
})
