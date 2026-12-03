# Public names: the exported surface and its name shapes
# (contracts.md#contract-public-name-shapes), with qlcal kept an optional
# dependency (contracts.md#contract-availability-fact-inspection); the history
# result accessors and the ledgr_align_weights() bridge the name rules
# allowlist (contracts.md#contract-context-inspection); and the public
# ledgr_state_reconstruct() wrapper, its result and its refusal of an
# object-style call (contracts.md#contract-result-reconstruction).
#
# Reference: the literal export list and formals; hand-computed history
# metadata, weights and fills on the history fixture (helper-history-fixtures.R);
# the rows a three-day, two-instrument run without events rebuilds.
# Negative: the contracted refusal classes and the messages the old blocks
# asserted.
#
# Not tested here: the behaviour behind the indicator and selection-rule names
# (test-context-indicator-computation.R, test-walk-forward-selection.R); the
# direct history matrices and their readiness (test-history-api-cleanup.R);
# the derived-state rebuild with fills and fees (test-derived-state.R).

testthat::test_that("the package exports exactly the locked list of public names and keeps qlcal a suggested dependency", {
  ledgr_test_claim("LCL-1500", block = "LTB-1500", rule = "contract-public-name-shapes", kind = "reference")
  exports <- sort(getNamespaceExports("ledgr"))

  expected <- sort(c(
    "ledgr_iso_utc",
    "ledgr_adapter_csv",
    "ledgr_adapter_r",
    "ledgr_align_weights",
    "ledgr_backtest_bench",
    "ledgr_business_objective",
    "ledgr_calendar",
    "ledgr_calendar_crypto",
    "ledgr_calendar_us_equity",
    "ledgr_candidate",
    "ledgr_candidate_reproduction_key",
    "ledgr_run_compare",
    "ledgr_compute_metrics",
    "ledgr_cost_chain",
    "ledgr_cost_describe",
    "ledgr_cost_fixed_fee",
    "ledgr_cost_notional_bps_fee",
    "ledgr_cost_spread_bps",
    "ledgr_cost_steps",
    "ledgr_cost_zero",
    "ledgr_corporate_actions",
    "ledgr_corporate_action_summary",
    "ledgr_corporate_actions_research",
    "ledgr_corporate_actions_strict",
    "ledgr_db_init",
    "ledgr_indicator_remove",
    "ledgr_demo_sma_crossover_strategy",
    "ledgr_experiment",
    "ledgr_experiment_plan",
    "ledgr_run_strategy",
    "ledgr_run_fills",
    "ledgr_feature_contract_check",
    "ledgr_feature_contracts",
    "ledgr_feature_grid",
    "ledgr_feature_id",
    "ledgr_feature_map",
    "ledgr_facts",
    "ledgr_facts_equity_corporate_actions",
    "ledgr_facts_history",
    "ledgr_facts_lifetime",
    "ledgr_facts_membership_intervals",
    "ledgr_facts_membership_snapshots",
    "ledgr_facts_sessions",
    "ledgr_facts_sessions_qlcal",
    "ledgr_facts_trading_status",
    "ledgr_facts_resolve",
    "ledgr_facts_validate",
    "ledgr_fold",
    "ledgr_folds_anchored",
    "ledgr_folds_rolling",
    "ledgr_indicator_get",
    "ledgr_grid_add_baseline",
    "ledgr_grid_cross",
    "ledgr_grid_named",
    "ledgr_history_frame",
    "ledgr_history_info",
    "ledgr_history_matrix",
    "ledgr_history_policy",
    "ledgr_k_ratio",
    "ledgr_objective_diagnostic_threshold",
    "ledgr_objective_even_profit",
    "ledgr_objective_even_trades",
    "ledgr_objective_max_drawdown",
    "ledgr_objective_min_trades",
    "ledgr_objective_positive_trajectory",
    "ledgr_objective_stable_region",
    "ledgr_objective_stable_runs",
    "ledgr_ind_ema",
    "ledgr_ind_returns",
    "ledgr_ind_rsi",
    "ledgr_ind_sma",
    "ledgr_ind_ttr",
    "ledgr_ind_ttr_outputs",
    "ledgr_indicator",
    "ledgr_indicator_dev",
    "ledgr_indicator_list",
    "ledgr_metric_context",
    "ledgr_metric_context_hash",
    "ledgr_metric_crypto",
    "ledgr_metric_us_equity",
    "ledgr_opening",
    "ledgr_opening_from_broker",
    "ledgr_param",
    "ledgr_parameters",
    "ledgr_precompute_features",
    "ledgr_promote",
    "ledgr_promotion_context",
    "ledgr_pulse_features",
    "ledgr_pulse_snapshot",
    "ledgr_pulse_wide",
    "ledgr_indicator_register",
    "ledgr_results",
    "ledgr_return_panel",
    "ledgr_risk_chain",
    "ledgr_risk_free_rate",
    "ledgr_risk_long_only",
    "ledgr_risk_max_weight",
    "ledgr_risk_none",
    "ledgr_run",
    "ledgr_run_completion",
    "ledgr_sweep",
    "ledgr_run_archive",
    "ledgr_run_info",
    "ledgr_run_label",
    "ledgr_run_list",
    "ledgr_run_open",
    "ledgr_run_explain",
    "ledgr_run_promotion_context",
    "ledgr_run_tag",
    "ledgr_run_tags",
    "ledgr_run_untag",
    "ledgr_schedule_dates",
    "ledgr_schedule_due",
    "ledgr_schedule_from_param",
    "ledgr_schedule_month_day",
    "ledgr_schedule_month_end",
    "ledgr_schedule_month_start",
    "ledgr_schedule_quarter_start",
    "ledgr_schedule_week_start",
    "ledgr_schedule_weekday",
    "ledgr_schedule_year_start",
    "ledgr_rule_argmax",
    "ledgr_rule_argmin",
    "ledgr_selection",
    "ledgr_signal",
    "ledgr_signal_strategy",
    "ledgr_sim_bars",
    "ledgr_sim_pit_inputs",
    "ledgr_snapshot_close",
    "ledgr_snapshot_create",
    "ledgr_snapshot_from_csv",
    "ledgr_snapshot_from_df",
    "ledgr_snapshot_from_yahoo",
    "ledgr_snapshot_info",
    "ledgr_snapshot_list",
    "ledgr_snapshot_open",
    "ledgr_snapshot_quarantine",
    "ledgr_snapshot_seal",
    "ledgr_state_reconstruct",
    "ledgr_strategy_preflight",
    "ledgr_strategy_result",
    "ledgr_strategy_grid",
    "ledgr_effective_trials",
    "ledgr_dsr",
    "ledgr_sweep_retention",
    "ledgr_sweep_info",
    "ledgr_sweep_list",
    "ledgr_min_track_record",
    "ledgr_sweep_open",
    "ledgr_pbo",
    "ledgr_sweep_returns",
    "ledgr_sweep_returns_data_frame",
    "ledgr_sweep_returns_matrix",
    "ledgr_sweep_returns_panel",
    "ledgr_sweep_returns_wide",
    "ledgr_sweep_returns_xts",
    "ledgr_sweep_filter",
    "ledgr_sweep_review",
    "ledgr_sweep_save",
    "ledgr_sweep_trades",
    "ledgr_target",
    "ledgr_timing_next_open",
    "ledgr_temp_store",
    "ledgr_universe_members",
    "ledgr_ind_ttr_warmup_rules",
    "ledgr_utc",
    "ledgr_validate_schema",
    "ledgr_valuation_stale",
    "ledgr_valuation_summary",
    "ledgr_walk_forward",
    "ledgr_walk_forward_folds",
    "ledgr_walk_forward_open",
    "ledgr_walk_forward_scores",
    "ledgr_weights",
    "ledgr_passed_warmup",
    "ledgr_select_lowest",
    "ledgr_select_top",
    "ledgr_signal_return",
    "ledgr_target_adjust",
    "ledgr_target_quantity",
    "ledgr_target_rebalance",
    "ledgr_weight_equal"
  ))

  testthat::expect_identical(exports, expected)
  testthat::expect_identical(names(formals(ledgr_universe_members)), "universe_id")
  testthat::expect_identical(names(formals(ledgr_valuation_stale)), c("max_sessions", "exhausted"))
  testthat::expect_identical(names(formals(ledgr_experiment_plan)), c("x", "..."))
  testthat::expect_identical(names(formals(ledgr_snapshot_open)[1]), "db_path")
  # qlcal is a suggested dependency, never imported.
  suggests <- trimws(unlist(strsplit(utils::packageDescription("ledgr", fields = "Suggests"), "[,\n]")))
  testthat::expect_true("qlcal" %in% sub("[[:space:]]*[(].*$", "", suggests), info = "qlcal must stay in Suggests")
  testthat::expect_false("qlcal" %in% names(getNamespaceImports("ledgr")), info = "qlcal must not be imported")
})

