# Fold entry: the one execution path and its admission checks
# (contracts.md#contract-execution-entry-points), the compiled accounting
# selector's dispatch and its equality with the R FIFO
# (contracts.md#contract-execution-compiled-accounting), the sealed-snapshot
# guard before fold construction (contracts.md#contract-execution-snapshot-trust),
# the explicit opening (contracts.md#contract-execution-decision-and-fill-contexts),
# the fold core's empty fold and its hand-built spec checks
# (contracts.md#contract-execution-fold-core), and the retired run controls and
# the internal config constructor (contracts.md#contract-config-construction).
# Retained blocks at the end also carry: target alignment
# (contracts.md#contract-strategy-outputs), the named positions a strategy sees
# (contracts.md#contract-context-pulse-data), feature functions evaluated once
# (contracts.md#contract-context-feature-path), linear strict-feature work
# (contracts.md#contract-context-strict-features), memory and durable
# final-pulse rows (contracts.md#contract-execution-event-staging), identity
# rule four refused (contracts.md#contract-persistence-current-format), the
# private runner's run lifecycle and finalisation after a post-fold failure
# (contracts.md#contract-persistence-run-lifecycle) and side-effect-free run
# info (contracts.md#contract-persistence-run-discovery).
#
# Reference: the pin's recorded outcomes (fixtures/fold-entry/, PROVENANCE.md
# there) compared exactly, as canonical text; in the retained blocks, literal
# values and hand arithmetic on small inputs.
# Invariant: the shared checkers on the opening run (the zero-pulse fold has
# no pulse to choose a cutoff from; the refusals run nothing); in the retained
# blocks, the equality of two executions of one input (spot_fifo selector and
# R fold, compiled and R lot kernel, run and backtest, memory and durable
# sinks, resumed and clean finalisation) and call counts of the one fold core.
# Negative: the pin's recorded refusal class chain and literal message
# (fixtures/fold-entry/refusals.csv); the retired controls, which the pin
# accepted, by their contracted classes and the key named; in the retained
# blocks, refusal classes (and a literal message where the old block had one)
# of hand-built specs, invalid state, coverage gaps and old identity rules.
#
# Not tested here: selector equality on recorded spot_fifo sweeps
# (test-fold-sweeps-and-walk-forward.R), pulse seeds and the caller's RNG on
# entry (test-fold-pulse-seeds.R), declared-session timing
# (test-fold-execution-timing.R) and finalisation of a completed fold
# (test-fold-finalisation.R).

# The pin's slice-4 bars (dev/lean_core/parity/loop_workloads_slice4.R,
# s4_closes() and s4_bars()): A, B and C on ten daily 16:00 UTC bars from
# 2020-01-01, open equal to close.
slice4_bars <- function() {
  at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
  closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
  do.call(rbind, lapply(names(closes), function(id) {
    data.frame(ts_utc = at, instrument_id = id,
    open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
    stringsAsFactors = FALSE)
  }))
}
slice4_args <- list(instruments_df = data.frame(instrument_id = c("A", "B", "C")), price_basis = "split_adjusted")

# The slice-4 bars sealed with an instrument table and the split-adjusted
# basis, as `name`, at a fresh path, and opened.
slice4_snapshot <- function(name, facts = NULL, envir = parent.frame()) {
  path <- ledgr_test_fresh_path(name, envir = envir)
  ledgr::ledgr_snapshot_close(do.call(ledgr::ledgr_snapshot_from_df,
    c(list(slice4_bars(), facts = facts, db_path = path, snapshot_id = name), slice4_args)))
  ledgr::ledgr_snapshot_open(path, name)
}

# One plain slice-4 snapshot shared by the two selector refusals that read
# no facts and write no run row (the pin's s5_compiled_missing_native and
# s5_compiled_durable; no recorded cell names the snapshot), built once per
# file and opened by each block.
slice4_shared <- local({
  path <- NULL
  function() {
    if (is.null(path)) {
      path <<- ledgr_test_fresh_path("s5_compiled", envir = testthat::teardown_env())
      ledgr::ledgr_snapshot_close(do.call(ledgr::ledgr_snapshot_from_df,
        c(list(slice4_bars(), db_path = path, snapshot_id = "s5_compiled"), slice4_args)))
    }
    ledgr::ledgr_snapshot_open(path, "s5_compiled")
  }
})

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

# A result, or the failure of an expectation when it did not complete as the
# pin recorded it (the block then stops).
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

# Counts the folds entered while `expr` runs.
folds_entered <- function(expr) {
  folds <- 0L
  envelope <- ledgr_fold_envelope
  testthat::local_mocked_bindings(ledgr_fold_envelope = function(execution, output_handler) {
    folds <<- folds + 1L
    envelope(execution, output_handler)
  }, .package = "ledgr")
  force(expr)
  folds
}

testthat::test_that("a spot_fifo sweep whose native routine is missing refuses at fold entry with the recorded condition", {
  ledgr_test_claim("LCL-0606", block = "LTB-0606", rule = "contract-execution-compiled-accounting",
                   kind = "negative", faults = "compiled_dispatch_skipped")
  snapshot <- slice4_shared()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  testthat::local_mocked_bindings(ledgr_cpp_spot_fifo_batch = NULL, .package = "ledgr")
  experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 1e4),
                                        cost_model = ledgr::ledgr_cost_zero())
  testthat::expect_identical(selected_sweep_outcomes(experiment), recorded_refusals("s5_compiled_missing_native"))
})

testthat::test_that("a spot_fifo sweep refuses a corporate-action plan's non-FILL kind at fold entry", {
  ledgr_test_claim("LCL-0607", block = "LTB-0607", rule = "contract-execution-compiled-accounting", kind = "negative",
                   faults = "compiled_event_kinds_skipped")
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
  snapshot <- slice4_shared()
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
  folds <- folds_entered(ledgr_test_expect_refusal("fold-entry", "unsupported_accounting_model",
    ledgr::ledgr_sweep(experiment, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L))),
                       compiled_accounting_model = "futures_margin")))
  testthat::expect_identical(folds, 0L)
})

# The pin's witness_zero_pulses: the validated execution spec of a holding
# run on the 14-bar witness snapshot with a declared asset state, captured at
# the fold envelope. The run stops there: only its spec is used.
zero_pulse_source_spec <- function() {
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  testthat::local_mocked_bindings(ledgr_fold_envelope = function(execution, output_handler) {
    seen$execution <- execution
    stop("the spec is captured")
  }, .package = "ledgr")
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    want <- list()[[substr(ctx$ts_utc, 1L, 10L)]]
    if (!is.null(want)) targets[names(want)] <- want
    targets
  }
  experiment <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 5000),
    cost_model = ledgr::ledgr_cost_zero(), asset_state = list(flag = FALSE))
  try(close(ledgr::ledgr_run(experiment, run_id = "lw-zero-source")), silent = TRUE)
  if (is.null(seen$execution)) stop("the source run reached no fold")
  seen$execution
}

testthat::test_that("a fold with no pulses returns the recorded empty result on its own state axis and on a reordered one", {
  ledgr_test_claim("LCL-0610", block = "LTB-0610", rule = "contract-execution-fold-core",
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

# The pin's s4_opening, a scenario with its own input: 10 A at 28 and 5 B at
# 47 with 10,000 cash on the slice-4 bars; A to 14 on day 3, B to 2 on day 5,
# A out and 3 C on day 8. Run uncached (it is built from this file's
# helpers), once for the reference and invariant blocks.
opening_def <- list(snapshot_id = "s4_opening", bars = slice4_bars, snapshot_args = slice4_args,
  run_id = "s4-s4_opening", seed = 21L, opening_cash = 1e4, experiment = function(snapshot) {
    plan <- list("2020-01-03T16:00:00Z" = c(A = 14), "2020-01-05T16:00:00Z" = c(B = 2),
                 "2020-01-08T16:00:00Z" = c(A = 0, C = 3))
    strategy <- function(ctx, params) {
      target <- ctx$hold()
      step <- plan[[ctx$ts_utc]]
      if (!is.null(step)) for (id in intersect(names(step), names(target))) target[[id]] <- step[[id]]
      target
    }
    ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
      opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 10, B = 5), cost_basis = c(A = 28, B = 47)))
  })
opening <- local({
  run <- NULL
  function() {
    if (is.null(run)) run <<- tryCatch(ledgr_test_scenario_run(opening_def), error = identity)
    completed(run, "the opening run")
  }
})

# Review profile: compares the opening run, a durable pin run (about 1 s).
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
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

# Review profile: checks the opening run, a durable pin run (about 1 s).
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("the opening run conserves cash, reconciles its fees and keeps every position equal to its lots", {
  ledgr_test_claim("LCL-0612", block = "LTB-0612", rule = "contract-execution-accounting-events", kind = "invariant")
  testthat::expect_identical(ledgr_test_invariant_violations(opening(), opening_def$opening_cash), character())
})

# A second and a third durable execution of the opening scenario (the
# unchanged and the halved bars), so review.
# ledgr-test-profile: review
testthat::test_that("halving the opening run's bars after day 6 changes no decision, fill, ledger row or equity row up to it", {
  ledgr_test_claim("LCL-0627", block = "LTB-0627", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("s4_opening", as.POSIXct("2020-01-06 16:00:00", tz = "UTC"),
                                                             def = opening_def), character())
})

