# Strategy outputs and helper values: what a strategy may return, the target
# validator, intent reasons, the selection, weight and target helpers, and the
# sizing evidence the target helpers attach and a run stores.
# contracts.md#contract-strategy-outputs
#
# Independent references: hand arithmetic beside each sizing expectation; the
# pin's recorded refusals (fixtures/strategy-outputs/refusals.csv and
# boundary-cases.csv, fixtures/strategy-surface/refusals.csv) and the pin's
# sizing-notice run (fixtures/strategy-outputs/sizing-*.csv; PROVENANCE.md
# there).

# Two instruments at constant prices on four daily bars: AAA 10, 11, 12, 13
# and BBB 20, 21, 22, 23 (open = close), so a day-1 target fills at day 2's
# open.
two_bar_snapshot <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12, 13), BBB = c(20, 21, 22, 23))),
                                db_path = tempfile(fileext = ".duckdb"))
}

# A hand-built context (the helpers read only its public columns): equity
# 1000 and cash 400; AAA 10 held at 10, BBB 5 held at 20, OLD 4 held but no
# longer a member (not buyable), MISS 2 held, a member without a current close
# but valued at 30.
book_context <- function() {
  list(universe = c("AAA", "BBB", "OLD", "MISS"), cash = 400, equity = 1000,
       close = c(AAA = 10, BBB = 20, OLD = 5, MISS = NA), position = c(AAA = 10, BBB = 5, OLD = 4, MISS = 2),
       held = c(AAA = TRUE, BBB = TRUE, OLD = TRUE, MISS = TRUE),
       member = c(AAA = TRUE, BBB = TRUE, OLD = FALSE, MISS = TRUE),
       buyable = c(AAA = TRUE, BBB = TRUE, OLD = FALSE, MISS = TRUE),
       holding_value = c(AAA = 100, BBB = 100, OLD = 20, MISS = 30))
}

test_that("a named vector, a ledgr_target, a list of targets and a strategy result run to the same fills", {
  snapshot <- two_bar_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  forms <- list(
    vector = function(ctx, params) c(AAA = 1, BBB = 2),
    target = function(ctx, params) ledgr::ledgr_target(c(BBB = 2, AAA = 1), universe = ctx$universe),
    list = function(ctx, params) list(targets = c(BBB = 2, AAA = 1)),
    result = function(ctx, params) ledgr::ledgr_strategy_result(c(AAA = 1, BBB = 2)))
  for (form in names(forms)) {
    exp <- ledgr::ledgr_experiment(snapshot, forms[[form]], opening = ledgr::ledgr_opening(cash = 1000),
                                   cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = paste0("form-", form))
    fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
    close(bt)
    fills <- fills[order(fills$instrument_id), ]
    # Day 1's targets fill once, at day 2's opens.
    expect_identical(fills$instrument_id, c("AAA", "BBB"), label = form)
    expect_identical(format(fills$ts_utc, "%Y-%m-%d", tz = "UTC"), c("2020-01-02", "2020-01-02"), label = form)
    expect_equal(fills$qty, c(1, 2), tolerance = 0, label = form)
    expect_equal(fills$price, c(11, 21), tolerance = 0, label = form)
  }
})

test_that("a ledgr_target unwraps to a bare vector in axis order", {
  got <- ledgr:::ledgr_validate_strategy_targets(ledgr::ledgr_target(c(B = 2, A = 1), universe = c("A", "B")),
                                                 c("A", "B"))
  expect_identical(got, c(A = 1, B = 2))
  expect_identical(ledgr:::ledgr_validate_strategy_targets(c(B = 2, A = 1), c("A", "B")), c(A = 1, B = 2))
})

test_that("incomplete, non-finite, unnamed, non-numeric and intermediate targets refuse as recorded", {
  ab <- c("A", "B")
  validate <- function(targets, universe = ab) ledgr:::ledgr_validate_strategy_targets(targets, universe)
  expect_identical(refusal_of(validate(c(A = 0, C = 1))), refusal_record("strategy-outputs", "targets_missing_and_extra"))
  expect_identical(refusal_of(validate(c(A = 0, B = Inf))), refusal_record("strategy-outputs", "targets_infinite"))
  expect_identical(refusal_of(validate(ledgr::ledgr_selection(c(A = TRUE, B = FALSE), universe = ab))),
                   refusal_record("strategy-outputs", "targets_selection_returned"))

  # The pin's R3 cases on the axis CCC, AAA, BBB: first class and message.
  frozen <- fixture_table("strategy-outputs", "boundary-cases.csv", na = c("value", "class", "message"))
  frozen <- frozen[frozen$group == "R3", ]
  axis <- c("CCC", "AAA", "BBB")
  cases <- list(
    plain_unnamed = c(1, 2, 3),
    duplicate_names = c(CCC = 1, AAA = 2, AAA = 3),
    plain_nan = c(CCC = 1, AAA = NaN, BBB = 3),
    helper_missing_instrument = c(CCC = 1, AAA = 2),
    extra_instrument = c(CCC = 1, AAA = 2, BBB = 3, ZZZ = 4),
    character_targets = c(CCC = "1", AAA = "2", BBB = "3"),
    list_targets = list(CCC = 1, AAA = 2, BBB = 3),
    signal_intermediate = ledgr::ledgr_signal(c(CCC = 1, AAA = 2, BBB = 3)))
  for (case in names(cases)) {
    e <- tryCatch(validate(cases[[case]], axis), error = identity)
    expect_identical(class(e)[[1L]], frozen$class[frozen$case == case], label = case)
    expect_identical(conditionMessage(e), frozen$message[frozen$case == case], label = case)
  }
  weights <- tryCatch(validate(ledgr::ledgr_weights(c(A = 0.5, B = 0.5))), error = identity)
  expect_s3_class(weights, "ledgr_invalid_strategy_result")
  expect_match(conditionMessage(weights), "must not return `ledgr_weights` directly", fixed = TRUE)
})

test_that("a run whose strategy returns an incomplete target fails instead of treating the gap as zero", {
  snapshot <- two_bar_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1), opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_run(exp, run_id = "incomplete"), "missing instruments: BBB", fixed = TRUE,
               class = "ledgr_invalid_strategy_result")
  runs <- ledgr::ledgr_run_list(snapshot)
  expect_identical(runs$status[runs$run_id == "incomplete"], "FAILED")
})

test_that("an intent reason is one portfolio row per invoked pulse and changes no economics or identity", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(100, 101, 102))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # Buys 2 on the first pulse and holds; when an option asks for reasons, the
  # first pulse says "buy_two", the second none and the third "hold". The
  # option leaves the strategy, its params and so the config identical.
  strategy <- function(ctx, params) {
    day <- substr(ctx$ts_utc, 1L, 10L)
    reason <- if (is.null(findRestart("ledgr.test_reasons")) || day == "2020-01-02") NULL else
      if (day == "2020-01-01") "buy_two" else "hold"
    ledgr::ledgr_strategy_result(c(AAA = 2), intent_reason = reason)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  with <- withRestarts(ledgr::ledgr_run(exp, run_id = "with-reasons"), ledgr.test_reasons = identity)
  on.exit(close(with), add = TRUE)
  without <- ledgr::ledgr_run(exp, run_id = "without-reasons")
  on.exit(close(without), add = TRUE)

  diagnostics <- as.data.frame(ledgr::ledgr_results(with, "diagnostics"))
  intents <- diagnostics[diagnostics$reason_code == "strategy_intent", ]
  expect_identical(format(intents$ts_utc, "%Y-%m-%d", tz = "UTC"), c("2020-01-01", "2020-01-03"))
  expect_identical(intents$instrument_id, c("", ""))
  expect_identical(intents$stage, c("decision", "decision"))
  expect_identical(intents$outcome, c("recorded", "recorded"))
  expect_identical(intents$reasons, c("buy_two", "hold"))
  expect_identical(intents$detail, list(list(), list()))
  explained <- as.data.frame(ledgr::ledgr_run_explain(with, "AAA"))
  expect_identical(explained$intent_reason, c("buy_two", NA, "hold"))

  plain <- as.data.frame(ledgr::ledgr_results(without, "diagnostics"))
  expect_false("strategy_intent" %in% plain$reason_code)
  strip <- function(x) {
    x <- as.data.frame(x)
    x[setdiff(names(x), c("run_id", "event_id"))]
  }
  expect_identical(strip(ledgr::ledgr_results(with, "fills")), strip(ledgr::ledgr_results(without, "fills")))
  expect_identical(strip(ledgr::ledgr_results(with, "equity")), strip(ledgr::ledgr_results(without, "equity")))
  expect_identical(ledgr::ledgr_run_info(snapshot, "with-reasons")$config_hash,
                   ledgr::ledgr_run_info(snapshot, "without-reasons")$config_hash)
  close(with)
  close(without)
  reopened <- ledgr::ledgr_run_open(snapshot, "with-reasons")
  on.exit(close(reopened), add = TRUE)
  again <- as.data.frame(ledgr::ledgr_results(reopened, "diagnostics"))
  expect_identical(again[again$reason_code == "strategy_intent", ], intents)
  expect_identical(as.data.frame(ledgr::ledgr_run_explain(reopened, "AAA")), explained)
})

test_that("adjust can explicitly exit a held leaver while unmentioned holdings stay held", {
  ctx <- book_context()
  expect_identical(c(ledgr::ledgr_target_adjust(ctx, exit = c(FALSE, FALSE, TRUE, FALSE))),
    c(AAA = 10, BBB = 5, OLD = 0, MISS = 2))
})

test_that("the return convenience refuses an undeclared lookback instead of registering it", {
  snapshot <- two_bar_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-03T00:00:00Z")
  expect_error(ledgr::ledgr_signal_return(ctx, 2), class = "ledgr_unknown_context_field")
  expect_error(ctx$return_2, class = "ledgr_unknown_context_field")
})

