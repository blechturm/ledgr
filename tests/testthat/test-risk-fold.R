ledgr_risk_fold_test_execution <- function(strategy,
                                           cost_resolver,
                                           risk_plan = NULL,
                                           run_id = "risk-fold-test",
                                           instrument_ids = c("AAA", "BBB"),
                                           cash = 1000,
                                           positions = stats::setNames(c(0, 0), c("AAA", "BBB")),
                                           price = NULL) {
  pulses_posix <- as.POSIXct(
    c("2024-01-01 00:00:00", "2024-01-02 00:00:00", "2024-01-03 00:00:00"),
    tz = "UTC"
  )
  pulses_iso <- vapply(pulses_posix, ledgr:::ledgr_normalize_ts_utc, character(1))
  if (is.null(price)) {
    price <- rbind(
      AAA = c(10, 11, 12),
      BBB = c(20, 21, 22)
    )
  }
  price <- price[instrument_ids, , drop = FALSE]
  dimnames(price) <- list(instrument_ids, pulses_iso)
  bars_mat <- list(
    open = price,
    high = price,
    low = price,
    close = price,
    volume = matrix(1000, nrow = length(instrument_ids), ncol = length(pulses_posix), dimnames = dimnames(price)),
    gap_type = matrix("", nrow = length(instrument_ids), ncol = length(pulses_posix), dimnames = dimnames(price)),
    is_synthetic = matrix(FALSE, nrow = length(instrument_ids), ncol = length(pulses_posix), dimnames = dimnames(price))
  )
  bars_by_id <- stats::setNames(lapply(instrument_ids, function(id) {
    data.frame(
      instrument_id = id,
      ts_utc = pulses_posix,
      open = as.numeric(bars_mat$open[id, ]),
      high = as.numeric(bars_mat$high[id, ]),
      low = as.numeric(bars_mat$low[id, ]),
      close = as.numeric(bars_mat$close[id, ]),
      volume = as.numeric(bars_mat$volume[id, ]),
      gap_type = "",
      is_synthetic = FALSE,
      stringsAsFactors = FALSE
    )
  }), instrument_ids)
  bars <- do.call(rbind, unname(bars_by_id))
  availability_data <- ledgr:::ledgr_facts_inspection_data(list(families = list()))
  availability_data$sessions <- ledgr:::ledgr_bar_native_sessions(pulses_posix)
  availability_config <- list(
    data = list(snapshot_id = "risk-fold"),
    universe = list(instrument_ids = instrument_ids),
    history_policy = ledgr_history_policy(),
    availability = list(
      active = TRUE,
      declared_families = character(),
      universe_rule = NULL,
      valuation_policy = unclass(ledgr_valuation_stale(.Machine$integer.max, "freeze")),
      provider_version = ledgr:::ledgr_availability_provider_version(),
      execution_timing_version = ledgr:::ledgr_availability_execution_timing_rule_version
    )
  )
  # LDG-3291 row R186 (with R205's call-site edit, holistic B H7): the
  # substrate constructor takes hydrated bars.
  substrate <- ledgr:::ledgr_history_substrate(
    bars = ledgr_test_hydrated_bars(bars, instrument_ids, pulses_posix),
    instrument_ids = instrument_ids,
    axis = pulses_posix,
    availability_data = availability_data,
    availability_config = availability_config,
    snapshot_hash = "risk-fold-snapshot",
    source_start_utc = pulses_posix[[1L]],
    clock_kind = "bar_native"
  )
  projection <- ledgr:::ledgr_projection_from_feature_matrix(
    feature_matrix = list(),
    universe = instrument_ids,
    pulses_posix = pulses_posix
  )
  substrate <- ledgr:::ledgr_history_substrate_bind_features(substrate, projection)
  provider <- ledgr:::ledgr_availability_provider_from_substrate(
    substrate,
    availability_config,
    "risk-fold-snapshot"
  )

  # Row R186: checkpoint_every, event_mode and telemetry_stride (LR-12,
  # LR-20, LR-27) and start_idx and strategy_is_functional (holistic A H6,
  # LDG-3290) leave the execution spec.
  ledgr:::ledgr_execution_spec(
    run_id = run_id,
    instrument_ids = instrument_ids,
    strategy_fn = strategy,
    strategy_params = list(),
    strategy_call_signature = ledgr:::ledgr_strategy_signature(strategy),
    pulses_posix = pulses_posix,
    pulses_iso = pulses_iso,
    max_pulses = Inf,
    state = list(cash = cash, positions = positions[instrument_ids]),
    strategy_state = list(values = list(), axis = instrument_ids),
    strategy_state_declaration = ledgr:::ledgr_strategy_state_normalize(),
    history_substrate = substrate,
    feature_defs = list(),
    active_alias_map = NULL,
    risk_plan = risk_plan,
    cost_resolver = cost_resolver,
    event_seq_start = 1L,
    telemetry = ledgr:::ledgr_sweep_telemetry_env(),
    seed = 123L,
    compiled_accounting_model = NULL,
    availability_provider = provider,
    execution_opportunities_posix = pulses_posix[-1L]
  )
}

