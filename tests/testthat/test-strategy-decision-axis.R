# Decision axis and eligibility: one eligibility plane (ctx$buyable) on real
# declared-session and fixed-basket contexts, context payloads, the target
# helpers and the signal wrapper on that plane, literal targets in a run, the
# empty axis, the context warmup guard and history selection.
# contracts.md#contract-strategy-decision-axis
#
# Independent references: the contract's domain table (decision axis BBB,
# CCC, AAA; BBB a halted member, AAA a held nonmember, each holding 5), hand
# arithmetic, and the pin's recorded payload refusals
# (fixtures/context-helpers/refusals.csv; PROVENANCE.md there).

# The contract's example: members BBB and CCC, BBB halted, AAA held but not a
# member; BBB and AAA each held 5. Closes move from 100 on session 1 to 102,
# 99 and 101 on session 2 (one-session returns 0.02, -0.01 and 0.01).
domain_experiment <- function(strategy = function(ctx, params) ctx$hold()) {
  snapshot <- session_snapshot(list(BBB = c(100, 102, 102, 102), CCC = c(100, 99, 99, 99), AAA = c(100, 101, 101, 101)),
                               membership = list(c("BBB", "CCC")), halted = "BBB")
  ledgr::ledgr_experiment(snapshot, strategy, universe = ledgr::ledgr_universe_members("u"),
    features = list(ledgr::ledgr_ind_returns(1)), valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 5, AAA = 5), cost_basis = c(BBB = 100, AAA = 100)),
    cost_model = ledgr::ledgr_cost_zero())
}

# AAA a member, OLD held 2 but not a member (the pin's payload context).
payload_experiment <- function() {
  snapshot <- session_snapshot(list(AAA = c(10, 10, 10), OLD = c(20, 20, 20)), days = as.Date("2026-01-02") + c(0, 3, 4),
                               membership = list("AAA"))
  ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    valuation_policy = ledgr::ledgr_valuation_stale(3), opening = ledgr::ledgr_opening(cash = 100, positions = c(OLD = 2),
    cost_basis = c(OLD = 20)), cost_model = ledgr::ledgr_cost_zero())
}

test_that("the contract's domain table holds on a declared-session context", {
  exp <- domain_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-05T21:00:00Z")
  expect_identical(ctx$universe, c("BBB", "CCC", "AAA"))
  expect_identical(ctx$members, c("BBB", "CCC"))
  expect_identical(ctx$member, c(BBB = TRUE, CCC = TRUE, AAA = FALSE))
  expect_identical(ctx$buyable, c(BBB = FALSE, CCC = TRUE, AAA = FALSE))
  expect_identical(ctx$held, c(BBB = TRUE, CCC = FALSE, AAA = TRUE))

  signal <- ledgr::ledgr_signal_return(ctx, 1)
  expect_s3_class(signal, "ledgr_signal")
  # 102 / 100 - 1 and its peers carry the rounding of one division.
  expect_equal(c(unclass(signal)), c(BBB = 0.02, CCC = -0.01, AAA = 0.01), tolerance = 1e-12, ignore_attr = TRUE)
  expect_identical(names(signal), c("BBB", "CCC", "AAA"))
  expect_identical(attr(signal, "eligible"), c(FALSE, TRUE, FALSE))

  selection <- ledgr::ledgr_selection(ctx)
  expect_s3_class(selection, "ledgr_selection")
  expect_identical(c(unclass(selection)), c(BBB = FALSE, CCC = TRUE, AAA = FALSE), ignore_attr = TRUE)
  expect_identical(ledgr::ledgr_select_top(c(BBB = 0.02, CCC = -0.01, AAA = 0.01), 2, within = ctx$buyable), "CCC")
  expect_identical(ledgr::ledgr_weight_equal("CCC"), c(CCC = 1))
  targets <- ledgr::ledgr_target_quantity(selection, ctx, 10)
  expect_s3_class(targets, "ledgr_target")
  expect_identical(c(targets), c(BBB = 5, CCC = 10, AAA = 5))
  expect_identical(ctx$flat(), c(BBB = 0, CCC = 0, AAA = 0))
  expect_identical(ctx$hold(), c(BBB = 5, CCC = 0, AAA = 5))
})

test_that("a fixed basket exposes its members as the universe, all member and buyable", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 10), BBB = c(20, 20, 20))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 100),
                                 cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-02T00:00:00Z")
  expect_identical(ctx$members, c("AAA", "BBB"))
  expect_identical(ctx$member, c(AAA = TRUE, BBB = TRUE))
  expect_identical(ctx$buyable, c(AAA = TRUE, BBB = TRUE))
  expect_identical(c(unclass(ledgr::ledgr_selection(ctx))), c(AAA = TRUE, BBB = TRUE), ignore_attr = TRUE)
})

