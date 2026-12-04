# Reports ledgr's test coverage: the total and the least covered files, plus
# coverage.html. It never fails on the number. The target is at least 80 %;
# a drop below it, or a large drop in one change, is raised in review
# (plain-test-suite synthesis, maintainer decision 1 of 2026-12-03). It fails
# only when coverage cannot be measured.
#
#   Rscript tools/check-coverage.R
#
# LEDGR_COVERAGE_ATTEMPTS (default 1) retries a failed collection.

ledgr_coverage_attempts <- function() {
  attempts <- as.integer(Sys.getenv("LEDGR_COVERAGE_ATTEMPTS", "1"))
  if (!is.finite(attempts) || attempts < 1L) {
    stop("LEDGR_COVERAGE_ATTEMPTS must be a positive integer.", call. = FALSE)
  }
  attempts
}

ledgr_collect_coverage <- function(attempts = ledgr_coverage_attempts()) {
  withr::local_envvar(c(R_PACKAGE_SOURCE = normalizePath(".", winslash = "/", mustWork = TRUE)))
  # covr's exclusions only filter the report after instrumentation. Restore
  # the authored demo constructor in its temporary namespace so preflight
  # inspects the real strategy body. Its unmeasured counters remain zero.
  # Run the unchanged installed test entry point; test failures still abort.
  code <- c(
    "demo <- new.env(parent = asNamespace('ledgr'))",
    "sys.source(file.path(Sys.getenv('R_PACKAGE_SOURCE'), 'R/demo-strategies.R'), envir = demo)",
    "utils::assignInNamespace('ledgr_demo_sma_crossover_strategy', demo$ledgr_demo_sma_crossover_strategy, ns = 'ledgr')",
    "setwd(system.file('tests', package = 'ledgr', mustWork = TRUE))",
    "source('testthat.R')"
  )
  # covr loads ledgr before evaluating code, so enable the suite's default
  # debug checks before that load, just as tests/testthat.R does.
  if (!nzchar(Sys.getenv("LEDGR_INTERNAL_DEBUG"))) {
    withr::local_envvar(c(LEDGR_INTERNAL_DEBUG = "1"))
  }
  last_error <- NULL
  for (i in seq_len(attempts)) {
    coverage <- tryCatch(covr::package_coverage(type = "none", code = code, allow_failures = FALSE), error = function(e) {
      last_error <<- e
      NULL
    })
    if (!is.null(coverage)) return(coverage)
    if (i < attempts) {
      message(sprintf("coverage attempt %d/%d failed: %s; retrying", i, attempts, conditionMessage(last_error)))
    }
  }
  stop(last_error)
}

ledgr_check_coverage_main <- function(least = 15L) {
  for (pkg in c("covr", "DT", "htmltools")) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
      stop(sprintf("The '%s' package is required to report coverage.", pkg), call. = FALSE)
    }
  }
  # covr reports an installed-test failure through warning.length; keep enough
  # of it to name the failing test.
  old <- options(warning.length = 8170L)
  on.exit(options(old), add = TRUE)
  coverage <- ledgr_collect_coverage()

  message(sprintf("ledgr coverage: %.2f%% (target at least 80%%, reviewed, not enforced)",
                  covr::percent_coverage(coverage)))
  by_file <- covr::tally_coverage(coverage, by = "line")
  files <- aggregate(value ~ filename, by_file, function(v) c(lines = length(v), covered = sum(v > 0)))
  files <- data.frame(file = files$filename, lines = files$value[, "lines"], covered = files$value[, "covered"])
  files$percent <- round(100 * files$covered / files$lines, 1)
  files <- files[order(files$percent, -files$lines), , drop = FALSE]
  message("Least covered files:")
  print(utils::head(files, least), row.names = FALSE)
  covr::report(coverage, file = "coverage.html", browse = FALSE)
  invisible(coverage)
}

if (sys.nframe() == 0L) {
  ledgr_check_coverage_main()
}