testthat::test_that("pulse plan resolves same-pulse fills before emitting events", {
  events_written <- 0L
  # LDG-3166 (design note Section 5, category 5): the batch resolver prices
  # every fill of a pulse in one call, before any event of that pulse.
  # LDG-3291 row R086 (seam seed v3 Section 7.2): the plain wrapper resolver
  # is replaced by its base, a package resolver, so the resolved prices and
  # fees are identical; the batch resolve is observed by an S1 wrapping mock
  # of the merged ledgr_cost_model_resolve() (one batch resolve per pulse
  # that plans fills, called by the planner), which records the P4 fill
  # records completed so far; an S2 wrap of p4_apply records each pulse's
  # fill records (nf) at exit.
  cost_resolver <- ledgr_test_cost_resolver(spread_bps = 0, commission_fixed = 0)
  rec <- ledgr_test_fold_probe(wrap = list(p4_apply = list(observe = "nf")))
  resolves <- list()
  original_resolve <- ledgr:::ledgr_cost_model_resolve
  testthat::local_mocked_bindings(
    ledgr_cost_model_resolve = function(...) {
      exits <- ledgr_test_probe_events(rec, "p4_apply", "exit")
      resolves[[length(resolves) + 1L]] <<- list(p4_done = length(exits),
        nf = if (length(exits)) exits[[length(exits)]]$observed$nf else 0L)
      original_resolve(...)
    },
    .package = "ledgr"
  )
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- 1
      targets["BBB"] <- 1
      return(targets)
    }
    ctx$hold()
  }
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("risk-fold-plan-order"))
  # LDG-3167 (design note Section 5, category 5; one block per pulse): the
  # pulse's fills are published as one block after every cost is resolved;
  # the counter counts published rows and block writes.
  blocks_written <- 0L
  write_fill_events <- handler$write_fill_events
  handler$write_fill_events <- function(fill, i, ...) {
    events_written <<- events_written + length(i)
    blocks_written <<- blocks_written + 1L
    write_fill_events(fill, i, ...)
  }

  execution <- ledgr_risk_fold_test_execution(
    strategy = strategy,
    cost_resolver = cost_resolver,
    run_id = "risk-fold-plan-order"
  )
  ledgr:::ledgr_execute_fold(execution, handler)

  events <- handler$events()
  # One resolve in total, on the first pulse, before that pulse's two P4
  # fill records; no resolve on the later holds.
  ledgr_test_probe_check(rec, fired = "p4_apply", counts = c(p4_apply = 3L))
  testthat::expect_identical(resolves, list(list(p4_done = 0L, nf = 0L)))
  p4_exits <- ledgr_test_probe_events(rec, "p4_apply", "exit")
  testthat::expect_identical(vapply(p4_exits, function(ev) ev$observed$nf, integer(1)), c(2L, 2L, 2L))
  testthat::expect_identical(events_written, 2L)
  testthat::expect_identical(blocks_written, 1L)
  testthat::expect_identical(as.character(events$instrument_id), c("AAA", "BBB"))
  testthat::expect_identical(as.integer(events$event_seq), 1:2)
})

# ledgr-test-profile: review
testthat::test_that("[LTB-0281] the envelope calls five typed stage packets in order", {
  # LDG-3291 row R087 (seam seed v3 Sections 7.1 and 7.2; amendment_ws48
  # (6)). a: an S2 wrap of the five stage closures and e_advance, no action;
  # on each of the three pulses of the original all-hold fold the stages are
  # entered in the order P1, P2, P3, P4, P5, E. c: the observe, decide, apply
  # and commit packet field sets retire (representation only, approved).
  stages <- c("p1_value", "p2_decide", "p3_plan", "p4_apply", "p5_commit", "e_advance")
  rec <- ledgr_test_fold_probe(wrap = stats::setNames(rep(list(list()), length(stages)), stages))
  execution <- ledgr_risk_fold_test_execution(
    strategy = function(ctx, params) ctx$hold(),
    cost_resolver = ledgr_test_cost_resolver(0, 0),
    run_id = "phase-packet-contract"
  )
  ledgr:::ledgr_execute_fold(
    execution,
    ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("phase-packet-contract"))
  )
  ledgr_test_probe_check(rec, fired = stages, counts = stats::setNames(rep(3L, length(stages)), stages))
  stage_order <- vapply(ledgr_test_probe_events(rec, phase = "enter"), function(ev) ev$site, character(1))
  testthat::expect_identical(stage_order, rep(stages, 3L))
  # b: the all-hold fold calls no planner, so a companion fold through the
  # same execution constructor buys AAA on the first pulse and then holds;
  # an S1 wrapping mock of ledgr_plan_pulse() inside that fold captures the
  # returned batch, to which the three frozen name lists apply.
  seen <- new.env()
  plan_pulse <- ledgr:::ledgr_plan_pulse
  testthat::local_mocked_bindings(
    ledgr_plan_pulse = function(...) {
      out <- plan_pulse(...)
      if (is.null(seen$batch)) seen$batch <- out
      out
    },
    .package = "ledgr"
  )
  companion <- ledgr_risk_fold_test_execution(
    strategy = function(ctx, params) {
      if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
        targets <- ctx$flat()
        targets["AAA"] <- 1
        return(targets)
      }
      ctx$hold()
    },
    cost_resolver = ledgr_test_cost_resolver(0, 0),
    run_id = "phase-packet-contract-buy"
  )
  ledgr:::ledgr_execute_fold(
    companion,
    ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("phase-packet-contract-buy"))
  )
  testthat::expect_false(is.null(seen$batch))
  # LDG-3166 (category 3): the frozen field sets of the plan group and its
  # fill and rejection groups.
  batch <- seen$batch
  testthat::expect_identical(names(batch), c("expected_final_cash", "economic_event_kinds", "fill", "rejection"))
  testthat::expect_identical(names(batch$fill), c("k", "pos", "side", "qty", "price", "fee", "cash_delta",
    "position_delta", "exec_ts", "position_before", "planned_position_after", "info_offset", "info_count", "info_code"))
  testthat::expect_identical(names(batch$rejection), c("k", "pos", "emit", "primary", "reason_offset",
    "reason_count", "reason_code", "resolved_price", "exec_ts", "position"))
})

