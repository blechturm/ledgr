# Fold entry: the one execution path and its admission checks
# (contracts.md#contract-execution-entry-points), the compiled accounting
# selector's dispatch (contracts.md#contract-execution-compiled-accounting),
# the sealed-snapshot guard before fold construction
# (contracts.md#contract-execution-snapshot-trust), the explicit opening
# (contracts.md#contract-execution-decision-and-fill-contexts) and the retired
# run controls (contracts.md#contract-config-construction).
#
# Reference: the pin's recorded outcomes (fixtures/fold-entry/, PROVENANCE.md
# there) compared exactly, as canonical text.
# Invariant: the shared checker's cash and fee rules on the opening run (its
# lot rules model fill legs only, and an opening book has none).
# Negative: the recorded refusal class and literal message where the pin
# recorded one; otherwise the contracted classes.
#
# Not tested here: the execution spec's internal field checks (an internal
# hand-off; only refusals a public input reaches), run and sweep sharing one
# fold (a structural rule, review profile, test-execution-spec.R), selector
# equality on successful spot_fifo sweeps (test-fold-sweeps-and-walk-forward.R)
# and finalisation after a post-fold failure (test-runner.R, review profile).

# The pin's slice-4 bars (dev/lean_core/parity/loop_workloads_slice4.R,
# s4_closes() and s4_bars()): A, B and C on ten daily 16:00 UTC bars from
# 2020-01-01, open equal to close; sealed with an instrument table and the
# split-adjusted basis, as `name`, at a fresh path.
slice4_snapshot <- function(name, facts = NULL, envir = parent.frame()) {
  at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
  closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
  bars <- do.call(rbind, lapply(names(closes), function(id) data.frame(ts_utc = at, instrument_id = id,
    open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
    stringsAsFactors = FALSE)))
  path <- ledgr_test_fresh_path(name, envir = envir)
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)),
    facts = facts, price_basis = "split_adjusted", db_path = path, snapshot_id = name))
  ledgr::ledgr_snapshot_open(path, name)
}

# The pin's s5_hold_buy: hold, with a target of 2 A.
hold_buy <- function(ctx, params) {
  target <- ctx$hold()
  target[["A"]] <- 2
  target
}

# A spot_fifo sweep of one candidate, as the pin's s5_selected_sweep ran it:
# the FAILED candidate row, or the condition escaping with stop_on_error.
# A condition's class drops rlang_error, error and condition, as recorded.
selected_sweep_outcomes <- function(experiment) {
  sweep <- function(stop_on_error) {
    ledgr::ledgr_sweep(experiment, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L))), seed = 5L,
      retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"),
      compiled_accounting_model = "spot_fifo", stop_on_error = stop_on_error)
  }
  row <- as.data.frame(sweep(FALSE))
  escaped <- tryCatch(sweep(TRUE), error = identity)
  if (!inherits(escaped, "error")) escaped <- simpleCondition("<no error>")
  data.frame(form = c("candidate_row", "stop_on_error"), status = c(row$status, NA_character_),
             class = c(row$error_class, paste(setdiff(class(escaped), c("rlang_error", "error", "condition")), collapse = "/")),
             message = c(row$error_msg, conditionMessage(escaped)), stringsAsFactors = FALSE)
}

# A run's tables, or the failure of an expectation when the run did not
# complete as the pin recorded it (the block then stops).
completed <- function(run, what) {
  if (inherits(run, "error")) {
    testthat::fail(sprintf("%s did not complete as recorded: %s", what, conditionMessage(run)))
    testthat::skip("the run did not complete")
  }
  run
}

recorded_refusals <- function(workload) {
  frozen <- ledgr_test_frozen("fold-entry", "compiled-refusals.csv")
  out <- frozen[frozen$workload == workload, setdiff(names(frozen), "workload")]
  rownames(out) <- NULL
  out
}

testthat::test_that("a spot_fifo sweep whose native routine is missing refuses at fold entry with the recorded condition", {
  ledgr_test_claim("LCL-0606", block = "LTB-0606", rule = "contract-execution-compiled-accounting",
                   kind = "negative", faults = "compiled_dispatch_skipped")
  snapshot <- slice4_snapshot("s5_compiled_missing_native")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  testthat::local_mocked_bindings(ledgr_cpp_spot_fifo_batch = NULL, .package = "ledgr")
  experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 1e4),
                                        cost_model = ledgr::ledgr_cost_zero())
  testthat::expect_identical(selected_sweep_outcomes(experiment), recorded_refusals("s5_compiled_missing_native"))
})

