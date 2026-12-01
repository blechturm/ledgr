# Promotion selection status.
# contracts.md#contract-execution-preflight
# contracts.md#contract-promotion-selection-status
# contracts.md#contract-result-business-objectives
#
# Reference: literal fields, hand arithmetic and preserved recorded expectations.
# Invariant: identity, round trips and parity with canonical R runs.
# Negative: existing literal refusals and recorded pin conditions
# (fixtures/sweep-boundaries/PROVENANCE.md), plus forbidden writes or partial results.
#
# Not tested here: durable selection audit (test-promotion-commit.R),
# objective arithmetic (test-business-objective-criteria.R), and validation
# formulas (the result validation topic files).

selection_visibility_fixture <- function() {
  lifetime <- ledgr_facts_lifetime(data.frame(
    instrument_id = c("AAA", "BBB"),
    effective_from = terminal_outcome_day(c(5L, 4L)),
    knowledge_time = terminal_outcome_day(c(5L, 4L)) - 1,
    assertion = "known_inactive",
    terminal_event = c("bankruptcy", "delisted"),
    stringsAsFactors = FALSE
  ))
  snapshot <- terminal_outcome_snapshot(
    list(
      AAA = c(100, 102, rep(NA_real_, 8L)),
      BBB = c(50, 52, 51, rep(NA_real_, 7L)),
      CLK = c(10, 11, 10, 12, 11, 13, 12, 14, 13, 15)
    ),
    lifetime = lifetime
  )
  strategy <- function(ctx, params) {
    if (identical(params$mode, "fail") && identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) {
      stop("candidate failed on purpose")
    }
    target <- ctx$hold()
    target[["CLK"]] <- params$clk
    if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) {
      if (identical(params$mode, "frozen")) target[["AAA"]] <- 1
      if (identical(params$mode, "hold")) target[["BBB"]] <- 1
    }
    target
  }
  exp <- ledgr_experiment(
    snapshot,
    strategy,
    opening = ledgr_opening(cash = 1000),
    valuation_policy = ledgr_valuation_stale(1),
    corporate_action_policy = ledgr_corporate_actions(
      held_terminal_position = c(delisted = "refuse", default = "last_permissible")
    ),
    cost_model = ledgr_cost_zero()
  )
  list(snapshot = snapshot, exp = exp)
}

selection_visibility_params <- function() {
  list(
    clean = list(mode = "clean", clk = 10),
    frozen = list(mode = "frozen", clk = 5),
    hold = list(mode = "hold", clk = 5),
    fail = list(mode = "fail", clk = 5)
  )
}

selection_visibility_grid <- function(ids = names(selection_visibility_params())) {
  specs <- lapply(selection_visibility_params()[ids], function(x) list(strategy = x))
  do.call(ledgr_grid_named, specs)
}

# The expected surface, derived from the fixture by hand: clean trades CLK
# only; frozen buys AAA at 102, which is frozen on day 4 and written off by
# the research frozen fallback on day 5; hold buys BBB, whose delisted
# terminal is refused on day 4; fail errors on day 3.

selection_visibility_count_lines <- function(noun = "candidates") {
  c(
    sprintf("4 %s attempted: 2 done, 1 incomplete, 1 failed.", noun),
    sprintf(
      "Of the done %s, 1 froze a holding and 1 used an assumed terminal outcome; see valuation_state and assumed_terminal_outcomes.",
      noun
    )
  )
}

selection_visibility_expect_rows <- function(rows, expected = selection_visibility_expected()) {
  at <- match(expected$candidate_id, rows$candidate_id)
  testthat::expect_false(anyNA(at))
  column <- function(name) unname(rows[[name]][at])
  testthat::expect_identical(as.character(column("status")), expected$status)
  testthat::expect_identical(column("stop_reason"), expected$stop_reason)
  testthat::expect_identical(column("affected_instrument_ids"), expected$affected_instrument_ids)
  testthat::expect_identical(column("valuation_state"), expected$valuation_state)
  testthat::expect_identical(column("frozen_instrument_sessions"), expected$frozen_instrument_sessions)
  testthat::expect_identical(column("assumed_terminal_outcomes"), expected$assumed_terminal_outcomes)
}

ledgr_sweep_filter_fixture <- function() {
  candidate_ids <- c("c11", "c12", "c21", "c22")
  candidate_rows <- seq_along(candidate_ids)
  params <- list(
    list(x = 1L, y = 1L),
    list(x = 1L, y = 2L),
    list(x = 2L, y = 1L),
    list(x = 2L, y = 2L)
  )
  sweep <- tibble::tibble(
    candidate_id = candidate_ids,
    candidate_row = candidate_rows,
    status = "DONE",
    max_drawdown = c(-0.10, -0.30, -0.12, -0.08),
    n_trades = 4L,
    sharpe_ratio = c(100, 99, 99, 98),
    params = params,
    feature_params = rep(list(list()), 4L)
  )
  class(sweep) <- c("ledgr_sweep_results", class(sweep))

  returns <- cbind(
    c11 = c(0.010, 0.012, 0.009, 0.011, 0.010, 0.013, 0.008, 0.012),
    c12 = c(-0.010, -0.008, -0.011, -0.009, -0.012, -0.007, -0.013, -0.009),
    c21 = c(0.006, 0.009, 0.005, 0.008, 0.007, 0.010, 0.004, 0.009),
    c22 = c(0.004, 0.007, 0.003, 0.006, 0.005, 0.008, 0.002, 0.007)
  )
  timestamps <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:8
  return_rows <- lapply(seq_along(candidate_ids), function(i) {
    equity <- c(100, 100 * cumprod(1 + returns[, i]))
    tibble::tibble(
      sweep_id = "sweep_filter_fixture",
      candidate_id = candidate_ids[[i]],
      ts_utc = timestamps,
      equity = equity,
      period_return = c(NA_real_, returns[, i])
    )
  })
  trade_rows <- lapply(seq_along(candidate_ids), function(i) {
    pnl <- if (identical(candidate_ids[[i]], "c12")) c(10, 1, 1, 1) else rep(1, 4)
    outcomes <- if (identical(candidate_ids[[i]], "c12")) {
      rep("WIN", 4)
    } else {
      rep(c("WIN", "LOSS"), 2)
    }
    tibble::tibble(
      sweep_id = "sweep_filter_fixture",
      candidate_id = candidate_ids[[i]],
      candidate_row = candidate_rows[[i]],
      trade_seq = 1:4,
      close_ts_utc = timestamps[c(2, 4, 6, 8)],
      realized_pnl = pnl,
      win_loss = outcomes
    )
  })

  attr(sweep, "sweep_id") <- "sweep_filter_fixture"
  attr(sweep, "snapshot_hash") <- paste(rep("1", 64L), collapse = "")
  attr(sweep, "metric_context_hash") <- paste(rep("2", 64L), collapse = "")
  attr(sweep, "cost_model_hash") <- paste(rep("3", 64L), collapse = "")
  attr(sweep, "risk_chain_hash") <- paste(rep("4", 64L), collapse = "")
  attr(sweep, "scoring_range") <- list(start = timestamps[[1L]], end = timestamps[[9L]])
  attr(sweep, "sweep_retention") <- ledgr_sweep_retention(
    returns = "completed",
    trades = "closed"
  )
  attr(sweep, "sweep_returns") <- do.call(rbind, return_rows)
  attr(sweep, "sweep_trades") <- do.call(rbind, trade_rows)
  sweep
}