testthat::test_that("[LTB-0136] the fold flushes its handler once per pulse", {
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets[c("AAA", "BBB")] <- 1
      return(targets)
    }
    ctx$hold()
  }
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("pulse-flush-counter"))
  # LDG-3167 (design note Section 5, category 5; one block per pulse): two
  # same-pulse fills are one block write of two rows.
  writes <- 0L
  blocks <- 0L
  flushes <- 0L
  original_write <- handler$write_fill_events
  original_flush <- handler$flush_pulse_events
  handler$write_fill_events <- function(fill, i, ...) {
    writes <<- writes + length(i)
    blocks <<- blocks + 1L
    original_write(fill, i, ...)
  }
  handler$flush_pulse_events <- function() {
    flushes <<- flushes + 1L
    original_flush()
  }

  execution <- ledgr_risk_fold_test_execution(
    strategy = strategy,
    cost_resolver = ledgr_test_cost_resolver(
      spread_bps = 0,
      commission_fixed = 0
    ),
    run_id = "pulse-flush-counter"
  )
  # LDG-3291 row R088 (LR-20; seam seed v3 Section 7.2): the fold commits
  # its fills logically once per pulse (P5's n_committed, observed by an S2
  # wrap at exit) and the terminal transfer flushes the handler once per
  # terminal batch, here one batch.
  rec <- ledgr_test_fold_probe(wrap = list(p5_commit = list(observe = "n_committed")))
  ledgr:::ledgr_execute_fold(execution, handler)

  ledgr_test_probe_check(rec, fired = "p5_commit", counts = c(p5_commit = 3L))
  committed <- vapply(ledgr_test_probe_events(rec, "p5_commit", "exit"), function(ev) ev$observed$n_committed, integer(1))
  testthat::expect_identical(committed, c(2L, 2L, 2L))
  testthat::expect_identical(writes, 2L)
  testthat::expect_identical(blocks, 1L)
  testthat::expect_identical(flushes, 1L)
  testthat::expect_identical(handler$events()$instrument_id, c("AAA", "BBB"))

  final_strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-02T00:00:00Z")) {
      targets <- ctx$flat()
      targets[c("AAA", "BBB")] <- 1
      return(targets)
    }
    ctx$hold()
  }
  final_handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("pulse-final-flush"))
  final_execution <- ledgr_risk_fold_test_execution(
    strategy = final_strategy,
    cost_resolver = ledgr_test_cost_resolver(
      spread_bps = 0,
      commission_fixed = 0
    ),
    run_id = "pulse-final-flush"
  )
  final_execution$max_pulses <- 2L
  ledgr:::ledgr_execute_fold(final_execution, final_handler)
  testthat::expect_identical(
    final_handler$events()$instrument_id,
    c("AAA", "BBB")
  )
})