testthat::test_that("every retired run control is refused by name at the experiment, run, sweep and walk-forward entries", {
  ledgr_test_claim("LCL-0613", block = "LTB-0613", rule = "contract-config-construction", kind = "negative")
  # The retired-control refusal is newer than the pin: of the fifty cases the
  # pin accepted 31 and refused 19 with other conditions (refusals.csv rows
  # retired_*; PROVENANCE.md), so it records no literal. The contracted
  # classes and the key named in backticks are asserted.
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(...) {
    ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                                cost_model = ledgr::ledgr_cost_zero(), ...)
  }
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L)))
  walk_folds <- ledgr_fold_list(list(
    ledgr::ledgr_fold("2021-01-04T00:00:00Z", "2021-01-07T00:00:00Z", "2021-01-08T00:00:00Z", "2021-01-11T00:00:00Z",
                      fold_seq = 1L)), constructor = list(type_id = "explicit"))
  walk <- function(experiment, ...) {
    ledgr::ledgr_walk_forward(experiment, grid = grid, folds = walk_folds,
    selection_rule = ledgr::ledgr_rule_argmax("sharpe_ratio"), ...)
  }
  base <- make()
  values <- list(execution_mode = "audit_log", event_mode = "buffered", db_live = TRUE, checkpoint_every = 10000L,
                 telemetry_stride = 1L)
  entries <- list(
    experiment = function(argument, controlled) do.call(make, argument),
    run = function(argument, controlled) ledgr::ledgr_run(controlled, run_id = "retired"),
    sweep = function(argument, controlled) ledgr::ledgr_sweep(controlled, grid),
    walk_forward_argument = function(argument, controlled) do.call(walk, c(list(base), argument)),
    walk_forward_control = function(argument, controlled) walk(controlled))
  # Every key at every entry, with its value and with NULL.
  folds <- folds_entered(for (key in names(values)) for (entry in names(entries)) for (form in c("value", "null")) {
    argument <- stats::setNames(list(if (form == "value") values[[key]] else NULL), key)
    controlled <- base
    controlled$control <- argument
    refused <- tryCatch({
      entries[[entry]](argument, controlled)
      NULL
    }, error = identity)
    what <- sprintf("retired_%s_%s_%s", key, entry, form)
    testthat::expect_s3_class(refused, "ledgr_retired_control")
    testthat::expect_s3_class(refused, "ledgr_invalid_args")
    testthat::expect_true(grepl(paste0("`", key, "`"), conditionMessage(refused), fixed = TRUE), label = what)
  })
  testthat::expect_identical(folds, 0L)
  testthat::expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})

testthat::test_that("ledgr_run refuses an empty run_id and non-list params with the recorded conditions before any fold or run row", {
  ledgr_test_claim("LCL-0614", block = "LTB-0614", rule = "contract-execution-entry-points", kind = "negative")
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                        cost_model = ledgr::ledgr_cost_zero())
  folds <- folds_entered({
    ledgr_test_expect_refusal("fold-entry", "run_id_empty", ledgr::ledgr_run(experiment, run_id = ""))
    ledgr_test_expect_refusal("fold-entry", "params_not_list", ledgr::ledgr_run(experiment, params = "bad", run_id = "bad-params"))
  })
  testthat::expect_identical(folds, 0L)
  testthat::expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})

testthat::test_that("a sealed snapshot changed after sealing is refused with the recorded condition before any run reads it", {
  ledgr_test_claim("LCL-0615", block = "LTB-0615", rule = "contract-execution-snapshot-trust", kind = "negative")
  path <- ledgr_test_fixture_copy("witness_daily")
  # The tamper comes first, on a never-used copy, through a raw connection.
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  DBI::dbExecute(con, "UPDATE snapshot_bars SET close = close + 1 WHERE instrument_id = 'B' AND ts_utc = (SELECT MIN(ts_utc) FROM snapshot_bars)")
  DBI::dbDisconnect(con, shutdown = TRUE)
  ran <- FALSE
  tampered_run <- function() {
    snapshot <- ledgr::ledgr_snapshot_open(path, "lw_witness")
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    experiment <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 5000),
                                          cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(experiment, run_id = "tampered"))
    ran <<- TRUE
  }
  ledgr_test_expect_refusal("fold-entry", "snapshot_tampered", tampered_run())
  testthat::expect_false(ran)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  testthat::expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM runs")$n, 0)
})

# Blocks below keep an independent oracle where the pin has no record: the
# expected values are literals, hand arithmetic or a comparison stated in the
# block, on the smallest input that carries the rule.

# The arguments of an internal execution spec built by hand (an internal
# hand-off that no public input reaches): `close` has one row per instrument
# and one column per daily pulse from 2024-01-01; open equals close, high and
# low lie `spread` around it; a flat strategy, 1,000 cash, zero cost.
hand_spec_args <- function(close, spread = 0, volume = 0) {
  ids <- rownames(close)
  pulses <- as.POSIXct("2024-01-01", tz = "UTC") + 86400 * (seq_len(ncol(close)) - 1L)
  bars <- do.call(rbind, lapply(ids, function(id) {
    data.frame(instrument_id = id, ts_utc = pulses, open = close[id, ],
    high = close[id, ] + spread, low = close[id, ] - spread, close = close[id, ], volume = volume, gap_type = "",
    is_synthetic = FALSE, stringsAsFactors = FALSE)
  }))
  config <- list(universe = list(instrument_ids = ids), history_policy = ledgr_history_policy(),
    availability = list(universe_rule = NULL, valuation_policy = unclass(ledgr_valuation_stale(.Machine$integer.max, "freeze"))))
  substrate <- ledgr_history_substrate(bars = ledgr_test_hydrated_bars(bars, ids, pulses), instrument_ids = ids, axis = pulses,
    availability_data = list(families = data.frame(family = character(), stringsAsFactors = FALSE),
                             sessions = ledgr_bar_native_sessions(pulses)),
    availability_config = config, snapshot_hash = "execution-spec-test", clock_kind = "bar_native")
  substrate <- ledgr_history_substrate_bind_features(substrate,
    ledgr_projection_from_feature_matrix(feature_matrix = list(), universe = ids, pulses_posix = pulses))
  strategy <- function(ctx, params) ctx$flat()
  list(run_id = "execution-spec-test", instrument_ids = ids, strategy_fn = strategy, strategy_params = list(),
       strategy_call_signature = ledgr_strategy_signature(strategy), pulses_posix = pulses,
       pulses_iso = vapply(pulses, ledgr_normalize_ts_utc, character(1)), max_pulses = Inf,
       state = list(cash = 1000, positions = stats::setNames(rep(0, length(ids)), ids)),
       strategy_state = list(values = list(), axis = ids), strategy_state_declaration = ledgr_strategy_state_normalize(),
       history_substrate = substrate, feature_defs = list(), active_alias_map = NULL, risk_plan = NULL,
       cost_resolver = ledgr_test_cost_resolver(spread_bps = 0, commission_fixed = 0), event_seq_start = 1L,
       telemetry = ledgr_sweep_telemetry_env(), seed = 123L, compiled_accounting_model = NULL,
       availability_provider = ledgr_availability_provider_from_substrate(substrate, config, "execution-spec-test"),
       execution_opportunities_posix = pulses[-1L])
}

# AAA closes 100 then 200, BBB 101 then 201: the two-pulse hand spec, with
# fields replaced as modifyList() replaces them.
hand_close <- rbind(AAA = c(100, 200), BBB = c(101, 201))
hand_spec <- function(...) {
  do.call(ledgr_execution_spec, utils::modifyList(hand_spec_args(hand_close), list(...), keep.null = TRUE))
}

