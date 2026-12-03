# Target-risk transformation (contracts.md#contract-execution-target-risk).
# New shorts: contracts.md#contract-availability-targets. Handler ownership,
# per-pulse publication and atomicity: contracts.md#contract-execution-event-staging.
# Stage order: contracts.md#contract-execution-fold-core. Same-pulse funding:
# contracts.md#contract-availability-affordability.
# Reference: small recorded R1 outcomes and the costed run's decision column;
# where the pin has no record, literal quantities and counts on small direct
# folds, runs and sweeps.
# Invariant: the costed run's shared checkers live in fold-accounting.
# Negative: pin refusal classes/messages (fixtures/risk/), step order,
# handler ownership, and atomicity of a failed pulse, run or sweep candidate.
# Not tested here: risk objects, their identity and plan compilation
# (test-risk-model.R); risk identity in run configs (test-execution-identity.R);
# promotion of a candidate's risk identity (test-promotion-commit.R); worker
# identity (test-fold-sweeps-and-walk-forward.R).

risk_record_cases <- function() {
  ids <- c("CCC", "AAA", "BBB")
  make <- function(weight = 0.05, long_first = FALSE, long_last = FALSE) {
    steps <- list(ledgr_risk_max_weight(weight))
    if (long_first) steps <- c(list(ledgr_risk_long_only()), steps)
    if (long_last) steps <- c(steps, list(ledgr_risk_long_only()))
    ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(do.call(ledgr_risk_chain, steps), list()))
  }
  one <- function(q, equity = 1e6, close = c(37.13, 101.7, 9.83), steps = make(), held = c(0, 0, 0)) {
    function() {
      out <- ledgr:::ledgr_apply_risk_plan(q, steps, equity, close, ids)
      ledgr:::ledgr_availability_validate_post_risk(stats::setNames(out, ids), stats::setNames(q, ids))
      ledgr:::ledgr_availability_validate_short_exposure(stats::setNames(out, ids), stats::setNames(held, ids))
      out
    }
  }
  list(
    max_weight_binding = one(c(5000, 3000, 80000)),
    max_weight_nonbinding = one(c(50, 30, 800), steps = make(0.5)),
    max_weight_bits = one(c(12345.678, 9876.54321, 31415.9265), 1234567.891,
      c(17.31, 3.0007, 0.3333), make(0.0731)),
    max_weight_negative_reducing_short = one(c(-100, 3000, 0), held = c(-500, 0, 0)),
    max_weight_equity_zero = one(c(5000, 0, 3), 0),
    long_only_clips = one(c(-5, 10, -1), steps = ledgr:::ledgr_risk_compile_steps(
      ledgr:::ledgr_risk_plan_compile(ledgr_risk_long_only(), list()))),
    order_long_only_first_bad_price = one(c(-50, 3000, 80000), close = c(0, 101.7, 9.83), steps = make(long_first = TRUE)),
    order_max_weight_first_bad_price = one(c(-50, 3000, 80000), close = c(0, 101.7, 9.83), steps = make(long_last = TRUE)),
    max_weight_equity_negative = one(c(5000, 0, 3), -10),
    max_weight_equity_na = one(c(5000, 0, 3), NA_real_),
    max_weight_price_zero_on_target = one(c(5000, 10, 3), close = c(37.13, 0, 9.83)),
    max_weight_price_na_on_zero_target = one(c(5000, 0, 3), close = c(37.13, NA, 9.83)),
    short_refused_after_risk = one(c(-10, 30, 800), steps = make(0.5)))
}

testthat::test_that("risk caps and ordered steps preserve the pin's exact quantities", {
  ledgr_test_claim("LCL-0850", block = "LTB-0850", rule = "contract-execution-target-risk",
    kind = "reference", faults = c("risk_cap_order", "risk_steps_reversed", "risk_not_applied"))
  frozen <- ledgr_test_frozen("risk", "risk-cases.csv")
  cases <- risk_record_cases()
  for (i in which(is.na(frozen$class))) {
    actual <- tryCatch(cases[[frozen$case[[i]]]](), error = identity)
    testthat::expect_identical(actual, eval(str2lang(frozen$value[[i]])), info = frozen$case[[i]])
  }
})