# ledgr-test-profile: review
testthat::test_that("[LTB-0137] a failed pulse publishes no partial fill rows", {
  pulses <- as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:2
  bars <- do.call(rbind, lapply(c("AAA", "BBB"), function(instrument_id) {
    data.frame(
      ts_utc = pulses,
      instrument_id = instrument_id,
      open = c(10, 11, 12),
      high = c(10, 11, 12),
      low = c(10, 11, 12),
      close = c(10, 11, 12),
      volume = 1000,
      stringsAsFactors = FALSE
    )
  }))
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[] <- params$qty
    targets
  }
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    cost_model = ledgr_cost_zero()
  )

  # LDG-3164 (decision 10, category 5): ledgr_lot_apply_fill is deleted; the
  # failure is injected at the second typed fill operation of the pulse.
  # LDG-3167 (category 5): the pulse's fills are one candidate computation,
  # so the failure is injected at its second row; `calls` counts rows and the
  # injection fires once, when the count first reaches two.
  original_apply <- ledgr:::ledgr_lot_fill
  calls <- 0L
  testthat::local_mocked_bindings(
    ledgr_lot_fill = function(book, pos, ...) {
      before <- calls
      calls <<- calls + length(pos)
      if (before < 2L && calls >= 2L) {
        rlang::abort("injected second-fill failure", class = "ledgr_test_fill_failure")
      }
      original_apply(book, pos, ...)
    },
    .package = "ledgr"
  )
  # LDG-3291 row R089 (seam seed v3 Sections 7.1 and 7.2): the S1 injection
  # above stays. An S2 wrap of p4_apply freezes the actual output handler's
  # publication buffers (pending fills, event columns and count, pending
  # legs and inline fill state, durable ledger rows; R162's reference-aware
  # adapter) at P4 entry and in its calling error handler, before unwind,
  # rollback or discard; the second-row fault must leave them unchanged.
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
  buffers_unchanged <- function(rec, entry) {
    events <- Filter(function(ev) ev$entry == entry, ledgr_test_probe_events(rec, "p4_apply"))
    failed <- Filter(function(ev) identical(ev$phase, "error"), events)
    testthat::expect_length(failed, 1L)
    testthat::expect_true("ledgr_test_fill_failure" %in% failed[[1L]]$error$class)
    entered <- Filter(function(ev) identical(ev$phase, "enter") && ev$invocation == failed[[1L]]$invocation, events)
    testthat::expect_identical(failed[[1L]]$callbacks$buffers, entered[[1L]]$callbacks$buffers)
  }

  testthat::expect_error(
    ledgr_run(
      experiment,
      params = list(qty = 1),
      run_id = "pulse-atomic-failure",
      seed = 1L
    ),
    class = "ledgr_test_fill_failure"
  )
  ledgr_test_probe_check(rec, fired = "p4_apply")
  buffers_unchanged(rec, 1L)
  con <- get_connection(snapshot)
  run_row <- DBI::dbGetQuery(
    con,
    "SELECT status FROM runs WHERE run_id = 'pulse-atomic-failure'"
  )
  event_count <- DBI::dbGetQuery(
    con,
    "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = 'pulse-atomic-failure'"
  )$n[[1L]]
  testthat::expect_identical(run_row$status, "FAILED")
  testthat::expect_identical(as.integer(event_count), 0L)

  calls <- 0L
  sweep_entry <- rec$entries + 1L
  mixed <- ledgr_sweep(
    experiment,
    ledgr_grid_named(failed = list(strategy = list(qty = 1)), completed = list(strategy = list(qty = 2))),
    seed = 1L
  )
  # The sequential memory path: the failed candidate's fold.
  buffers_unchanged(rec, sweep_entry)
  reference <- ledgr_sweep(
    experiment,
    ledgr_grid_named(completed = list(strategy = list(qty = 2))),
    seed = 1L
  )
  testthat::expect_identical(mixed$status, c("FAILED", "DONE"))
  testthat::expect_identical(mixed$error_class[[1L]], "ledgr_test_fill_failure")
  stable_columns <- c(
    "status", "completion_json", "final_equity", "total_return",
    "annualized_return", "volatility", "sharpe_ratio", "max_drawdown",
    "n_trades", "win_rate", "avg_trade", "time_in_market", "params",
    "feature_params", "warnings", "feature_fingerprints", "risk_chain_hash"
  )
  for (name in stable_columns) {
    testthat::expect_identical(
      mixed[[name]][[2L]],
      reference[[name]][[1L]],
      info = name
    )
  }
})