testthat::test_that("a spot_fifo sweep refuses a corporate-action plan's non-FILL kind at fold entry", {
  ledgr_test_claim("LCL-0607", block = "LTB-0607", rule = "contract-execution-compiled-accounting", kind = "negative")
  # The pin's s5_compiled_event_kinds: a cash dividend on A, entitled on day 3
  # and effective on day 6, known an hour before the first session.
  at <- function(k) as.POSIXct(paste(as.Date("2020-01-01") + k - 1L, "16:00:00"), tz = "UTC")
  dividend <- data.frame(fact_id = "s5-div", subtype = "ordinary_cash_dividend", parent_instrument_id = "A",
    entitlement_time = at(3L), effective_time = at(6L), knowledge_time = at(1L) - 3600, complete = TRUE,
    refusal_reason = NA_character_, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5,
    gross_cash_validated = TRUE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE,
    source = "s4", stringsAsFactors = FALSE)
  snapshot <- slice4_snapshot("s5_compiled_event_kinds",
                              facts = ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(dividend)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 3), cost_basis = c(A = 28)))
  testthat::expect_identical(selected_sweep_outcomes(experiment), recorded_refusals("s5_compiled_event_kinds"))
})

testthat::test_that("a committed durable run refuses the spot_fifo selector at entry and writes no run row", {
  ledgr_test_claim("LCL-0608", block = "LTB-0608", rule = "contract-execution-compiled-accounting", kind = "negative")
  snapshot <- slice4_snapshot("s5_compiled_durable")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 1e4),
                                        cost_model = ledgr::ledgr_cost_zero())
  refused <- tryCatch(ledgr::ledgr_run(experiment, run_id = "s5-durable", compiled_accounting_model = "spot_fifo"),
                      error = identity)
  if (!inherits(refused, "error")) refused <- simpleCondition("<no error>")
  got <- data.frame(form = "ledgr_run", status = sprintf("%d run rows", nrow(ledgr::ledgr_run_list(snapshot))),
                    class = paste(setdiff(class(refused), c("rlang_error", "error", "condition")), collapse = "/"),
                    message = conditionMessage(refused), stringsAsFactors = FALSE)
  testthat::expect_identical(got, recorded_refusals("s5_compiled_durable"))
})

testthat::test_that("an accounting model other than spot_fifo fails closed as unsupported before any fold", {
  ledgr_test_claim("LCL-0609", block = "LTB-0609", rule = "contract-execution-compiled-accounting", kind = "negative")
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                        cost_model = ledgr::ledgr_cost_zero())
  folds <- 0L
  envelope <- ledgr_fold_envelope
  testthat::local_mocked_bindings(ledgr_fold_envelope = function(execution, output_handler) {
    folds <<- folds + 1L
    envelope(execution, output_handler)
  }, .package = "ledgr")
  refused <- tryCatch(ledgr::ledgr_sweep(experiment, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L))),
                                         compiled_accounting_model = "futures_margin"), error = identity)
  testthat::expect_s3_class(refused, "ledgr_unsupported_accounting_model")
  testthat::expect_identical(folds, 0L)
})

# The pin's witness_zero_pulses: the validated execution spec of a holding
# run on the 14-bar witness snapshot with a declared asset state, captured at
# the fold envelope.
zero_pulse_source_spec <- function() {
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  envelope <- ledgr_fold_envelope
  testthat::local_mocked_bindings(ledgr_fold_envelope = function(execution, output_handler) {
    seen$execution <- execution
    envelope(execution, output_handler)
  }, .package = "ledgr")
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    want <- list()[[substr(ctx$ts_utc, 1L, 10L)]]
    if (!is.null(want)) targets[names(want)] <- want
    targets
  }
  experiment <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 5000),
    cost_model = ledgr::ledgr_cost_zero(), asset_state = list(flag = FALSE))
  close(ledgr::ledgr_run(experiment, run_id = "lw-zero-source"))
  seen$execution
}