test_that("malformed context payloads refuse with the recorded class and message", {
  exp <- payload_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2026-01-05T21:00:00Z")
  expect_identical(ctx$universe, c("AAA", "OLD"))
  expect_identical(ctx$buyable, c(AAA = TRUE, OLD = FALSE))
  cases <- list(
    payload_01 = function() ledgr::ledgr_signal(ctx),
    payload_02 = function() ledgr::ledgr_selection(ctx, ids = "AAA", where = c(TRUE, FALSE)),
    payload_03 = function() ledgr::ledgr_signal(ctx, values = NULL),
    payload_04 = function() ledgr::ledgr_signal(c(AAA = 1), values = c(AAA = 1)),
    payload_05 = function() ledgr::ledgr_signal(ctx, universe = NULL, values = c(1, 2)),
    payload_06 = function() ledgr::ledgr_selection(ctx, values = c(TRUE, FALSE)),
    payload_07 = function() ledgr::ledgr_signal(ctx, values = c(AAA = 1, ZZZ = 2)),
    payload_08 = function() ledgr::ledgr_signal(ctx, values = c(AAA = 1, AAA = 2)),
    payload_09 = function() ledgr::ledgr_signal(ctx, values = c(OLD = 2)),
    payload_10 = function() ledgr::ledgr_signal(ctx, values = c(AAA = 1, OLD = Inf)),
    payload_11 = function() ledgr::ledgr_signal(ctx, values = matrix(c(1, 2), ncol = 1)),
    payload_12 = function() ledgr::ledgr_signal(ctx, values = list(1, 2)),
    payload_13 = function() ledgr::ledgr_signal(ctx, values = factor(c("1", "2"))),
    payload_14 = function() ledgr::ledgr_selection(ctx, where = TRUE),
    payload_15 = function() ledgr::ledgr_selection(ctx, ids = "ZZZ"),
    payload_16 = function() ledgr::ledgr_selection(structure(list(universe = c("AAA", "OLD")), class = "ledgr_pulse_context")))
  for (id in names(cases)) {
    expect_identical(refusal_of(cases[[id]]()), refusal_record("context-helpers", id), label = id)
  }
})

test_that("context payloads align by position or by name, and an uncovered ineligible ID is missing", {
  exp <- payload_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2026-01-05T21:00:00Z")
  positional <- ledgr::ledgr_signal(ctx, values = c(0.2, 0.9))
  expect_identical(ledgr::ledgr_signal(ctx, values = c(OLD = 0.9, AAA = 0.2)), positional)
  expect_identical(c(unclass(positional)), c(AAA = 0.2, OLD = 0.9), ignore_attr = TRUE)
  expect_identical(attr(positional, "eligible"), c(TRUE, FALSE))
  # A named payload must cover the eligible AAA only; OLD left out is NA.
  covered <- ledgr::ledgr_signal(ctx, values = c(AAA = 0.2))
  expect_identical(c(unclass(covered)), c(AAA = 0.2, OLD = NA), ignore_attr = TRUE)
  # Selections are FALSE on an ineligible ID whatever the payload says.
  for (where in list(c(TRUE, TRUE), c(TRUE, FALSE), c(TRUE, NA), c(OLD = TRUE, AAA = TRUE))) {
    expect_identical(c(unclass(ledgr::ledgr_selection(ctx, where = where))), c(AAA = TRUE, OLD = FALSE), ignore_attr = TRUE)
  }
  expect_identical(c(unclass(ledgr::ledgr_selection(ctx, ids = "OLD"))), c(AAA = FALSE, OLD = FALSE), ignore_attr = TRUE)
  # A missing decision on an eligible ID refuses unless missing = "exclude"
  # deselects it.
  expect_error(ledgr::ledgr_selection(ctx, where = c(NA, FALSE)), class = "ledgr_invalid_strategy_type")
  expect_identical(c(unclass(ledgr::ledgr_selection(ctx, where = c(NA, FALSE), missing = "exclude"))),
                   c(AAA = FALSE, OLD = FALSE), ignore_attr = TRUE)
  expect_error(ledgr::ledgr_selection(ctx, where = c(TRUE, FALSE), missing = "ignore"), class = "ledgr_invalid_strategy_helper")
  expect_error(ledgr::ledgr_selection(c(AAA = TRUE), missing = "exclude"), class = "ledgr_invalid_strategy_helper")
})

