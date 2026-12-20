# Ten open sessions at a fictional daily venue. ABC did not print on day four.
library(ledgr)
dates <- as.Date("2024-01-01") + 0:9
sessions <- data.frame(session_date = dates, status = "open",
                       session_open = "09:00:00", session_close = "16:00:00")
calendar <- ledgr_facts_sessions(sessions, venue_id = "DEMO", timezone = "UTC",
                                 knowledge = "assume_effective")
observed <- c(1:3, 5:10)
closes <- c(10, 12, 14, 20, 18, 16, 11, 9, 8)
bars <- data.frame(instrument_id = "ABC",
                   ts_utc = as.POSIXct(paste(dates[observed], "16:00:00"), tz = "UTC"),
                   open = closes + 1, high = closes + 1, low = closes,
                   close = closes, volume = 100)
snapshot <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(calendar),
                                   db_path = ledgr_temp_store(), price_basis = "split_adjusted")

median_3 <- ledgr_indicator(
  "median_3", fn = function(window) stats::median(window$close),
  requires_bars = 3L, history_class = "bounded", required_fields = "close"
)
prototype <- ledgr_indicator_dev(snapshot, "ABC", bars$ts_utc[4], lookback = 3L)
prototype_day_5 <- prototype$test(function(window) stats::median(window$close))
close(prototype)

# Target two shares at the next open when the three-session median is at least 15.
strategy <- function(ctx, params) {
  passes <- ctx$median_3 >= 15
  selected <- ledgr_selection(ctx, where = passes, missing = "exclude")
  ledgr_target_quantity(selected, ctx, qty = 2)
}
# Without carry the medians are NA, NA, 12, NA, NA, NA, 18, 16, 11, 9.
# With carry the gap repeats 14, giving 14, 14, 18 on days four through six.
inspect_policy <- function(policy, label) {
  experiment <- ledgr_experiment(
    snapshot, strategy, features = list(median_3), universe = "ABC",
    opening = ledgr_opening(cash = 1000), timing_model = ledgr_timing_next_open(),
    history_policy = policy, cost_model = ledgr_cost_zero()
  )
  pulse <- ledgr_pulse_snapshot(experiment, ts_utc = dates[10])
  on.exit(close(pulse), add = TRUE)
  median_history <- ledgr_history_frame(pulse, feature = "median_3", lookback = Inf,
                                        min_observations = 0, layout = "long")
  close_history <- ledgr_history_frame(pulse, bar = "close", lookback = Inf,
                                       min_observations = 0, layout = "long")

  run <- ledgr_run(experiment)
  on.exit(close(run), add = TRUE)
  decisions <- ledgr_run_explain(run, "ABC")
  fills <- ledgr_results(run, "fills")
  day <- as.Date(median_history$ts_utc, tz = "UTC")
  decision <- match(median_history$ts_utc, decisions$ts_utc)
  trade <- match(day, as.Date(fills$ts_utc, tz = "UTC"))
  data.frame(
    policy = label, day, observed = close_history$observed,
    treated_close = close_history$value, median_3 = median_history$value,
    missing_reason = median_history$missing_reason,
    prototype_median = ifelse(day == dates[5], prototype_day_5, NA_real_),
    target_at_close = decisions$target_after_risk[decision],
    fill_at_open = fills$side[trade], qty = fills$qty[trade], price = fills$price[trade],
    realized_pnl = fills$realized_pnl[trade]
  )
}
no_carry <- inspect_policy(ledgr_history_policy(price_carry = NULL), "no_carry")
default_carry <- inspect_policy(ledgr_history_policy(), "default_carry")
evidence <- rbind(no_carry, default_carry)
write.csv(evidence, file.path(output_dir, "indicator.csv"), row.names = FALSE)
ledgr_snapshot_close(snapshot)