testthat::test_that("invalid risk marks, equity and new shorts retain the pin's refusal", {
  ledgr_test_claim("LCL-0851", block = "LTB-0851", rule = "contract-execution-target-risk",
    kind = "negative", faults = c("risk_price_refusal_skipped", "risk_short_check_skipped"))
  frozen <- ledgr_test_frozen("risk", "risk-cases.csv")
  cases <- risk_record_cases()
  for (i in which(!is.na(frozen$class))) {
    refused <- tryCatch(cases[[frozen$case[[i]]]](), error = identity)
    testthat::expect_s3_class(refused, frozen$class[[i]])
    testthat::expect_identical(conditionMessage(refused), frozen$message[[i]], info = frozen$case[[i]])
  }
})

# Reuses accounting's cached durable reference. The full decision column
# tests the fold boundary, including when this file runs alone.
testthat::test_that("the fold records the pin's targets before and after the binding risk cap", {
  ledgr_test_claim("LCL-0852", block = "LTB-0852", rule = "contract-execution-target-risk", kind = "reference")
  run <- ledgr_test_reference("costed_run")
  frozen <- ledgr_test_frozen("risk", "risk-decisions.csv")
  got <- run$diagnostics[run$diagnostics$stage == "decision", ]
  testthat::expect_identical(ledgr_test_canonical(got, names(frozen)), frozen)
})

