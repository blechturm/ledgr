# Execution event staging.
# contracts.md#contract-execution-event-staging
#
# Reference: literal fields, hand arithmetic and preserved recorded expectations.
# Invariant: identity, round trips and parity with canonical R runs.
# Negative: contracted refusals and forbidden writes or partial results.
#
# Not tested here: fold publication (test-fold-carrier.R), pulse seeds
# (test-fold-pulse-seeds.R), and committed-run storage (test-persistence-*.R).

ledgr_parallel_sweep_artifact_counts <- function(snapshot) {
  con <- get_connection(snapshot)
  tables <- c("runs", "ledger_events", "equity_curve", "run_telemetry")
  stats::setNames(vapply(tables, function(table) {
    if (!DBI::dbExistsTable(con, table)) {
      return(0L)
    }
    as.integer(DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s", table))$n[[1]])
  }, integer(1)), tables)
}

ledgr_parallel_sweep_comparable <- function(x) {
  volatile <- c(
    "warnings", "provenance", "t_engine", "t_results", "t_fills_extract",
    "staged_invariant_bytes", "staged_payload_census", "history_worker_support"
  )
  out <- as.data.frame(x[, !names(x) %in% volatile, drop = FALSE])
  out$params <- vapply(out$params, ledgr:::canonical_json, character(1))
  out$feature_params <- vapply(out$feature_params, ledgr:::canonical_json, character(1))
  out$feature_fingerprints <- vapply(
    out$feature_fingerprints,
    function(x) ledgr:::canonical_json(as.list(x)),
    character(1)
  )
  attr(out, "sweep_id") <- NULL
  attr(out, "snapshot_id") <- NULL
  attr(out, "snapshot_hash") <- NULL
  attr(out, "strategy_hash") <- NULL
  attr(out, "staged_invariant_bytes") <- NULL
  attr(out, "staged_payload_census") <- NULL
  attr(out, "history_worker_support") <- NULL
  out
}

ledgr_parallel_sweep_reproduction_key_comparable <- function(key) {
  key$source_sweep$sweep_id <- "<sweep-id>"
  key
}

ledgr_skip_parallel_sweep_under_covr <- function() {
  testthat::skip_if(
    requireNamespace("covr", quietly = TRUE) && covr::in_covr(),
    paste(
      "mirai-backed parallel sweep is covered by ordinary CI;",
      "covr subprocess tracing can corrupt coverage shard readback."
    )
  )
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

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("workers > 1 without mirai fails loudly and actionably", {
  ledgr_test_claim("LCL-1807", block = "LTB-1807",
    rule = "contract-execution-event-staging", kind = "negative")
  strategy <- function(ctx, params) ctx$flat()
  preflight <- ledgr_strategy_preflight(strategy)

  err <- testthat::capture_error(
    ledgr:::ledgr_parallel_worker_setup(
      workers = 2L,
      preflight = preflight,
      backend_available = FALSE
    )
  )

  testthat::expect_s3_class(err, "ledgr_parallel_backend_missing")
  testthat::expect_match(conditionMessage(err), "install.packages(\"mirai\")", fixed = TRUE)
  testthat::expect_match(conditionMessage(err), "workers = 1", fixed = TRUE)

  plan <- ledgr:::ledgr_parallel_worker_setup(
    workers = 1L,
    preflight = preflight,
    backend_available = FALSE
  )

  testthat::expect_s3_class(plan, "ledgr_parallel_worker_setup")
  testthat::expect_identical(plan$workers, 1L)
  testthat::expect_identical(plan$backend, "sequential")
  testthat::expect_false(plan$initialized)
  testthat::expect_identical(plan$actions, "sequential")
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("worker setup dry runs report setup actions and missing packages", {
  ledgr_test_claim("LCL-1808", block = "LTB-1808",
    rule = "contract-execution-event-staging", kind = "reference")
  local({
  strategy <- function(ctx, params) {
    yyjsonr::write_json_str(
      list(qty = 1),
      opts = yyjsonr::opts_write_json(auto_unbox = TRUE)
    )
    ctx$flat()
  }
  preflight <- ledgr_strategy_preflight(strategy)

  plan <- ledgr:::ledgr_parallel_worker_setup(
    workers = 2L,
    preflight = preflight,
    worker_packages = "yyjsonr",
    backend_available = TRUE,
    dry_run = TRUE
  )

  testthat::expect_s3_class(plan, "ledgr_parallel_worker_setup")
  testthat::expect_identical(plan$workers, 2L)
  testthat::expect_identical(plan$backend, "mirai")
  testthat::expect_false(plan$initialized)
  testthat::expect_true(any(plan$actions %in% c("pkgload::load_all", "library:ledgr")))
  testthat::expect_true("requireNamespace:yyjsonr" %in% plan$actions)
  testthat::expect_true("library:yyjsonr" %in% plan$actions)
  })

  local({
  strategy <- function(ctx, params) ctx$flat()
  preflight <- ledgr_strategy_preflight(strategy)

  err <- testthat::capture_error(
    ledgr:::ledgr_parallel_worker_setup(
      workers = 2L,
      preflight = preflight,
      worker_packages = "ledgrDefinitelyMissingPkg",
      backend_available = TRUE,
      dry_run = TRUE
    )
  )

  testthat::expect_s3_class(err, "ledgr_parallel_worker_package_missing")
  testthat::expect_match(conditionMessage(err), "ledgrDefinitelyMissingPkg", fixed = TRUE)
  })
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("parallel sweep constructs opening lots identically to sequential", {
  ledgr_test_claim("LCL-1824", block = "LTB-0025",
    rule = "contract-execution-event-staging", kind = "reference",
    faults = c("batch_fault", "control_simple_unrelated_error", "control_unrelated", "cost_columns_short", "fault_before_append", "simple_close_sign", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered", "zv_valued_prefix_reported"))
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  ledgr_skip_parallel_sweep_under_covr()
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- if (!is.null(ctx$pulse_seed) && ctx$pulse_seed %% params$modulus == 0L) {
      params$qty
    } else {
      0
    }
    targets
  }
  exp <- ledgr_experiment(
    snapshot,
    strategy,
    opening = ledgr_opening(
      cash = 10000,
      positions = c(AAA = 2),
      cost_basis = c(AAA = 99)
    ),
    cost_model = ledgr_cost_zero()
  )
  grid <- ledgr_grid_named(
    a = list(strategy = list(qty = 1, modulus = 2L)),
    b = list(strategy = list(qty = 2, modulus = 3L)),
    c = list(strategy = list(qty = 3, modulus = 5L))
  )

  sequential <- ledgr_sweep(exp, grid, seed = 123L)
  parallel_two <- ledgr_sweep(exp, grid, seed = 123L, workers = 2L)
  parallel_three <- ledgr_sweep(exp, grid, seed = 123L, workers = 3L)

  testthat::expect_equal(
    ledgr_parallel_sweep_comparable(parallel_two),
    ledgr_parallel_sweep_comparable(sequential)
  )
  testthat::expect_equal(
    ledgr_parallel_sweep_comparable(parallel_three),
    ledgr_parallel_sweep_comparable(sequential)
  )
  testthat::expect_identical(parallel_two$candidate_id, c("a", "b", "c"))
  testthat::expect_identical(parallel_three$candidate_id, c("a", "b", "c"))
  testthat::expect_identical(parallel_two$candidate_row, 1:3)
  testthat::expect_identical(parallel_three$candidate_row, 1:3)

  explicit_one <- ledgr_sweep(exp, grid, seed = 123L, workers = 1L)
  testthat::expect_equal(ledgr_parallel_sweep_comparable(explicit_one), ledgr_parallel_sweep_comparable(sequential))
  for (id in sequential$candidate_id) {
    seq_key <- ledgr_candidate_reproduction_key(ledgr_candidate(sequential, id))
    par_key <- ledgr_candidate_reproduction_key(ledgr_candidate(parallel_two, id))
    testthat::expect_identical(ledgr_parallel_sweep_reproduction_key_comparable(par_key),
      ledgr_parallel_sweep_reproduction_key_comparable(seq_key))
  }
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("parallel sweep preserves warning and failure row association", {
  ledgr_test_claim("LCL-1825", block = "LTB-1825",
    rule = "contract-execution-event-staging", kind = "reference")
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  ledgr_skip_parallel_sweep_under_covr()
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    if (isTRUE(params$fail)) {
      stop(sprintf("boom-%s", params$id))
    }
    if (isTRUE(params$warn)) {
      warning(sprintf("warn-%s", params$id))
    }
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    risk_chain = ledgr_risk_max_weight(0.50),
    cost_model = ledgr_cost_zero()
  )
  grid <- ledgr_grid_named(
    ok = list(strategy = list(id = "ok", qty = 1, warn = FALSE, fail = FALSE)),
    noisy = list(strategy = list(id = "noisy", qty = 1, warn = TRUE, fail = FALSE)),
    bad = list(strategy = list(id = "bad", qty = 1, warn = FALSE, fail = TRUE)),
    tail = list(strategy = list(id = "tail", qty = 2, warn = FALSE, fail = FALSE))
  )

  out <- ledgr_sweep(exp, grid, seed = 123L, workers = 2L)

  testthat::expect_identical(out$candidate_id, c("ok", "noisy", "bad", "tail"))
  testthat::expect_identical(out$candidate_row, 1:4)
  testthat::expect_identical(out$status, c("DONE", "DONE", "FAILED", "DONE"))
  testthat::expect_true(length(out$warnings[[1]]) == 0L)
  testthat::expect_true(any(grepl("warn-noisy", vapply(out$warnings[[2]], conditionMessage, character(1)), fixed = TRUE)))
  testthat::expect_true(length(out$warnings[[3]]) == 0L)
  testthat::expect_match(out$error_msg[[3]], "boom-bad", fixed = TRUE)
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("parallel sweep workers do not write persistent artifacts", {
  ledgr_test_claim("LCL-1826", block = "LTB-1826",
    rule = "contract-execution-event-staging", kind = "reference")
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  ledgr_skip_parallel_sweep_under_covr()
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  before <- ledgr_parallel_sweep_artifact_counts(snapshot)
  out <- ledgr_sweep(exp, grid, seed = 123L, workers = 2L)
  after <- ledgr_parallel_sweep_artifact_counts(snapshot)

  testthat::expect_identical(out$status, c("DONE", "DONE"))
  testthat::expect_identical(after, before)
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("parallel sweep rejects ambient RNG strategies", {
  ledgr_test_claim("LCL-1827", block = "LTB-1827",
    rule = "contract-execution-event-staging", kind = "negative")
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  ledgr_skip_parallel_sweep_under_covr()
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (stats::runif(1) > 0.5) {
      targets["AAA"] <- 1
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))

  err <- testthat::capture_error(ledgr_sweep(exp, grid, workers = 2L))
  testthat::expect_s3_class(err, "ledgr_strategy_ambient_rng_parallel")
  testthat::expect_s3_class(err, "ledgr_strategy_preflight_error")
  testthat::expect_match(conditionMessage(err), "ctx$pulse_seed", fixed = TRUE)
})

testthat::test_that("parallel task interruption discards partial results", {
  ledgr_test_claim("LCL-1828", block = "LTB-1828",
    rule = "contract-execution-event-staging", kind = "negative")
  stopped <- FALSE
  tasks <- list(
    list(run_id = "first"),
    list(run_id = "second")
  )
  submit <- function(task) task
  value <- function(promise) {
    signalCondition(structure(
      list(message = "simulated interrupt", call = NULL),
      class = c("interrupt", "condition")
    ))
    list(row = NULL, warnings = list(), error = NULL)
  }
  cleanup <- function() {
    stopped <<- TRUE
  }

  err <- testthat::capture_error(
    ledgr:::ledgr_sweep_eval_candidate_tasks_parallel(
      tasks = tasks,
      workers = 2L,
      submit = submit,
      value = value,
      cleanup = cleanup
    )
  )

  testthat::expect_s3_class(err, "ledgr_parallel_sweep_interrupted")
  testthat::expect_s3_class(err, "ledgr_parallel_error")
  testthat::expect_match(conditionMessage(err), "Discarding partial worker results", fixed = TRUE)
  testthat::expect_true(stopped)
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_sweep returns ordered summary rows without store writes", {
  ledgr_test_claim("LCL-1853", block = "LTB-1853",
    rule = "contract-execution-event-staging", kind = "reference",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  before_counts <- ledgr_sweep_artifact_counts(snapshot)
  before_telemetry <- ls(ledgr:::.ledgr_telemetry_registry, all.names = TRUE)
  out <- ledgr_sweep(exp, grid, seed = 123L)
  after_counts <- ledgr_sweep_artifact_counts(snapshot)
  after_telemetry <- ls(ledgr:::.ledgr_telemetry_registry, all.names = TRUE)

  testthat::expect_s3_class(out, "ledgr_sweep_results")
  testthat::expect_identical(out$candidate_id, c("a", "b"))
  testthat::expect_identical(out$candidate_row, 1:2)
  testthat::expect_identical(out$status, c("DONE", "DONE"))
  testthat::expect_true(all(is.finite(out$final_equity)))
  testthat::expect_true(all(is.finite(out$total_return)))
  testthat::expect_true(all(!is.na(out$execution_seed)))
  testthat::expect_identical(attr(out, "evaluation_scope"), "exploratory")
  testthat::expect_identical(before_counts, after_counts)
  testthat::expect_identical(before_telemetry, after_telemetry)
})