test_that("sizing coverage pools unequal decisions and promotion discloses native final exposure", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 3))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    day <- as.integer(substr(ctx$ts_utc, 9L, 10L))
    ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = c(0.25, 0.4, 0.75)[[day]]), capital_base = "total_equity")
  }, opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
  promoted <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, "one"), run_id = "sizing-promoted")
  on.exit(close(promoted), add = TRUE)
  for (run in list(bt, promoted)) {
    sizing <- ledgr:::ledgr_run_sizing_summary(run)
    # Decision values 25, 40, 75 round to 20, 40, 70; last decision cannot fill.
    expect_equal(sizing$pooled_coverage, 130 / 140, tolerance = 1e-15) # division rounding
    expect_identical(sizing$minimum_decision_coverage, 0.8)
    expect_equal(sizing$last_decision_coverage, 70 / 75, tolerance = 1e-15)
    expect_identical(sizing$currency, "USD")
    expect_match(sizing$decision_clock, "decision mark", fixed = TRUE)
    expect_identical(sizing$final_actual_invested_exposure, 0.4)
    expect_identical(sizing$actual_exposure_clock, "final valued pulse")
    equity <- ledgr::ledgr_results(run, "equity")
    expect_identical(tail(equity$positions_value, 1), 40)
    output <- capture.output(summary(run))
    expect_true(any(grepl("Final Invested Exposure +40[.]00%$", output)))
    printed <- capture.output(summary(run, what = "sizing"))
    expect_true(any(grepl("Decision-exposure diagnostics", printed, fixed = TRUE)))
    expect_true(any(grepl("Coverage \\(pooled\\): +92[.]86%$", printed)))
    expect_true(any(grepl("Final actual invested exposure: +40[.]00%", printed)))
  }
  raw_exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), opening = exp$opening,
    cost_model = ledgr::ledgr_cost_zero())
  raw <- ledgr::ledgr_run(raw_exp)
  on.exit(close(raw), add = TRUE)
  sizing <- ledgr:::ledgr_run_sizing_summary(raw)
  for (name in c("pooled_coverage", "minimum_decision_coverage", "last_decision_coverage")) {
    expect_identical(sizing[[name]], NA_real_, label = name)
  }
  expect_identical(sizing$unavailable_decisions, 3L)
  empty_exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ledgr::ledgr_target_adjust(ctx),
    opening = exp$opening, cost_model = ledgr::ledgr_cost_zero())
  empty <- ledgr::ledgr_run(empty_exp)
  on.exit(close(empty), add = TRUE)
  expect_identical(ledgr:::ledgr_run_sizing_summary(empty)$no_instruction_decisions, 3L)
})

test_that("a malformed intent reason refuses as recorded and commits no ledger or intent row", {
  check <- ledgr:::ledgr_validate_strategy_intent_reason
  expect_identical(refusal_of(check(character(2L))), refusal_record("strategy-outputs", "intent_two_values"))
  expect_identical(refusal_of(check(NA_character_)), refusal_record("strategy-outputs", "intent_missing"))
  expect_identical(refusal_of(check("")), refusal_record("strategy-outputs", "intent_empty"))
  expect_identical(refusal_of(check(1)), refusal_record("strategy-outputs", "intent_numeric"))
  expect_null(check(NULL))
  expect_identical(check("rebalance_due"), "rebalance_due")

  snapshot <- two_bar_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ledgr::ledgr_strategy_result(c(AAA = 1, BBB = 0), intent_reason = "")
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_run(exp, run_id = "bad-reason"), class = "ledgr_invalid_strategy_result")
  con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = 'bad-reason'")$n, 0)
  diagnostics <- as.data.frame(ledgr:::ledgr_diagnostic_decode(con, "bad-reason"))
  expect_false("strategy_intent" %in% diagnostics$reason_code)
  expect_identical(diagnostics$outcome, "error")
  expect_identical(diagnostics$detail[[1L]]$condition_class,
                   c("ledgr_invalid_strategy_result", "rlang_error", "error", "condition"))
  expect_identical(diagnostics$detail[[1L]]$message, conditionMessage(tryCatch(check(""), error = identity)))
  zero <- ledgr:::ledgr_diagnostic_require_coverage(con, "bad-reason", reconciliation = TRUE)
  expect_identical(nrow(zero), 0L)
  expect_identical(zero$diagnostic_seq, integer())
  expect_identical(zero$actual_gross_exposure, numeric())
  expect_identical(zero$ts_utc, .POSIXct(numeric(), tz = "UTC"))
})

test_that("a rerun after an interrupted attempt records every invoked reason once", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12, 13))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    day <- substr(ctx$ts_utc, 1L, 10L)
    if (!is.null(findRestart("ledgr.test_interrupt")) && day == "2020-01-02") rlang::interrupt()
    ledgr::ledgr_strategy_result(c(AAA = 1), intent_reason = paste0("pulse_", day))
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  interrupted <- withRestarts(
    tryCatch(ledgr::ledgr_run(exp, run_id = "interrupted"), interrupt = function(e) "interrupted"), ledgr.test_interrupt = identity)
  expect_identical(interrupted, "interrupted")
  bt <- ledgr::ledgr_run(exp, run_id = "interrupted")
  on.exit(close(bt), add = TRUE)
  diagnostics <- as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))
  intents <- diagnostics[diagnostics$reason_code == "strategy_intent", ]
  expect_identical(intents$reasons, paste0("pulse_2020-01-0", 1:4))
})

test_that("selection ranks plain scores by count or fraction within a pool, ties in radix order, and weights equally", {
  score <- c(z = 2, A = 2, b = NA, q = 1)
  expect_identical(ledgr::ledgr_select_top(score, n = 2), c("A", "z"))
  expect_identical(ledgr::ledgr_select_lowest(score, n = 2), c("q", "A"))
  expect_identical(ledgr::ledgr_select_top(score, n = 0), character())
  # A quarter of the three usable scores rounds to one ID.
  expect_identical(ledgr::ledgr_select_top(score, fraction = 0.25), "A")
  # A logical pool by name: NA is an unknown decision and excluded.
  expect_identical(ledgr::ledgr_select_top(score, n = 4, within = c(q = TRUE, z = NA, A = TRUE, b = FALSE)), c("A", "q"))
  expect_identical(ledgr::ledgr_select_lowest(score, n = 2, within = c("z", "q")), c("q", "z"))
  # Ties break by C-locale (radix) order: upper case before lower case, which
  # a natural-language collation would interleave (a3, A4, b2, B1).
  expect_identical(ledgr::ledgr_select_top(c(b2 = 1, B1 = 1, a3 = 1, A4 = 1), n = 2), c("A4", "B1"))
  # A short or all-missing pool is valid.
  expect_identical(ledgr::ledgr_select_top(c(BBB = 0.3, AAA = 0.3, CCC = NA, DDD = 0.1), n = 4), c("AAA", "BBB", "DDD"))
  expect_identical(ledgr::ledgr_select_top(c(AAA = NA_real_, BBB = NA_real_), n = 1), character())
  expect_false(inherits(ledgr::ledgr_select_top(score, n = 1), "ledgr_selection"))

  expect_identical(ledgr::ledgr_weight_equal(c("A", "q")), c(A = 0.5, q = 0.5))
  expect_identical(ledgr::ledgr_weight_equal(c("A", "q"), each = 0.2), c(A = 0.2, q = 0.2))
  expect_identical(ledgr::ledgr_weight_equal(character()), stats::setNames(numeric(), character()))
  expect_false(inherits(ledgr::ledgr_weight_equal("A"), "ledgr_weights"))

  expect_error(ledgr::ledgr_select_top(score, n = 1, fraction = 0.5))
  expect_error(ledgr::ledgr_select_top(score, n = -1))
  expect_error(ledgr::ledgr_select_top(score, fraction = 0))
  expect_error(ledgr::ledgr_select_top(score, n = 1, within = c(TRUE, FALSE)))
  expect_error(ledgr::ledgr_select_top(score, n = 1, within = c(nope = TRUE)))
  expect_error(ledgr::ledgr_weight_equal(c("A", "A")))
  # Two IDs at 0.6 each would lever the book.
  expect_error(ledgr::ledgr_weight_equal(c("A", "q"), each = 0.6))
})

test_that("rebalance replaces the decided allocation with explicit leaver policy and unpriced members held", {
  ctx <- book_context()
  # keep OLD (worth 20) is reserved first: 1000 - 20 = 980, of which 80
  # percent is invested; AAA 0.5 * 784 / 10 = 39.2 -> 39, BBB 392 / 20 = 19.6
  # -> 19. MISS is an unweighted member, so it is sold.
  targets <- ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.5), keep = "OLD", index_leavers = "sell",
                                           capital_base = "remaining_equity", invest_fraction = 0.8)
  expect_s3_class(targets, "ledgr_target")
  expect_identical(c(targets), c(AAA = 39, BBB = 19, OLD = 4, MISS = 0))
  expect_identical(attr(targets, "origin")$capital_base, "remaining_equity")
  expect_identical(attr(targets, "origin")$invest_fraction, 0.8)

  # Leaver policy: a character keep beats index_leavers, which beats a
  # logical keep mask; with no weights the decided allocation is cleared.
  sell_old_keep <- ledgr::ledgr_target_rebalance(ctx, keep = "OLD", index_leavers = "sell")
  expect_identical(c(sell_old_keep), c(AAA = 0, BBB = 0, OLD = 4, MISS = 0))
  expect_identical(c(ledgr::ledgr_target_rebalance(ctx, index_leavers = "keep")), c(AAA = 0, BBB = 0, OLD = 4, MISS = 0))
  kept_all <- ledgr::ledgr_target_rebalance(ctx, keep = c(AAA = TRUE, BBB = TRUE, OLD = TRUE, MISS = TRUE),
                                            index_leavers = "sell")
  expect_identical(c(kept_all), c(AAA = 10, BBB = 5, OLD = 0, MISS = 2))

  # An undecided held leaver, a missing capital base, a weighted ineligible ID
  # and contradictory instructions refuse.
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 1)), "leaver", class = "ledgr_invalid_strategy_result")
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 1), keep = "OLD", index_leavers = "sell"),
               "capital_base", class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(OLD = 0.5), index_leavers = "keep",
                                             capital_base = "total_equity"), class = "ledgr_invalid_strategy_helper")
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 1), keep = c(AAA = TRUE, BBB = FALSE, OLD = TRUE, MISS = FALSE),
                                             index_leavers = "sell", capital_base = "total_equity"),
               class = "ledgr_invalid_strategy_result")
  # Negative, levered and unknown weights.
  for (w in list(c(AAA = -0.1), c(AAA = 0.8, BBB = 0.3), c(ZZZ = 0.1))) {
    expect_error(ledgr::ledgr_target_rebalance(ctx, weights = w, keep = "OLD", index_leavers = "sell",
                                               capital_base = "total_equity"), class = "ledgr_invalid_strategy_type")
  }
})