# The history fixture's capture run and a second durable run, so review.
# ledgr-test-profile: review
testthat::test_that("history results expose their requirements, align solver weights by name and share one readiness decision", {
  ledgr_test_claim("LCL-0397", block = "LTB-0407", rule = "contract-context-inspection", kind = "reference",
                   faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "reused_lookup", "sizing_rows_after_decisions", "targets_wrong_refusal", "worker_capacity_lowered"))
  captured <- history_capture_run(reader = function(ctx) {
    list(
      fast = ledgr_history_frame(ctx, feature = "fast", lookback = 2L,
        instruments = "decision_axis"),
      fast_long = ledgr_history_frame(ctx, feature = "fast", lookback = 2L,
        instruments = "decision_axis", layout = "long"),
      close_all = ledgr_history_frame(ctx, bar = "close", lookback = Inf),
      fast_admissible = ledgr_history_frame(ctx, feature = "fast", lookback = 2L),
      fast_three = ledgr_history_frame(ctx, feature = "fast", lookback = 2L,
        instruments = "decision_axis", min_instruments = 3L)
    )
  })
  on.exit({
    close(captured$bt)
    ledgr_snapshot_close(captured$fixture$snapshot)
  }, add = TRUE)
  axis <- captured$fixture$axis
  at7 <- captured$seen[[history_iso(axis[[7L]])]]

  # Session 7: CCC is a known-inactive member on the decision axis. SMA(2) of
  # AAA (10 + k) is 15.5, 16.5 and of BBB (20 + k) 25.5, 26.5 over sessions
  # 6-7; CCC has no calculation in the window and leaves the sample.
  fast <- at7$fast
  info <- ledgr_history_info(fast)
  testthat::expect_s3_class(info, "ledgr_history_info")
  testthat::expect_identical(info$source, "feature:sma_2")
  testthat::expect_identical(info$source_kind, "feature")
  testthat::expect_identical(info$source_id, "sma_2")
  testthat::expect_identical(as.numeric(info$cutoff_utc), as.numeric(axis[[7L]]))
  testthat::expect_identical(as.numeric(info$data_start_utc), as.numeric(axis[[1L]]))
  testthat::expect_identical(as.numeric(info$window_start_utc), as.numeric(axis[[6L]]))
  testthat::expect_identical(info$requested_lookback, 2L)
  testthat::expect_identical(info$available_lookback, 2L)
  testthat::expect_identical(info$instruments, "decision_axis")
  testthat::expect_identical(info$min_observations, 2L)
  testthat::expect_identical(info$min_instruments, 1L)
  testthat::expect_true(info$passed_warmup)
  testthat::expect_identical(info$layout, "wide")
  testthat::expect_identical(info$included_ids, c("AAA", "BBB"))
  testthat::expect_identical(info$excluded_ids, "CCC")
  testthat::expect_s3_class(info$selection, "tbl_df")
  testthat::expect_identical(info$selection$instrument_id, c("AAA", "BBB", "CCC"))
  testthat::expect_identical(info$selection$included, c(TRUE, TRUE, FALSE))
  testthat::expect_true(nzchar(info$selection$exclusion_reason[[3L]]))
  testthat::expect_identical(info$selection$admissibility_reason[[3L]], "target_restricted")
  testthat::expect_true(is.logical(info$used_before_window) && length(info$used_before_window) == 1L)
  # Ordinary wide and matrix reads carry structural selection provenance,
  # not the diagnostic cell planes exposed by the explicit long request.
  testthat::expect_null(info$evidence)
  testthat::expect_identical(info$policy_identity$price_carry, 5L)
  # The accessor returns the recorded metadata, not a second reading.
  meta <- attr(fast, "ledgr_history")
  testthat::expect_identical(info$selection, tibble::as_tibble(meta$selection))
  testthat::expect_identical(info$used_before_window, meta$used_before_window)
  testthat::expect_identical(ledgr_history_info(at7$fast_long)$included_ids, c("AAA", "BBB"))
  testthat::expect_null(ledgr_history_info(at7$fast_long)$evidence)
  testthat::expect_true("calculation_valid" %in% names(at7$fast_long))
  info_printed <- utils::capture.output(print(info))
  testthat::expect_true("Excluded:     CCC (" %in% substr(info_printed, 1L, 19L))
  testthat::expect_true("# i Selection table: info$selection" %in% info_printed)

  # The print footer names the accessor.
  testthat::expect_true(
    "# i Selection, exclusions and window: ledgr_history_info(x)" %in% utils::capture.output(print(fast))
  )

  # Like the matrix adapter, the accessor refuses a result that no longer
  # matches its recorded axis and instruments.
  broken <- fast
  broken$BBB <- NULL
  testthat::expect_error(ledgr_history_info(broken), class = "ledgr_invalid_history_result")
  testthat::expect_error(ledgr_align_weights(c(0.5, 0.5), broken), class = "ledgr_invalid_history_result")
  testthat::expect_error(ledgr_history_info(data.frame(x = 1)), class = "ledgr_invalid_history_result")
  # Readiness refuses the same stale results: a result whose rows were
  # filtered keeps its class and metadata but no longer matches its recorded
  # two sessions.
  filtered <- fast[2L, , drop = FALSE]
  attr(filtered, "ledgr_history") <- attr(fast, "ledgr_history")
  class(filtered) <- class(fast)
  testthat::expect_error(ledgr_passed_warmup(filtered), class = "ledgr_invalid_history_result")
  testthat::expect_error(ledgr_passed_warmup(broken), class = "ledgr_invalid_history_result")
  # The long layout is checked the same way: keeping only AAA's rows leaves a
  # result that no longer holds its recorded instruments.
  long_filtered <- at7$fast_long[at7$fast_long$instrument_id == "AAA", , drop = FALSE]
  attr(long_filtered, "ledgr_history") <- attr(at7$fast_long, "ledgr_history")
  class(long_filtered) <- class(at7$fast_long)
  testthat::expect_error(
    ledgr_passed_warmup(long_filtered),
    class = "ledgr_invalid_history_result"
  )
  # Under the "admissible" selector CCC is not requested at session 7, so it
  # is not an excluded instrument.
  admissible_info <- ledgr_history_info(at7$fast_admissible)
  testthat::expect_identical(admissible_info$included_ids, c("AAA", "BBB"))
  testthat::expect_identical(admissible_info$excluded_ids, character())
  testthat::expect_identical(
    admissible_info$selection$requested[admissible_info$selection$instrument_id == "CCC"],
    FALSE
  )

  # Solver output becomes identified weights without colnames(): an unnamed
  # vector in the matrix column order, a named vector in any order, and a
  # one-column matrix all give AAA = 0.25, BBB = 0.75. The solution is the
  # first argument, so it pipes into the bridge, and the bridge's origin
  # names it.
  expected <- ledgr_weights(c(AAA = 0.25, BBB = 0.75), origin = "ledgr_align_weights")
  testthat::expect_identical(colnames(ledgr_history_matrix(fast)), c("AAA", "BBB"))
  testthat::expect_identical(ledgr_align_weights(c(0.25, 0.75), fast), expected)
  piped <- c(0.25, 0.75) |> ledgr_align_weights(fast)
  testthat::expect_identical(piped, expected)
  testthat::expect_identical(attr(piped, "origin"), "ledgr_align_weights")
  testthat::expect_identical(ledgr_align_weights(history = fast, solution = c(BBB = 0.75, AAA = 0.25)), expected)
  testthat::expect_identical(ledgr_align_weights(c(BBB = 0.75, AAA = 0.25), fast), expected)
  testthat::expect_identical(ledgr_align_weights(matrix(c(0.25, 0.75), ncol = 1L), fast), expected)
  testthat::expect_identical(
    ledgr_align_weights(matrix(c(0.25, 0.75), nrow = 1L, dimnames = list(NULL, c("AAA", "BBB"))), fast),
    expected
  )
  testthat::expect_identical(ledgr_align_weights(c(0.25, 0.75), at7$fast_long), expected)
  # A wrong length, wrong or duplicated names, a wider matrix, a
  # three-dimensional array and character input are alignment mismatches; a
  # missing name (empty or NA) among named weights is one too, and also
  # ledgr_invalid_args.
  for (bad in list(c(0.5, 0.25, 0.25), 1, numeric(), c(AAA = 0.5, CCC = 0.5), c(AAA = 0.5, AAA = 0.5),
                   matrix(1, 2L, 2L), "0.5", array(c(0.25, 0.75), c(1L, 1L, 2L)), c("0.25", "0.75"))) {
    testthat::expect_error(ledgr_align_weights(bad, fast), class = "ledgr_weight_alignment_mismatch")
  }
  for (bad in list(c(AAA = 0.25, 0.75), stats::setNames(c(0.25, 0.75), c("AAA", NA)),
                   matrix(c(0.25, 0.75), nrow = 1L, dimnames = list(NULL, c("", "BBB"))))) {
    cnd <- tryCatch(ledgr_align_weights(bad, fast), error = function(e) e)
    testthat::expect_s3_class(cnd, "ledgr_weight_alignment_mismatch")
    testthat::expect_s3_class(cnd, "ledgr_invalid_args")
  }
  # A missing or non-finite weight in an aligned solution refuses through
  # ledgr_weights() with ledgr_invalid_strategy_type, never the alignment
  # class; the history is validated before the solution.
  for (bad in list(c(0.5, NA), c(0.25, Inf), c(NaN, 0.75), c(BBB = -Inf, AAA = 0.25), c(NA_real_, 0.75))) {
    cnd <- tryCatch(ledgr_align_weights(bad, fast), error = function(e) e)
    testthat::expect_s3_class(cnd, "ledgr_invalid_strategy_type")
    testthat::expect_false(inherits(cnd, "ledgr_weight_alignment_mismatch"))
  }
  testthat::expect_error(ledgr_align_weights("0.5", data.frame(x = 1)), class = "ledgr_invalid_history_result")
  # Three included instruments at session 6 (CCC's inactivity is not yet
  # known): names in a cyclic order are matched by name, not by a
  # permutation of positions.
  fast6 <- captured$seen[[history_iso(axis[[6L]])]]$fast
  testthat::expect_identical(ledgr_history_info(fast6)$included_ids, c("AAA", "BBB", "CCC"))
  testthat::expect_identical(
    ledgr_align_weights(c(BBB = 0.2, CCC = 0.3, AAA = 0.5), fast6),
    ledgr_weights(c(AAA = 0.5, BBB = 0.2, CCC = 0.3), origin = "ledgr_align_weights")
  )

  # The result records its complete requirement once, and the shared warmup
  # predicate reads that decision without accepting another threshold.
  testthat::expect_true(ledgr_passed_warmup(fast))
  testthat::expect_false(ledgr_passed_warmup(at7$fast_three))
  testthat::expect_true(ledgr_passed_warmup(at7$close_all))
  at1 <- captured$seen[[history_iso(axis[[1L]])]]
  # Session 1 holds one of the two requested sessions.
  testthat::expect_false(ledgr_passed_warmup(at1$fast))

  # A strategy using all three runs at Tier 1 and turns weights into targets.
  # At session 6 CCC's inactivity is not yet known, so it is admissible and
  # its SMA (35, from a carried close) is complete: three instruments are
  # included and each gets 1/3. With AAA at 16, BBB at 26 and cash 1000 the
  # rebalance buys floor(1000 / 3 / 16) = 20 AAA and floor(1000 / 3 / 26) = 12
  # BBB, filled at session 7's open; CCC has no current close, so its share is
  # skipped and not redistributed.
  strategy <- function(ctx, params) {
    if (!identical(ctx$ts_utc, "2021-01-11T21:00:00Z")) return(ctx$hold())
    returns <- ledgr_history_frame(ctx, feature = "fast", lookback = 2L,
      min_instruments = 2L)
    if (!ledgr_passed_warmup(returns)) return(ctx$hold())
    n <- length(ledgr_history_info(returns)$included_ids)
    ledgr_target_rebalance(ctx, weights = ledgr_align_weights(rep(1 / n, n), returns))
  }
  testthat::expect_identical(ledgr_strategy_preflight(strategy)$tier, "tier_1")
  bought <- history_fixture(strategy = strategy)
  on.exit(ledgr_snapshot_close(bought$snapshot), add = TRUE)
  bt <- ledgr_run(bought$exp, run_id = "bridge-run")
  on.exit(close(bt), add = TRUE)
  fills <- as.data.frame(ledgr_results(bt, "fills"))
  testthat::expect_identical(fills$instrument_id, c("AAA", "BBB"))
  testthat::expect_identical(as.numeric(fills$qty), c(20, 12))
  testthat::expect_identical(as.numeric(fills$price), c(17, 27))
})

