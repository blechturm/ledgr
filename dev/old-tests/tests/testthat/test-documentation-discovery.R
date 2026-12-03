# Installed help discovery and background article placement
# contracts.md#contract-documentation-discovery
#
# Reference: contracted help links and source/installed article boundaries.
#
# Not tested here: article code and rendering lints (test-documentation-example-style.R); terminal release
# disclosure (test-release-claim-boundary.R).

# Checks source help links and installed article placement in the documentation review lane.
# ledgr-test-profile: review
testthat::test_that("help pages provide browser-free paths to installed articles", {
  ledgr_test_claim("LCL-1606", block = "LTB-1606",
    rule = "contract-documentation-discovery", kind = "reference")
  local({
    root <- testthat::test_path("..", "..")
    man_dir <- file.path(root, "man")
    testthat::skip_if_not(dir.exists(man_dir), "man pages not available during installed-package tests")

    paths <- list.files(man_dir, pattern = "[.]Rd$", full.names = TRUE)
    for (path in paths) {
      text <- paste(readLines(path, warn = FALSE), collapse = "\n")
      linked <- unique(unlist(regmatches(
        text,
        gregexpr('vignette\\("[^"]+", package = "ledgr"\\)', text)
      )))
      if (length(linked) == 0L) next
      articles <- sub('^vignette\\("([^"]+)", package = "ledgr"\\)$', "\\1", linked)
      for (article in articles) {
        testthat::expect_match(
          text,
          sprintf('system.file("doc", "%s.html", package = "ledgr")', article),
          fixed = TRUE,
          info = basename(path)
        )
      }
    }
  })

  # Also covers: core help pages point to installed articles with browser-free paths
  local({
    root <- testthat::test_path("..", "..")
    man_dir <- file.path(root, "man")
    testthat::skip_if_not(dir.exists(man_dir), "man pages not available during installed-package tests")

    expected <- list(
      ledgr_run = c("strategy-development", "metrics-and-accounting"),
      ledgr_experiment = c("strategy-development", "experiment-store", "reproducibility"),
      ledgr_results = "metrics-and-accounting",
      ledgr_run_compare = c("experiment-store", "metrics-and-accounting"),
      ledgr_feature_map = c("strategy-development", "indicators"),
      ledgr_pulse_features = "indicators", ledgr_pulse_wide = "indicators"
    )

    for (page in names(expected)) {
      path <- file.path(man_dir, paste0(page, ".Rd"))
      text <- paste(readLines(path, warn = FALSE), collapse = "\n")
      for (article in expected[[page]]) {
        testthat::expect_match(text, sprintf("vignette(\"%s\", package = \"ledgr\")", article), fixed = TRUE, info = page)
        testthat::expect_match(text, sprintf("system.file(\"doc\", \"%s.html\", package = \"ledgr\")", article), fixed = TRUE, info = page)
      }
    }
  })

  local({
    root <- testthat::test_path("..", "..")
    articles <- file.path(root, "vignettes", "articles")
    articles_exist <- dir.exists(articles)
    testthat::expect_true(articles_exist, info = "source articles are required in the review lane")
    if (articles_exist) {
      testthat::expect_true(file.exists(file.path(articles, "who-ledgr-is-for.qmd")))
      testthat::expect_true(file.exists(file.path(articles, "why-r.qmd")))
      testthat::expect_false(file.exists(file.path(articles, "who-ledgr-is-for.Rmd")))
      testthat::expect_false(file.exists(file.path(articles, "why-r.Rmd")))
      testthat::expect_false(file.exists(file.path(root, "vignettes", "who-ledgr-is-for.Rmd")))
      testthat::expect_false(file.exists(file.path(root, "vignettes", "why-r.Rmd")))
      testthat::expect_false(file.exists(file.path(root, "inst", "doc", "who-ledgr-is-for.Rmd")))
      testthat::expect_false(file.exists(file.path(root, "inst", "doc", "why-r.Rmd")))
    }
  })

  pkg_help <- file.path(testthat::test_path("..", ".."), "man", "ledgr-package.Rd")
  testthat::expect_true(file.exists(pkg_help), info = "contract-documentation-discovery: package help is required")
  text <- paste(readLines(pkg_help, warn = FALSE), collapse = "\n")
  testthat::expect_match(text, "vignette(package = \"ledgr\")", fixed = TRUE)
  testthat::expect_match(text, "system.file(\"doc\", package = \"ledgr\")", fixed = TRUE)
  for (article in c("strategy-development", "metrics-and-accounting", "experiment-store")) {
    testthat::expect_match(text, sprintf('vignette("%s", package = "ledgr")', article), fixed = TRUE, info = article)
    testthat::expect_match(text, sprintf('system.file("doc", "%s.html", package = "ledgr")', article), fixed = TRUE, info = article)
  }
  man_dir <- dirname(pkg_help)
  man_text <- paste(unlist(lapply(list.files(man_dir, pattern = "[.]Rd$", full.names = TRUE), readLines, warn = FALSE)), collapse = "\n")
  linked <- unique(unlist(regmatches(man_text,
    gregexpr('system[.]file\\("doc", "[^" ]+[.]html", package = "ledgr"\\)', man_text))))
  linked_articles <- sub('^system[.]file\\("doc", "([^" ]+)[.]html", package = "ledgr"\\)$', "\\1", linked)
  installed_articles <- tools::file_path_sans_ext(basename(list.files(testthat::test_path("..", "..", "vignettes"), pattern = "[.](Rmd|qmd)$")))
  testthat::expect_true(all(linked_articles %in% installed_articles), info = "contract-documentation-discovery: help links resolve to installed articles")
  testthat::expect_false(any(c("who-ledgr-is-for", "why-r") %in% linked_articles))
})
