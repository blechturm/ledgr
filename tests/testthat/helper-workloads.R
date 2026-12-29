# Scenario inputs shared by the tests and by tools/debug-comparison.R, so each
# workload is written once. Each builds its own snapshot in a temporary file,
# runs it and returns the run's plain tables, or the refusal it raised. They
# compute no expected value.

# The run's fills, ledger, equity and diagnostics as plain data frames.
run_tables <- function(bt) {
  tables <- lapply(c(fills = "fills", ledger = "ledger", equity = "equity", diagnostics = "diagnostics",
                     reconciliation = "reconciliation"),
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

# The pin's gate workload tight_cash: A, B and C on ten wave bars around 10,
# 20 and 30 (1 percent), 100 opening cash, zero cost, seed 11. It buys 3/2/2
# on the second pulse, sells A and buys C on the fourth, buys 5/4/4 on the
# sixth and sells B on the eighth, so cash limits the buys.
tight_cash_run <- function() {
  snapshot <- ledgr::ledgr_snapshot_from_df(wave_bars(c(A = 10, B = 20, C = 30), 10L, drift = 0.01),
                                            snapshot_id = "lw_tight_cash", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    want <- switch(substr(ctx$ts_utc, 1L, 10L), "2021-01-05" = c(A = 3, B = 2, C = 2), "2021-01-07" = c(A = 0, C = 3),
                   "2021-01-09" = c(A = 5, B = 4, C = 4), "2021-01-11" = c(B = 0), NULL)
    if (!is.null(want)) targets[names(want)] <- want
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
                                 cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "lw-lw_tight_cash", seed = 11L)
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

# The pin's slice-4 bars: A, B and C on ten daily 16:00 UTC bars from
# 2020-01-01, open equal to close, high and low one away.
slice4_bars <- function() {
  at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
  closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
  do.call(rbind, lapply(names(closes), function(id) {
    data.frame(ts_utc = at, instrument_id = id, open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1,
               close = closes[[id]], volume = 1000, stringsAsFactors = FALSE)
  }))
}

# The slice-4 bars sealed with their instrument table, split-adjusted, with
# the given facts, as `snapshot_id` in a temporary file (open).
slice4_snapshot <- function(snapshot_id, facts = NULL) {
  ledgr::ledgr_snapshot_from_df(slice4_bars(), instruments_df = data.frame(instrument_id = c("A", "B", "C")),
                                facts = facts, price_basis = "split_adjusted", snapshot_id = snapshot_id,
                                db_path = tempfile(fileext = ".duckdb"))
}

# The pin's s4_opening: an opening of A 10 at 28 and B 5 at 47 with 10,000
# cash on the slice-4 bars, zero cost, seed 21; A to 14 on day 3, B to 2 on
# day 5, A out and 3 C on day 8.
opening_book_run <- function() {
  snapshot <- slice4_snapshot("s4_opening")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    plan <- list("2020-01-03T16:00:00Z" = c(A = 14), "2020-01-05T16:00:00Z" = c(B = 2),
                 "2020-01-08T16:00:00Z" = c(A = 0, C = 3))
    targets <- ctx$hold()
    step <- plan[[ctx$ts_utc]]
    if (!is.null(step)) targets[names(step)] <- step
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 10, B = 5), cost_basis = c(A = 28, B = 47)))
  bt <- ledgr::ledgr_run(exp, run_id = "s4-s4_opening", seed = 21L)
  on.exit(close(bt), add = TRUE)
  run_tables(bt)
}