testthat::test_that("an events-capable handler with opaque closures refuses capture beyond its entry-relative room", {
  ledgr_test_claim("LCL-0853", block = "LTB-0853", rule = "contract-execution-event-staging",
    kind = "negative", faults = c("handler_state_via_init", "retains_via_append_closure"))
  # The recorded lifetime workload enters with one opening event. The wrapped
  # plan workload has three pulses, one instrument, and four incoming rows.
  # This is its capacity boundary without another durable run. Negative
  # module witness: no reference run or lookahead cutoff is involved.
  entry <- ledgr_test_frozen("risk", "retaining-entry.csv")
  frozen <- ledgr_test_frozen("risk", "retaining-refusal.csv")
  prefix <- data.frame(event_seq = as.integer(entry$events), ts_utc = as.POSIXct(entry$ts_utc, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
  before <- serialize(prefix, NULL)
  handler <- list(events = function() prefix, init_buffers = function(...) NULL, append_event_rows = function(...) NULL)
  execution <- list(run_id = "opaque", pulses_posix = prefix$ts_utc + 86400 * 0:2, event_seq_start = 2L,
    availability_provider = list(identity = function() list(declared_families = "lifetime")))
  # At the room, the pin captured the three rows and reached the strategy
  # (s4_wrap_plan_p1_eq: not the capacity refusal); the room counts the entry
  # population, so the same three rows are accepted here.
  at_room <- ledgr_test_frozen("risk", "retaining-at-room.csv")
  testthat::expect_false(identical(at_room$error_class, frozen$error_class))
  fresh <- ledgr:::ledgr_facts_run_state(execution, handler, "AAA", FALSE, length(execution$pulses_posix))
  testthat::expect_no_error(ledgr:::ledgr_facts_capacity(fresh, 0L, 3L))
  state <- ledgr:::ledgr_facts_run_state(execution, handler, "AAA", FALSE, length(execution$pulses_posix))
  refused <- tryCatch(ledgr:::ledgr_facts_capacity(state, 0L, 4L), error = identity)
  testthat::expect_s3_class(refused, frozen$error_class)
  testthat::expect_identical(conditionMessage(refused), frozen$error_msg)
  testthat::expect_identical(serialize(handler$events(), NULL), before)
})

# --- Blocks with their own oracle ----------------------------------------------
# Where the pin has no record of the case, these blocks keep the independent
# oracle of the block they replace (literals, hand arithmetic or contract
# text) on the smallest input that carries the rule.

# A direct fold execution of two instruments on three bar-native pulses
# (2024-01-01 to 01-03) at the given closes (open = high = low = close), zero
# cost unless `cost_resolver` is given, no features, seed 123.
risk_fold_execution <- function(strategy, run_id, risk_plan = NULL, ids = c("AAA", "BBB"), cash = 1000,
                                positions = c(AAA = 0, BBB = 0), price = rbind(AAA = c(10, 11, 12), BBB = c(20, 21, 22)),
                                cost_resolver = ledgr_test_cost_resolver(0, 0)) {
  pulses <- as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:2
  bars <- do.call(rbind, lapply(ids, function(id) {
    data.frame(instrument_id = id, ts_utc = pulses, open = price[id, ],
    high = price[id, ], low = price[id, ], close = price[id, ], volume = 1000, gap_type = "", is_synthetic = FALSE)
  }))
  data <- ledgr:::ledgr_facts_inspection_data(list(families = list()))
  data$sessions <- ledgr:::ledgr_bar_native_sessions(pulses)
  config <- list(data = list(snapshot_id = "risk-fold"), universe = list(instrument_ids = ids),
    history_policy = ledgr_history_policy(),
    availability = list(active = TRUE, declared_families = character(), universe_rule = NULL,
      valuation_policy = unclass(ledgr_valuation_stale(.Machine$integer.max, "freeze")),
      provider_version = ledgr:::ledgr_availability_provider_version(),
      execution_timing_version = ledgr:::ledgr_availability_execution_timing_rule_version))
  substrate <- ledgr:::ledgr_history_substrate(bars = ledgr_test_hydrated_bars(bars, ids, pulses), instrument_ids = ids,
    axis = pulses, availability_data = data, availability_config = config, snapshot_hash = "risk-fold-snapshot",
    source_start_utc = pulses[[1L]], clock_kind = "bar_native")
  substrate <- ledgr:::ledgr_history_substrate_bind_features(substrate,
    ledgr:::ledgr_projection_from_feature_matrix(feature_matrix = list(), universe = ids, pulses_posix = pulses))
  ledgr:::ledgr_execution_spec(run_id = run_id, instrument_ids = ids, strategy_fn = strategy, strategy_params = list(),
    strategy_call_signature = ledgr:::ledgr_strategy_signature(strategy), pulses_posix = pulses,
    pulses_iso = vapply(pulses, ledgr:::ledgr_normalize_ts_utc, character(1)), max_pulses = Inf,
    state = list(cash = cash, positions = positions[ids]), strategy_state = list(values = list(), axis = ids),
    strategy_state_declaration = ledgr:::ledgr_strategy_state_normalize(), history_substrate = substrate,
    feature_defs = list(), active_alias_map = NULL, risk_plan = risk_plan, cost_resolver = cost_resolver,
    event_seq_start = 1L, telemetry = ledgr:::ledgr_sweep_telemetry_env(), seed = 123L, compiled_accounting_model = NULL,
    availability_provider = ledgr:::ledgr_availability_provider_from_substrate(substrate, config, "risk-fold-snapshot"),
    execution_opportunities_posix = pulses[-1L])
}
# Sets the given targets on the first pulse and holds after it.
risk_first_pulse <- function(targets, ts = "2024-01-01T00:00:00Z") {
  force(targets)
  function(ctx, params) {
    if (!identical(ctx$ts_utc, ts)) return(ctx$hold())
    out <- ctx$flat()
    out[names(targets)] <- targets
    out
  }
}
# A memory output handler whose fill writes count rows and block writes.
risk_counting_handler <- function(run_id, counts) {
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory(run_id))
  write <- handler$write_fill_events
  flush <- handler$flush_pulse_events
  handler$write_fill_events <- function(fill, i, ...) {
    counts$rows <- counts$rows + length(i)
    counts$blocks <- counts$blocks + 1L
    write(fill, i, ...)
  }
  handler$flush_pulse_events <- function() {
    counts$flushes <- counts$flushes + 1L
    flush()
  }
  handler
}

# The two-fill fold: AAA and BBB bought on the first of three pulses, with the
# P4 fill-record and P5 commit counts observed, each cost resolve recorded
# with the P4 fill records completed when it is called, and the handler's
# rows, block writes and flushes counted. Run once per process and execution
# context; its two blocks read the recorded values.
risk_two_fill_state <- new.env(parent = emptyenv())
risk_two_fill_fold <- function() {
  key <- list(Sys.getenv("LEDGR_INTERNAL_DEBUG"), lapply(as.list(asNamespace("ledgr")), function(x) if (is.function(x)) body(x)))
  if (identical(risk_two_fill_state$key, key)) return(risk_two_fill_state$out)
  rec <- ledgr_test_fold_probe(wrap = list(p4_apply = list(observe = "nf"), p5_commit = list(observe = "n_committed")))
  resolves <- list()
  resolve <- ledgr:::ledgr_cost_model_resolve
  testthat::local_mocked_bindings(ledgr_cost_model_resolve = function(...) {
    exits <- ledgr_test_probe_events(rec, "p4_apply", "exit")
    resolves[[length(resolves) + 1L]] <<- list(p4_done = length(exits), nf = if (length(exits)) exits[[length(exits)]]$observed$nf else 0L)
    resolve(...)
  }, .package = "ledgr")
  counts <- list2env(list(rows = 0L, blocks = 0L, flushes = 0L))
  handler <- risk_counting_handler("risk-two-fill", counts)
  ledgr:::ledgr_execute_fold(risk_fold_execution(risk_first_pulse(c(AAA = 1, BBB = 1)), "risk-two-fill"), handler)
  observed <- function(site, field) vapply(ledgr_test_probe_events(rec, site, "exit"), function(ev) ev$observed[[field]], integer(1))
  events <- handler$events()
  out <- list(entries = c(p4_apply = length(observed("p4_apply", "nf")), p5_commit = length(observed("p5_commit", "n_committed"))),
    resolves = resolves, nf = observed("p4_apply", "nf"), committed = observed("p5_commit", "n_committed"),
    counts = c(rows = counts$rows, blocks = counts$blocks, flushes = counts$flushes),
    instrument_id = as.character(events$instrument_id), event_seq = as.integer(events$event_seq))
  risk_two_fill_state$key <- key
  risk_two_fill_state$out <- out
  out
}

# Assumes the default publication bound: at a bound below two rows the two
# same-pulse fills are two physical blocks.
testthat::test_that("a pulse's fills are cost-resolved in one batch before any fill record and publish as one ordered block", {
  ledgr_test_claim("LCL-1305", block = "LTB-1305", rule = "contract-execution-event-staging", kind = "reference")
  fold <- risk_two_fill_fold()
  testthat::expect_identical(fold$entries[["p4_apply"]], 3L)
  testthat::expect_identical(fold$resolves, list(list(p4_done = 0L, nf = 0L)),
                             info = "one resolve, on the first pulse, before its fill records")
  testthat::expect_identical(fold$nf, c(2L, 2L, 2L))
  testthat::expect_identical(fold$counts[c("rows", "blocks")], c(rows = 2L, blocks = 1L), info = "two rows in one block")
  testthat::expect_identical(fold$instrument_id, c("AAA", "BBB"))
  testthat::expect_identical(fold$event_seq, 1:2)
})

# Assumes the default publication bound (one block and one flush for the run).
testthat::test_that("the fold commits each pulse's fills, writes two same-pulse fills as one block and publishes its final pulse's fills", {
  ledgr_test_claim("LCL-0136", block = "LTB-0136", rule = "contract-execution-event-staging", kind = "reference")
  fold <- risk_two_fill_fold()
  testthat::expect_identical(fold$entries[["p5_commit"]], 3L)
  testthat::expect_identical(fold$committed, c(2L, 2L, 2L), info = "every P5 commits the fills so far")
  testthat::expect_identical(fold$counts, c(rows = 2L, blocks = 1L, flushes = 1L))
  testthat::expect_identical(fold$instrument_id, c("AAA", "BBB"))
  # Fills of the final processed pulse of a two-pulse run are published.
  final <- risk_fold_execution(risk_first_pulse(c(AAA = 1, BBB = 1), "2024-01-02T00:00:00Z"), "pulse-final-flush")
  final$max_pulses <- 2L
  final_handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("pulse-final-flush"))
  ledgr:::ledgr_execute_fold(final, final_handler)
  testthat::expect_identical(final_handler$events()$instrument_id, c("AAA", "BBB"))
})