# ledgr-test-profile: review
testthat::test_that("[LTB-0280] handler faults preserve fold atomicity in both data modes", {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:2
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), pulses)
  sessions <- ledgr_facts_sessions(
    data.frame(
      session_date = as.Date(pulses),
      status = "open",
      session_open = "09:30:00",
      session_close = "16:00:00",
      knowledge_time = pulses - 86400,
      stringsAsFactors = FALSE
    ),
    venue_id = "XNYS"
  )
  snapshots <- list(
    dense = ledgr_snapshot_from_df(
      bars,
      db_path = tempfile(fileext = ".duckdb")
    ),
    availability = ledgr_snapshot_from_df(
      bars,
      instruments_df = data.frame(
        instrument_id = c("AAA", "BBB"),
        stringsAsFactors = FALSE
      ),
      facts = ledgr_facts(sessions),
      price_basis = "split_adjusted",
      db_path = tempfile(fileext = ".duckdb")
    )
  )
  on.exit(lapply(snapshots, ledgr_snapshot_close), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[] <- 1
    targets
  }
  # LDG-3291 row R090 (LR-12; seam seed v3 Sections 4.3 and 7.2): the
  # db_live mode is retired, so the experiments drop execution_mode. The
  # handler writes now happen in the terminal transfer: an S2 replace sets
  # its batch bound to 1, so each fill row is its own terminal batch and the
  # factory's fault at the first or second call hits the first or a later
  # batch. Every fault must fire, and a second-call fault must follow a
  # successful first call.
  experiments <- lapply(snapshots, function(snapshot) {
    ledgr_experiment(opening = ledgr_opening(cash = 100000),
      snapshot,
      strategy,
      cost_model = ledgr_cost_zero()
    )
  })
  rec <- ledgr_test_fold_probe(replace = list(list(id = "bound", where = "loop_publish",
    old = quote(bound <- 65536L), new = quote(bound <- 1L))))
  faults <- new.env()
  faults$fired <- list()
  fault_factory <- function(original_factory, method, fail_at = 2L) {
    force(original_factory)
    force(method)
    force(fail_at)
    function(...) {
      handler <- original_factory(...)
      original_method <- handler[[method]]
      calls <- 0L
      handler[[method]] <- function(...) {
        calls <<- calls + 1L
        if (calls == fail_at) {
          faults$fired[[length(faults$fired) + 1L]] <- list(method = method, call = calls)
          rlang::abort(
            paste("injected", method, "failure"),
            class = "ledgr_test_handler_failure"
          )
        }
        original_method(...)
      }
      handler
    }
  }
  fault_fired <- function(method, fail_at) {
    hit <- faults$fired
    faults$fired <- list()
    testthat::expect_identical(hit, list(list(method = method, call = as.integer(fail_at))))
  }

  # LDG-3167 (design note Section 5, LTB-0280; changed fault timing accepted
  # with cut 5): a pulse's fills are one block, so the write and the
  # accounting-fact record fail at the pulse's first (only) block; the
  # two-pulse witness below fails the second pulse's block after the first
  # pulse's block was written.
  persistent_factory <- ledgr:::ledgr_output_handler
  for (mode in names(experiments)) {
    run_id <- paste0("handler-fault-", mode)
    testthat::expect_error(
      testthat::with_mocked_bindings(
        ledgr_run(experiments[[mode]], run_id = run_id, seed = 1L),
        ledgr_output_handler = fault_factory(
          persistent_factory,
          "write_fill_events",
          fail_at = 1L
        ),
        .package = "ledgr"
      ),
      class = "ledgr_test_handler_failure",
      info = mode
    )
    fault_fired("write_fill_events", 1L)
    con <- get_connection(snapshots[[mode]])
    testthat::expect_identical(
      as.integer(DBI::dbGetQuery(
        con,
        "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ?",
        params = list(run_id)
      )$n[[1L]]),
      0L,
      info = mode
    )
    if (identical(mode, "availability")) {
      testthat::expect_true(DBI::dbGetQuery(
        con,
        paste0(
          "SELECT COUNT(*) AS n FROM run_diagnostics ",
          "WHERE run_id = ? AND outcome = 'error'"
        ),
        params = list(run_id)
      )$n[[1L]] > 0)
    }
  }

  memory_factory <- ledgr:::ledgr_output_handler
  for (method in c("write_fill_events", "record_accounting_fact")) {
    for (mode in names(experiments)) {
      sweep <- testthat::with_mocked_bindings(
        ledgr_sweep(
          experiments[[mode]],
          ledgr_grid_named(failed = list(strategy = list())),
          seed = 1L
        ),
        ledgr_output_handler = fault_factory(memory_factory, method, fail_at = 1L),
        .package = "ledgr"
      )
      fault_fired(method, 1L)
      testthat::expect_identical(sweep$status, "FAILED", info = paste(method, mode))
      testthat::expect_identical(
        sweep$error_class[[1L]],
        "ledgr_test_handler_failure",
        info = paste(method, mode)
      )
      testthat::expect_true(
        is.na(sweep$final_equity[[1L]]),
        info = paste(method, mode)
      )
    }
  }

  # Additional two-pulse rollback witness: the targets rise on the second
  # pulse, so each of the first two pulses publishes one block; the second
  # block's write or fact record fails after the first block was written.
  rising <- function(ctx, params) {
    targets <- ctx$flat()
    targets[] <- min(as.numeric(substr(ctx$ts_utc, 9L, 10L)), 2)
    targets
  }
  two_pulse <- lapply(snapshots, function(snapshot) {
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, rising, cost_model = ledgr_cost_zero())
  })
  for (mode in names(two_pulse)) {
    run_id <- paste0("handler-fault-two-pulse-", mode)
    testthat::expect_error(
      testthat::with_mocked_bindings(
        ledgr_run(two_pulse[[mode]], run_id = run_id, seed = 1L),
        ledgr_output_handler = fault_factory(persistent_factory, "write_fill_events", fail_at = 2L),
        .package = "ledgr"
      ),
      class = "ledgr_test_handler_failure",
      info = mode
    )
    fault_fired("write_fill_events", 2L)
    con <- get_connection(snapshots[[mode]])
    testthat::expect_identical(
      as.integer(DBI::dbGetQuery(
        con,
        "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ?",
        params = list(run_id)
      )$n[[1L]]),
      0L,
      info = mode
    )
    for (method in c("write_fill_events", "record_accounting_fact")) {
      sweep <- testthat::with_mocked_bindings(
        ledgr_sweep(two_pulse[[mode]], ledgr_grid_named(failed = list(strategy = list())), seed = 1L),
        ledgr_output_handler = fault_factory(memory_factory, method, fail_at = 2L),
        .package = "ledgr"
      )
      fault_fired(method, 2L)
      testthat::expect_identical(sweep$status, "FAILED", info = paste(method, mode))
      testthat::expect_identical(sweep$error_class[[1L]], "ledgr_test_handler_failure", info = paste(method, mode))
      testthat::expect_true(is.na(sweep$final_equity[[1L]]), info = paste(method, mode))
    }
  }
  # The bound replacement was reached.
  ledgr_test_probe_check(rec, fired = "bound")
})

