# Strategy outputs and helper values (contracts.md#contract-strategy-outputs).
# Declared state: contracts.md#contract-availability-context-and-state.
# Schedules: contracts.md#contract-execution-fold-core (compiled once before the
# fold; a skip bypasses only P2 and P3) and #contract-execution-identity
# (schedule identity through sweeps, promotion and walk-forward).
# Reference: recorded R3/R4/R5 boundary values, including all attributes,
# and a small diagnostic prefix from the pin's sizing-notice run; where the
# pin has no record, the replaced blocks' own literals and hand arithmetic.
# Invariant: shared conservation and lookahead checkers on that cached run;
# stage counts under a schedule, restart equivalence, declared-state identity.
# Negative: recorded classes and literal messages for malformed inputs.
# Not tested here: schedule declarations, the compiler's boundaries, schedule
# identity and persistence (test-strategy-schedule.R); intent persistence and
# explanations (test-strategy-intent-evidence.R); helper sizing-evidence
# construction (test-strategy-sizing-evidence.R); risk (test-fold-risk.R).

strategy_boundary_inputs <- function() {
  ids <- c("CCC", "AAA", "BBB")
  nmd <- function(x) stats::setNames(x, ids)
  ctx <- list(universe = ids, close = nmd(c(37.13, 101.7, 9.83)), equity = 1e6,
    position = nmd(c(10, 0, 0)), holding_value = nmd(c(371.3, 0, 0)),
    buyable = nmd(c(TRUE, TRUE, TRUE)), member = nmd(c(TRUE, TRUE, TRUE)))
  helper <- ledgr_target_rebalance(ctx, weights = nmd(c(0.2, 0.3, 0.1)), invest_fraction = 0.9)
  reorder <- unclass(helper)[c(2, 3, 1)]
  attributes(reorder) <- c(attributes(unclass(helper))[setdiff(names(attributes(unclass(helper))), "names")],
    list(names = ids[c(2, 3, 1)]))
  class(reorder) <- class(helper)
  bad_helper <- helper
  bad_helper[[2L]] <- NaN
  extra_class <- helper
  class(extra_class) <- c("mine", class(helper))
  targets <- list(plain_in_order = nmd(c(1, 2, 3)), plain_integer_in_order = nmd(1:3),
    plain_reordered = nmd(c(1, 2, 3))[c(2, 3, 1)], plain_extra_attribute = structure(nmd(c(1, 2, 3)), note = 1),
    helper_in_order = helper, helper_reordered = reorder,
    helper_empty_axis = ledgr_target(numeric(), universe = character(), origin = "review"),
    empty_axis_empty_targets = stats::setNames(numeric(), character()), plain_unnamed = c(1, 2, 3),
    plain_nan = nmd(c(1, NaN, 3)), helper_nan = bad_helper, helper_extra_class = extra_class,
    helper_missing_instrument = helper[1:2],
    signal_intermediate = structure(nmd(c(1, 0, 1)), class = c("ledgr_signal", "numeric")),
    extra_instrument = c(nmd(c(1, 2, 3)), ZZZ = 4), duplicate_names = stats::setNames(c(1, 2, 3), c("CCC", "AAA", "AAA")),
    character_targets = nmd(c("1", "2", "3")), list_targets = as.list(nmd(c(1, 2, 3))))
  R3 <- lapply(names(targets), function(id) {
    raw <- targets[[id]]
    axis <- if (id %in% c("helper_empty_axis", "empty_axis_empty_targets")) character() else ids
    function() {
      ledgr:::ledgr_validate_strategy_targets(raw, axis, allow_empty = TRUE,
      axis_ok = ledgr:::ledgr_targets_axis_ok(axis), axis_attr = list(names = axis))
    }
  })
  names(R3) <- names(targets)
  ev <- attr(helper, "sizing_evidence")
  tg <- ledgr:::ledgr_validate_strategy_targets(helper, ids, allow_empty = TRUE)
  pos <- as.numeric(ctx$position)
  mark <- as.numeric(ctx$close)
  one <- function(x, targets = tg, position = pos, marks = mark) {
    force(x)
    force(targets)
    force(position)
    force(marks)
    function() {
      ledgr:::ledgr_validate_sizing_evidence(x, targets = targets,
      context_ids = ids, position = position, mark = marks)
    }
  }
  mod <- function(f) f(ev)
  R4 <- list(valid = one(ev), null = one(NULL),
    stale_rounded = one(ev, targets = local({
      x <- tg
      x[[1L]] <- x[[1L]] + 1
      x
    })),
    stale_position = one(ev, position = pos + c(1, 0, 0)), stale_price = one(ev, marks = mark * 1.01),
    wrong_class = one(mod(function(x) {
      class(x) <- "list"
      x
    })),
    length_mismatch = one(mod(function(x) {
      x$price <- x$price[1:2]
      x
    })),
    requested_nan = one(mod(function(x) {
      x$requested_quantity[[1L]] <- NaN
      x
    })),
    unavailable_row_valid = one(mod(function(x) {
      x$reason_code[[3L]] <- "sizing_unavailable"
      x$requested_quantity[[3L]] <- NA
      x$pre_floor_quantity[[3L]] <- NA
      x$price[[3L]] <- NA
      x
    })),
    unavailable_row_with_price = one(mod(function(x) {
      x$reason_code[[3L]] <- "sizing_unavailable"
      x$requested_quantity[[3L]] <- NA
      x$pre_floor_quantity[[3L]] <- NA
      x
    })),
    unavailable_row_with_quantities = one(mod(function(x) {
      x$reason_code[[3L]] <- "sizing_unavailable"
      x$price[[3L]] <- NA
      x
    })),
    atomic_numeric = one(1), empty_list_classed = one(structure(list(), class = "ledgr_sizing_evidence")),
    column_classed_plain = one(mod(function(x) {
      x$price <- structure(x$price, class = "plain_units")
      x
    })),
    column_subset_dispatch = one(structure(list(instrument_id = "AAA",
      requested_quantity = structure(0, class = "review_quantity"), pre_floor_quantity = 0,
      rounded_quantity = 0, price = NA_real_, position_before = 0, reason_code = "sizing_zero_target"),
      class = "ledgr_sizing_evidence"), targets = c(0, 0, 0), position = c(0, 0, 0)))
  decl <- ledgr:::ledgr_strategy_state_normalize(asset_state = list(above = FALSE, w = 0.5, tag = "x"),
    portfolio_state = list(k = 0L, x = 1.5, on = TRUE))
  fields <- decl$fields
  names(fields) <- vapply(fields, function(x) x$name, "")
  defaults <- ledgr:::ledgr_strategy_state_default_scalars(decl)
  state <- ledgr:::ledgr_strategy_state_defaults(decl, ids, default_scalars = defaults)
  reset <- list(above = nmd(c(NA, TRUE, FALSE)), w = nmd(c(0.4, NA, 0.6)), tag = nmd(c("p", NA, "r")),
    k = NA_integer_, x = NA_real_, on = NA)[names(state)]
  patch <- function(update) {
    force(update)
    function() {
      ledgr:::ledgr_strategy_state_apply_values(state, update, decl, ids, patch = TRUE,
      default_scalars = defaults, fields = fields, axis_attr = list(names = ids), state_names = names(state), names_ok = TRUE)
    }
  }
  values <- list(
    asset_logical_named = list("above", nmd(c(TRUE, FALSE, TRUE))),
    asset_logical_na = list("above", nmd(c(NA, FALSE, TRUE))),
    asset_double_named = list("w", nmd(c(0.1, 0.2, 0.3))),
    asset_double_na = list("w", nmd(c(NA, 0.2, 0.3))),
    asset_double_nan = list("w", nmd(c(NaN, 0.2, 0.3))),
    asset_double_inf = list("w", nmd(c(Inf, 0.2, 0.3))),
    asset_character = list("tag", nmd(c("a", "b", "c"))),
    asset_broadcast_scalar = list("above", TRUE),
    asset_reordered_names = list("above", stats::setNames(c(TRUE, FALSE, TRUE), rev(ids))),
    asset_unnamed_full = list("above", c(TRUE, FALSE, TRUE)),
    asset_partial_names = list("above", stats::setNames(c(TRUE, FALSE), ids[1:2])),
    asset_wrong_type = list("above", nmd(c(1, 0, 1))),
    asset_classed = list("above", structure(nmd(c(TRUE, FALSE, TRUE)), class = "myclass")),
    asset_extra_attribute = list("above", structure(nmd(c(TRUE, FALSE, TRUE)), note = 1)),
    asset_integer_for_double = list("w", nmd(1:3)), portfolio_integer = list("k", 3L),
    portfolio_integer_na = list("k", NA_integer_), portfolio_double = list("x", 2.5),
    portfolio_double_nan = list("x", NaN), portfolio_logical = list("on", FALSE),
    portfolio_named_scalar = list("k", c(a = 3L)), portfolio_length_two = list("k", c(1L, 2L)),
    portfolio_double_for_integer = list("k", 3), portfolio_attribute = list("k", structure(3L, note = 1)))
  R5 <- lapply(values, function(x) {
    force(x)
    function() ledgr:::ledgr_strategy_state_validate_value(x[[2L]], fields[[x[[1L]]]], ids, axis_attr = list(names = ids))
  })
  names(R5) <- paste0("value_", names(values))
  full <- list(above = nmd(c(TRUE, TRUE, FALSE)), w = nmd(c(0.4, 0.5, 0.6)),
    tag = nmd(c("p", "q", "r")), k = 4L, x = 0.25, on = FALSE)[names(state)]
  list(R3 = R3, R4 = R4, R5 = c(R5, list(patch_full_with_reset = patch(reset),
    patch_broadcast = patch(list(above = TRUE, w = 0.9)), patch_reordered = patch(rev(full)),
    patch_subset = patch(list(k = 7L)), patch_unknown_field = patch(list(k = 1L, zzz = 2)),
    patch_data_frame = patch(data.frame(k = 1L)), patch_not_a_list = patch(5L))))
}

strategy_boundary_check <- function(group, refusal) {
  frozen <- ledgr_test_frozen("strategy-outputs", "boundary-cases.csv")
  frozen <- frozen[frozen$group == group & (!is.na(frozen$class)) == refusal, ]
  cases <- strategy_boundary_inputs()[[group]]
  # The recorded column method makes fallback subsetting observable. Register
  # locally so namespace dispatch sees the same method as the pin witness did.
  testthat::local_mocked_s3_method("[", "review_quantity", function(x, i) NA_real_)
  for (i in seq_len(nrow(frozen))) {
    actual <- tryCatch(cases[[frozen$case[[i]]]](), error = identity)
    if (refusal) {
      testthat::expect_s3_class(actual, frozen$class[[i]])
      testthat::expect_identical(conditionMessage(actual), frozen$message[[i]], info = frozen$case[[i]])
    } else {
      testthat::expect_identical(actual, eval(str2lang(frozen$value[[i]])), info = frozen$case[[i]])
    }
  }
}

testthat::test_that("plain and helper targets normalize to the pin's exact values and attributes", {
  ledgr_test_claim("LCL-0860", block = "LTB-0860", rule = "contract-strategy-outputs", kind = "reference",
    faults = c("targets_empty_helper_taken", "targets_helper_attributes_kept", "targets_helper_reorder_accepted"))
  strategy_boundary_check("R3", FALSE)
})

testthat::test_that("malformed, incomplete and intermediate targets retain their recorded refusal", {
  ledgr_test_claim("LCL-0861", block = "LTB-0861", rule = "contract-strategy-outputs", kind = "negative")
  strategy_boundary_check("R3", TRUE)
})

testthat::test_that("valid, stale and classed sizing evidence preserves the recorded outcome", {
  ledgr_test_claim("LCL-0862", block = "LTB-0862", rule = "contract-strategy-outputs", kind = "reference",
    faults = "sizing_stale_not_detected")
  strategy_boundary_check("R4", FALSE)
})

testthat::test_that("malformed sizing shape and values refuse before incidental field access", {
  ledgr_test_claim("LCL-0863", block = "LTB-0863", rule = "contract-strategy-outputs", kind = "negative",
    faults = c("sizing_field_before_shape", "sizing_requested_unchecked", "sizing_unavailable_on_plain_path", "sizing_classed_column_taken"))
  strategy_boundary_check("R4", TRUE)
})

