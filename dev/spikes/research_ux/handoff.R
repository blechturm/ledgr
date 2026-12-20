library(ledgr)

make_handoff <- function() {
  path <- tempfile(fileext = ".duckdb")
  bars <- data.frame(
    ts_utc = ledgr_utc("2024-01-08 21:00:00") + (0:3) * 86400,
    instrument_id = "ABC", open = c(45, 45, 60, 60),
    high = c(46, 46, 61, 61), low = c(44, 44, 59, 59), close = c(45, 45, 60, 60),
    volume = 100
  )
  snapshot <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "week")
  on.exit(ledgr_snapshot_close(snapshot))
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (ledgr_utc(ctx$ts_utc) == ledgr_utc("2024-01-09 21:00:00")) {
      targets[] <- params$units
    }
    targets
  }
  exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 100),
                          cost_model = ledgr_cost_zero())
  quantities <- c(run_f = 0, run_m = 2)
  for (id in names(quantities)) {
    bt <- ledgr_run(exp, params = list(units = unname(quantities[id])), run_id = id)
    close(bt)
  }
  list(path = path, snapshot_id = snapshot$snapshot_id, ids = names(quantities))
}

review_run <- function(snapshot, id) {
  bt <- ledgr_run_open(snapshot, id)
  on.exit(close(bt))
  equity <- ledgr_results(bt, "equity")
  fills <- ledgr_results(bt, "fills")
  diagnostics <- ledgr_results(bt, "diagnostics")
  decisions <- subset(diagnostics, stage == "decision")
  executions <- subset(diagnostics, stage == "execution")
  history <- ledgr_run_explain(bt, unique(decisions$instrument_id))

  # This store has one instrument. Match decision history to that decision's
  # attempted execution, which has a separate bar timestamp and price.
  decision <- match(history$ts_utc, decisions$decision_ts_utc)
  execution <- match(history$ts_utc, executions$decision_ts_utc)
  balance <- match(history$ts_utc, equity$ts_utc)
  utc <- function(x) format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  data.frame(
    run_id = id, instrument = history$instrument_id,
    decision_utc = utc(history$ts_utc), cash = equity$cash[balance],
    equity = equity$equity[balance], decision_mark = decisions$price[decision],
    target_before_risk = history$target_before_risk,
    target_after_risk = history$target_after_risk, intent_reason = history$intent_reason,
    outcome = history$execution_outcome, reason = history$execution_reason,
    execution_utc = utc(executions$execution_ts_utc[execution]),
    execution_price = executions$price[execution], position = history$resulting_position,
    run_fills = nrow(fills)
  )
}

review_handoff <- function(handoff) {
  snapshot <- ledgr_snapshot_open(handoff$path, handoff$snapshot_id, verify = TRUE)
  on.exit(ledgr_snapshot_close(snapshot))
  comparison <- ledgr_run_compare(snapshot, handoff$ids)
  print(as.data.frame(comparison)[, c("run_id", "final_equity", "total_return", "n_trades")])
  do.call(rbind, lapply(comparison$run_id, function(id) review_run(snapshot, id)))
}

handoff_evidence <- review_handoff(make_handoff())
write.csv(handoff_evidence, file.path(output_dir, "handoff.csv"), row.names = FALSE)
