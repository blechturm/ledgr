# Scenario inputs shared by the tests and by tools/debug-comparison.R, so each
# workload is written once. Each builds its own snapshot in a temporary file,
# runs it and returns the run's plain tables, or the refusal it raised. They
# compute no expected value.

# The run's fills, ledger, equity and diagnostics as plain data frames.
run_tables <- function(bt) {
  tables <- lapply(c(fills = "fills", ledger = "ledger", equity = "equity", diagnostics = "diagnostics"),
                   function(what) {
                     x <- as.data.frame(ledgr::ledgr_results(bt, what))
                     rownames(x) <- NULL
                     x
                   })
  tables
}

# The pin's gate workload s2_sizing_combo: three instruments A, B, C on 30
# daily bars from 2021-01-04, prices swinging 5 percent around 30, 45 and 12
# (open on a cosine, close on a sine), volume 1000. Every third pulse it
# rebalances to 30/30/20 percent of 90 percent of equity under a cost chain
# (10 bps spread, a fixed fee of 1, 5 bps of notional) and a 25 percent weight
# cap; 5000 opening cash, seed 11. `scale_after` halves every price after that
# instant (the lookahead check).
costed_run <- function(scale_after = NULL) {
  px <- c(A = 30, B = 45, C = 12)
  dates <- as.POSIXct("2021-01-04", tz = "UTC") + 86400 * 0:29
  bars <- do.call(rbind, lapply(names(px), function(id) {
    step <- 1:30
    close <- px[[id]] * (1 + 0.05 * sin(step + match(id, names(px))))
    open <- px[[id]] * (1 + 0.05 * cos(step + match(id, names(px))))
    data.frame(instrument_id = id, ts_utc = dates, open = open, high = pmax(open, close) * 1.001,
               low = pmin(open, close) * 0.999, close = close, volume = 1000, stringsAsFactors = FALSE)
  }))
  if (!is.null(scale_after)) {
    later <- bars$ts_utc > scale_after
    bars[later, c("open", "high", "low", "close")] <- bars[later, c("open", "high", "low", "close")] / 2
  }
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, snapshot_id = "s2_sizing_combo",
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    k <- ctx$state$k + 1L
    targets <- if (k %% 3L == 0L) {
      ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.3, B = 0.3, C = 0.2), invest_fraction = 0.9)
    } else {
      ctx$hold()
    }
    ledgr::ledgr_strategy_result(targets, k = k)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 5000),
    cost_model = ledgr::ledgr_cost_chain(ledgr::ledgr_cost_spread_bps(10), ledgr::ledgr_cost_fixed_fee(1),
                                         ledgr::ledgr_cost_notional_bps_fee(5)),
    risk_chain = ledgr::ledgr_risk_max_weight(0.25), portfolio_state = list(k = 0L))
  bt <- ledgr::ledgr_run(exp, run_id = "s2-s2_sizing_combo", seed = 11L)
  on.exit(close(bt), add = TRUE)
  run_tables(bt)
}

# Two instruments at constant prices on four declared sessions; the opening
# holds the given positions at cost basis 1 and sells both to zero on the
# first session, so both fills land on the same pulse. Returns the refusal,
# or NULL when the run completes.
overflow_run <- function(prices, positions) {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  ids <- names(prices)
  bars <- do.call(rbind, lapply(ids, function(id) {
    data.frame(ts_utc = pulses, instrument_id = id, open = prices[[id]], high = prices[[id]],
               low = prices[[id]], close = prices[[id]], volume = 1000)
  }))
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
  exp <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1000, positions = positions, cost_basis = stats::setNames(rep(1, 2), ids)))
  bt <- tryCatch(ledgr::ledgr_run(exp, run_id = "overflow", seed = 1L), error = identity)
  if (inherits(bt, "error")) return(bt)
  close(bt)
  NULL
}

# An opening of AAA 100 at cost basis 50, priced 60 on each of `days` daily
# bars, run under `strategy` and `cost_model` in the store at `db_path`.
# Returns the run's tables, or the refusal it raised.
opening_run <- function(strategy, cost_model, days = 3L, run_id = "opening",
                        db_path = tempfile(fileext = ".duckdb")) {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(60, days))), db_path = db_path)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = cost_model,
    opening = ledgr::ledgr_opening(cash = 10000, positions = c(AAA = 100), cost_basis = c(AAA = 50)))
  bt <- tryCatch(ledgr::ledgr_run(exp, run_id = run_id), error = identity)
  if (inherits(bt, "error")) return(bt)
  on.exit(close(bt), add = TRUE)
  run_tables(bt)
}