testthat::test_that("state values, broadcasts, reordered patches and missing resets preserve the pin's exact axes and types", {
  ledgr_test_claim("LCL-0864", block = "LTB-0864", rule = "contract-availability-context-and-state", kind = "reference",
    faults = c("state_reset_skipped", "state_broadcast_accepted"))
  strategy_boundary_check("R5", FALSE)
})

testthat::test_that("invalid state values, fields and patch containers retain their recorded refusals", {
  ledgr_test_claim("LCL-0865", block = "LTB-0865", rule = "contract-availability-context-and-state", kind = "negative", faults = "patch_container")
  strategy_boundary_check("R5", TRUE)
})

# One durable recorded workload, shared by its reference and invariant blocks.
testthat::test_that("sizing rows and portfolio intent retain the pin's values, reasons and order", {
  ledgr_test_claim("LCL-0866", block = "LTB-0866", rule = "contract-strategy-outputs", kind = "reference",
    faults = c("sizing_intent_dropped", "raw_notice_with_evidence"))
  run <- ledgr_test_reference("sizing_notice")
  frozen <- ledgr_test_frozen("strategy-outputs", "sizing-diagnostics.csv")
  got <- run$diagnostics[run$diagnostics$ts_utc <= as.POSIXct("2021-01-07", tz = "UTC"), ]
  testthat::expect_identical(ledgr_test_canonical(got, names(frozen)), frozen)
  for (table in c("fills", "ledger", "equity")) {
    frozen <- ledgr_test_frozen("strategy-outputs", paste0("sizing-", table, ".csv"))
    testthat::expect_identical(ledgr_test_canonical(run[[table]], names(frozen)), frozen, label = table)
  }
})

testthat::test_that("the sizing reference conserves cash and fees and reconciles positions with lots", {
  ledgr_test_claim("LCL-0867", block = "LTB-0867", rule = "contract-strategy-outputs", kind = "invariant")
  testthat::expect_identical(ledgr_test_invariant_violations(ledgr_test_reference("sizing_notice"), 5000), character())
})

# A second durable run perturbs later bars for the shared lookahead checker.
# ledgr-test-profile: review
testthat::test_that("halving later sizing bars changes no earlier decision, fill, ledger row or equity row", {
  ledgr_test_claim("LCL-0868", block = "LTB-0868", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("sizing_notice", as.POSIXct("2021-01-07", tz = "UTC")), character())
})

# --- Blocks with their own oracle ----------------------------------------------
# Where the pin has no record of the case, these blocks keep the independent
# oracle of the block they replace (literals, hand arithmetic or contract
# text) on the smallest input that carries the rule.

# One instrument AAA on `days` daily bars from 2020-01-01, closing at 100 + k.
so_intent_bars <- function(days) {
  k <- seq_len(days)
  data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (k - 1L), instrument_id = "AAA",
             open = 100 + k, high = 101 + k, low = 99 + k, close = 100 + k, volume = 1000)
}
# BBB and AAA at a constant 10 on `days` daily bars from 2024-01-01: the
# input of the declared-state blocks.
so_state_snapshot <- function(days = 4L) {
  ts <- as.POSIXct("2024-01-01", tz = "UTC") + 86400 * (seq_len(days) - 1L)
  ledgr_snapshot_from_df(data.frame(instrument_id = rep(c("BBB", "AAA"), each = days), ts_utc = rep(ts, 2L),
                                    open = 10, high = 10, low = 10, close = 10, volume = 1000))
}
so_state_experiment <- function(snapshot, strategy, ...) {
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero(), ...)
}
# The shared state run, once per process and execution context: on one
# declared-state snapshot, a pulse inspection with declared defaults (and its
# refused state_prev form), then a four-pulse run whose strategy records
# class(ctx$state) and returns its unclassed state with x changed in place
# (collapse::setv) as a complete replacement. Plain values only.
so_state_probe_cache <- new.env(parent = emptyenv())
so_state_probe <- function() {
  key <- list(Sys.getenv("LEDGR_INTERNAL_DEBUG"), lapply(as.list(asNamespace("ledgr")), function(x) if (is.function(x)) body(x)))
  if (identical(so_state_probe_cache$key, key)) return(so_state_probe_cache$out)
  snapshot <- so_state_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  pulse <- ledgr_pulse_snapshot(snapshot, universe = c("BBB", "AAA"), ts_utc = "2024-01-02T00:00:00Z",
                                asset_state = list(peak = NA_real_), portfolio_state = list(count = 0L))
  out <- list(pulse_count = pulse$state$count, pulse_peak = pulse$state$peak, pulse_has_state_prev = "state_prev" %in% names(pulse))
  close(pulse)
  refusal <- tryCatch({
    ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = "2024-01-02T00:00:00Z", state_prev = list(count = 1L))
    "none"
  }, error = function(e) class(e))
  live <- new.env()
  live$x <- numeric()
  live$classes <- list()
  mutate <- function(ctx, params) {
    live$classes[[length(live$classes) + 1L]] <- class(ctx$state)
    st <- unclass(ctx$state)
    collapse::setv(st, 1L, st$x + 1, vind1 = TRUE)
    live$x <- c(live$x, st$x)
    list(targets = ctx$flat(), state_update = st)
  }
  close(ledgr_run(so_state_experiment(snapshot, mutate, portfolio_state = list(x = 0)), run_id = "state-in-place"))
  out <- c(out, list(state_prev_refusal = refusal, x = live$x, classes = live$classes))
  so_state_probe_cache$key <- key
  so_state_probe_cache$out <- out
  out
}
so_intent_rows <- function(bt) {
  d <- tibble::as_tibble(ledgr_results(bt, "diagnostics"))
  d[d$reason_code == "strategy_intent", , drop = FALSE]
}
so_count <- function(snapshot, sql) DBI::dbGetQuery(get_connection(snapshot), sql)$n[[1L]]
# Each named field (or each column's distinct values) of `x` against `expected`.
so_expect_fields <- function(x, expected) {
  for (nm in names(expected)) testthat::expect_identical(x[[nm]], expected[[nm]], info = nm)
}
so_expect_unique <- function(x, expected) {
  for (nm in names(expected)) testthat::expect_identical(unique(x[[nm]]), expected[[nm]], info = nm)
}

testthat::test_that("targets with a missing and an extra name, an infinite quantity or a returned selection refuse; a ledgr_target unwraps in axis order", {
  ledgr_test_claim("LCL-1365", block = "LTB-1365", rule = "contract-strategy-outputs", kind = "negative")
  ab <- c("A", "B")
  testthat::expect_identical(ledgr:::ledgr_validate_strategy_targets(stats::setNames(c(2, 1), c("B", "A")), ab), c(A = 1, B = 2))
  # A strategy may return ledgr_target; it comes back bare, in axis order.
  testthat::expect_identical(ledgr:::ledgr_validate_strategy_targets(ledgr_target(c(B = 2, A = 1), universe = ab), ab),
                             c(A = 1, B = 2))
  ledgr_test_expect_refusal("strategy-outputs", "targets_missing_and_extra",
    ledgr:::ledgr_validate_strategy_targets(stats::setNames(c(0, 1), c("A", "C")), ab))
  ledgr_test_expect_refusal("strategy-outputs", "targets_infinite",
    ledgr:::ledgr_validate_strategy_targets(stats::setNames(c(0, Inf), ab), ab))
  ledgr_test_expect_refusal("strategy-outputs", "targets_selection_returned",
    ledgr:::ledgr_validate_strategy_targets(ledgr_selection(c(A = TRUE, B = FALSE), universe = ab), ab))
})

# A durable run refused at its first decision.
# ledgr-test-profile: review
testthat::test_that("a malformed intent reason refuses before any ledger or strategy-intent row commits", {
  ledgr_test_claim("LCL-0483", block = "LTB-0492", rule = "contract-strategy-outputs", kind = "negative")
  bad <- list(intent_two_values = character(2L), intent_missing = NA_character_, intent_empty = "", intent_numeric = 1)
  for (id in names(bad)) {
    ledgr_test_expect_refusal("strategy-outputs", id, ledgr:::ledgr_validate_strategy_intent_reason(bad[[id]]))
  }
  testthat::expect_null(ledgr:::ledgr_validate_strategy_intent_reason(NULL))
  testthat::expect_identical(ledgr:::ledgr_validate_strategy_intent_reason("rebalance_due"), "rebalance_due")
  snapshot <- ledgr_snapshot_from_df(so_intent_bars(2L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) {
    list(targets = stats::setNames(1, ctx$universe), intent_reason = params$reason)
  }, opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero())
  testthat::expect_error(ledgr_run(exp, params = list(reason = ""), run_id = "intent-invalid"),
                         class = "ledgr_invalid_strategy_result")
  testthat::expect_identical(so_count(snapshot, "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = 'intent-invalid'"), 0)
  testthat::expect_identical(so_count(snapshot, paste("SELECT COUNT(*) AS n FROM run_diagnostics",
    "WHERE run_id = 'intent-invalid' AND reason_code = 'strategy_intent'")), 0)
})