# Two direct folds with stage probes.
# ledgr-test-profile: review
testthat::test_that("every pulse enters P1 to P5 and E in order, and the plan batch keeps its fill and rejection field sets", {
  ledgr_test_claim("LCL-0279", block = "LTB-0281", rule = "contract-execution-fold-core", kind = "reference")
  stages <- c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit", "e_advance")
  rec <- ledgr_test_fold_probe(wrap = stats::setNames(rep(list(list()), length(stages)), stages))
  ledgr:::ledgr_execute_fold(risk_fold_execution(function(ctx, params) ctx$hold(), "phase-packet-contract"),
    ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("phase-packet-contract")))
  ledgr_test_probe_check(rec, fired = stages, counts = stats::setNames(rep(3L, length(stages)), stages))
  testthat::expect_identical(vapply(ledgr_test_probe_events(rec, phase = "enter"), function(ev) ev$site, character(1)),
                             rep(stages, 3L))
  # An all-hold fold plans nothing; a companion fold buys AAA on the first
  # pulse and its planner's returned batch is captured.
  seen <- new.env()
  plan_pulse <- ledgr:::ledgr_plan_pulse
  testthat::local_mocked_bindings(ledgr_plan_pulse = function(...) {
    out <- plan_pulse(...)
    if (is.null(seen$batch)) seen$batch <- out
    out
  }, .package = "ledgr")
  ledgr:::ledgr_execute_fold(risk_fold_execution(risk_first_pulse(c(AAA = 1)), "phase-packet-contract-buy"),
    ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("phase-packet-contract-buy")))
  batch <- seen$batch
  testthat::expect_identical(names(batch), c("expected_final_cash", "economic_event_kinds", "fill", "rejection"))
  testthat::expect_identical(names(batch$fill), c("k", "pos", "side", "qty", "price", "fee", "cash_delta",
    "position_delta", "exec_ts", "position_before", "planned_position_after", "info_offset", "info_count", "info_code"))
  testthat::expect_identical(names(batch$rejection), c("k", "pos", "emit", "primary", "reason_offset",
    "reason_count", "reason_code", "resolved_price", "exec_ts", "position"))
})