# The pin's workload s2_sizing_notice on the bars of costed_run() (A, B, C on
# 30 daily bars from 2021-01-04): the first pulse rebalances to A at 30
# percent of 90 percent of equity with the intent reason "first rebalance",
# the second to B alone, the third is an empty adjust and later pulses hold;
# 5000 opening cash, zero cost, seed 11.
sizing_notice_run <- function() {
  px <- c(A = 30, B = 45, C = 12)
  dates <- as.POSIXct("2021-01-04", tz = "UTC") + 86400 * 0:29
  bars <- do.call(rbind, lapply(names(px), function(id) {
    step <- 1:30
    close <- px[[id]] * (1 + 0.05 * sin(step + match(id, names(px))))
    open <- px[[id]] * (1 + 0.05 * cos(step + match(id, names(px))))
    data.frame(instrument_id = id, ts_utc = dates, open = open, high = pmax(open, close) * 1.001,
               low = pmin(open, close) * 0.999, close = close, volume = 1000, stringsAsFactors = FALSE)
  }))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, snapshot_id = "s2_sizing_notice", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    k <- ctx$state$k + 1L
    targets <- switch(as.character(k),
      "1" = ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.3), invest_fraction = 0.9),
      "2" = ledgr::ledgr_target_rebalance(ctx, weights = c(B = 0.3), invest_fraction = 0.9),
      "3" = ledgr::ledgr_target_adjust(ctx), ctx$hold())
    ledgr::ledgr_strategy_result(targets, k = k, intent_reason = if (k == 1L) "first rebalance" else NULL)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 5000),
                                 cost_model = ledgr::ledgr_cost_zero(), portfolio_state = list(k = 0L))
  bt <- ledgr::ledgr_run(exp, run_id = "s2-s2_sizing_notice", seed = 11L)
  on.exit(close(bt), add = TRUE)
  run_tables(bt)
}

# The pin's workload s5_restart_plain: A, B and C on ten daily 16:00 UTC bars
# from 2020-01-01 (closes 30 + k / 4, 45 - k / 5 and 12 + k %% 3; open =
# close, high and low 1 apart), seed 21, 10,000 cash, zero cost. The strategy
# targets A 5 on day 2, C 3 or 2 from a draw on day 3, B 2 on day 4 and A 1
# on day 7. The first attempt fails on day 5 (option ledgr.s5_fail); a fresh
# invocation under the same run ID then completes. Returns both attempts'
# statuses and the completed run's tables.
seeded_restart_run <- function() {
  at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
  closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
  bars <- do.call(rbind, lapply(names(closes), function(id) {
    data.frame(ts_utc = at, instrument_id = id, open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1,
               close = closes[[id]], volume = 1000, stringsAsFactors = FALSE)
  }))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("A", "B", "C")),
    price_basis = "split_adjusted", snapshot_id = "s5_restart_plain", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (isTRUE(getOption("ledgr.s5_fail")) && identical(ctx$ts_utc, "2020-01-05T16:00:00Z")) stop("s5 probe failure")
    if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) target[["A"]] <- 5
    if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) target[["C"]] <- if (stats::runif(1L) > 0.5) 3 else 2
    if (identical(ctx$ts_utc, "2020-01-04T16:00:00Z")) target[["B"]] <- 2
    if (identical(ctx$ts_utc, "2020-01-07T16:00:00Z")) target[["A"]] <- 1
    target
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e4),
                                 cost_model = ledgr::ledgr_cost_zero())
  withr::with_options(list(ledgr.s5_fail = TRUE),
    try(close(ledgr::ledgr_run(exp, run_id = "s5-s5_restart_plain", seed = 21L)), silent = TRUE))
  first <- ledgr::ledgr_run_list(snapshot)$status
  bt <- ledgr::ledgr_run(exp, run_id = "s5-s5_restart_plain", seed = 21L)
  on.exit(close(bt), add = TRUE)
  c(run_tables(bt), list(status = c(first = first, rerun = ledgr::ledgr_run_list(snapshot)$status)))
}