testthat::test_that("an execution spec carries only the canonical payload and refuses malformed fields before any fold", {
  ledgr_test_claim("LCL-0900", block = "LTB-0900", rule = "contract-execution-fold-core", kind = "negative")
  spec <- hand_spec()
  testthat::expect_s3_class(spec, "ledgr_execution_spec")
  testthat::expect_identical(spec$spec_version, "ledgr_execution_spec_v1")
  testthat::expect_identical(setdiff(names(unclass(spec)), "spec_version"), c("run_id", "instrument_ids", "strategy_fn",
    "strategy_params", "strategy_call_signature", "pulses_posix", "pulses_iso", "max_pulses", "state", "strategy_state",
    "strategy_state_declaration", "strategy_state_default_scalars", "position_facts", "position_fact_unknown_basis",
    "history_substrate", "feature_defs", "active_alias_map", "risk_plan", "cost_resolver", "event_seq_start", "telemetry",
    "seed", "compiled_accounting_model", "availability_provider", "execution_opportunities_posix", "schedule_params"))
  testthat::expect_s3_class(spec$risk_plan, "ledgr_compiled_risk_plan")
  testthat::expect_identical(length(spec$risk_plan$steps), 0L)
  testthat::expect_null(spec$compiled_accounting_model)

  invalid <- "ledgr_invalid_execution_spec"
  testthat::expect_error(ledgr_execute_fold(list(runtime_projection = NULL), output_handler = list()), class = invalid)
  testthat::expect_error(hand_spec(strategy_fn = 1), class = invalid)
  bad_projection <- spec
  bad_projection$history_substrate$feature_projection <- list()
  testthat::expect_error(ledgr_validate_execution_spec(bad_projection), class = invalid)
  testthat::expect_error(hand_spec(risk_plan = list()), class = "ledgr_invalid_risk_plan")
  malformed <- structure(list(risk_schema_version = ledgr_risk_schema_version, steps = list(list(type_id = "long_only",
    schema_version = ledgr_risk_schema_version, args = list()))), class = c("ledgr_compiled_risk_plan", "list"))
  testthat::expect_error(hand_spec(risk_plan = malformed), class = "ledgr_invalid_risk_plan")
  # A well-formed compiled step of an unknown type is refused at the spec,
  # so the fold's step compiler never sees one.
  valid <- ledgr_risk_plan_compile(ledgr::ledgr_risk_chain(ledgr::ledgr_risk_long_only()), params = list())
  testthat::expect_s3_class(hand_spec(risk_plan = valid), "ledgr_execution_spec")
  unknown <- valid
  unknown$steps[[1L]]$type_id <- "other"
  testthat::expect_true(inherits(unknown$steps[[1L]], "ledgr_compiled_risk_step"))
  testthat::expect_error(hand_spec(risk_plan = unknown), "`risk_plan` contains an invalid compiled risk step.", fixed = TRUE,
                         class = "ledgr_invalid_risk_plan")

  # An availability provider needs exactly one aligned, typed opening
  # opportunity.
  provider <- structure(list(valuation_policy = list(max_sessions = 1L)), class = c("ledgr_availability_provider", "list"))
  opening <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  testthat::expect_identical(hand_spec(availability_provider = provider, execution_opportunities_posix = opening)$execution_opportunities_posix,
                             opening)
  refused <- list(none = NULL, two = c(opening, opening + 1), missing = as.POSIXct(NA_character_, tz = "UTC"),
                  text = "2024-01-01T12:00:00Z")
  for (case in names(refused)) {
    testthat::expect_error(hand_spec(availability_provider = provider, execution_opportunities_posix = refused[[case]]),
                           class = invalid, info = paste("opening opportunity:", case))
  }
})

# One spot-FIFO fold over hand-built bars (high and low half a unit around the
# close, volume 1,000) with an opening book, a fixed fee of 0.25 and a target
# path of one target vector per pulse, under the given accounting selector.
# Returns the fold, its handler's events and the summary read two ways.
fifo_fold <- function(close, opening, cost_basis, path, model) {
  ids <- rownames(close)
  run_id <- "compiled-spot-fifo-parity"
  args <- hand_spec_args(close, spread = 0.5, volume = 1000)
  colnames(close) <- args$pulses_iso
  rows <- ledgr_opening_position_event_rows(run_id = run_id, ts_utc = args$pulses_posix[[1L]], positions = opening,
                                            cost_basis = cost_basis, event_seq_start = 1L)
  step <- 0L
  strategy <- function(ctx, params) {
    step <<- step + 1L
    path[[step]]
  }
  args[c("run_id", "strategy_fn", "strategy_call_signature", "state", "cost_resolver", "event_seq_start",
         "compiled_accounting_model")] <- list(run_id, strategy, ledgr_strategy_signature(strategy),
    list(cash = 1000, positions = opening, lot_state = ledgr_lot_book_from_opening(instrument_ids = ids, positions = opening,
                                                                                    cost_basis = cost_basis)),
    ledgr_test_cost_resolver(spread_bps = 0, commission_fixed = 0.25), as.integer(nrow(rows)) + 1L, model)
  handler <- ledgr_output_handler(ledgr_output_sink_memory(run_id))
  handler$append_event_rows(rows)
  fold <- ledgr_execute_fold(do.call(ledgr_execution_spec, args), handler)
  kernel <- ledgr_metric_kernel(context = ledgr::ledgr_metric_context(), pulses = args$pulses_posix)
  typed <- handler$typed_events()
  list(fold = fold, events = handler$events(), fills = ledgr_fills_from_events(typed, args$pulses_posix),
       inline_summary = handler$inline_summary(run_id, kernel, fold$equity_facts),
       reconstructed = ledgr_sweep_summary_from_ordered_events(events = typed, pulses_posix = args$pulses_posix, close_mat = close,
         initial_cash = 1000, instrument_ids = ids, run_id = run_id, metric_kernel = kernel))
}

# The compiled kernel's boundary returns segments sized to the live lots, so
# live lots, cached aggregates and Kahan state are compared, not the layout.
lot_state_view <- function(book) {
  c(list(live = ledgr_lot_book_live(book)[c("pos", "qty", "price")]),
    unclass(book)[c("net_by_inst", "cost_basis_by_inst", "total_cost_basis", "realized_pnl", "realized_comp")])
}

# ledgr_cpp_spot_fifo_batch() on one instrument's fills from a seed book, the
# fills one second apart from `first` seconds after 2020-01-01.
cpp_batch <- function(label, side, qty, price, seed_qty = numeric(), seed_price = numeric(), first = 0) {
  n <- length(qty)
  basis <- sum(seed_qty * seed_price)
  ledgr_cpp_spot_fifo_batch(label, rep.int(1L, n), rep("AAA", n), side, qty, price, rep(0, n),
    as.numeric(as.POSIXct("2020-01-01", tz = "UTC")) + first + seq_len(n) - 1, 1L, sum(seed_qty), sum(seed_qty), 1000,
    rep.int(1L, length(seed_qty)), seed_qty, seed_price, basis, basis, 0, 0)
}

