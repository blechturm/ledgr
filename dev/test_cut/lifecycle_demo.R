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
# Reference frames are reused only for the unchanged scenario in an unchanged
# context; each change below runs afresh on a new copy (a new issued path).
issued <- function() length(h$ledgr_test_fixture_state$issued)
fresh_run <- function(label) {
  n <- issued(); h$ledgr_test_reference("costed_run")
  say("10. %s: ran afresh %s", label, issued() > n)
}
fresh_run("first request")
fresh_run("the same scenario again (reused, so FALSE)")
h$ledgr_test_references$costed_run$seed <- 12L
fresh_run("seed 11 -> 12")
h$ledgr_test_references$costed_run$seed <- 11L
debug <- Sys.getenv("LEDGR_INTERNAL_DEBUG")
Sys.setenv(LEDGR_INTERNAL_DEBUG = if (identical(debug, "1")) "0" else "1")
fresh_run("debug mode changed")
Sys.setenv(LEDGR_INTERNAL_DEBUG = debug)
ns <- asNamespace("ledgr")
original <- get("ledgr_fill_leg_fees", ns)
faulted <- original
body(faulted) <- call("{", quote(invisible(NULL)), body(original))
unlockBinding("ledgr_fill_leg_fees", ns); assign("ledgr_fill_leg_fees", faulted, ns)
fresh_run("a ledgr function rebound, as a fault binds one")
assign("ledgr_fill_leg_fees", original, ns); lockBinding("ledgr_fill_leg_fees", ns)
fresh_run("the function restored")
masters <- length(h$ledgr_test_fixture_state$masters)
h$ledgr_test_fixtures$three_daily$bars <- function() ledgr_test_wave_bars(c(A = 30, B = 45, C = 12), 30L, drift = 0.06)
environment(h$ledgr_test_fixtures$three_daily$bars) <- h
invisible(h$ledgr_test_fixture_master("three_daily"))
say("11. the fixture's bars changed: a new master was built: %s", length(h$ledgr_test_fixture_state$masters) > masters)
# A master whose write protection fails is not published and gives no copy.
h$ledgr_test_fixtures$probe <- list(snapshot_id = "probe", bars = function() ledgr_test_wave_bars(c(P = 10), 5L, drift = 0.01))
environment(h$ledgr_test_fixtures$probe$bars) <- h
h$Sys.chmod <- function(paths, mode = "0777", use_umask = TRUE) FALSE
n <- issued()
r <- tryCatch({ local(h$ledgr_test_fixture_copy("probe")); "copied" }, error = function(e) conditionMessage(e))
rm("Sys.chmod", envir = h)
say("12. write protection fails: %s; a probe master published: %s; a copy issued: %s", r,
    any(startsWith(names(h$ledgr_test_fixture_state$masters), "probe-")), issued() > n)
# Re-reviews 1 and 2, settled by the maintainer (option B): only a
# self-contained experiment is cached. A configuration captured any way (a
# value, an environment inside a list, a value four closures deep) is
# refused by ledgr_test_reference() and runs uncached.
original <- h$ledgr_test_references$costed_run$experiment
n <- issued(); invisible(h$ledgr_test_reference("costed_run"))
say("13. costed_run after 11 changed its fixture's bars (runs afresh, so TRUE): ran afresh %s", issued() > n)
n <- issued(); invisible(h$ledgr_test_reference("costed_run"))
say("    the self-contained costed_run again (reused, so FALSE): ran afresh %s", issued() > n)
first_qty <- function(tables) tables$fills$qty[order(tables$fills$event_seq)][[1L]]
probe <- function(label, experiment) {
  h$ledgr_test_references$costed_run$experiment <- experiment
  n <- issued()
  refused <- tryCatch({ h$ledgr_test_reference("costed_run"); "cached" }, error = function(e) conditionMessage(e))
  say("    %s: %s; a reference path issued: %s; uncached run's first qty %s", label, refused, issued() > n,
      first_qty(h$ledgr_test_scenario_run(h$ledgr_test_references$costed_run)))
}
factory <- function(qty) {
  force(qty)
  function(snapshot) {
    strategy <- function(ctx, params) { x <- ctx$flat(); x[["A"]] <- qty; x }
    ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
  }
}
probe("captured qty 2 (re-review 1)", factory(2))
cfg_factory <- function(config) {
  force(config)
  function(snapshot) {
    qty <- config$box$qty
    strategy <- function(ctx, params) { x <- ctx$flat(); x[["A"]] <- qty; x }
    ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
  }
}
box <- new.env(parent = emptyenv()); box$qty <- 3
probe("an environment inside a captured list, qty 3 (re-review 2)", cfg_factory(list(box = box)))
reader <- function(qty) { force(qty); function() qty }
wrap <- function(next_fn) { force(next_fn); function() next_fn() }
make_experiment <- function(read_qty) {
  force(read_qty)
  function(snapshot) {
    qty <- read_qty()
    strategy <- function(ctx, params) { x <- ctx$flat(); x[["A"]] <- qty; x }
    ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
  }
}
probe("qty 4 four closures deep (re-review 2)", make_experiment(wrap(wrap(wrap(reader(4))))))
h$ledgr_test_references$costed_run$experiment <- original
n <- issued(); invisible(h$ledgr_test_reference("costed_run"))
say("    the self-contained costed_run restored (reused, so FALSE): ran afresh %s", issued() > n)