testthat::test_that("no-op feasibility hook does not sequentially reject same-pulse rebalances", {
  cost_resolver <- ledgr_test_cost_resolver(
    spread_bps = 0,
    commission_fixed = 0
  )
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- 2
      return(targets)
    }
    if (identical(ctx$ts_utc, "2024-01-02T00:00:00Z")) {
      targets <- ctx$flat()
      targets["BBB"] <- 1
      targets["AAA"] <- 0
      return(targets)
    }
    ctx$hold()
  }
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("risk-fold-rebalance"))
  execution <- ledgr_risk_fold_test_execution(
    strategy = strategy,
    cost_resolver = cost_resolver,
    run_id = "risk-fold-rebalance",
    instrument_ids = c("BBB", "AAA"),
    cash = 0,
    positions = c(BBB = 0, AAA = 2)
  )

  ledgr:::ledgr_execute_fold(execution, handler)
  events <- handler$events()

  testthat::expect_identical(as.character(events$instrument_id), c("BBB", "AAA"))
  testthat::expect_identical(as.character(events$side), c("BUY", "SELL"))
  testthat::expect_equal(sum(events$cash_delta), 2)
  position_delta <- events$position_delta
  final_position <- c(BBB = 0, AAA = 2)
  final_position[names(tapply(position_delta, events$instrument_id, sum))] <-
    final_position[names(tapply(position_delta, events$instrument_id, sum))] +
    tapply(position_delta, events$instrument_id, sum)
  testthat::expect_equal(as.numeric(final_position[c("BBB", "AAA")]), c(1, 0))
})

testthat::test_that("compiled risk plan transforms targets before timing cost and event writes", {
  resolver_calls <- 0L
  resolver_qty <- numeric()
  base_resolver <- ledgr_test_cost_resolver(spread_bps = 0, commission_fixed = 0)
  # LDG-3166 (design note Section 5, categories 4 and 5): the post-risk
  # quantity reaches the batch resolver, one call per pulse with fills.
  cost_resolver <- function(side, qty, open) {
    resolver_calls <<- resolver_calls + 1L
    resolver_qty <<- c(resolver_qty, qty)
    base_resolver(side, qty, open)
  }
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- 50
      return(targets)
    }
    ctx$hold()
  }
  risk_plan <- ledgr:::ledgr_risk_plan_compile(
    ledgr_risk_max_weight(0.1),
    params = list()
  )
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("risk-fold-risk-before-cost"))
  execution <- ledgr_risk_fold_test_execution(
    strategy = strategy,
    cost_resolver = cost_resolver,
    risk_plan = risk_plan,
    run_id = "risk-fold-risk-before-cost",
    price = rbind(
      AAA = c(10, 10, 10),
      BBB = c(20, 20, 20)
    )
  )

  ledgr:::ledgr_execute_fold(execution, handler)
  events <- handler$events()

  testthat::expect_identical(resolver_calls, 1L)
  testthat::expect_equal(resolver_qty, 10)
  testthat::expect_equal(events$qty, 10)
})

testthat::test_that("long-only risk step maps negative targets to zero", {
  cost_resolver <- ledgr_test_cost_resolver(
    spread_bps = 0,
    commission_fixed = 0
  )
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- -5
      targets["BBB"] <- 1
      return(targets)
    }
    ctx$hold()
  }
  risk_plan <- ledgr:::ledgr_risk_plan_compile(
    ledgr_risk_long_only(),
    params = list()
  )
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("risk-fold-long-only"))
  execution <- ledgr_risk_fold_test_execution(
    strategy = strategy,
    cost_resolver = cost_resolver,
    risk_plan = risk_plan,
    run_id = "risk-fold-long-only"
  )

  ledgr:::ledgr_execute_fold(execution, handler)
  events <- handler$events()

  testthat::expect_identical(as.character(events$instrument_id), "BBB")
  testthat::expect_equal(events$qty, 1)
})

# LDG-3291 rows R091-R094 (deletion-readiness seed v2 Section 4.3, merge
# rule 1): the step functions ledgr_apply_risk_step_long_only() and
# ledgr_apply_risk_step_max_weight() are merged into the one risk
# application ledgr_apply_risk_plan(sq, steps, equity, close, ids), which
# applies the plan's compiled steps (ledgr_risk_compile_steps()) with the
# decision price vector as an argument. The blocks call it with the same
# inputs and oracles.
risk_fold_steps <- function(risk) {
  ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(risk, params = list()))
}

