# contracts.md#contract-documentation-example-style
# Contracted example idioms and article placement; no incidental prose pins.

test_that("narrative examples use base pipes and background articles stay outside installed vignettes", {
  root <- documentation_root()
  paths <- c(file.path(root, "README.Rmd"), list.files(file.path(root, "vignettes"),
    pattern = "[.]qmd$", full.names = TRUE, recursive = TRUE))
  for (path in paths) {
    text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    expect_false(grepl("%>%", text, fixed = TRUE), info = basename(path))
  }
  for (name in c("who-ledgr-is-for", "why-r")) {
    expect_true(file.exists(file.path(root, "vignettes", "articles", paste0(name, ".qmd"))))
    expect_false(file.exists(file.path(root, "vignettes", paste0(name, ".qmd"))))
    expect_false(file.exists(file.path(root, "inst", "doc", paste0(name, ".html"))))
  }
})

# Cut 21 LDG-2899: dependency startup output leaked into published examples.
test_that("rendered narrative output contains no dependency startup debris", {
  root <- documentation_root()
  paths <- c(file.path(root, "README.md"), list.files(file.path(root, "vignettes"),
    pattern = "[.]md$", full.names = TRUE, recursive = TRUE))
  for (path in paths) {
    text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    for (notice in c("Attaching package", "The following object is masked", "The following objects are masked",
      "Loading required package", "Registered S3 method", "was built under R version",
      "duckdb is storing downloaded extensions and secrets")) {
      expect_false(grepl(notice, text, fixed = TRUE), info = paste(basename(path), notice))
    }
  }
})