ledgr_sweep_test_bars <- function(n_pulses = 6L) {
  offsets <- seq_len(n_pulses) - 1L
  data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * offsets,
    instrument_id = "AAA",
    open = 100 + offsets,
    high = 101 + offsets,
    low = 99 + offsets,
    close = 100 + offsets,
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

# Direct-fold fixtures take their runtime projection from production
# on a sealed snapshot of the same bars, never by a test-only matrix builder.

selection_visibility_expected <- function() {
  list(
    candidate_id = c("clean", "frozen", "hold", "fail"),
    status = c("DONE", "DONE", "INCOMPLETE", "FAILED"),
    stop_reason = c(NA, NA, "terminal_settlement_unsupported", NA),
    affected_instrument_ids = list(character(), character(), "BBB", NA_character_),
    valuation_state = c("current", "frozen", "current", NA),
    frozen_instrument_sessions = c(0L, 1L, 0L, NA),
    assumed_terminal_outcomes = c(0L, 1L, 0L, NA)
  )
}

testthat::test_that("business objectives are deterministic all-pass plans", {
  ledgr_test_claim("LCL-1800", block = "LTB-1800",
    rule = "contract-result-business-objectives", kind = "reference")
  max_dd <- ledgr_objective_max_drawdown(0.20)
  min_trades <- ledgr_objective_min_trades(30)
  trajectory <- ledgr_objective_positive_trajectory(0)
  objective <- ledgr_business_objective(max_dd, min_trades, trajectory)
  repeated <- ledgr_business_objective(
    ledgr_objective_max_drawdown(0.20),
    ledgr_objective_min_trades(30),
    ledgr_objective_positive_trajectory(0)
  )

  testthat::expect_s3_class(objective, "ledgr_business_objective")
  testthat::expect_identical(objective$business_objective_schema_version, 1L)
  testthat::expect_identical(objective$composition, "all_pass")
  testthat::expect_identical(
    vapply(objective$criteria, `[[`, character(1), "criterion_id"),
    c("max_drawdown", "min_trades", "positive_trajectory")
  )
  testthat::expect_match(objective$business_objective_hash, "^[0-9a-f]{64}$")
  testthat::expect_identical(objective$business_objective_hash, repeated$business_objective_hash)
  testthat::expect_identical(objective$plan_json, repeated$plan_json)

  changed <- ledgr_business_objective(
    ledgr_objective_max_drawdown(0.21),
    min_trades,
    trajectory
  )
  reordered <- ledgr_business_objective(trajectory, min_trades, max_dd)
  testthat::expect_false(identical(objective$business_objective_hash, changed$business_objective_hash))
  testthat::expect_false(identical(objective$business_objective_hash, reordered$business_objective_hash))

  rebuilt <- ledgr:::ledgr_business_objective_from_plan_json(objective$plan_json)
  testthat::expect_s3_class(rebuilt, "ledgr_business_objective")
  testthat::expect_identical(rebuilt$plan_json, objective$plan_json)
  testthat::expect_identical(rebuilt$business_objective_hash, objective$business_objective_hash)
  testthat::expect_true(all(vapply(rebuilt$criteria, function(x) is.function(x$evaluate), logical(1))))

  edited_bins <- ledgr:::ledgr_json_read_nested(
    ledgr_business_objective(ledgr_objective_even_trades())$plan_json
  )
  edited_bins$criteria[[1L]]$params$time_bins <- 99L
  testthat::expect_error(
    ledgr:::ledgr_business_objective_from_plan_json(
      as.character(ledgr:::canonical_json(edited_bins))
    ),
    class = "ledgr_invalid_objective_criterion"
  )

  printed <- utils::capture.output(print(objective))
  testthat::expect_true(any(grepl("all criteria must pass", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl(substr(objective$business_objective_hash, 1L, 12L), printed, fixed = TRUE)))
})

testthat::test_that("business objectives reject unowned or malformed criteria", {
  ledgr_test_claim("LCL-1801", block = "LTB-1801",
    rule = "contract-result-business-objectives", kind = "negative")
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1801_1",
    ledgr_business_objective())
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1801_2",
    ledgr_business_objective(function(x) TRUE))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1801_3",
    ledgr_business_objective(list(criterion_id = "max_drawdown")))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1801_4",
    ledgr_business_objective(
      ledgr_objective_max_drawdown(0.20),
      ledgr_objective_max_drawdown(0.30)
    ))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1801_5",
    ledgr:::ledgr_objective_criterion_new(
      "max_drawdown",
      "summary.max_drawdown",
      list(max_drawdown = new.env(parent = emptyenv()))
    ))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1801_6",
    ledgr:::ledgr_objective_criterion_new("third_party", "custom", list()))

  criterion <- ledgr_objective_max_drawdown(0.20)
  criterion$criterion_hash <- paste(rep("0", 64L), collapse = "")
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1801_7",
    ledgr_business_objective(criterion))

  replaced_evaluator <- ledgr_objective_max_drawdown(0.20)
  replaced_evaluator$evaluate <- function(...) {
    list(
      value = 0,
      threshold = 1,
      passed = TRUE,
      reason = "forged_pass",
      evidence_source = "forged",
      details = list()
    )
  }
  objective_with_replaced_evaluator <- ledgr_business_objective(replaced_evaluator)
  restored <- ledgr:::ledgr_objective_step_evaluate(
    objective_with_replaced_evaluator$criteria[[1L]],
    evidence = 0.30
  )
  testthat::expect_false(restored$passed)
  testthat::expect_identical(restored$reason, "max_drawdown_exceeded")

  objective <- ledgr_business_objective(ledgr_objective_min_trades(2))
  objective$business_objective_hash <- paste(rep("0", 64L), collapse = "")
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1801_8",
    print(objective))

  invalid_constructors <- list(
    function() ledgr_objective_even_trades(0),
    function() ledgr_objective_even_profit(1.1),
    function() ledgr_objective_max_drawdown(-0.1),
    function() ledgr_objective_stable_runs(0),
    function() ledgr_objective_min_trades(-1),
    function() ledgr_objective_positive_trajectory(Inf),
    function() ledgr_objective_stable_region(parameter_columns = c("x", "x"))
  )
  for (i in seq_along(invalid_constructors)) {
    constructor <- invalid_constructors[[i]]
    ledgr_test_expect_refusal("sweep-boundaries", paste0("ltb-1801_9_", i), constructor())
  }
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("a mixed sweep shows counts, reasons and flags on every sweep surface", {
  ledgr_test_claim("LCL-0176", block = "LTB-0176",
    rule = "contract-promotion-selection-status", kind = "reference",
    faults = c("batch_fault", "captured_row_duplicated", "control_unrelated", "cost_columns_short", "fault_before_append", "marks_from_close", "targets_wrong_refusal", "worker_capacity_lowered"))
  fx <- selection_visibility_fixture()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  sweep <- ledgr_sweep(
    fx$exp,
    selection_visibility_grid(),
    retain = ledgr_sweep_retention(returns = "completed")
  )

  # The live table, its print and the reopened table carry the same rows.
  selection_visibility_expect_rows(sweep)
  frozen <- sweep[sweep$candidate_id == "frozen", , drop = FALSE]
  testthat::expect_equal(frozen$max_frozen_equity_weight, 102 / 1005)
  testthat::expect_equal(frozen$frozen_at_end_value, 0)
  printed <- utils::capture.output(print(sweep))
  testthat::expect_true(all(paste("# i", selection_visibility_count_lines()) %in% printed))
  saved_id <- ledgr_sweep_save(sweep, fx$snapshot, sweep_id = "selection-visibility")
  reopened <- ledgr_sweep_open(fx$snapshot, saved_id)
  selection_visibility_expect_rows(reopened)
  for (name in c("max_frozen_equity_weight", "frozen_at_end_value")) {
    testthat::expect_identical(reopened[[name]], sweep[[name]])
  }

  # Review ranks the frozen DONE candidate beside its exposure fields and
  # lists the incomplete and failed candidates as issues with their reasons.
  review <- ledgr_sweep_review(sweep, rank_by = total_return)
  testthat::expect_identical(review$ranked$candidate_id, c("frozen", "clean"))
  testthat::expect_true(all(c(
    "valuation_state", "max_frozen_equity_weight", "frozen_at_end_value",
    "assumed_terminal_outcomes"
  ) %in% names(review$top)))
  testthat::expect_identical(review$issues$candidate_id, c("hold", "fail"))
  testthat::expect_identical(review$issues$stop_reason, c("terminal_settlement_unsupported", NA))
  testthat::expect_identical(unname(review$issues$affected_instrument_ids), list("BBB", NA_character_))
  testthat::expect_identical(
    review$counts[c("attempted", "done", "incomplete", "failed", "frozen_done", "assumed_done")],
    list(attempted = 4L, done = 2L, incomplete = 1L, failed = 1L, frozen_done = 1L, assumed_done = 1L)
  )
  review_print <- utils::capture.output(print(review))
  testthat::expect_true(all(paste("# i", selection_visibility_count_lines()) %in% review_print))

  # Incomplete and failed candidates never reach filtering or promotion.
  filtered <- ledgr_sweep_filter(
    sweep,
    ledgr_business_objective(ledgr_objective_max_drawdown(1))
  )
  testthat::expect_setequal(unique(filtered$tear_down$candidate_id), c("clean", "frozen"))
  testthat::expect_error(
    ledgr_candidate(sweep, "hold", allow_failed = TRUE),
    class = "ledgr_incomplete_sweep_candidate"
  )
  testthat::expect_s3_class(ledgr_candidate(sweep, "frozen"), "ledgr_sweep_candidate")
  # A failed candidate stays extractable for diagnosis only on request, and
  testthat::expect_error(ledgr_candidate(sweep, "fail"), class = "ledgr_failed_sweep_candidate")
  failed_candidate <- ledgr_candidate(sweep, "fail", allow_failed = TRUE)
  testthat::expect_s3_class(failed_candidate, "ledgr_sweep_candidate")
  testthat::expect_error(
    ledgr_promote(fx$exp, failed_candidate, run_id = "promote-failed"),
    class = "ledgr_promote_failed_candidate"
  )
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("attempted and incomplete candidates never enter validation math", {
  ledgr_test_claim("LCL-0177", block = "LTB-0177",
    rule = "contract-promotion-selection-status", kind = "reference",
    faults = c("captured_row_duplicated", "marks_from_close", "worker_capacity_lowered"))
  fx <- selection_visibility_fixture()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  retain <- ledgr_sweep_retention(returns = "completed")
  mixed <- ledgr_sweep(fx$exp, selection_visibility_grid(), retain = retain)
  # Oracle: the completed-only panel, swept on its own.
  oracle <- ledgr_sweep(fx$exp, selection_visibility_grid(c("clean", "frozen")), retain = retain)

  mixed_panel <- ledgr_sweep_returns_panel(mixed)
  oracle_panel <- ledgr_sweep_returns_panel(oracle)
  testthat::expect_identical(mixed_panel$candidate_ids, c("clean", "frozen"))
  testthat::expect_identical(mixed_panel$excluded_candidate_ids, c("hold", "fail"))
  testthat::expect_identical(mixed_panel$matrix, oracle_panel$matrix)
  testthat::expect_identical(mixed_panel$panel_hash, oracle_panel$panel_hash)

  # Only the sweep identity and the excluded-ID disclosure may differ.
  trials_mixed <- ledgr_effective_trials(mixed)
  trials_oracle <- ledgr_effective_trials(oracle)
  testthat::expect_identical(trials_mixed$membership, trials_oracle$membership)
  testthat::expect_identical(trials_mixed$distances, trials_oracle$distances)
  maths <- c("panel_hash", "effective_trials", "raw_trials", "n_observations", "candidate_ids")
  testthat::expect_identical(trials_mixed$summary[maths], trials_oracle$summary[maths])
  dsr_mixed <- ledgr_dsr(mixed, effective_trials = 2)
  dsr_oracle <- ledgr_dsr(oracle, effective_trials = 2)
  dsr_mixed$summary$sweep_id <- NULL
  dsr_oracle$summary$sweep_id <- NULL
  testthat::expect_identical(dsr_mixed$summary, dsr_oracle$summary)

  # Structural detectors: an incomplete or failed prefix cannot be added.
  for (id in c("hold", "fail")) {
    testthat::expect_error(
      ledgr_sweep_returns_panel(mixed, candidates = c("clean", "frozen", id)),
      class = "ledgr_sweep_returns_candidate_not_completed"
    )
    testthat::expect_error(
      ledgr_dsr(mixed, candidates = c("clean", "frozen", id), effective_trials = 2),
      class = "ledgr_sweep_returns_candidate_not_completed"
    )
    testthat::expect_error(
      ledgr_effective_trials(mixed, candidates = c("clean", "frozen", id)),
      class = "ledgr_sweep_returns_candidate_not_completed"
    )
  }
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("run lists and comparison disclose incomplete runs and carry flags", {
  ledgr_test_claim("LCL-0178", block = "LTB-0178",
    rule = "contract-promotion-selection-status", kind = "reference",
    faults = c("batch_fault", "captured_row_duplicated", "clean_rule_ignores_marks", "context_lost_at_growth", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "marks_from_close", "targets_wrong_refusal", "worker_capacity_lowered", "write_in_loop", "zv_valued_prefix_reported"))
  fx <- selection_visibility_fixture()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  params <- selection_visibility_params()
  for (id in names(params)) {
    run_id <- paste0("run-", id)
    bt <- tryCatch(ledgr_run(fx$exp, params = params[[id]], run_id = run_id), error = function(e) NULL)
    if (!is.null(bt)) close(bt)
  }

  runs <- ledgr_run_list(fx$snapshot)
  runs$candidate_id <- sub("^run-", "", runs$run_id)
  selection_visibility_expect_rows(runs)
  printed <- utils::capture.output(print(runs))
  testthat::expect_true(all(selection_visibility_count_lines("runs") %in% sub("^# i ", "", printed)))

  # The stored flags agree with the run's own valuation evidence.
  frozen_bt <- ledgr_run_open(fx$snapshot, "run-frozen")
  valuation <- ledgr_valuation_summary(frozen_bt)
  close(frozen_bt)
  frozen_row <- runs[runs$run_id == "run-frozen", , drop = FALSE]
  testthat::expect_identical(frozen_row$frozen_instrument_sessions, valuation$frozen_instrument_sessions)
  testthat::expect_equal(frozen_row$max_frozen_equity_weight, valuation$max_frozen_equity_weight)
  testthat::expect_equal(frozen_row$frozen_at_end_value, valuation$frozen_at_end_value)

  # Comparison keeps only DONE runs and says how many it left out.
  compared <- ledgr_run_compare(fx$snapshot)
  testthat::expect_setequal(compared$run_id, c("run-clean", "run-frozen"))
  testthat::expect_identical(
    compared$valuation_state[match(c("run-clean", "run-frozen"), compared$run_id)],
    c("current", "frozen")
  )
  counts <- attr(compared, "selection_counts", exact = TRUE)
  testthat::expect_identical(
    counts[c("attempted", "done", "incomplete", "failed")],
    list(attempted = 4L, done = 2L, incomplete = 1L, failed = 1L)
  )
  compare_print <- utils::capture.output(print(compared))
  testthat::expect_true(any(grepl("4 runs attempted: 2 done, 1 incomplete, 1 failed.", compare_print, fixed = TRUE)))
  testthat::expect_true(any(grepl("Only DONE runs are compared", compare_print, fixed = TRUE)))
  # The flag columns keep the curated view: the full-table footer still prints.
  testthat::expect_true(
    "# i Full identity and telemetry columns remain available on this tibble." %in% compare_print
  )

  # A run named twice keeps its flags on both rows.
  repeated <- ledgr_run_compare(fx$snapshot, run_ids = c("run-frozen", "run-frozen"))
  testthat::expect_identical(repeated$valuation_state, c("frozen", "frozen"))
  testthat::expect_identical(repeated$frozen_instrument_sessions, c(1L, 1L))
  testthat::expect_identical(repeated$assumed_terminal_outcomes, c(1L, 1L))
  testthat::expect_identical(repeated$max_frozen_equity_weight[[1L]], repeated$max_frozen_equity_weight[[2L]])
  testthat::expect_gt(repeated$max_frozen_equity_weight[[2L]], 0)

  # A named incomplete run keeps its typed refusal.
  testthat::expect_error(
    ledgr_run_compare(fx$snapshot, run_ids = c("run-clean", "run-hold")),
    class = "ledgr_run_not_complete"
  )
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("frozen flags use a constant number of grouped store reads", {
  ledgr_test_claim("LCL-0190", block = "LTB-0190",
    rule = "contract-promotion-selection-status", kind = "reference",
    faults = c("batch_fault", "captured_row_duplicated", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "marks_from_close", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  fx <- selection_visibility_fixture()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  frozen_ids <- c("batch-frozen-a", "batch-frozen-b")
  first <- ledgr_run(
    fx$exp,
    params = selection_visibility_params()$frozen,
    run_id = frozen_ids[[1L]]
  )
  close(first)
  different_exposure_strategy <- function(ctx, params) {
    target <- ctx$hold()
    target[["CLK"]] <- 5
    if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) {
      target[["AAA"]] <- 2
    }
    target
  }
  different_exposure_experiment <- ledgr_experiment(
    fx$snapshot,
    different_exposure_strategy,
    opening = ledgr_opening(cash = 1000),
    valuation_policy = ledgr_valuation_stale(1),
    corporate_action_policy = ledgr_corporate_actions(
      held_terminal_position = c(
        delisted = "refuse",
        default = "last_permissible"
      )
    ),
    cost_model = ledgr_cost_zero()
  )
  second <- ledgr_run(
    different_exposure_experiment,
    run_id = frozen_ids[[2L]]
  )
  close(second)

  dense_bars <- ledgr_test_make_bars("DENSE", as.Date("2020-02-01") + 0:2)
  dense_snapshot <- ledgr_snapshot_from_df(
    dense_bars,
    db_path = fx$snapshot$db_path
  )
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  dense <- ledgr_run(
    ledgr_experiment(opening = ledgr_opening(cash = 100000),
      dense_snapshot,
      function(ctx, params) ctx$flat(),
      cost_model = ledgr_cost_zero()
    ),
    run_id = "batch-dense"
  )
  close(dense)

  individual <- lapply(frozen_ids, function(run_id) {
    bt <- ledgr_run_open(fx$snapshot, run_id)
    on.exit(close(bt), add = TRUE)
    ledgr_valuation_summary(bt)
  })
  names(individual) <- frozen_ids
  testthat::expect_gt(
    individual[[frozen_ids[[2L]]]]$max_frozen_equity_weight,
    individual[[frozen_ids[[1L]]]]$max_frozen_equity_weight
  )
  con <- ledgr:::get_connection(fx$snapshot)
  query_count <- 0L
  original_query <- DBI::dbGetQuery
  testthat::local_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      query_count <<- query_count + 1L
      original_query(conn, statement, ...)
    },
    .package = "DBI"
  )
  ledgr:::ledgr_run_assumption_flags_many(con, frozen_ids[[1L]])
  one_run_queries <- query_count
  query_count <- 0L
  ids <- c(frozen_ids, frozen_ids[[1L]], "batch-dense")
  flags <- ledgr:::ledgr_run_assumption_flags_many(con, ids)
  testthat::expect_identical(query_count, one_run_queries)
  # The exact logical decoder reads grouped coverage, summary and trace
  # evidence, anchors compact decision order to the stored run universe, then
  # performs one grouped equity read. The rejected bounded-memory cap and its
  # memory-limit read are absent. The important scale rule is that adding or
  # repeating run IDs does not add store reads.
  testthat::expect_identical(query_count, 9L)
  testthat::expect_identical(flags$run_id, ids)
  testthat::expect_identical(
    flags$valuation_state,
    c("frozen", "frozen", "frozen", "current")
  )
  for (run_id in frozen_ids) {
    at <- which(flags$run_id == run_id)
    testthat::expect_true(all(
      flags$max_frozen_equity_weight[at] ==
        individual[[run_id]]$max_frozen_equity_weight
    ))
    testthat::expect_true(all(
      flags$frozen_at_end_value[at] ==
        individual[[run_id]]$frozen_at_end_value
    ))
  }

  listed <- ledgr_run_list(fx$snapshot)
  compared <- ledgr_run_compare(
    fx$snapshot,
    run_ids = c(frozen_ids, frozen_ids[[1L]])
  )
  for (surface in list(listed, compared)) {
    for (run_id in frozen_ids) {
      at <- which(surface$run_id == run_id)
      testthat::expect_true(all(
        surface$max_frozen_equity_weight[at] ==
          individual[[run_id]]$max_frozen_equity_weight
      ))
      testthat::expect_true(all(
        surface$frozen_at_end_value[at] ==
          individual[[run_id]]$frozen_at_end_value
      ))
    }
  }
  dense_listed <- ledgr_run_list(dense_snapshot)
  dense_compared <- ledgr_run_compare(dense_snapshot, run_ids = "batch-dense")
  testthat::expect_identical(dense_listed$valuation_state[[1L]], "current")
  testthat::expect_identical(dense_compared$valuation_state[[1L]], "current")
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("walk-forward scores and print carry counts, reasons and flags", {
  ledgr_test_claim("LCL-0179", block = "LTB-0179",
    rule = "contract-promotion-selection-status", kind = "reference",
    faults = c("batch_fault", "captured_row_duplicated", "control_unrelated", "cost_columns_short", "fault_before_append", "marks_from_close", "targets_wrong_refusal", "worker_capacity_lowered"))
  fx <- selection_visibility_fixture()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  folds <- ledgr:::ledgr_fold_list(
    list(ledgr_fold(
      terminal_outcome_day(1L), terminal_outcome_day(6L),
      terminal_outcome_day(7L), terminal_outcome_day(10L),
      fold_seq = 1L
    )),
    constructor = list(type_id = "explicit")
  )
  wf <- ledgr_walk_forward(
    fx$exp,
    grid = selection_visibility_grid(),
    folds = folds,
    selection_rule = ledgr_rule_argmax("sharpe_ratio"),
    seed = 11L
  )
  on.exit(lapply(wf$test_runs, function(run) try(close(run), silent = TRUE)), add = TRUE)

  train <- wf$scores[wf$scores$window == "train" & wf$scores$metric_name == "sharpe_ratio", , drop = FALSE]
  train$candidate_id <- train$candidate_label
  selection_visibility_expect_rows(train)
  testthat::expect_identical(wf$selected$candidate_id, "clean")

  printed <- utils::capture.output(print(wf))
  testthat::expect_true(all(selection_visibility_count_lines("train evaluations") %in% printed))
  testthat::expect_true("1 test runs attempted: 1 done, 0 incomplete, 0 failed." %in% printed)

  reopened <- ledgr_walk_forward_scores(fx$snapshot, wf$session_id)
  testthat::expect_identical(
    reopened[names(wf$scores)],
    wf$scores[order(wf$scores$fold_seq, wf$scores$window, wf$scores$candidate_key, wf$scores$metric_name), ]
  )
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("plans, experiments and runs disclose valuation and history assumptions with default markers", {
  ledgr_test_claim("LCL-1819", block = "LTB-0180",
    rule = "contract-promotion-selection-status", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  fx <- selection_visibility_fixture()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  plan <- ledgr_experiment_plan(fx$exp)
  testthat::expect_identical(
    as.data.frame(plan$assumptions),
    data.frame(
      setting = c(
        "valuation.max_sessions", "valuation.exhausted",
        "history.price_carry", "history.output_carry", "history.segment_limit",
        "held_terminal_position.delisted", "held_terminal_position.default",
        "frozen_terminal_position"
      ),
      value = c(
        "1", "freeze", "5 sessions", "off", "4 per fact, at least 16",
        "refuse", "last_permissible", "write_off"
      ),
      default = c(FALSE, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE),
      stringsAsFactors = FALSE
    )
  )
  printed <- utils::capture.output(print(plan))
  testthat::expect_true("Declared assumptions:" %in% printed)
  testthat::expect_true(any(grepl("^  held_terminal_position\\.delisted +refuse$", printed)))
  testthat::expect_true(any(grepl("^  frozen_terminal_position +write_off \\(default\\)$", printed)))

  local({
  default_line <- paste(
    "History policy: price carry 5 sessions (default); output carry off (default);",
    "segment limit 4 per fact, at least 16 (default)"
  )
  declared_line <- paste(
    "History policy: price carry off (declared); output carry 2 sessions (declared);",
    "segment limit 40 (declared)"
  )
  # The fixture declares ledgr_valuation_stale(3). Its declared history
  # policy below equals the default; a value-equal declaration is the same
  # policy and identity (contracts.md, Corporate-Action And Valuation
  # Policies), so it is marked default.
  defaulted <- ws42_history_fixture(policy = ledgr_history_policy(price_carry = 5L))
  on.exit(ledgr_snapshot_close(defaulted$snapshot), add = TRUE)
  declared <- ws42_history_fixture(
    policy = ledgr_history_policy(price_carry = NULL, output_carry = 2L, segment_limit = 40L),
    valuation_policy = ledgr_valuation_stale(5)
  )
  on.exit(ledgr_snapshot_close(declared$snapshot), add = TRUE)

  bt_default <- ledgr_run(defaulted$exp, run_id = "disclosure-default")
  on.exit(close(bt_default), add = TRUE)
  bt_declared <- ledgr_run(declared$exp, run_id = "disclosure-declared")
  on.exit(close(bt_declared), add = TRUE)

  # print(): the horizon is named as the valuation stale-mark horizon and the
  # history policy follows on its own line.
  printed <- utils::capture.output(print(bt_default))
  point_in_time <- grep("^Point in time: ", printed, value = TRUE)
  testthat::expect_length(point_in_time, 1L)
  testthat::expect_true(grepl(
    "^Point in time: membership rule 'u'; valuation stale-mark horizon 3 sessions \\(declared\\)(;|$)",
    point_in_time
  ))
  testthat::expect_true(default_line %in% printed)
  testthat::expect_false(any(grepl("max sessions", printed, fixed = TRUE)))
  printed_declared <- utils::capture.output(print(bt_declared))
  testthat::expect_true(any(grepl(
    "valuation stale-mark horizon 5 sessions (default)", printed_declared, fixed = TRUE
  )))
  testthat::expect_true(declared_line %in% printed_declared)
  # Every printed horizon carries its name.
  horizon_lines <- grep("horizon|sessions \\((default|declared)\\)", c(printed, printed_declared), value = TRUE)
  testthat::expect_true(all(grepl("stale-mark horizon|carry", horizon_lines)))

  # summary(): the valuation evidence names the horizon and a History Policy
  # section lists each field with its marker.
  summarized <- utils::capture.output(summary(bt_default))
  testthat::expect_true("  Stale-mark horizon:          3 sessions (declared)" %in% summarized)
  testthat::expect_false(any(grepl("Max sessions", summarized, fixed = TRUE)))
  policy_at <- match("History Policy:", summarized)
  testthat::expect_false(is.na(policy_at))
  testthat::expect_identical(
    summarized[policy_at + 1:3],
    c(
      "  Price carry:                 5 sessions (default)",
      "  Output carry:                off (default)",
      "  Segment limit:               4 per fact, at least 16 (default)"
    )
  )
  summarized_declared <- utils::capture.output(summary(bt_declared))
  declared_at <- match("History Policy:", summarized_declared)
  testthat::expect_identical(
    summarized_declared[declared_at + 1:3],
    c(
      "  Price carry:                 off (declared)",
      "  Output carry:                2 sessions (declared)",
      "  Segment limit:               40 (declared)"
    )
  )
  testthat::expect_true("  Stale-mark horizon:          5 sessions (default)" %in% summarized_declared)

  # ledgr_experiment_plan(): the printed plan names the horizon and shows the
  # policy; its assumptions table carries the history rows with markers.
  plan <- ledgr_experiment_plan(declared$exp)
  plan_printed <- utils::capture.output(print(plan))
  testthat::expect_true("Valuation:    stale-mark horizon 5 sessions (default)" %in% plan_printed)
  testthat::expect_true(
    paste("History:      ", sub("^History policy: ", "", declared_line), sep = "") %in% plan_printed
  )
  history_rows <- plan$assumptions[startsWith(plan$assumptions$setting, "history."), ]
  testthat::expect_identical(
    as.data.frame(history_rows),
    data.frame(
      setting = c("history.price_carry", "history.output_carry", "history.segment_limit"),
      value = c("off", "2 sessions", "40"),
      default = c(FALSE, FALSE, FALSE),
      stringsAsFactors = FALSE
    )
  )
  testthat::expect_true(any(grepl("^  history\\.output_carry +2 sessions$", plan_printed)))
  default_plan <- ledgr_experiment_plan(defaulted$exp)
  testthat::expect_true(all(
    default_plan$assumptions$default[startsWith(default_plan$assumptions$setting, "history.")]
  ))

  # print() of the experiment shows both beside the price basis.
  experiment_printed <- utils::capture.output(print(declared$exp))
  testthat::expect_identical(
    experiment_printed[match("Price basis: split_adjusted (declared)", experiment_printed) + 1:2],
    c(
      "Valuation:   stale-mark horizon 5 sessions (default)",
      paste0("History:     ", sub("^History policy: ", "", declared_line))
    )
  )

  # A dense run has no history policy to disclose.
  dense <- ws42_dense_snapshot()
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), dense, function(ctx, params) ctx$hold(), cost_model = ledgr_cost_zero())
  bt_dense <- ledgr_run(dense_exp, run_id = "disclosure-dense")
  on.exit(close(bt_dense), add = TRUE)
  testthat::expect_false(any(grepl("History", utils::capture.output(print(bt_dense)), fixed = TRUE)))
  testthat::expect_false(any(grepl("History", utils::capture.output(print(dense_exp)), fixed = TRUE)))
  testthat::expect_false(any(startsWith(ledgr_experiment_plan(dense_exp)$assumptions$setting, "history.")))
  })
})

testthat::test_that("ledgr_sweep_filter preserves all candidates and criterion rows", {
  ledgr_test_claim("LCL-1820", block = "LTB-1820",
    rule = "contract-result-business-objectives", kind = "reference")
  sweep <- ledgr_sweep_filter_fixture()
  objective <- ledgr_business_objective(
    ledgr_objective_max_drawdown(0.20),
    ledgr_objective_min_trades(4),
    ledgr_objective_positive_trajectory(0)
  )
  identity_before <- ledgr:::ledgr_return_panel_sweep_identity(sweep)

  result <- ledgr_sweep_filter(sweep, objective)
  table <- tibble::as_tibble(result)

  testthat::expect_s3_class(result, "ledgr_sweep_filter_result")
  testthat::expect_identical(table, result$tear_down)
  testthat::expect_identical(
    table$candidate_id,
    rep(c("c11", "c12", "c21", "c22"), each = 3L)
  )
  testthat::expect_identical(
    table$criterion_id,
    rep(c("max_drawdown", "min_trades", "positive_trajectory"), 4L)
  )
  testthat::expect_identical(unique(table$eligible[table$candidate_id == "c11"]), TRUE)
  testthat::expect_identical(unique(table$eligible[table$candidate_id == "c12"]), FALSE)
  c11_drawdown <- table[
    table$candidate_id == "c11" & table$criterion_id == "max_drawdown",
  ]
  testthat::expect_identical(c11_drawdown$observed_value, 0.10)
  testthat::expect_identical(c11_drawdown$details[[1L]]$source_sign, "signed_drawdown")
  testthat::expect_true(all(c("criterion_params", "details") %in% names(table)))
  testthat::expect_false(any(c(
    "chosen_candidate", "selected_candidate", "rank", "selection"
  ) %in% names(table)))
  testthat::expect_identical(result$metadata$business_objective_hash, objective$business_objective_hash)
  testthat::expect_identical(result$metadata$sweep_id, "sweep_filter_fixture")
  testthat::expect_identical(ledgr:::ledgr_return_panel_sweep_identity(sweep), identity_before)

  tampered <- result
  tampered$tear_down <- tampered$tear_down[nrow(tampered$tear_down):1L, ]
  testthat::expect_error(
    tibble::as_tibble(tampered),
    class = "ledgr_invalid_sweep_filter_result"
  )

  printed <- capture.output(print(result))
  testthat::expect_false(any(grepl("more rows", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("all criteria must pass", printed, fixed = TRUE)))
})

testthat::test_that("ledgr_sweep_filter adapts all owned criterion evidence", {
  ledgr_test_claim("LCL-1821", block = "LTB-1821",
    rule = "contract-result-business-objectives", kind = "reference")
  sweep <- ledgr_sweep_filter_fixture()
  dsr <- ledgr_dsr(sweep, effective_trials = 2)
  objective <- ledgr_business_objective(
    ledgr_objective_even_trades(0.30),
    ledgr_objective_even_profit(0.40),
    ledgr_objective_stable_region(
      min_neighbors = 1,
      metric = "sharpe_ratio",
      parameter_columns = c("x", "y")
    ),
    ledgr_objective_max_drawdown(0.20),
    ledgr_objective_stable_runs(2),
    ledgr_objective_min_trades(4),
    ledgr_objective_positive_trajectory(0),
    ledgr_objective_diagnostic_threshold(dsr, "dsr_probability", 0)
  )

  table <- tibble::as_tibble(ledgr_sweep_filter(sweep, objective))

  testthat::expect_identical(nrow(table), 32L)
  testthat::expect_setequal(
    unique(table$evidence_source),
    c(
      "closed_trades.close_ts_utc", "closed_trades.realized_pnl",
      "candidate_metric_lattice", "summary.max_drawdown",
      "closed_trades.win_loss", "summary.n_trades", "retained_equity",
      "diagnostic.dsr.dsr_probability"
    )
  )
  c12 <- table[table$candidate_id == "c12", ]
  testthat::expect_false(unique(c12$eligible))
  testthat::expect_true(any(!c12$passed))
  testthat::expect_identical(
    table$observed_value[table$candidate_id == "c12" & table$criterion_id == "stable_runs"],
    4
  )
  testthat::expect_true(all(table$business_objective_hash == objective$business_objective_hash))

  with_failed <- sweep
  with_failed$status[[2L]] <- "FAILED"
  reduced <- ledgr_sweep_filter(
    with_failed,
    ledgr_business_objective(ledgr_objective_max_drawdown(0.20))
  )
  testthat::expect_false("c12" %in% tibble::as_tibble(reduced)$candidate_id)
  testthat::expect_identical(reduced$metadata$excluded_candidate_ids, "c12")
})

testthat::test_that("ledgr_sweep_filter fails closed on missing or mismatched evidence", {
  ledgr_test_claim("LCL-1822", block = "LTB-1822",
    rule = "contract-result-business-objectives", kind = "negative")
  sweep <- ledgr_sweep_filter_fixture()
  no_returns <- sweep
  attr(no_returns, "sweep_retention") <- ledgr_sweep_retention(trades = "closed")
  attr(no_returns, "sweep_returns") <- NULL
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1822_1",
    ledgr_sweep_filter(
      no_returns,
      ledgr_business_objective(ledgr_objective_positive_trajectory())
    ))

  no_trades <- sweep
  attr(no_trades, "sweep_retention") <- ledgr_sweep_retention("completed")
  attr(no_trades, "sweep_trades") <- NULL
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1822_2",
    ledgr_sweep_filter(
      no_trades,
      ledgr_business_objective(ledgr_objective_even_profit())
    ))

  panel <- ledgr_sweep_returns_panel(sweep)
  changed <- ledgr_return_panel(panel$matrix + 0.0001, ts = panel$ts_utc)
  diagnostic <- ledgr_dsr(changed, effective_trials = 2)
  objective <- ledgr_business_objective(
    ledgr_objective_diagnostic_threshold(diagnostic, "dsr_probability", 0.5)
  )
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1822_3",
    ledgr_sweep_filter(sweep, objective))

  no_varying_axis <- sweep
  no_varying_axis$params <- rep(list(list(x = 1L, y = 1L)), nrow(no_varying_axis))
  stable_region <- ledgr_business_objective(
    ledgr_objective_stable_region(min_neighbors = 1, metric = "sharpe_ratio")
  )
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1822_4",
    ledgr_sweep_filter(no_varying_axis, stable_region))
})

testthat::test_that("sweep-filter evidence is rejected by selection surfaces", {
  ledgr_test_claim("LCL-1823", block = "LTB-1823",
    rule = "contract-result-business-objectives", kind = "negative")
  result <- ledgr_sweep_filter(
    ledgr_sweep_filter_fixture(),
    ledgr_business_objective(ledgr_objective_max_drawdown(0.20))
  )

  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1823_1",
    ledgr_candidate(result))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1823_2",
    ledgr_promote(NULL, result, run_id = "forbidden"))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1823_3",
    ledgr:::ledgr_selection_rule_select(ledgr_rule_argmax("sharpe_ratio"), result))
})

testthat::test_that("ledgr_sweep_review ranks completed rows and separates issues", {
  ledgr_test_claim("LCL-1851", block = "LTB-1851",
    rule = "contract-promotion-selection-status", kind = "reference")
  sweep <- tibble::tibble(
    candidate_id = c("low", "high", "failed"),
    candidate_row = 1:3,
    status = c("DONE", "DONE", "FAILED"),
    final_equity = c(100, 120, NA_real_),
    total_return = c(0, 0.2, NA_real_),
    sharpe_ratio = c(0.1, 0.4, NA_real_),
    max_drawdown = c(0.01, 0.02, NA_real_),
    n_trades = c(1L, 2L, NA_integer_),
    execution_seed = c(11L, 12L, NA_integer_),
    error_class = c(NA_character_, NA_character_, "ledgr_test_failure"),
    error_msg = c(NA_character_, NA_character_, "failed"),
    params = list(list(qty = 1), list(qty = 2), list(qty = 3)),
    feature_params = list(list(), list(), list()),
    warnings = list(list(), list(simpleWarning("review me")), list())
  )

  review <- ledgr_sweep_review(sweep, rank_by = desc(sharpe_ratio), n = 1L)

  testthat::expect_s3_class(review, "ledgr_sweep_review")
  testthat::expect_identical(review$rank_by, "desc(sharpe_ratio)")
  testthat::expect_identical(review$ranked$candidate_id, c("high", "low"))
  testthat::expect_identical(review$ranked$rank, 1:2)
  testthat::expect_identical(review$top$candidate_id, "high")
  testthat::expect_true(all(c("strategy_params", "feature_params") %in% names(review$top)))
  testthat::expect_identical(review$issues$candidate_id, c("high", "failed"))
  testthat::expect_true("warnings" %in% names(review$issues))
  testthat::expect_false(inherits(review, "ledgr_sweep_candidate"))
  testthat::expect_false(inherits(review$ranked, "ledgr_sweep_results"))
  testthat::expect_null(attr(review$ranked, "sweep_id", exact = TRUE))

  printed <- utils::capture.output(print(review, n = 1))
  testthat::expect_true(any(grepl("ledgr sweep review", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Top candidates", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Issue rows", printed, fixed = TRUE)))

  score <- function(x) -x
  lexical <- ledgr_sweep_review(sweep, rank_by = score(sharpe_ratio), n = 1L)
  testthat::expect_identical(lexical$ranked$candidate_id, c("high", "low"))
  testthat::expect_true("sharpe_ratio" %in% names(lexical$top))

    sweep$custom_metric <- c(3, 7, NA_real_)
    review <- ledgr_sweep_review(sweep, rank_by = desc(custom_metric), n = 1L)

    testthat::expect_identical(review$top$candidate_id, "high")
    testthat::expect_true("custom_metric" %in% names(review$top))
    testthat::expect_identical(review$top$custom_metric, 7)


  testthat::expect_error(ledgr_sweep_review(sweep), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_sweep_review(sweep, rank_by = 1), class = "ledgr_invalid_sweep_review_rank")
  testthat::expect_error(ledgr_sweep_review(sweep, rank_by = sharpe_ratio, n = Inf), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_sweep_review(tibble::tibble(candidate_id = "a"), rank_by = candidate_id),
    class = "ledgr_invalid_sweep_review_input")
})

testthat::test_that("ledgr_temp_store returns a disposable path and clears stale files", {
  ledgr_test_claim("LCL-1852", block = "LTB-1852",
    rule = "contract-promotion-selection-status", kind = "reference")
  path <- ledgr_temp_store()
  testthat::expect_match(path, "[.]duckdb$")
  testthat::expect_false(file.exists(path))

  stale <- tempfile(fileext = ".duckdb")
  writeLines("stale", stale)
  writeLines("wal", paste0(stale, ".wal"))
  out <- ledgr_temp_store(path = stale)
  testthat::expect_identical(out, stale)
  testthat::expect_false(file.exists(stale))
  testthat::expect_false(file.exists(paste0(stale, ".wal")))

  testthat::expect_error(
    ledgr_temp_store(path = tempfile(fileext = ".txt")),
    class = "ledgr_invalid_args"
  )

  dir_path <- tempfile(fileext = ".duckdb")
  dir.create(dir_path)
  on.exit(unlink(dir_path, recursive = TRUE, force = TRUE), add = TRUE)
  testthat::expect_error(
    ledgr_temp_store(path = dir_path),
    class = "ledgr_invalid_args"
  )
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_candidate selects by label or position and handles failures", {
  ledgr_test_claim("LCL-1856", block = "LTB-1856",
    rule = "contract-promotion-selection-status", kind = "reference")
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  out <- ledgr_sweep(exp, grid, seed = 123L)

  by_label <- ledgr_candidate(out, "b")
  by_position <- ledgr_candidate(out, 1)
  testthat::expect_s3_class(by_label, "ledgr_sweep_candidate")
  testthat::expect_identical(by_label$candidate_id, "b")
  testthat::expect_identical(by_label$candidate_row, 2L)
  testthat::expect_identical(by_label$params, list(qty = 2))
  testthat::expect_identical(by_position$candidate_id, "a")
  testthat::expect_identical(by_position$candidate_row, 1L)
  testthat::expect_identical(by_position$params, list(qty = 1))
  testthat::expect_identical(by_label$sweep_meta$sweep_id, attr(out, "sweep_id"))
  testthat::expect_s3_class(by_label$selection_view, "tbl_df")
  testthat::expect_identical(nrow(by_label$selection_view), 2L)
  testthat::expect_identical(by_label$selection_view$candidate_id, c("a", "b"))
  testthat::expect_identical(by_label$selection_view$candidate_row, 1:2)

  features <- function(params) {
    if (params$n < 1) {
      rlang::abort("bad feature params", class = "ledgr_test_bad_feature")
    }
    list(ledgr_indicator("custom_close", function(window) tail(window$close, 1), requires_bars = 1))
  }
  failed_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) ctx$flat(), features = features, cost_model = ledgr_cost_zero())
  failed_grid <- ledgr_grid_named(good = list(strategy = list(n = 1)), bad = list(strategy = list(n = 0)))
  failed <- ledgr_sweep(failed_exp, failed_grid)
  testthat::expect_error(ledgr_candidate(failed, "bad"), class = "ledgr_failed_sweep_candidate")
  diagnostic <- ledgr_candidate(failed, "bad", allow_failed = TRUE)
  testthat::expect_identical(diagnostic$status, "FAILED")
  testthat::expect_error(
    ledgr_promote(exp, diagnostic, run_id = "should-not-promote"),
    class = "ledgr_promote_failed_candidate"
  )

  plain <- tibble::as_tibble(out)

  candidate <- NULL
  testthat::expect_message(
    candidate <- ledgr_candidate(plain, "a"),
    "not a `ledgr_sweep_results` object",
    fixed = TRUE
  )
  testthat::expect_s3_class(candidate, "ledgr_sweep_candidate")
  testthat::expect_null(candidate$sweep_meta)
  testthat::expect_identical(candidate$params, list(qty = 1))
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_sweep captures candidate failures and stop_on_error rethrows", {
  ledgr_test_claim("LCL-1860", block = "LTB-1860",
    rule = "contract-execution-preflight", kind = "negative",
    faults = c("lost_parent", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  features <- function(params) {
    if (params$n < 1) {
      rlang::abort("bad feature params", class = "ledgr_test_bad_feature")
    }
    list(ledgr_indicator("custom_close", function(window) tail(window$close, 1), requires_bars = 1))
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, features = features, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(good = list(strategy = list(n = 1)), bad = list(strategy = list(n = 0)))

  out <- ledgr_sweep(exp, grid)
  testthat::expect_identical(out$status, c("DONE", "FAILED"))
  testthat::expect_identical(out$error_class[[2]], "ledgr_test_bad_feature")
  testthat::expect_error(
    ledgr_sweep(exp, grid, stop_on_error = TRUE),
    class = "ledgr_test_bad_feature"
  )

  local({
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    rlang::abort("bad strategy", class = "ledgr_test_bad_strategy")
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))

  err <- testthat::capture_error(ledgr_sweep(exp, grid, stop_on_error = TRUE))
  testthat::expect_s3_class(err, "ledgr_strategy_error")
  testthat::expect_s3_class(err, "ledgr_test_bad_strategy")
  testthat::expect_identical(class(err), unique(class(err)))
  })

  local({
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    rlang::warn("candidate warning", class = "ledgr_test_sweep_warning")
    ctx$flat()
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))
  out <- ledgr_sweep(exp, grid, seed = 123L)

  testthat::expect_true(length(out$warnings[[1]]) > 0L)
  testthat::expect_s3_class(out$warnings[[1]][[1]], "ledgr_test_sweep_warning")
  })
})