# An interrupted attempt, its restart and a walk-forward: several durable runs.
# ledgr-test-profile: review
testthat::test_that("an interrupted attempt keeps no intent rows, its restart records every invoked reason once, and walk-forward test runs keep theirs", {
  ledgr_test_claim("LCL-0484", block = "LTB-0493", rule = "contract-strategy-outputs", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(so_intent_bars(8L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  old <- options(ledgr.test.intent.interrupt = TRUE)
  on.exit(options(old), add = TRUE)
  interrupting <- function(ctx, params) {
    n <- ctx$state$n + 1L
    if (n == 2L && isTRUE(getOption("ledgr.test.intent.interrupt", FALSE))) rlang::interrupt()
    list(targets = ctx$hold(), state_update = list(n = n), intent_reason = paste0("pulse_", n))
  }
  exp <- ledgr_experiment(snapshot, interrupting, opening = ledgr_opening(cash = 100000),
                          portfolio_state = list(n = 0L), cost_model = ledgr_cost_zero())
  got <- tryCatch(ledgr_run(exp, params = list(interrupt = TRUE), run_id = "intent-resume"),
                  interrupt = function(e) "interrupted")
  testthat::expect_identical(got, "interrupted")
  testthat::expect_identical(so_count(snapshot, paste("SELECT COUNT(*) AS n FROM run_diagnostics",
    "WHERE run_id = 'intent-resume' AND reason_code = 'strategy_intent'")), 0)
  options(ledgr.test.intent.interrupt = FALSE)
  restarted <- ledgr_run(exp, params = list(interrupt = TRUE), run_id = "intent-resume")
  on.exit(close(restarted), add = TRUE)
  rows <- so_intent_rows(restarted)
  testthat::expect_identical(unname(rows$reasons), paste0("pulse_", 1:8))
  testthat::expect_identical(rows$detail_json, rep("{}", 8L))
  testthat::expect_identical(anyDuplicated(rows$ts_utc), 0L)
  wf_exp <- ledgr_experiment(snapshot, function(ctx, params) {
    list(targets = ctx$flat(), intent_reason = paste0("candidate_", params$label))
  }, opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero())
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-07")),
                                  constructor = list(type_id = "explicit"))
  wf <- ledgr_walk_forward(wf_exp, grid = ledgr_strategy_grid(label = "only"), folds = folds,
                           selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L)
  on.exit(invisible(lapply(wf$test_runs, close)), add = TRUE)
  testthat::expect_identical(length(wf$test_runs), 1L)
  test_rows <- so_intent_rows(wf$test_runs[[1L]])
  testthat::expect_identical(test_rows$reasons, rep("candidate_only", 3L))
  testthat::expect_identical(test_rows$detail_json, rep("{}", 3L))
})

# Manual and scheduled runs and sweeps on two fixtures, and an interrupted
# scheduled attempt with its restart.
# ledgr-test-profile: review
testthat::test_that("scheduled skips keep the manual run's economics, dividends and stale or frozen valuation evidence, and a restart reproduces them", {
  ledgr_test_claim("LCL-0503", block = "LTB-0512", rule = "contract-execution-fold-core", kind = "reference",
    faults = c("batch_fault", "captured_row_duplicated", "clean_rule_ignores_marks", "context_lost_at_growth",
    "drop_hold", "fault_before_append", "mark_metadata", "marks_from_close", "skip_calls_strategy",
    "skip_evidence_dropped", "targets_wrong_refusal"))
  # AAA (dividend entitled on session 2, paid on 3) and BBB (no print on
  # sessions 3 and 4) are held from the opening.
  opening <- ledgr_opening(cash = 1000, positions = c(AAA = 1, BBB = 2), cost_basis = c(AAA = 10, BBB = 42))
  manual_strategy <- function(ctx, params) {
    if (!ctx$ts_utc %in% params$due) return(ctx$hold())
    ledgr_strategy_result(ctx$hold(), n = ctx$state$n + 1L, intent_reason = "rebalanced")
  }
  # The restart probe interrupts the first decision.
  scheduled_strategy <- function(ctx, params) {
    if (isTRUE(getOption("ledgr.test.schedule_interrupt")) && ctx$state$n == 0L) rlang::interrupt()
    ledgr_strategy_result(ctx$hold(), n = ctx$state$n + 1L, intent_reason = "rebalanced")
  }
  fixture <- history_fixture(strategy = manual_strategy, features = list(), opening = opening,
    dividend = c(2L, 3L), valuation_policy = ledgr_valuation_stale(1), portfolio_state = list(n = 0L))
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  # week_start waits for the first proved boundary, so the partial first week
  # has no decision and the second Monday is the only due pulse.
  due <- history_iso(fixture$axis[[6L]])
  manual <- ledgr_run(fixture$exp, params = list(due = due), run_id = "schedule-valuation-manual")
  scheduled_exp <- history_with_schedule(fixture$exp, ledgr_schedule_week_start(), strategy = scheduled_strategy)
  scheduled <- ledgr_run(scheduled_exp, params = list(due = due), run_id = "schedule-valuation-declared")
  on.exit(close(manual), add = TRUE)
  on.exit(close(scheduled), add = TRUE)
  old <- options(ledgr.test.schedule_interrupt = TRUE)
  on.exit(options(old), add = TRUE)
  got <- tryCatch(ledgr_run(scheduled_exp, params = list(due = due), run_id = "schedule-restart"),
                  interrupt = function(e) "interrupted")
  testthat::expect_identical(got, "interrupted")
  options(ledgr.test.schedule_interrupt = FALSE)
  restarted <- ledgr_run(scheduled_exp, params = list(due = due), run_id = "schedule-restart")
  on.exit(close(restarted), add = TRUE)

  opened <- ledgr:::ledgr_run_store_open(fixture$snapshot$db_path)
  on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
  rows <- function(table, run_id, order) {
    DBI::dbGetQuery(opened$con,
    sprintf("SELECT * EXCLUDE(run_id) FROM %s WHERE run_id = ? ORDER BY %s", table, order), params = list(run_id))
  }
  events <- function(run_id) {
    x <- rows("ledger_events", run_id, "event_seq")
    x[setdiff(names(x), "event_id")]
  }
  testthat::expect_identical(events(manual$run_id), events(scheduled$run_id))
  testthat::expect_identical(rows("equity_curve", manual$run_id, "ts_utc"), rows("equity_curve", scheduled$run_id, "ts_utc"))
  testthat::expect_identical(manual$status, scheduled$status)
  # The restarted attempt reproduces the uninterrupted run, down to its replayed lots.
  testthat::expect_identical(events(restarted$run_id), events(scheduled$run_id))
  testthat::expect_identical(rows("equity_curve", restarted$run_id, "ts_utc"), rows("equity_curve", scheduled$run_id, "ts_utc"))
  replay <- function(run_id) {
    ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(
    DBI::dbGetQuery(opened$con, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list(run_id)),
    c("AAA", "BBB", "CCC")), initial_cash = 1000)
  }
  testthat::expect_identical(replay(restarted$run_id)[c("positions", "lot_state")], replay(scheduled$run_id)[c("positions", "lot_state")])

  manual_valuation <- ledgr_valuation_summary(manual)
  testthat::expect_identical(ledgr_valuation_summary(scheduled), manual_valuation)
  testthat::expect_identical(manual_valuation$valuation_state, "frozen")
  testthat::expect_identical(manual_valuation$stale_instrument_sessions, 1L)
  testthat::expect_identical(manual_valuation$frozen_instrument_sessions, 1L)
  diagnostics <- DBI::dbGetQuery(opened$con, paste("SELECT ts_utc, instrument_id, stage, outcome, reason_code, quantity,",
    "mark_source FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq"), params = list(scheduled$run_id))
  skips <- diagnostics[diagnostics$reason_code == "scheduled_skip", , drop = FALSE]
  testthat::expect_identical(nrow(skips), 7L)
  so_expect_unique(skips, list(instrument_id = "", stage = "decision", outcome = "skipped"))
  marks <- diagnostics[diagnostics$stage == "valuation" & diagnostics$outcome == "marked", , drop = FALSE]
  testthat::expect_identical(marks$instrument_id, c("BBB", "BBB"))
  testthat::expect_identical(marks$mark_source, c("stale_close", "frozen_close"))
  testthat::expect_true(all(marks$reason_code == ""))
  testthat::expect_true(all(as.numeric(marks$quantity) != 0))
  testthat::expect_true(all(history_iso(marks$ts_utc) %in% history_iso(fixture$axis[-c(1L, 6L)])))

  selected <- c("valuation_state", "frozen_instrument_sessions", "max_frozen_equity_weight", "frozen_at_end_value")
  ids <- c(manual$run_id, scheduled$run_id)
  values <- function(x) stats::setNames(lapply(selected, function(nm) unname(x[[nm]][match(ids, x$run_id)])), selected)
  compared <- values(ledgr_run_compare(fixture$snapshot, run_ids = ids))
  testthat::expect_identical(values(ledgr_run_list(fixture$snapshot)), compared)
  for (nm in selected) testthat::expect_identical(compared[[nm]][[1L]], compared[[nm]][[2L]])
  testthat::expect_identical(compared$valuation_state, rep("frozen", 2L))
  testthat::expect_identical(compared$frozen_instrument_sessions, rep(1L, 2L))
  testthat::expect_gt(compared$max_frozen_equity_weight[[2L]], 0)
  grid <- ledgr_grid_named(one = list(strategy = list(due = due)))
  manual_sweep <- ledgr_sweep(fixture$exp, grid, seed = 3119L)
  scheduled_sweep <- ledgr_sweep(scheduled_exp, grid, seed = 3119L)
  for (nm in selected) {
    testthat::expect_identical(manual_sweep[[nm]], scheduled_sweep[[nm]])
    testthat::expect_identical(scheduled_sweep[[nm]], compared[[nm]][[2L]])
  }
  testthat::expect_true("WARNING: this result relies on declared valuation or terminal assumptions." %in%
                          utils::capture.output(print(scheduled)))
  testthat::expect_true("Valuation Evidence:" %in% utils::capture.output(summary(scheduled)))
  close(scheduled)
  reopened <- ledgr_run_open(fixture$snapshot, "schedule-valuation-declared")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(ledgr_valuation_summary(reopened), manual_valuation)

  stale <- history_fixture(strategy = manual_strategy, features = list(), opening = opening,
    valuation_policy = ledgr_valuation_stale(3), portfolio_state = list(n = 0L))
  on.exit(ledgr_snapshot_close(stale$snapshot), add = TRUE)
  stale_due <- history_iso(stale$axis[[6L]])
  stale_manual <- ledgr_run(stale$exp, params = list(due = stale_due), run_id = "schedule-stale-manual")
  stale_exp <- stale$exp
  stale_exp$strategy <- scheduled_strategy
  stale_scheduled <- ledgr_run(stale_exp, params = list(due = stale_due), run_id = "schedule-stale-declared")
  on.exit(close(stale_manual), add = TRUE)
  on.exit(close(stale_scheduled), add = TRUE)
  testthat::expect_identical(ledgr_valuation_summary(stale_scheduled), ledgr_valuation_summary(stale_manual))
  testthat::expect_identical(ledgr_valuation_summary(stale_scheduled)$valuation_state, "stale")
  stale_list <- ledgr_run_list(stale$snapshot)
  testthat::expect_identical(stale_list$valuation_state[match(c(stale_manual$run_id, stale_scheduled$run_id), stale_list$run_id)],
                             rep("stale", 2L))
  stale_grid <- ledgr_grid_named(one = list(strategy = list(due = stale_due)))
  testthat::expect_identical(ledgr_sweep(stale$exp, stale_grid, seed = 3119L)$valuation_state, "stale")
  testthat::expect_identical(ledgr_sweep(stale_exp, stale_grid, seed = 3119L)$valuation_state, "stale")
})

# Runs, sweeps and a walk-forward on two fixtures.
# ledgr-test-profile: review
testthat::test_that("a run and a sweep candidate compile the same schedule once before the fold, and a dense experiment refuses a schedule", {
  ledgr_test_claim("LCL-0495", block = "LTB-0504", rule = "contract-execution-fold-core", kind = "invariant",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold",
    "fault_before_append", "targets_wrong_refusal", "wrong_origin"))
  calls <- list()
  original <- ledgr:::ledgr_compile_strategy_schedule
  testthat::local_mocked_bindings(ledgr_compile_strategy_schedule = function(declaration, strategy_params, sessions, pulses_posix) {
    out <- original(declaration, strategy_params, sessions, pulses_posix)
    calls[[length(calls) + 1L]] <<- out$decision_due
    out
  }, .package = "ledgr")
  strategy <- function(ctx, params) ctx$hold()
  one <- ledgr_grid_named(one = list(strategy = list()))
  fixture <- history_fixture(strategy = strategy, features = list(), schedule = ledgr_schedule_week_start())
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  run <- ledgr_run(fixture$exp, run_id = "schedule-run")
  reopened_run <- ledgr_run_open(fixture$snapshot, "schedule-run")
  on.exit(close(reopened_run), add = TRUE)
  sweep <- ledgr_sweep(fixture$exp, one)
  testthat::expect_s3_class(run, "ledgr_run")
  testthat::expect_identical(unclass(ledgr:::ledgr_schedule_validate(reopened_run$config$strategy_schedule)),
                             unclass(ledgr:::ledgr_schedule_validate(run$config$strategy_schedule)))
  testthat::expect_identical(sweep$status, "DONE")
  testthat::expect_length(calls, 2L)
  testthat::expect_identical(calls[[1L]], calls[[2L]])
  testthat::expect_identical(run$config$strategy_schedule, unclass(ledgr_schedule_week_start()))

  plain_exp <- history_fixture(strategy = strategy, features = list())$exp
  on.exit(ledgr_snapshot_close(plain_exp$snapshot), add = TRUE)
  plain_run <- ledgr_run(plain_exp, run_id = "plain-run")
  testthat::expect_null(plain_run$config$strategy_schedule)
  testthat::expect_false("strategy_schedule" %in% names(plain_run$config))
  testthat::expect_false("decision_due" %in% names(run$config))
  testthat::expect_false(identical(ledgr:::config_hash(run$config), ledgr:::config_hash(plain_run$config)))
  year_exp <- history_with_schedule(fixture$exp, ledgr_schedule_year_start())
  testthat::expect_error(ledgr_run(year_exp, run_id = "schedule-year-run"), class = "ledgr_schedule_no_decision")
  year_sweep <- ledgr_sweep(year_exp, one)
  testthat::expect_identical(year_sweep$status, "FAILED")
  testthat::expect_match(year_sweep$error_class, "ledgr_schedule_no_decision", fixed = TRUE)
  testthat::expect_identical(ledgr_candidate(sweep, "one")$sweep_meta$strategy_schedule, unclass(ledgr_schedule_week_start()))
  config_with <- function(declaration) {
    out <- run$config
    out$strategy_schedule <- declaration
    ledgr:::config_hash(out)
  }
  testthat::expect_false(identical(config_with(unclass(ledgr_schedule_dates(fixture$days[[2L]]))),
                                   config_with(unclass(ledgr_schedule_dates(fixture$days[[3L]])))))
  testthat::expect_false(identical(config_with(unclass(ledgr_schedule_from_param("when"))),
                                   config_with(unclass(ledgr_schedule_from_param("rebalance_when")))))
  # A window compiles the schedule on its own sessions, in run and sweep alike.
  window <- ledgr:::ledgr_experiment_window(fixture$exp, fixture$days[[6L]], fixture$days[[8L]])
  window_run <- ledgr:::ledgr_run_window(fixture$exp, window = window, run_id = "schedule-window-run")
  on.exit(close(window_run), add = TRUE)
  testthat::expect_identical(ledgr:::ledgr_sweep_window(fixture$exp, one, window = window)$status, "DONE")
  testthat::expect_identical(calls[5:6], list(c(TRUE, FALSE, FALSE), c(TRUE, FALSE, FALSE)))
  plain_candidate <- ledgr_candidate(ledgr_sweep(plain_exp, one), "one")
  testthat::expect_false(any(c("strategy_schedule", "strategy_schedule_hash") %in% names(plain_candidate$sweep_meta)))
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold(fixture$days[[1L]], fixture$days[[4L]], fixture$days[[5L]],
    fixture$days[[8L]], fold_seq = 1L)), constructor = list(type_id = "explicit"))
  walk_forward <- suppressWarnings(ledgr_walk_forward(fixture$exp, one, folds,
    selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L))
  on.exit(lapply(walk_forward$test_runs, close), add = TRUE)
  testthat::expect_s3_class(walk_forward, "ledgr_walk_forward_results")
  # The compiler has one call site in each runner and none in a fold stage.
  count_calls <- function(source) lengths(regmatches(source, gregexpr("ledgr_compile_strategy_schedule", source, fixed = TRUE)))
  testthat::expect_identical(count_calls(paste(deparse(body(ledgr:::ledgr_run_fold_impl)), collapse = "\n")), 1L)
  testthat::expect_identical(count_calls(paste(deparse(body(ledgr:::ledgr_sweep_candidate_execution)), collapse = "\n")), 1L)
  for (stage in c("ledgr_fold_envelope_plain", "p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit")) {
    testthat::expect_identical(count_calls(ledgr_test_candidate_source(stage)), 0L, info = stage)
  }
  dense <- history_dense_snapshot()
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  testthat::expect_error(ledgr_experiment(dense, strategy, opening = ledgr_opening(cash = 100000),
    schedule = ledgr_schedule_month_start(), cost_model = ledgr_cost_zero()), class = "ledgr_schedule_sessions_required")
})