testthat::test_that("long-only risk step leaves compliant targets unchanged", {
  out <- ledgr:::ledgr_apply_risk_plan(
    c(AAA = 5, BBB = 0),
    risk_fold_steps(ledgr_risk_long_only()),
    NULL,
    NULL,
    c("AAA", "BBB")
  )

  testthat::expect_equal(out, c(AAA = 5, BBB = 0))
})

testthat::test_that("max-weight risk step caps absolute target exposure", {
  cost_resolver <- ledgr_test_cost_resolver(
    spread_bps = 0,
    commission_fixed = 0
  )
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- 50
      targets["BBB"] <- 20
      return(targets)
    }
    ctx$hold()
  }
  risk_plan <- ledgr:::ledgr_risk_plan_compile(
    ledgr_risk_max_weight(0.1),
    params = list()
  )
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("risk-fold-max-weight"))
  execution <- ledgr_risk_fold_test_execution(
    strategy = strategy,
    cost_resolver = cost_resolver,
    risk_plan = risk_plan,
    run_id = "risk-fold-max-weight",
    price = rbind(
      AAA = c(10, 10, 10),
      BBB = c(20, 20, 20)
    )
  )

  ledgr:::ledgr_execute_fold(execution, handler)
  events <- handler$events()

  testthat::expect_identical(as.character(events$instrument_id), c("AAA", "BBB"))
  testthat::expect_equal(events$qty, c(10, 5))
})

testthat::test_that("max-weight preserves negative target direction", {
  out <- ledgr:::ledgr_apply_risk_plan(
    c(AAA = -50),
    risk_fold_steps(ledgr_risk_max_weight(0.1)),
    1000,
    c(AAA = 10),
    "AAA"
  )

  testthat::expect_equal(out, c(AAA = -10))
})

testthat::test_that("max-weight zeros nonzero targets when equity is zero", {
  out <- ledgr:::ledgr_apply_risk_plan(
    c(AAA = 50, BBB = 0),
    risk_fold_steps(ledgr_risk_max_weight(0.1)),
    0,
    c(AAA = 10, BBB = NA_real_),
    c("AAA", "BBB")
  )

  testthat::expect_equal(out, c(AAA = 0, BBB = 0))
})

testthat::test_that("risk chains apply built-in steps in order", {
  cost_resolver <- ledgr_test_cost_resolver(
    spread_bps = 0,
    commission_fixed = 0
  )
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- -50
      targets["BBB"] <- 20
      return(targets)
    }
    ctx$hold()
  }
  risk_plan <- ledgr:::ledgr_risk_plan_compile(
    ledgr_risk_chain(
      ledgr_risk_long_only(),
      ledgr_risk_max_weight(0.1)
    ),
    params = list()
  )
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("risk-fold-chain"))
  execution <- ledgr_risk_fold_test_execution(
    strategy = strategy,
    cost_resolver = cost_resolver,
    risk_plan = risk_plan,
    run_id = "risk-fold-chain",
    price = rbind(
      AAA = c(10, 10, 10),
      BBB = c(20, 20, 20)
    )
  )

  ledgr:::ledgr_execute_fold(execution, handler)
  events <- handler$events()

  testthat::expect_identical(as.character(events$instrument_id), "BBB")
  testthat::expect_equal(events$qty, 5)
})

