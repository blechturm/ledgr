# Fold accounting: cost resolution and accounting events
# (contracts.md#contract-execution-accounting-events,
# contracts.md#contract-execution-cost-model) and fill and lot validity
# (contracts.md#contract-execution-fills-and-lots); also the final-pulse and
# next-open fill rules (contracts.md#contract-execution-decision-and-fill-contexts),
# a restart's opening import (contracts.md#contract-execution-fold-carrier),
# the short-exposure refusal (contracts.md#contract-execution-fold-core) and
# the fills reader's FIFO legs (contracts.md#contract-result-fills-and-sweep-restoration).
#
# Reference: the pin's recorded outcomes (fixtures/fold-accounting/,
# PROVENANCE.md there) compared exactly, as canonical text; where the pin has
# no record, hand arithmetic and literals (the last section).
# Invariant: the shared checker (helper-shared-fixtures.R) on the reference run.
# Negative: the contracted refusal class and literal message.
#
# Not tested here: the compiled accounting selector (test-fold-entry.R),
# DISPOSITION and corporate-action postings (test-fold-corporate-actions.R,
# test-fold-finalisation.R), cost constructors and chain identity
# (test-execution-cost-model.R), the lot kernel's deep and opposing-lot
# arithmetic (test-fold-accounting-replay.R)
# and the planner's refusals (test-fold-carrier.R).
# Replays the recorded lot streams on the current kernel and returns the same
# tables, every output recomputed: per row the applied lot effects and leg
# fees, per step the book totals or the refusal.
replay_lot_streams <- function(rows, steps) {
  num <- function(x) as.numeric(x)
  text <- function(x) ifelse(is.na(x), NA_character_, sprintf("%.17g", x))
  applied <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close", "realized_delta",
               "event_realized", "event_cost_basis")
  rows[c(applied, "leg_close_fee", "leg_open_fee")] <- NA_character_
  steps[c("total_cost_basis", "realized_pnl", "realized_comp", "refusal_class", "refusal_message")] <- NA_character_
  for (stream in unique(steps$stream)) {
    book <- ledgr_lot_book(as.integer(steps$instruments[steps$stream == stream][[1L]]))
    for (i in which(steps$stream == stream)) {
      r <- which(rows$stream == stream & rows$step == steps$step[[i]])
      a <- rows[r, ]
      pos <- as.integer(a$pos)
      args <- switch(steps$op[[i]],
        fill = list(pos = pos, side = as.integer(a$side), qty = num(a$qty), price = num(a$price), fee = num(a$fee)),
        opening = list(pos = pos, qty = num(a$qty), price = num(a$price)),
        disposition = list(pos = pos, side = as.integer(a$side), qty = num(a$qty), price = num(a$price),
                           realized_model_pnl = num(a$realized_model_pnl)),
        apply_blocks = list(operation = as.integer(a$operation), pos = pos, side = as.integer(a$side), qty = num(a$qty),
                            price = num(a$price), fee = num(a$fee), realized_model_pnl = num(a$realized_model_pnl),
                            new_run = as.logical(a$new_run)))
      out <- tryCatch(do.call(get(paste0("ledgr_lot_", steps$op[[i]])), c(list(book), args)), error = identity)
      if (inherits(out, "error")) {
        steps$refusal_class[[i]] <- class(out)[[1L]]
        steps$refusal_message[[i]] <- conditionMessage(out)
        next
      }
      book <- out$book
      steps[i, c("total_cost_basis", "realized_pnl", "realized_comp")] <-
        text(c(book$total_cost_basis, book$realized_pnl, book$realized_comp))
      for (k in applied) rows[[k]][r] <- text(out$applied[[k]])
      if (identical(steps$op[[i]], "fill")) {
        legs <- ledgr_fill_leg_fees(args$fee, out$applied$close_qty, out$applied$open_qty)
        rows$leg_close_fee[r] <- text(legs$close)
        rows$leg_open_fee[r] <- text(legs$open)
      }
    }
  }
  list(rows = rows, steps = steps)
}
# The pin's overflow workloads (dev/lean_core/parity/loop_workloads_overflow.R):
# two instruments at constant prices on four declared sessions, an opening of
# the given positions at cost basis 1, sold to zero on the first session.
overflow_run <- function(prices, positions) {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  ids <- names(prices)
  bars <- do.call(rbind, lapply(ids, function(id) data.frame(ts_utc = pulses, instrument_id = id,
    open = prices[[id]], high = prices[[id]], low = prices[[id]], close = prices[[id]], volume = 1000)))
  sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = pulses - 86400), venue_id = "XNYS")
  db <- withr::local_tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = ids), facts = ledgr_facts(sessions),
    price_basis = "split_adjusted", db_path = db, snapshot_id = "overflow")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1L, 10L), "2024-01-01")) targets[] <- 0
    targets
  }
  experiment <- ledgr_experiment(snapshot, strategy, cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000, positions = positions, cost_basis = stats::setNames(rep(1, length(ids)), ids)))
  tryCatch(close(ledgr_run(experiment, run_id = "overflow", seed = 1L)), error = identity)
}
testthat::test_that("a cost chain resolves each fill's price and fee as the pin recorded them", {
  ledgr_test_claim("LCL-0553", block = "LTB-0571", rule = "contract-execution-accounting-events",
                   kind = "reference", faults = c("cost_fees_presummed", "cost_notional_reassociated"))
  frozen <- ledgr_test_frozen("fold-accounting", "cost-resolution.csv")
  got <- frozen
  for (case in unique(frozen$case)) {
    r <- which(frozen$case == case)
    resolve <- ledgr_cost_resolver_from_model(eval(str2lang(frozen$model[[r[[1L]]]])))
    out <- resolve(as.integer(frozen$side[r]), as.numeric(frozen$qty[r]), as.numeric(frozen$open[r]))
    got$price[r] <- sprintf("%.17g", out$price)
    got$fee[r] <- sprintf("%.17g", out$fee)
  }
  testthat::expect_identical(got, frozen)
})
testthat::test_that("a costed run publishes the fills, ledger and equity the pin recorded", {
  ledgr_test_claim("LCL-0554", block = "LTB-0572", rule = "contract-execution-accounting-events", kind = "reference")
  run <- ledgr_test_reference("costed_run")
  ordered <- list(
    fills = run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ],
    ledger = run$ledger[order(run$ledger$event_seq), ],
    equity = run$equity[order(run$equity$ts_utc), ]
  )
  files <- c(fills = "costed-run-fills.csv", ledger = "costed-run-ledger-events.csv", equity = "costed-run-equity-curve.csv")
  for (table in names(files)) {
    frozen <- ledgr_test_frozen("fold-accounting", files[[table]])
    testthat::expect_identical(ledgr_test_canonical(ordered[[table]], names(frozen)), frozen, label = table)
  }
})
testthat::test_that("a costed run conserves cash, reconciles its fees and keeps positions equal to their lots", {
  ledgr_test_claim("LCL-0555", block = "LTB-0573", rule = "contract-execution-accounting-events", kind = "invariant")
  run <- ledgr_test_reference("costed_run")
  testthat::expect_identical(ledgr_test_invariant_violations(run, ledgr_test_references$costed_run$opening_cash), character())
})
# A second durable run perturbs later bars for the shared lookahead checker.
# ledgr-test-profile: review
testthat::test_that("halving every bar after a cutoff changes no decision, fill, ledger row or equity row up to it", {
  ledgr_test_claim("LCL-0556", block = "LTB-0574", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("costed_run", as.POSIXct("2021-01-20", tz = "UTC")), character())
})
# ledgr-test-profile: fast
testthat::test_that("the lot kernel replays the pin's recorded streams row for row", {
  ledgr_test_claim("LCL-0557", block = "LTB-0575", rule = "contract-execution-fills-and-lots",
                   kind = "reference", faults = "ordered_total_by_sum")
  rows <- ledgr_test_frozen("fold-accounting", "lot-stream-rows.csv")
  steps <- ledgr_test_frozen("fold-accounting", "lot-stream-steps.csv")
  got <- replay_lot_streams(rows, steps)
  testthat::expect_identical(got$steps, steps)
  testthat::expect_identical(got$rows, rows)
})
testthat::test_that("an earlier fill's non-finite cash delta refuses before a later fill's lot overflow", {
  ledgr_test_claim("LCL-0558", block = "LTB-0576", rule = "contract-execution-accounting-events",
                   kind = "negative", faults = "ovf_earlier_rows_skipped")
  # A sells 1e308 units at 1.9 (infinite proceeds); B sells 2 units bought at 1 for 1e308 (infinite P&L).
  ledgr_test_expect_refusal("fold-accounting", "earlier_cash_overflow",
    { refused <- overflow_run(c(A = 1.9, B = 1e308), c(A = 1e308, B = 2)); if (inherits(refused, "error")) stop(refused); refused })
})
testthat::test_that("a fill whose lot accounting overflows refuses as invalid fill input before any later delta check", {
  ledgr_test_claim("LCL-0559", block = "LTB-0577", rule = "contract-execution-fills-and-lots", kind = "negative")
  # The reverse order: A's lot overflows first, B's proceeds would be infinite.
  refused <- overflow_run(c(A = 1e308, B = 1.9), c(A = 2, B = 1e308))
  testthat::expect_s3_class(refused, "ledgr_invalid_lot_fill")
  testthat::expect_identical(conditionMessage(refused), "Invalid fill input for lot accounting.")
})
testthat::test_that("invalid fill quantities, prices, sides and fees leave the input book unchanged", {
  ledgr_test_claim("LCL-0870", block = "LTB-0870", rule = "contract-execution-fills-and-lots", kind = "negative")
  book <- ledgr_lot_book(1L)
  # The immutable input is independently serialized before each refusal.
  before <- serialize(book, NULL)
  inputs <- list(c(NA_real_, 1, 100, 0), c(1, 0, 100, 0), c(1, 1, 0, 0), c(1, 1, 100, -0.01))
  for (x in inputs) {
    side <- if (is.na(x[[1L]])) ledgr_lot_side(NA_character_) else as.integer(x[[1L]])
    refused <- tryCatch(ledgr_lot_fill(book, 1L, side, x[[2L]], x[[3L]], x[[4L]]), error = identity)
    testthat::expect_s3_class(refused, "ledgr_invalid_lot_fill")
    testthat::expect_identical(conditionMessage(refused), "Invalid fill input for lot accounting.")
    testthat::expect_identical(serialize(book, NULL), before)
  }
})
testthat::test_that("exact closes, over-closes and multiple live lots match the pin's complete books", {
  ledgr_test_claim("LCL-0871", block = "LTB-0871", rule = "contract-execution-fills-and-lots", kind = "reference",
    faults = c("simple_admits_over", "simple_close_sign"))
  frozen <- ledgr_test_frozen("accounting", "simple-boundaries.csv")
  for (i in seq_len(nrow(frozen))) {
    args <- lapply(frozen[i, c("book", "pos", "side", "qty", "price", "fee")], function(x) eval(str2lang(x)))
    before <- serialize(args$book, NULL)
    got <- do.call(ledgr_lot_fill, args)
    testthat::expect_identical(got, eval(str2lang(frozen$value[[i]])), info = frozen$case[[i]])
    testthat::expect_identical(serialize(args$book, NULL), before)
  }
})
# --- blocks with an independent oracle where the pin has no record ----------
#
# These keep their own expected values: hand arithmetic, literals or a
# second production path, on the smallest input that carries the rule.
# The canonical planner on one fixed-basket decision pulse: `open` is the
# prepared next-open matrix and `delta` the context targets from flat.
dense_plan <- function(open, delta, has_next = TRUE) {
  n <- length(delta)
  ledgr:::ledgr_plan_pulse(context_pos = seq_len(n), target_qty = as.numeric(delta), position = numeric(n),
    actionable_k = seq_len(n), member = rep(TRUE, n), exec_ts = if (has_next) 1577923200 else NA_real_,
    next_open = if (has_next) as.numeric(open[, 2L, drop = TRUE]) else rep(NA_real_, nrow(open)),
    execution_view = list(member = rep(TRUE, n), restricted = rep(FALSE, n), reason_offset = rep(0L, n),
                          reason_count = rep(0L, n), reason_code = integer()),
    epoch_valid = TRUE, cost_resolver = ledgr_test_cost_resolver(), cash = 1e300,
    instrument_ids = paste0("I", seq_len(nrow(open))))
}
# Daily bars from 2020-01-01 at the given constant-per-day prices (open =
# high = low = close), volume 1000, one column per instrument.
opening_bars <- function(prices) {
  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (seq_along(prices[[1L]]) - 1L)
  do.call(rbind, lapply(names(prices), function(id) data.frame(instrument_id = id, ts_utc = ts, open = prices[[id]],
    high = prices[[id]], low = prices[[id]], close = prices[[id]], volume = 1000, stringsAsFactors = FALSE)))
}
# A strategy setting AAA's target on the named decision days, holding otherwise.
opening_targets <- function(by_ts) {
  function(ctx, params) {
    targets <- ctx$hold()
    if (ctx$ts_utc %in% names(by_ts)) targets["AAA"] <- unname(by_ts[[ctx$ts_utc]])
    targets
  }
}
opening_equity <- function(db_path, run_id) {
  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  DBI::dbGetQuery(opened$con, "SELECT realized_pnl, unrealized_pnl FROM equity_curve WHERE run_id = ? ORDER BY ts_utc",
                  params = list(run_id))
}
testthat::test_that("a notional fee is charged on the spread-adjusted price before the price is rounded", {
  ledgr_test_claim("LCL-1073", block = "LTB-1073", rule = "contract-execution-cost-model", kind = "reference",
                   faults = c("cost_columns_short", "cost_rounding_skipped"))
  # BUY 3 at 100.123456789 under 7 bps of spread and a 10 bps notional fee,
  # prices rounded to two digits.
  resolve <- ledgr:::ledgr_cost_resolver_from_model(ledgr_cost_chain(ledgr_cost_spread_bps(7), ledgr_cost_notional_bps_fee(10)),
                                                    price_round_digits = 2L)
  fill <- resolve(1L, 3, 100.123456789)
  adjusted <- 100.123456789 * (1 + 7 / 20000)
  testthat::expect_equal(fill$price, round(adjusted, 2), info = "the exposed price is the rounded adjusted price")
  testthat::expect_equal(fill$fee, abs(3 * adjusted) * 10 / 10000, info = "the notional fee uses the unrounded adjusted price")
})
testthat::test_that("a decision on the final pulse plans no fill and records the final-pulse reason", {
  ledgr_test_claim("LCL-0002", block = "LTB-0002", rule = "contract-execution-decision-and-fill-contexts",
                   kind = "negative")
  plan <- dense_plan(matrix(100, 1L, 1L), 1, has_next = FALSE)
  testthat::expect_length(plan$fill$k, 0L)
  testthat::expect_identical(plan$economic_event_kinds, integer())
  testthat::expect_identical(ledgr:::.ledgr_plan_reason_levels[plan$rejection$primary], "final_pulse_no_execution")
  # The costed run rebalances A, B and C on its final pulse: each execution
  # row of that decision carries the final-pulse reason and no event.
  run <- ledgr_test_reference("costed_run")
  d <- run$diagnostics
  final <- d[d$decision_ts_utc %in% max(run$equity$ts_utc) & d$stage == "execution", , drop = FALSE]
  testthat::expect_identical(final$instrument_id, c("A", "B", "C"))
  testthat::expect_identical(unique(final$reason_code), "final_pulse_no_execution", info = "the final decision is recorded")
  testthat::expect_true(all(is.na(final$event_seq) & is.na(final$execution_ts_utc)), info = "the final decision executes nothing")
})

