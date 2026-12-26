# contracts.md#contract-execution-event-staging, with the sequential/parallel completion
# payload of contracts.md#contract-result-return-panels and the failed-candidate
# isolation of contracts.md#contract-persistence-fold-evidence
# Independent reference: opening two shares at basis 8, sold at 10, leaves
# 1020 cash; one share bought at 10 and marked at 12 ends at 1022.

test_that("public runs transfer accepted cash rows once and memory sweeps count them with fills", {
  for (n in c(2L, 3L)) {
    dividends <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = paste0("dividend-", seq_len(n)),
      subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
      entitlement_time = as.POSIXct("2020-01-01 16:00:00", tz = "UTC"),
      effective_time = as.POSIXct("2020-01-01 16:00:00", tz = "UTC"),
      knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"), complete = TRUE,
      provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE,
      source = "declared"))
    snapshot <- availability_snapshot(list(AAA = rep(10, 4)), families = list(dividends),
      venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      c(AAA = if (ctx$ts_utc < "2020-01-02") 2 else 0)
    }, opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_fixed_fee(1))
    run <- ledgr::ledgr_run(exp)
    on.exit(close(run), add = TRUE)
    ledger <- ledgr::ledgr_results(run, "ledger")
    expect_identical(ledger$event_seq, seq_len(n + 3L))
    cash <- ledger[which(ledger$source == "corporate_action_cash"), ]
    expect_identical(nrow(cash), n)
    expect_identical(cash$cash_delta, rep(1, n))
    expect_identical(ledgr::ledgr_results(run, "fills")$qty, c(1, 2))
    # Liquidate the opening share (10), receive n dividends, pay two fees.
    expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1008 + n)
    sweep <- ledgr::ledgr_sweep(exp, data.frame(row.names = 1))
    if (n == 2L) {
      expect_identical(sweep$status, "DONE")
      expect_identical(sweep$final_equity, 1010)
    } else {
      # Four pulses leave room for four new rows beyond the opening event.
      # Three cash rows plus two fills exceed it; durable fills alone fit.
      expect_identical(sweep$status, "FAILED")
      expect_identical(sweep$error_class, "ledgr_event_buffer_capacity_exceeded")
    }
    expect_equal(DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT COUNT(*) AS n FROM ledger_events")$n,
      n + 3, tolerance = 0)
    close(run)
    ledgr::ledgr_snapshot_close(snapshot)
  }
})

test_that("public runs and sweeps transfer every committed fill once across the batch boundary", {
  # 257 instruments trade on each of 256 executable pulses: 65,792 fills,
  # more than one 65,536-row batch can hold, so the transfer splits them.
  ids <- sprintf("I%03d", 1:257)
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(stats::setNames(rep(list(rep(1, 257)), 257), ids)),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    k <- ctx$state$k + 1L
    targets <- ctx$flat()
    targets[] <- k %% 2L
    ledgr::ledgr_strategy_result(targets, k = k)
  }, opening = ledgr::ledgr_opening(100000), portfolio_state = list(k = 0L),
    cost_model = ledgr::ledgr_cost_fixed_fee(1))
  append <- DBI::dbAppendTable
  local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
    if (inherits(name, "Id") && identical(name@name[["table"]], "ledger_events") && nrow(value) > 65536L) stop("oversized event batch")
    append(conn, name, value, ...)
  }, .package = "DBI")
  run <- ledgr::ledgr_run(exp, run_id = "batched")
  on.exit(close(run), add = TRUE)
  ledger <- ledgr::ledgr_results(run, "ledger")
  fills <- ledgr::ledgr_results(run, "fills")
  expect_identical(nrow(ledger), 65792L)
  expect_identical(ledger$event_seq, 1:65792)
  expect_identical(anyDuplicated(ledger$event_id), 0L)
  expect_identical(ledger$instrument_id, rep(ids, 256L))
  expect_identical(ledger$ts_utc, rep(as.POSIXct("2020-01-02", tz = "UTC") + 86400 * 0:255, each = 257L))
  expect_identical(ledger$position_delta, rep(rep(c(1, -1), each = 257L), 128L))
  expect_identical(ledger$cash_delta, rep(rep(c(-2, 0), each = 257L), 128L))
  expect_identical(fills$event_seq, 1:65792)
  expect_identical(fills$action, rep(rep(c("OPEN", "CLOSE"), each = 257L), 128L))
  expect_identical(fills$fee, rep(1, 65792L))
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 34208)
  sweep <- ledgr::ledgr_sweep(exp, data.frame(row.names = 1))
  expect_identical(sweep$status, "DONE")
  expect_identical(sweep$final_equity, 34208)
  expect_equal(sweep$n_trades, 32896, tolerance = 0)
  expect_equal(DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT COUNT(*) AS n FROM ledger_events")$n,
    65792, tolerance = 0)
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 1L)

  # Fail a later database append after an earlier batch reached the store.
  # The fold transaction must discard the whole attempt, including batch 1.
  reached <- FALSE
  local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
    if (inherits(name, "Id") && identical(name@name[["table"]], "ledger_events") && any(value$event_seq > 65536L)) {
      reached <<- TRUE
      stop("later event batch failed")
    }
    append(conn, name, value, ...)
  }, .package = "DBI")
  expect_error(ledgr::ledgr_run(exp, run_id = "batch-failure"), "later event batch failed")
  expect_true(reached)
  expect_identical(ledgr::ledgr_run_info(snapshot, "batch-failure")$status, "FAILED")
  for (table in c("ledger_events", "equity_curve")) {
    expect_equal(DBI::dbGetQuery(ledgr:::get_connection(snapshot),
      paste("SELECT COUNT(*) AS n FROM", table, "WHERE run_id = 'batch-failure'"))$n, 0, tolerance = 0)
  }
})

