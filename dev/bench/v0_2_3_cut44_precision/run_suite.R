# Cut 44, LDG-3345: runs suite files of a source tree against an installed
# build and writes every failing expectation, so the tests an arm changes can
# be listed.
#
#   Rscript run_suite.R <source tree> <library> <debug 0|1> <files | all> <out csv>
#
# <files> is a comma-separated list of test files. The csv holds one row per
# failing or erroring expectation: file, test, line and the first 400
# characters of its message. A second file, <out>_counts.csv, holds the
# number of expectations of every test block, so that two runs can be
# compared block by block.
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L)
Sys.setenv(LEDGR_INTERNAL_DEBUG = a[[3L]], NOT_CRAN = "true")
setwd(a[[1L]])
.libPaths(c(a[[2L]], .libPaths()))
suppressPackageStartupMessages({
  library(testthat)
  library(ledgr)
})
stopifnot(identical(
  tolower(normalizePath(dirname(getNamespaceInfo(asNamespace("ledgr"), "path")), winslash = "/")),
  tolower(normalizePath(a[[2L]], winslash = "/"))))
files <- if (identical(a[[4L]], "all")) {
  list.files("tests/testthat", pattern = "^test-.*[.]R$")
} else {
  strsplit(a[[4L]], ",", fixed = TRUE)[[1L]]
}
rows <- list()
counts <- list()
total <- c(expectations = 0, failed = 0, errors = 0, skipped = 0)
for (f in files) {
  res <- testthat::test_file(file.path("tests/testthat", f), reporter = "silent", stop_on_failure = FALSE)
  d <- as.data.frame(res)
  counts[[length(counts) + 1L]] <- data.frame(file = f, test = d$test, expectations = d$nb, failed = d$failed,
    error = as.integer(d$error), skipped = as.integer(d$skipped), stringsAsFactors = FALSE)
  total <- total + c(sum(d$nb), sum(d$failed), sum(d$error), sum(d$skipped))
  if (sum(d$failed) + sum(d$error) > 0L) {
    cat(sprintf("%-58s expectations %4d failed %d errors %d\n", f, sum(d$nb), sum(d$failed), sum(d$error)))
  }
  for (t in res) for (r in t$results) {
    if (inherits(r, c("expectation_failure", "expectation_error"))) {
      ref <- r$srcref
      rows[[length(rows) + 1L]] <- data.frame(file = f, test = t$test,
        line = if (is.null(ref)) NA_integer_ else ref[[1L]],
        message = substr(gsub("[\r\n]+", " | ", conditionMessage(r)), 1L, 400L), stringsAsFactors = FALSE)
    }
  }
}
out <- if (length(rows)) do.call(rbind, rows) else
  data.frame(file = character(), test = character(), line = integer(), message = character())
utils::write.csv(out, a[[5L]], row.names = FALSE, fileEncoding = "UTF-8")
# The number of expectations of every test block, beside the failures file.
utils::write.csv(do.call(rbind, counts), sub("[.]csv$", "_counts.csv", a[[5L]]), row.names = FALSE, fileEncoding = "UTF-8")
cat(sprintf("TESTS debug %s, %d files: expectations %d, failed %d, errors %d, skipped %d\n", a[[3L]], length(files),
  total[[1L]], total[[2L]], total[[3L]], total[[4L]]))
