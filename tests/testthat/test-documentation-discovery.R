# contracts.md#contract-documentation-discovery
# Independent reference: explicitly contracted article lookup paths.

test_that("README and package help expose browser-free installed documentation discovery", {
  root <- documentation_root()
  for (path in c("README.md", "man/ledgr-package.Rd")) {
    text <- paste(readLines(file.path(root, path), warn = FALSE), collapse = "\n")
    expect_match(text, 'vignette(package = "ledgr")', fixed = TRUE)
    expect_match(text, 'system.file("doc", package = "ledgr")', fixed = TRUE)
  }
  expected <- list(ledgr_run = c("strategy-development", "metrics-and-accounting"),
    ledgr_experiment = c("strategy-development", "experiment-store", "reproducibility"),
    ledgr_results = "metrics-and-accounting", ledgr_run_compare = c("experiment-store", "metrics-and-accounting"),
    ledgr_feature_map = c("strategy-development", "indicators"), ledgr_pulse_features = "indicators",
    ledgr_pulse_wide = "indicators", `ledgr-package` = c("strategy-development", "metrics-and-accounting", "experiment-store"))
  for (page in names(expected)) {
    text <- paste(readLines(file.path(root, "man", paste0(page, ".Rd")), warn = FALSE), collapse = "\n")
    for (article in expected[[page]]) {
      expect_match(text, sprintf('vignette("%s", package = "ledgr")', article), fixed = TRUE, info = page)
      expect_match(text, sprintf('system.file("doc", "%s.html", package = "ledgr")', article), fixed = TRUE, info = page)
      expect_true(file.exists(file.path(root, "vignettes", paste0(article, ".qmd"))))
    }
  }
})
