# contracts.md#contract-documentation-terminal-disclosure
# Independent reference: the exact release-boundary sentence mandated there.

test_that("source and rendered articles and release notes retain the Sharadar claim boundary", {
  boundary <- paste("Halts and untraded sessions that a data source encodes as zero-volume bars carrying the previous close,",
    "as the reference Sharadar data does, are still read as observed prices: they can fill and they bypass valuation ageing and freezing.")
  root <- documentation_root()
  for (path in c("vignettes/survivorship-bias.qmd", "vignettes/survivorship-bias.md",
    "vignettes/missing-data-and-sessions.qmd", "vignettes/missing-data-and-sessions.md", "NEWS.md")) {
    lines <- readLines(file.path(root, path), warn = FALSE, encoding = "UTF-8")
    if (path == "NEWS.md") {
      # Check the newest numbered release, including a candidate awaiting publication.
      releases <- which(grepl("^# ledgr [0-9]", lines))
      lines <- lines[releases[[1L]]:(releases[[2L]] - 1L)]
    }
    text <- paste(lines, collapse = " ")
    text <- gsub("[[:space:]]+", " ", gsub(" > ", " ", text, fixed = TRUE))
    expect_match(text, boundary, fixed = TRUE, info = path)
  }
})
