# Release-only regression cases: the long-window and terminal release
# fixtures run only through an explicit local release invocation, never from
# the tests or a hosted workflow
# (contracts.md#contract-verification-terminal-and-snapshot-gates).
#
# Negative: a repository scan finds no caller in tests/ or the workflows, the
# release script refuses without its flag (its literal message), and the
# terminal fixture's flag guard runs before the package is loaded.
#
# Not tested here: the release fixtures' own outcomes (their recorded
# evidence under dev/bench/v0_2_2_long_window_regression, run by the release
# invocation) and strict-feature work on long windows (test-fold-entry.R).

testthat::test_that("the release-only regression scripts are called from no test or workflow and refuse without the release flag", {
  ledgr_test_claim("LCL-0154", block = "LTB-0154", rule = "contract-verification-terminal-and-snapshot-gates", kind = "negative")
  release_name <- paste0("run_", "release.R")
  terminal_name <- paste0("terminal_", "release.R")
  repository <- if (exists("ledgr_test_source_root", mode = "function")) {
    ledgr_test_source_root()
  } else {
    normalizePath(".", winslash = "/")
  }
  forbidden <- c(
    list.files(file.path(repository, "tests"), recursive = TRUE,
               full.names = TRUE),
    list.files(file.path(repository, ".github", "workflows"), recursive = TRUE,
               full.names = TRUE)
  )
  forbidden <- forbidden[file.info(forbidden)$isdir %in% FALSE]
  for (name in c(release_name, terminal_name)) {
    uses <- vapply(forbidden, function(path) {
      any(grepl(name, readLines(path, warn = FALSE), fixed = TRUE))
    }, logical(1L))
    testthat::expect_false(any(uses), label = paste(name, "is called from tests/ or a workflow"))
  }

  suite <- file.path(repository, "dev", "bench", "v0_2_2_long_window_regression")
  script <- file.path(suite, release_name)
  checkout <- file.exists(file.path(repository, ".git")) ||
    file.exists(file.path(repository, ".Rbuildignore"))
  if (checkout) {
    testthat::expect_true(file.exists(script))
    build_ignore <- readLines(file.path(repository, ".Rbuildignore"), warn = FALSE)
    testthat::expect_true("^dev(/|$)" %in% build_ignore)
    result <- suppressWarnings(ledgr_test_system2(
      file.path(R.home("bin"), "Rscript"), shQuote(script),
      stdout = TRUE, stderr = TRUE
    ))
    testthat::expect_false(is.null(attr(result, "status")))
    testthat::expect_match(
      paste(result, collapse = "\n"),
      "Release-only cases require the explicit --release flag.",
      fixed = TRUE
    )
    # The terminal fixture's flag guard runs before the package or any
    # fixture is loaded, and the release script names the terminal case.
    source_lines <- readLines(file.path(suite, terminal_name), warn = FALSE)
    guard <- grep("Release-only cases require the explicit --release flag.", source_lines, fixed = TRUE)
    load <- grep("pkgload::load_all", source_lines, fixed = TRUE)
    testthat::expect_length(guard, 1L)
    testthat::expect_true(length(load) == 1L && guard < load, label = "the terminal fixture's flag guard precedes loading")
    testthat::expect_true(any(grepl("\"terminal\"", readLines(script, warn = FALSE), fixed = TRUE)))
  } else {
    testthat::expect_false(file.exists(file.path(repository, ".git")))
    testthat::expect_false(file.exists(file.path(repository, ".Rbuildignore")))
    testthat::expect_false(dir.exists(file.path(repository, "dev")))
  }
})