# A durable run to obtain a handle, so review.
# ledgr-test-profile: review
testthat::test_that("ledgr_state_reconstruct refuses a backtest object or a missing connection and names the supported call", {
  ledgr_test_claim("LCL-1501", block = "LTB-1501", rule = "contract-result-reconstruction", kind = "negative",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  bars <- data.frame(
    instrument_id = "AAA",
    ts_utc = as.POSIXct(c("2020-01-01 00:00:00", "2020-01-02 00:00:00"), tz = "UTC"),
    open = c(100, 101),
    high = c(100, 101),
    low = c(100, 101),
    close = c(100, 101),
    volume = c(1, 1),
    stringsAsFactors = FALSE
  )
  strategy <- function(ctx, params) ctx$flat()
  bt <- ledgr_test_run(
    data = bars,
    strategy = strategy,
    initial_cash = 1000,
    db_path = db_path,
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)

  testthat::expect_error(
    ledgr_state_reconstruct(bt),
    "ledgr_state_reconstruct\\(bt\\$run_id, con\\)",
    class = "ledgr_invalid_args"
  )
  testthat::expect_error(
    ledgr_state_reconstruct(bt$run_id),
    "Use ledgr_state_reconstruct\\(run_id, con\\)",
    class = "ledgr_invalid_con"
  )
})

# Kept while the maintainer settles whether test-derived-state.R covers the public wrapper; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("ledgr_state_reconstruct rebuilds positions, cash, pnl and the persisted equity curve of a run with no events", {
  ledgr_test_claim("LCL-0072", block = "LTB-0072", rule = "contract-result-reconstruction", kind = "reference")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)

  ledgr_create_schema(con)

  cfg <- list(
    db_path = ":memory:",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("AAA", "BBB")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-03T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    fill_model = list(type = "next_open", spread_bps = 0, commission_fixed = 0),
    strategy = list(id = "hold_zero")
  )
  cfg <- ledgr_test_modernize_config(cfg)

  DBI::dbExecute(
    con,
    "
    INSERT INTO runs (run_id, created_at_utc, engine_version, config_json, config_hash, status, error_msg)
    VALUES ('run-1', TIMESTAMP '2020-01-01 00:00:00', '0.1.0', ?, 'x', 'CREATED', NULL)
    ",
    params = list(canonical_json(cfg))
  )

  DBI::dbExecute(con, "INSERT INTO instruments (instrument_id) VALUES ('AAA'), ('BBB')")
  DBI::dbExecute(
    con,
    "
    INSERT INTO bars (instrument_id, ts_utc, open, high, low, close, volume)
    VALUES
      ('AAA', TIMESTAMP '2020-01-01 00:00:00', 1, 1, 1, 1, 100),
      ('AAA', TIMESTAMP '2020-01-02 00:00:00', 1, 1, 1, 1, 100),
      ('AAA', TIMESTAMP '2020-01-03 00:00:00', 1, 1, 1, 1, 100),
      ('BBB', TIMESTAMP '2020-01-01 00:00:00', 2, 2, 2, 2, 100),
      ('BBB', TIMESTAMP '2020-01-02 00:00:00', 2, 2, 2, 2, 100),
      ('BBB', TIMESTAMP '2020-01-03 00:00:00', 2, 2, 2, 2, 100)
    "
  )

  out <- ledgr_state_reconstruct("run-1", con)
  testthat::expect_true(is.list(out))
  testthat::expect_true(all(c("positions", "cash", "pnl", "equity_curve") %in% names(out)))
  testthat::expect_equal(nrow(out$equity_curve), 3)
  testthat::expect_equal(nrow(out$positions), 2)

  eq_rows <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = 'run-1'")$n[[1]]
  testthat::expect_equal(eq_rows, 3)
})
