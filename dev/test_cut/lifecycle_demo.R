# Cut 29, LDG-3296: the shared-fixture lifecycle of
# tests/testthat/helper-shared-fixtures.R, demonstrated on an installed build:
# a fresh-path tamper, the used-path counterexample, cleanup after a failure,
# a two-worker sweep on Windows, and the masters' removal at process exit.
#   Rscript lifecycle_demo.R --lib=<installed build> --repo=<worktree>  (from a neutral directory)
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
lib <- arg("lib"); repo <- arg("repo")
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
helper <- file.path(repo, "tests", "testthat", "helper-shared-fixtures.R")
h <- new.env(parent = asNamespace("ledgr"))
sys.source(helper, envir = h)
say <- function(...) cat(sprintf(...), "\n")
tamper <- function(path) {
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  DBI::dbExecute(con, "UPDATE snapshot_bars SET close = close + 1 WHERE rowid = 0")
  DBI::dbDisconnect(con, shutdown = TRUE)
}
def <- h$ledgr_test_references$costed_run
run_at <- function(path) tryCatch({ h$ledgr_test_run_tables(path, def, "s2_sizing_combo"); "ran" },
                                  error = function(e) paste("refused:", class(e)[[1L]]))

say("build: %s; helper: %s", lib, helper)
master <- h$ledgr_test_fixture_master("three_daily")
say("1. the master is write-protected: %s", file.access(master, 2L) != 0L)
local({
  path <- h$ledgr_test_fixture_copy("three_daily")
  say("2. a copy is writable: %s", file.access(path, 2L) == 0L)
  tamper(path)
  say("3. fresh-path tamper (a never-used copy, tampered before any use): %s", run_at(path))
})
used <- local({
  path <- h$ledgr_test_fixture_copy("three_daily")
  say("4. a copy run once: %s", run_at(path))
  path
})
say("   deleted when its frame exited: %s", !file.exists(used))
stopifnot(file.copy(master, used, copy.mode = FALSE)); Sys.chmod(used, "0644"); tamper(used)
say("5. the counterexample: the master copied again to that used path, tampered, run: %s (not rehashed)", run_at(used))
unlink(used)
say("6. the helper refuses that path: %s", tryCatch({ local(h$ledgr_test_issue_path(used, environment())); "issued" },
                                                     error = function(e) conditionMessage(e)))
failing <- def
failing$experiment <- function(snapshot) {
  ledgr_experiment(snapshot, function(ctx, params) stop("injected strategy failure"),
                   opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
}
before <- length(h$ledgr_test_fixture_state$issued)
r <- tryCatch({ h$ledgr_test_scenario_run(failing); "ran" }, error = function(e) conditionMessage(e))
left <- h$ledgr_test_fixture_state$issued[-seq_len(before)]
say("7. failure cleanup: the run failed (%s); its copy %s exists afterwards: %s", substr(r, 1L, 60L), basename(left), file.exists(left))
sweep_rows <- local({
  path <- h$ledgr_test_fixture_copy("three_daily")
  snapshot <- ledgr_snapshot_open(path, "s2_sizing_combo")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) { t <- ctx$flat(); t[["A"]] <- params$qty; t }
  exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
  out <- ledgr_sweep(exp, ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2))), seed = 1L, workers = 2L)
  copy_path <<- path
  paste(out$status, collapse = ", ")
})
say("8. a two-worker sweep on a helper copy (%s): candidates %s; the copy is deleted afterwards: %s",
    .Platform$OS.type, sweep_rows, !file.exists(copy_path))
child <- system2(file.path(R.home("bin"), "Rscript"), c("-e", shQuote(sprintf(
  ".libPaths(c('%s', .libPaths())); suppressPackageStartupMessages(library(ledgr)); h <- new.env(parent = asNamespace('ledgr')); sys.source('%s', envir = h); m <- h$ledgr_test_fixture_master('three_daily'); cat(dirname(m))",
  lib, helper))), stdout = TRUE, stderr = FALSE)
say("9. a child process built a master in %s and exited; the directory is gone: %s", basename(child), !dir.exists(child))