test_that("a strict missing decision names the members and points to missing = exclude", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10), BBB = c(20, 20), CCC = c(30, 30))),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 100),
                                 cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-01T00:00:00Z")
  e <- tryCatch(ledgr::ledgr_selection(ctx, where = c(CCC = NA, BBB = FALSE, AAA = TRUE)), error = identity)
  expect_s3_class(e, "ledgr_invalid_strategy_type")
  expect_match(conditionMessage(e), "`where` contains missing decisions for current members: CCC.", fixed = TRUE)
  expect_match(conditionMessage(e), "missing = \"exclude\"", fixed = TRUE)
  expect_match(conditionMessage(e), "targets those instruments to zero", fixed = TRUE)
  expect_identical(c(unclass(ledgr::ledgr_selection(ctx, where = c(TRUE, FALSE, NA), missing = "exclude"))),
                   c(AAA = TRUE, BBB = FALSE, CCC = FALSE), ignore_attr = TRUE)
})

test_that("the target helpers never buy an ineligible ID and rebalance needs a decision for each held leaver", {
  exp <- domain_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-05T21:00:00Z")
  everything <- ledgr::ledgr_selection(c(BBB = TRUE, CCC = TRUE, AAA = TRUE), universe = ctx$universe)
  expect_error(ledgr::ledgr_target_quantity(everything, ctx, 1), class = "ledgr_invalid_strategy_helper")
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.1), index_leavers = "keep", capital_base = "total_equity"),
               class = "ledgr_invalid_strategy_helper")
  # AAA is a held leaver: without keep or index_leavers rebalance refuses.
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(CCC = 0.5), capital_base = "total_equity"),
               class = "ledgr_invalid_strategy_result")
  # Equity 1000 + 5 * 102 + 5 * 101 = 2015. The halted BBB's 510 and the kept
  # AAA's 505 are reserved once: 1000 left, half to CCC at 99 -> 5.05 -> 5.
  kept <- ledgr::ledgr_target_rebalance(ctx, weights = c(CCC = 0.5), index_leavers = "keep", capital_base = "remaining_equity")
  expect_identical(c(kept), c(BBB = 5, CCC = 5, AAA = 5))
  sold <- ledgr::ledgr_target_rebalance(ctx, weights = c(CCC = 0.5), index_leavers = "sell", capital_base = "remaining_equity")
  # Selling AAA frees nothing for sizing: a leaver's exit is not spent.
  expect_identical(c(sold)[c("BBB", "AAA")], c(BBB = 5, AAA = 0))
  # A zero weight needs no price and no capital base.
  expect_identical(c(ledgr::ledgr_target_adjust(ctx, weights = c(CCC = 0))), c(BBB = 5, CCC = 0, AAA = 5))
})

test_that("the signal wrapper maps eligible instruments, holds the rest and refuses an incomplete or unknown signal", {
  exp <- domain_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-05T21:00:00Z")
  long_all <- ledgr::ledgr_signal_strategy(function(ctx, params) c(BBB = "LONG", CCC = "LONG", AAA = "LONG"), long_qty = 10)
  expect_identical(long_all(ctx, list()), c(BBB = 5, CCC = 10, AAA = 5))
  long_eligible <- ledgr::ledgr_signal_strategy(function(ctx, params) c(CCC = "LONG"), long_qty = 10)
  expect_identical(long_eligible(ctx, list()), c(BBB = 5, CCC = 10, AAA = 5))
  flat <- ledgr::ledgr_signal_strategy(function(ctx, params) c(CCC = "FLAT"), long_qty = 10)
  expect_identical(flat(ctx, list()), c(BBB = 5, CCC = 0, AAA = 5))
  omitted <- ledgr::ledgr_signal_strategy(function(ctx, params) c(BBB = "LONG"), long_qty = 10)
  expect_error(omitted(ctx, list()), class = "ledgr_invalid_strategy_result")
  unknown <- ledgr::ledgr_signal_strategy(function(ctx, params) c(CCC = "LONG", ZZZ = "LONG"), long_qty = 10)
  expect_error(unknown(ctx, list()), class = "ledgr_invalid_strategy_result")
  maybe <- ledgr::ledgr_signal_strategy(function(ctx, params) c(CCC = "MAYBE"), long_qty = 10)
  expect_error(maybe(ctx, list()), class = "ledgr_invalid_strategy_result")
})