test_that("adjust changes only named positions, reserves held exposure once and never redistributes an unavailable weight", {
  ctx <- book_context()
  held <- ledgr::ledgr_target_adjust(ctx)
  expect_identical(c(held), c(AAA = 10, BBB = 5, OLD = 4, MISS = 2))
  expect_identical(attr(held, "origin")$capital_base, "not_required")
  # Total equity 1000: AAA 0.5 * 1000 / 10 = 50; BBB adds 40 / 20 = 2 to 5.
  expect_identical(c(ledgr::ledgr_target_adjust(ctx, weights = c(AAA = 0.5), add_value = c(BBB = 40),
                                                capital_base = "total_equity")), c(AAA = 50, BBB = 7, OLD = 4, MISS = 2))
  # Remaining equity reserves BBB 100 + 40, OLD 20 and MISS 30 once:
  # 1000 - 190 = 810 for AAA, 81 shares.
  expect_identical(c(ledgr::ledgr_target_adjust(ctx, weights = c(AAA = 1), add_value = c(BBB = 40),
                                                capital_base = "remaining_equity")), c(AAA = 81, BBB = 7, OLD = 4, MISS = 2))
  # MISS has no close to size at: its quantity is kept and it is reported.
  skipped <- ledgr::ledgr_target_adjust(ctx, weights = c(MISS = 0.2), capital_base = "total_equity")
  expect_identical(c(skipped), c(AAA = 10, BBB = 5, OLD = 4, MISS = 2))
  expect_identical(attr(skipped, "sizing_skipped"), "MISS")
  # An unheld unpriced member keeps 0; its weight is not given to AAA.
  unheld <- ctx
  unheld$position[["MISS"]] <- 0
  unheld$holding_value[["MISS"]] <- 0
  expect_identical(c(ledgr::ledgr_target_adjust(unheld, weights = c(AAA = 0.4, MISS = 0.2), capital_base = "total_equity")),
                   c(AAA = 40, BBB = 5, OLD = 4, MISS = 0))
  # A zero weight targets zero without a price: MISS is sold.
  expect_identical(c(ledgr::ledgr_target_rebalance(ctx, weights = c(MISS = 0), keep = "OLD", index_leavers = "sell",
                                                   capital_base = "total_equity")), c(AAA = 0, BBB = 0, OLD = 4, MISS = 0))
  # Contradictory adjust instructions.
  expect_error(ledgr::ledgr_target_adjust(ctx, weights = c(AAA = 0.5), exit = c(AAA = TRUE, BBB = FALSE, OLD = FALSE, MISS = FALSE),
                                          capital_base = "total_equity"), class = "ledgr_invalid_strategy_result")
  expect_error(ledgr::ledgr_target_adjust(ctx, weights = c(AAA = 0.5), add_value = c(AAA = 10), capital_base = "total_equity"),
               class = "ledgr_invalid_strategy_result")
  # A held instrument whose value is unknown cannot be reserved.
  unknown <- ctx
  unknown$holding_value[["OLD"]] <- NA_real_
  expect_error(ledgr::ledgr_target_adjust(unknown, weights = c(AAA = 0.1), capital_base = "remaining_equity"),
               class = "ledgr_target_sizing_unavailable")
})

# The optional sizing basis (Cut 45; contracts.md#contract-availability-targets).
# The books are the synthesis's (basis_book() in helper-data.R), inspected at
# their decision, 2024-02-01; each expected budget and current weight is
# computed by hand beside it.
basis_context <- function(book, at = "2024-02-01 16:00:00", envir = parent.frame()) {
  exp <- ledgr::ledgr_experiment(book$snapshot, function(ctx, params) ctx$hold(), opening = book$opening,
    features = list(ledgr::ledgr_ind_returns(1L)), cost_model = ledgr::ledgr_cost_zero(),
    schedule = ledgr::ledgr_schedule_month_start())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = ledgr::ledgr_utc(at))
  withr::defer(close(ctx), envir = envir)
  ctx
}

# The condition `expr` raises has `class` and exactly `message`.
expect_basis_refusal <- function(expr, class, message) {
  e <- tryCatch({
    force(expr)
    NULL
  }, error = identity)
  expect_s3_class(e, class)
  expect_identical(if (is.null(e)) NA_character_ else conditionMessage(e), message)
}

test_that("a sizing basis quotes its budget and current weights against the kept book on both bases", {
  rotation <- basis_book("rotation")
  withr::defer(ledgr::ledgr_snapshot_close(rotation$snapshot))
  ctx <- basis_context(rotation)
  exit_eee <- ctx$universe == "EEE"
  # Equity 10,000: AAA 22, BBB 30, CCC 12 and EEE 10 at 100, cash 2,600.
  # Remaining equity with EEE exiting reserves only the kept AAA, 2,200:
  # 0.9 * (10,000 - 2,200) = 7,020. The exit reserves nothing.
  b <- ledgr::ledgr_adjust_basis(ctx, c("BBB", "CCC", "DDD"), capital_base = "remaining_equity",
    invest_fraction = 0.9, exit = exit_eee)
  expect_s3_class(b, "ledgr_adjust_basis")
  expect_identical(names(b), c("instruments", "capital_base", "invest_fraction", "budget", "current_weights"))
  expect_identical(b$instruments, c("BBB", "CCC", "DDD"))
  expect_identical(b$capital_base, "remaining_equity")
  expect_identical(b$invest_fraction, 0.9)
  expect_identical(b$budget, 7020)
  # Actual marked values over the budget; unheld DDD reads 0; no cash entry.
  expect_identical(b$current_weights, c(BBB = 3000, CCC = 1200, DDD = 0) / 7020)
  expect_output(print(b), "Budget:          7020", fixed = TRUE)
  # Keeping EEE reserves it too: 0.9 * (10,000 - 3,200) = 6,120.
  kept <- ledgr::ledgr_adjust_basis(ctx, c("BBB", "CCC", "DDD"), capital_base = "remaining_equity",
    invest_fraction = 0.9)
  expect_identical(kept$budget, 0.9 * 6800)
  # Total equity reserves nothing from its base; the given order is kept.
  total <- ledgr::ledgr_adjust_basis(ctx, c("DDD", "BBB"), capital_base = "total_equity",
    invest_fraction = 0.9, exit = exit_eee)
  expect_identical(total$budget, 9000)
  expect_identical(total$current_weights, c(DDD = 0, BBB = 3000) / 9000)

  # A native history matrix supplies its admitted IDs from its metadata.
  # core: CORE (20,000) is kept, 0.9 * 80,000 = 72,000; drop: DROP (5,000)
  # fails history admission and is kept as well, 0.9 * 75,000 = 67,500.
  # Consumed with AAA 0.75 and BBB 0.25 at closes of 100: core 0.75 * 72,000
  # / 100 = 540 and 180; drop 0.75 * 67,500 / 100 = 506.25 -> 506 and
  # 168.75 -> 168. On total equity both size on 90,000: 675 and 225. CORE
  # and DROP keep their quantities throughout.
  for (case in list(list(geometry = "core", asked = c("AAA", "BBB"), kept_value = 20000,
                         remaining = c(AAA = 540, BBB = 180, CORE = 200),
                         total = c(AAA = 675, BBB = 225, CORE = 200)),
                    list(geometry = "drop", asked = c("AAA", "BBB", "DROP"), kept_value = 25000,
                         remaining = c(AAA = 506, BBB = 168, CORE = 200, DROP = 50),
                         total = c(AAA = 675, BBB = 225, CORE = 200, DROP = 50)))) local({
    book <- basis_book(case$geometry)
    withr::defer(ledgr::ledgr_snapshot_close(book$snapshot))
    turn <- basis_context(book)
    returns <- ledgr::ledgr_history_matrix(turn, feature = "return_1", instruments = case$asked,
      lookback = 12L, min_instruments = 2L)
    basis <- ledgr::ledgr_adjust_basis(turn, returns, capital_base = "remaining_equity", invest_fraction = 0.9)
    expect_identical(basis$instruments, c("AAA", "BBB"))
    expect_identical(basis$budget, 0.9 * (100000 - case$kept_value))
    expect_identical(basis$current_weights, c(AAA = 60000, BBB = 12000) / (0.9 * (100000 - case$kept_value)))
    w <- ledgr::ledgr_align_weights(c(AAA = 0.75, BBB = 0.25), returns)
    target <- ledgr::ledgr_target_adjust(turn, weights = w, basis = basis)
    expect_identical(c(target), case$remaining)
    evidence <- attr(target, "sizing_evidence")
    expect_identical(evidence$instrument_id, c("AAA", "BBB"))
    expect_identical(evidence$reason_code, c("sizing_rounded", "sizing_rounded"))
    expect_identical(evidence$position_before, c(600, 120))
    expect_identical(evidence$requested_quantity, c(0.75, 0.25) * 0.9 * (100000 - case$kept_value) / 100)
    expect_identical(ledgr::ledgr_target_adjust(turn, weights = rev(w), basis = basis), target)
    expect_identical(target, ledgr::ledgr_target_adjust(turn, weights = w, capital_base = "remaining_equity",
      invest_fraction = 0.9))
    total <- ledgr::ledgr_adjust_basis(turn, returns, capital_base = "total_equity", invest_fraction = 0.9)
    expect_identical(total$budget, 90000)
    expect_identical(total$current_weights, c(AAA = 60000, BBB = 12000) / 90000)
    total_target <- ledgr::ledgr_target_adjust(turn, weights = w, basis = total)
    expect_identical(c(total_target), case$total)
    expect_identical(total_target, ledgr::ledgr_target_adjust(turn, weights = w, capital_base = "total_equity",
      invest_fraction = 0.9))
  })
})

test_that("a zero basis budget reads no current weights, a stale mark values a held resize and preparation writes no note", {
  rotation <- basis_book("rotation")
  withr::defer(ledgr::ledgr_snapshot_close(rotation$snapshot))
  ctx <- basis_context(rotation)
  notes <- unclass(ctx)[[".notes"]]
  expect_true(is.environment(notes))
  before <- as.list(notes, sorted = TRUE)
  # A valid zero fraction with held resize exposure (BBB 30).
  zero_fraction <- ledgr::ledgr_adjust_basis(ctx, "BBB", capital_base = "total_equity", invest_fraction = 0)
  expect_identical(zero_fraction$budget, 0)
  expect_null(zero_fraction$current_weights)
  expect_true("current_weights" %in% names(zero_fraction))
  expect_output(print(zero_fraction), "NULL (zero budget)", fixed = TRUE)
  # A valid zero remaining base: cash 0 and AAA 10 at 100, all of it kept.
  flat <- ledgr::ledgr_pulse_snapshot(rotation$snapshot, universe = c("AAA", "BBB", "CCC", "DDD", "EEE"),
    ts_utc = ledgr::ledgr_utc("2024-02-01 16:00:00"), cash = 0, positions = c(AAA = 10))
  withr::defer(close(flat))
  zero_base <- ledgr::ledgr_adjust_basis(flat, "BBB", capital_base = "remaining_equity")
  expect_identical(zero_base$budget, 0)
  expect_null(zero_base$current_weights)

  # BBB has no print on the decision session; the stale-mark policy values
  # its 5 shares at the last close, 22, without a sizing close. Equity
  # 1,000 + 110 = 1,110.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13), BBB = c(20, 21, 22, NA)))
  withr::defer(ledgr::ledgr_snapshot_close(snapshot))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr::ledgr_universe_members("u"), history_policy = ledgr::ledgr_history_policy(price_carry = NULL),
    valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 5), cost_basis = c(BBB = 20)),
    cost_model = ledgr::ledgr_cost_zero())
  stale <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-07T21:00:00Z")
  withr::defer(close(stale))
  expect_true(is.na(stale$close[["BBB"]]))
  stale_notes <- unclass(stale)[[".notes"]]
  stale_before <- as.list(stale_notes, sorted = TRUE)
  quote <- ledgr::ledgr_adjust_basis(stale, c("AAA", "BBB"), capital_base = "total_equity")
  expect_identical(quote$budget, 1110)
  expect_identical(quote$current_weights, c(AAA = 0, BBB = 110) / 1110)
  expect_identical(ledgr::ledgr_adjust_basis(stale, "AAA", capital_base = "remaining_equity")$budget, 1000)
  # Preparation and its refusals write no sizing note.
  expect_identical(as.list(notes, sorted = TRUE), before)
  expect_identical(as.list(stale_notes, sorted = TRUE), stale_before)
})