# Five durable runs on one fixture under the stage probe.
# ledgr-test-profile: review
testthat::test_that("a scheduled skip bypasses only the decision and plan stages while every pulse is valued, applied and committed", {
  ledgr_test_claim("LCL-0496", block = "LTB-0505", rule = "contract-execution-fold-core", kind = "invariant",
    faults = c("batch_fault", "clean_rule_ignores_marks", "fault_before_append", "reasons_not_defaulted",
    "skip_calls_strategy", "targets_wrong_refusal"))
  # The five stage closures are wrapped (P2's exit carries `skip`), P3 is
  # marked after its actionable set, and the planner and the history view are
  # counted.
  counts <- new.env(parent = emptyenv())
  counts$history_view <- 0L
  counts$strategy <- 0L
  planner_pulses <- integer()
  original_reader <- ledgr:::ledgr_history_substrate_fold_reader
  original_planner <- ledgr:::ledgr_plan_pulse
  stage_wrap <- list(p1_value = list(), p2_decide = list(), p3_plan = list(), p4_apply = list(), p5_commit = list())
  rec <- ledgr_test_fold_probe(wrap = stage_wrap, mark = list(list(id = "actionable", where = "p3_plan",
    after = quote(actionable <- which(abs(tq - pos) > act_tol)), observe = "actionable")))
  testthat::local_mocked_bindings(
    ledgr_history_substrate_fold_reader = function(...) {
      reader <- original_reader(...)
      original_view <- reader$view
      reader$view <- function(...) {
        counts$history_view <- counts$history_view + 1L
        original_view(...)
      }
      reader
    },
    ledgr_plan_pulse = function(...) {
      marks <- ledgr_test_probe_events(rec, "actionable", "mark")
      planner_pulses <<- c(planner_pulses, marks[[length(marks)]]$i)
      original_planner(...)
    },
    .package = "ledgr")
  strategy <- function(ctx, params) {
    counts$strategy <- counts$strategy + 1L
    ledgr_strategy_result(ctx$hold(), n = ctx$state$n + 1L, intent_reason = "rebalanced")
  }
  fixture <- history_fixture(strategy = strategy, features = list(), schedule = ledgr_schedule_week_start(),
                                  portfolio_state = list(n = 0L))
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  run <- ledgr_run(fixture$exp, run_id = "scheduled-stage-gate")
  on.exit(close(run), add = TRUE)
  info <- ledgr_run_info(fixture$snapshot, run$run_id)
  enters <- function(stage) length(ledgr_test_probe_events(rec, stage, "enter"))
  p2_exits <- ledgr_test_probe_events(rec, "p2_decide", "exit")
  skip_pulses <- vapply(Filter(function(ev) isTRUE(ev$value$skip), p2_exits), function(ev) ev$i, integer(1))
  decided_exits <- Filter(function(ev) !isTRUE(ev$value$skip) && !isTRUE(ev$value$stop), p2_exits)
  marks <- ledgr_test_probe_events(rec, "actionable", "mark")
  ledgr_test_probe_check(rec, fired = c(names(stage_wrap), "actionable"))
  for (stage in c("p1_value", "p4_apply", "p5_commit")) testthat::expect_identical(enters(stage), info$pulse_count, info = stage)
  testthat::expect_identical(counts$strategy, info$decision_pulse_count)
  testthat::expect_identical(length(decided_exits), info$decision_pulse_count)
  testthat::expect_identical(counts$history_view, info$decision_pulse_count)
  testthat::expect_identical(length(skip_pulses), info$scheduled_skip_count)
  testthat::expect_gt(info$decision_pulse_count, 0L)
  testthat::expect_gt(info$scheduled_skip_count, 0L)
  # P3 records the actionable set on every pulse; no skip pulse is planned.
  testthat::expect_identical(vapply(marks, function(ev) ev$i, integer(1)), seq_len(info$pulse_count))
  testthat::expect_true(all(lengths(lapply(marks[skip_pulses], function(ev) ev$observed$actionable)) == 0L))
  testthat::expect_length(intersect(planner_pulses, skip_pulses), 0L)
  # The hold strategy never plans: the planner counter stays silent.
  testthat::expect_length(planner_pulses, 0L)
  testthat::expect_identical(info$decision_pulse_count + info$scheduled_skip_count, info$pulse_count)
  con <- get_connection(fixture$snapshot)
  skips <- DBI::dbGetQuery(con, paste("SELECT ts_utc, instrument_id, stage, outcome, reasons, detail_json FROM run_diagnostics",
    "WHERE run_id = ? AND reason_code = 'scheduled_skip' ORDER BY diagnostic_seq"), params = list(run$run_id))
  testthat::expect_identical(nrow(skips), info$scheduled_skip_count)
  so_expect_unique(skips, list(instrument_id = "", stage = "decision", outcome = "skipped", reasons = "scheduled_skip", detail_json = "{}"))
  decisions <- DBI::dbGetQuery(con, paste("SELECT ts_utc, reason_code FROM run_diagnostics WHERE run_id = ?",
    "AND stage = 'decision' ORDER BY diagnostic_seq"), params = list(run$run_id))
  key <- function(ts) vapply(ts, ledgr:::ledgr_normalize_ts_utc, character(1))
  at_skips <- decisions[key(decisions$ts_utc) %in% key(skips$ts_utc), , drop = FALSE]
  testthat::expect_identical(nrow(at_skips), info$scheduled_skip_count)
  testthat::expect_identical(unique(at_skips$reason_code), "scheduled_skip")
  reconciled <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM run_diagnostics WHERE run_id = ? AND stage = 'reconciliation'",
                                params = list(run$run_id))$n[[1L]]
  testthat::expect_identical(as.integer(reconciled), info$pulse_count)
  # No due pulse: a flat run refuses; opening or carried positions still run.
  year_exp <- history_with_schedule(fixture$exp, ledgr_schedule_year_start())
  testthat::expect_error(ledgr_run(year_exp, run_id = "scheduled-zero-flat"), class = "ledgr_schedule_no_decision")
  year_exp$opening$positions <- c(AAA = 1)
  year_exp$opening$cost_basis <- c(AAA = 100)
  opened_run <- ledgr_run(year_exp, run_id = "scheduled-zero-opening")
  on.exit(close(opened_run), add = TRUE)
  opened_info <- ledgr_run_info(fixture$snapshot, opened_run$run_id)
  testthat::expect_identical(opened_info$decision_pulse_count, 0L)
  testthat::expect_identical(opened_info$scheduled_skip_count, opened_info$pulse_count)
  close(ledgr_run(year_exp, run_id = "scheduled-zero-carried"))
  carried <- ledgr_run(year_exp, run_id = "scheduled-zero-carried")
  on.exit(close(carried), add = TRUE)
  carried_info <- ledgr_run_info(fixture$snapshot, carried$run_id)
  testthat::expect_identical(carried_info$status, "DONE")
  testthat::expect_identical(carried_info$decision_pulse_count, 0L)
  testthat::expect_identical(carried_info$scheduled_skip_count, opened_info$scheduled_skip_count)
})