testthat::test_that("max-weight fails closed when nonzero targets need invalid decision prices", {
  targets <- c(AAA = 1, BBB = 0)
  ctx <- list(
    universe = c("AAA", "BBB"),
    equity = 1000,
    close = c(NA_real_, NA_real_)
  )
  risk_plan <- ledgr:::ledgr_risk_plan_compile(
    ledgr_risk_max_weight(0.1),
    params = list()
  )

  testthat::expect_error(
    ledgr:::ledgr_apply_risk_plan(targets, ledgr:::ledgr_risk_compile_steps(risk_plan), ctx$equity, ctx$close, ctx$universe),
    class = "ledgr_invalid_risk_context"
  )
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("public run applies long-only risk step", {
  bars <- ledgr_test_make_bars("AAA", as.Date("2024-01-01") + 0:1)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- -10
      return(targets)
    }
    ctx$hold()
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot = snapshot,
    strategy = strategy,
    risk_chain = ledgr_risk_long_only(),
    cost_model = ledgr_cost_zero()
  )

  bt <- ledgr_run(exp, run_id = "risk-long-only-run")
  on.exit(close(bt), add = TRUE)
  ledger <- ledgr_results(bt, "ledger")

  testthat::expect_identical(nrow(ledger), 0L)
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("public sweep applies parameterized max-weight risk step", {
  bars <- ledgr_test_make_bars("AAA", as.Date("2024-01-01") + 0:3)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- 1000
      return(targets)
    }
    ctx$hold()
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot = snapshot,
    strategy = strategy,
    risk_chain = ledgr_risk_max_weight(ledgr_param("cap")),
    cost_model = ledgr_cost_zero()
  )
  expected_risk <- ledgr_risk_max_weight(ledgr_param("cap"))
  grid <- ledgr_grid_named(
    low = list(strategy = list(cap = 0.1)),
    high = list(strategy = list(cap = 0.2))
  )

  out <- ledgr_sweep(exp, grid, seed = 123L)

  testthat::expect_identical(as.character(out$status), c("DONE", "DONE"))
  testthat::expect_gt(out$final_equity[[2]], out$final_equity[[1]])
  testthat::expect_false("failure_type" %in% names(out))
  testthat::expect_identical(
    out$risk_chain_hash,
    rep(ledgr:::ledgr_risk_chain_hash(expected_risk), 2L)
  )
  risk_plan_json <- ledgr:::ledgr_risk_plan_json(expected_risk)
  testthat::expect_true(all(vapply(out$provenance, function(provenance) {
    identical(provenance$risk_chain_hash, ledgr:::ledgr_risk_chain_hash(expected_risk)) &&
      identical(provenance$risk_plan_json, risk_plan_json)
  }, logical(1))))
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("risk failures are captured as sweep candidate failures", {
  bars <- ledgr_test_make_bars("AAA", as.Date("2024-01-01") + 0:3)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (identical(ctx$ts_utc, "2024-01-01T00:00:00Z")) {
      targets <- ctx$flat()
      targets["AAA"] <- 1
      return(targets)
    }
    ctx$hold()
  }
  risk <- ledgr_risk_max_weight(ledgr_param("cap"))
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot = snapshot,
    strategy = strategy,
    risk_chain = risk,
    cost_model = ledgr_cost_zero()
  )
  grid <- ledgr_grid_named(
    ok = list(strategy = list(cap = 0.1)),
    bad = list(strategy = list(cap = 2))
  )

  out <- ledgr_sweep(exp, grid, seed = 123L, stop_on_error = FALSE)

  testthat::expect_identical(as.character(out$candidate_id), c("ok", "bad"))
  testthat::expect_identical(as.character(out$status), c("DONE", "FAILED"))
  testthat::expect_identical(out$error_class[[2]], "ledgr_invalid_risk_model")
  testthat::expect_match(out$error_msg[[2]], "`max_weight`", fixed = TRUE)
  testthat::expect_false("failure_type" %in% names(out))
  testthat::expect_identical(
    out$risk_chain_hash,
    rep(ledgr:::ledgr_risk_chain_hash(risk), 2L)
  )
  testthat::expect_true(all(vapply(out$provenance, function(provenance) {
    identical(provenance$risk_plan_json, ledgr:::ledgr_risk_plan_json(risk))
  }, logical(1))))
  testthat::expect_error(
    ledgr_sweep(exp, grid, seed = 123L, stop_on_error = TRUE),
    class = "ledgr_invalid_risk_model"
  )
})

# LDG-3165 (design note Section 5, test-risk-fold.R:827, category 5): the
# missing-target refusal stays at the one normalization of the strategy
# return; the post-risk check, no longer a second shape/name normalization,
# checks the transformed quantities and keeps its class and parent.
# LDG-3291 row R095 (LR-16; pulse plumbing Section 7): the post-risk
# quantity recheck runs in debug only (R/fold-loop.R, P2:
# `if (.ledgr_debug) ledgr_validate_post_risk_quantities(...)`), so no
# production run can raise ledgr_invalid_post_risk_targets; both expectations
# stay as direct properties of the validators, run with suite debug on.
testthat::test_that("post-risk target validation has a distinct condition class", {
  testthat::expect_error(
    ledgr:::ledgr_validate_strategy_targets(c(AAA = 1), c("AAA", "BBB")),
    class = "ledgr_invalid_strategy_result"
  )
  testthat::expect_error(
    ledgr:::ledgr_validate_post_risk_quantities(c(AAA = 1, BBB = NaN), 2L),
    class = "ledgr_invalid_post_risk_targets"
  )
  error <- testthat::capture_error(
    ledgr:::ledgr_validate_post_risk_quantities(c(AAA = 1, BBB = NaN), 2L)
  )
  testthat::expect_s3_class(error$parent, "ledgr_invalid_strategy_result")
})

testthat::test_that("risk plan parameter references resolve once before fold execution", {
  risk_plan <- ledgr:::ledgr_risk_plan_compile(
    ledgr_risk_max_weight(ledgr_param("cap")),
    params = list(cap = 0.4)
  )

  testthat::expect_s3_class(risk_plan, "ledgr_compiled_risk_plan")
  testthat::expect_identical(length(risk_plan$steps), 1L)
  testthat::expect_identical(risk_plan$steps[[1L]]$args$max_weight, 0.4)
  testthat::expect_error(
    ledgr:::ledgr_risk_plan_compile(
      ledgr_risk_max_weight(ledgr_param("missing_cap")),
      params = list()
    ),
    class = "ledgr_risk_plan_parameter_missing"
  )
})

testthat::test_that("private pulse-plan helpers are not exported", {
  exports <- getNamespaceExports("ledgr")
  testthat::expect_false("ledgr_fold_warn_final_bar_no_fill" %in% exports)
  testthat::expect_false("ledgr_fold_build_pulse_plan" %in% exports)
  testthat::expect_false("ledgr_fold_apply_net_feasibility_noop" %in% exports)
  testthat::expect_false("ledgr_fold_pulse_plan_fill_intents" %in% exports)
})
