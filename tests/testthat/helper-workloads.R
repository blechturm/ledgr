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

# The pin's entitlement-refusal input (dev/test_cut/pin_refusals/snapshot-evidence.R):
# AAA and BBB on eight sessions from 2021-01-04 (a closed weekend after the
# fifth), closes 21:00 UTC, an assumed membership of both, an opening of
# AAA 2 and BBB 1, and one complete corporate action of `subtype` on BBB with
# no entitlement clock, effective at session `effective` and known 6.5 hours
# before session `known` closes (NA: no knowledge time). Runs a hold strategy
# in the store at `db_path` and returns the refusal, or NULL when the run
# completes. `window`, a (start, end) session pair, runs only that window.
# With `folds`, a list of (test start, test end) session pairs, it runs a
# walk-forward instead, each fold training from the first session to the one
# before its test start.
entitlement_run <- function(subtype, effective, known = NA_integer_, window = NULL, folds = NULL,
                            db_path = tempfile(fileext = ".duckdb")) {
  days <- as.Date("2021-01-04") + c(0:4, 7:9)
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + seq_along(days)),
                data.frame(instrument_id = "BBB", ts_utc = utc(days), close = 20 + seq_along(days)))
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame(session_date = calendar, status = ifelse(open, "open", "closed"),
                         session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
  membership <- data.frame(effective_from = utc(days[[1L]] - 1), knowledge_time = utc(days[[1L]] - 1), source = "t")
  membership$members <- I(list(c("AAA", "BBB")))
  action <- data.frame(fact_id = "ca-unentitled", subtype = subtype, parent_instrument_id = "BBB",
                       effective_time = utc(days[[effective]]),
                       knowledge_time = if (is.na(known)) as.POSIXct(NA, tz = "UTC") else utc(days[[known]]) - 6.5 * 3600,
                       complete = TRUE, provenance_tier = "snapshot_bound", recipient_identity_validated = FALSE,
                       recipient_quantity_validated = FALSE, source = "ws45", stringsAsFactors = FALSE)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, data.frame(instrument_id = c("AAA", "BBB")), db_path = db_path,
    facts = ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(action),
                               ledgr::ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
                               ledgr::ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE,
                                                                       knowledge = "assume_effective")),
    price_basis = "split_adjusted")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    valuation_policy = ledgr::ledgr_valuation_stale(3), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 2, BBB = 1), cost_basis = c(AAA = 10, BBB = 21)),
    corporate_action_policy = ledgr::ledgr_corporate_actions_research())
  if (is.null(folds)) {
    result <- tryCatch(if (is.null(window)) {
      ledgr::ledgr_run(exp, run_id = "entitlement-refusal")
    } else {
      ledgr:::ledgr_run_window(exp, window = ledgr:::ledgr_experiment_window(exp, days[[window[[1L]]]], days[[window[[2L]]]]),
                               run_id = "entitlement-window")
    }, error = identity)
    if (inherits(result, "error")) return(result)
    close(result)
    return(NULL)
  }
  fold_list <- lapply(seq_along(folds), function(i) {
    ledgr::ledgr_fold(days[[1L]], days[[folds[[i]][[1L]] - 1L]], days[[folds[[i]][[1L]]]], days[[folds[[i]][[2L]]]],
                      fold_seq = i)
  })
  result <- tryCatch(suppressWarnings(ledgr::ledgr_walk_forward(
    exp, ledgr::ledgr_grid_named(candidate_1 = list(strategy = list())),
    ledgr:::ledgr_fold_list(fold_list, constructor = list(type_id = "explicit")),
    selection_rule = ledgr::ledgr_rule_argmax("annualized_return"), seed = 1L)), error = identity)
  if (inherits(result, "error")) return(result)
  lapply(result$test_runs, close)
  NULL
}