test_that("a focused boundary fixture reserves a kept short by absolute value and refuses unquotable resizes", {
  # Boundary fixture: a live book cannot hold a short (opening shorts and new
  # short exposure refuse) and a live decision does not reach an unmarked
  # holding through these books, so the hand-built context of the context
  # topic is used: AAA 10 at 10, short SHT -4 at 5, cash 920, equity 1,000.
  ts <- "2020-01-02T00:00:00Z"
  fixture <- function(ids, close, positions) {
    ledgr:::ledgr_pulse_context(run_id = "basis", ts_utc = ts, universe = ids,
      bars = data.frame(instrument_id = ids, ts_utc = ts, close = close, stringsAsFactors = FALSE),
      positions = positions, cash = 920, equity = 1000)
  }
  short <- fixture(c("AAA", "BBB", "SHT"), c(10, 20, 5), c(AAA = 10, BBB = 0, SHT = -4))
  # Remaining equity reserves |100| + |-20|: 1,000 - 120 = 880.
  expect_identical(ledgr::ledgr_adjust_basis(short, "BBB", capital_base = "remaining_equity")$budget, 880)
  expect_basis_refusal(ledgr::ledgr_adjust_basis(short, c("BBB", "SHT"), capital_base = "total_equity"),
    "ledgr_invalid_strategy_helper", "Cannot resize short-held instruments: SHT.")
  # MISS is held with no mark.
  unmarked <- fixture(c("AAA", "BBB", "MISS"), c(10, 20, NA), c(AAA = 10, BBB = 0, MISS = 2))
  expect_basis_refusal(ledgr::ledgr_adjust_basis(unmarked, "BBB", capital_base = "total_equity"),
    "ledgr_target_sizing_unavailable", "Cannot preserve `MISS` without a permissible valuation mark.")
  expect_basis_refusal(ledgr::ledgr_adjust_basis(unmarked, c("BBB", "MISS"), capital_base = "total_equity"),
    "ledgr_target_sizing_unavailable", "Cannot quote held resize `MISS` without a permissible valuation mark.")
  e <- tryCatch(ledgr::ledgr_adjust_basis(unmarked, c("BBB", "MISS"), capital_base = "total_equity"), error = identity)
  expect_identical(e$instrument_id, "MISS")
})

test_that("a sizing basis refuses malformed contexts, instruments and options with its recorded messages", {
  rotation <- basis_book("rotation")
  withr::defer(ledgr::ledgr_snapshot_close(rotation$snapshot))
  ctx <- basis_context(rotation)
  native <- "`ctx` must be a native prepared ledgr_pulse_context with a pulse lookup environment."
  expect_basis_refusal(ledgr::ledgr_adjust_basis(book_context(), "AAA", capital_base = "total_equity"),
    "ledgr_invalid_strategy_helper", native)
  plain <- matrix(0, 2, 2, dimnames = list(NULL, c("BBB", "CCC")))
  framed <- ledgr::ledgr_history_frame(ctx, feature = "return_1", lookback = 3L)
  for (x in list(plain, framed, factor("BBB"), 1)) {
    expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, x, capital_base = "total_equity"),
      "ledgr_invalid_history_result", "`instruments` must be character instrument IDs or an intact ledgr_history_matrix.")
  }
  relabeled <- ledgr::ledgr_history_matrix(ctx, feature = "return_1", lookback = 3L)
  colnames(relabeled) <- rev(colnames(relabeled))
  expect_s3_class(relabeled, "ledgr_history_matrix")
  expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, relabeled, capital_base = "total_equity"),
    "ledgr_invalid_history_result", "`x` no longer matches its recorded history axis and instruments.")
  malformed <- "`instruments` must contain at least one unique, non-missing, nonempty instrument ID."
  for (x in list(character(), c("BBB", NA), c("BBB", ""), c("BBB", "BBB"))) {
    expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, x, capital_base = "total_equity"),
      "ledgr_invalid_strategy_helper", malformed)
  }
  expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, c("BBB", "ZZZ"), capital_base = "total_equity"),
    "ledgr_invalid_strategy_type", "`instruments` names instruments outside the decision axis: ZZZ.")
  expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, c("BBB", "EEE"), capital_base = "remaining_equity",
    exit = ctx$universe == "EEE"), "ledgr_invalid_strategy_result", "Instruments cannot be both sized and exited: EEE.")
  base_message <- "`capital_base` must be \"total_equity\" or \"remaining_equity\" for ledgr_adjust_basis()."
  expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, "BBB"), "ledgr_invalid_strategy_helper", base_message)
  expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, "BBB", capital_base = NULL), "ledgr_invalid_strategy_helper",
    base_message)
  expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, "BBB", capital_base = "cash"), "ledgr_invalid_strategy_helper",
    base_message)
  expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, "BBB", capital_base = "total_equity", invest_fraction = 2),
    "ledgr_invalid_strategy_helper", "`invest_fraction` must be a finite numeric scalar between 0 and 1.")
  expect_basis_refusal(ledgr::ledgr_adjust_basis(ctx, "BBB", capital_base = "total_equity", exit = TRUE),
    "ledgr_invalid_strategy_type", "Unnamed `exit` must cover the decision axis.")

  # A held nonmember is on the axis but not buyable, also at an intended zero.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13), OUT = c(5, 5, 5, 5)), membership = list("AAA"))
  withr::defer(ledgr::ledgr_snapshot_close(snapshot))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr::ledgr_universe_members("u"),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(OUT = 2), cost_basis = c(OUT = 5)),
    cost_model = ledgr::ledgr_cost_zero())
  member_ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-07T21:00:00Z")
  withr::defer(close(member_ctx))
  expect_false(member_ctx$buyable[["OUT"]])
  expect_basis_refusal(ledgr::ledgr_adjust_basis(member_ctx, c("AAA", "OUT"), capital_base = "total_equity"),
    "ledgr_invalid_strategy_helper", "Sizing requests name instruments that are not buyable: OUT.")
  # Left unmentioned, the held nonmember is kept and reserved: cash 1,000 and
  # OUT 2 at 5, equity 1,010; remaining 1,000, total 1,010. AAA 0.5 of the
  # remaining 1,000 at a close of 13: floor(500 / 13) = 38; OUT stays 2.
  kept <- ledgr::ledgr_adjust_basis(member_ctx, "AAA", capital_base = "remaining_equity")
  expect_identical(kept$budget, 1000)
  expect_identical(kept$current_weights, c(AAA = 0))
  expect_identical(ledgr::ledgr_adjust_basis(member_ctx, "AAA", capital_base = "total_equity")$budget, 1010)
  kept_target <- ledgr::ledgr_target_adjust(member_ctx, weights = c(AAA = 0.5), basis = kept)
  expect_identical(c(kept_target), c(AAA = 38, OUT = 2))
  expect_identical(attr(kept_target, "sizing")$preserved_value, 10)
  expect_identical(kept_target, ledgr::ledgr_target_adjust(member_ctx, weights = c(AAA = 0.5),
    capital_base = "remaining_equity"))
})

test_that("a basis sizes once like the direct call on the same inputs and binds its exits and base", {
  rotation <- basis_book("rotation")
  withr::defer(ledgr::ledgr_snapshot_close(rotation$snapshot))
  ctx <- basis_context(rotation)
  exit_eee <- ctx$universe == "EEE"
  b <- ledgr::ledgr_adjust_basis(ctx, c("BBB", "CCC", "DDD"), capital_base = "remaining_equity",
    invest_fraction = 0.9, exit = exit_eee)
  # The capped rotation: equal thirds of 7,020, the entrant DDD capped at
  # 2,000. BBB and CCC 2,340 / 100 -> 23; DDD 2,000 / 100 = 20; AAA kept at
  # 22; EEE exits.
  w <- ledgr::ledgr_weight_equal(c("BBB", "CCC", "DDD"))
  w[["DDD"]] <- min(w[["DDD"]], 2000 / b$budget)
  target <- ledgr::ledgr_target_adjust(ctx, weights = w, basis = b)
  expect_identical(c(target), c(AAA = 22, BBB = 23, CCC = 23, DDD = 20, EEE = 0))
  evidence <- attr(target, "sizing_evidence")
  expect_identical(evidence$instrument_id, c("BBB", "CCC", "DDD", "EEE"))
  expect_identical(evidence$reason_code, c("sizing_rounded", "sizing_rounded", "sizing_rounded", "sizing_liquidation"))
  expect_identical(evidence$position_before, c(30, 12, 0, 10))
  expect_identical(attr(target, "origin")$capital_base_origin, "supplied")
  expect_identical(attr(target, "sizing")$capital_base_value, 7800)
  # The direct call with the same exits, base and fraction is identical, in
  # values and every attribute; so is the basis call with the weights reordered.
  direct <- ledgr::ledgr_target_adjust(ctx, weights = w, exit = exit_eee, capital_base = "remaining_equity",
    invest_fraction = 0.9)
  expect_identical(target, direct)
  expect_identical(ledgr::ledgr_target_adjust(ctx, weights = rev(w), basis = b), target)
  # Restating the exit set after quoting 7,020 sizes the entrant on 6,120:
  # floor(2,000 / 7,020 * 6,120 / 100) = 17. The basis binds the exits.
  restated <- ledgr::ledgr_target_adjust(ctx, weights = w, capital_base = "remaining_equity", invest_fraction = 0.9)
  expect_identical(restated[["DDD"]], 17)
  # Readable elements are observations: changing them changes nothing sized.
  edited <- b
  edited$budget <- 1e9
  edited$current_weights <- NULL
  edited$instruments <- "ZZZ"
  edited$capital_base <- "total_equity"
  edited$invest_fraction <- 1
  expect_identical(ledgr::ledgr_target_adjust(ctx, weights = w, basis = edited), target)

  # Zero budget: a valid zero fraction with held resize exposure and EEE bound
  # to exit. Positive weights refuse whole, before any target or note; an
  # exact all-zero submission closes BBB and CCC and exits EEE like the direct
  # call.
  notes <- unclass(ctx)[[".notes"]]
  before <- as.list(notes, sorted = TRUE)
  zero <- ledgr::ledgr_adjust_basis(ctx, c("BBB", "CCC"), capital_base = "total_equity", invest_fraction = 0,
    exit = exit_eee)
  positive <- "Positive `weights` cannot consume a zero-budget basis."
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = c(BBB = 0.5, CCC = 0.5), basis = zero),
    "ledgr_invalid_adjust_basis", positive)
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = c(BBB = 0.5, CCC = 0), basis = zero),
    "ledgr_invalid_adjust_basis", positive)
  expect_identical(as.list(notes, sorted = TRUE), before)
  zeros <- ledgr::ledgr_target_adjust(ctx, weights = c(CCC = 0, BBB = 0), basis = zero)
  expect_identical(c(zeros), c(AAA = 22, BBB = 0, CCC = 0, DDD = 0, EEE = 0))
  expect_identical(attr(zeros, "origin")$capital_base_origin, "not_required")
  expect_identical(zeros, ledgr::ledgr_target_adjust(ctx, weights = c(CCC = 0, BBB = 0), exit = exit_eee,
    capital_base = "total_equity", invest_fraction = 0))
})