testthat::test_that("a fold with no pulses returns the recorded empty result on its own state axis and on a reordered one", {
  ledgr_test_claim("LCL-0610", block = "LTB-0610", rule = "contract-execution-entry-points",
                   kind = "reference", faults = "zero_pulse_align")
  spec <- completed(tryCatch(zero_pulse_source_spec(), error = identity), "the zero-pulse source run")
  spec$pulses_posix <- spec$pulses_posix[0L]
  spec$pulses_iso <- character()
  spec$execution_opportunities_posix <- spec$execution_opportunities_posix[0L]
  reordered <- spec
  reordered$strategy_state$axis <- rev(spec$strategy_state$axis)
  reordered$strategy_state$values$flag <- spec$strategy_state$values$flag[reordered$strategy_state$axis]
  for (case in c("aligned", "reordered")) {
    handler <- ledgr_output_handler(ledgr_output_sink_memory("lw-zero"))
    entered <- ledgr_validate_execution_spec(if (case == "aligned") spec else reordered)
    result <- tryCatch(ledgr_fold_envelope(entered, handler), error = identity)
    got <- if (inherits(result, "error")) {
      data.frame(field = "<error>", value = class(result)[[1L]], stringsAsFactors = FALSE)
    } else {
      fields <- setdiff(names(result), "telemetry")
      data.frame(field = c(fields, "diagnostics", "completion_null"),
                 value = c(vapply(result[fields], rlang::hash, ""), as.character(NROW(handler$diagnostics())),
                           as.character(is.null(handler$completion()))), stringsAsFactors = FALSE)
    }
    testthat::expect_identical(got, ledgr_test_frozen("fold-entry", sprintf("zero-pulses-%s.csv", case)), label = case)
  }
})

# The pin's s4_opening: 10 A at 28 and 5 B at 47 with 10,000 cash; A to 14 on
# day 3, B to 2 on day 5, A out and 3 C on day 8.
opening_run <- function() {
  snapshot <- slice4_snapshot("s4_opening")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  plan <- list("2020-01-03T16:00:00Z" = c(A = 14), "2020-01-05T16:00:00Z" = c(B = 2),
               "2020-01-08T16:00:00Z" = c(A = 0, C = 3))
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    step <- plan[[ctx$ts_utc]]
    if (!is.null(step)) for (id in intersect(names(step), names(target))) target[[id]] <- step[[id]]
    target
  }
  experiment <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 10, B = 5), cost_basis = c(A = 28, B = 47)))
  bt <- ledgr::ledgr_run(experiment, run_id = "s4-s4_opening", seed = 21L)
  on.exit(close(bt), add = TRUE, after = FALSE)
  list(fills = as.data.frame(ledgr::ledgr_results(bt, "fills")), ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
       equity = as.data.frame(ledgr::ledgr_results(bt, "equity")))
}
opening <- local({
  run <- NULL
  function() {
    if (is.null(run)) run <<- tryCatch(opening_run(), error = identity)
    completed(run, "the opening run")
  }
})

testthat::test_that("an opening book enters as opening ledger rows whose lots the later sales close first, as recorded", {
  ledgr_test_claim("LCL-0611", block = "LTB-0611", rule = "contract-execution-decision-and-fill-contexts", kind = "reference")
  run <- opening()
  got <- list(fills = run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ],
              ledger = run$ledger[order(run$ledger$event_seq), ], equity = run$equity[order(run$equity$ts_utc), ])
  files <- c(fills = "opening-fills.csv", ledger = "opening-ledger-events.csv", equity = "opening-equity-curve.csv")
  for (table in names(files)) {
    frozen <- ledgr_test_frozen("fold-entry", files[[table]])
    testthat::expect_identical(ledgr_test_canonical(got[[table]], names(frozen)), frozen, label = table)
  }
})