# A probed durable run (about 1.3 s): review; LTB-0572 detects its faults (an ignored resolved price or fee, a crossed
# instrument mapping) in the fast lane through the costed run's exact fills and equity.
# ledgr-test-profile: review
testthat::test_that("the next-open plan takes the projected next bar of its own instrument and resolves its cost", {
  ledgr_test_claim("LCL-1078", block = "LTB-1078", rule = "contract-execution-decision-and-fill-contexts",
                   kind = "reference", faults = c("resolved_price_ignored", "resolved_fees_ignored"))
  # AAA's second session is `bar`; BBB has distinct values, so a crossed
  # instrument mapping is visible. BUY 10 of AAA under 7 bps spread and a
  # fixed fee of 1.25.
  bar <- list(open = 100, high = 101, low = 99, close = 100.5, volume = 100000)
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:2
  bars <- rbind(data.frame(ts_utc = pulses, instrument_id = "AAA", open = c(100, bar$open, 100),
    high = c(100.5, bar$high, 100.5), low = c(99.5, bar$low, 99.5), close = c(100, bar$close, 100),
    volume = c(500, bar$volume, 500)),
    data.frame(ts_utc = pulses, instrument_id = "BBB", open = 50, high = 51, low = 49, close = 50.5, volume = 700))
  sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = pulses - 86400, stringsAsFactors = FALSE), venue_id = "XNYS")
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr_facts(sessions), price_basis = "split_adjusted", db_path = ledgr_test_fresh_path("next-bar"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  plan_pulse <- ledgr:::ledgr_plan_pulse
  testthat::local_mocked_bindings(ledgr_plan_pulse = function(context_pos, target_qty, position, actionable_k, member, exec_ts,
                                                              next_open, execution_view, epoch_valid, cost_resolver, cash,
                                                              instrument_ids) {
    out <- plan_pulse(context_pos, target_qty, position, actionable_k, member, exec_ts, next_open, execution_view, epoch_valid,
                      cost_resolver, cash, instrument_ids)
    if (is.null(seen$fill) && length(out$fill$k)) {
      seen$fill <- out$fill
      seen$ids <- instrument_ids
    }
    out
  }, .package = "ledgr")
  fields <- c("open", "high", "low", "close", "volume")
  # P3's next-bar column statement, where the probe reads the projected bar.
  rec <- ledgr_test_fold_probe(mark = list(list(id = "next_col", where = "p3_plan",
    after = quote(next_col <- if (i < n_pulse) pulse_cols[[i + 1L]] else col + 1L), observe = c("next_col", "i"),
    callbacks = list(packet = function(frame) {
      nc <- get("next_col", envir = frame)
      b <- get("bars", envir = frame)
      stats::setNames(lapply(fields, function(f) as.numeric(b[[f]][, nc])), fields)
    }))))
  first_day <- function(ctx, params) {
    t <- ctx$hold()
    if (substr(ctx$ts_utc, 1L, 10L) == "2024-01-01") t[["AAA"]] <- 10
    t
  }
  exp <- ledgr_experiment(snapshot, first_day, opening = ledgr_opening(cash = 1e4),
                          cost_model = ledgr_cost_chain(ledgr_cost_spread_bps(7), ledgr_cost_fixed_fee(1.25)))
  close(ledgr_run(exp, run_id = "next-bar", seed = 1L))
  ledgr_test_probe_check(rec, fired = "next_col")
  packet <- ledgr_test_probe_events(rec, "next_col", "mark")[[1L]]$callbacks$packet
  fill <- seen$fill
  projected <- function(p, ids) all(vapply(fields, function(f) identical(p[[f]][[match("AAA", ids)]], bar[[f]]), logical(1)))
  testthat::expect_identical(seen$ids[fill$pos], "AAA")
  testthat::expect_identical(fill$side, 1L)
  testthat::expect_equal(fill$qty, 10)
  testthat::expect_true(projected(packet, seen$ids), info = "the packet holds AAA's next bar")
  testthat::expect_equal(packet$volume[[match("AAA", seen$ids)]], 100000)
  # Through the fold equals the one-row batch at the same bar.
  single <- ledgr_test_next_open_fill(desired_qty_delta = 10, spread_bps = 7, commission_fixed = 1.25,
    next_bar = list(instrument_id = "AAA", ts_utc = .POSIXct(fill$exec_ts, tz = "UTC"), open = 100))
  for (f in c("side", "qty", "price", "fee", "cash_delta", "position_delta", "exec_ts")) {
    testthat::expect_identical(fill[[f]], single$fill[[f]], info = f)
  }
  # Controls: a crossed instrument mapping and each corrupted bar field fail the oracle.
  testthat::expect_false(projected(packet, rev(seen$ids)))
  for (f in fields) {
    bad <- packet
    bad[[f]][[match("AAA", seen$ids)]] <- bad[[f]][[match("AAA", seen$ids)]] + 1
    testthat::expect_false(projected(bad, seen$ids), info = f)
  }
})
testthat::test_that("fractional long and short lots closed to zero leave no live lot and no basis", {
  ledgr_test_claim("LCL-1079", block = "LTB-1079", rule = "contract-execution-fills-and-lots", kind = "reference")
  # 0.1 + 0.2 opened, 0.3 closed, both signs.
  for (side in c(1L, -1L)) {
    book <- ledgr:::ledgr_lot_book(1L)
    book <- ledgr:::ledgr_lot_fill(book, 1L, side, 0.1, 10, 0)$book
    book <- ledgr:::ledgr_lot_fill(book, 1L, side, 0.2, 10, 0)$book
    book <- ledgr:::ledgr_lot_fill(book, 1L, -side, 0.3, 10, 0)$book
    testthat::expect_identical(ledgr:::ledgr_lot_book_live_count(book, 1L), 0L, info = side)
    testthat::expect_equal(book$total_cost_basis, 0, info = side)
  }
})
# Two durable runs (a partial run and its restart) on one snapshot: heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a restart after a partial opening liquidation realizes the opening basis exactly once", {
  ledgr_test_claim("LCL-0019", block = "LTB-0023", rule = "contract-execution-fold-carrier", kind = "reference")
  # Opening AAA 100 at basis 50, price 60 throughout: sell 40, stop after one
  # pulse, restart, sell the remaining 60.
  db_path <- ledgr_test_fresh_path("opening-restart")
  snapshot <- ledgr_snapshot_from_df(opening_bars(list(AAA = c(60, 60, 60, 60))), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  run_id <- "opening-restart"
  cfg <- ledgr_config(snapshot = snapshot, universe = "AAA",
    strategy = opening_targets(c("2020-01-01T00:00:00Z" = 60, "2020-01-02T00:00:00Z" = 0)), strategy_params = list(),
    backtest = ledgr_backtest_config(start = snapshot$metadata$start_date, end = snapshot$metadata$end_date, initial_cash = 10000),
    features = list(), timing_model = ledgr_timing_next_open(),
    cost_model_hash = ledgr:::ledgr_cost_model_hash(ledgr_cost_zero()), cost_plan_json = ledgr:::ledgr_cost_plan_json(ledgr_cost_zero()),
    db_path = snapshot$db_path, opening = ledgr_opening(cash = 10000, positions = c(AAA = 100), cost_basis = c(AAA = 50)),
    seed = NULL)
  substrate <- ledgr_test_config_substrate(cfg)
  ledgr:::ledgr_run_fold(cfg, run_id = run_id, control = list(max_pulses = 1L), history_substrate = substrate)
  ledgr_run_config(cfg, run_id = run_id, history_substrate = substrate)
  bt <- ledgr:::new_ledgr_backtest(run_id, db_path, cfg)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr_results(bt, what = "fills")
  closes <- fills[fills$action == "CLOSE", , drop = FALSE]
  testthat::expect_equal(closes$qty, c(40, 60))
  testthat::expect_equal(closes$realized_pnl, c(400, 600))
  equity <- opening_equity(db_path, run_id)
  testthat::expect_equal(equity$realized_pnl[[nrow(equity)]], 1000)
  testthat::expect_equal(equity$unrealized_pnl[[nrow(equity)]], 0)
  opened <- ledgr_test_open_duckdb(db_path)
  rebuilt <- ledgr_state_reconstruct(run_id, opened$con)
  ledgr_test_close_duckdb(opened$con, opened$drv)
  testthat::expect_equal(rebuilt$positions$qty[rebuilt$positions$instrument_id == "AAA"], 0)
  testthat::expect_equal(rebuilt$equity_curve$realized_pnl[[nrow(rebuilt$equity_curve)]], 1000)
  testthat::expect_equal(rebuilt$equity_curve$unrealized_pnl[[nrow(rebuilt$equity_curve)]], 0)
})
# A durable run read back through fills, equity and metrics (about 1 s): review.
# ledgr-test-profile: review
testthat::test_that("an opening liquidation's fill keeps its gross P&L while equity realizes it net of the fee", {
  ledgr_test_claim("LCL-1075", block = "LTB-1075", rule = "contract-execution-accounting-events", kind = "reference",
                   faults = c("resolved_fees_ignored", "swapped_fee_split"))
  # Opening AAA 100 at basis 50, sold flat at 60 under a fixed fee of 5.
  db_path <- ledgr_test_fresh_path("opening-fee")
  snapshot <- ledgr_snapshot_from_df(opening_bars(list(AAA = c(60, 60, 60))), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(ledgr_experiment(snapshot = snapshot, strategy = function(ctx, params) ctx$flat(),
    opening = ledgr_opening(cash = 10000, positions = c(AAA = 100), cost_basis = c(AAA = 50)),
    cost_model = ledgr_cost_fixed_fee(5)), run_id = "opening-fee")
  on.exit(close(bt), add = TRUE)
  fills <- ledgr_results(bt, what = "fills")
  testthat::expect_equal(fills$fee[[1]], 5)
  testthat::expect_equal(fills$realized_pnl[[1]], 1000, info = "fill P&L is gross")
  equity <- opening_equity(db_path, bt$run_id)
  testthat::expect_equal(equity$realized_pnl[[nrow(equity)]], 995, info = "equity P&L is net of the fee")
  testthat::expect_equal(equity$unrealized_pnl[[nrow(equity)]], 0)
  metrics <- ledgr_compute_metrics(bt)
  testthat::expect_equal(metrics$avg_trade, 1000)
  testthat::expect_equal(metrics$n_trades, 1L)
})
# A durable run that refuses (about 0.7 s): review.
# ledgr-test-profile: review
testthat::test_that("a target through zero from an opening long refuses as short exposure instead of opening a short lot", {
  ledgr_test_claim("LCL-1076", block = "LTB-1076", rule = "contract-execution-fold-core", kind = "negative",
                   faults = "risk_short_check_skipped")
  snapshot <- ledgr_snapshot_from_df(opening_bars(list(AAA = c(60, 60, 55))), db_path = ledgr_test_fresh_path("opening-flip"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- -150
    targets
  }
  exp <- ledgr_experiment(snapshot = snapshot, strategy = strategy, cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 10000, positions = c(AAA = 100), cost_basis = c(AAA = 50)))
  testthat::expect_error(ledgr_run(exp, run_id = "opening-flip"), class = "ledgr_short_exposure_unsupported")
})
testthat::test_that("the fills reader splits a reversal's fee and realizes FIFO P&L per instrument over stress sequences", {
  ledgr_test_claim("LCL-1077", block = "LTB-1077", rule = "contract-result-fills-and-sweep-restoration", kind = "reference",
                   faults = c("simple_admits_over", "simple_close_sign", "swapped_fee_split"))
  test_con <- get_test_connection()
  on.exit(close_test_connection(test_con), add = TRUE)
  # SEQ_A: buy 100 at 10, sell 250 at 12 (fee 10), buy 150 at 11; SEQ_B: three
  # buys of 10, sell 25 at 13; BTC buy 1 at 100, sell 1 at 110; ETH buy 2.
  rows <- ledgr_test_complete_fill_rows(data.frame(event_id = sprintf("ev_%02d", 1:10), run_id = "fifo-stress",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 1:10, event_type = "FILL",
    instrument_id = c("SEQ_A", "SEQ_A", "SEQ_A", "SEQ_B", "SEQ_B", "SEQ_B", "SEQ_B", "BTC", "ETH", "BTC"),
    side = c("BUY", "SELL", "BUY", "BUY", "BUY", "BUY", "SELL", "BUY", "BUY", "SELL"),
    qty = c(100, 250, 150, 10, 10, 10, 25, 1, 2, 1), price = c(10, 12, 11, 10, 11, 12, 13, 100, 50, 110),
    fee = c(0, 10, rep(0, 8)), event_seq = 1:10, stringsAsFactors = FALSE))
  DBI::dbAppendTable(test_con$con, "ledger_events", rows)
  bt <- ledgr:::new_ledgr_backtest(run_id = "fifo-stress", db_path = test_con$db_path,
                                   config = list(data = list(snapshot_id = "snap_fifo")))
  on.exit(close(bt), add = TRUE)
  fills <- ledgr_run_fills(bt)
  seq_a <- fills[fills$instrument_id == "SEQ_A", , drop = FALSE]
  flip <- seq_a[seq_a$side == "SELL", , drop = FALSE]
  testthat::expect_equal(flip$action, c("CLOSE", "OPEN"))
  testthat::expect_equal(flip$fee, c(4, 6), tolerance = 1e-12, info = "the fee splits pro rata over the legs")
  testthat::expect_equal(sum(flip$fee), rows$fee[[2]], tolerance = 1e-12)
  testthat::expect_equal(flip$realized_pnl, c(200, 0))
  testthat::expect_equal(seq_a$realized_pnl, c(0, 200, 0, 150))
  testthat::expect_equal(fills$realized_pnl[fills$instrument_id == "SEQ_B"], c(0, 0, 0, 55))
  testthat::expect_equal(fills$realized_pnl[fills$instrument_id == "BTC"], c(0, 10))
  testthat::expect_equal(fills$realized_pnl[fills$instrument_id == "ETH"], 0)
})
# Three runs (direct, sweep candidate and promotion): heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("an experiment, its direct run, its sweep and its promoted run carry one cost identity", {
  ledgr_test_claim("LCL-1074", block = "LTB-1074", rule = "contract-execution-cost-model", kind = "reference",
                   faults = "drop_hold")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:2)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = ledgr_test_fresh_path("cost-identity"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- params$qty
    targets
  }
  cost <- ledgr_cost_chain(ledgr_cost_spread_bps(25), ledgr_cost_fixed_fee(1))
  hash <- ledgr:::ledgr_cost_model_hash(cost)
  plan <- ledgr:::ledgr_cost_plan_json(cost)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = cost)
  testthat::expect_s3_class(exp$cost_model, "ledgr_cost_model")
  testthat::expect_identical(c(exp$cost_model_hash, exp$cost_plan_json), c(hash, plan))
  sweep <- ledgr_sweep(exp, ledgr_grid_named(candidate = list(strategy = list(qty = 1))), seed = 123L)
  candidate <- ledgr_candidate(sweep, "candidate")
  promoted <- ledgr_promote(exp, candidate, run_id = "cost-promoted")
  on.exit(close(promoted), add = TRUE)
  direct <- ledgr_run(exp, params = candidate$params, seed = candidate$execution_seed, run_id = "cost-direct")
  on.exit(close(direct), add = TRUE)
  testthat::expect_equal(ledgr_results(promoted, "equity")$equity, ledgr_results(direct, "equity")$equity)
  testthat::expect_identical(c(attr(sweep, "cost_model_hash"), attr(sweep, "cost_plan_json")), c(hash, plan))
  for (bt in list(direct = direct, promoted = promoted)) {
    testthat::expect_identical(c(bt$config$cost_model$cost_model_hash, bt$config$cost_model$cost_plan_json), c(hash, plan))
  }
  prov <- ledgr:::ledgr_sweep_provenance(snapshot_hash = "snapshot", strategy_hash = "strategy", feature_set_hash = "features",
    cost_model_hash = hash, cost_plan_json = plan, master_seed = 1L)
  testthat::expect_identical(c(prov$cost_model_hash, prov$cost_plan_json), c(hash, plan))
})