test_that("a basis refuses foreign contexts, other weight sets and competing arguments, and keeps sizing refusals", {
  rotation <- basis_book("rotation")
  withr::defer(ledgr::ledgr_snapshot_close(rotation$snapshot))
  ctx <- basis_context(rotation)
  b <- ledgr::ledgr_adjust_basis(ctx, c("BBB", "CCC"), capital_base = "remaining_equity", invest_fraction = 0.9)
  w <- c(BBB = 0.5, CCC = 0.25)
  notes <- unclass(ctx)[[".notes"]]
  before <- as.list(notes, sorted = TRUE)
  basis_class <- "ledgr_invalid_adjust_basis"
  for (x in list(list(budget = 1), unclass(b), "basis")) {
    expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = w, basis = x), basis_class,
      "`basis` must be a ledgr_adjust_basis object.")
  }
  # A second inspection context at the same time has its own pulse lookup.
  same_time <- basis_context(rotation)
  expect_basis_refusal(ledgr::ledgr_target_adjust(same_time, weights = w, basis = b), basis_class,
    "`basis` was prepared from a different pulse context.")
  set_message <- "`weights` must name exactly the basis instruments."
  for (x in list(c(BBB = 0.5), c(w, DDD = 0), c(BBB = 0.5, DDD = 0.25), NULL)) {
    expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = x, basis = b), basis_class, set_message)
  }
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = w, add_value = NULL, basis = b), basis_class,
    "With `basis`, do not supply `add_value`.")
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = w, exit = NULL, basis = b), basis_class,
    "With `basis`, do not supply `exit`.")
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = w, invest_fraction = 0.9, basis = b), basis_class,
    "With `basis`, do not supply `invest_fraction`.")
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = w, capital_base = "remaining_equity", basis = b),
    basis_class, "With `basis`, do not supply `capital_base`.")
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = w, basis = b, capital_base = NULL,
    invest_fraction = 1), basis_class, "With `basis`, do not supply `invest_fraction`, `capital_base`.")
  # Malformed weights keep their own classes and messages.
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = c(BBB = -0.1, CCC = 0), basis = b),
    "ledgr_invalid_strategy_type", "`weights` must contain finite non-negative values with unique instrument names.")
  expect_basis_refusal(ledgr::ledgr_target_adjust(ctx, weights = c(BBB = 0.7, CCC = 0.7), basis = b),
    "ledgr_invalid_strategy_type", "`weights` must sum to at most one.")
  expect_identical(as.list(notes, sorted = TRUE), before)
  # A NULL basis is the direct call.
  expect_identical(ledgr::ledgr_target_adjust(ctx, weights = w, basis = NULL), ledgr::ledgr_target_adjust(ctx, weights = w))

  # A final sizing refusal keeps its class: 1,000 at a close of 1e-300 is out
  # of range for a 1e-7 step.
  tiny <- availability_snapshot(prices = list(AAA = rep(1e-300, 4)))
  withr::defer(ledgr::ledgr_snapshot_close(tiny))
  exp <- ledgr::ledgr_experiment(tiny, function(ctx, params) ctx$hold(), opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), quantity_step = c(AAA = 1e-7))
  stepped <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = as.Date("2020-01-01"))
  withr::defer(close(stepped))
  quote <- ledgr::ledgr_adjust_basis(stepped, "AAA", capital_base = "total_equity")
  expect_error(ledgr::ledgr_target_adjust(stepped, weights = c(AAA = 1), basis = quote),
    class = "ledgr_quantity_step_out_of_range")
})

test_that("a basis guards a held resize without a sizing close inside the weighted allocation, once", {
  # BBB has no print on the decision session and is valued at its stale
  # close, 22: 5 shares, 110. Total equity 1,110 is the budget; AAA closes
  # at 13. Weights 0.95 / 0.05: AAA requests 1,054.5, BBB is skipped and kept,
  # and 1,054.5 + 110 exceeds 1,110, so AAA is scaled to 1,110 - 110 = 1,000:
  # floor(1,000 / 13) = 76. BBB's weight is not redistributed and nothing is
  # reserved twice.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13), BBB = c(20, 21, 22, NA)))
  withr::defer(ledgr::ledgr_snapshot_close(snapshot))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr::ledgr_universe_members("u"), history_policy = ledgr::ledgr_history_policy(price_carry = NULL),
    valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 5), cost_basis = c(BBB = 20)),
    cost_model = ledgr::ledgr_cost_zero())
  stale <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-07T21:00:00Z")
  withr::defer(close(stale))
  notes <- unclass(stale)[[".notes"]]
  b <- ledgr::ledgr_adjust_basis(stale, c("AAA", "BBB"), capital_base = "total_equity")
  expect_identical(b$budget, 1110)
  expect_identical(as.list(notes, sorted = TRUE)$sizing_skipped, character())
  target <- ledgr::ledgr_target_adjust(stale, weights = c(AAA = 0.95, BBB = 0.05), basis = b)
  expect_identical(c(target), c(AAA = 76, BBB = 5))
  evidence <- attr(target, "sizing_evidence")
  expect_identical(evidence$instrument_id, c("AAA", "BBB"))
  expect_identical(evidence$reason_code, c("sizing_rounded", "sizing_unavailable"))
  expect_equal(evidence$requested_quantity[[1L]], 1054.5 / 13)
  expect_equal(evidence$pre_floor_quantity[[1L]], 1000 / 13)
  expect_identical(evidence$price, c(13, NA))
  expect_identical(attr(target, "sizing_skipped"), "BBB")
  expect_identical(as.list(notes, sorted = TRUE)$sizing_skipped, "BBB")
  expect_identical(target, ledgr::ledgr_target_adjust(stale, weights = c(AAA = 0.95, BBB = 0.05),
    capital_base = "total_equity"))
})

test_that("the four helper value types keep their class, accept an empty universe and refuse malformed values as recorded", {
  expect_s3_class(ledgr::ledgr_signal(c(AAA = 0.1, BBB = NA)), "ledgr_signal")
  expect_s3_class(ledgr::ledgr_selection(c(AAA = TRUE, BBB = FALSE)), "ledgr_selection")
  expect_s3_class(ledgr::ledgr_weights(c(AAA = 0.4)), "ledgr_weights")
  expect_s3_class(ledgr::ledgr_target(c(AAA = 1, BBB = 0), universe = c("AAA", "BBB")), "ledgr_target")
  expect_output(print(ledgr::ledgr_signal(c(AAA = 0.1))), "<ledgr_signal>", fixed = TRUE)
  expect_output(print(ledgr::ledgr_selection(c(AAA = TRUE))), "<ledgr_selection>", fixed = TRUE)
  expect_output(print(ledgr::ledgr_weights(c(AAA = 0.4))), "<ledgr_weights>", fixed = TRUE)
  expect_output(print(ledgr::ledgr_target(c(AAA = 1), universe = "AAA")), "<ledgr_target>", fixed = TRUE)

  empty <- list(ledgr::ledgr_signal(numeric(), universe = character()),
                ledgr::ledgr_selection(logical(), universe = character()),
                ledgr::ledgr_weights(numeric(), universe = character()),
                ledgr::ledgr_target(numeric(), universe = character()))
  expect_identical(vapply(empty, function(x) class(x)[[1L]], character(1)),
                   c("ledgr_signal", "ledgr_selection", "ledgr_weights", "ledgr_target"))
  expect_identical(lapply(empty, names), rep(list(character()), 4L))
  # A nonempty axis still needs every target.
  expect_error(ledgr::ledgr_target(numeric(), universe = "AAA"), class = "ledgr_invalid_strategy_type")

  expect_identical(refusal_of(ledgr::ledgr_signal(c(AAA = Inf))), refusal_record("strategy-surface", "signal_infinite"))
  expect_identical(refusal_of(ledgr::ledgr_signal(c(0.2, 0.5))), refusal_record("strategy-surface", "signal_unnamed"))
  expect_identical(refusal_of(ledgr::ledgr_selection(c(AAA = NA))), refusal_record("strategy-surface", "selection_missing"))
  expect_identical(refusal_of(ledgr::ledgr_weights(c(AAA = NA_real_))), refusal_record("strategy-surface", "weights_missing"))
  expect_identical(refusal_of(ledgr::ledgr_target(c(AAA = 1), universe = c("AAA", "BBB"))),
                   refusal_record("strategy-surface", "target_missing_instrument"))
})