testthat::test_that("the spot_fifo selector equals the R FIFO fold, and the compiled kernel equals the R lot kernel on fractional books", {
  ledgr_test_claim("LCL-0006", block = "LTB-0006", rule = "contract-execution-compiled-accounting", kind = "invariant")
  # Selector equality: after its admission checks the fold runs the R FIFO
  # for spot_fifo too, so both arms must agree on one and on three
  # instruments (opening lots, partial closes, a short-lived position).
  cases <- list(
    one = list(close = rbind(AAA = 10:13), opening = c(AAA = 2), basis = c(AAA = 10),
               path = list(c(AAA = 1), c(AAA = 3), c(AAA = 3), c(AAA = 3))),
    three = list(close = rbind(AAA = 10:13, BBB = 20:17, CCC = 30:33), opening = c(AAA = 2, BBB = 0, CCC = 1),
                 basis = c(AAA = 10, CCC = 30), path = list(c(AAA = 1, BBB = 2, CCC = 0), c(AAA = 3, BBB = 1, CCC = 2),
                                                           c(AAA = 3, BBB = 1, CCC = 2), c(AAA = 3, BBB = 1, CCC = 2))))
  for (case in names(cases)) {
    x <- cases[[case]]
    storage.mode(x$close) <- "double"
    r <- fifo_fold(x$close, x$opening, x$basis, x$path, NULL)
    s <- fifo_fold(x$close, x$opening, x$basis, x$path, "spot_fifo")
    rule <- paste("spot_fifo selector equals the R fold:", case)
    testthat::expect_equal(as.data.frame(s$events), as.data.frame(r$events), ignore_attr = TRUE, info = rule)
    testthat::expect_equal(s$fills, r$fills, info = rule)
    testthat::expect_equal(s$inline_summary, r$inline_summary, info = rule)
    testthat::expect_equal(s$reconstructed, r$reconstructed, info = rule)
    testthat::expect_equal(s$fold$state[c("cash", "positions")], r$fold$state[c("cash", "positions")], info = rule)
    testthat::expect_identical(lot_state_view(s$fold$state$lot_state), lot_state_view(r$fold$state$lot_state), info = rule)
    testthat::expect_identical(s$fold$next_event_seq, r$fold$next_event_seq, info = rule)
  }

  # Kernel parity on a fractional reversal: lots, realized PnL and cost basis
  # after each fill equal the R kernel's.
  side <- c(rep("SELL", 4), rep("BUY", 2), "SELL")
  qty <- c(2.117, 0.129, 0.520, 2.254, 4.151, 1.016, 0.500)
  price <- c(54.45, 28.01, 29.28, 47.48, 40.96, 16.13, 20)
  book <- ledgr_lot_book(1L)
  realized <- basis <- numeric(length(qty))
  for (i in seq_along(qty)) {
    book <- ledgr_lot_fill(book, 1L, ledgr_lot_side(side[[i]]), qty[[i]], price[[i]], 0)$book
    realized[[i]] <- book$realized_pnl
    basis[[i]] <- book$total_cost_basis
  }
  reversal <- cpp_batch("fractional-reversal", side, qty, price, first = 1)
  testthat::expect_identical(reversal$lot_qty, ledgr_lot_book_live(book, 1L)$qty, info = "compiled lots equal R lots")
  testthat::expect_identical(reversal$event_realized, realized, info = "compiled realized PnL equals R")
  testthat::expect_identical(reversal$event_cost_basis, basis, info = "compiled cost basis equals R")

  # The full fill magnitude belongs in both dust scales of the consumption
  # loop: a fill crossing four seed lots leaves lots of one sign only (the
  # numbers may differ from R's in the last bit).
  dust_price <- c(52.71, 38.22, 36.88, 47.48)
  for (dust in list(list(side = "BUY", qty = -c(1.078, 1.437, 0.536, 1.704), sign = 1),
                    list(side = "SELL", qty = c(1.078, 1.437, 0.536, 1.704), sign = -1))) {
    seeded <- ledgr_lot_book(1L)
    seeded$capacity[[1L]] <- length(dust$qty)
    seeded$lot_qty <- dust$qty
    seeded$lot_price <- dust_price
    seeded$head[[1L]] <- 1L
    seeded$tail[[1L]] <- length(dust$qty)
    seeded$net_by_inst[[1L]] <- sum(dust$qty)
    seeded$cost_basis_by_inst[[1L]] <- seeded$total_cost_basis <- sum(dust$qty * dust_price)
    seeded <- ledgr_lot_fill(seeded, 1L, ledgr_lot_side(dust$side), 6.136, 69.29, 0)$book
    out <- cpp_batch(paste0("fractional-dust-scale-", tolower(dust$side)), dust$side, 6.136, 69.29, dust$qty, dust_price)
    live <- ledgr_lot_book_live(seeded, 1L)
    testthat::expect_equal(out[c("lot_qty", "lot_price")], list(lot_qty = live$qty, lot_price = live$price), tolerance = 1e-12)
    testthat::expect_equal(c(out$event_realized, out$event_cost_basis), c(seeded$realized_pnl, seeded$total_cost_basis),
                           tolerance = 1e-12)
    testthat::expect_identical(unique(sign(out$lot_qty)), dust$sign, info = paste("dust lots keep one sign:", dust$side))
  }
  # Buying 0.1 and 0.2 and selling 0.3 leaves no dust lot.
  popped <- cpp_batch("compiled-fractional-dust", c("BUY", "BUY", "SELL"), c(0.1, 0.2, 0.3), c(10, 10, 10), first = 86400)
  testthat::expect_length(popped$lot_qty, 0L)
  testthat::expect_equal(popped$total_cost_basis, 0)

  # A public sweep under a parameterized weight cap: the spot_fifo selector
  # equals the R path, records its selector and the risk plan, and refuses an
  # invalid cap as the R path does. AAA rises one unit a day from 100.
  bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5, instrument_id = "AAA", open = 100 + 0:5,
                     high = 101 + 0:5, low = 99 + 0:5, close = 100 + 0:5, volume = 1000, stringsAsFactors = FALSE)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = ledgr_test_fresh_path("spot_fifo_risk"), snapshot_id = "spot_fifo_risk")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  buy_first <- function(ctx, params) {
    if (!identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) return(ctx$hold())
    targets <- ctx$flat()
    targets["AAA"] <- 1000
    targets
  }
  risk <- ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap"))
  exp <- ledgr::ledgr_experiment(snapshot, buy_first, opening = ledgr::ledgr_opening(cash = 100000), risk_chain = risk,
                                 cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(low = list(strategy = list(cap = 0.10)), high = list(strategy = list(cap = 0.20)))
  r_path <- ledgr::ledgr_sweep(exp, grid, seed = 123L)
  s_path <- ledgr::ledgr_sweep(exp, grid, seed = 123L, compiled_accounting_model = "spot_fifo")
  testthat::expect_identical(as.character(s_path$status), as.character(r_path$status))
  testthat::expect_equal(s_path$final_equity, r_path$final_equity, tolerance = 1e-12)
  testthat::expect_equal(s_path$n_trades, r_path$n_trades)
  testthat::expect_identical(s_path$risk_chain_hash, r_path$risk_chain_hash)
  testthat::expect_true(all(vapply(s_path$provenance, function(p) identical(p$risk_plan_json, ledgr_risk_plan_json(risk)), logical(1))))
  testthat::expect_identical(attr(s_path, "execution_assumptions")$compiled_accounting_model, "spot_fifo")
  testthat::expect_gt(s_path$final_equity[[2]], s_path$final_equity[[1]])
  failed <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(ok = list(strategy = list(cap = 0.10)), bad = list(strategy = list(cap = 2))),
                               seed = 123L, stop_on_error = FALSE, compiled_accounting_model = "spot_fifo")
  testthat::expect_identical(as.character(failed$status), c("DONE", "FAILED"))
  testthat::expect_identical(failed$error_class[[2]], "ledgr_invalid_risk_model")
})

testthat::test_that("the spot_fifo dispatch guard admits only the memory handler and only FILL plan kinds", {
  ledgr_test_claim("LCL-0507", block = "LTB-0517", rule = "contract-execution-compiled-accounting", kind = "negative")
  unavailable <- "ledgr_compiled_spot_fifo_unavailable"
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  durable <- ledgr_output_handler(ledgr_output_sink_duckdb(con = con, run_id = "compiled-duckdb-refusal",
                                                           run_wall_start = as.POSIXct("2024-01-01", tz = "UTC")))
  # Absent, not a callable stub.
  testthat::expect_false("append_compiled_spot_batch" %in% names(durable))
  spec <- hand_spec(compiled_accounting_model = "spot_fifo")
  testthat::expect_error(ledgr_require_compiled_spot_fifo_dispatch(spec, durable), regexp = "memory output handler", class = unavailable)
  testthat::expect_error(ledgr_execute_fold(spec, durable), regexp = "memory output handler", class = unavailable)
  memory <- ledgr_output_handler(ledgr_output_sink_memory("compiled-memory-admitted"))
  testthat::expect_true(ledgr_require_compiled_spot_fifo_dispatch(spec, memory))
  # The FILL-only check at fold entry, on every non-FILL kind.
  testthat::expect_true(ledgr_require_compiled_spot_fifo_event_kinds("FILL"))
  for (kind in c("CASHFLOW", "DISPOSITION", "SYNTHETIC_UNKNOWN")) {
    testthat::expect_error(ledgr_require_compiled_spot_fifo_event_kinds(c("FILL", kind)), class = unavailable,
                           info = paste("spot_fifo must refuse plan kind", kind))
  }
})

testthat::test_that("the fold aligns targets returned in another instrument order by instrument ID", {
  ledgr_test_claim("LCL-0901", block = "LTB-0901", rule = "contract-strategy-outputs", kind = "reference")
  seen <- list()
  strategy <- function(ctx, params) {
    seen[[length(seen) + 1L]] <<- ctx$hold()
    stats::setNames(c(2, 1), c("BBB", "AAA"))
  }
  handler <- ledgr_output_handler(ledgr_output_sink_memory("target-delta-alignment"))
  ledgr_execute_fold(hand_spec(strategy_fn = strategy, strategy_call_signature = ledgr_strategy_signature(strategy)), handler)
  events <- handler$events()
  testthat::expect_equal(as.numeric(seen[[2L]][c("AAA", "BBB")]), c(1, 2), info = "BBB = 2 must not reach AAA")
  testthat::expect_identical(events$instrument_id, c("AAA", "BBB"))
  testthat::expect_equal(events$qty, c(1, 2))
})

testthat::test_that("a fold started from unnamed positions shows the strategy named positions and a universe index", {
  ledgr_test_claim("LCL-0902", block = "LTB-0902", rule = "contract-context-pulse-data", kind = "reference")
  seen <- list()
  strategy <- function(ctx, params) {
    seen[[length(seen) + 1L]] <<- list(hold = ctx$hold(), position = ctx$position, aaa = match("AAA", ctx$universe),
      bad = match("ZZZ", ctx$universe), error = testthat::capture_error(match("ZZZ", ctx$universe)))
    stats::setNames(c(1, 0), c("AAA", "BBB"))
  }
  ledgr_execute_fold(hand_spec(strategy_fn = strategy, strategy_call_signature = ledgr_strategy_signature(strategy),
                               state = list(cash = 1000, positions = c(0, 0))),
                     ledgr_output_handler(ledgr_output_sink_memory("primitive-position-snapshot")))
  testthat::expect_identical(names(seen[[1L]]$hold), c("AAA", "BBB"))
  testthat::expect_equal(as.numeric(seen[[1L]]$hold), c(0, 0))
  testthat::expect_identical(names(seen[[1L]]$position), c("AAA", "BBB"))
  testthat::expect_equal(seen[[2L]]$position, c(AAA = 1, BBB = 0))
  testthat::expect_identical(seen[[1L]][c("aaa", "bad")], list(aaa = 1L, bad = NA_integer_))
  testthat::expect_null(seen[[1L]]$error)
})

testthat::test_that("the target-change test is absolute at small magnitude and relative to the target above it", {
  ledgr_test_claim("LCL-0516", block = "LTB-0526", rule = "contract-execution-fold-core", kind = "reference")
  tolerance <- sqrt(.Machine$double.eps)
  testthat::expect_false(ledgr_fold_target_changed(tolerance, 0, tolerance = tolerance))
  testthat::expect_true(ledgr_fold_target_changed(tolerance + .Machine$double.eps, 0, tolerance = tolerance))
  testthat::expect_false(ledgr_fold_target_changed(100 + tolerance * 100, 100, tolerance = tolerance))
  testthat::expect_true(ledgr_fold_target_changed(100 + 2 * tolerance * 100, 100, tolerance = tolerance))
})

