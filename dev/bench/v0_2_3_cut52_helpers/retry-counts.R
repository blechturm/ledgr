# WS88. Run once per installed arm, debug off, from the package root.
library(ledgr)
folder <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])))
source(file.path(folder, "../timing/protocols/cut52-helpers-1/workloads.R"))
s <- ledgr_snapshot_from_df(cut45_book(10L, 252L), snapshot_id = "speed", price_basis = "split_adjusted")
ex <- cut52_make(s, "plain", TRUE)
run <- function() ledgr_run(ex, params = list(goal = 1L), seed = 42, run_id = "source")
original <- run()
equity <- ledgr_results(original, "equity")
close(original)
con <- ledgr:::get_connection(s)
DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED'")
DBI::dbExecute(con, "UPDATE run_telemetry SET status = 'FAILED'")
DBI::dbExecute(con, "DELETE FROM equity_curve")
ns <- asNamespace("ledgr")
targets <- c("snapshot_hash", "prove_source", "store_transaction", "run_completion_read",
             "run_completion_validate", "run_terminal_recovery_equity", "check_publication_config",
             "replay_accounting_events", "run_equity_prefix_commit", "publish_status",
             "strategy_preflight", "strategy_check", "strategy_extract_fetch", "feature_defs_from_config",
             "fold_envelope", "call_strategy_fn", "time_now", "store_assert_current")
counts <- setNames(rep(NA_integer_, length(targets)), targets)
for (name in targets) {
  fn <- paste0("ledgr_", name)
  if (!exists(fn, ns, inherits = FALSE)) next
  counts[name] <- 0L
  invisible(trace(fn, where = ns, print = FALSE,
                  tracer = substitute(counts[label] <<- counts[label] + 1L, list(label = name))))
}
recovered <- run()
measured <- counts
stopifnot(identical(ledgr_results(recovered, "equity"), equity),
          DBI::dbReadTable(con, "runs")$status == "DONE",
          measured["fold_envelope"] == 0L, measured["call_strategy_fn"] == 0L,
          measured["run_equity_prefix_commit"] == 1L)
close(recovered)
ledgr_snapshot_close(s)
print(measured)
cat("RETRY PASS\n")