test_that("helper targets carry typed sizing evidence for rounded, zero, liquidated, unavailable and guard-bound instruments", {
  ctx <- book_context()
  # 980 remaining after OLD's 20, all invested: AAA 0.4 * 980 / 10 = 39.2,
  # BBB 0.001 * 980 / 20 = 0.049 (a held BBB rounded to zero), MISS has no
  # close and keeps its 2.
  targets <- ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.4, BBB = 0.001, MISS = 0.2), keep = "OLD",
                                           index_leavers = "sell", capital_base = "remaining_equity")
  evidence <- attr(targets, "sizing_evidence")
  expect_s3_class(evidence, "ledgr_sizing_evidence")
  expect_identical(names(evidence), c("instrument_id", "requested_quantity", "pre_floor_quantity", "rounded_quantity",
                                      "price", "position_before", "reason_code"))
  expect_identical(evidence$instrument_id, c("AAA", "BBB", "MISS"))
  expect_equal(evidence$requested_quantity, c(39.2, 0.049, NA), tolerance = 1e-12) # 980 * 0.4 / 10 in doubles
  expect_identical(evidence$rounded_quantity, c(39, 0, 2))
  expect_identical(evidence$price, c(10, 20, NA))
  expect_identical(evidence$position_before, c(10, 5, 2))
  expect_identical(evidence$reason_code, c("sizing_rounded", "sizing_rounded_to_zero_liquidation", "sizing_unavailable"))

  # A zero weight on a held member is an exact liquidation, priced or not.
  liquidated <- attr(ledgr::ledgr_target_rebalance(ctx, weights = c(MISS = 0), keep = "OLD", index_leavers = "sell",
                                                   capital_base = "total_equity"), "sizing_evidence")
  expect_identical(liquidated$reason_code[liquidated$instrument_id == "MISS"], "sizing_liquidation")
  # Adding 1 of value to an unheld BBB rounds to zero shares.
  unheld <- ctx
  unheld$position[["BBB"]] <- 0
  unheld$holding_value[["BBB"]] <- 0
  added <- attr(ledgr::ledgr_target_adjust(unheld, add_value = c(BBB = 1), capital_base = "total_equity"), "sizing_evidence")
  expect_identical(added$reason_code, "sizing_rounded_to_zero_addition")
  # The guard: with equity 100 and MISS's 80 reserved, AAA's requested 8
  # (0.8 * 100 / 10) is cut to the 20 left, 2 shares.
  guarded <- ctx
  guarded$equity <- 100
  guarded$position[["MISS"]] <- 8
  guarded$holding_value[c("AAA", "BBB", "OLD", "MISS")] <- c(0, 0, 0, 80)
  guarded$position[c("AAA", "BBB", "OLD")] <- 0
  guard <- attr(ledgr::ledgr_target_rebalance(guarded, weights = c(AAA = 0.8, MISS = 0.2), capital_base = "total_equity"),
                "sizing_evidence")
  expect_identical(guard$requested_quantity[guard$instrument_id == "AAA"], 8)
  expect_identical(guard$pre_floor_quantity[guard$instrument_id == "AAA"], 2)
  expect_identical(guard$rounded_quantity[guard$instrument_id == "AAA"], 2)
})

test_that("malformed sizing evidence refuses as recorded and evidence made stale by an edit is discarded", {
  # The pin's R4 boundary: axis CCC, AAA, BBB at 37.13, 101.7 and 9.83, CCC
  # 10 held, equity 1e6.
  ctx <- list(universe = c("CCC", "AAA", "BBB"), cash = 1e6 - 371.3, equity = 1e6,
              close = c(CCC = 37.13, AAA = 101.7, BBB = 9.83), position = c(CCC = 10, AAA = 0, BBB = 0),
              held = c(CCC = TRUE, AAA = FALSE, BBB = FALSE), member = c(CCC = TRUE, AAA = TRUE, BBB = TRUE),
              buyable = c(CCC = TRUE, AAA = TRUE, BBB = TRUE), holding_value = c(CCC = 371.3, AAA = 0, BBB = 0))
  targets <- ledgr::ledgr_target_rebalance(ctx, weights = c(CCC = 0.2, AAA = 0.3, BBB = 0.1), invest_fraction = 0.9)
  expect_identical(c(targets), c(CCC = 4847, AAA = 2654, BBB = 9155))
  evidence <- attr(targets, "sizing_evidence")
  validate <- function(x, quantities = c(targets)) {
    ledgr:::ledgr_validate_sizing_evidence(x, quantities, ctx$universe, ctx$position, ctx$close)
  }
  expect_identical(validate(evidence), evidence)
  # An ordinary edit of the target after construction makes it stale.
  expect_null(validate(evidence, c(targets) + c(1, 0, 0)))

  frozen <- fixture_table("strategy-outputs", "boundary-cases.csv", na = c("value", "class", "message"))
  message_of <- function(case) frozen$message[frozen$group == "R4" & frozen$case == case]
  refuses <- function(x, case) {
    expect_error(validate(x), message_of(case), fixed = TRUE, class = "ledgr_invalid_strategy_result", label = case)
  }
  refuses(structure(unclass(evidence), class = "something_else"), "wrong_class")
  refuses(c(1, 2, 3), "atomic_numeric")
  short <- evidence
  short$reason_code <- short$reason_code[1:2]
  refuses(short, "length_mismatch")
  nan <- evidence
  nan$requested_quantity[[1L]] <- NaN
  refuses(nan, "requested_nan")
  priced_unavailable <- evidence
  priced_unavailable$reason_code[[3L]] <- "sizing_unavailable"
  refuses(priced_unavailable, "unavailable_row_with_price")
})

test_that("a run stores sizing rows and one raw notice, a sweep stores none, and the summary reports coverage", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(30, 4), BBB = rep(200, 4), CCC = rep(10, 4))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  opening <- ledgr::ledgr_opening(cash = 100, positions = c(CCC = 1), cost_basis = c(CCC = 10))
  sized <- function(ctx, params) {
    ledgr::ledgr_strategy_result(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.1, CCC = 0),
                                                               capital_base = "total_equity"), intent_reason = "rebalanced")
  }
  exp <- ledgr::ledgr_experiment(snapshot, sized, opening = opening, cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "sized")
  on.exit(close(bt), add = TRUE)
  diagnostics <- as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))
  first <- diagnostics[diagnostics$stage == "sizing" & diagnostics$ts_utc == min(diagnostics$ts_utc), ]
  # Equity 110: AAA 55 / 30 -> 1, BBB 11 / 200 -> 0, CCC liquidated at 10.
  expect_identical(first$instrument_id, c("AAA", "BBB", "CCC"))
  expect_identical(first$reason_code, c("sizing_rounded", "sizing_rounded_to_zero_addition", "sizing_liquidation"))
  expect_equal(first$target_before_risk, c(55 / 30, 11 / 200, 0), tolerance = 1e-15) # one division each
  expect_equal(first$target, c(55 / 30, 11 / 200, 0), tolerance = 1e-15)
  expect_identical(first$quantity, c(1, 0, 0))
  expect_identical(first$price, c(30, 200, 10))
  expect_identical(first$position_before, c(0, 0, 1))
  expect_identical(first$reasons, rep("rebalanced", 3L))
  # Each decision requests 55 + 11 = 66 of value and rounds to 30.
  summary <- ledgr:::ledgr_run_sizing_summary(bt)
  expect_true(summary$available)
  expect_identical(summary$evidenced_decisions, 4L)
  expect_equal(summary$pooled_coverage, 30 / 66, tolerance = 1e-15)
  expect_equal(summary$last_decision_coverage, 30 / 66, tolerance = 1e-15)
  expect_identical(summary$currency, "USD")

  # A sweep candidate keeps no sizing row.
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(k = 1:2))
  expect_identical(sweep$status, c("DONE", "DONE"))
  for (rows in sweep$diagnostics) {
    expect_false(any(as.data.frame(rows)$stage %in% "sizing"))
  }

  # Raw quantities, and a helper target edited by ordinary R code, give one
  # run-level notice and no per-instrument sizing row.
  raw <- list(
    hold = function(ctx, params) ctx$hold(),
    edited = function(ctx, params) {
      targets <- ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5), index_leavers = "sell",
                                               capital_base = "total_equity")
      targets[["AAA"]] <- targets[["AAA"]] + 1
      targets
    })
  for (name in names(raw)) {
    rb <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, raw[[name]], opening = opening,
                                                   cost_model = ledgr::ledgr_cost_zero()), run_id = paste0("raw-", name))
    d <- as.data.frame(ledgr::ledgr_results(rb, "diagnostics"))
    close(rb)
    expect_identical(d$reason_code[d$stage == "sizing"], "sizing_intent_unavailable", label = name)
    expect_identical(d$reasons[d$stage == "sizing"], "raw_quantity_targets", label = name)
  }
})

test_that("a binding risk cap and a later cash rejection leave the helper's sizing rows labelled as rounded", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 100, 100))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.8), capital_base = "total_equity")
  capped <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), risk_chain = ledgr::ledgr_risk_max_weight(0.2)), run_id = "capped")
  d <- as.data.frame(ledgr::ledgr_results(capped, "diagnostics"))
  close(capped)
  expect_identical(unique(d$reason_code[d$stage == "sizing"]), "sizing_rounded")
  # Day 1: 0.8 * 1000 / 10 = 80 requested; the cap allows 0.2 * 1000 / 10 = 20.
  day1 <- d[d$stage == "decision" & d$instrument_id == "AAA" & d$ts_utc == min(d$ts_utc), ]
  expect_identical(c(day1$target_before_risk, day1$target_after_risk), c(80, 20))

  # 50 of cash buys 4 at the day-1 close of 10; the day-2 open of 100 cannot be paid.
  short <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 50),
    cost_model = ledgr::ledgr_cost_zero()), run_id = "cash")
  d <- as.data.frame(ledgr::ledgr_results(short, "diagnostics"))
  expect_identical(summary(short, what = "completion")$insufficient_cash_count, 1L)
  close(short)
  reopened <- ledgr::ledgr_run_open(snapshot, "cash")
  on.exit(close(reopened), add = TRUE)
  expect_identical(summary(reopened, what = "completion")$insufficient_cash_count, 1L)
  expect_identical(as.data.frame(ledgr::ledgr_results(reopened, "diagnostics")), d)
  day1 <- d[d$ts_utc == min(d$ts_utc), ]
  expect_identical(day1$reason_code[day1$stage == "sizing"], "sizing_rounded")
  expect_identical(day1$quantity[day1$stage == "sizing"], 4)
  expect_true("insufficient_cash" %in% d$reason_code)
})