test_that("a memory sink refuses captured rows beyond its entry-relative room", {
  entry <- fixture_table("risk", "retaining-entry.csv", integer = "events", time = "ts_utc")
  recorded <- fixture_table("risk", "retaining-refusal.csv")
  prefix <- data.frame(event_seq = entry$events, ts_utc = entry$ts_utc)
  # An opaque handler: its methods' own environment holds no state, so the
  # room must come from events() and the loop's limit, never a closure.
  handler <- local(list(events = function() prefix, init_buffers = function(...) NULL,
                        append_event_rows = function(...) NULL))
  execution <- list(run_id = "room", pulses_posix = prefix$ts_utc + 86400 * 0:2, event_seq_start = 2L,
    availability_provider = list(identity = function() list(declared_families = "lifetime")))
  # One entry event and three pulses on one instrument leave room for three rows.
  state <- ledgr:::ledgr_facts_run_state(execution, handler, "AAA", FALSE, 3L)
  expect_no_error(ledgr:::ledgr_facts_capacity(state, 0L, 3L))
  state <- ledgr:::ledgr_facts_run_state(execution, handler, "AAA", FALSE, 3L)
  e <- expect_error(ledgr:::ledgr_facts_capacity(state, 0L, 4L), class = recorded$error_class)
  expect_identical(conditionMessage(e), recorded$error_msg)
  expect_identical(handler$events(), prefix)
})

# LDG-3317: a second rollback error must not replace the first DuckDB error.
test_that("a store append preserves a constraint error when rollback also faults", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 12)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  append <- DBI::dbAppendTable
  local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
    saved <- append(conn, name, value, ...)
    if (inherits(name, "Id") && identical(name@name[["table"]], "ledger_events")) {
      id <- unique(value$run_id)
      if (identical(id, "broken-append")) {
        # A second native append hits the PK; DuckDB then unregisters its
        # data frame while the transaction is aborted.
        append(conn, name, value, ...)
      } else if (identical(id, "broken-rollback")) {
        # Roll back during unwinding so DBI's own rollback then also faults.
        on.exit(DBI::dbRollback(conn), add = TRUE)
        DBI::dbExecute(conn, "INSERT INTO ledger_events SELECT * FROM ledger_events WHERE run_id = 'broken-rollback'")
      }
    }
    saved
  }, .package = "DBI")
  con <- ledgr:::get_connection(snapshot)
  for (id in c("broken-append", "broken-rollback")) {
    failure <- expect_error(ledgr::ledgr_run(exp, run_id = id),
      "duplicate key", fixed = TRUE, class = "duckdb_error")
    expect_identical(failure$error_type, "CONSTRAINT")
    expect_identical(ledgr::ledgr_run_info(snapshot, id)$status, "FAILED")
    expect_equal(DBI::dbGetQuery(con, "SELECT count(*) AS n FROM ledger_events WHERE run_id = ?",
      params = list(id))$n, 0, tolerance = 0)
  }
  ordinary <- ledgr::ledgr_run(exp, run_id = "clean-append")
  on.exit(close(ordinary), add = TRUE)
  expect_identical(ledgr::ledgr_results(ordinary, "fills")$qty, 1)
  expect_identical(ledgr::ledgr_results(ordinary, "equity")$equity, c(100, 100, 101))
})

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

