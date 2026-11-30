# Pin reference values for test-fold-sweeps-and-walk-forward.R
# (fixtures/fold-sweeps-and-walk-forward/), sourced by
# tools/extract-pin-reference.R, which provides the verified readers, fmt()
# and write().

# 1. A one-worker sweep (dev/lean_core/parity/loop_workloads.R,
# witness_sweep): the surface witness with k = 1 and k = 2, master seed 17,
# completed returns and closed trades retained. The candidate rows' scalar
# results, the retained returns and trades, and the memory sink's own
# buffers per candidate (as the A0 harness observed them,
# dev/bench/v0_2_3_output_freeze/lib.R, a0_memory_tables): its typed events
# and the diagnostic rows it kept.
sweep_columns <- c("candidate_id", "candidate_row", "status", "stop_reason", "final_equity", "total_return",
                   "annualized_return", "volatility", "sharpe_ratio", "max_drawdown", "n_trades", "win_rate", "avg_trade",
                   "time_in_market", "execution_seed", "error_class", "error_msg")
write(pin_gate_table("witness_sweep", "sweep", "sweep", sweep_columns), "surface-sweep-candidates.csv")
write(pin_gate_table("witness_sweep", "sweep", "sweep_returns"), "surface-sweep-returns.csv")
write(pin_gate_table("witness_sweep", "sweep", "sweep_trades", c("candidate_id", "candidate_row", "trade_seq", "close_ts_utc",
                                                                 "realized_pnl", "win_loss")),
      "surface-sweep-trades.csv")
write(pin_gate_table("witness_sweep", "sweep", "memory_events",
                     c("run_id", "event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee",
                       "cash_delta", "position_delta", "source", "position_before")),
      "surface-sweep-memory-events.csv")
write(pin_gate_table("witness_sweep", "sweep", "memory_diagnostics",
                     c("run_id", "diagnostic_seq", "ts_utc", "instrument_id", "stage", "outcome", "reason_code")),
      "surface-sweep-memory-diagnostics.csv")

# 2. A spot_fifo sweep (loop_workloads_slice5.R, s5_compiled_lots): the
# slice-4 bars, 10,000 cash, a ten-day plan of multi-lot partial closes; the
# pin's compiled arm. The candidate row, returns and trades.
write(pin_gate_table("s5_compiled_lots", "sweep", "sweep", sweep_columns), "spot-fifo-candidates.csv")
write(pin_gate_table("s5_compiled_lots", "sweep", "sweep_returns"), "spot-fifo-returns.csv")
write(pin_gate_table("s5_compiled_lots", "sweep", "sweep_trades", c("candidate_id", "candidate_row", "trade_seq", "close_ts_utc",
                                                                    "realized_pnl", "win_loss")),
      "spot-fifo-trades.csv")

# 3. A walk-forward session (loop_workloads.R, witness_walk_forward): two
# carried folds on the 14-bar witness snapshot, qty 2 or 4, argmax Sharpe,
# seed 24. The folds' windows, selections and statuses; every score; the two
# test runs' ledger events and equity curves in fold order. Run IDs, session
# IDs, candidate labels and the selection's wall-clock time are not selected.
write(pin_gate_table("witness_walk_forward", "walk_forward", "wf_folds",
                     c("fold_seq", "scheme", "train_start_utc", "train_end_utc", "test_start_utc", "test_end_utc",
                       "opening_state_policy", "selected_candidate_key", "status", "selection_source")),
      "walk-forward-folds.csv")
write(pin_gate_table("witness_walk_forward", "walk_forward", "wf_scores",
                     c("fold_seq", "window", "candidate_key", "metric_name", "metric_value", "n_trades", "status",
                       "execution_seed")),
      "walk-forward-scores.csv")
runs <- pin_gate_table("witness_walk_forward", "walk_forward", "wf_folds", c("fold_seq", "test_run_id"))
by_fold <- function(table, columns) {
  d <- pin_gate_table("witness_walk_forward", "walk_forward", table, c("run_id", columns))
  d <- cbind(fold_seq = runs$fold_seq[match(d$run_id, runs$test_run_id)], d[columns], stringsAsFactors = FALSE)
  d <- d[order(as.integer(d$fold_seq), seq_len(nrow(d))), ]
  rownames(d) <- NULL
  d
}
write(by_fold("ledger_events", c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee",
                                 "cash_delta", "position_delta", "source")),
      "walk-forward-ledger-events.csv")
write(by_fold("equity_curve", c("ts_utc", "cash", "positions_value", "equity")), "walk-forward-equity-curve.csv")

# The pin's recorded refusals of this topic (dev/test_cut/pin_refusals/fold-sweeps-and-walk-forward.R,
# recorded by capture.R): class chain and message per case.
write(pin_refusals("fold-sweeps-and-walk-forward"), "refusals.csv")