# Sweeps on one to three workers, saved sweeps, promotion and walk-forward.
# ledgr-test-profile: review
testthat::test_that("saved sweeps, reproduction keys, promotion, walk-forward and workers keep authored and resolved schedule identity without a compiled mask", {
  ledgr_test_claim("LCL-0499", block = "LTB-0508", rule = "contract-execution-identity", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "control_unrelated",
    "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "skip_calls_strategy",
    "targets_wrong_refusal", "worker_capacity_lowered", "wrong_origin"))
  ledgr_test_skip_workers_in_coverage()
  inner <- function(ctx, params) {
    target <- ctx$flat()
    target["AAA"] <- params$qty
    target
  }
  opening <- ledgr_opening(cash = 1000, positions = c(AAA = 1), cost_basis = c(AAA = 11))
  fixture <- history_fixture(strategy = inner, schedule = ledgr_schedule_from_param("when"), features = list(),
                                  opening = opening)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  grid <- ledgr_grid_named(month = list(strategy = list(when = "month_start", qty = 2)),
                           week = list(strategy = list(when = "week_start", qty = 2)))
  captured_tasks <- list()
  original_eval <- ledgr:::ledgr_sweep_eval_candidate_task
  testthat::local_mocked_bindings(ledgr_sweep_eval_candidate_task = function(task, stop_on_error = FALSE) {
    captured_tasks[[length(captured_tasks) + 1L]] <<- task
    original_eval(task, stop_on_error = stop_on_error)
  }, .package = "ledgr")
  sweeps <- lapply(1:3, function(workers) ledgr_sweep(fixture$exp, grid, seed = 91L, workers = workers))
  reference <- sweeps[[1L]]
  for (sweep in sweeps[-1L]) so_expect_fields(sweep, reference[c("status", "final_equity", "provenance")])
  testthat::expect_identical(names(reference), c("candidate_id", "candidate_row", "status", "completion_json",
    "stop_reason", "affected_instrument_ids", "valuation_state", "frozen_instrument_sessions", "max_frozen_equity_weight",
    "frozen_at_end_value", "assumed_terminal_outcomes", "final_equity", "total_return", "annualized_return", "volatility",
    "sharpe_ratio", "max_drawdown", "n_trades", "win_rate", "avg_trade", "time_in_market", "execution_seed", "error_class",
    "error_msg", "params", "feature_params", "warnings", "diagnostics", "feature_fingerprints", "risk_chain_hash",
    "provenance", "t_engine", "t_results", "t_fills_extract"))
  provenance <- reference$provenance
  testthat::expect_identical(vapply(provenance, `[[`, character(1), "provenance_version"), rep("ledgr_provenance_v2", 2L))
  testthat::expect_identical(provenance[[1L]]$strategy_schedule, provenance[[2L]]$strategy_schedule)
  testthat::expect_false(identical(provenance[[1L]]$resolved_schedule_hash, provenance[[2L]]$resolved_schedule_hash))
  # The sequential sweep's two tasks carry the declaration, never a mask.
  testthat::expect_length(captured_tasks, 2L)
  testthat::expect_true(all(vapply(captured_tasks, function(task) {
    identical(ledgr:::ledgr_strategy_schedule_hash(
    ledgr:::ledgr_strategy_schedule_declaration(task$exp$strategy)), provenance[[1L]]$schedule_hash)
  }, logical(1))))
  nested_names <- function(x) if (is.list(x)) c(names(x), unlist(lapply(x, nested_names), use.names = FALSE)) else character()
  transported <- unique(unlist(lapply(captured_tasks, nested_names), use.names = FALSE))
  testthat::expect_length(grep("decision|verdict|mask|due", transported, ignore.case = TRUE, value = TRUE), 0L)
  worker_source <- paste(deparse(body(ledgr:::ledgr_sweep_candidate_execution)), collapse = "\n")
  testthat::expect_equal(lengths(regmatches(worker_source, gregexpr("ledgr_compile_strategy_schedule", worker_source, fixed = TRUE))), 1L)

  ledgr_sweep_save(reference, fixture$snapshot, sweep_id = "scheduled-sweep")
  reopened <- ledgr_sweep_open(fixture$snapshot, "scheduled-sweep")
  testthat::expect_identical(ledgr:::ledgr_strategy_schedule_hash(attr(reopened, "strategy_schedule")),
                             ledgr:::ledgr_strategy_schedule_hash(attr(reference, "strategy_schedule")))
  testthat::expect_identical(vapply(reopened$provenance, `[[`, character(1), "resolved_schedule_hash"),
                             vapply(reference$provenance, `[[`, character(1), "resolved_schedule_hash"))
  in_memory <- ledgr_candidate(reference, "week")
  durable <- ledgr_candidate(reopened, "week")
  in_memory_key <- ledgr_candidate_reproduction_key(in_memory)
  durable_key <- ledgr_candidate_reproduction_key(durable)
  testthat::expect_identical(in_memory_key$strategy_schedule[c("schedule_hash", "resolved_schedule_hash")],
                             durable_key$strategy_schedule[c("schedule_hash", "resolved_schedule_hash")])
  testthat::expect_identical(in_memory_key$reproduction_key_version, "ledgr_candidate_reproduction_key_v2")
  testthat::expect_identical(in_memory_key$strategy_schedule$resolved_schedule$type_id, "week_start")
  old_candidate <- in_memory
  old_candidate$provenance$provenance_version <- "ledgr_provenance_v1"
  testthat::expect_error(ledgr_candidate_reproduction_key(old_candidate), class = "ledgr_sweep_schema_incompatible")
  unscheduled_exp <- fixture$exp
  unscheduled_exp$strategy <- inner
  unscheduled <- ledgr_sweep(unscheduled_exp, ledgr_grid_named(one = list(strategy = list(qty = 2))), seed = 91L)
  unscheduled_candidate <- ledgr_candidate(unscheduled, "one")
  testthat::expect_false("strategy_schedule" %in% names(unscheduled_candidate$provenance))
  testthat::expect_false("strategy_schedule" %in% names(ledgr_candidate_reproduction_key(unscheduled_candidate)))
  testthat::expect_false("strategy_schedule" %in% names(attr(unscheduled, "execution_assumptions")))

  mixed_grid <- ledgr_grid_named(valid = list(strategy = list(when = "week_start", qty = 2)),
                                 invalid = list(strategy = list(when = "fortnight", qty = 3)))
  mixed <- testthat::expect_no_error(ledgr_sweep(fixture$exp, mixed_grid, seed = 91L, stop_on_error = FALSE))
  testthat::expect_identical(mixed$status, c("DONE", "FAILED"))
  testthat::expect_match(mixed$error_class[[2L]], "ledgr_schedule_param_unresolved", fixed = TRUE)
  ledgr_sweep_save(mixed, fixture$snapshot, sweep_id = "scheduled-failed-sweep")
  mixed_reopened <- ledgr_sweep_open(fixture$snapshot, "scheduled-failed-sweep")
  so_expect_fields(mixed_reopened, list(status = mixed$status, error_class = mixed$error_class))
  other_failure <- mixed
  other_failure$error_class[[2L]] <- "ledgr_strategy_error"
  ledgr_sweep_save(other_failure, fixture$snapshot, sweep_id = "scheduled-other-failure-sweep")
  other_reopened <- ledgr_sweep_open(fixture$snapshot, "scheduled-other-failure-sweep")
  testthat::expect_identical(other_reopened$error_class, other_failure$error_class)
  testthat::expect_identical(other_reopened$provenance[[2L]]$schedule_hash, other_failure$provenance[[2L]]$schedule_hash)
  # A failed candidate whose authored parameter would now resolve no longer
  # matches its stored resolution.
  authored_only <- mixed
  authored_only$params[[2L]]$when <- "week_start"
  ledgr_sweep_save(authored_only, fixture$snapshot, sweep_id = "scheduled-resolvable-authored-only-sweep")
  testthat::expect_error(ledgr_sweep_open(fixture$snapshot, "scheduled-resolvable-authored-only-sweep"),
                         class = "ledgr_schedule_identity_mismatch")

  promoted_a <- testthat::expect_no_warning(ledgr_promote(fixture$exp, in_memory, "scheduled-promote-a"))
  promoted_b <- testthat::expect_no_warning(ledgr_promote(fixture$exp, durable, "scheduled-promote-b"))
  on.exit(close(promoted_a), add = TRUE)
  on.exit(close(promoted_b), add = TRUE)
  testthat::expect_identical(promoted_a$config$strategy_schedule, promoted_b$config$strategy_schedule)
  testthat::expect_identical(ledgr_run_fills(promoted_a), ledgr_run_fills(promoted_b))
  context <- ledgr_promotion_context(promoted_b)
  testthat::expect_identical(context$promotion_context_version, "ledgr_promotion_v3")
  testthat::expect_identical(context$source_sweep$schedule_hash, provenance[[1L]]$schedule_hash)
  week_exp <- history_with_schedule(fixture$exp, ledgr_schedule_week_start(), strategy = inner)
  month_exp <- history_with_schedule(fixture$exp, ledgr_schedule_month_start(), strategy = inner)
  fixed_grid <- ledgr_grid_named(one = list(strategy = list(qty = 2)))
  testthat::expect_warning(scheduled_into_plain <- ledgr_promote(unscheduled_exp, in_memory, "scheduled-into-plain"),
                           "schedule_hash", class = "ledgr_promote_identity_mismatch")
  on.exit(close(scheduled_into_plain), add = TRUE)
  testthat::expect_warning(plain_into_scheduled <- ledgr_promote(week_exp, unscheduled_candidate, "plain-into-scheduled"),
                           "schedule_hash", class = "ledgr_promote_identity_mismatch")
  on.exit(close(plain_into_scheduled), add = TRUE)
  testthat::expect_identical(ledgr_promotion_context(scheduled_into_plain)$identity_check$mismatched, "schedule_hash")
  testthat::expect_identical(ledgr_promotion_context(plain_into_scheduled)$identity_check$mismatched, "schedule_hash")

  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold(fixture$days[[1L]], fixture$days[[4L]], fixture$days[[5L]],
    fixture$days[[8L]], fold_seq = 1L)), constructor = list(type_id = "explicit"))
  walk <- function(exp, grid) {
    suppressWarnings(ledgr_walk_forward(exp, grid, folds,
    selection_rule = ledgr_rule_argmax("annualized_return"), seed = 91L))
  }
  walk_week <- walk(week_exp, fixed_grid)
  walk_month <- walk(month_exp, fixed_grid)
  walk_mixed <- testthat::expect_no_error(walk(fixture$exp, mixed_grid))
  on.exit(lapply(c(walk_week$test_runs, walk_month$test_runs, walk_mixed$test_runs), close), add = TRUE)
  testthat::expect_setequal(unique(walk_mixed$scores$status[walk_mixed$scores$window == "train"]), c("DONE", "FAILED"))
  testthat::expect_false(identical(walk_week$scores$candidate_key, walk_month$scores$candidate_key))
  for (window in c("train", "test")) {
    testthat::expect_false(identical(walk_week$scores$candidate_key[walk_week$scores$window == window],
                                     walk_month$scores$candidate_key[walk_month$scores$window == window]))
  }
  wf_candidate <- ledgr_candidate(walk_week, fold_seq = 1L)
  month_wf_candidate <- ledgr_candidate(walk_month, fold_seq = 1L)
  testthat::expect_identical(wf_candidate$provenance$provenance_version, "ledgr_walk_forward_candidate_v2")
  testthat::expect_identical(wf_candidate$provenance$resolved_schedule$type_id, "week_start")
  testthat::expect_identical(wf_candidate$provenance$strategy_hash, month_wf_candidate$provenance$strategy_hash)
  testthat::expect_false(identical(wf_candidate$provenance$schedule_hash, month_wf_candidate$provenance$schedule_hash))
  testthat::expect_false(identical(ledgr_candidate_reproduction_key(wf_candidate)$strategy_schedule$schedule_hash,
                                   ledgr_candidate_reproduction_key(month_wf_candidate)$strategy_schedule$schedule_hash))
  testthat::expect_warning(fixed_mismatch <- ledgr_promote(month_exp, wf_candidate, "fixed-schedule-mismatch"),
                           "schedule_hash", class = "ledgr_promote_identity_mismatch")
  on.exit(close(fixed_mismatch), add = TRUE)
  old_session_meta <- list(status = "DONE", walk_forward_schema_version = ledgr:::ledgr_walk_forward_schema_version,
    candidate_schema_version = "v1", identity_rule_version = ledgr:::ledgr_identity_rule_version)
  testthat::expect_error(ledgr:::ledgr_walk_forward_parse_session_meta(as.character(canonical_json(old_session_meta))),
                         "required v2", class = "ledgr_walk_forward_invalid_session")

  # A tampered parent or candidate schedule hash, an older schema and an older
  # candidate provenance version refuse on reopen.
  con <- get_connection(fixture$snapshot)
  tamper <- function(table, column, where, edit) {
    stored <- DBI::dbGetQuery(con, sprintf("SELECT %s AS v FROM %s WHERE %s", column, table, where))$v[[1L]]
    DBI::dbExecute(con, sprintf("UPDATE %s SET %s = ? WHERE %s", table, column, where),
                   params = list(as.character(canonical_json(edit(ledgr:::ledgr_json_read_nested(stored))))))
    testthat::expect_error(ledgr_sweep_open(fixture$snapshot, "scheduled-sweep"), class = "ledgr_schedule_identity_mismatch")
    DBI::dbExecute(con, sprintf("UPDATE %s SET %s = ? WHERE %s", table, column, where), params = list(stored))
  }
  tamper("sweeps", "execution_assumptions_json", "sweep_id = 'scheduled-sweep'",
         function(x) {
           x$schedule_hash <- paste0("bad-", x$schedule_hash)
           x
         })
  tamper("sweep_candidates", "provenance_json", "sweep_id = 'scheduled-sweep' AND candidate_id = 'week'",
         function(x) {
           x$resolved_schedule_hash <- paste0("bad-", x$resolved_schedule_hash)
           x
         })
  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 5 WHERE sweep_id = 'scheduled-sweep'")
  testthat::expect_error(ledgr_sweep_open(fixture$snapshot, "scheduled-sweep"),
    "Saved sweep schema version 5 is not current; required 6.", class = "ledgr_sweep_schema_incompatible", fixed = TRUE)
  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 6 WHERE sweep_id = 'scheduled-sweep'")
  stored <- DBI::dbGetQuery(con, paste("SELECT candidate_id, provenance_json FROM sweep_candidates",
                                       "WHERE sweep_id = 'scheduled-sweep' ORDER BY candidate_row"))
  for (i in seq_len(nrow(stored))) {
    old_provenance <- ledgr:::ledgr_json_read_nested(stored$provenance_json[[i]])
    old_provenance$provenance_version <- "ledgr_provenance_v1"
    DBI::dbExecute(con, "UPDATE sweep_candidates SET provenance_json = ? WHERE sweep_id = 'scheduled-sweep' AND candidate_id = ?",
                   params = list(as.character(canonical_json(old_provenance)), stored$candidate_id[[i]]))
  }
  testthat::expect_error(ledgr_sweep_open(fixture$snapshot, "scheduled-sweep"),
    "Saved sweep candidate provenance version ledgr_provenance_v1 is not current; required ledgr_provenance_v2.",
    class = "ledgr_sweep_schema_incompatible", fixed = TRUE)

  # A weekday schedule (one decision in each of two weeks) and a month-day
  # schedule travel through the same carriers: run, two-worker retained
  # returns, recovery, saved sweep, promotion and walk-forward.
  alternating <- function(ctx, params) {
    decision_n <- ctx$state$decision_n + 1L
    target <- ctx$flat()
    target["AAA"] <- if (decision_n %% 2L == 1L) params$qty else 0
    ledgr_strategy_result(target, decision_n = decision_n)
  }
  monday_exp <- ledgr_experiment(fixture$snapshot, alternating, universe = ledgr_universe_members("u"), features = list(),
    valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(), opening = opening,
    history_policy = ledgr_history_policy(), corporate_action_policy = ledgr_corporate_actions_research(),
    schedule = ledgr_schedule_weekday("monday"), portfolio_state = list(decision_n = 0L))
  monday_run <- ledgr_run(monday_exp, params = list(qty = 2), seed = 3115L, run_id = "calendar-run")
  on.exit(close(monday_run), add = TRUE)
  monday_sweep <- ledgr_sweep(monday_exp, fixed_grid, seed = 3115L, workers = 2L,
                              retain = ledgr_sweep_retention(returns = "completed"))
  monday_candidate <- ledgr_candidate(monday_sweep, "one")
  run_info <- ledgr_run_info(fixture$snapshot, monday_run$run_id)
  testthat::expect_identical(run_info$strategy_schedule$type_id, "weekday")
  testthat::expect_identical(run_info$strategy_schedule$args$day, "monday")
  testthat::expect_identical(monday_candidate$provenance$resolved_schedule, run_info$strategy_schedule)
  testthat::expect_identical(monday_candidate$provenance$resolved_schedule_hash, run_info$schedule_hash)
  run_equity <- ledgr_results(monday_run, "equity")
  sweep_equity <- ledgr_sweep_returns(monday_sweep)
  so_expect_fields(sweep_equity, list(ts_utc = run_equity$ts_utc, equity = run_equity$equity))
  testthat::expect_equal(monday_sweep$final_equity[[1L]], run_equity$equity[[nrow(run_equity)]])
  testthat::expect_identical(c(run_info$decision_pulse_count, run_info$scheduled_skip_count), c(2L, 6L))
  recovered <- ledgr_run_strategy(fixture$snapshot, monday_run$run_id, trust = TRUE)
  testthat::expect_identical(unclass(ledgr:::ledgr_schedule_validate(recovered$strategy_schedule)),
                             unclass(ledgr_schedule_weekday("monday")))
  ledgr_sweep_save(monday_sweep, fixture$snapshot, sweep_id = "calendar-sweep")
  monday_reopened <- ledgr_candidate(ledgr_sweep_open(fixture$snapshot, "calendar-sweep"), "one")
  testthat::expect_identical(unclass(ledgr:::ledgr_schedule_validate(monday_reopened$provenance$strategy_schedule)),
                             unclass(ledgr:::ledgr_schedule_validate(monday_candidate$provenance$strategy_schedule)))
  testthat::expect_identical(
    ledgr_candidate_reproduction_key(monday_reopened)$strategy_schedule[c("schedule_hash", "resolved_schedule_hash")],
    ledgr_candidate_reproduction_key(monday_candidate)$strategy_schedule[c("schedule_hash", "resolved_schedule_hash")])
  monday_promoted <- testthat::expect_no_warning(ledgr_promote(monday_exp, monday_reopened, "calendar-promoted"))
  on.exit(close(monday_promoted), add = TRUE)
  testthat::expect_identical(ledgr_run_info(fixture$snapshot, monday_promoted$run_id)$strategy_schedule,
                             run_info$strategy_schedule)
  month_day <- ledgr_candidate(walk(history_with_schedule(monday_exp, ledgr_schedule_month_day(4L), strategy = alternating),
                                    fixed_grid), fold_seq = 1L)
  testthat::expect_identical(month_day$provenance$resolved_schedule$type_id, "month_day")
  testthat::expect_identical(month_day$provenance$resolved_schedule$args$day, 4L)
  testthat::expect_identical(month_day$provenance$resolved_schedule_hash,
                             ledgr:::ledgr_strategy_schedule_hash(month_day$provenance$resolved_schedule))
  testthat::expect_identical(month_day$provenance$schedule_hash, ledgr:::ledgr_strategy_schedule_hash(ledgr_schedule_month_day(4L)))
  testthat::expect_identical(ledgr_candidate_reproduction_key(month_day)$strategy_schedule$resolved_schedule$args$day, 4L)
})