# LDG-3315: a source checkout with the same package name and version is not
# authority to replace an installed parent's code.
test_that("an installed sweep ignores an unrelated ledgr source checkout and an earlier library", {
  skip_if_not_installed("mirai", minimum_version = "2.5.1")
  pkg <- getNamespaceInfo("ledgr", "path")
  skip_if(file.exists(file.path(pkg, "R", "ledgr-package.R")),
    "Installed-parent regression runs in R CMD check; load_all uses the development worker path.")
  checkout <- withr::local_tempdir()
  shadow <- withr::local_tempdir()
  shadow_lib <- withr::local_tempdir()
  dir.create(file.path(checkout, "R"))
  desc <- c("Package: ledgr", paste("Version:", utils::packageVersion("ledgr")),
    "Title: Unrelated Source Checkout", "Description: A worker package selection witness.",
    "Author: Test Author", "Maintainer: Test Author <author@example.com>", "License: MIT")
  writeLines(desc, file.path(checkout, "DESCRIPTION"))
  writeLines("export(ledgr_cost_zero)", file.path(checkout, "NAMESPACE"))
  writeLines("ledgr_cost_zero <- function() stop('unrelated checkout selected')", file.path(checkout, "R", "other.R"))
  file.copy(file.path(checkout, c("R", "NAMESPACE")), shadow, recursive = TRUE)
  desc[[2L]] <- "Version: 99.1.0"
  writeLines(desc, file.path(shadow, "DESCRIPTION"))
  r <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "R.exe" else "R")
  install <- system2(r, c("CMD", "INSTALL", "--no-multiarch", "--no-test-load",
    shQuote(paste0("--library=", shadow_lib)), shQuote(shadow)), stdout = TRUE, stderr = TRUE)
  expect_null(attr(install, "status"), info = paste(install, collapse = "\n"))
  script <- file.path(checkout, "parent.R")
  writeLines(c(
    sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
    sprintf("suppressPackageStartupMessages(library(ledgr, lib.loc = %s))", deparse(dirname(pkg))),
    sprintf(".libPaths(c(%s, .libPaths()))", deparse(shadow_lib)),
    "stopifnot(as.character(utils::packageVersion('ledgr', lib.loc = .libPaths()[[1L]])) == '99.1.0')",
    "stopifnot(is.null(ledgr:::ledgr_parallel_ledgr_source_path()))",
    "bars <- data.frame(instrument_id = 'AAA', ts_utc = as.POSIXct('2024-01-01', tz = 'UTC') + 86400 * 0:2,",
    "  open = c(10, 11, 12), high = c(10, 11, 12), low = c(10, 11, 12), close = c(10, 11, 12), volume = 100)",
    "s <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = '.duckdb'))",
    "exp <- ledgr_experiment(s, function(ctx, params) c(AAA = params$qty),",
    "  opening = ledgr_opening(100), cost_model = ledgr_cost_zero())",
    "grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))",
    "serial <- ledgr_sweep(exp, grid)",
    "parallel <- ledgr_sweep(exp, grid, workers = 2L)",
    "stopifnot(identical(parallel$candidate_id, c('one', 'two')), identical(parallel$final_equity, c(101, 102)),",
    "  identical(parallel$provenance, serial$provenance))",
    "ledgr_snapshot_close(s)"
  ), script, useBytes = TRUE)
  withr::local_dir(checkout)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  result <- system2(rscript, c("--vanilla", shQuote(script)), stdout = TRUE, stderr = TRUE)
  expect_null(attr(result, "status"), info = paste(result, collapse = "\n"))
})

test_that("worker bootstrap refuses a different build before any candidate strategy runs", {
  skip_if_not_installed("mirai")
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 12)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  # Stand in for a loaded build whose same-path replacement workers now see.
  # The worker bootstrap and the backend actually run.
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  local_mocked_bindings(.ledgr_worker_build = "a different build", .package = "ledgr")
  expect_error(ledgr::ledgr_sweep(exp, grid, workers = 2L), "code differs from the parent's ledgr build",
    fixed = TRUE, class = "ledgr_parallel_worker_build_mismatch")
  expect_identical(as.integer(mirai::status()[["connections"]]), 0L)
})

