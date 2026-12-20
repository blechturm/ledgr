# Example for a UTC, single-instrument study. Edit or reuse these statements.
pulse <- ledgr_pulse_snapshot(trial$experiment, ts_utc = trial$to)
prices <- ledgr_history_frame(pulse, bar = "close", instruments = trial$instrument,
                              lookback = Inf, layout = "long", min_observations = 0)
signal <- ledgr_history_frame(pulse, feature = "trend", instruments = trial$instrument,
                              lookback = Inf, layout = "long", min_observations = 0)
close(pulse)
series <- dplyr::inner_join(
  dplyr::select(prices, ts_utc, observed, close = value),
  dplyr::select(signal, ts_utc, trend = value, reason = missing_reason),
  by = "ts_utc"
) |>
  dplyr::mutate(session = as.Date(ts_utc, tz = "UTC")) |>
  dplyr::filter(session >= trial$from) |>
  dplyr::select(session, observed, close, trend, reason)

history <- ledgr_run_explain(trial$run, trial$instrument)
attempts <- ledgr_results(trial$run, "diagnostics") |>
  dplyr::filter(stage == "execution", instrument_id == trial$instrument)
decisions <- history |>
  dplyr::select(decision = ts_utc, target = target_after_risk,
                outcome = execution_outcome, reason = execution_reason,
                position = resulting_position) |>
  dplyr::left_join(dplyr::select(attempts, decision = decision_ts_utc,
                                 execution = execution_ts_utc, price),
                   by = "decision") |>
  dplyr::select(decision, target, outcome, reason, execution, price, position)
