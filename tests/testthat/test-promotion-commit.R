# Promotion commit.
# contracts.md#contract-promotion-commit
#
# Reference: literal fields, hand arithmetic and preserved recorded expectations.
# Invariant: identity, round trips and parity with canonical R runs.
# Negative: contracted refusals and forbidden writes or partial results.
#
# Not tested here: candidate construction (test-promotion-candidate-evidence.R),
# eligibility (test-promotion-selection-status.R), and fold economics
# (test-fold-accounting.R).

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

ledgr_sweep_artifact_counts <- function(snapshot) {
  con <- get_connection(snapshot)
  tables <- c("runs", "ledger_events", "equity_curve", "run_telemetry")
  stats::setNames(vapply(tables, function(table) {
    if (!DBI::dbExistsTable(con, table)) {
      return(0L)
    }
    as.integer(DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s", table))$n[[1]])
  }, integer(1)), tables)
}

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("promoted runs write and read durable promotion context", {
  ledgr_test_claim("LCL-1812", block = "LTB-1812",
    rule = "contract-promotion-commit", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  local({
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    ctx$flat()
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, params = list(), run_id = "direct-run")
  on.exit(close(bt), add = TRUE)

  calls$n <- 0L
  testthat::expect_null(ledgr_promotion_context(bt))
  testthat::expect_identical(calls$n, 0L)
  testthat::expect_null(ledgr_run_promotion_context(exp, "direct-run"))
  testthat::expect_identical(calls$n, 0L)
  info <- ledgr_run_info(snapshot, "direct-run")
  testthat::expect_null(info$promotion_context)
  testthat::expect_identical(calls$n, 0L)
  })

  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  results <- ledgr_sweep(exp, grid, seed = 123L)
  selection <- results[c(2, 1), ]
  candidate <- ledgr_candidate(selection, 1)

  bt <- ledgr_promote(
    exp,
    candidate,
    run_id = "promoted-context-run",
    note = "selected from reordered view"
  )
  on.exit(close(bt), add = TRUE)

  context <- ledgr_promotion_context(bt)
  testthat::expect_type(context, "list")
  testthat::expect_identical(context$promotion_context_version, "ledgr_promotion_v3")
  testthat::expect_identical(context$source, "ledgr_promote")
  testthat::expect_identical(context$note, "selected from reordered view")
  testthat::expect_identical(context$selected_candidate$candidate_id, "b")
  testthat::expect_identical(context$selected_candidate$candidate_row, 2)
  testthat::expect_identical(context$selected_candidate$params_json, as.character(canonical_json(list(qty = 2))))
  testthat::expect_identical(context$source_sweep$sweep_id, attr(results, "sweep_id"))

  summary_ids <- vapply(context$candidate_summary, `[[`, character(1), "candidate_id")
  testthat::expect_identical(summary_ids, c("b", "a"))
  summary_rows <- vapply(context$candidate_summary, `[[`, numeric(1), "candidate_row")
  testthat::expect_identical(summary_rows, c(2, 1))
  testthat::expect_identical(context$candidate_summary[[1]]$params_json, as.character(canonical_json(list(qty = 2))))
  testthat::expect_identical(context$candidate_summary[[2]]$params_json, as.character(canonical_json(list(qty = 1))))

  by_store <- ledgr_run_promotion_context(exp, "promoted-context-run")
  testthat::expect_identical(by_store$selected_candidate$candidate_id, "b")

  bt_no_note <- ledgr_promote(exp, candidate, run_id = "promoted-context-no-note")
  on.exit(close(bt_no_note), add = TRUE)
  context_no_note <- ledgr_promotion_context(bt_no_note)
  testthat::expect_null(context_no_note$note)

  info <- ledgr_run_info(snapshot, "promoted-context-run")
  testthat::expect_identical(info$promotion_context$source_sweep$sweep_id, attr(results, "sweep_id"))

  testthat::expect_s3_class(bt, "ledgr_backtest")
  testthat::expect_identical(bt$config$strategy_params, list(qty = 2))
  testthat::expect_identical(bt$config$engine$seed, candidate$execution_seed)
  testthat::expect_identical(attr(bt, "promotion_note"), "selected from reordered view")
  testthat::expect_null(attr(bt_no_note, "promotion_note", exact = TRUE))
  testthat::expect_error(
    ledgr_promote(exp, candidate, run_id = "empty-note", note = ""),
    class = "ledgr_invalid_args"
  )



  local({
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    rlang::warn("candidate warning", class = "ledgr_test_promotion_warning")
    ctx$flat()
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))
  results <- ledgr_sweep(exp, grid)
  candidate <- ledgr_candidate(results, "candidate")

  bt <- suppressWarnings(ledgr_promote(exp, candidate, run_id = "warning-context-run"))
  on.exit(close(bt), add = TRUE)
  context <- ledgr_promotion_context(bt)

  testthat::expect_identical(context$candidate_summary[[1]]$n_warnings, 3L)
  testthat::expect_true(is.character(context$candidate_summary[[1]]$warning_classes))
  testthat::expect_true("ledgr_test_promotion_warning" %in% context$candidate_summary[[1]]$warning_classes)
  })

  local({
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:2)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  features <- ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("n")))
  strategy <- function(ctx, params) {
    x <- ctx$signal[["AAA"]]
    targets <- ctx$flat()
    if (ledgr_passed_warmup(x)) {
      targets["AAA"] <- params$qty
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy, features = features, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_cross(
    features = ledgr_feature_grid(n = 2L),
    strategy = ledgr_strategy_grid(qty = 1)
  )
  sweep <- ledgr_sweep(exp, grid)
  candidate <- ledgr_candidate(sweep, 1)

  bt <- ledgr_promote(exp, candidate, run_id = "promoted-active-alias")
  on.exit(close(bt), add = TRUE)

  testthat::expect_identical(bt$config$feature_params, list(n = 2L))
  testthat::expect_identical(bt$config$strategy_params, list(qty = 1))
  testthat::expect_identical(
    ledgr:::ledgr_alias_map_from_json(bt$config$alias_map_json),
    c(signal = "sma_2")
  )
  context <- ledgr_promotion_context(bt)
  testthat::expect_identical(
    context$selected_candidate$feature_params_json,
    as.character(canonical_json(list(n = 2L)))
  )
  })
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("promotion context write failures warn without rolling back the run", {
  ledgr_test_claim("LCL-1813", block = "LTB-1813",
    rule = "contract-promotion-commit", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append"))
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  candidate <- ledgr_candidate(ledgr_sweep(exp, ledgr_grid_named(candidate = list(strategy = list()))), "candidate")
  candidate$selection_view$params[[1]] <- list(non_serializable = new.env(parent = emptyenv()))

  bt <- NULL
  testthat::expect_warning(
    bt <- ledgr_promote(exp, candidate, run_id = "context-write-failed"),
    class = "ledgr_promotion_context_write_failed"
  )
  on.exit(close(bt), add = TRUE)
  testthat::expect_s3_class(bt, "ledgr_backtest")
  con <- get_connection(snapshot)
  row <- DBI::dbGetQuery(con, "SELECT status FROM runs WHERE run_id = 'context-write-failed'")
  testthat::expect_identical(row$status[[1]], "DONE")
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("sweep candidate key supports later durable materialization", {
  ledgr_test_claim("LCL-1857", block = "LTB-1857",
    rule = "contract-promotion-commit", kind = "reference",
    faults = c("drop_hold", "reused_lookup"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars(5L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  ind <- ledgr_indicator(
    id = "custom_close",
    fn = function(window) tail(window$close, 1),
    requires_bars = 1
  )
  strategy <- function(ctx, params) {
    value <- ctx[["custom_close"]][["AAA"]]
    targets <- ctx$flat()
    if (!is.na(value) && value > params$threshold) {
      targets["AAA"] <- params$qty
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, features = list(ind), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list(qty = 1, threshold = 102)))

  before_counts <- ledgr_sweep_artifact_counts(snapshot)
  results <- ledgr_sweep(exp, grid, seed = 123L)
  after_sweep_counts <- ledgr_sweep_artifact_counts(snapshot)
  candidate <- ledgr_candidate(results, "candidate")
  key <- ledgr_candidate_reproduction_key(candidate)

  testthat::expect_identical(before_counts, after_sweep_counts)
  testthat::expect_s3_class(key, "ledgr_candidate_reproduction_key")
  testthat::expect_identical(key$reproduction_key_version, "ledgr_candidate_reproduction_key_v2")
  testthat::expect_identical(key$source_sweep$sweep_id, attr(results, "sweep_id"))
  testthat::expect_identical(key$candidate$candidate_id, "candidate")
  testthat::expect_identical(key$candidate$candidate_row, 1L)
  testthat::expect_identical(key$candidate$params, list(qty = 1, threshold = 102))
  testthat::expect_identical(key$candidate$feature_params, candidate$feature_params)
  testthat::expect_identical(key$snapshot$snapshot_id, snapshot$snapshot_id)
  testthat::expect_identical(key$snapshot$snapshot_hash, attr(results, "snapshot_hash"))
  testthat::expect_identical(key$selector$universe, "AAA")
  testthat::expect_identical(key$strategy$strategy_hash, attr(results, "strategy_hash"))
  testthat::expect_identical(key$features$feature_set_hash, candidate$provenance$feature_set_hash)
  testthat::expect_identical(key$features$feature_union_hash, attr(results, "feature_union_hash"))
  testthat::expect_identical(key$features$feature_fingerprints, candidate$feature_fingerprints)
  testthat::expect_identical(key$risk$risk_chain_hash, candidate$provenance$risk_chain_hash)
  testthat::expect_identical(key$risk$risk_plan_json, candidate$provenance$risk_plan_json)
  testthat::expect_true(nzchar(key$engine$feature_engine_version))
  testthat::expect_identical(key$seed$execution_seed, candidate$execution_seed)
  testthat::expect_identical(key$seed$master_seed, 123L)
  testthat::expect_identical(key$seed$seed_contract, "ledgr_seed_v2")
  testthat::expect_identical(key$metric_context$metric_context_hash, attr(results, "metric_context_hash"))

  bt <- ledgr_promote(exp, candidate, run_id = "materialized-candidate")
  on.exit(close(bt), add = TRUE)
  after_promote_counts <- ledgr_sweep_artifact_counts(snapshot)

  testthat::expect_gt(after_promote_counts[["runs"]], after_sweep_counts[["runs"]])
  testthat::expect_gt(after_promote_counts[["ledger_events"]], after_sweep_counts[["ledger_events"]])
  testthat::expect_gt(after_promote_counts[["equity_curve"]], after_sweep_counts[["equity_curve"]])
  equity <- ledgr_results(bt, "equity")
  testthat::expect_equal(equity$equity[[nrow(equity)]], results$final_equity[[1]], tolerance = 1e-12)
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_promote validates same-snapshot provenance when requested", {
  ledgr_test_claim("LCL-1858", block = "LTB-1858",
    rule = "contract-promotion-commit", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars(2L))
  other_bars <- ledgr_sweep_test_bars(2L)
  other_bars$open <- other_bars$open + 10
  other_bars$high <- other_bars$high + 10
  other_bars$low <- other_bars$low + 10
  other_bars$close <- other_bars$close + 10
  other_snapshot <- ledgr_snapshot_from_df(other_bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(other_snapshot), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  other_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), other_snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))
  candidate <- ledgr_candidate(ledgr_sweep(exp, grid), "candidate")

  testthat::expect_error(
    ledgr_promote(other_exp, candidate, run_id = "wrong-snapshot"),
    regexp = "require_same_snapshot = FALSE",
    class = "ledgr_candidate_snapshot_mismatch"
  )

  bt_cross <- ledgr_promote(
    other_exp,
    candidate,
    run_id = "cross-snapshot-explicit",
    require_same_snapshot = FALSE
  )
  on.exit(close(bt_cross), add = TRUE)
  testthat::expect_s3_class(bt_cross, "ledgr_backtest")

  candidate$provenance$snapshot_hash <- NULL
  testthat::expect_error(
    ledgr_promote(exp, candidate, run_id = "missing-snapshot"),
    class = "ledgr_candidate_missing_snapshot_hash"
  )
})