# Durable runs and sweeps on two snapshots, with injected faults. The probe
# lowers the publication bound to one row from its default statement, so this
# block assumes the default bound.
# ledgr-test-profile: review
testthat::test_that("a handler or fill fault publishes no partial durable rows and no successful candidate in either data mode", {
  ledgr_test_claim("LCL-0278", block = "LTB-0280", rule = "contract-execution-event-staging", kind = "negative")
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:2
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), pulses)
  sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date(pulses), status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = pulses - 86400), venue_id = "XNYS")
  snapshots <- list(
    dense = ledgr_snapshot_from_df(bars, db_path = ledgr_test_fresh_path("handler-dense")),
    availability = ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
      facts = ledgr_facts(sessions), price_basis = "split_adjusted", db_path = ledgr_test_fresh_path("handler-availability")))
  on.exit(lapply(snapshots, ledgr_snapshot_close), add = TRUE)
  experiment <- function(snapshot, strategy) {
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  }
  ledger_rows <- function(mode, run_id) {
    as.integer(DBI::dbGetQuery(get_connection(snapshots[[mode]]), "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ?",
                               params = list(run_id))$n[[1L]])
  }

  # A fault at the second fill row of a pulse (a lot-fill call) leaves P4's
  # publication buffers as they were at P4 entry, fails the run with no
  # ledger row, and does not change the next sweep candidate's results. Its
  # probe and mock live in this function's frame only.
  fill_fault <- function() {
    qty <- experiment(snapshots$dense, function(ctx, params) {
      t <- ctx$flat()
      t[] <- params$qty
      t
    })
    lot_fill <- ledgr:::ledgr_lot_fill
    calls <- 0L
    publication_buffers <- function(frame) {
      handler <- get("output_handler", envir = frame)
      h <- environment(handler$flush_pulse_events)
      s <- environment(Filter(is.function, h$sink)[[1L]])
      snapshot <- function(e) if (is.environment(e)) mget(sort(ls(e, all.names = TRUE)), e)
      # A deep copy: the buffers are written by reference.
      unserialize(serialize(list(count = h$state$event_count, cols = snapshot(h$state$event_cols),
        pending = h$pending_fills, legs = s$pending_legs, inline = snapshot(s$inline_fills),
        ledger = if (!is.null(s$con)) DBI::dbGetQuery(s$con, "SELECT COUNT(*) AS n FROM ledger_events")$n), NULL))
    }
    rec <- ledgr_test_fold_probe(wrap = list(p4_apply = list(callbacks = list(buffers = publication_buffers))))
    buffers_unchanged <- function(entry) {
      events <- Filter(function(ev) ev$entry == entry, ledgr_test_probe_events(rec, "p4_apply"))
      failed <- Filter(function(ev) identical(ev$phase, "error"), events)
      testthat::expect_length(failed, 1L)
      testthat::expect_true("ledgr_test_fill_failure" %in% failed[[1L]]$error$class)
      entered <- Filter(function(ev) identical(ev$phase, "enter") && ev$invocation == failed[[1L]]$invocation, events)
      testthat::expect_identical(failed[[1L]]$callbacks$buffers, entered[[1L]]$callbacks$buffers,
                                 info = "a failed pulse leaves the publication buffers unchanged")
    }
    testthat::with_mocked_bindings({
      testthat::expect_error(ledgr_run(qty, params = list(qty = 1), run_id = "pulse-atomic-failure", seed = 1L),
                             class = "ledgr_test_fill_failure")
      ledgr_test_probe_check(rec, fired = "p4_apply")
      buffers_unchanged(1L)
      testthat::expect_identical(DBI::dbGetQuery(get_connection(snapshots$dense),
        "SELECT status FROM runs WHERE run_id = 'pulse-atomic-failure'")$status, "FAILED")
      testthat::expect_identical(ledger_rows("dense", "pulse-atomic-failure"), 0L)
      calls <- 0L
      sweep_entry <- rec$entries + 1L
      mixed <- ledgr_sweep(qty, ledgr_grid_named(failed = list(strategy = list(qty = 1)),
                                                 completed = list(strategy = list(qty = 2))), seed = 1L)
      buffers_unchanged(sweep_entry)
      reference <- ledgr_sweep(qty, ledgr_grid_named(completed = list(strategy = list(qty = 2))), seed = 1L)
      testthat::expect_identical(mixed$status, c("FAILED", "DONE"))
      testthat::expect_identical(mixed$error_class[[1L]], "ledgr_test_fill_failure")
      for (name in c("status", "completion_json", "final_equity", "total_return", "annualized_return", "volatility",
                     "sharpe_ratio", "max_drawdown", "n_trades", "win_rate", "avg_trade", "time_in_market", "params",
                     "feature_params", "warnings", "feature_fingerprints", "risk_chain_hash")) {
        testthat::expect_identical(mixed[[name]][[2L]], reference[[name]][[1L]],
                                   info = paste("a failed candidate leaks into the next:", name))
      }
    }, ledgr_lot_fill = function(book, pos, ...) {
      before <- calls
      calls <<- calls + length(pos)
      if (before < 2L && calls >= 2L) rlang::abort("injected second-fill failure", class = "ledgr_test_fill_failure")
      lot_fill(book, pos, ...)
    }, .package = "ledgr")
  }
  fill_fault()

  # Handler faults with the publication bound lowered to one row, so each fill
  # row is its own terminal batch: a fault at the first call hits the first
  # batch, a fault at the second call follows a successful first batch.
  bound <- ledgr_test_fold_probe(replace = list(list(id = "bound", where = "loop_publish",
    old = quote(bound <- 65536L), new = quote(bound <- 1L))))
  fired <- list()
  faulty <- function(method, fail_at) {
    factory <- ledgr:::ledgr_output_handler
    function(...) {
      handler <- factory(...)
      original <- handler[[method]]
      n <- 0L
      handler[[method]] <- function(...) {
        n <<- n + 1L
        if (n == fail_at) {
          fired[[length(fired) + 1L]] <<- list(method = method, call = n)
          rlang::abort(paste("injected", method, "failure"), class = "ledgr_test_handler_failure")
        }
        original(...)
      }
      handler
    }
  }
  expect_fired <- function(method, fail_at) {
    testthat::expect_identical(fired, list(list(method = method, call = as.integer(fail_at))))
    fired <<- list()
  }
  # Targets of 1 on every pulse fill once; rising targets (1, then 2) fill on
  # the first two pulses, so the second write follows the first.
  flat_one <- function(ctx, params) {
    t <- ctx$flat()
    t[] <- 1
    t
  }
  rising <- function(ctx, params) {
    t <- ctx$flat()
    t[] <- min(as.numeric(substr(ctx$ts_utc, 9L, 10L)), 2)
    t
  }
  for (case in list(list(strategy = flat_one, fail_at = 1L), list(strategy = rising, fail_at = 2L))) {
    for (mode in names(snapshots)) {
      exp <- experiment(snapshots[[mode]], case$strategy)
      run_id <- sprintf("handler-fault-%d-%s", case$fail_at, mode)
      testthat::expect_error(testthat::with_mocked_bindings(ledgr_run(exp, run_id = run_id, seed = 1L),
        ledgr_output_handler = faulty("write_fill_events", case$fail_at), .package = "ledgr"),
        class = "ledgr_test_handler_failure", info = mode)
      expect_fired("write_fill_events", case$fail_at)
      testthat::expect_identical(ledger_rows(mode, run_id), 0L, info = paste("no durable prefix:", mode, case$fail_at))
      if (identical(mode, "availability") && case$fail_at == 1L) {
        testthat::expect_true(DBI::dbGetQuery(get_connection(snapshots[[mode]]),
          "SELECT COUNT(*) AS n FROM run_diagnostics WHERE run_id = ? AND outcome = 'error'", params = list(run_id))$n[[1L]] > 0)
      }
      for (method in c("write_fill_events", "record_accounting_fact")) {
        sweep <- testthat::with_mocked_bindings(
          ledgr_sweep(exp, ledgr_grid_named(failed = list(strategy = list())), seed = 1L),
          ledgr_output_handler = faulty(method, case$fail_at), .package = "ledgr")
        expect_fired(method, case$fail_at)
        info <- paste("a failed memory candidate:", method, mode, case$fail_at)
        testthat::expect_identical(sweep$status, "FAILED", info = info)
        testthat::expect_identical(sweep$error_class[[1L]], "ledgr_test_handler_failure", info = info)
        testthat::expect_true(is.na(sweep$final_equity[[1L]]), info = info)
      }
    }
  }
  ledgr_test_probe_check(bound, fired = "bound")
})

