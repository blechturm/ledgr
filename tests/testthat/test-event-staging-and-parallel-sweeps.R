# contracts.md#contract-execution-event-staging
# Independent reference: opening two shares at basis 8, sold at 10, leaves
# 1020 cash; one share bought at 10 and marked at 12 ends at 1022.

test_that("worker setup names missing dependencies and supports sequential execution without mirai", {
  preflight <- ledgr::ledgr_strategy_preflight(function(ctx, params) ctx$flat())
  e <- expect_error(ledgr:::ledgr_parallel_worker_setup(2L, preflight, backend_available = FALSE),
    class = "ledgr_parallel_backend_missing")
  expect_match(conditionMessage(e), "install.packages(\"mirai\")", fixed = TRUE)
  expect_match(conditionMessage(e), "workers = 1", fixed = TRUE)
  setup <- ledgr:::ledgr_parallel_worker_setup(1L, preflight, backend_available = FALSE)
  expect_identical(setup$backend, "sequential")
  expect_false(setup$initialized)
  e <- expect_error(ledgr:::ledgr_parallel_worker_setup(2L, preflight,
    worker_packages = "ledgrMissingDependency", backend_available = TRUE, dry_run = TRUE),
    class = "ledgr_parallel_worker_package_missing")
  expect_match(conditionMessage(e), "ledgrMissingDependency", fixed = TRUE)
})

test_that("parallel candidates keep order, opening economics, risk identity and their own warnings and errors", {
  skip_if_not_installed("mirai")
  snapshot <- session_snapshot(list(AAA = c(10, 10, 12)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (params$qty < 0) rlang::abort("negative candidate", class = "candidate_negative")
    if (params$qty == 1) warning("one share warning")
    c(AAA = params$qty)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy,
    opening = ledgr::ledgr_opening(1000, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    risk_chain = ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap")), cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(sell = list(strategy = list(qty = 0, cap = 0.5)),
    warn = list(strategy = list(qty = 1, cap = 0.5)), bad = list(strategy = list(qty = -1, cap = 0.5)))
  for (workers in c(1L, 2L)) {
    sweep <- ledgr::ledgr_sweep(exp, grid, workers = workers, seed = 12L)
    expect_identical(sweep$candidate_id, c("sell", "warn", "bad"))
    expect_identical(sweep$candidate_row, 1:3)
    expect_identical(sweep$status, c("DONE", "DONE", "FAILED"))
    expect_identical(sweep$final_equity, c(1020, 1022, NA_real_))
    expect_length(sweep$warnings[[1]], 0L)
    expect_identical(vapply(sweep$warnings[[2]], conditionMessage, ""), rep("one share warning", 3L))
    expect_match(sweep$error_msg[[3]], "negative candidate", fixed = TRUE)
    expect_length(unique(sweep$risk_chain_hash), 1L)
    expect_identical(sweep$risk_chain_hash[[1]], exp$risk_chain_hash)
    expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
    con <- ledgr:::get_connection(snapshot)
    for (table in c("runs", "ledger_events", "equity_curve", "run_telemetry", "run_promotion_context")) {
      expect_equal(DBI::dbGetQuery(con, paste("SELECT COUNT(*) AS n FROM", table))$n, 0, tolerance = 0)
    }
    if (workers == 1L) seeds <- sweep$execution_seed else expect_identical(sweep$execution_seed, seeds)
  }
})

test_that("ambient RNG refuses parallel admission and an interruption discards partial results", {
  skip_if_not_installed("mirai")
  snapshot <- session_snapshot(list(AAA = c(10, 10)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = stats::runif(1)),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_sweep(exp, data.frame(row.names = 1), workers = 2L),
    "ctx$pulse_seed", fixed = TRUE, class = "ledgr_strategy_ambient_rng_parallel")
  stopped <- FALSE
  received <- 0L
  # The existing submission/value boundary fails after one value has returned.
  # No mocked value supplies the asserted result: the assertion is the refusal.
  e <- expect_error(ledgr:::ledgr_sweep_eval_candidate_tasks_parallel(
    tasks = list(list(id = "a"), list(id = "b")), workers = 2L,
    submit = identity, value = function(task) {
      received <<- received + 1L
      if (received == 2L) rlang::interrupt()
      list(row = NULL, warnings = list(), error = NULL)
    }, cleanup = function() stopped <<- TRUE), class = "ledgr_parallel_sweep_interrupted")
  expect_true(stopped)
  expect_identical(received, 2L)
  expect_match(conditionMessage(e), "Discarding partial worker results", fixed = TRUE)
})

test_that("staged history descriptors refuse missing keys, changed owners and changed content", {
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  substrate$feature_projection <- list(feature_engine_version = "test", feature_values = list())
  key <- ledgr:::ledgr_history_stage_identity(substrate, "owner")
  invariant <- list(history_substrate = substrate, pulses_posix = substrate$axis,
    availability_config = exp$availability, snapshot_hash = substrate$snapshot_hash,
    staged_owner_id = "owner", staged_invariant_identity = key)
  ledgr:::ledgr_history_worker_clear()
  on.exit(ledgr:::ledgr_history_worker_clear(), add = TRUE)
  expect_error(ledgr:::ledgr_history_worker_take(key), class = "ledgr_staged_history_mismatch")
  ledgr:::ledgr_history_worker_stage(invariant, key)
  expect_identical(ledgr:::ledgr_history_worker_take(key)$history_substrate$snapshot_hash, substrate$snapshot_hash)
  expect_error(ledgr:::ledgr_sweep_worker_eval_candidate_task(list(staged_invariant_identity = "wrong")),
    class = "ledgr_staged_history_mismatch")
  changed <- invariant
  changed$staged_owner_id <- "other"
  expect_error(ledgr:::ledgr_history_worker_stage(changed, key), class = "ledgr_staged_history_mismatch")
  changed <- invariant
  changed$history_substrate$snapshot_hash <- "wrong"
  expect_error(ledgr:::ledgr_history_worker_stage(changed, key), class = "ledgr_staged_history_mismatch")
})

test_that("memory diagnostic filtering keeps original sequence numbers and an empty NULL shape", {
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("diagnostics"))
  expect_null(handler$diagnostics())
  rows <- data.frame(run_id = "diagnostics", diagnostic_seq = 1:4,
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 0:3, instrument_id = "AAA",
    stage = c("decision", "decision", "decision", "valuation"),
    outcome = c("recorded", "recorded", "recorded", "stopped"),
    reason_code = c("decision_recorded", "decision_recorded", "decision_recorded", "valuation_horizon_exhausted"),
    quantity = c(1, 1, 1, NA_real_), price = 10,
    mark_source = c("current_close", "stale_close", "frozen_close", ""), mark_age = c(0L, 1L, 2L, NA_integer_))
  handler$write_run_diagnostics(rows)
  kept <- handler$diagnostics()
  expect_identical(kept$diagnostic_seq, 2:4)
  expect_identical(kept$mark_source, c("stale_close", "frozen_close", ""))
  expect_identical(kept$quantity, c(1, 1, NA_real_))
})
