# Fictional instruments, daily UTC sessions and zero costs throughout the study.
make_case <- function(name) {
  if (name == "Elm") {
    dates <- as.Date("2025-03-03") + 0:9
    prices <- c(18, 17, 19, NA, 20, 22, 24, 23, 22, 21)
    opens <- c(18, 18, 17, NA, 20, 20, 22, 26, 22, 21)
    threshold <- 22
    shares <- 3
    cash <- 75
  } else if (name == "Ash") {
    dates <- as.Date("2025-05-05") + 0:9
    prices <- c(30, 31, NA, 29, 30, 31, 33, 37, 35, 34)
    opens <- c(30, 30, NA, 29, 29, 30, 31, 33, 36, 35)
    threshold <- 31.5
    shares <- 2
    cash <- 80
  } else {
    stop("Unknown research case.")
  }
  sessions <- data.frame(session_date = dates, status = "open",
                         session_open = "09:00:00", session_close = "16:00:00")
  calendar <- ledgr_facts_sessions(sessions, venue_id = "DEMO", timezone = "UTC",
                                   knowledge = "assume_effective")
  bars <- data.frame(instrument_id = name, ts_utc = ledgr_utc(paste(dates, "16:00:00")),
                     open = opens, high = pmax(prices, opens), low = pmin(prices, opens),
                     close = prices, volume = 100)
  snap <- ledgr_snapshot_from_df(bars[!is.na(prices), ], facts = ledgr_facts(calendar),
                                 price_basis = "split_adjusted", db_path = ledgr_temp_store())
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[is.finite(ctx$trend) & ctx$trend >= params$threshold] <- params$shares
    targets
  }
  experiment <- ledgr_experiment(
    snap, strategy, features = ledgr_feature_map(trend = ledgr_ind_sma(3L)),
    history_policy = ledgr_history_policy(price_carry = NULL),
    opening = ledgr_opening(cash), cost_model = ledgr_cost_zero()
  )
  run <- ledgr_run(experiment, params = list(threshold = threshold, shares = shares),
                   run_id = "study")
  list(instrument = name, experiment = experiment, run = run, from = dates[2],
       to = tail(dates, 1), shares = shares, threshold = threshold, opening_cash = cash,
       source_prices = data.frame(session = dates, open = opens, close = prices),
       finish = function() { close(run); ledgr_snapshot_close(snap) })
}