# About ten runs, a sweep and a promotion on three snapshots.
# ledgr-test-profile: review
testthat::test_that("runs persist sizing evidence and intent in typed columns, edited targets fall back to one raw notice, and summaries keep requested and post-guard value apart", {
  ledgr_test_claim("LCL-0530", block = "LTB-0540", rule = "contract-strategy-outputs", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short", "drop_hold",
    "fault_before_append", "fill_price_ulp", "marks_from_close", "raw_notice_with_evidence", "reused_lookup",
    "sizing_intent_dropped", "sizing_rows_after_decisions", "sizing_skip_recorded", "sizing_stale_not_detected",
    "targets_wrong_refusal", "worker_capacity_lowered"))
  # AAA at 30, BBB at 200 and CCC at 10 on four days.
  bars <- do.call(rbind, lapply(as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3, function(ts) {
    data.frame(ts_utc = ts, instrument_id = c("AAA", "BBB", "CCC"), open = c(30, 200, 10), high = c(30, 200, 10),
               low = c(30, 200, 10), close = c(30, 200, 10), volume = 1000)
  }))
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB", "CCC"), currency = "USD"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  run_of <- function(strategy, run_id, opening = ledgr_opening(cash = 100)) {
    ledgr_run(ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr_cost_zero()), run_id = run_id)
  }
  sizing_rows <- function(bt) {
    d <- ledgr_results(bt, "diagnostics")
    d[d$stage == "sizing", , drop = FALSE]
  }
  strategy <- function(ctx, params) {
    target <- ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.1, CCC = 0), capital_base = "total_equity")
    ledgr_strategy_result(target, intent_reason = "rebalanced")
  }
  opening <- ledgr_opening(cash = 100, positions = c(CCC = 1), cost_basis = c(CCC = 10))
  experiment <- ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr_cost_zero())
  bt <- ledgr_run(experiment, run_id = "sizing-evidence")
  on.exit(close(bt), add = TRUE)
  diagnostics <- ledgr_results(bt, "diagnostics")
  rows <- sizing_rows(bt)
  first <- rows[as.numeric(rows$ts_utc) == min(as.numeric(rows$ts_utc)), , drop = FALSE]
  first <- first[match(c("AAA", "BBB", "CCC"), first$instrument_id), , drop = FALSE]
  testthat::expect_identical(first$reason_code, c("sizing_rounded", "sizing_rounded_to_zero_addition", "sizing_liquidation"))
  # Equity 110: half in AAA at 30, a tenth in BBB at 200, CCC to zero.
  testthat::expect_equal(first$target_before_risk, c(55 / 30, 11 / 200, 0))
  testthat::expect_equal(first$target, c(55 / 30, 11 / 200, 0))
  testthat::expect_identical(first$quantity, c(1, 0, 0))
  testthat::expect_identical(first$price, c(30, 200, 10))
  testthat::expect_identical(first$position_before, c(0, 0, 1))
  testthat::expect_identical(first$reasons, rep("rebalanced", 3L))
  testthat::expect_identical(first$detail_json, rep("{}", 3L))
  intent <- diagnostics[diagnostics$reason_code == "strategy_intent", , drop = FALSE]
  testthat::expect_identical(intent$reasons, rep("rebalanced", 4L))
  testthat::expect_identical(intent$detail_json, rep("{}", 4L))
  testthat::expect_identical(ledgr_run_explain(bt, "AAA")$intent_reason, rep("rebalanced", 4L))
  summary_value <- ledgr:::ledgr_run_sizing_summary(bt)
  testthat::expect_true(summary_value$available)
  so_expect_fields(summary_value,
                             list(evidenced_decisions = 4L, unavailable_decisions = 0L, rounded_to_zero_instructions = 4L))
  # Rounded 30 of post-guard 55 + 11 on every decision.
  for (nm in c("pooled_coverage", "minimum_decision_coverage", "last_decision_coverage")) {
    testthat::expect_equal(summary_value[[nm]], 30 / 66, info = nm)
  }
  testthat::expect_identical(summary_value$currency, "USD")
  testthat::expect_match(summary_value$decision_clock, "decision mark", fixed = TRUE)
  printed <- capture.output(summary(bt))
  testthat::expect_true(any(grepl("Decision-exposure diagnostics", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Final actual invested exposure", printed, fixed = TRUE)))
  testthat::expect_false(any(grepl("intent_reason", rows$detail_json, fixed = TRUE)))
  sweep <- ledgr_sweep(experiment, ledgr_grid_named(one = list(strategy = list())), seed = 1L)
  testthat::expect_false(any(vapply(sweep$diagnostics, function(x) !is.null(x) && any(x$stage == "sizing"), logical(1L))))
  testthat::expect_false("sizing_coverage" %in% names(sweep))
  promoted <- ledgr_promote(experiment, ledgr_candidate(sweep, "one"), run_id = "sizing-evidence-promoted")
  on.exit(close(promoted), add = TRUE)
  testthat::expect_equal(ledgr:::ledgr_run_sizing_summary(promoted)$pooled_coverage, 30 / 66)

  # A raw quantity strategy discloses unavailable sizing intent once.
  raw <- run_of(function(ctx, params) ctx$hold(), "sizing-evidence-raw")
  on.exit(close(raw), add = TRUE)
  testthat::expect_identical(sizing_rows(raw)$reason_code, "sizing_intent_unavailable")
  raw_summary <- ledgr:::ledgr_run_sizing_summary(raw)
  testthat::expect_false(raw_summary$available)
  testthat::expect_true(raw_summary$raw_intent_unavailable)
  so_expect_fields(raw_summary,
                             list(unavailable_decisions = 4L, no_instruction_decisions = 0L))
  for (nm in c("pooled_coverage", "requested_value_diagnostic", "post_guard_value_diagnostic", "rounded_value_diagnostic")) {
    testthat::expect_true(is.na(raw_summary[[nm]]), info = nm)
  }
  no_op <- run_of(function(ctx, params) ledgr_target_adjust(ctx), "sizing-evidence-no-op")
  on.exit(close(no_op), add = TRUE)
  no_op_summary <- ledgr:::ledgr_run_sizing_summary(no_op)
  testthat::expect_false(no_op_summary$raw_intent_unavailable)
  so_expect_fields(no_op_summary,
                             list(unavailable_decisions = 0L, no_instruction_decisions = 4L))
  # Editing an evidenced or unevidenced position makes the helper's attributes
  # stale: one raw notice and no per-instrument row at its pulse.
  edited <- list(
    override = list(function(ctx, params) {
      target <- ledgr_target_rebalance(ctx, weights = c(AAA = 1), capital_base = "total_equity")
      target[["AAA"]] <- target[["AAA"]] + 1
      target
    }, ledgr_opening(cash = 100)),
    capped = list(function(ctx, params) {
      pmin(ledgr_target_rebalance(ctx, weights = c(AAA = 1), capital_base = "total_equity"), 0)
    }, ledgr_opening(cash = 100)),
    preserved_edit = list(function(ctx, params) {
      target <- ledgr_target_adjust(ctx, add_value = c(AAA = 60), capital_base = "total_equity")
      target[["CCC"]] <- 0
      target
    }, ledgr_opening(cash = 100, positions = c(CCC = 5), cost_basis = c(CCC = 10))),
    rebalance_extra_id = list(function(ctx, params) {
      target <- ledgr_target_rebalance(ctx, weights = c(AAA = 0.5), capital_base = "total_equity")
      target[["CCC"]] <- 20
      target
    }, ledgr_opening(cash = 100)))
  for (variant in names(edited)) {
    modified <- run_of(edited[[variant]][[1L]], paste0("sizing-evidence-modified-", variant), edited[[variant]][[2L]])
    sizing <- tryCatch(sizing_rows(modified), finally = close(modified))
    notice <- sizing$reason_code == "sizing_intent_unavailable"
    testthat::expect_identical(sum(notice), 1L, info = variant)
    testthat::expect_false(any(sizing$ts_utc == sizing$ts_utc[notice] & nzchar(sizing$instrument_id)), info = variant)
  }
  # A restart after one pulse discloses the raw notice once.
  resume_experiment <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), opening = ledgr_opening(cash = 100),
                                        cost_model = ledgr_cost_zero())
  resume_experiment$control <- list(max_pulses = 1L)
  close(ledgr_run(resume_experiment, run_id = "sizing-evidence-resume"))
  resumed <- ledgr_run(resume_experiment, run_id = "sizing-evidence-resume")
  on.exit(close(resumed), add = TRUE)
  testthat::expect_identical(sum(ledgr_results(resumed, "diagnostics")$reason_code == "sizing_intent_unavailable"), 1L)

  # A held BBB without a print (sessions 3 and 4) binds the guard: requested
  # AAA sizing exceeds post-guard sizing, and coverage is rounded over
  # post-guard value.
  guarded_strategy <- function(ctx, params) {
    if (as.Date(ctx$ts_utc, tz = "UTC") < as.Date("2021-01-06")) return(ctx$hold())
    ledgr_target_rebalance(ctx, weights = c(AAA = 0.8, BBB = 0.2), capital_base = "total_equity")
  }
  fixture <- history_fixture(strategy = guarded_strategy, features = list(), bbb_gaps = c(3L, 4L),
    opening = ledgr_opening(cash = 100, positions = c(BBB = 4), cost_basis = c(BBB = 20)),
    valuation_policy = ledgr_valuation_stale(3))
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  guarded_bt <- ledgr_run(fixture$exp, run_id = "sizing-evidence-binding-guard")
  on.exit(close(guarded_bt), add = TRUE)
  d <- ledgr_results(guarded_bt, "diagnostics")
  aaa <- d[d$stage == "sizing" & d$instrument_id == "AAA", , drop = FALSE]
  guarded <- aaa[aaa$target_before_risk != aaa$target, , drop = FALSE]
  testthat::expect_true(nrow(guarded) > 0L)
  testthat::expect_true(all(guarded$target_before_risk > guarded$target))
  testthat::expect_true(all(is.na(guarded$reasons)))
  priced <- nzchar(d$instrument_id) & d$stage == "sizing" & d$reason_code != "sizing_unavailable" & is.finite(d$price)
  requested_value <- sum(abs(d$target_before_risk[priced] * d$price[priced]))
  post_guard_value <- sum(abs(d$target[priced] * d$price[priced]))
  rounded_value <- sum(abs(d$quantity[priced] * d$price[priced]))
  guarded_summary <- ledgr:::ledgr_run_sizing_summary(guarded_bt)
  testthat::expect_gt(requested_value, post_guard_value)
  testthat::expect_equal(guarded_summary$requested_value_diagnostic, requested_value)
  testthat::expect_equal(guarded_summary$post_guard_value_diagnostic, post_guard_value)
  testthat::expect_equal(guarded_summary$pooled_coverage, rounded_value / post_guard_value)
  testthat::expect_gt(guarded_summary$evidenced_decisions, 0L)
  testthat::expect_gt(guarded_summary$unavailable_decisions, 0L)
  testthat::expect_true(any(grepl("Evidenced decisions (may overlap)", capture.output(summary(guarded_bt)), fixed = TRUE)))
})