# The pin's refused runs. "s4_cash_overflow": the slice-4 bars, an opening of
# A 10 at 28 held, and a dividend on A of 1e308 per unit entitled on day 3
# and paid on day 6 (seed 21). "ovf_<hold|sell>_<price>": S alone at a
# constant price on four declared sessions from 2024-01-01, an opening of
# 1e308 S at basis 1 and 1000 cash, held or sold to zero on the first
# session (seed 1). Returns the condition, the run's stored status and the
# number of ledger rows the store kept; with `sweep`, the same experiment as
# a one-candidate sweep instead: its status, error class and message.
refused_run <- function(workload, sweep = FALSE) {
  params <- list()
  if (identical(workload, "s4_cash_overflow")) {
    at <- function(k) as.POSIXct(paste(as.Date("2020-01-01") + k - 1L, "16:00:00"), tz = "UTC")
    dividend <- data.frame(fact_id = "d1", subtype = "ordinary_cash_dividend", parent_instrument_id = "A",
      entitlement_time = at(3L), effective_time = at(6L), knowledge_time = at(1L) - 3600, complete = TRUE,
      refusal_reason = NA_character_, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1e308,
      gross_cash_validated = TRUE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE,
      source = "s4", stringsAsFactors = FALSE)
    snapshot <- slice4_snapshot(workload, ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(dividend)))
    strategy <- function(ctx, params) ctx$hold()
    opening <- ledgr::ledgr_opening(cash = 1e4, positions = c(A = 10), cost_basis = c(A = 28))
    run_id <- "s4-s4_cash_overflow"
    seed <- 21L
  } else {
    price <- as.numeric(sub(".*_", "", workload))
    pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
    bars <- data.frame(ts_utc = pulses, instrument_id = "S", open = price, high = price, low = price, close = price,
                       volume = 1000)
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "S"),
      facts = ledgr::ledgr_facts(session_facts(as.Date(pulses))), price_basis = "split_adjusted",
      snapshot_id = workload, db_path = tempfile(fileext = ".duckdb"))
    params$sell <- startsWith(workload, "ovf_sell")
    strategy <- function(ctx, params) {
      targets <- ctx$hold()
      if (params$sell && identical(substr(ctx$ts_utc, 1L, 10L), "2024-01-01")) targets[["S"]] <- 0
      targets
    }
    opening <- ledgr::ledgr_opening(cash = 1000, positions = c(S = 1e308), cost_basis = c(S = 1))
    run_id <- paste0("ovf-", workload)
    seed <- 1L
  }
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(), opening = opening)
  if (sweep) {
    row <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = params)), seed = seed)
    return(list(status = row$status, class = row$error_class, message = row$error_msg))
  }
  condition <- tryCatch({
    close(ledgr::ledgr_run(exp, params = params, run_id = run_id, seed = seed))
    NULL
  }, error = identity)
  list(condition = condition,
       status = store_rows(snapshot$db_path, "SELECT status FROM runs WHERE run_id = ?", list(run_id))$status,
       kept_events = store_rows(snapshot$db_path, "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ?",
                                list(run_id))$n)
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
  close_walk_test_runs(result$test_runs)
  NULL
}

# The pin's workload s5_restart_plain: A, B and C on ten daily 16:00 UTC bars
# from 2020-01-01 (closes 30 + k / 4, 45 - k / 5 and 12 + k %% 3; open =
# close, high and low 1 apart), seed 21, 10,000 cash, zero cost. The strategy
# targets A 5 on day 2, C 3 or 2 from a draw on day 3, B 2 on day 4 and A 1
# on day 7. The first attempt fails on day 5 (restart marker ledgr.s5_fail); a fresh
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
    if (!is.null(findRestart("ledgr.s5_fail")) && identical(ctx$ts_utc, "2020-01-05T16:00:00Z")) stop("s5 probe failure")
    if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) target[["A"]] <- 5
    if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) target[["C"]] <- if (stats::runif(1L) > 0.5) 3 else 2
    if (identical(ctx$ts_utc, "2020-01-04T16:00:00Z")) target[["B"]] <- 2
    if (identical(ctx$ts_utc, "2020-01-07T16:00:00Z")) target[["A"]] <- 1
    target
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e4),
                                 cost_model = ledgr::ledgr_cost_zero())
  withRestarts(
    try(close(ledgr::ledgr_run(exp, run_id = "s5-s5_restart_plain", seed = 21L)), silent = TRUE), ledgr.s5_fail = identity)
  first <- ledgr::ledgr_run_list(snapshot)$status
  bt <- ledgr::ledgr_run(exp, run_id = "s5-s5_restart_plain", seed = 21L)
  on.exit(close(bt), add = TRUE)
  c(run_tables(bt), list(status = c(first = first, rerun = ledgr::ledgr_run_list(snapshot)$status)))
}

