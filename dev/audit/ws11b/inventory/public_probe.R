# Public help and installed-package witness. The two-instrument workflow
# follows the ledgr_walk_forward_list help example.
args <- commandArgs(TRUE)
stopifnot(length(args) == 1L)
scratch <- "E:/ledgr-tmp/ws11b/inventory"
dir.create(file.path(scratch, "tmp"), recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(scratch, "tmp"), TZ = "UTC")
audit_lib <- "E:/ledgr-tmp/ws11b/lib"
.libPaths(c(audit_lib, .libPaths()))
library(ledgr)
stopifnot(as.character(packageVersion("ledgr")) == "0.3.0",
          normalizePath(find.package("ledgr")) == normalizePath(file.path(audit_lib, "ledgr")))
options(width = 80, crayon.enabled = FALSE, cli.num_colors = 1)

probe <- function() {
  for (topic in c("summary.ledgr_backtest", "ledgr_results", "ledgr_run_preparation",
                  "ledgr_walk_forward_list", "print.ledgr_candidate_comparison",
                  "ledgr_sweep_strategy", "ledgr_backtest", "LEDGR_LAST_BAR_NO_FILL",
                  "print.ledgr_backtest", "close.ledgr_backtest", "plot.ledgr_backtest",
                  "as_tibble.ledgr_backtest")) {
    cat("Help:", topic, length(utils::help(topic, package = "ledgr")), "\n")
  }
  bars <- ledgr_sim_bars(n_instruments = 2, n_days = 60, seed = 1)
  store <- tempfile(tmpdir = file.path(scratch, "tmp"), fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(bars, db_path = store)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE, after = FALSE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[] <- params$qty
    targets
  }
  ex <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(100000),
                         cost_model = ledgr_cost_zero(), features = list(ledgr_ind_sma(3)))
  bt <- ledgr_run(ex, params = list(qty = 1), run_id = "inventory-run")
  on.exit(close(bt), add = TRUE, after = FALSE)
  overview <- summary(bt)
  cat("\nOverview:", class(overview), "\n", paste(names(overview), collapse = ", "), "\n")
  for (what in c("completion", "valuation", "actions", "sizing")) {
    focused <- summary(bt, what = what)
    matches <- identical(focused, overview[[what]])
    cat("Focused:", what, "identical to overview:", matches, "\n")
    stopifnot(matches)
  }
  for (what in c("equity", "returns", "fills", "trades", "availability",
                 "ledger", "diagnostics", "reconciliation")) {
    rows <- ledgr_results(bt, what)
    cat("Result:", what, nrow(rows), match("run_id", names(rows)),
        typeof(rows$run_id), class(rows)[[1L]], paste(names(rows), collapse = ", "), "\n")
    stopifnot(is.character(rows$run_id), all(rows$run_id == "inventory-run"))
    if (what %in% c("equity", "returns", "fills", "trades", "availability")) {
      stopifnot(names(rows)[[1L]] == "run_id")
    }
  }
  direct <- ledgr_run_fills(bt)
  result <- ledgr_results(bt, "fills")
  cat("run_fills:", paste(class(direct), collapse = "/"),
      "results fills:", paste(class(result), collapse = "/"),
      "column names identical:", identical(names(direct), names(result)),
      "all column vectors identical:", all(mapply(identical, direct, result)), "\n")
  preparation <- ledgr_run_preparation(snapshot, "inventory-run")
  cat("Preparation:", class(preparation), "status", attr(preparation, "status"), "\n",
      paste(names(preparation), collapse = ", "), "\n")
  print(preparation)
  cat("\nBacktest print\n")
  print(bt)
  cat("\nSummary lead\n")
  writeLines(head(capture.output(print(overview)), 8))
  cat("\nExplanation print\n")
  fills <- ledgr_results(bt, "fills")
  explain <- ledgr_run_explain(bt, fills$instrument_id[[1L]])
  writeLines(head(capture.output(print(explain)), 12))

  grid <- data.frame(qty = c(1, 2))
  sw <- ledgr_sweep(ex, grid, seed = 1L)
  ledgr_sweep_save(sw, snapshot, sweep_id = "inventory-sweep")
  extracted <- ledgr_sweep_strategy(snapshot, "inventory-sweep")
  stopifnot(isTRUE(extracted$hash_verified), !"strategy_function" %in% names(extracted))
  cat("\nSaved strategy:", class(extracted), "hash_verified", extracted$hash_verified,
      "strategy_function returned", "strategy_function" %in% names(extracted), "\n")
  cat("Sweep print\n")
  print(sw)
  cat("Review print\n")
  print(ledgr_sweep_review(sw, rank_by = dplyr::desc(sharpe_ratio)))
  cat("Candidate print\n")
  candidate <- ledgr_candidate(sw, 1L)
  print(candidate)
  promoted <- ledgr_promote(ex, candidate, run_id = "inventory-promoted")
  on.exit(close(promoted), add = TRUE, after = FALSE)
  cat("\nPromotion print\n")
  print(ledgr_promotion_context(promoted))

  folds <- ledgr_folds_rolling(
    start = min(bars$ts_utc), end = max(bars$ts_utc),
    train_window = "5 weeks", test_window = "3 weeks", step = "3 weeks"
  )
  wf <- ledgr_walk_forward(ex, grid, folds, ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
  on.exit(invisible(lapply(wf$test_runs, close)), add = TRUE, after = FALSE)
  sessions <- ledgr_walk_forward_list(snapshot)
  reopened <- ledgr_walk_forward_open(snapshot, sessions$session_id[[1L]])
  cat("\nTest run entries, live and reopened:",
      class(wf$test_runs[[1L]])[[1L]], class(reopened$test_runs[[1L]])[[1L]], "\n")
  cat("\nSession list:", class(sessions), nrow(sessions), "\n",
      paste(names(sessions), collapse = ", "), "\n")
  cat("Candidate comparison:", class(wf$candidate_comparison), nrow(wf$candidate_comparison),
      "reopened parity", identical(wf$candidate_comparison, reopened$candidate_comparison), "\n",
      paste(names(wf$candidate_comparison), collapse = ", "), "\n")
  stopifnot(identical(wf$candidate_comparison, reopened$candidate_comparison))
  cat("Walk-forward print\n")
  print(wf)
  print(ledgr_walk_forward_grid(snapshot, sessions$session_id[[1L]]))
  print(wf$candidate_comparison)
  print(wf$degradation)

  # Registry example cleanup can be done with the documented deregistration
  # operation. Use an isolated R session and a unique audit-specific name.
  registry_name <- "ws11b_inventory_last_close"
  ind <- ledgr_indicator(id = registry_name, fn = function(window) tail(window$close, 1),
                         requires_bars = 1)
  cat("\nRegistry name initially absent:", !registry_name %in% ledgr_indicator_list(), "\n")
  ledgr_indicator_register(ind)
  on.exit(ledgr_indicator_remove(registry_name), add = TRUE, after = FALSE)
  cat("Registry public get agrees:", identical(ledgr_indicator_get(registry_name), ind),
      "listed:", registry_name %in% ledgr_indicator_list(), "\n")
  removed <- ledgr_indicator_remove(registry_name)
  absent <- !registry_name %in% ledgr_indicator_list()
  cat("Public removal:", isTRUE(removed), "absent:", absent, "\n")
  stopifnot(isTRUE(removed), absent)
}

capture.output(probe(), file = args[[1L]])