test_that("parallel candidates keep order, opening economics, risk identity and their own warnings and errors", {
  skip_if_not_installed("mirai")
  snapshot <- availability_snapshot(list(AAA = c(10, 10, 12)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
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
  snapshot <- availability_snapshot(list(AAA = c(10, 10)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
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
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 12)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  substrate$feature_projection <- list(feature_engine_version = "test", feature_values = list())
  key <- ledgr:::ledgr_history_stage_identity(substrate, "owner")
  invariant <- list(exp = ledgr:::ledgr_sweep_exp_payload(exp), strategy_hash = exp$strategy_admission$identity$digest,
    history_substrate = substrate, pulses_posix = substrate$axis,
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
  # Exercise the actual physical block, including typed missing stop
  # evidence. Preserve the partial fixture's original values and order.
  block <- ledgr:::ledgr_availability_diagnostic_columns(nrow(rows))
  block[names(rows)] <- rows
  block$contribution[] <- NA_real_
  block$mark_permissible[] <- c(NA, NA, NA, FALSE)
  handler$write_run_diagnostics(as.data.frame(block, stringsAsFactors = FALSE))
  kept <- handler$diagnostics()
  expect_identical(kept$detail[[3L]]$mark_permissible, FALSE)
  expect_identical(kept$detail[[3L]]$contribution, NA_real_)
  expect_identical(kept$diagnostic_seq, 2:4)
  expect_identical(kept$mark_source, c("stale_close", "frozen_close", ""))
  expect_identical(kept$quantity, c(1, 1, NA_real_))
})

test_that("worker count stays outside identity and both paths carry the same completion, diagnostics and schedule", {
  skip_if_not_installed("mirai")
  # Decisions only on the scheduled days 1-3. "fail" buys five AAA (filled at
  # 10 on day 2) and errors on day 3; "stop" buys AAA and BBB on day 1 (at 10
  # and 50) and stops when the BBB it holds is delisted on day 3; "plain" buys
  # one AAA at 10 that marks at 12.
  snapshot <- availability_snapshot(list(AAA = c(10, 10, 12, 12), BBB = c(50, 50, 50, NA)),
    families = list(availability_terminal("BBB", day = 3L, label = "delisted")),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (params$mode == "fail" && ctx$ts_utc >= "2020-01-03") stop("first candidate fails")
    targets <- ctx$hold()
    targets[["AAA"]] <- if (params$mode == "fail") 5 else 1
    if (params$mode == "stop" && ctx$ts_utc == "2020-01-01T16:00:00Z") targets[["BBB"]] <- 1
    targets
  }, schedule = ledgr::ledgr_schedule_dates(as.Date("2020-01-01") + 0:2),
  opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  grid <- ledgr::ledgr_grid_named(fail = list(strategy = list(mode = "fail")),
    stop = list(strategy = list(mode = "stop")), plain = list(strategy = list(mode = "plain")))
  retain <- ledgr::ledgr_sweep_retention(returns = "completed")
  sweeps <- lapply(1:2, function(workers) ledgr::ledgr_sweep(exp, grid, workers = workers, seed = 5L, retain = retain))
  solo <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(plain = list(strategy = list(mode = "plain"))),
    seed = 5L, retain = retain)
  expect_identical(solo$final_equity, 1002)
  plain_returns <- function(sweep) {
    returns <- as.data.frame(ledgr::ledgr_sweep_returns(sweep))
    returns <- returns[returns$candidate_id == "plain", c("ts_utc", "equity", "period_return")]
    rownames(returns) <- NULL
    returns
  }
  schedule <- c("strategy_schedule", "schedule_hash", "resolved_schedule", "resolved_schedule_hash")
  for (sweep in sweeps) {
    expect_identical(sweep$status, c("FAILED", "INCOMPLETE", "DONE"))
    # The failed first candidate committed a fill before failing; the next
    # candidates see none of it and "plain" equals its solo evaluation.
    expect_identical(sweep$final_equity, c(NA_real_, 1000, 1002))
    expect_identical(sweep$diagnostics[[3]], solo$diagnostics[[1]])
    expect_identical(plain_returns(sweep), plain_returns(solo))
    expect_identical(plain_returns(sweep)$equity, c(1000, 1000, 1002, 1002))
    expect_identical(attr(sweep, "history_worker_support"), "measured")
    expect_identical(sweep$stop_reason[[2]], "terminal_settlement_unsupported")
    expect_identical(sweep$affected_instrument_ids[[2]], "BBB")
    expect_identical(sweep$complete_performance[[2]], FALSE)
    expect_identical(sweep$achieved_end_utc[[2]], as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
    # The authored dates declaration and its resolved rule travel with every candidate.
    for (provenance in sweep$provenance) {
      expect_identical(provenance$strategy_schedule$type_id, "dates")
      expect_identical(provenance$resolved_schedule$type_id, "dates")
      expect_match(provenance$schedule_hash, "^[0-9a-f]{64}$")
      expect_identical(provenance$resolved_schedule_hash, provenance$schedule_hash)
    }
  }
  for (column in c(evaluation_fields, "diagnostics", "execution_seed",
                   "provenance")) {
    expect_identical(sweeps[[2]][[column]], sweeps[[1]][[column]], label = column)
  }
  expect_identical(lapply(sweeps[[2]]$provenance, `[`, schedule), lapply(sweeps[[1]]$provenance, `[`, schedule))
  keys <- lapply(sweeps, function(sweep) {
    key <- ledgr::ledgr_candidate_reproduction_key(ledgr::ledgr_candidate(sweep, "plain"))
    key[setdiff(names(key), "source_sweep")]
  })
  expect_identical(keys[[2]], keys[[1]])
  expect_identical(keys[[2]]$strategy_schedule[schedule], sweeps[[1]]$provenance[[3]][schedule])
  promoted <- lapply(1:2, function(k) {
    run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweeps[[k]], "plain"), run_id = paste0("workers-", k))
    on.exit(close(run), add = TRUE)
    list(hash = ledgr:::config_hash(run$config), check = ledgr::ledgr_promotion_context(run)$identity_check)
  })
  expect_identical(promoted[[2]]$hash, promoted[[1]]$hash)
  for (k in 1:2) {
    expect_identical(promoted[[k]]$check$candidate$schedule_hash, sweeps[[1]]$provenance[[3]]$schedule_hash)
    expect_identical(promoted[[k]]$check$mismatched, character())
  }
  # Stopping after a completed candidate must not return a partial sweep.
  reversed <- ledgr::ledgr_grid_named(plain = list(strategy = list(mode = "plain")),
    stop = list(strategy = list(mode = "stop")), fail = list(strategy = list(mode = "fail")))
  for (workers in 1:2) {
    result <- NULL
    expect_error(result <- ledgr::ledgr_sweep(exp, reversed, workers = workers,
      stop_on_error = TRUE, seed = 5L), "first candidate fails")
    expect_null(result)
  }
  # Counts beyond the measured envelope still run, labelled unmeasured.
  wide <- ledgr::ledgr_sweep(exp, grid, workers = 3L, seed = 5L)
  expect_identical(wide$final_equity, sweeps[[1]]$final_equity)
  expect_identical(attr(wide, "history_worker_support"), "unmeasured")
})

test_that("sweep records keep list cells and UTC missing values without recycling", {
  row <- ledgr:::ledgr_sweep_failure_row("bad", 1L, list(), execution_seed = 12L,
    error_class = "bad_input", error_msg = "bad", feature_fingerprints = list(),
    risk_chain_hash = NA_character_, provenance = list(), warnings = list())
  out <- ledgr:::ledgr_sweep_bind(list(row))
  expect_s3_class(out, "tbl_df")
  expect_identical(dim(out), c(1L, 46L))
  expect_identical(out$diagnostics, list(NULL))
  expect_identical(out$warnings, list(list()))
  expect_identical(out$requested_start_utc, as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"))
  if (ledgr:::.ledgr_debug) {
    bad <- row
    bad$status <- c("FAILED", "DONE")
    expect_error(ledgr:::ledgr_sweep_bind(list(row, bad)), "lengths")
    bad <- row
    bad$execution_seed <- 12
    expect_error(ledgr:::ledgr_sweep_bind(list(row, bad)), "typeof")
  }
})

# LDG-3310: the accepted-row producer splits at its explicit publication bound.
test_that("corporate-action publication emits bounded ordered prefixes and resumes at the next row", {
  accepted <- data.frame(event_seq = 2:5, cash_delta = c(3, 5, 7, 11))
  blocks <- list()
  handler <- list(append_event_rows = function(rows) {
    blocks[[length(blocks) + 1L]] <<- rows
  })
  next_row <- ledgr:::ledgr_facts_emit_ca(handler, accepted, 1L, 5L, 1L, function() NULL)
  expect_identical(next_row, 4L)
  expect_identical(vapply(blocks, nrow, 0L), c(1L, 1L, 1L))
  expect_identical(vapply(blocks, function(x) x$event_seq, 0L), 2:4)
  expect_identical(vapply(blocks, function(x) x$cash_delta, 0), c(3, 5, 7))
  next_row <- ledgr:::ledgr_facts_emit_ca(handler, accepted, next_row, 6L, 1L, function() NULL)
  expect_identical(next_row, 5L)
  expect_identical(vapply(blocks, function(x) x$event_seq, 0L), 2:5)
  expect_identical(vapply(blocks, function(x) x$cash_delta, 0), c(3, 5, 7, 11))
  expect_identical(ledgr:::ledgr_facts_emit_ca(handler, accepted, next_row, 6L, 1L, function() NULL), 5L)
  expect_length(blocks, 4L)
})