test_that("an empty decision axis gives zero-length named results and the wrapper still calls its function", {
  # AAA is the only member until session 3, when the universe empties.
  snapshot <- session_snapshot(list(AAA = c(10, 10, 10, 10)), membership = list("1" = "AAA", "3" = character()))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), universe = ledgr::ledgr_universe_members("u"),
    valuation_policy = ledgr::ledgr_valuation_stale(3), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-06T21:00:00Z")
  empty <- stats::setNames(numeric(), character())
  expect_identical(ctx$universe, character())
  expect_identical(ctx$flat(), empty)
  expect_identical(names(ledgr::ledgr_selection(ctx)), character())
  quantity <- ledgr::ledgr_target_quantity(ledgr::ledgr_selection(ctx), ctx, 1)
  rebalanced <- ledgr::ledgr_target_rebalance(ctx, weights = ledgr::ledgr_weight_equal(character()),
                                              capital_base = "total_equity")
  for (x in list(quantity, rebalanced)) {
    expect_s3_class(x, "ledgr_target")
    expect_length(x, 0L)
    expect_identical(names(x), character())
  }
  expect_true(ledgr::ledgr_passed_warmup(ctx, numeric()))
  calls <- new.env()
  calls$n <- 0L
  withCallingHandlers({
    wrapper <- ledgr::ledgr_signal_strategy(function(ctx, params) {
      signalCondition(structure(list(),
        class = c("strategy_called", "condition")))
      stats::setNames(character(), character())
    }, long_qty = 1)
    expect_identical(wrapper(ctx, list()), empty)
    expect_identical(calls$n, 1L)
  }, strategy_called = function(event) {
    calls$n <- calls$n + 1L })
})

test_that("the context warmup form checks eligible values only and passes with none eligible", {
  exp <- payload_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2026-01-05T21:00:00Z")
  # AAA is eligible, OLD is not.
  expect_false(ledgr::ledgr_passed_warmup(ctx, c(NA, 0.9)))
  expect_true(ledgr::ledgr_passed_warmup(ctx, c(0.2, NA)))
  expect_true(ledgr::ledgr_passed_warmup(ctx, c(OLD = NA, AAA = 0.2)))
  expect_false(ledgr::ledgr_passed_warmup(ctx, ledgr::ledgr_signal(ctx, values = c(AAA = NA, OLD = 0.9))))
  expect_error(ledgr::ledgr_passed_warmup(ctx, c(0.2, 0.9, 1)), class = "ledgr_invalid_strategy_type")
  expect_error(ledgr::ledgr_passed_warmup(ctx, c("a", "b")), class = "ledgr_invalid_warmup_input")
  expect_error(ledgr::ledgr_passed_warmup(c(0.2, 0.9), c(0.2, 0.9)), class = "ledgr_invalid_warmup_input")
  # The one-argument numeric form, including its zero-length refusal.
  expect_true(ledgr::ledgr_passed_warmup(c(ret_5 = 0.02, sma_10 = 101)))
  expect_false(ledgr::ledgr_passed_warmup(c(ret_5 = NA, sma_10 = 101)))
  expect_error(ledgr::ledgr_passed_warmup(numeric()), class = "ledgr_empty_warmup_input")
  expect_error(ledgr::ledgr_passed_warmup("x"), class = "ledgr_invalid_warmup_input")
})

test_that("a malformed eligibility plane fails closed in every helper and in the signal wrapper", {
  # Hand-built contexts whose buyable column is absent or malformed.
  base <- list(universe = c("AAA", "OLD"), cash = 100, equity = 140, close = c(AAA = 10, OLD = 20),
               position = c(AAA = 0, OLD = 2), held = c(AAA = FALSE, OLD = TRUE), member = c(AAA = TRUE, OLD = FALSE),
               holding_value = c(AAA = 0, OLD = 40))
  wrapper <- ledgr::ledgr_signal_strategy(function(ctx, params) c(AAA = "LONG"), long_qty = 1)
  for (plane in list(NULL, FALSE, c("TRUE", "FALSE"), c(NA, TRUE))) {
    ctx <- base
    ctx["buyable"] <- list(plane)
    label <- paste(deparse(plane), collapse = "")
    expect_error(ledgr::ledgr_signal(ctx, values = c(1, 2)), class = "ledgr_invalid_strategy_helper", label = label)
    expect_error(ledgr::ledgr_selection(ctx), class = "ledgr_invalid_strategy_helper", label = label)
    expect_error(ledgr::ledgr_target_quantity(ledgr::ledgr_selection(c(AAA = TRUE, OLD = FALSE)), ctx, 1),
                 class = "ledgr_invalid_strategy_helper", label = label)
    expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 1), index_leavers = "keep", capital_base = "total_equity"),
                 class = "ledgr_invalid_strategy_helper", label = label)
    expect_error(wrapper(ctx, list()), class = "ledgr_invalid_strategy_result", label = label)
  }
})