testthat::test_that("the opening run conserves cash and reconciles its fees", {
  ledgr_test_claim("LCL-0612", block = "LTB-0612", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  rules <- ledgr_test_invariant_rules[c("fee_cash", "fee_legs", "cash")]
  testthat::expect_identical(ledgr_test_invariant_violations(opening(), 1e4, rules = rules), character())
})

testthat::test_that("every retired run control is refused by name at the experiment, run, sweep and walk-forward entries", {
  ledgr_test_claim("LCL-0613", block = "LTB-0613", rule = "contract-config-construction", kind = "negative")
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  folds <- 0L
  envelope <- ledgr_fold_envelope
  testthat::local_mocked_bindings(ledgr_fold_envelope = function(execution, output_handler) {
    folds <<- folds + 1L
    envelope(execution, output_handler)
  }, .package = "ledgr")
  make <- function(...) ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                                cost_model = ledgr::ledgr_cost_zero(), ...)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L)))
  walk_folds <- ledgr_fold_list(list(
    ledgr::ledgr_fold("2021-01-04T00:00:00Z", "2021-01-07T00:00:00Z", "2021-01-08T00:00:00Z", "2021-01-11T00:00:00Z",
                      fold_seq = 1L)), constructor = list(type_id = "explicit"))
  walk <- function(experiment, ...) ledgr::ledgr_walk_forward(experiment, grid = grid, folds = walk_folds,
    selection_rule = ledgr::ledgr_rule_argmax("sharpe_ratio"), ...)
  base <- make()
  values <- list(execution_mode = "audit_log", event_mode = "buffered", db_live = TRUE, checkpoint_every = 10000L,
                 telemetry_stride = 1L)
  entries <- list(
    experiment = function(argument, controlled) do.call(make, argument),
    run = function(argument, controlled) ledgr::ledgr_run(controlled, run_id = "retired"),
    sweep = function(argument, controlled) ledgr::ledgr_sweep(controlled, grid),
    walk_forward_argument = function(argument, controlled) do.call(walk, c(list(base), argument)),
    walk_forward_control = function(argument, controlled) walk(controlled))
  # Every key at every entry; its value or NULL alternates, so each key and
  # each entry meets both.
  for (k in seq_along(values)) {
    for (j in seq_along(entries)) {
      key <- names(values)[[k]]
      value <- if ((j + k) %% 2L == 0L) values[[key]] else NULL
      argument <- stats::setNames(list(value), key)
      controlled <- base
      controlled$control <- argument
      what <- sprintf("%s = %s at %s", key, if (is.null(value)) "NULL" else format(value), names(entries)[[j]])
      refused <- tryCatch({
        entries[[j]](argument, controlled)
        NULL
      }, error = identity)
      testthat::expect_s3_class(refused, "ledgr_retired_control")
      testthat::expect_s3_class(refused, "ledgr_invalid_args")
      testthat::expect_true(grepl(paste0("`", key, "`"), conditionMessage(refused), fixed = TRUE), label = what)
    }
  }
  testthat::expect_identical(folds, 0L)
  testthat::expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})

testthat::test_that("ledgr_run refuses an empty run_id and non-list params before any fold or run row", {
  ledgr_test_claim("LCL-0614", block = "LTB-0614", rule = "contract-execution-entry-points", kind = "negative")
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                        cost_model = ledgr::ledgr_cost_zero())
  testthat::expect_s3_class(tryCatch(ledgr::ledgr_run(experiment, run_id = ""), error = identity), "ledgr_invalid_args")
  testthat::expect_s3_class(tryCatch(ledgr::ledgr_run(experiment, params = "bad", run_id = "bad-params"), error = identity),
                            "ledgr_invalid_args")
  testthat::expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})

testthat::test_that("a sealed snapshot changed after sealing is refused before any run reads it", {
  ledgr_test_claim("LCL-0615", block = "LTB-0615", rule = "contract-execution-snapshot-trust", kind = "negative")
  path <- ledgr_test_fixture_copy("witness_daily")
  # The tamper comes first, on a never-used copy, through a raw connection.
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  DBI::dbExecute(con, "UPDATE snapshot_bars SET close = close + 1 WHERE instrument_id = 'B' AND ts_utc = (SELECT MIN(ts_utc) FROM snapshot_bars)")
  DBI::dbDisconnect(con, shutdown = TRUE)
  ran <- FALSE
  refused <- tryCatch({
    snapshot <- ledgr::ledgr_snapshot_open(path, "lw_witness")
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                          cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(experiment, run_id = "tampered"))
    ran <- TRUE
  }, error = identity)
  testthat::expect_s3_class(refused, "LEDGR_SNAPSHOT_CORRUPTED")
  testthat::expect_false(ran)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  testthat::expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM runs")$n, 0)
})