# The internal config constructor's arguments on a witness_daily copy: the
# first three sessions, 1,000 cash, zero cost.
witness_config_args <- function(snapshot, strategy, universe) {
  cost <- ledgr::ledgr_cost_zero()
  list(snapshot = snapshot, universe = universe, strategy = strategy, cost_model_hash = ledgr_cost_model_hash(cost),
       cost_plan_json = ledgr_cost_plan_json(cost),
       backtest = ledgr_backtest_config(start = "2021-01-04T00:00:00Z", end = "2021-01-06T00:00:00Z", initial_cash = 1000))
}

testthat::test_that("the internal config constructor returns a validated ledgr_config that prints its timing model", {
  ledgr_test_claim("LCL-0911", block = "LTB-0911", rule = "contract-config-construction", kind = "reference")
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  config <- do.call(ledgr_config, witness_config_args(snapshot, function(ctx, params) ctx$flat(), c("A", "B")))
  testthat::expect_s3_class(config, "ledgr_config")
  testthat::expect_no_error(validate_ledgr_config(config))
  printed <- utils::capture.output(print(config))
  testthat::expect_true(any(grepl("ledgr_config", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Timing Model:", printed, fixed = TRUE)))
})

testthat::test_that("the internal config constructor refuses every retired control by name, and a stored mode field is refused", {
  ledgr_test_claim("LCL-0912", block = "LTB-0912", rule = "contract-config-construction", kind = "negative")
  # The experiment, run, sweep and walk-forward entries are LTB-0613's; this
  # block adds ledgr_config() and ledgr_config(control = ). The refusal is
  # newer than the pin, so the class and the key named are asserted.
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  args <- witness_config_args(snapshot, function(ctx, params) ctx$flat(), "A")
  values <- list(execution_mode = "audit_log", event_mode = "buffered", db_live = TRUE, checkpoint_every = 10000L,
                 telemetry_stride = 1L)
  for (key in names(values)) for (form in c("argument", "control")) {
    extra <- if (form == "argument") values[key] else list(control = values[key])
    refused <- tryCatch({
      do.call(ledgr_config, c(args, extra))
      NULL
    }, error = identity)
    what <- sprintf("ledgr_config() %s %s", form, key)
    testthat::expect_s3_class(refused, "ledgr_retired_control")
    testthat::expect_s3_class(refused, "ledgr_invalid_args")
    testthat::expect_true(grepl(paste0("`", key, "`"), conditionMessage(refused), fixed = TRUE), label = what)
  }
  stored <- do.call(ledgr_config, args)
  stored$engine$execution_mode <- "audit_log"
  testthat::expect_error(validate_ledgr_config(stored), "engine.execution_mode is retired", fixed = TRUE, class = "ledgr_invalid_config")
})

# One witness_daily copy shared by the durable blocks below whose strategy
# ignores the bars, opened by each.
witness_shared <- local({
  path <- NULL
  function() {
    if (is.null(path)) path <<- ledgr_test_fixture_copy("witness_daily", envir = testthat::teardown_env())
    ledgr::ledgr_snapshot_open(path, "lw_witness")
  }
})

# Review: a public run and a public sweep, then a walk-forward session (two
# training candidates and one test run) with the fold entry counted.
# ledgr-test-profile: review
testthat::test_that("run, sweep and walk-forward build their execution specs through one constructor and enter one fold core", {
  ledgr_test_claim("LCL-0013", block = "LTB-0015", rule = "contract-execution-entry-points", kind = "invariant")
  snapshot <- witness_shared()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  specs <- folds <- 0L
  spec <- ledgr_execution_spec
  fold <- ledgr_execute_fold
  testthat::local_mocked_bindings(
    ledgr_execution_spec = function(...) {
      specs <<- specs + 1L
      spec(...)
    },
    ledgr_execute_fold = function(...) {
      folds <<- folds + 1L
      fold(...)
    }, .package = "ledgr")
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (ctx$close[["A"]] >= params$threshold) targets["A"] <- params$qty
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
  run <- ledgr::ledgr_run(exp, params = list(qty = 0, threshold = 999), run_id = "execution-spec-route")
  on.exit(close(run), add = TRUE)
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(single = list(strategy = list(qty = 0, threshold = 999))), seed = 1L)
  testthat::expect_s3_class(run, "ledgr_backtest")
  testthat::expect_s3_class(sweep, "ledgr_sweep_results")
  testthat::expect_identical(c(specs = specs, folds = folds), c(specs = 2L, folds = 2L), info = "run and sweep share one fold core")
  folds <- 0L
  wf <- ledgr::ledgr_walk_forward(exp, ledgr::ledgr_grid_named(trade = list(strategy = list(qty = 1, threshold = 30)),
                                                               idle = list(strategy = list(qty = 0, threshold = 999))),
    ledgr_fold_list(list(ledgr::ledgr_fold("2021-01-04T00:00:00Z", "2021-01-07T00:00:00Z", "2021-01-08T00:00:00Z",
                                           "2021-01-11T00:00:00Z", fold_seq = 1L)), constructor = list(type_id = "explicit")),
    ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 123L)
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  testthat::expect_identical(folds, 3L, info = "walk-forward routes two candidates and one test run through the fold core")
})

# Review, as the old blocks: a durable run on its own snapshot read back from its run row.
# ledgr-test-profile: review
testthat::test_that("a run on a sealed snapshot with a subset universe and fixed features completes and stores the snapshot ID", {
  ledgr_test_claim("LCL-0903", block = "LTB-0903", rule = "contract-execution-entry-points", kind = "reference")
  # BBB is an instrument of the snapshot without bars, outside the universe.
  path <- ledgr_test_fresh_path("subset_universe")
  snapshot <- ledgr::ledgr_snapshot_from_df(ledgr_test_make_bars(c("AAA", "CCC"), as.Date("2020-01-01") + 0:2),
    instruments_df = data.frame(instrument_id = c("AAA", "BBB", "CCC")), db_path = path, snapshot_id = "subset_universe")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (ctx$close[["AAA"]] > 0) targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, features = list(ledgr::ledgr_ind_sma(2)), universe = c("AAA", "CCC"),
                                 opening = ledgr::ledgr_opening(cash = 10000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, params = list(qty = 1), run_id = "subset-run")
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(bt$run_id, "subset-run")
  testthat::expect_true(nrow(ledgr::ledgr_run_fills(bt)) > 0L)
  run <- DBI::dbGetQuery(get_connection(snapshot), "SELECT status, snapshot_id FROM runs WHERE run_id = 'subset-run'")
  testthat::expect_identical(as.list(run), list(status = "DONE", snapshot_id = "subset_universe"))
})

# An experiment over a counted feature function on the shared witness copy.
counted_feature_experiment <- function(snapshot, calls) {
  features <- function(params) {
    calls$n <- calls$n + 1L
    list(ledgr::ledgr_ind_sma(params$n))
  }
  ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = features,
                          opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
}

testthat::test_that("an experiment keeps its feature function unevaluated", {
  ledgr_test_claim("LCL-0914", block = "LTB-0914", rule = "contract-context-feature-path", kind = "reference")
  snapshot <- witness_shared()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  exp <- counted_feature_experiment(snapshot, calls)
  testthat::expect_identical(exp$features_mode, "function")
  testthat::expect_identical(calls$n, 0L, info = "an experiment must not evaluate its feature function")
})

# Heavy protocol, where the old block ran: one durable run to count a single
# feature evaluation.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a run evaluates its experiment's feature function exactly once", {
  ledgr_test_claim("LCL-0904", block = "LTB-0904", rule = "contract-context-feature-path", kind = "reference")
  snapshot <- witness_shared()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  bt <- ledgr::ledgr_run(counted_feature_experiment(snapshot, calls), params = list(n = 2), run_id = "feature-fn-run")
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(calls$n, 1L, info = "a run evaluates its feature function once")
})

# Heavy protocol, where the old block ran: two durable runs on two fixture
# copies, one through each entry point.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_run and ledgr_backtest give the same equity and cash on the same input", {
  ledgr_test_claim("LCL-0905", block = "LTB-0905", rule = "contract-execution-entry-points", kind = "invariant")
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["A"] <- params$qty
    targets
  }
  run_path <- ledgr_test_fixture_copy("witness_daily")
  backtest_path <- ledgr_test_fixture_copy("witness_daily")
  snapshot <- ledgr::ledgr_snapshot_open(run_path, "lw_witness")
  legacy <- ledgr::ledgr_snapshot_open(backtest_path, "lw_witness")
  on.exit({
    ledgr::ledgr_snapshot_close(snapshot)
    ledgr::ledgr_snapshot_close(legacy)
  }, add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 10000), universe = "A",
                                 cost_model = ledgr::ledgr_cost_zero())
  bt_run <- ledgr::ledgr_run(exp, params = list(qty = 1), run_id = "exp-parity")
  bt_backtest <- ledgr_test_run(snapshot = legacy, strategy = strategy, strategy_params = list(qty = 1), universe = "A",
    start = legacy$metadata$start_date, end = legacy$metadata$end_date, initial_cash = 10000, db_path = backtest_path,
    run_id = "legacy-parity", cost_model = ledgr::ledgr_cost_zero())
  on.exit({
    close(bt_run)
    close(bt_backtest)
  }, add = TRUE, after = FALSE)
  a <- tibble::as_tibble(bt_run, what = "equity")
  b <- tibble::as_tibble(bt_backtest, what = "equity")
  testthat::expect_equal(a[c("equity", "cash")], b[c("equity", "cash")])
})

