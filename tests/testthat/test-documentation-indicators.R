# contracts.md#contract-documentation-indicators
# Maintainer disposition 2026-12-04, item 2: accepted LDG-2896 article roles.

test_that("indicator concepts and the TTR adapter have installed articles without retired links", {
  root <- documentation_root()
  concepts <- readLines(file.path(root, "vignettes", "indicators.qmd"), warn = FALSE)
  adapter <- readLines(file.path(root, "vignettes", "ttr-indicators.qmd"), warn = FALSE)
  expect_true(any(grepl("VignetteIndexEntry{Indicators And Features}", concepts, fixed = TRUE)))
  expect_true(any(grepl("VignetteIndexEntry{TTR Indicators And Bundles}", adapter, fixed = TRUE)))
  paths <- c(file.path(root, "README.md"),
    list.files(file.path(root, "man"), pattern = "[.]Rd$", full.names = TRUE),
    list.files(file.path(root, "vignettes"), pattern = "[.](qmd|md)$", full.names = TRUE, recursive = TRUE))
  for (path in paths) {
    expect_false(any(grepl("ttr-and-adapter-indicators", readLines(path, warn = FALSE), fixed = TRUE)),
      info = path)
  }
})