testthat::test_that("with zero cash, a same-pulse sale funds a buy earlier on the decision axis", {
  ledgr_test_claim("LCL-1306", block = "LTB-1306", rule = "contract-availability-affordability", kind = "reference")
  # BBB precedes AAA on the axis. The opening holds 2 AAA; the second pulse's
  # decision buys 1 BBB and sells 2 AAA, filled at the third pulse's open
  # (22 and 12).
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-02T00:00:00Z")) return(c(BBB = 1, AAA = 0))
    ctx$hold()
  }
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("risk-fold-rebalance"))
  ledgr:::ledgr_execute_fold(risk_fold_execution(strategy, "risk-fold-rebalance", ids = c("BBB", "AAA"), cash = 0,
                                                 positions = c(BBB = 0, AAA = 2)), handler)
  events <- handler$events()
  testthat::expect_identical(as.character(events$instrument_id), c("BBB", "AAA"))
  testthat::expect_identical(as.character(events$side), c("BUY", "SELL"))
  testthat::expect_equal(sum(events$cash_delta), 2)
  final <- c(BBB = 0, AAA = 2) + tapply(events$position_delta, events$instrument_id, sum)[c("BBB", "AAA")]
  testthat::expect_equal(as.numeric(final), c(1, 0))
})

testthat::test_that("a binding max-weight cap keeps a short target's sign", {
  ledgr_test_claim("LCL-1307", block = "LTB-1307", rule = "contract-execution-target-risk", kind = "reference")
  # Ten percent of 1000 at a price of 10 is 10 units of exposure.
  steps <- ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(ledgr_risk_max_weight(0.1), params = list()))
  testthat::expect_equal(ledgr:::ledgr_apply_risk_plan(c(AAA = -50), steps, 1000, c(AAA = 10), "AAA"), c(AAA = -10))
})