# Two durable runs on two snapshots.
# ledgr-test-profile: review
testthat::test_that("a binding risk cap and a later cash rejection leave the helper's sizing rows labelled as rounded", {
  ledgr_test_claim("LCL-0532", block = "LTB-0542", rule = "contract-strategy-outputs", kind = "negative",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "raw_notice_with_evidence",
    "reason_levels_swapped", "reused_lookup", "risk_not_applied", "sizing_rows_after_decisions",
    "sizing_skip_recorded", "targets_wrong_refusal"))
  strategy <- function(ctx, params) ledgr_target_rebalance(ctx, weights = c(AAA = 0.8), capital_base = "total_equity")
  bars <- do.call(rbind, lapply(as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2, function(ts) {
    data.frame(ts_utc = ts, instrument_id = c("AAA", "BBB", "CCC"), open = c(30, 200, 10), high = c(30, 200, 10),
               low = c(30, 200, 10), close = c(30, 200, 10), volume = 1000)
  }))
  risk_snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(risk_snapshot), add = TRUE)
  risk_run <- ledgr_run(ledgr_experiment(risk_snapshot, strategy, opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_chain(ledgr_risk_max_weight(0.2))))
  on.exit(close(risk_run), add = TRUE)
  risk_rows <- ledgr_results(risk_run, "diagnostics")
  risk_sizing <- risk_rows[risk_rows$stage == "sizing", , drop = FALSE]
  risk_decision <- risk_rows[risk_rows$stage == "decision" & risk_rows$instrument_id == "AAA", , drop = FALSE]
  testthat::expect_true(nrow(risk_sizing) > 0L)
  testthat::expect_true(all(risk_sizing$reason_code == "sizing_rounded"))
  testthat::expect_true(any(risk_decision$target_before_risk != risk_decision$target_after_risk))
  # AAA at 10, then 100: the next-open fill cannot be paid from 50.
  cash_bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2, instrument_id = "AAA",
    open = c(10, 100, 100), high = c(10, 100, 100), low = c(10, 100, 100), close = c(10, 100, 100), volume = 1000)
  cash_snapshot <- ledgr_snapshot_from_df(cash_bars)
  on.exit(ledgr_snapshot_close(cash_snapshot), add = TRUE)
  cash_run <- ledgr_run(ledgr_experiment(cash_snapshot, strategy, opening = ledgr_opening(cash = 50), cost_model = ledgr_cost_zero()))
  on.exit(close(cash_run), add = TRUE)
  cash_rows <- ledgr_results(cash_run, "diagnostics")
  cash_sizing <- cash_rows[cash_rows$stage == "sizing", , drop = FALSE]
  testthat::expect_true(nrow(cash_sizing) > 0L)
  testthat::expect_identical(cash_sizing$reason_code[[1L]], "sizing_rounded")
  testthat::expect_false(any(cash_sizing$reason_code == "sizing_unavailable"))
  testthat::expect_true(any(cash_rows$reason_code == "insufficient_cash"))
})

# Module values, and pulse inspection and live classes from the shared state run.
testthat::test_that("declared state keeps its type, missingness and stable-ID axis, refuses off-axis or unknown values, and pulse inspection takes the declarations", {
  ledgr_test_claim("LCL-0522", block = "LTB-0532", rule = "contract-availability-context-and-state",
    kind = "reference", faults = c("state_broadcast_accepted", "state_view_fast"))
  normalize <- ledgr:::ledgr_strategy_state_normalize
  declaration <- normalize(asset_state = list(peak = NA_real_, count = NA_integer_),
                           portfolio_state = list(flag = NA, regime = NA_character_, whole = 2))
  axis <- c("BBB", "AAA")
  state <- ledgr:::ledgr_strategy_state_defaults(declaration, axis)
  testthat::expect_identical(vapply(state[c("peak", "count", "flag", "regime", "whole")], typeof, ""),
    c(peak = "double", count = "integer", flag = "logical", regime = "character", whole = "double"))
  testthat::expect_identical(names(state$peak), axis)
  state$peak <- c(BBB = 4, AAA = NA_real_)
  state$count <- c(BBB = 1L, AAA = 2L)
  state$flag <- TRUE
  state$regime <- "risk_on"
  testthat::expect_identical(ledgr:::ledgr_strategy_state_defaults(declaration, character())$peak,
                             stats::setNames(numeric(), character()))
  # Shared IDs keep their values on a changed axis; a new ID takes the default.
  reordered <- ledgr:::ledgr_strategy_state_align(state, declaration, axis, c("AAA", "CCC", "BBB"))
  testthat::expect_identical(reordered$peak, c(AAA = NA_real_, CCC = NA_real_, BBB = 4))
  testthat::expect_identical(reordered$count, c(AAA = 2L, CCC = NA_integer_, BBB = 1L))
  bad_declarations <- c(list(list(list(x = 1), list(x = 2))),
    lapply(c("targets", "state_update", "asset_state", "portfolio_state", "intent_reason", "reset_state"),
           function(reserved) list(stats::setNames(list(1), reserved), list())),
    list(list(list(x = list(1)), list()), list(list(x = NaN), list()), list(list(x = Inf), list())))
  for (args in bad_declarations) testthat::expect_error(do.call(normalize, args), class = "ledgr_invalid_strategy_state")
  bad_values <- list(list(peak = c(AAA = 1, OFF = 2)), list(whole = as.POSIXct("2024-01-01", tz = "UTC")),
                     list(whole = as.Date("2024-01-01")), list(count = matrix(1L, 1L, 1L)))
  for (value in bad_values) {
    testthat::expect_error(ledgr:::ledgr_strategy_state_apply_values(state, value, declaration, axis, patch = TRUE),
                           class = "ledgr_invalid_strategy_state")
  }
  # A view refuses unknown fields and does not follow later changes.
  view <- ledgr:::ledgr_strategy_state_view(state)
  testthat::expect_error(view$unknown, class = "ledgr_invalid_strategy_state")
  testthat::expect_error(view[["unknown"]], class = "ledgr_invalid_strategy_state")
  frozen_peak <- view$peak
  state$peak[[1L]] <- 99
  testthat::expect_identical(view$peak, frozen_peak)
  testthat::expect_identical(class(ledgr:::ledgr_strategy_state_view(list(month = "2026-10", count = 2L))),
                             c("ledgr_strategy_state_view", "list"))
  # Identity ignores declaration order but not a default or a type.
  state_identity <- function(asset, portfolio) canonical_json(ledgr:::ledgr_strategy_state_identity(normalize(asset, portfolio)))
  base <- state_identity(list(z = 1, a = 2L), list(flag = FALSE))
  testthat::expect_identical(canonical_json(ledgr:::ledgr_strategy_state_identity(
    normalize(portfolio_state = list(flag = FALSE), asset_state = list(a = 2L, z = 1)))), base)
  testthat::expect_false(identical(state_identity(list(z = 2, a = 2L), list(flag = FALSE)), base))
  testthat::expect_false(identical(state_identity(list(z = 1L, a = 2L), list(flag = FALSE)), base))
  testthat::expect_identical(ledgr:::ledgr_store_format_bindings()[["ledgr_strategy_state_rule_version"]], 1L)
  a <- ledgr:::ledgr_strategy_state_identity(normalize(list(z = 1, a = 2L), list(flag = FALSE)))
  missing_rule <- a
  missing_rule$rule_version <- NULL
  old_rule <- a
  old_rule$rule_version <- 0L
  malformed <- a
  malformed$fields[[1L]]$scope <- NULL
  for (bad in list(missing_rule, old_rule, malformed)) {
    testthat::expect_error(ledgr:::ledgr_strategy_state_from_identity(bad), class = "ledgr_invalid_strategy_state")
  }
  # Pulse inspection takes the declarations, exposes ctx$state and refuses
  # the retired state_prev argument; every live callback of a stateful run
  # sees ctx$state as the same view class (read from the shared state run).
  probe <- so_state_probe()
  testthat::expect_identical(probe$pulse_count, 0L)
  testthat::expect_identical(probe$pulse_peak, c(BBB = NA_real_, AAA = NA_real_))
  testthat::expect_false(probe$pulse_has_state_prev)
  testthat::expect_true("ledgr_invalid_strategy_state" %in% probe$state_prev_refusal, info = "state_prev refuses")
  testthat::expect_gt(length(probe$classes), 0L)
  for (cls in probe$classes) testthat::expect_identical(cls, c("ledgr_strategy_state_view", "list"))
})