# Heavy protocol, where the old blocks ran: two durable runs on an own
# snapshot and every result reader of the second.
# ledgr-test-profile: heavy_protocol
testthat::test_that("an opening book enters as an opening ledger row, reconstructs from the store and seeds FIFO cost basis", {
  ledgr_test_claim("LCL-0906", block = "LTB-0906", rule = "contract-execution-decision-and-fill-contexts", kind = "reference")
  # AAA at 60 on three days; 1,000 cash and 1 AAA.
  path <- ledgr_test_fresh_path("opening_basis")
  snapshot <- ledgr::ledgr_snapshot_from_df(data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA", open = 60, high = 60, low = 60, close = 60, volume = 1000, stringsAsFactors = FALSE),
    db_path = path, snapshot_id = "opening_basis")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  run <- function(strategy, basis, run_id) {
    bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
      opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 1), cost_basis = c(AAA = basis))), run_id = run_id)
    withr::defer(close(bt), envir = parent.frame())
    bt
  }
  held <- run(function(ctx, params) ctx$hold(), 100, "opening-held")
  sold <- run(function(ctx, params) ctx$flat(), 50, "opening-sold")
  opened <- ledgr_test_open_duckdb(path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  con <- opened$con
  # Held: one opening CASHFLOW row, and the store reconstructs 1 AAA and 1,000 cash.
  ledger <- tibble::as_tibble(held, what = "ledger")
  opening <- ledger[ledger$event_type == "CASHFLOW" & ledger$instrument_id == "AAA", , drop = FALSE]
  testthat::expect_identical(list(nrow(opening), as.numeric(opening$qty), opening$source), list(1L, 1, "opening_position"))
  state <- ledgr::ledgr_state_reconstruct("opening-held", con)
  testthat::expect_equal(state$positions$qty[state$positions$instrument_id == "AAA"], 1)
  testthat::expect_equal(state$cash$cash[[nrow(state$cash)]], 1000)
  # Sold at once at 60 from a basis of 50: one closing fill realizing 10, cash
  # 1,060, and every reader agrees.
  fills <- ledgr::ledgr_results(sold, what = "fills")
  testthat::expect_identical(list(nrow(fills), fills$side, fills$action), list(1L, "SELL", "CLOSE"))
  testthat::expect_equal(fills$realized_pnl, 10)
  trades <- ledgr::ledgr_results(sold, what = "trades")
  testthat::expect_equal(c(nrow(trades), trades$realized_pnl), c(1, 10))
  equity <- ledgr::ledgr_results(sold, what = "equity")
  testthat::expect_equal(unlist(equity[nrow(equity), c("cash", "equity")], use.names = FALSE), c(1060, 1060))
  metrics <- ledgr::ledgr_compute_metrics(sold)
  compare <- ledgr::ledgr_run_compare(snapshot, run_ids = "opening-sold")
  for (m in list(metrics = metrics, compare = compare)) {
    testthat::expect_identical(m$n_trades, 1L)
    testthat::expect_equal(c(m$win_rate, m$avg_trade), c(1, 10))
  }
  stored <- DBI::dbGetQuery(con, "SELECT realized_pnl, unrealized_pnl FROM equity_curve WHERE run_id = 'opening-sold' ORDER BY ts_utc")
  n <- nrow(stored)
  testthat::expect_equal(c(stored$unrealized_pnl[[1L]], stored$realized_pnl[[n]], stored$unrealized_pnl[[n]]), c(10, 10, 0))
  rebuilt <- ledgr::ledgr_state_reconstruct("opening-sold", con)$equity_curve
  testthat::expect_equal(unlist(rebuilt[nrow(rebuilt), c("realized_pnl", "unrealized_pnl")], use.names = FALSE), c(10, 0))
})

# Heavy protocol, where the old block ran: a durable run to read the params a
# strategy receives.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a run without params hands the strategy an empty list", {
  ledgr_test_claim("LCL-0907", block = "LTB-0907", rule = "contract-execution-entry-points", kind = "reference")
  snapshot <- witness_shared()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # A strategy may not assign outside itself (preflight), so it writes into
  # an environment.
  seen <- new.env(parent = emptyenv())
  seen$params <- list()
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    seen$params[[length(seen$params) + 1L]] <- params
    ctx$flat()
  }, opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "empty-params-experiment")
  on.exit(close(bt), add = TRUE)
  testthat::expect_s3_class(bt, "ledgr_backtest")
  testthat::expect_true(length(seen$params) > 0L)
  testthat::expect_identical(unique(seen$params), list(list()))
})

# Review: two public runs on 40 and 80 sessions.
# ledgr-test-profile: review
testthat::test_that("each strict built-in feature reads its complete history once, so the work doubles exactly with the history", {
  ledgr_test_claim("LCL-0153", block = "LTB-0153", rule = "contract-context-strict-features", kind = "invariant")
  # Preparation work is counted apart from the sampled causality check, whose
  # recomputations run inside the same preparation.
  segment <- ledgr_history_feature_segment
  causality <- ledgr_history_feature_causality
  count <- c(work = 0L, calls = 0L, check_work = 0L, check_calls = 0L)
  checking <- FALSE
  testthat::local_mocked_bindings(
    ledgr_history_feature_segment = function(cert, inputs, fields, rows, ...) {
      at <- if (checking) c("check_work", "check_calls") else c("work", "calls")
      count[at] <<- count[at] + c(length(rows), 1L)
      segment(cert, inputs, fields, rows, ...)
    },
    ledgr_history_feature_causality = function(...) {
      checking <<- TRUE
      on.exit(checking <<- FALSE)
      causality(...)
    }, .package = "ledgr")
  observed <- lapply(c(40L, 80L), function(days) {
    count[] <<- 0L
    snapshot <- availability_runtime_fixture(days = days)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      features = list(ledgr::ledgr_ind_sma(20L), ledgr::ledgr_ind_returns(20L)), valuation_policy = ledgr::ledgr_valuation_stale(2L),
      opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero()), run_id = paste0("linear-strict-", days))
    on.exit(close(bt), add = TRUE, after = FALSE)
    testthat::expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$status, "DONE")
    count
  })
  # Two definitions, each one segment over the whole history: 2 x 40 and
  # 2 x 80 rows. A second pass doubles the calls and the work.
  testthat::expect_identical(unname(observed[[1L]][c("work", "calls")]), c(80L, 2L), info = "40 sessions: each history once")
  testthat::expect_identical(unname(observed[[2L]][c("work", "calls")]), c(160L, 2L), info = "80 sessions: each history once")
  testthat::expect_identical(observed[[2L]][["work"]] / observed[[1L]][["work"]], 2)
  # The check adds a fixed five segment calls per definition (its probe and
  # four sampled prefixes), with work bounded by five passes of the history.
  for (i in 1:2) {
    testthat::expect_identical(unname(observed[[i]][["check_calls"]]), 2L * 5L)
    testthat::expect_lte(unname(observed[[i]][["check_work"]]), 2L * 5L * c(40L, 80L)[[i]])
  }
})

# Review: one durable run and one sweep per invalid state.
# ledgr-test-profile: review
testthat::test_that("a run and a sweep candidate refuse the same invalid strategy state with the same class", {
  ledgr_test_claim("LCL-0513", block = "LTB-0523", rule = "contract-strategy-outputs", kind = "negative")
  snapshot <- witness_shared()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategies <- list(
    `non-finite` = function(ctx, params) list(targets = ctx$hold(), state_update = list(value = Inf)),
    `non-deterministic` = function(ctx, params) list(targets = ctx$hold(), state_update = list(value = function(x) x)))
  for (id in names(strategies)) {
    exp <- ledgr::ledgr_experiment(snapshot, strategies[[id]],
      portfolio_state = list(value = 0), opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
    run_error <- testthat::expect_error(ledgr::ledgr_run(exp, run_id = paste0("bad-state-", id)), class = "ledgr_invalid_strategy_state")
    sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(candidate = list(strategy = list())))
    testthat::expect_identical(c(sweep$status, sweep$error_class), c("FAILED", class(run_error)[[1L]]), info = id)
  }
})

