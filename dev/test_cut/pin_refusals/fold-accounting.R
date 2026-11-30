# Public pin API, matching overflow_run()'s earlier cash-overflow call.
# No condition text is supplied by this input builder.
cases <- list(earlier_cash_overflow = function() {
  prices <- c(A = 1.9, B = 1e308)
  positions <- c(A = 1e308, B = 2)
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  ids <- names(prices)
  bars <- do.call(rbind, lapply(ids, function(id) data.frame(ts_utc = pulses, instrument_id = id,
    open = prices[[id]], high = prices[[id]], low = prices[[id]], close = prices[[id]], volume = 1000)))
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400), venue_id = "XNYS")
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = ids),
    facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted",
    db_path = tempfile(fileext = ".duckdb"), snapshot_id = "overflow")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1L, 10L), "2024-01-01")) targets[] <- 0
    targets
  }
  experiment <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1000, positions = positions,
      cost_basis = stats::setNames(rep(1, length(ids)), ids)))
  close(ledgr::ledgr_run(experiment, run_id = "overflow", seed = 1L))
})