# Four durable runs on one snapshot.
# ledgr-test-profile: review
testthat::test_that("declaration order leaves a run's configuration hash unchanged, a changed default or type changes it, and every live callback sees a state view list", {
  ledgr_test_claim("LCL-1366", block = "LTB-1366", rule = "contract-availability-context-and-state",
    kind = "invariant", faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded",
    "state_view_fast", "targets_wrong_refusal"))
  snapshot <- so_state_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$classes <- list()
  strategy <- function(ctx, params) {
    seen$classes[[length(seen$classes) + 1L]] <- class(ctx$state)
    ctx$hold()
  }
  declared <- list(list(list(z = 1, a = 2L), list(flag = FALSE)), list(list(a = 2L, z = 1), list(flag = FALSE)),
                   list(list(z = 2, a = 2L), list(flag = FALSE)), list(list(z = 1L, a = 2L), list(flag = FALSE)))
  hashes <- vapply(seq_along(declared), function(i) {
    run <- ledgr_run(so_state_experiment(snapshot, strategy, asset_state = declared[[i]][[1L]],
                                         portfolio_state = declared[[i]][[2L]]), run_id = paste0("state-identity-", i))
    on.exit(close(run))
    ledgr:::config_hash(run$config)
  }, character(1L))
  testthat::expect_identical(hashes[[1L]], hashes[[2L]])
  testthat::expect_false(identical(hashes[[1L]], hashes[[3L]]))
  testthat::expect_false(identical(hashes[[1L]], hashes[[4L]]))
  testthat::expect_gt(length(seen$classes), 0L)
  for (cls in seen$classes) testthat::expect_identical(cls, c("ledgr_strategy_state_view", "list"))
})

# A durable run through every state callback form; review profile as the
# accepted disposition placed it.
# ledgr-test-profile: review
testthat::test_that("a helper patch updates named fields, a raw state update replaces all, and a reset restores defaults", {
  ledgr_test_claim("LCL-0523", block = "LTB-0533", rule = "contract-availability-context-and-state",
    kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded",
    "state_broadcast_accepted", "targets_wrong_refusal"))
  seen <- new.env(parent = emptyenv())
  seen$values <- list()
  strategy <- function(ctx, params) {
    seen$values[[length(seen$values) + 1L]] <- list(count = ctx$state$count, regime = ctx$state$regime, peak = ctx$state$peak)
    if (ctx$state$count == 0L) return(list(targets = ctx$hold(), state_update = list(count = 1L, regime = "risk_off")))
    if (ctx$state$count == 1L) return(ledgr_strategy_result(ctx$hold(), count = 2L, intent_reason = "patched"))
    if (ctx$state$count == 2L) return(ledgr_strategy_result(ctx$hold(), reset_state = TRUE))
    ctx$hold()
  }
  snapshot <- so_state_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- so_state_experiment(snapshot, strategy, asset_state = list(peak = NA_real_),
                             portfolio_state = list(count = 0L, regime = "risk_on"))
  run <- ledgr_run(exp, run_id = "state-patch-replace")
  on.exit(close(run), add = TRUE, after = FALSE)
  testthat::expect_identical(vapply(seen$values, `[[`, integer(1L), "count"), c(0L, 1L, 2L, 0L))
  testthat::expect_identical(vapply(seen$values, `[[`, character(1L), "regime"), c("risk_on", "risk_off", "risk_off", "risk_on"))
  testthat::expect_true(all(is.na(seen$values[[3L]]$peak)))
  testthat::expect_true(all(is.na(seen$values[[4L]]$peak)))
  testthat::expect_error(ledgr_strategy_result(c(AAA = 0), count = 1L, reset_state = TRUE), class = "ledgr_invalid_strategy_state")
  declaration <- exp$strategy_state
  axis <- c("BBB", "AAA")
  apply_values <- function(previous, value, patch = TRUE) {
    ledgr:::ledgr_strategy_state_apply_values(previous, value, declaration, axis, patch = patch)
  }
  previous <- ledgr:::ledgr_strategy_state_defaults(declaration, axis)
  broadcast <- apply_values(previous, list(peak = 7))
  testthat::expect_identical(broadcast$peak, c(BBB = 7, AAA = 7))
  testthat::expect_identical(apply_values(previous, list(peak = c(AAA = 1, BBB = 2)))$peak, c(BBB = 2, AAA = 1))
  testthat::expect_identical(apply_values(broadcast, list(peak = c(BBB = NA_real_, AAA = 4)))$peak, c(BBB = NA_real_, AAA = 4))
  testthat::expect_error(apply_values(previous, list(peak = NaN)), class = "ledgr_invalid_strategy_state")
  testthat::expect_identical(apply_values(previous, list(), patch = FALSE), previous)
})

# Reads the shared state run.
testthat::test_that("a complete typed replacement changed in place before it is returned is carried with its current value", {
  ledgr_test_claim("LCL-0215", block = "LTB-0215", rule = "contract-availability-context-and-state", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"),
    defect = "a payload reused on identical() kept the stale state of a list changed in place")
  x <- so_state_probe()$x
  testthat::expect_gt(length(unique(x)), 3L)
  testthat::expect_identical(x, as.double(seq_along(x)), info = "each pulse sees the previous pulse's changed value")
})

# An interrupted attempt and its restart.
# ledgr-test-profile: review
testthat::test_that("a restarted attempt starts declared state from its defaults and the store keeps no strategy-state table", {
  ledgr_test_claim("LCL-0524", block = "LTB-0534", rule = "contract-availability-context-and-state",
    kind = "negative", faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded",
    "targets_wrong_refusal"))
  seen <- new.env(parent = emptyenv())
  seen$counts <- integer()
  strategy <- function(ctx, params) {
    seen$counts <- c(seen$counts, ctx$state$count)
    if (isTRUE(getOption("ledgr.test.state_interrupt")) && ctx$state$count == 2L) rlang::interrupt()
    ledgr_strategy_result(ctx$hold(), count = ctx$state$count + 1L)
  }
  snapshot <- so_state_snapshot(5L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- so_state_experiment(snapshot, strategy, portfolio_state = list(count = 0L))
  old <- options(ledgr.test.state_interrupt = TRUE)
  on.exit(options(old), add = TRUE)
  got <- tryCatch(ledgr_run(exp, run_id = "state-restart"), interrupt = function(e) "interrupted")
  testthat::expect_identical(got, "interrupted")
  testthat::expect_identical(seen$counts, 0:2)
  options(ledgr.test.state_interrupt = FALSE)
  restarted <- ledgr_run(exp, run_id = "state-restart")
  on.exit(close(restarted), add = TRUE, after = FALSE)
  testthat::expect_identical(utils::tail(seen$counts, 5L), 0:4)
  testthat::expect_false("strategy_state" %in% DBI::dbListTables(get_connection(snapshot)))
  retired <- c("ledgr_strategy_state_encode", "ledgr_strategy_state_decode", "ledgr_strategy_state_restore",
               "ledgr_strategy_state_cursor_marker")
  testthat::expect_false(any(vapply(retired, exists, logical(1L), envir = asNamespace("ledgr"), inherits = FALSE)))
})

# One durable run on a membership-changing snapshot.
# ledgr-test-profile: review
testthat::test_that("declared asset state keeps shared IDs and defaults new IDs whenever the decision axis changes", {
  ledgr_test_claim("LCL-0526", block = "LTB-0536", rule = "contract-availability-context-and-state",
    kind = "invariant", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold",
    "fault_before_append", "marks_from_close", "state_not_aligned", "targets_wrong_refusal"))
  snapshot <- scale_test_events_snapshot(second_members = c("AAA", "BBB"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$axis <- list()
  seen$before <- list()
  strategy <- function(ctx, params) {
    k <- length(seen$axis) + 1L
    seen$axis[[k]] <- ctx$universe
    seen$before[[k]] <- ctx$state$visits
    if (k == 1L) ledgr_strategy_result(ctx$flat(), visits = ctx$state$visits + 1L) else ctx$hold()
  }
  run <- ledgr_run(ledgr_experiment(snapshot, strategy, universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(2), asset_state = list(visits = 0L), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000)), run_id = "state-axis-lifecycle")
  on.exit(close(run), add = TRUE, after = FALSE)
  # Only the first callback increments its visits.
  previous <- stats::setNames(integer(), character())
  for (k in seq_along(seen$axis)) {
    axis <- seen$axis[[k]]
    expected <- stats::setNames(integer(length(axis)), axis)
    shared <- intersect(axis, names(previous))
    expected[shared] <- previous[shared]
    testthat::expect_identical(seen$before[[k]], expected, info = paste("pulse", k))
    previous <- if (k == 1L) expected + 1L else expected
  }
  testthat::expect_true(all(c(2L, 3L) %in% lengths(seen$axis)))
})

# Sweeps run sequentially and on two workers.
# ledgr-test-profile: heavy_protocol
testthat::test_that("identical stateful sweep candidates keep their own declared state, sequentially and on two workers", {
  ledgr_test_claim("LCL-0527", block = "LTB-0537", rule = "contract-availability-context-and-state",
    kind = "invariant", faults = c("batch_fault", "control_simple_unrelated_error", "control_unrelated",
    "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal",
    "worker_capacity_lowered"))
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  strategy <- function(ctx, params) {
    next_count <- ctx$state$count + 1L
    target <- ctx$flat()
    target[] <- if (next_count %% 2L == 1L) 1 else 0
    ledgr_strategy_result(target, count = next_count)
  }
  snapshot <- so_state_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- so_state_experiment(snapshot, strategy, portfolio_state = list(count = 0L))
  grid <- ledgr_grid_named(first = list(strategy = list(label = "first")), second = list(strategy = list(label = "second")))
  retain <- ledgr_sweep_retention(returns = "completed", trades = "closed")
  sequential <- ledgr_sweep(exp, grid, seed = 41L, workers = 1L, retain = retain)
  parallel <- ledgr_sweep(exp, grid, seed = 41L, workers = 2L, retain = retain)
  testthat::expect_identical(as.data.frame(parallel)[c("candidate_id", "final_equity")],
                             as.data.frame(sequential)[c("candidate_id", "final_equity")])
  testthat::expect_identical(sequential$final_equity[[1L]], sequential$final_equity[[2L]])
  comparable <- function(x) {
    x$candidate_id <- NULL
    x$candidate_row <- NULL
    x$sweep_id <- NULL
    x
  }
  trades <- ledgr_sweep_trades(sequential)
  testthat::expect_identical(comparable(trades[trades$candidate_id == "first", ]), comparable(trades[trades$candidate_id == "second", ]))
  testthat::expect_identical(comparable(ledgr_sweep_trades(parallel)), comparable(trades))
})

# A walk-forward with two committed test runs.
# ledgr-test-profile: heavy_protocol
testthat::test_that("every walk-forward test run starts its declared state from the defaults", {
  ledgr_test_claim("LCL-0528", block = "LTB-0538", rule = "contract-availability-context-and-state",
    kind = "invariant", faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold",
    "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  k <- 0:9
  snapshot <- ledgr_snapshot_from_df(data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2024-01-01", tz = "UTC") + 86400 * k,
                                                open = 10 + k, high = 11 + k, low = 9 + k, close = 10 + k, volume = 1000))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  # Buys only on its first invocation: a test run that inherits the count
  # would hold no position.
  strategy <- function(ctx, params) {
    target <- if (ctx$state$count == 0L) ctx$flat() else ctx$hold()
    if (ctx$state$count == 0L) target[] <- params$quantity
    ledgr_strategy_result(target, count = ctx$state$count + 1L)
  }
  exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero(),
                          portfolio_state = list(count = 0L))
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold("2024-01-01", "2024-01-04", "2024-01-05", "2024-01-06", 1L),
    ledgr_fold("2024-01-03", "2024-01-06", "2024-01-07", "2024-01-08", 2L)), constructor = list(type_id = "explicit"))
  result <- suppressWarnings(ledgr_walk_forward(exp, grid = ledgr_grid_named(one = list(strategy = list(quantity = 1))),
    folds = folds, selection_rule = ledgr_rule_argmax("annualized_return"), opening_state_policy = "flat_test_state", seed = 17L))
  on.exit(lapply(result$test_runs, close), add = TRUE, after = FALSE)
  testthat::expect_identical(length(result$test_runs), 2L)
  for (run in result$test_runs) testthat::expect_gt(nrow(ledgr_results(run, "fills")), 0L)
})