# Daily bars from 2020-01-01 at 101, 102, ... for each instrument, without the
# rows in `drop` (a data frame of instrument_id and ts_utc).
gap_bars <- function(days, ids, drop) {
  axis <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (seq_len(days) - 1L)
  out <- expand.grid(ts_utc = axis, instrument_id = ids, KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  out <- out[order(out$instrument_id, out$ts_utc), , drop = FALSE]
  price <- 100 + match(out$ts_utc, axis)
  out <- transform(out, open = price, high = price + 1, low = price - 1, close = price, volume = 1000)
  out[!(paste(out$instrument_id, out$ts_utc) %in% paste(drop$instrument_id, drop$ts_utc)), , drop = FALSE]
}

# Review: two snapshots and a durable run.
# ledgr-test-profile: review
testthat::test_that("bar coverage is required from the executable start: an earlier gap runs, a later gap is refused", {
  ledgr_test_claim("LCL-0514", block = "LTB-0524", rule = "contract-execution-entry-points", kind = "negative")
  coverage_exp <- function(gap_day, name) {
    snapshot <- ledgr::ledgr_snapshot_from_df(gap_bars(5L, c("AAA", "BBB"),
      data.frame(instrument_id = "BBB", ts_utc = as.POSIXct(gap_day, tz = "UTC"))), db_path = ledgr_test_fresh_path(name, parent.frame()),
      snapshot_id = name)
    withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = parent.frame())
    ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), universe = c("AAA", "BBB"),
      opening = ledgr::ledgr_opening(cash = 1000, date = as.Date("2020-01-04")), cost_model = ledgr::ledgr_cost_zero())
  }
  before <- coverage_exp("2020-01-02", "gap_before_opening")
  bt <- ledgr::ledgr_run(before, run_id = "coverage-after-opening")
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(nrow(ledgr::ledgr_results(bt, "equity")), 2L)
  pulse <- ledgr::ledgr_pulse_snapshot(before, ts_utc = as.POSIXct("2020-01-04", tz = "UTC"))
  on.exit(close(pulse), add = TRUE)
  testthat::expect_identical(pulse$universe, c("AAA", "BBB"))
  testthat::expect_error(ledgr::ledgr_run(coverage_exp("2020-01-05", "gap_in_range"), run_id = "coverage-inside-execution"),
                         class = "LEDGR_SNAPSHOT_COVERAGE_ERROR")
})

# Review: a durable run and a sweep.
# ledgr-test-profile: review
testthat::test_that("the memory and durable sinks keep the same final-pulse no-execution row with the same sequence", {
  ledgr_test_claim("LCL-0515", block = "LTB-0525", rule = "contract-execution-event-staging", kind = "invariant")
  snapshot <- witness_shared()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # A target set on the final pulse, which has no later opening to fill at.
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$flat()
    if (identical(ctx$ts_utc, "2021-01-17T00:00:00Z")) target[["A"]] <- 1
    target
  }, opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(candidate = list(strategy = list())))
  bt <- ledgr::ledgr_run(exp, run_id = "final-pulse-sequence")
  on.exit(close(bt), add = TRUE)
  final <- function(x) x[x$reason_code == "final_pulse_no_execution", , drop = FALSE]
  durable <- final(ledgr::ledgr_results(bt, "diagnostics"))
  memory <- final(sweep$diagnostics[[1L]])
  testthat::expect_identical(c(nrow(durable), nrow(memory)), c(1L, 1L))
  shared <- setdiff(intersect(names(memory), names(durable)), "run_id")
  testthat::expect_true("diagnostic_seq" %in% shared)
  testthat::expect_identical(lapply(shared, function(n) memory[[n]]), lapply(shared, function(n) durable[[n]]))
})

# Review: a sweep, a walk-forward session record and a store reopened.
# ledgr-test-profile: review
testthat::test_that("a saved sweep, a walk-forward session and a store under identity rule four are refused at their boundaries", {
  ledgr_test_claim("LCL-0518", block = "LTB-0528", rule = "contract-persistence-current-format", kind = "negative")
  snapshot <- witness_shared()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  sweep <- ledgr::ledgr_sweep(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero()), ledgr::ledgr_grid_named(candidate = list()))
  attr(sweep, "identity_rule_version") <- 4L
  testthat::expect_error(ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "rule-four"), class = "ledgr_sweep_schema_incompatible")
  session <- list(status = "DONE", walk_forward_schema_version = ledgr_walk_forward_schema_version,
                  candidate_schema_version = ledgr_walk_forward_candidate_schema_version, identity_rule_version = 4L)
  testthat::expect_error(ledgr_walk_forward_parse_session_meta(as.character(canonical_json(session))),
                         class = "ledgr_walk_forward_invalid_session")
  # The store's fingerprint rewritten on a never-used copy.
  path <- ledgr_test_fixture_copy("witness_daily")
  bindings <- ledgr_store_format_bindings()
  bindings$ledgr_identity_rule_version <- 4L
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = ? WHERE key = 'format_fingerprint'",
                 params = list(as.character(ledgr_store_format_json(bindings))))
  DBI::dbDisconnect(con, shutdown = TRUE)
  error <- testthat::expect_error(ledgr::ledgr_snapshot_open(path), class = "ledgr_store_rebuild_required")
  testthat::expect_identical(error$cause, "fingerprint_mismatch")
  testthat::expect_identical(error$differing_constants, "ledgr_identity_rule_version")
})

# A private-runner store: schema, instrument AAA and three daily bars at 100,
# 101 and 102 from 2020-01-01, and its runner configuration (1,000 cash, zero
# cost, next-open timing).
runner_store <- function(name) {
  path <- ledgr_test_fresh_path(name, parent.frame())
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  ledgr_create_schema(con)
  DBI::dbAppendTable(con, "instruments", data.frame(instrument_id = "AAA"))
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
                     open = 100:102, high = 100:102, low = 100:102, close = 100:102, volume = 1, stringsAsFactors = FALSE)
  DBI::dbAppendTable(con, "bars", bars)
  DBI::dbDisconnect(con, shutdown = TRUE)
  cost <- ledgr::ledgr_cost_zero()
  timing <- ledgr::ledgr_timing_next_open()
  cfg <- list(db_path = path, engine = list(seed = 1L, tz = "UTC"), universe = list(instrument_ids = "AAA"),
    backtest = list(start_ts_utc = "2020-01-01T00:00:00Z", end_ts_utc = "2020-01-03T00:00:00Z", pulse = "EOD", initial_cash = 1000),
    timing_model = unclass(timing)[c("timing_schema_version", "type_id", "version", "args")],
    cost_model = list(cost_model_hash = ledgr_cost_model_hash(cost), cost_plan_json = ledgr_cost_plan_json(cost)),
    features = list(enabled = TRUE, defs = list(list(id = "return_1"))),
    strategy = list(id = "echo", params = list(targets = c(AAA = 1))))
  ledgr_test_snapshot_backed_config(cfg, bars)
}

# Reads a store with its own connection, closed before returning.
store_query <- function(path, sql, params = list()) {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  if (identical(sql, "<tables>")) return(DBI::dbListTables(con))
  DBI::dbGetQuery(con, sql, params = params)
}

# Review, as the old block: the private runner on its own store, read back through a second connection.
# ledgr-test-profile: review
testthat::test_that("the private runner completes a run, writing its run row and one equity row per pulse and no feature table", {
  ledgr_test_claim("LCL-0908", block = "LTB-0908", rule = "contract-persistence-run-lifecycle", kind = "reference")
  cfg <- runner_store("runner_minimal")
  out <- ledgr_run_config(cfg, history_substrate = ledgr_test_config_substrate(cfg))
  testthat::expect_true(nzchar(out$run_id))
  testthat::expect_identical(out$db_path, cfg$db_path)
  run <- store_query(cfg$db_path, "SELECT status, error_msg FROM runs WHERE run_id = ?", list(out$run_id))
  testthat::expect_identical(list(nrow(run), run$status, is.na(run$error_msg)), list(1L, "DONE", TRUE))
  testthat::expect_false("features" %in% store_query(cfg$db_path, "<tables>"))
  testthat::expect_equal(store_query(cfg$db_path, "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = ?", list(out$run_id))$n, 3)
})

# Review: a fold stopped after one pulse, then the run resumed.
# ledgr-test-profile: review
testthat::test_that("resuming a stopped run appends its ledger after the stored rows without a repeated event sequence", {
  ledgr_test_claim("LCL-0909", block = "LTB-0909", rule = "contract-persistence-run-lifecycle", kind = "reference")
  cfg <- runner_store("runner_resume")
  cfg$features$defs <- list(list(id = "sma_2"))
  cfg$strategy <- list(id = "ts_rule", params = list(cutover_ts_utc = "2020-01-02T00:00:00Z", targets_before = c(AAA = 1),
                                                    targets_after = c(AAA = 2)))
  cfg <- ledgr_test_modernize_config(cfg)
  ledgr_run_fold(cfg, run_id = "run-resume-1", control = list(max_pulses = 1L), history_substrate = ledgr_test_config_substrate(cfg))
  sql <- "SELECT event_seq FROM ledger_events WHERE run_id = 'run-resume-1' ORDER BY event_seq"
  testthat::expect_identical(nrow(store_query(cfg$db_path, sql)), 1L)
  ledgr_run_config(cfg, run_id = "run-resume-1", history_substrate = ledgr_test_config_substrate(cfg))
  testthat::expect_identical(as.integer(store_query(cfg$db_path, sql)$event_seq), c(1L, 2L))
  testthat::expect_true(store_query(cfg$db_path, "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = 'run-resume-1'")$n > 0)
})

