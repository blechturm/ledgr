# Fold contexts: pulse data and axis-aligned accessors
# (contracts.md#contract-context-pulse-data).
# Reference: the pin's retained views and non-fill history, canonical text;
# fixtures/context/PROVENANCE.md names every selection and difference.
# Invariant: shared accounting and no-lookahead checkers on the reference.
# Negative: ownership of saved views and of non-fill history at publication.
# The duplicate-axis witness belongs to contract-strategy-outputs; it stays
# here because the pin recorded the fold's context-axis hand-off.
# Not tested here: every public helper, restart/carry and worker entrances,
# teaching/source censuses or the preflight classifier; see mapping/context.csv.

# The optional-TTR reference and its second durable perturbation run stay
# together in review, leaving ordinary fast independent of optional TTR.
# ledgr-test-profile: review
testthat::test_that("saved views retain the pin's cash state positions features and unforced columns", {
  ledgr_test_claim("LCL-0660", block = "LTB-0660", rule = "contract-context-pulse-data", kind = "reference",
    faults = c("feat_value_perturbed", "feat_alias_swapped", "reused_lookup", "batch_fault", "fault_before_append", "fill_price_ulp", "cost_columns_short", "drop_hold",
      "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  testthat::skip_if_not_installed("TTR")
  run <- ledgr_test_reference("context_retained")
  d <- run$diagnostics
  d <- d[!is.na(d$reason_code) & d$reason_code == "strategy_intent", ]
  frozen <- ledgr_test_frozen("context", "retained-reads.csv")
  testthat::expect_identical(ledgr_test_canonical(d, names(frozen)), frozen)
  for (table in c("fills", "equity")) {
    frozen <- ledgr_test_frozen("context", paste0("retained-", table, ".csv"))
    rows <- if (table == "fills") run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ] else run$equity
    testthat::expect_identical(ledgr_test_canonical(rows, names(frozen)), frozen, label = table)
  }
})

testthat::test_that("a duplicate decision axis refuses before a classed target can take the fast path", {
  ledgr_test_claim("LCL-0664", block = "LTB-0664", rule = "contract-strategy-outputs",
    kind = "negative", faults = "targets_axis_check_skipped")
  # R3|helper_axis_invalid: the classed helper payload on duplicated ids.
  frozen <- ledgr_test_frozen("context", "duplicate-axis-refusal.csv")
  target <- stats::setNames(structure(c(1, 2), class = c("ledgr_target", "numeric")), c("A", "A"))
  axis <- c("A", "A")
  refused <- tryCatch(ledgr:::ledgr_validate_strategy_targets(target, axis, allow_empty = TRUE,
    axis_ok = ledgr:::ledgr_targets_axis_ok(axis), axis_attr = list(names = axis)), error = identity)
  testthat::expect_s3_class(refused, "ledgr_invalid_strategy_result")
  testthat::expect_identical(paste(class(refused), collapse = "/"), frozen$class[[1L]])
  testthat::expect_identical(conditionMessage(refused), frozen$message[[1L]])
})

testthat::test_that("editing returned columns and hold targets cannot mutate the pulse's positions or bars", {
  ledgr_test_claim("LCL-0665", block = "LTB-0665", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = rep(ts, 2L), instrument_id = c("BBB", "AAA"),
    open = c(20, 10), high = c(21, 11), low = c(19, 9), close = c(20.5, 10.5), volume = c(200, 100))
  positions <- c(AAA = 3, BBB = 0)
  ctx <- ledgr:::ledgr_pulse_context("column-owner", ts, c("AAA", "BBB"), bars, positions = positions,
    cash = 100, equity = 131.5)
  bars$close[] <- 999
  positions[] <- 99
  target <- ctx$hold()
  column <- ctx$close
  target[] <- 99
  column[] <- 999
  testthat::expect_identical(ctx$hold(), c(AAA = 3, BBB = 0))
  testthat::expect_identical(ctx$position, c(AAA = 3, BBB = 0))
  testthat::expect_identical(ctx$close, c(AAA = 10.5, BBB = 20.5))
  testthat::expect_identical(ctx$holding_value, c(AAA = 31.5, BBB = 0))
})

testthat::test_that("an unpriced holding cannot acquire a fabricated holding value", {
  ledgr_test_claim("LCL-0666", block = "LTB-0666", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = NA_real_, high = NA_real_,
    low = NA_real_, close = NA_real_, volume = NA_real_)
  ctx <- ledgr:::ledgr_pulse_context("unpriced", ts, "AAA", bars, positions = c(AAA = 2), cash = 0, equity = 0)
  testthat::expect_identical(ctx$holding_value, c(AAA = NA_real_))
  testthat::expect_identical(ctx$position, c(AAA = 2))
})

testthat::test_that("unknown and retired context names retain the pin's refusal classes and messages", {
  ledgr_test_claim("LCL-0671", block = "LTB-0671", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
  ctx <- ledgr:::ledgr_pulse_context("field-refusal", ts, "AAA", bars, cash = 1000, equity = 1000)
  ledgr_test_expect_refusal("context", "unknown_field", ctx$returns_20)
  ledgr_test_expect_refusal("context", "retired_feature", ctx$feature)
  ledgr_test_expect_refusal("context", "retired_features", ctx$features)
})

testthat::test_that("changing the decision axis cannot leak names or membership from an earlier context", {
  ledgr_test_claim("LCL-0667", block = "LTB-0667", rule = "contract-context-pulse-data", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = rep(ts, 2L), instrument_id = c("AAA", "OLD"),
    open = c(10, 20), high = c(11, 21), low = c(9, 19), close = c(10, 20), volume = c(100, 200))
  first <- ledgr:::ledgr_pulse_context("holdings-only", ts, c("AAA", "OLD"), bars,
    positions = c(AAA = 0, OLD = 2), cash = 100, equity = 140)
  first <- ledgr_test_context_build(first, availability = list(
    member = c(AAA = TRUE, OLD = FALSE), held = c(AAA = FALSE, OLD = TRUE),
    target_restricted = c(AAA = FALSE, OLD = TRUE), target_restriction_reason = c(AAA = "", OLD = "not_member"),
    priced = c(AAA = TRUE, OLD = TRUE), mark_age = c(AAA = 0L, OLD = 0L),
    risk_mark = c(AAA = 10, OLD = 20), mark_source = c(AAA = "current_close", OLD = "current_close")))
  later <- ledgr:::ledgr_pulse_context("changed", ts, "AAA", bars[1L, , drop = FALSE],
    positions = c(AAA = 0), cash = 100, equity = 100)
  testthat::expect_identical(first$member, c(AAA = TRUE, OLD = FALSE))
  testthat::expect_identical(first$held, c(AAA = FALSE, OLD = TRUE))
  testthat::expect_identical(first$position, c(AAA = 0, OLD = 2))
  testthat::expect_identical(later$close, c(AAA = 10))
  testthat::expect_identical(later$position, c(AAA = 0))
})

testthat::test_that("growing context and non-fill history buffers cannot overwrite their earlier entries", {
  ledgr_test_claim("LCL-0668", block = "LTB-0668", rule = "contract-context-pulse-data", kind = "negative",
    faults = c("moves_lost_at_growth", "context_lost_at_growth"))
  # Repeat the pin's eight dispositions, then reopen/close one instrument
  # without a fill to cross the next move boundary (4 -> 8 -> 16). The
  # context grows 32 -> 64 -> 128. Earlier primitives must survive both.
  state <- new.env(parent = emptyenv())
  state$mv <- list(pulse = integer(4L), pos = integer(4L), net = numeric(4L))
  state$nmv <- 0L
  state$cx <- integer(32L)
  state$cxi <- matrix(0L, 2L, 10L)
  state$ncx <- 0L
  days <- c(3L, 3L, 4L, 5L, 6L, 7L, 7L, 8L)
  expected_pulses <- c(days, 9L, 10L)
  expected_positions <- c(1:8, 1L, 1L)
  expected_nets <- c(rep(0, 8L), 10, 0)
  positions <- c(rep(10, 7L), 12)
  for (i in 1:10) {
    ledgr:::ledgr_facts_context(state, i, 1:8)
    after <- positions
    after[days == i] <- 0
    if (i == 9L) after[[1L]] <- 10
    if (i == 10L) after[[1L]] <- 0
    ledgr:::ledgr_facts_moved(state, i, positions, after)
    positions <- after
    testthat::expect_identical(state$cx[seq_len(state$ncx)], rep(1:8, i))
    n <- sum(expected_pulses <= i)
    testthat::expect_identical(state$mv$pulse[seq_len(n)], expected_pulses[seq_len(n)])
    testthat::expect_identical(state$mv$pos[seq_len(n)], expected_positions[seq_len(n)])
    testthat::expect_identical(state$mv$net[seq_len(n)], expected_nets[seq_len(n)])
  }
})

# Shares the optional-TTR retained reference workload above.
# ledgr-test-profile: review
testthat::test_that("the retained-context reference conserves cash and reconciles fees and lot positions", {
  ledgr_test_claim("LCL-0661", block = "LTB-0661", rule = "contract-context-pulse-data", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  testthat::expect_identical(ledgr_test_invariant_violations(ledgr_test_reference("context_retained"), 5000), character())
})

# A second durable execution changes future input, outside the fast lane.
# ledgr-test-profile: review
testthat::test_that("halving later bars leaves retained-context decisions and economics before the cutoff intact", {
  ledgr_test_claim("LCL-0662", block = "LTB-0662", rule = "contract-context-pulse-data", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  testthat::expect_identical(ledgr_test_lookahead_violations("context_retained",
    as.POSIXct("2021-01-10", tz = "UTC")), character())
})

# These two odd-input pin workloads carry their own bars and facts. Their
# closures run uncached through the shared scenario runner, including in the
# invariant block. Every call builds its own bars and unchanged fact input.
context_nonfill <- function(case) {
  pulses <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:9
  ids <- if (case == "s4_moves_growth") paste0("M", 1:8) else c("A", "B", "C", "D", "E")
  closes <- if (case == "s4_moves_growth") {
    lapply(seq_along(ids), function(k) 20 + k + seq_len(10L) / 5)
  } else {
    list(10 + seq_len(10L) / 10, 20 + seq_len(10L) / 5, 30 - seq_len(10L) / 10,
      40 + seq_len(10L) / 4, 50 - seq_len(10L) / 5)
  }
  bars <- do.call(rbind, lapply(seq_along(ids), function(k) data.frame(ts_utc = pulses,
    instrument_id = ids[[k]], open = closes[[k]], high = closes[[k]] + 1,
    low = closes[[k]] - 1, close = closes[[k]], volume = 1000)))
  days <- if (case == "s4_moves_growth") c(3L, 3L, 4L, 5L, 6L, 7L, 7L, 8L) else 5L
  acts <- data.frame(fact_id = if (case == "s4_moves_growth") paste0("q", 1:8) else "a1",
    subtype = "cash_acquisition", parent_instrument_id = if (case == "s4_moves_growth") ids else "A",
    entitlement_time = pulses[days], effective_time = pulses[days], knowledge_time = pulses[[1L]] - 3600,
    complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = if (case == "s4_moves_growth") 30 else 12,
    gross_cash_validated = TRUE, recipient_instrument_id = NA_character_, recipient_quantity_per_parent_unit = NA_real_,
    recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "s4")
  sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = as.POSIXct(as.Date(pulses), tz = "UTC") - 1),
    venue_id = "XNYS")
  facts <- ledgr_facts(sessions, ledgr_facts_equity_corporate_actions(acts))
  strategy <- if (case == "s4_moves_growth") function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["M8"]] <- 12
    target
  } else function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["A"]] <- 14
    if (ctx$ts_utc == "2020-01-06T16:00:00Z") target[["B"]] <- 5
    target
  }
  cash <- if (case == "s4_moves_growth") 1e5 else 1e4
  opening <- if (case == "s4_moves_growth") ledgr_opening(cash = cash,
    positions = stats::setNames(rep(10, 8L), ids), cost_basis = stats::setNames(rep(20, 8L), ids)) else
    ledgr_opening(cash = cash, positions = c(A = 10), cost_basis = c(A = 10))
  def <- list(snapshot_id = case, bars = function() bars, facts = function() facts,
    snapshot_args = list(instruments_df = data.frame(instrument_id = ids), price_basis = "split_adjusted"),
    run_id = paste0("s4-", case), seed = 21L,
    experiment = function(snapshot) ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr_cost_zero()))
  list(def = def, cash = cash)
}