testthat::test_that("ledgr_sweep rejects Tier 3 strategies before candidate execution", {
  ledgr_test_claim("LCL-1861", block = "LTB-1861",
    rule = "contract-execution-preflight", kind = "negative")
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  helper <- function(ctx) ctx$flat()
  strategy <- function(ctx, params) {
    helper(ctx)
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))

  err <- testthat::capture_error(ledgr_sweep(exp, grid))
  testthat::expect_s3_class(err, "ledgr_strategy_preflight_error")
  testthat::expect_s3_class(err, "ledgr_strategy_tier3")
  testthat::expect_match(conditionMessage(err), "helper", fixed = TRUE)
  testthat::expect_match(conditionMessage(err), "There is no force override", fixed = TRUE)
  testthat::expect_false(grepl("by default", conditionMessage(err), fixed = TRUE))

  grid <- ledgr_grid_named(candidate = list(strategy = list()))

  sys_time_strategy <- function(ctx, params) {
    Sys.time()
    ctx$flat()
  }
  sys_time_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, sys_time_strategy, cost_model = ledgr_cost_zero())
  sys_time_err <- testthat::capture_error(ledgr_sweep(sys_time_exp, grid))
  testthat::expect_s3_class(sys_time_err, "ledgr_strategy_preflight_error")
  testthat::expect_s3_class(sys_time_err, "ledgr_strategy_tier3")
  testthat::expect_match(conditionMessage(sys_time_err), "Sys.time", fixed = TRUE)
  testthat::expect_false(inherits(sys_time_err, "ledgr_config_non_deterministic"))

  do_call_strategy <- function(ctx, params) {
    do.call("Sys.time", list())
    ctx$flat()
  }
  do_call_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, do_call_strategy, cost_model = ledgr_cost_zero())
  do_call_err <- testthat::capture_error(ledgr_sweep(do_call_exp, grid))
  testthat::expect_s3_class(do_call_err, "ledgr_strategy_preflight_error")
  testthat::expect_s3_class(do_call_err, "ledgr_strategy_tier3")
  testthat::expect_match(conditionMessage(do_call_err), "do.call", fixed = TRUE)
  testthat::expect_match(conditionMessage(do_call_err), "Sys.time", fixed = TRUE)
  testthat::expect_false(inherits(do_call_err, "ledgr_config_non_deterministic"))

  attr_strategy <- function(ctx, params) {
    attr(ctx, "secret") <- 1
    ctx$flat()
  }
  attr_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, attr_strategy, cost_model = ledgr_cost_zero())
  attr_err <- testthat::capture_error(ledgr_sweep(attr_exp, grid))
  testthat::expect_s3_class(attr_err, "ledgr_strategy_preflight_error")
  testthat::expect_s3_class(attr_err, "ledgr_strategy_tier3")
  testthat::expect_match(conditionMessage(attr_err), "attr(ctx", fixed = TRUE)

  counter <- 0L
  global_assign_strategy <- function(ctx, params) {
    counter <<- counter + 1L
    ctx$flat()
  }
  global_assign_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, global_assign_strategy, cost_model = ledgr_cost_zero())
  global_assign_err <- testthat::capture_error(ledgr_sweep(global_assign_exp, grid))
  testthat::expect_s3_class(global_assign_err, "ledgr_strategy_preflight_error")
  testthat::expect_s3_class(global_assign_err, "ledgr_strategy_tier3")
  testthat::expect_match(conditionMessage(global_assign_err), "<<-", fixed = TRUE)
  testthat::expect_identical(counter, 0L)
})
