# New actions only, no comparable old operation. Use fresh installed
# processes for write, inspect, trust and publish, with the same scratch dir.
library(ledgr)
args <- commandArgs(TRUE)
mode <- match.arg(args[1], c("write", "inspect", "trust", "publish"))
box <- normalizePath(args[2], mustWork = TRUE)
sweep <- file.path(box, "sweep.duckdb")
empty <- file.path(box, "empty.duckdb")
if (mode == "write") {
  stopifnot(!file.exists(sweep), !file.exists(empty))
  source("tests/testthat/helper-data.R")
  source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R")
  s <- ledgr_snapshot_from_df(cut45_book(10L, 252L), snapshot_id = "speed",
                               price_basis = "split_adjusted", db_path = sweep)
  ex <- cut52_make(s, "transition", FALSE)
  sw <- ledgr_sweep(ex, data.frame(goal = 1:8), seed = 42L, stop_on_error = TRUE)
  invisible(ledgr_sweep_save(sw, s, "saved"))
  ledgr_snapshot_close(s)
  s <- availability_snapshot(list(A = c(NA, 10, 10, 10), B = 20:23), db_path = empty,
                             knowledge_time = NULL)
  ex <- ledgr_experiment(s, function(ctx, params) keep(ctx),
    helpers = list(keep = function(ctx) ctx$hold()),
    opening = ledgr_opening(1000, positions = c(A = 2), cost_basis = c(A = 9)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  close(ledgr_run(ex, run_id = "empty"))
  con <- ledgr:::get_connection(s)
  for (tab in c("runs", "run_telemetry")) {
    stopifnot(DBI::dbExecute(con, sprintf("UPDATE %s SET status = 'FAILED'", tab)) == 1L)
  }
  ledgr_snapshot_close(s)
} else if (mode == "publish") {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = empty)
  t <- system.time(state <- ledgr_state_reconstruct("empty", con))
  stopifnot(identical(state$equity_curve$equity, numeric()),
            identical(DBI::dbReadTable(con, "runs")$status, "INCOMPLETE"))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  s <- ledgr_snapshot_open(sweep, "speed")
  stopifnot(!nrow(ledgr_run_list(s)))
  t <- system.time(x <- ledgr_sweep_strategy(s, "saved", trust = mode == "trust"))
  stopifnot(x$hash_verified, identical(is.function(x$strategy_function), mode == "trust"),
            identical(x$strategy_record$kind, "composed_helpers"))
  ledgr_snapshot_close(s)
}
if (mode != "write") cat(mode, "first elapsed ms after open", t[["elapsed"]] * 1000, "\n")