# Scheduled-skip scenarios: declared daily sessions from 2020-01-01 closing at
# 16:00 UTC, zero cost, CLOCK trading every session at 1, and unless stated an
# opening of 100 cash and 2 AAA at basis 8 held without a decision. `due`
# names the sessions the schedule decides; every other session is a skip.
# `by_hand` is the same decision written for a run without a schedule: it
# holds on every session that is not due.
#   no_holding      no position; the membership is AAA, then empty, then AAA.
#   freeze_exit     AAA trades on days 1, 4 and 5; under a zero-session stale
#                   horizon that freezes, it freezes on day 2 and leaves the
#                   frozen set on day 4.
#   sold_frozen     AAA trades on days 1, 3 and 4; the day-2 decision sells it
#                   while frozen, at day 3's open.
#   terminal        AAA trades on day 1 only and is known inactive, labelled
#                   bankruptcy, from day 3; the policy writes it off.
#   held_nonmember  the membership is CLOCK alone, so AAA is a held nonmember.
#   reentry_state   AAA at 10 and BBB at 20, nothing held; the membership is
#                   both, then BBB alone on day 2, then both from day 3. An
#                   asset counter `seen` starts at 0. A decision buys one BBB
#                   when nothing was seen, else one of each unseen member, and
#                   counts every member it saw.
#   horizon_stop    AAA trades on day 1 only; a one-session stale horizon that
#                   refuses.
#   refusal_sold    AAA at 10 with a 0.5 dividend entitled on day 2 and
#                   effective on day 4; the day-1 decision sells it at day 2's
#                   open, and the policy refuses the cash amount.
scheduled_skip_case <- function(case) {
  at <- function(day) as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + (day - 1) * 86400
  hold <- function(ctx, params) ctx$hold()
  freeze <- function(sessions) ledgr::ledgr_valuation_stale(sessions, exhausted = "freeze")
  held <- ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8))
  spec <- list(families = list(), opening = held, strategy = hold, by_hand = hold, universe = NULL,
               valuation = freeze(0L), asset_state = NULL,
               policy = ledgr::ledgr_corporate_actions(held_terminal_position = "write_off"))
  case_spec <- switch(case,
    no_holding = list(prices = list(AAA = rep(10, 4), CLOCK = rep(1, 4)), due = "2020-01-04",
      families = list(availability_membership(list("AAA", character(), "AAA"), days = c(1L, 2L, 4L))),
      opening = ledgr::ledgr_opening(cash = 100), universe = ledgr::ledgr_universe_members("U")),
    freeze_exit = list(prices = list(AAA = c(10, NA, NA, 13, 13), CLOCK = rep(1, 5)), due = "2020-01-05"),
    sold_frozen = list(prices = list(AAA = c(10, NA, 12, 13), CLOCK = rep(1, 4)), due = "2020-01-02",
      strategy = function(ctx, params) ctx$flat(),
      by_hand = function(ctx, params) if (substr(ctx$ts_utc, 1L, 10L) == "2020-01-02") ctx$flat() else ctx$hold()),
    terminal = list(prices = list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)), due = "2020-01-04",
      families = list(availability_terminal(day = 3L))),
    held_nonmember = list(prices = list(AAA = c(10, NA, NA, 13), CLOCK = rep(1, 4)), due = "2020-01-04",
      families = list(availability_membership(list("CLOCK"), days = 1L)),
      universe = ledgr::ledgr_universe_members("U")),
    reentry_state = list(prices = list(AAA = rep(10, 5), BBB = rep(20, 5)), due = c("2020-01-01", "2020-01-04"),
      families = list(availability_membership(list(c("AAA", "BBB"), "BBB", c("AAA", "BBB")), days = 1:3)),
      opening = ledgr::ledgr_opening(cash = 100), universe = ledgr::ledgr_universe_members("U"),
      asset_state = list(seen = 0L),
      strategy = function(ctx, params) {
        seen <- ctx$state$seen
        targets <- ctx$hold()
        if (all(seen == 0L)) targets[["BBB"]] <- 1 else targets[names(seen)[seen == 0L]] <- 1
        ledgr::ledgr_strategy_result(targets, seen = seen + 1L)
      },
      by_hand = function(ctx, params) {
        if (!substr(ctx$ts_utc, 1L, 10L) %in% c("2020-01-01", "2020-01-04")) return(ctx$hold())
        seen <- ctx$state$seen
        targets <- ctx$hold()
        if (all(seen == 0L)) targets[["BBB"]] <- 1 else targets[names(seen)[seen == 0L]] <- 1
        ledgr::ledgr_strategy_result(targets, seen = seen + 1L)
      }),
    horizon_stop = list(prices = list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)), due = "2020-01-04",
      valuation = ledgr::ledgr_valuation_stale(1L, exhausted = "refuse")),
    refusal_sold = list(prices = list(AAA = rep(10, 5), CLOCK = rep(1, 5)), due = "2020-01-01",
      strategy = function(ctx, params) ctx$flat(),
      by_hand = function(ctx, params) if (substr(ctx$ts_utc, 1L, 10L) == "2020-01-01") ctx$flat() else ctx$hold(),
      families = list(ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "sold-dividend",
        subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = at(2L),
        effective_time = at(4L), knowledge_time = at(1L) - 86400, complete = TRUE,
        provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE))),
      policy = ledgr::ledgr_corporate_actions(cash_amount = "refuse")),
    stop("unknown scheduled-skip case: ", case))
  spec[names(case_spec)] <- case_spec
  spec
}

