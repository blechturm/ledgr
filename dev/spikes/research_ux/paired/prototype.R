# Study-only readers for the trial's single UTC instrument and one order per decision.
study_series <- function(experiment, instrument, from, to, feature) {
  pulse <- ledgr_pulse_snapshot(experiment, ts_utc = to)
  on.exit(close(pulse))
  prices <- ledgr_history_frame(pulse, bar = "close", instruments = instrument,
                                lookback = Inf, min_observations = 0, layout = "long")
  signal <- ledgr_history_frame(pulse, feature = feature, instruments = instrument,
                                lookback = Inf, min_observations = 0, layout = "long")
  stopifnot(identical(prices$ts_utc, signal$ts_utc))
  rows <- data.frame(session = as.Date(prices$ts_utc, tz = "UTC"), observed = prices$observed,
                     close = prices$value, value = signal$value, reason = signal$missing_reason)
  names(rows)[4L] <- feature
  rows[rows$session >= from, ]
}

study_decisions <- function(run, instrument) {
  history <- ledgr_run_explain(run, instrument)
  diagnostics <- ledgr_results(run, "diagnostics")
  trades <- diagnostics[diagnostics$stage == "execution" &
                          diagnostics$instrument_id %in% instrument, ]
  stopifnot(!anyDuplicated(trades$decision_ts_utc))
  row <- match(history$ts_utc, trades$decision_ts_utc)
  data.frame(decision = history$ts_utc, target = history$target_after_risk,
             outcome = history$execution_outcome, reason = history$execution_reason,
             execution = trades$execution_ts_utc[row], price = trades$price[row],
             position = history$resulting_position)
}