test_that("literal targets in a run: flat sells a departed holding, a halted exit is recorded and discarded, restricted changes refuse", {
  # ctx$flat() on every pulse: AAA (held, not a member) sells at the first
  # next open; BBB is halted, so its zero target is recorded as not executed.
  exp <- domain_experiment(function(ctx, params) ctx$flat())
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(exp, run_id = "flat")
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  diagnostics <- as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))
  close(bt)
  expect_identical(fills$instrument_id, "AAA")
  expect_identical(fills$side, "SELL")
  expect_identical(fills$qty, 5)
  expect_identical(format(fills$ts_utc, "%Y-%m-%d", tz = "UTC"), "2021-01-05")
  # Every decision but the last (which never executes) reaches a halted open.
  bbb <- diagnostics[diagnostics$instrument_id == "BBB" & diagnostics$stage == "execution" &
                       diagnostics$decision_ts_utc < max(diagnostics$decision_ts_utc), ]
  expect_identical(format(bbb$decision_ts_utc, "%Y-%m-%d", tz = "UTC"), c("2021-01-04", "2021-01-05", "2021-01-06"))
  expect_identical(unique(bbb$reason_code), "trading_halted")
  expect_identical(unique(bbb$outcome), "no_fill")

  raise_nonmember <- function(ctx, params) {
    targets <- ctx$hold()
    targets[["AAA"]] <- targets[["AAA"]] + 1
    targets
  }
  change_halted <- function(ctx, params) {
    targets <- ctx$hold()
    targets[["BBB"]] <- 7
    targets
  }
  for (case in list(list(raise_nonmember, "ledgr_nonmember_exposure_increase"), list(change_halted, "ledgr_restricted_target"))) {
    refused <- ledgr::ledgr_experiment(exp$snapshot, case[[1L]], universe = ledgr::ledgr_universe_members("u"),
      valuation_policy = ledgr::ledgr_valuation_stale(3), opening = exp$opening, cost_model = ledgr::ledgr_cost_zero())
    expect_error(ledgr::ledgr_run(refused, run_id = case[[2L]]), class = case[[2L]])
  }
})

test_that("history reads select admissible, decision-axis or explicit instruments and say why an explicit ID is inadmissible", {
  exp <- domain_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-06T21:00:00Z")
  admissible <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2)
  expect_identical(names(admissible), c("ts_utc", "CCC"))
  axis <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2, instruments = "decision_axis")
  expect_identical(names(axis), c("ts_utc", "BBB", "CCC", "AAA"))
  explicit <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2, instruments = c("AAA", "BBB"))
  expect_identical(names(explicit), c("ts_utc", "AAA", "BBB"))
  expect_identical(explicit$AAA, c(101, 101))
  selection <- as.data.frame(ledgr::ledgr_history_info(explicit)$selection)
  selection <- selection[match(c("AAA", "BBB"), selection$instrument_id), ]
  expect_identical(selection$included, c(TRUE, TRUE))
  expect_identical(selection$admissible, c(FALSE, FALSE))
  expect_identical(selection$admissibility_reason, c("not_member", "target_restricted"))
})

test_that("quantity selection clears an unselected eligible holding, including a missing decision excluded explicitly", {
  snapshot <- session_snapshot(list(AAA = c(10, 10, 10), BBB = c(20, 20, 20)), days = as.Date("2021-01-04") + 0:2)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 3), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-05T21:00:00Z")
  for (where in list(c(AAA = FALSE, BBB = TRUE), c(AAA = NA, BBB = TRUE))) {
    selection <- ledgr::ledgr_selection(ctx, where = where, missing = "exclude")
    expect_identical(c(ledgr::ledgr_target_quantity(selection, ctx, 2)), c(AAA = 0, BBB = 2))
  }
})

test_that("an explicit known instrument outside the decision axis retains its history and exclusion reason", {
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12), BBB = c(20, 21, 22)),
    days = as.Date("2021-01-04") + 0:2, membership = list("AAA"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-06T21:00:00Z")
  history <- ledgr::ledgr_history_frame(ctx, bar = "close", lookback = 2, instruments = "BBB")
  expect_identical(history$BBB, c(21, 22))
  selection <- ledgr::ledgr_history_info(history)$selection
  selection <- selection[selection$instrument_id == "BBB", ]
  expect_identical(selection$instrument_id, "BBB")
  expect_identical(selection$included, TRUE)
  expect_identical(selection$admissible, FALSE)
  expect_identical(selection$admissibility_reason, "not_on_decision_axis")
})