# Review: a clean run, a run failing in finalisation and its resumption, the
# only witness of finalisation atomicity after the fold.
# ledgr-test-profile: review
testthat::test_that("a failure after the fold keeps the ledger, writes no equity, marks the run FAILED, and a rerun finishes it as a clean run", {
  ledgr_test_claim("LCL-0007", block = "LTB-0007", rule = "contract-persistence-run-lifecycle", kind = "negative")
  # AAA and BBB on eight days, a 10 bps notional fee, a 40 percent weight cap
  # and the state-counter strategy.
  make_config <- function(name) {
    path <- ledgr_test_fresh_path(name, envir = parent.frame())
    cost <- ledgr::ledgr_cost_notional_bps_fee(10)
    risk <- ledgr::ledgr_risk_max_weight(0.4)
    timing <- ledgr::ledgr_timing_next_open()
    cfg <- list(db_path = path, engine = list(seed = 1L, tz = "UTC"), universe = list(instrument_ids = c("AAA", "BBB")),
      backtest = list(start_ts_utc = "2020-01-01T00:00:00Z", end_ts_utc = "2020-01-08T00:00:00Z", pulse = "EOD", initial_cash = 10000),
      timing_model = unclass(timing)[c("timing_schema_version", "type_id", "version", "args")],
      cost_model = list(cost_model_hash = ledgr_cost_model_hash(cost), cost_plan_json = ledgr_cost_plan_json(cost)),
      risk_chain = list(risk_chain_hash = ledgr_risk_chain_hash(risk), risk_plan_json = ledgr_risk_plan_json(risk)),
      features = list(enabled = TRUE, defs = list(list(id = "sma_2"))), strategy = list(id = "hold_zero", params = list()))
    cfg <- ledgr_test_snapshot_backed_config(ledgr_test_use_state_counter(cfg),
      ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:7), "finalization-recovery-snapshot")
    ledgr_test_modernize_config(cfg)
  }
  run <- function(cfg) ledgr_run_config(cfg, run_id = "post-fold-finalization-recovery", history_substrate = ledgr_test_config_substrate(cfg))
  read <- function(path) {
    opened <- ledgr_run_store_open(path)
    on.exit(ledgr_run_store_close(opened), add = TRUE)
    bt <- new_ledgr_backtest("post-fold-finalization-recovery", path, config = list())
    fills <- ledgr_extract_fills_impl(bt, con = opened$con)
    close(bt)
    q <- function(sql) DBI::dbGetQuery(opened$con, sql, params = list("post-fold-finalization-recovery"))
    list(ledger = q("SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq"),
         equity = q("SELECT * FROM equity_curve WHERE run_id = ? ORDER BY ts_utc"), fills = fills,
         trades = ledgr_closed_trade_rows(fills), status = q("SELECT status, error_msg FROM runs WHERE run_id = ?"))
  }
  clean_cfg <- make_config("finalization_clean")
  resumed_cfg <- make_config("finalization_resumed")
  clean <- run(clean_cfg)
  clean_rows <- read(clean_cfg$db_path)

  # The equity transaction fails once, after the ledger is complete; the
  # FAILED telemetry write fails as well, and must not hide the evidence.
  seam <- new.env(parent = emptyenv())
  seam$fired <- seam$telemetry_fired <- FALSE
  transaction <- DBI::dbWithTransaction
  telemetry <- ledgr_finalize_fold_telemetry
  local({
    testthat::local_mocked_bindings(ledgr_finalize_fold_telemetry = function(..., status) {
      if (identical(status, "FAILED")) {
        seam$telemetry_fired <- TRUE
        stop("injected telemetry failure", call. = FALSE)
      }
      telemetry(..., status = status)
    }, .package = "ledgr")
    testthat::local_mocked_bindings(dbWithTransaction = function(conn, code, ...) {
      if (!seam$fired && grepl("DELETE FROM equity_curve", paste(deparse(substitute(code)), collapse = "\n"), fixed = TRUE)) {
        seam$fired <- TRUE
        seam$ledger <- DBI::dbGetQuery(conn, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq",
                                       params = list("post-fold-finalization-recovery"))
        stop("injected finalization failure", call. = FALSE)
      }
      transaction(conn, code, ...)
    }, .package = "DBI")
    testthat::expect_error(run(resumed_cfg), "injected finalization failure", fixed = TRUE)
  })
  testthat::expect_true(seam$fired && seam$telemetry_fired)
  failed <- read(resumed_cfg$db_path)
  testthat::expect_identical(as.list(failed$status), list(status = "FAILED", error_msg = "injected finalization failure"))
  testthat::expect_identical(failed$ledger, seam$ledger)
  testthat::expect_identical(nrow(failed$equity), 0L, info = "no equity row after a failed finalisation")
  testthat::expect_identical(failed[c("ledger", "fills", "trades")], clean_rows[c("ledger", "fills", "trades")])

  resumed <- run(resumed_cfg)
  rows <- read(resumed_cfg$db_path)
  testthat::expect_identical(resumed$run_id, clean$run_id)
  testthat::expect_identical(list(rows$status$status, is.na(rows$status$error_msg)), list("DONE", TRUE))
  testthat::expect_identical(rows[c("ledger", "equity", "fills", "trades")], clean_rows[c("ledger", "equity", "fills", "trades")],
                             info = "a resumed finalisation equals a clean run")
  testthat::expect_identical(as.integer(rows$ledger$event_seq), seq_len(nrow(rows$ledger)))
})

# Heavy protocol, where the old block ran: two runs, a sweep, a promotion and
# whole-store snapshots before and after each read.
# ledgr-test-profile: heavy_protocol
testthat::test_that("run info reports the recorded risk-chain hash, or NA for a config without one, and reads without side effects", {
  ledgr_test_claim("LCL-0910", block = "LTB-0910", rule = "contract-persistence-run-discovery", kind = "reference")
  path <- ledgr_test_fresh_path("risk_info")
  snapshot <- ledgr::ledgr_snapshot_from_df(data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA", open = 100:102, high = 101:103, low = 99:101, close = 100:102, volume = 1000, stringsAsFactors = FALSE),
    db_path = path, snapshot_id = "risk_info")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  risk <- ledgr::ledgr_risk_chain(ledgr::ledgr_risk_long_only(), ledgr::ledgr_risk_max_weight(0.50))
  make <- function(chain) {
    ledgr::ledgr_experiment(snapshot, strategy, risk_chain = chain, cost_model = ledgr::ledgr_cost_zero(),
                                                  opening = ledgr::ledgr_opening(cash = 1000))
  }
  direct <- ledgr::ledgr_run(make(risk), params = list(qty = 1), run_id = "risk-info-direct")
  none <- ledgr::ledgr_run(make(ledgr::ledgr_risk_none()), params = list(qty = 1), run_id = "risk-info-none")
  sweep <- ledgr::ledgr_sweep(make(risk), ledgr::ledgr_grid_named(low = list(strategy = list(qty = 1)), high = list(strategy = list(qty = 2))),
                              seed = 123L)
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep_review(sweep, rank_by = -final_equity)$ranked, 1L)
  promoted <- ledgr::ledgr_promote(make(ledgr::ledgr_risk_none()), candidate, run_id = "risk-info-promoted")
  on.exit({
    close(direct)
    close(none)
    close(promoted)
  }, add = TRUE, after = FALSE)
  ran <- calls$n
  # Every base table, every row: a read must leave all of it unchanged.
  contents <- function() {
    opened <- ledgr_run_store_open(path)
    on.exit(ledgr_run_store_close(opened), add = TRUE)
    tables <- DBI::dbGetQuery(opened$con, paste("SELECT table_name FROM information_schema.tables",
      "WHERE table_schema = 'main' AND table_type = 'BASE TABLE' ORDER BY table_name"))$table_name
    stats::setNames(lapply(tables, function(t) {
      DBI::dbGetQuery(opened$con, paste("SELECT * FROM", DBI::dbQuoteIdentifier(opened$con, t),
                                                                                  "ORDER BY ALL"))
    }), tables)
  }
  before <- contents()
  info <- lapply(c(direct = "risk-info-direct", none = "risk-info-none", promoted = "risk-info-promoted"),
                 function(id) ledgr::ledgr_run_info(snapshot, id))
  testthat::expect_identical(contents(), before, info = "run info must not write")
  testthat::expect_identical(lapply(info, `[[`, "risk_chain_hash"),
    list(direct = ledgr_risk_chain_hash(risk), none = ledgr_risk_chain_hash(ledgr::ledgr_risk_none()), promoted = ledgr_risk_chain_hash(risk)))
  testthat::expect_type(info$direct$risk_chain_hash, "character")
  testthat::expect_false("risk_plan_json" %in% names(info$direct))
  testthat::expect_identical(calls$n, ran, info = "run info must not call the strategy")
  testthat::expect_output(print(info$direct), ledgr_risk_chain_hash(risk), fixed = TRUE)
  # A stored configuration without a risk chain reports NA, still without
  # side effects.
  opened <- ledgr_run_store_open(path)
  config <- ledgr_json_read_config(DBI::dbGetQuery(opened$con, "SELECT config_json FROM runs WHERE run_id = 'risk-info-direct'")$config_json[[1]])
  config$risk_chain <- NULL
  DBI::dbExecute(opened$con, "UPDATE runs SET config_json = ? WHERE run_id = 'risk-info-direct'",
                 params = list(as.character(canonical_json(config))))
  ledgr_run_store_close(opened)
  before <- contents()
  testthat::expect_identical(ledgr::ledgr_run_info(snapshot, "risk-info-direct")$risk_chain_hash, NA_character_)
  testthat::expect_identical(contents(), before)
  testthat::expect_identical(calls$n, ran)
})