# Two durable executions compare these odd inputs with the pin.
# ledgr-test-profile: review
testthat::test_that("non-fill changes and growing position history preserve the pin's publication quantities and order", {
  ledgr_test_claim("LCL-0663", block = "LTB-0663", rule = "contract-context-pulse-data", kind = "reference",
    faults = c("nonfill_position_history_ignored",
      "captured_row_dropped", "captured_row_duplicated", "corporate_rows_after_fills", "disposition_skipped",
      "batch_fault", "fault_before_append", "fill_price_ulp", "cost_columns_short", "drop_hold", "hold_position"))
  for (case in c("s4_moves_growth", "s4_acq_fills")) {
    run <- ledgr_test_scenario_run(context_nonfill(case)$def)
    for (table in c("diagnostics", "ledger")) {
      frozen <- ledgr_test_frozen("context", paste0(case, "-", table, ".csv"))
      testthat::expect_identical(ledgr_test_canonical(run[[table]], names(frozen)), frozen, label = paste(case, table))
    }
  }
})

# Repeats both uncached scenarios; all rules include openings/dispositions.
# ledgr-test-profile: review
testthat::test_that("both non-fill references conserve cash reconcile fees and reconcile opening and disposed lots", {
  ledgr_test_claim("LCL-0669", block = "LTB-0669", rule = "contract-context-pulse-data", kind = "invariant")
  for (case in c("s4_moves_growth", "s4_acq_fills")) {
    reference <- context_nonfill(case)
    testthat::expect_identical(ledgr_test_invariant_violations(ledgr_test_scenario_run(reference$def), reference$cash), character(), label = case)
  }
})

# Each case executes again on its own facts and on halved post-cutoff bars.
# ledgr-test-profile: review
testthat::test_that("halving later bars preserves both non-fill references' earlier decisions and economics", {
  ledgr_test_claim("LCL-0670", block = "LTB-0670", rule = "contract-context-pulse-data", kind = "invariant")
  for (case in c("s4_moves_growth", "s4_acq_fills")) {
    testthat::expect_identical(ledgr_test_lookahead_violations(case,
      as.POSIXct("2020-01-06 16:00:00", tz = "UTC"), def = context_nonfill(case)$def), character(), label = case)
  }
})