# Runs one scheduled-skip scenario and returns its plain tables with the
# completion record, or the refusal it raised. `by_hand` drops the schedule
# and takes the same decisions on the due sessions inside a strategy that
# holds on every other session.
scheduled_skip_run <- function(case, by_hand = FALSE) {
  s <- scheduled_skip_case(case)
  snapshot <- availability_snapshot(s$prices, s$families)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  args <- list(snapshot, if (by_hand) s$by_hand else s$strategy, opening = s$opening,
               cost_model = ledgr::ledgr_cost_zero(), valuation_policy = s$valuation,
               corporate_action_policy = s$policy,
               schedule = if (!by_hand) ledgr::ledgr_schedule_dates(as.Date(s$due)))
  if (!is.null(s$universe)) args$universe <- s$universe
  if (!is.null(s$asset_state)) args$asset_state <- s$asset_state
  bt <- tryCatch(ledgr::ledgr_run(do.call(ledgr::ledgr_experiment, args), run_id = case), error = identity)
  if (inherits(bt, "error")) return(bt)
  on.exit(close(bt), add = TRUE)
  tables <- run_tables(bt)
  completion <- unclass(summary(bt, what = "completion"))
  tables$completion <- completion[setdiff(names(completion), "run_id")]
  tables
}

# Inspection field register Section 6, independent of production ordering.
evaluation_fields <- c(
  "completion_evidence_available", "completion_status", "requested_start_utc",
  "requested_end_utc", "achieved_start_utc", "achieved_end_utc", "stop_reason",
  "last_fully_valued_ts_utc", "last_executed_ts_utc", "complete_performance",
  "affected_instrument_ids", "affected_exposure", "affected_exposure_ts_utc",
  "affected_exposure_basis", "assumptions_available", "valuation_state",
  "frozen_instrument_sessions", "max_frozen_equity_weight", "frozen_at_end_value",
  "assumed_terminal_outcomes"
)
