# WS90. Attribution outside the timing matrix. Run in a fresh installed
# session from the package root, debug off. No elapsed time gate here.
library(ledgr)
source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R")
s <- ledgr_snapshot_from_df(cut45_book(10L, 252L), snapshot_id = "speed",
  price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
ex <- cut52_make(s, "plain", TRUE)
sw <- ledgr_sweep(ex, data.frame(goal = 1:8), seed = 42L, stop_on_error = TRUE)
ledgr_sweep_save(sw, s, "saved")
pick <- ledgr_candidate(ledgr_sweep_open(s, "saved"), 1L)
con <- ledgr:::get_connection(s)
stopifnot(nrow(pick$selection_view) == 8L)
sample_op <- function(name, n, op, prepare = function(i) NULL) {
  path <- tempfile()
  on.exit(Rprof(NULL))
  for (i in seq_len(n)) {
    prepare(i)
    Rprof(path, append = i > 1L, interval = .01)
    bt <- op(i)
    Rprof(NULL)
    value <- cut52_economics(bt)
    if (i == 1L) first <- value else stopifnot(identical(value, first))
  }
  profile <- readLines(path)
  stacks <- profile[startsWith(profile, '"')]
  stopifnot(length(stacks) > 0L)
  cat(name, n, cut52_hash(first), length(stacks), "samples\n")
  fields <- c("candidate_summary_json", "selected_candidate_json", "bar_axis",
              "run_completion_validate", "run_completion_read", "snapshot_hash",
              "check_publication_config", "strategy_extract_fetch", "fold_envelope",
              "strategy_check", "run_terminal_recovery_equity", "feature_defs_from_config")
  print(setNames(vapply(fields, function(key)
    sum(grepl(paste0('"ledgr_', key, '"'), stacks, fixed = TRUE)), 0L), fields))
  invisible(first)
}
fresh <- function(i) ledgr_promote(ex, pick, run_id = paste0("a", i))
original <- sample_op("fresh", 8L, fresh)
again <- sample_op("repeat", 60L, function(i) fresh(1L))
stopifnot(identical(original, again))
cat("selection bytes", nchar(ledgr:::ledgr_candidate_summary_json(pick$selection_view), "bytes"), "\n")
retry <- function(i) ledgr_run(ex, params = list(goal = 1L), seed = 42L, run_id = "source")
first <- cut52_economics(retry(0L))
fail <- function(i) {
  for (tab in c("runs", "run_telemetry")) {
    sql <- sprintf("UPDATE %s SET status = 'FAILED' WHERE run_id = 'source'", tab)
    stopifnot(DBI::dbExecute(con, sql) == 1L)
  }
  stopifnot(DBI::dbExecute(con, "DELETE FROM equity_curve WHERE run_id = 'source'") > 0L)
}
recovered <- sample_op("retry", 36L, retry, fail)
stopifnot(identical(first, recovered))
ledgr_snapshot_close(s)