test_that("the sizing-notice run publishes the sizing rows, fills, ledger and equity the pin recorded", {
  run <- sizing_notice_run()
  diagnostics <- run$diagnostics[order(run$diagnostics$diagnostic_seq), ]
  frozen <- fixture_table("strategy-outputs", "sizing-diagnostics.csv",
    numeric = c("diagnostic_seq", "target", "quantity", "price", "target_before_risk", "target_after_risk", "position_before"),
    time = "ts_utc", na = c("reasons", "target", "quantity", "price", "target_before_risk", "target_after_risk",
                            "position_before"))
  got <- diagnostics[diagnostics$ts_utc <= max(frozen$ts_utc), names(frozen)]
  rownames(got) <- NULL
  got$diagnostic_seq <- as.numeric(got$diagnostic_seq)
  got$ts_utc <- as.POSIXct(as.numeric(got$ts_utc), origin = "1970-01-01", tz = "UTC")
  expect_identical(got, frozen)

  fills <- run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ]
  frozen_fills <- fixture_table("strategy-outputs", "sizing-fills.csv",
    numeric = c("event_seq", "qty", "price", "fee", "realized_pnl"), time = "ts_utc")
  for (k in names(frozen_fills)) {
    have <- fills[[k]]
    if (is.numeric(frozen_fills[[k]])) have <- as.numeric(have)
    if (is.character(frozen_fills[[k]])) have <- as.character(have)
    expect_identical(have, frozen_fills[[k]], label = paste("fills", k))
  }
  ledger <- run$ledger[order(run$ledger$event_seq), ]
  frozen_ledger <- fixture_table("strategy-outputs", "sizing-ledger.csv",
    numeric = c("event_seq", "qty", "price", "fee", "cash_delta", "position_delta"), time = "ts_utc")
  for (k in names(frozen_ledger)) {
    have <- ledger[[k]]
    if (is.numeric(frozen_ledger[[k]])) have <- as.numeric(have)
    if (is.character(frozen_ledger[[k]])) have <- as.character(have)
    expect_identical(have, frozen_ledger[[k]], label = paste("ledger", k))
  }
  equity <- run$equity[order(run$equity$ts_utc), ]
  frozen_equity <- fixture_table("strategy-outputs", "sizing-equity.csv",
                                 numeric = c("cash", "positions_value", "equity"), time = "ts_utc")
  for (k in names(frozen_equity)) expect_identical(equity[[k]], frozen_equity[[k]], label = paste("equity", k))
})

# Quantity steps (contracts.md#contract-availability-targets). Reference: the
# frozen table fixtures/strategy-outputs/fractional-sizing-cases.csv, from an
# exact rational oracle of the rule (PROVENANCE.md there), and hand
# arithmetic on budgets whose grid values are exact in binary.
hex_double <- function(x) {
  m <- matrix(sprintf("%02x", as.integer(writeBin(as.numeric(x), raw(), size = 8L, endian = "big"))), nrow = 8L)
  do.call(paste0, lapply(1:8, function(i) m[i, ]))
}
unhex_double <- function(h) {
  bytes <- as.raw(strtoi(unlist(lapply(h, function(s) substring(s, seq(1L, 15L, 2L), seq(2L, 16L, 2L)))), 16L))
  readBin(bytes, "double", n = length(h), size = 8L, endian = "big")
}

test_that("the quantity-step kernel equals the frozen exact-arithmetic table bit for bit", {
  frozen <- fixture_table("strategy-outputs", "fractional-sizing-cases.csv")
  for (rule in c("weighted", "add_value")) {
    rows <- frozen[frozen$rule == rule, ]
    sized <- ledgr:::ledgr_step_size(unhex_double(rows$budget), unhex_double(rows$price), as.integer(rows$decimals),
      if (rule == "add_value") unhex_double(rows$holding) else NULL)
    refused <- rows$status != "ok"
    expect_identical(sized$refuse, refused, label = paste(rule, "refusals"))
    expect_identical(hex_double(sized$value[!refused]), rows$target[!refused], label = paste(rule, "targets"))
  }
})

test_that("the sizing verbs size a fractional instrument on its grid from the same budget and keep the rest whole", {
  # Equity 1000, nothing held: AAA at 40 on 0.1 steps, BBB at 30 in whole
  # units, CCC at 30 on 0.01 steps.
  ctx <- list(universe = c("AAA", "BBB", "CCC"), cash = 1000, equity = 1000,
    close = c(AAA = 40, BBB = 30, CCC = 30), position = c(AAA = 0, BBB = 0, CCC = 0),
    held = c(AAA = FALSE, BBB = FALSE, CCC = FALSE), member = c(AAA = TRUE, BBB = TRUE, CCC = TRUE),
    buyable = c(AAA = TRUE, BBB = TRUE, CCC = TRUE), holding_value = c(AAA = 0, BBB = 0, CCC = 0),
    .quantity_digits = c(AAA = 1L, BBB = 0L, CCC = 2L))
  # AAA 500 / 40 = 12.5 exactly; BBB 250 / 30 = 8.33 -> 8 whole; CCC 250 / 30:
  # 8.33 * 30 = 249.9 fits and 8.34 * 30 = 250.2 does not.
  targets <- ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.25, CCC = 0.25))
  expect_identical(c(targets), c(AAA = 12.5, BBB = 8, CCC = 8.33))
  evidence <- attr(targets, "sizing_evidence")
  expect_identical(evidence$rounded_quantity, c(12.5, 8, 8.33))
  expect_identical(evidence$requested_quantity[[1L]], 12.5)
  expect_identical(evidence$reason_code, rep("sizing_rounded", 3L))

  # add_value from a held 1.25: 100 / 40 = 2.5 adds 2.5 on 0.1 steps (whole
  # units would add 2); 1 / 40 = 0.025 adds nothing and keeps 1.25 as
  # rounded, and from zero it rounds to zero as an addition.
  held <- ctx
  held$position[["AAA"]] <- 1.25
  held$held[["AAA"]] <- TRUE
  held$holding_value[["AAA"]] <- 50
  expect_identical(c(ledgr::ledgr_target_adjust(held, add_value = c(AAA = 100)))[["AAA"]], 3.75)
  small <- ledgr::ledgr_target_adjust(held, add_value = c(AAA = 1))
  expect_identical(c(small)[["AAA"]], 1.25)
  expect_identical(attr(small, "sizing_evidence")$reason_code, "sizing_rounded")
  expect_identical(attr(small, "sizing_evidence")$requested_quantity, 1.25 + 1 / 40)
  from_zero <- ledgr::ledgr_target_adjust(ctx, add_value = c(AAA = 1))
  expect_identical(c(from_zero)[["AAA"]], 0)
  expect_identical(attr(from_zero, "sizing_evidence")$reason_code, "sizing_rounded_to_zero_addition")
  expect_identical(c(ledgr::ledgr_target_adjust(ctx, add_value = c(AAA = 0)))[["AAA"]], 0)

  # Beyond 2^52 - 2 steps the call refuses; nothing is clamped. The same
  # budget on a whole-unit instrument has no range check.
  huge <- ctx
  huge$equity <- 1e12
  huge$.quantity_digits[["CCC"]] <- 7L
  expect_error(ledgr::ledgr_target_rebalance(huge, weights = c(CCC = 1)),
    "`CCC`", fixed = TRUE, class = "ledgr_quantity_step_out_of_range")
  expect_error(ledgr::ledgr_target_rebalance(huge, weights = c(CCC = 1)), class = "ledgr_invalid_strategy_result")
  expect_identical(c(ledgr::ledgr_target_rebalance(huge, weights = c(BBB = 1)))[["BBB"]], floor(1e12 / 30))
})

test_that("fractional sizing evidence keeps its fields and reasons in a stored run, an add lost to underflow included", {
  # AAA at 1e300 and BBB at 10, both on 0.1 steps. Pulse 1 adds 1e-300 of
  # AAA (the quotient underflows to zero: a positive add from zero that
  # collapses) and 15 of BBB (1.5 exactly). Pulse 2 adds 0.5 of BBB
  # (0.05 units, under one step: the held 1.5 is kept as rounded) and 0 of
  # AAA (a zero budget keeps its reason).
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(1e300, 4), BBB = rep(10, 4))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    k <- ctx$state$k + 1L
    add <- if (k == 1L) c(AAA = 1e-300, BBB = 15) else c(AAA = 0, BBB = if (k == 2L) 0.5 else 0)
    ledgr::ledgr_strategy_result(ledgr::ledgr_target_adjust(ctx, add_value = add), k = k)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), portfolio_state = list(k = 0L), quantity_step = c(AAA = 0.1, BBB = 0.1))
  bt <- ledgr::ledgr_run(exp, run_id = "fractional-evidence")
  on.exit(close(bt), add = TRUE)
  d <- as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))
  sizing <- d[d$stage == "sizing", ]
  first <- sizing[sizing$ts_utc == min(sizing$ts_utc), ]
  expect_identical(first$instrument_id, c("AAA", "BBB"))
  expect_identical(first$reason_code, c("sizing_rounded_to_zero_addition", "sizing_rounded"))
  expect_identical(first$target_before_risk, c(0, 1.5))   # requested: H + fl(A / P)
  expect_identical(first$target, c(0, 1.5))               # pre-floor: the same for an add
  expect_identical(first$quantity, c(0, 1.5))             # the returned target
  expect_identical(first$price, c(1e300, 10))
  expect_identical(first$position_before, c(0, 0))
  held <- sizing[sizing$instrument_id == "BBB" & sizing$ts_utc == sort(unique(sizing$ts_utc))[[2L]], ]
  expect_identical(held$reason_code, "sizing_rounded")
  expect_identical(held$target_before_risk, 1.5 + 0.5 / 10)
  expect_identical(held$target, 1.5 + 0.5 / 10)
  expect_identical(held$quantity, 1.5)
  expect_identical(held$price, 10)
  expect_identical(held$position_before, 1.5)
  expect_identical(ledgr::ledgr_results(bt, "fills")$qty, 1.5)
  expect_identical(ledgr:::ledgr_run_sizing_summary(bt)$rounded_to_zero_instructions, 1L)

  # The zero budget on a hand-built context: its existing reason.
  ctx <- list(universe = "AAA", equity = 1000, close = c(AAA = 3), position = c(AAA = 0), holding_value = c(AAA = 0),
    member = c(AAA = TRUE), buyable = c(AAA = TRUE), .quantity_digits = c(AAA = 1L))
  zero <- attr(ledgr::ledgr_target_adjust(ctx, add_value = c(AAA = 0)), "sizing_evidence")
  expect_identical(zero$reason_code, "sizing_rounded")
  expect_identical(zero$rounded_quantity, 0)
})

