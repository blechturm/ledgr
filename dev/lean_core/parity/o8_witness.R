# O8 (LDG-3292, its third acceptance item): runs the named suite tests that
# witness the open D3 census rows on the installed candidate, in this
# process's debug mode (LEDGR_INTERNAL_DEBUG), with testthat against the
# installed package (never a source tree). Writes one row per test: file,
# description, the D3 row it witnesses, passed/failed/skipped counts.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript o8_witness.R --lib=<library> --tests=<tests/testthat> --out=<csv>
#
# Only interrupts have witnesses in the suite: each test signals an R
# interrupt condition (rlang::interrupt(), or a classed "interrupt"
# condition) from inside a running fold, sweep task or walk-forward, and
# checks that it escapes, rolls back and restarts. No test delivers an
# asynchronous operating-system interrupt (SIGINT, Ctrl+C) at an arbitrary
# point; that part, and the other three open rows, are listed as needing a
# disposition (o8_rows.csv beside the results).
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
.libPaths(c(normalizePath(arg("lib"), winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr))
debug <- isTRUE(get(".ledgr_debug", envir = asNamespace("ledgr")))
tests <- arg("tests")
cases <- data.frame(row = "Real interrupts", file = c("test-run-continuity.R", "test-pit-consistency.R", "test-run-continuity-ii.R",
  "test-walk-forward-orchestrator.R", "test-sweep-parallel.R", "test-rng-isolation.R"),
  desc = c("[LTB-0202] a mid-loop interrupt restarts cleanly and an INCOMPLETE row is never rewritten",
           "[LTB-0245] interrupted availability runs restart to what the uninterrupted run stores",
           "[LTB-0205] an interrupted walk-forward restarts its test run on rerun",
           "walk-forward interrupt after a completed fold persists a partial session",
           "parallel task interruption discards partial results",
           "wrapped exports restore the caller's RNG on setup failure and interrupt"), stringsAsFactors = FALSE)
rows <- list()
for (k in seq_len(nrow(cases))) {
  r <- tryCatch(as.data.frame(testthat::test_file(file.path(tests, cases$file[[k]]), desc = cases$desc[[k]], package = "ledgr",
    load_package = "installed", reporter = "silent")), error = function(e) data.frame(failed = NA, skipped = NA, error = TRUE, nb = 0L, passed = 0L))
  rows[[k]] <- data.frame(cases[k, ], debug = debug, expectations = sum(r$nb), passed = sum(r$passed), failed = sum(r$failed),
    skipped = sum(r$skipped), error = any(r$error), verdict = if (sum(r$nb) > 0L && sum(r$failed) == 0L && !any(r$error) && sum(r$skipped) == 0L)
    "PASS" else "FAIL", stringsAsFactors = FALSE)
  cat(sprintf("%-34s %s  %s\n", cases$file[[k]], rows[[k]]$verdict, cases$desc[[k]]))
}
res <- do.call(rbind, rows)
utils::write.csv(res, arg("out"), row.names = FALSE)
quit(save = "no", status = if (all(res$verdict == "PASS")) 0L else 1L)