testthat::test_that("a missing target and a non-finite post-risk quantity refuse with distinct classes", {
  ledgr_test_claim("LCL-1310", block = "LTB-1310", rule = "contract-execution-target-risk", kind = "negative")
  ledgr_test_expect_refusal("risk", "missing_target", ledgr:::ledgr_validate_strategy_targets(c(AAA = 1), c("AAA", "BBB")))
  # The post-risk check runs in the fold in debug only; this is the validator's own property.
  ledgr_test_expect_refusal("risk", "post_risk_nan", ledgr:::ledgr_validate_post_risk_quantities(c(AAA = 1, BBB = NaN), 2L))
  error <- testthat::capture_error(ledgr:::ledgr_validate_post_risk_quantities(c(AAA = 1, BBB = NaN), 2L))
  testthat::expect_s3_class(error$parent, "ledgr_invalid_strategy_result")
})

# A durable run on two bars of AAA.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a public run applies the long-only step to a negative target", {
  ledgr_test_claim("LCL-1308", block = "LTB-1308", rule = "contract-execution-target-risk", kind = "reference")
  snapshot <- ledgr_snapshot_from_df(ledgr_test_make_bars("AAA", as.Date("2024-01-01") + 0:1),
                                     db_path = ledgr_test_fresh_path("risk-long-only"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot,
    strategy = risk_first_pulse(c(AAA = -10)), risk_chain = ledgr_risk_long_only(), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "risk-long-only-run")
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(nrow(ledgr_results(bt, "ledger")), 0L, info = "long-only turns the short target into flat")
})