test_that("fractional weighted evidence keeps its fields, reasons and summary coverage in a stored run", {
  # AAA 40 on 0.1 steps, BBB 30 on 0.01, CCC 5 on 0.1 with no close on day 2;
  # equity 1000 throughout (constant prices, zero cost).
  # Day 1: AAA 0.5 -> 500 / 40 = 12.5; BBB 0.25 -> 250 / 30, 8.33 (249.9 fits,
  # 8.34 * 30 = 250.2 does not); CCC 0.0001 -> 0.1 / 5 = 0.02, under one step:
  # rounded to zero from nothing held.
  # Day 2: AAA weight 0 sells the held 12.5; BBB as on day 1, held at 8.33;
  # CCC unpriced: unavailable.
  snapshot <- availability_snapshot(prices = list(AAA = rep(40, 4), BBB = rep(30, 4), CCC = c(5, NA, 5, 5)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    k <- ctx$state$k + 1L
    targets <- if (k == 1L) {
      ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.25, CCC = 0.0001))
    } else if (k == 2L) {
      ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0, BBB = 0.25, CCC = 0.1))
    } else {
      ledgr::ledgr_target_adjust(ctx)
    }
    ledgr::ledgr_strategy_result(targets, k = k)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), portfolio_state = list(k = 0L),
    quantity_step = c(AAA = 0.1, BBB = 0.01, CCC = 0.1))
  bt <- ledgr::ledgr_run(exp, run_id = "fractional-weighted")
  on.exit(close(bt), add = TRUE)
  d <- as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))
  sizing <- d[d$stage == "sizing", ]
  days <- sort(unique(sizing$ts_utc))
  one <- sizing[sizing$ts_utc == days[[1L]], ]
  expect_identical(one$instrument_id, c("AAA", "BBB", "CCC"))
  expect_identical(one$reason_code, c("sizing_rounded", "sizing_rounded", "sizing_rounded_to_zero_addition"))
  expect_identical(one$target_before_risk, c(500 / 40, 250 / 30, 0.1 / 5))
  expect_identical(one$target, c(500 / 40, 250 / 30, 0.1 / 5))
  expect_identical(one$quantity, c(12.5, 8.33, 0))
  expect_identical(one$price, c(40, 30, 5))
  expect_identical(one$position_before, c(0, 0, 0))
  two <- sizing[sizing$ts_utc == days[[2L]], ]
  expect_identical(two$instrument_id, c("AAA", "BBB", "CCC"))
  expect_identical(two$reason_code, c("sizing_liquidation", "sizing_rounded", "sizing_unavailable"))
  expect_identical(two$target_before_risk, c(0, 250 / 30, NA))
  expect_identical(two$target, c(0, 250 / 30, NA))
  expect_identical(two$quantity, c(0, 8.33, 0))
  expect_identical(two$price, c(40, 30, NA))
  expect_identical(two$position_before, c(12.5, 8.33, 0))
  # Coverage pools returned over pre-floor value across priced rows:
  # (500 + 249.9 + 0 + 0 + 249.9) / (500 + 250 + 0.1 + 0 + 250). The sums
  # are taken in another order than ledgr's, hence the tolerance.
  summary <- ledgr:::ledgr_run_sizing_summary(bt)
  expect_identical(summary$rounded_to_zero_instructions, 1L)
  expect_equal(summary$pooled_coverage, (500 + 8.33 * 30 + 8.33 * 30) / (500 + 250 + 0.1 + 250), tolerance = 1e-14)
})

test_that("a declared step sizes runs, sweeps, promotion and inspection alike and leaves raw targets literal", {
  snapshot <- availability_snapshot(prices = list(AAA = rep(40, 4), BBB = rep(30, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  sized <- function(ctx, params) ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.25))
  exp <- ledgr::ledgr_experiment(snapshot, sized, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), quantity_step = c(AAA = 0.1))
  bt <- ledgr::ledgr_run(exp, run_id = "stepped")
  on.exit(close(bt), add = TRUE)
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  # 500 / 40 = 12.5 on 0.1 steps; 250 / 30 -> 8 whole units.
  expect_identical(fills$instrument_id, c("AAA", "BBB"))
  expect_identical(fills$qty, c(12.5, 8))
  equity <- ledgr::ledgr_results(bt, "equity")$equity

  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
  expect_identical(sweep$final_equity, utils::tail(equity, 1L))
  promoted <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, "one"), run_id = "stepped-promoted")
  on.exit(close(promoted), add = TRUE)
  expect_identical(as.data.frame(ledgr::ledgr_results(promoted, "fills"))$qty, c(12.5, 8))

  # The persistent tables, whole, before and after inspection.
  con <- ledgr:::get_connection(snapshot)
  stored <- function() {
    lapply(c(runs = "runs", ledger = "ledger_events", equity = "equity_curve", diagnostics = "run_diagnostics"),
      function(table) DBI::dbGetQuery(con, paste("SELECT * FROM", table, "ORDER BY ALL")))
  }
  before <- stored()
  pulse <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = as.Date("2020-01-01"))
  on.exit(close(pulse), add = TRUE)
  inspected <- sized(pulse, list())
  expect_identical(c(inspected), c(AAA = 12.5, BBB = 8))
  expect_identical(stored(), before)
  # Inspection gives the run's first-pulse sizing evidence, all seven fields.
  d <- as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))
  first <- d[d$stage == "sizing" & d$ts_utc == min(d$ts_utc[d$stage == "sizing"]), ]
  evidence <- attr(inspected, "sizing_evidence")
  expect_identical(evidence$instrument_id, first$instrument_id)
  expect_identical(evidence$requested_quantity, first$target_before_risk)
  expect_identical(evidence$pre_floor_quantity, first$target)
  expect_identical(evidence$rounded_quantity, first$quantity)
  expect_identical(evidence$price, first$price)
  expect_identical(evidence$position_before, first$position_before)
  expect_identical(evidence$reason_code, first$reason_code)

  # A raw target off the declared grid is executed as given.
  raw <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 0.123456, BBB = 0),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero(), quantity_step = c(AAA = 0.1))
  rb <- ledgr::ledgr_run(raw, run_id = "raw-off-grid")
  on.exit(close(rb), add = TRUE)
  expect_identical(as.data.frame(ledgr::ledgr_results(rb, "fills"))$qty, 0.123456)
})

test_that("an instrument excluded from a history read still receives its target and is not sold", {
  # BBB has no print on sessions 3 and 4, so a strict three-session close
  # window excludes it there; the strategy buys AAA once and leaves BBB's
  # opening 5 untouched.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13, 14), BBB = c(20, 21, NA, NA, 24)),
                               days = as.Date("2021-01-04") + 0:4)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  excluded <- new.env()
  withCallingHandlers({
    strategy <- function(ctx, params) {
      read <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 3)
      info <- ledgr::ledgr_history_info(read)
      signalCondition(structure(list(key = ctx$ts_utc, value = info$excluded_ids),
        class = c("decision_observed", "condition")))
      targets <- ctx$hold()
      targets[["AAA"]] <- 1
      targets
    }
    exp <- ledgr::ledgr_experiment(snapshot, strategy, universe = ledgr::ledgr_universe_members("u"),
      history_policy = ledgr::ledgr_history_policy(price_carry = NULL), valuation_policy = ledgr::ledgr_valuation_stale(3),
      opening = ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 5), cost_basis = c(BBB = 20)),
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "excluded")
    on.exit(close(bt), add = TRUE)
    expect_true("BBB" %in% excluded[["2021-01-07T21:00:00Z"]])
    fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
    expect_identical(fills$instrument_id, "AAA")
    expect_identical(fills$qty, 1)
  }, decision_observed = function(event) {
    excluded[[event$key]] <- event$value })
})

# The fold checks each target with its run-constant axis predicate and axis
# names (fold_check below). The pin recorded these values and the refusal
# (fixtures/strategy-outputs/boundary-cases.csv R3 helper_empty_axis;
# fixtures/context/duplicate-axis-refusal.csv).
test_that("the fold's target check unwraps a helper target to its bare axis vector and keeps an empty one's origin", {
  fold_check <- function(targets, axis) {
    ledgr:::ledgr_validate_strategy_targets(targets, axis, allow_empty = TRUE,
                                            axis_ok = ledgr:::ledgr_targets_axis_ok(axis), axis_attr = list(names = axis))
  }
  axis <- c("CCC", "AAA", "BBB")
  helper <- ledgr::ledgr_target(c(CCC = 1, AAA = 2, BBB = 3), universe = axis, origin = "review")
  expect_identical(fold_check(helper, axis), c(CCC = 1, AAA = 2, BBB = 3))
  empty <- ledgr::ledgr_target(numeric(), universe = character(), origin = "review")
  expect_identical(fold_check(empty, character()), structure(numeric(), names = character(), origin = "review"))
})

test_that("a duplicate decision axis refuses before a helper target can take the fold's fast check", {
  recorded <- fixture_table("context", "duplicate-axis-refusal.csv")
  axis <- c("A", "A")
  target <- structure(c(A = 1, A = 2), class = c("ledgr_target", "numeric"))
  e <- tryCatch(ledgr:::ledgr_validate_strategy_targets(target, axis, allow_empty = TRUE,
                                                        axis_ok = ledgr:::ledgr_targets_axis_ok(axis),
                                                        axis_attr = list(names = axis)), error = identity)
  expect_identical(paste(class(e), collapse = "/"), recorded$class)
  expect_identical(conditionMessage(e), recorded$message)
})

# LDG-3310: malformed containers refuse before any field access.
test_that("atomic sizing evidence raises the strategy refusal rather than a field-access error", {
  actual <- tryCatch(ledgr:::ledgr_validate_sizing_evidence(1, c(A = 0), "A", c(A = 0), c(A = 10)),
    error = identity)
  expect_s3_class(actual, "ledgr_invalid_strategy_result")
})

# LDG-3310: the sizing fast path must defer classed columns to typed checks.
test_that("sizing validation respects a classed quantity column's subset semantics", {
  # Register the user column's method where the validator's S3 dispatch sees
  # it, and remove this test-only method on error as well as success.
  registerS3method("[", "sizing_subset_quantity", function(x, i, ...) NA_real_)
  on.exit(rm("[.sizing_subset_quantity", envir = get(".__S3MethodsTable__.", baseenv())), add = TRUE)
  evidence <- structure(list(instrument_id = "A",
    requested_quantity = structure(0, class = "sizing_subset_quantity"), pre_floor_quantity = 0,
    rounded_quantity = 0, price = NA_real_, position_before = 0, reason_code = "sizing_zero_target"),
    class = "ledgr_sizing_evidence")
  actual <- tryCatch(ledgr:::ledgr_validate_sizing_evidence(evidence, c(A = 0), "A", c(A = 0), c(A = 10)),
    error = identity)
  expect_s3_class(actual, "ledgr_invalid_strategy_result")
})
