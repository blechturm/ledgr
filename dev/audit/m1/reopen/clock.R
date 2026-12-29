# WS123. Compare the prepared and proven clocks on fresh disposable stores.
source("dev/audit/m1/common.R")
check <- function(declared) {
  if (declared) {
    # The second day has no observation. The previous day's mark remains usable.
    s <- availability_snapshot(list(A = c(10, NA, 12, 13, 14)))
    at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:4
    next_open <- at[5] - 6.5 * 3600
  } else {
    bars <- constant_bars(list(A = 10:14))
    at <- as.POSIXct("2020-01-01 10:00:00", tz = "UTC") + c(0, 900, 2700, 3000, 4800)
    bars$ts_utc <- at
    s <- ledgr_snapshot_from_df(bars)
    next_open <- at[5]
  }
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(100, positions = c(A = 2), cost_basis = c(A = 10)),
    valuation_policy = if (declared) ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(ex)
  w <- ledgr:::ledgr_experiment_window(ex, at[2], at[4])
  w$final_execution_ts_utc <- ledgr:::ledgr_normalize_ts_utc(next_open)
  b <- ledgr:::ledgr_run_window(ex, window = w, run_id = "carry", history_substrate = substrate)
  cfg <- b$config
  equity <- ledgr_results(b, "equity")
  close(b)
  con <- ledgr:::get_connection(s)
  input <- ledgr:::ledgr_recovery_input(con, "carry")
  bound <- ledgr:::ledgr_bind_source(con, input$record)
  on.exit(bound$release(), add = TRUE, after = FALSE)
  ledgr:::ledgr_prove_source(bound$con)
  stored <- ledgr:::ledgr_stored_run_clock(bound$con, input$config)$calendar
  expected <- ledgr:::ledgr_availability_run_calendar(
    list(sessions = substrate$sessions), cfg$backtest$start_ts_utc, cfg$backtest$end_ts_utc,
    cfg$backtest$final_execution_ts_utc)
  stopifnot(identical(stored, expected), identical(stored$pulses_posix, at[2:4]),
    identical(stored$final_execution_posix, next_open), nrow(equity) == 3L,
    identical(equity$equity, if (declared) c(120, 124, 126) else c(122, 124, 126)))
  rebuilt <- ledgr_state_reconstruct("carry", con)
  stopifnot(identical(rebuilt$equity_curve$equity, equity$equity))
  cat(if (declared) "sessions" else "bars", "prepared = proven, valued", nrow(equity),
      "last open", format(next_open, tz = "UTC"), "reconstruction equal\n")
}
check(FALSE)
check(TRUE)