# Three setup refusals on a fresh copy of the three_daily fixture; no fold.
testthat::test_that("a risk parameter whose value is an unresolved ledgr_param() refuses at setup, before any fold", {
  ledgr_test_claim("LCL-1313", block = "LTB-1313", rule = "contract-execution-target-risk", kind = "negative")
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("three_daily"), "s2_sizing_combo")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  folds <- 0L
  execute_fold <- ledgr:::ledgr_execute_fold
  testthat::local_mocked_bindings(ledgr_execute_fold = function(...) {
    folds <<- folds + 1L
    execute_fold(...)
  }, .package = "ledgr")
  capped <- function(risk_chain) {
    ledgr_experiment(opening = ledgr_opening(cash = 1000), snapshot = snapshot, strategy = risk_first_pulse(c(A = 1)),
                     risk_chain = risk_chain, cost_model = ledgr_cost_zero())
  }
  exp <- capped(ledgr_risk_max_weight(ledgr_param("cap")))
  # Refused on a run, as a sweep candidate's setup failure, and before a later
  # step's invalid weight (contracts.md). The pin compiled such a value and
  # failed later, so the literal is the one this rule was written with.
  unresolved <- "Risk parameter `cap` is itself an unresolved `ledgr_param()` reference"
  testthat::expect_error(ledgr_run(exp, params = list(cap = ledgr_param("other")), run_id = "unresolved-risk-run"),
                         unresolved, fixed = TRUE, class = "ledgr_invalid_risk_plan")
  sweep <- ledgr_sweep(exp, ledgr_grid_named(unresolved = list(strategy = list(cap = ledgr_param("other")))), stop_on_error = FALSE)
  testthat::expect_identical(as.character(sweep$status), "FAILED")
  testthat::expect_identical(sweep$error_class[[1L]], "ledgr_invalid_risk_plan")
  testthat::expect_match(sweep$error_msg[[1L]], unresolved, fixed = TRUE)
  chained <- capped(ledgr_risk_chain(ledgr_risk_max_weight(ledgr_param("cap")), ledgr_risk_max_weight(ledgr_param("floor"))))
  testthat::expect_error(ledgr_run(chained, params = list(cap = ledgr_param("other"), floor = 2), run_id = "unresolved-risk-first"),
                         unresolved, fixed = TRUE, class = "ledgr_invalid_risk_plan")
  testthat::expect_identical(folds, 0L, info = "an unresolved reference refuses before any fold")
})

# A three-candidate sweep and a stopping sweep on one snapshot.
# ledgr-test-profile: review
testthat::test_that("risk parameters resolve per sweep candidate, and a bad value fails its candidate or stops the sweep", {
  ledgr_test_claim("LCL-1309", block = "LTB-1309", rule = "contract-execution-target-risk", kind = "negative")
  snapshot <- ledgr_snapshot_from_df(ledgr_test_make_bars("AAA", as.Date("2024-01-01") + 0:3),
                                     db_path = ledgr_test_fresh_path("risk-param"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  risk <- ledgr_risk_max_weight(ledgr_param("cap"))
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = risk_first_pulse(c(AAA = 1000)),
                          risk_chain = risk, cost_model = ledgr_cost_zero())

  # Caps 0.1 and 0.2 both complete and the higher cap buys more of a rising
  # AAA; a cap of 2 fails its own candidate; every row keeps the
  # parameterized plan's identity.
  out <- ledgr_sweep(exp, ledgr_grid_named(low = list(strategy = list(cap = 0.1)), high = list(strategy = list(cap = 0.2)),
                                           bad = list(strategy = list(cap = 2))), seed = 123L, stop_on_error = FALSE)
  testthat::expect_identical(as.character(out$candidate_id), c("low", "high", "bad"))
  testthat::expect_identical(as.character(out$status), c("DONE", "DONE", "FAILED"))
  testthat::expect_gt(out$final_equity[[2]], out$final_equity[[1]])
  testthat::expect_identical(out$error_class[[3]], "ledgr_invalid_risk_model")
  testthat::expect_match(out$error_msg[[3]], "`max_weight`", fixed = TRUE)
  testthat::expect_false("failure_type" %in% names(out))
  testthat::expect_identical(out$risk_chain_hash, rep(ledgr:::ledgr_risk_chain_hash(risk), 3L))
  testthat::expect_true(all(vapply(out$provenance, function(p) {
    identical(p$risk_chain_hash, ledgr:::ledgr_risk_chain_hash(risk)) && identical(p$risk_plan_json, ledgr:::ledgr_risk_plan_json(risk))
  }, logical(1))))
  ledgr_test_expect_refusal("risk", "cap_above_one",
    ledgr_sweep(exp, ledgr_grid_named(bad = list(strategy = list(cap = 2))), seed = 123L, stop_on_error = TRUE))
})
