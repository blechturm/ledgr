# Publication of fold output: the diagnostic writer's bounded chunks, the
# output handlers' event buffers and store appends, the durable diagnostic
# sequence, the run-long mark record, the retaining handler's room, a
# raising handler leg, the fill publication deltas, the memory summary's
# equity record, the worker memory sink, the decoder and the implicit
# certification (contracts.md#contract-execution-event-staging,
# contracts.md#contract-execution-fold-core,
# contracts.md#contract-execution-accounting-events,
# contracts.md#contract-result-fills-and-sweep-restoration,
# contracts.md#contract-result-read-surfaces,
# contracts.md#contract-persistence-fold-evidence).
#
# Reference: the pin's recorded outcomes (fixtures/fold-publication/,
# PROVENANCE.md there) compared exactly, as canonical text; where the pin has
# no record (the last section), hand arithmetic, the input rows or literals.
# Invariant: the shared checker on the one completed run compared with the
# pin (s3_many_gaps, inline in LTB-0718) and the lookahead checker on it
# (LTB-0725); the capacity sweeps refuse and leave no run to check. A worker
# sink against the same sweep in process, and a committed run's ledger
# against the same candidate's memory events.
# Negative: order and atomicity witnesses of the writer and buffers, and the
# writer's chunk-size refusals, the store's sequence uniqueness and the
# capacity refusal with the pin's recorded class and message
# (fixtures/fold-publication/refusals.csv and capacity-sweeps.csv); the
# decoder's refusal of corrupt stored evidence (class only, no literal is
# recorded) and the certification's order and missing-safe controls.
#
# Not tested here: the bound-one terminal batches (test-fold-carrier.R), the
# decoder's sequence-order tokens and handle-scoped validation reuse
# (test-result-read-surfaces.R), and the stored fills reader's leg
# projection (test-fold-accounting-replay.R).
# A typed explicit diagnostic block of n rows, as the fold's terminal
# expansion hands it to writer$append_block().
publication_block <- function(n, first_seq = 1L) {
  utc <- function(x) .POSIXct(x, tz = "UTC")
  ts <- rep(as.numeric(as.POSIXct("2020-01-02 21:00:00", tz = "UTC")), n)
  na <- rep(NA_real_, n)
  list(run_id = rep("publication", n), diagnostic_seq = as.integer(first_seq) + seq_len(n) - 1L, ts_utc = utc(ts),
       instrument_id = sprintf("I%02d", first_seq + seq_len(n) - 1L), stage = rep("decision", n),
       outcome = rep("observed", n), reason_code = rep("member_asserted", n), reasons = rep("member_asserted", n),
       target = as.numeric(seq_len(n)), quantity = na, price = na, mark_source = rep("", n), mark_age = seq_len(n) - 1L,
       decision_ts_utc = utc(ts), execution_ts_utc = utc(na), event_seq = rep(NA_integer_, n),
       target_before_risk = na, target_after_risk = na, position_before = na, position_after = na,
       feature_identity_json = rep(NA_character_, n), detail_json = rep("{}", n))
}
# A sink that records each diagnostic write, failing the first `fail` of them.
publication_sink <- function(fail = 0L) {
  state <- new.env(parent = emptyenv())
  state$writes <- list()
  state$fail <- fail
  list(state = state, handler = list(write_run_diagnostics = function(rows) {
    if (state$fail > 0L) {
      state$fail <- state$fail - 1L
      stop("injected diagnostic append failure", call. = FALSE)
    }
    state$writes[[length(state$writes) + 1L]] <- rows
    invisible(TRUE)
  }))
}
# One FILL row of event_seq i for `run_id`, and its write result.
publication_event <- function(run_id, i) {
  row <- ledgr:::ledgr_accounting_rows(event_id = sprintf("%s_%08d", run_id, i), run_id = run_id,
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + i, event_type = "FILL", instrument_id = "AAA", side = "BUY",
    qty = as.numeric(i), price = 100, fee = 0, event_seq = as.integer(i), cash_delta = -100 * i, position_delta = as.numeric(i))
  structure(list(status = "WROTE", row = row, cash_delta = -100 * i, position_delta = as.numeric(i)),
            class = "ledgr_ledger_write_result")
}
# An in-memory run store with one CREATED run row per run ID.
publication_store <- function(run_id, envir = parent.frame()) {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE), envir = envir)
  ledgr:::ledgr_create_schema(con)
  for (id in run_id) DBI::dbExecute(con, paste("INSERT INTO runs (run_id, created_at_utc, engine_version, config_json, config_hash, status,",
    "error_msg) VALUES (?, ?, ?, ?, ?, ?, ?)"), params = list(id, as.POSIXct("2020-01-01", tz = "UTC"), "0.1.0", "{}",
    "config-hash", "CREATED", NA_character_))
  con
}
publication_durable <- function(con, run_id, ...) {
  ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_duckdb(con = con, run_id = run_id,
    run_wall_start = as.POSIXct("2020-01-01", tz = "UTC")), ...)
}
# s3_many_gaps (dev/lean_core/parity/loop_workloads_slice3.R), as a scenario
# of the shared helper's form, run uncached: 70 instruments on 28 declared
# sessions from 2020-01-01; every third instrument has no bar on sessions
# 5-24, the next one none on 7-9 and 15-18; all are bought (2 each) on
# session 1 and held under a two-session stale-mark freeze policy.
publication_many_gaps <- local({
  dates <- as.Date("2020-01-01") + 0:27
  ids <- sprintf("I%03d", 1:70)
  list(snapshot_id = "s3_many_gaps", run_id = "s3-s3_many_gaps", seed = 19L, opening_cash = 1e6,
    bars = function() {
      do.call(rbind, lapply(seq_along(ids), function(j) {
        gaps <- if (j %% 3L == 0L) 5:24 else if (j %% 3L == 1L) c(7:9, 15:18) else integer()
        k <- setdiff(seq_along(dates), gaps)
        price <- 20 + j + sin(k + j)
        data.frame(ts_utc = as.POSIXct(paste(dates[k], "16:00:00"), tz = "UTC"), instrument_id = ids[[j]], open = price,
                   high = price + 1, low = price - 1, close = price, volume = 1000, stringsAsFactors = FALSE)
      }))
    },
    facts = function() {
      ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
        session_open = "09:30:00", session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1),
        venue_id = "XNYS"))
    },
    snapshot_args = list(instruments_df = data.frame(instrument_id = ids), price_basis = "split_adjusted"),
    experiment = function(snapshot) {
      strategy <- function(ctx, params) {
        targets <- ctx$hold()
        if (identical(substr(ctx$ts_utc, 1L, 10L), "2020-01-01")) targets[] <- 2
        targets
      }
      ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e6, date = dates[[1L]]),
        cost_model = ledgr::ledgr_cost_zero(),
        valuation_policy = ledgr::ledgr_valuation_stale(max_sessions = 2L, exhausted = "freeze"))
    })
})
testthat::test_that("the diagnostic writer splits blocks into bounded chunks in order and keeps a chunk whose append failed", {
  ledgr_test_claim("LCL-0714", block = "LTB-0714", rule = "contract-execution-fold-core", kind = "negative")
  # The production writer holds a small block until drained.
  sink <- publication_sink()
  writer <- ledgr:::ledgr_fold_diagnostic_writer("publication", sink$handler)
  writer$append_block(publication_block(2L))
  testthat::expect_length(sink$state$writes, 0L)
  testthat::expect_identical(nrow(writer$drain()), 0L)
  testthat::expect_identical(vapply(sink$state$writes, nrow, 1L), 2L)
  # A block wider than the chunk is written in full chunks, rows and order kept.
  for (chunk in c(7L, 4096L)) {
    sink <- publication_sink()
    writer <- ledgr:::ledgr_columnar_diagnostic_writer("publication", sink$handler, chunk_rows = chunk)
    block <- publication_block(chunk + 3L)
    writer$append_block(block)
    testthat::expect_identical(vapply(sink$state$writes, nrow, 1L), chunk, info = chunk)
    testthat::expect_identical(nrow(writer$drain()), 0L)
    written <- do.call(rbind, sink$state$writes)
    rownames(written) <- NULL
    testthat::expect_identical(written, as.data.frame(block, stringsAsFactors = FALSE), info = chunk)
  }
  # A failed append keeps its chunk: the retry writes it once, in order.
  sink <- publication_sink(fail = 1L)
  writer <- ledgr:::ledgr_columnar_diagnostic_writer("publication", sink$handler, chunk_rows = 2L)
  writer$append_block(publication_block(2L))
  testthat::expect_error(writer$append_block(publication_block(1L, first_seq = 3L)), "injected diagnostic append failure")
  writer$append_block(publication_block(1L, first_seq = 3L))
  tail <- writer$drain()
  testthat::expect_identical(writer$drain(), tail)
  # Release after the drain leaves nothing to drain.
  writer$release()
  testthat::expect_identical(nrow(writer$drain()), 0L)
  written <- do.call(rbind, sink$state$writes)
  testthat::expect_identical(written$diagnostic_seq, 1:3)
  testthat::expect_identical(written$instrument_id, c("I01", "I02", "I03"))
  # A chunk size that is not one positive integer refuses with the pin's
  # recorded condition (dev/test_cut/pin_refusals/fold-publication.R).
  chunk <- function(chunk_rows) {
    ledgr:::ledgr_columnar_diagnostic_writer("publication", list(write_run_diagnostics = function(rows) invisible(TRUE)),
                                             chunk_rows = chunk_rows)
  }
  ledgr_test_expect_refusal("fold-publication", "chunk_zero", chunk(0L))
  ledgr_test_expect_refusal("fold-publication", "chunk_negative", chunk(-1L))
  ledgr_test_expect_refusal("fold-publication", "chunk_fractional", chunk(1.5))
  ledgr_test_expect_refusal("fold-publication", "chunk_na", chunk(NA_integer_))
  ledgr_test_expect_refusal("fold-publication", "chunk_infinite", chunk(Inf))
  ledgr_test_expect_refusal("fold-publication", "chunk_nan", chunk(NaN))
  ledgr_test_expect_refusal("fold-publication", "chunk_two", chunk(c(1L, 2L)))
  ledgr_test_expect_refusal("fold-publication", "chunk_text", chunk("7"))
  # The memory handler keeps 70 written diagnostic chunks, every row in
  # order, past its initial 64 slots.
  memory <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("publication"))
  rows <- function(k) {
    data.frame(run_id = "publication", diagnostic_seq = as.integer(k), ts_utc = as.POSIXct("2021-01-04 21:00", tz = "UTC") + 86400 * k,
               instrument_id = "A", stage = "valuation", outcome = "stopped", reason_code = "valuation_horizon_exhausted",
               quantity = as.numeric(k), price = 1, mark_source = "", mark_age = NA_integer_, stringsAsFactors = FALSE)
  }
  for (k in seq_len(70L)) memory$write_run_diagnostics(rows(k))
  testthat::expect_identical(memory$diagnostics(), do.call(rbind, lapply(seq_len(70L), rows)))
})
testthat::test_that("both event handlers keep every row and its order across two forced buffer growths", {
  ledgr_test_claim("LCL-0715", block = "LTB-0715", rule = "contract-execution-event-staging", kind = "negative")
  n <- 10L
  memory <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("growth-memory"), .event_initial_capacity = 2L)
  memory$init_buffers(n)
  for (i in seq_len(n)) testthat::expect_true(memory$buffer_event(publication_event("growth-memory", i)))
  expected <- do.call(rbind, lapply(seq_len(n), function(i) publication_event("growth-memory", i)$row))
  got <- memory$events()
  testthat::expect_s3_class(got, "ledgr_memory_events")
  for (name in names(expected)) testthat::expect_identical(got[[name]], expected[[name]], info = name)
  # One store holds both runs below.
  con <- publication_store(c("growth-durable", "growth-fills"))
  durable <- publication_durable(con, "growth-durable", .event_initial_capacity = 2L)
  durable$init_buffers(n)
  for (i in seq_len(n)) testthat::expect_true(durable$buffer_event(publication_event("growth-durable", i)))
  # The durable handler counts every buffered row until its flush.
  testthat::expect_identical(durable$pending_event_count(), n)
  durable$flush_pending()
  testthat::expect_identical(durable$pending_event_count(), 0L)
  got <- DBI::dbGetQuery(con, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list("growth-durable"))
  expected <- do.call(rbind, lapply(seq_len(n), function(i) publication_event("growth-durable", i)$row))
  for (name in names(expected)) testthat::expect_identical(got[[name]], expected[[name]], info = name)
  # The fill path: each fill published as its one-row block and flushed at
  # its pulse's end grows the buffer twice (five fills from capacity 2); the
  # store holds every column of every block.
  durable <- publication_durable(con, "growth-fills", .event_initial_capacity = 2L)
  durable$init_buffers(5L)
  blocks <- lapply(seq_len(5L), function(i) {
    f <- ledgr_test_next_open_fill(desired_qty_delta = i, next_bar = list(instrument_id = sprintf("inst-%02d", i),
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + i, open = 100 + i), commission_fixed = i / 100)
    block <- durable$write_fill_events(f$fill, f$i, f$instrument_id, i)
    durable$flush_pulse_events()
    block$ts_utc <- .POSIXct(block$ts_utc, tz = "UTC")
    as.data.frame(block[ledgr:::ledgr_output_event_columns], stringsAsFactors = FALSE)
  })
  durable$flush_pending()
  got <- DBI::dbGetQuery(con, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list("growth-fills"))
  # A block's time columns are epoch seconds and the store's are times:
  # compared as canonical text.
  expected <- do.call(rbind, blocks)
  testthat::expect_identical(ledgr_test_canonical(got, names(expected)), ledgr_test_canonical(expected, names(expected)))
})
testthat::test_that("the store refuses a second event with a run's event sequence and keeps no row of it", {
  ledgr_test_claim("LCL-0716", block = "LTB-0716", rule = "contract-execution-event-staging", kind = "negative")
  # A durable handler publishing one FILL of event_seq 1 under `event_id`,
  # as dev/test_cut/pin_refusals/fold-publication.R publishes it in the pin.
  con <- publication_store("unique-seq")
  publish <- function(event_id) {
    handler <- publication_durable(con, "unique-seq")
    row <- ledgr:::ledgr_accounting_rows(event_id = event_id, run_id = "unique-seq",
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 1, event_type = "FILL", instrument_id = "AAA", side = "BUY",
      qty = 1, price = 100, fee = 0, event_seq = 1L, cash_delta = -100, position_delta = 1)
    handler$init_buffers(1L)
    handler$buffer_event(structure(list(status = "WROTE", row = row, cash_delta = -100, position_delta = 1),
                                   class = "ledgr_ledger_write_result"))
    handler$flush_pending()
  }
  stored <- function() {
    DBI::dbGetQuery(con, "SELECT event_id FROM ledger_events WHERE run_id = ?",
                                       params = list("unique-seq"))$event_id
  }
  publish("unique-seq_first")
  # The same event again, and a new event repeating its event_seq: the store's
  # own constraints refuse them. The message is the database engine's, not a
  # ledgr literal, so only its class is asserted.
  testthat::expect_error(publish("unique-seq_first"), class = "duckdb_error")
  testthat::expect_error(publish("unique-seq_second"), class = "duckdb_error")
  testthat::expect_identical(stored(), "unique-seq_first")
})
testthat::test_that("an exception diagnostic after a rolled-back pulse continues the durable diagnostic sequence", {
  ledgr_test_claim("LCL-0138", block = "LTB-0717", rule = "contract-execution-fold-core", kind = "negative")
  run_id <- "diagnostic-sequence"
  con <- publication_store(run_id)
  row <- function(seq, ts, stage, outcome, reason) {
    ledgr:::ledgr_availability_diagnostic_row(run_id = run_id, diagnostic_seq = seq, ts_utc = as.POSIXct(ts, tz = "UTC"),
                                              stage = stage, outcome = outcome, reason_code = reason)
  }
  DBI::dbAppendTable(con, "run_diagnostics", do.call(rbind, lapply(1:7, function(i) {
    row(i, "2020-01-01", "context", "passed", paste0("existing", i))
  })))
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_duckdb(con = con, run_id = run_id,
    run_wall_start = as.POSIXct("2020-01-01", tz = "UTC")))
  # A pulse's diagnostic rolled back with its transaction after the handler
  # counted it; the exception row must continue from the seven stored rows.
  testthat::expect_error(DBI::dbWithTransaction(con, {
    handler$write_run_diagnostics(row(20L, "2020-01-02", "decision", "recorded", "rolled_back"))
    stop("roll back staged pulse", call. = FALSE)
  }), "roll back staged pulse")
  handler$write_exception_diagnostic(row(1L, "2020-01-02", "accounting", "error", "fold_exception"))
  stored <- DBI::dbGetQuery(con, "SELECT diagnostic_seq, reason_code FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq",
                            params = list(run_id))
  testthat::expect_identical(stored$diagnostic_seq, 1:8)
  testthat::expect_identical(stored$reason_code, c(paste0("existing", 1:7), "fold_exception"))
})
# A 70-instrument durable run (about 2 s): review.
# ledgr-test-profile: review
testthat::test_that("a run whose mark record grows several times publishes the pin's stale-mark rows and equity", {
  ledgr_test_claim("LCL-0718", block = "LTB-0718", rule = "contract-execution-fold-core", kind = "reference",
                   faults = "record_lost_at_growth")
  run <- ledgr_test_store_run(publication_many_gaps, c(run_diagnostics = "diagnostic_seq", equity_curve = "ts_utc"))
  testthat::expect_null(run$condition)
  testthat::expect_identical(ledgr_test_invariant_violations(run$checked, publication_many_gaps$opening_cash), character())
  diagnostics <- run$run_diagnostics
  marks <- ledgr_test_frozen("fold-publication", "many-gaps-mark-rows.csv")
  testthat::expect_identical(ledgr_test_canonical(diagnostics[diagnostics$stage %in% c("valuation", "risk"), ], names(marks)), marks)
  frozen <- ledgr_test_frozen("fold-publication", "many-gaps-equity-curve.csv")
  testthat::expect_identical(ledgr_test_canonical(run$equity_curve, names(frozen)), frozen)
})
# The s3_many_gaps run twice more, the second with every bar after the cutoff
# halved (two 70-instrument runs, about 4 s): review.
# ledgr-test-profile: review
testthat::test_that("halving later bars leaves the earlier decisions, fills, ledger and equity of the many-gaps run unchanged", {
  ledgr_test_claim("LCL-0725", block = "LTB-0725", rule = "contract-execution-decision-and-fill-contexts",
                   kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("many_gaps", as.POSIXct("2020-01-10 16:00:00", tz = "UTC"),
                                                             def = publication_many_gaps), character())
})
# Two one-candidate sweeps on their own corporate-action snapshots: review.
# Both candidates refuse and keep no run, so neither shared checker applies.
# ledgr-test-profile: review
testthat::test_that("the retaining handler's room counts the opening row and refuses the first event beyond it", {
  ledgr_test_claim("LCL-0719", block = "LTB-0719", rule = "contract-execution-event-staging", kind = "negative",
                   faults = c("capacity_check_dropped", "room_without_entry"))
  # The pin's capacity workloads (dev/lean_core/parity/loop_workloads_slice4.R):
  # A alone on three daily sessions from 2020-01-01, an opening of 10 at basis
  # 28, and `n` dividends of A entitled on day 1. Its room is the opening row
  # and three more events.
  at <- function(k) as.POSIXct(paste(as.Date("2020-01-01") + k - 1L, "16:00:00"), tz = "UTC")
  sweep <- function(name, n, strategy) {
    acts <- do.call(rbind, lapply(seq_len(n), function(k) {
      data.frame(fact_id = paste0("d", k),
      subtype = "ordinary_cash_dividend", parent_instrument_id = "A", entitlement_time = at(1L), effective_time = at(2L),
      knowledge_time = at(1L) - 3600, complete = TRUE, refusal_reason = NA_character_, provenance_tier = "snapshot_bound",
      gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE, recipient_identity_validated = FALSE,
      recipient_quantity_validated = FALSE, source = "s4", stringsAsFactors = FALSE)
    }))
    bars <- data.frame(ts_utc = at(1:3), instrument_id = "A", open = 30 + 1:3, high = 31 + 1:3, low = 29 + 1:3,
                       close = 30 + 1:3, volume = 1000)
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "A"),
      facts = ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(acts)), price_basis = "split_adjusted",
      db_path = ledgr_test_fresh_path(name), snapshot_id = name)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
      opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 10), cost_basis = c(A = 28)))
    out <- as.data.frame(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L))), seed = 17L,
                                            workers = 1L))
    data.frame(workload = name, candidate_id = out$candidate_id, status = out$status, error_class = out$error_class,
               error_msg = out$error_msg, stringsAsFactors = FALSE)
  }
  frozen <- ledgr_test_frozen("fold-publication", "capacity-sweeps.csv")
  # Twelve dividends exceed the room at their append, before any strategy call.
  block <- sweep("s4_capacity_block", 12L, function(ctx, params) stop("strategy reached after a refused append"))
  # Three fill the room exactly: the day-1 strategy call is reached (the
  # pin's prefix reads), and the day-1 fill exceeds the room when committed.
  calls <- new.env(parent = emptyenv())
  calls$ts <- character()
  call_strategy <- ledgr:::ledgr_call_strategy_fn
  testthat::local_mocked_bindings(ledgr_call_strategy_fn = function(fn, ctx, params = list(), signature = NULL) {
    calls$ts <- c(calls$ts, unclass(ctx)$ts_utc)
    call_strategy(fn, ctx, params, signature)
  }, .package = "ledgr")
  fill <- sweep("s4_capacity_fill", 3L, function(ctx, params) {
    targets <- ctx$hold()
    if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) targets[["A"]] <- 12
    targets
  })
  testthat::expect_identical(rbind(block, fill), frozen)
  prefix <- ledgr_test_frozen("fold-publication", "capacity-fill-prefix-reads.csv")
  testthat::expect_identical(calls$ts, prefix$ts_utc)
})
# A durable run and a one-candidate sweep, each failing in its terminal
# transfer: review.
# ledgr-test-profile: review
testthat::test_that("a raising handler leg method reaches the caller and nothing of the run is kept", {
  ledgr_test_claim("LCL-0551", block = "LTB-0720", rule = "contract-execution-fold-core", kind = "negative",
                   faults = c("leg_error_replaced", "leg_rollback_skipped"))
  bars <- ledgr_test_wave_bars(c(Q1 = 20, Q2 = 30), 8L, drift = 0.02)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = ledgr_test_fresh_path("leg_failure"), snapshot_id = "leg_failure")
  path <- snapshot$db_path
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    targets[["Q1"]] <- 5
    targets[["Q2"]] <- if (ctx$ts_utc >= "2021-01-07") 3 else 0
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e4), cost_model = ledgr::ledgr_cost_zero())
  # The durable handler raises after its rows reached the store inside the
  # transaction; the memory handler raises in its accounting fact.
  seen <- new.env(parent = emptyenv())
  inner <- ledgr:::ledgr_output_handler
  testthat::local_mocked_bindings(ledgr_output_handler = function(sink, ...) {
    handler <- inner(sink, ...)
    if (inherits(sink, "ledgr_output_sink_duckdb")) {
      write <- handler$write_fill_events
      handler$write_fill_events <- function(...) {
        write(...)
        handler$flush_pulse_events()
        seen$pending <- handler$pending_event_count()
        if (seen$pending > 0L) handler$flush_pending()
        rlang::abort("injected leg failure", class = "ledgr_test_leg_failure")
      }
    }
    if (inherits(sink, "ledgr_output_sink_memory")) {
      handler$record_accounting_fact <- function(...) rlang::abort("injected leg failure", class = "ledgr_test_leg_failure")
    }
    handler
  }, .package = "ledgr")
  err <- tryCatch(ledgr::ledgr_run(exp, run_id = "leg-failure"), error = identity)
  testthat::expect_identical(c(class(err)[[1L]], conditionMessage(err)), c("ledgr_test_leg_failure", "injected leg failure"))
  testthat::expect_gt(seen$pending, 0L)
  opened <- ledgr_test_open_duckdb(path)
  stored <- local({
    on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
    q <- function(sql) DBI::dbGetQuery(opened$con, sql, params = list("leg-failure"))
    list(run = q("SELECT status, error_msg FROM runs WHERE run_id = ?"),
         kept = c(q("SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ?")$n,
                  q("SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = ?")$n,
                  q("SELECT COUNT(*) AS n FROM run_completion WHERE run_id = ?")$n))
  })
  testthat::expect_identical(as.list(stored$run), list(status = "FAILED", error_msg = "injected leg failure"))
  testthat::expect_equal(stored$kept, c(0, 0, 0))
  sw <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L))), seed = 1L,
                           retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
  rows <- as.data.frame(sw)
  testthat::expect_identical(c(rows$status, rows$error_class, rows$error_msg),
                             c("FAILED", "ledgr_test_leg_failure", "injected leg failure"))
  testthat::expect_identical(c(nrow(as.data.frame(ledgr::ledgr_sweep_returns(sw))), nrow(as.data.frame(ledgr::ledgr_sweep_trades(sw)))),
                             c(0L, 0L))
})
# --- blocks with their own independent oracle ----------------------------------
# The pin has no record at handler, reader or certification level, so the
# blocks below keep their own oracle: hand arithmetic, the input rows, a
# literal, or the same run read two ways.
testthat::test_that("every fill publication path takes its cash and position deltas from the one computation", {
  ledgr_test_claim("LCL-0506", block = "LTB-0515", rule = "contract-execution-accounting-events", kind = "reference",
                   faults = "cost_columns_short")
  # Hand arithmetic on the resolved fill: a buy pays notional plus fee, a sell
  # receives notional less fee.
  oracle <- function(f) {
    q <- as.numeric(f$qty)
    p <- as.numeric(f$price)
    fee <- as.numeric(f$fee)
    if (identical(f$side, 1L)) list(cash_delta = -(q * p + fee), position_delta = q) else list(cash_delta = q * p - fee, position_delta = -q)
  }
  make_fills <- function() {
    bar <- function(id, day, open) list(instrument_id = id, ts_utc = sprintf("2020-01-0%dT00:00:00Z", day), open = open)
    list(buy = ledgr_test_next_open_fill(3, bar("AAA", 2L, 101.37), spread_bps = 7, commission_fixed = 1.25),
         sell = ledgr_test_next_open_fill(-2, bar("AAA", 3L, 99.11), spread_bps = 7, commission_fixed = 0.5),
         no_fee = ledgr_test_next_open_fill(4, bar("BBB", 4L, 50), spread_bps = 0, commission_fixed = 0))
  }
  fills <- make_fills()
  testthat::expect_identical(c(fills$buy$fill$side, fills$sell$fill$side), c(1L, -1L))
  testthat::expect_gt(fills$buy$fill$fee, 0)
  testthat::expect_identical(fills$no_fee$fill$fee, 0)
  for (name in names(fills)) {
    f <- fills[[name]]$fill
    testthat::expect_identical(ledgr:::ledgr_fill_publication_deltas(f$side, f$qty, f$price, f$fee), oracle(f), info = name)
  }
  # Both handlers publish the three fills and a zero-length no-op; the store
  # and the memory events are read back.
  publish <- function() {
    con <- publication_store("deltas-durable")
    durable <- publication_durable(con, "deltas-durable")
    memory <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("deltas-memory"))
    durable$init_buffers(8L)
    memory$init_buffers(8L)
    out <- list()
    for (k in seq_along(fills)) {
      f <- fills[[k]]
      out$durable[[k]] <- durable$write_fill_events(f$fill, f$i, f$instrument_id, k, use_transaction = FALSE)
      out$memory[[k]] <- memory$write_fill_events(f$fill, f$i, f$instrument_id, k, use_transaction = FALSE)
    }
    none <- fills[[1L]]
    out$none <- list(durable$write_fill_events(none$fill, integer(), none$instrument_id, 4L, use_transaction = FALSE),
                     memory$write_fill_events(none$fill, integer(), none$instrument_id, 4L, use_transaction = FALSE))
    durable$flush_pulse_events()
    durable$flush_pending()
    memory$flush_pulse_events()
    out$stored <- DBI::dbGetQuery(con, "SELECT cash_delta, position_delta, fee FROM ledger_events WHERE run_id = ? ORDER BY event_seq",
                                  params = list("deltas-durable"))
    out$events <- memory$typed_events()
    out
  }
  check <- function(out, shift) {
    for (k in seq_along(fills)) {
      want <- oracle(fills[[k]]$fill)
      want$cash_delta <- want$cash_delta + shift
      info <- names(fills)[[k]]
      for (res in list(out$durable[[k]], out$memory[[k]])) {
        testthat::expect_identical(res[c("status", "cash_delta", "position_delta")], c(list(status = "WROTE"), want), info = info)
      }
      testthat::expect_identical(as.list(out$stored[k, ]), c(want, list(fee = as.numeric(fills[[k]]$fill$fee))), info = info)
      testthat::expect_identical(list(cash_delta = out$events$cash_delta[[k]], position_delta = out$events$position_delta[[k]]),
                                 want, info = info)
    }
    for (res in out$none) testthat::expect_identical(res[c("status", "next_event_seq")], list(status = "NO_OP", next_event_seq = 4L))
    testthat::expect_identical(c(nrow(out$stored), length(out$events$cash_delta)), c(3L, 3L))
  }
  check(publish(), shift = 0)
  # Shift the one computation and its validation formula together: both
  # handlers publish the shifted effects and compute none of their own (the
  # three calls are the three fills' construction).
  original <- ledgr:::ledgr_fill_publication_deltas
  calls <- 0L
  shifted <- function(side, qty, fill_price, fee, count = TRUE) {
    if (isTRUE(count)) calls <<- calls + 1L
    out <- original(side, qty, fill_price, fee)
    out$cash_delta <- out$cash_delta + 1
    out
  }
  testthat::local_mocked_bindings(ledgr_fill_publication_deltas = shifted,
    .ledgr_fill_publication_formula = function(side, qty, fill_price, fee) shifted(side, qty, fill_price, fee, count = FALSE),
    .package = "ledgr")
  fills <- make_fills()
  testthat::expect_identical(calls, 3L)
  check(publish(), shift = 1)
  testthat::expect_identical(calls, 3L)
})
testthat::test_that("the memory summary reads the fold's equity record prefix with its values, UTC times and final equity", {
  ledgr_test_claim("LCL-0509", block = "LTB-0521", rule = "contract-execution-fold-core", kind = "reference")
  # 300 valued rows as the fold hands its equity record to the runner; the
  # expected curve is the same columns by hand (equity = cash + positions,
  # unrealized = positions - basis).
  n <- 300L
  k <- seq_len(n)
  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (k - 1L)
  cash <- 1000 + k / 7
  value <- 50 + sqrt(k)
  realized <- k / 3
  basis <- 40 + k / 11
  record <- function(...) {
    x <- lapply(list(...), as.numeric)
    ledgr:::ledgr_carrier_new(c(stats::setNames(x, c("ts", "cash", "positions_value", "realized_pnl", "cost_basis")),
                                list(n = length(x[[1L]]))), "equity", NA_integer_)
  }
  kernel <- ledgr:::ledgr_metric_kernel(context = ledgr::ledgr_metric_context(), pulses = ts)
  summary <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("equity-memory"))$inline_summary(
    run_id = "equity-memory", metric_kernel = kernel, equity = record(ts, cash, value, realized, basis))
  expected <- data.frame(run_id = "equity-memory", ts_utc = as.POSIXct(as.numeric(ts), origin = "1970-01-01", tz = "UTC"),
                         cash = cash, positions_value = value, equity = cash + value, realized_pnl = realized,
                         unrealized_pnl = value - basis, stringsAsFactors = FALSE)
  testthat::expect_identical(summary$equity, expected)
  testthat::expect_identical(attr(summary$equity$ts_utc, "tzone"), "UTC")
  testthat::expect_identical(summary$final_equity, expected$equity[[n]])
  # An empty record gives the empty curve and a missing final equity.
  empty <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("equity-empty"))$inline_summary(
    run_id = "equity-empty", metric_kernel = kernel, equity = record(numeric(), numeric(), numeric(), numeric(), numeric()))
  testthat::expect_identical(empty$equity, ledgr:::ledgr_empty_equity_curve())
  testthat::expect_identical(empty$final_equity, NA_real_)
})
testthat::test_that("the fills extraction returns the empty fills table for an empty run and every row on a borrowed connection", {
  ledgr_test_claim("LCL-1040", block = "LTB-1040", rule = "contract-result-fills-and-sweep-restoration", kind = "reference")
  test_con <- get_test_connection()
  on.exit(close_test_connection(test_con), add = TRUE)
  handle <- function(run_id) {
    ledgr:::new_ledgr_backtest(run_id = run_id, db_path = test_con$db_path,
                                                        config = list(data = list(snapshot_id = run_id)))
  }
  bt <- handle("empty")
  on.exit(close(bt), add = TRUE)
  empty <- ledgr::ledgr_run_fills(bt)
  testthat::expect_s3_class(empty, "tbl_df")
  testthat::expect_identical(empty, ledgr:::ledgr_empty_fills_table())
  # Six one-unit buys of TEST_A, read through the caller's own connection.
  DBI::dbAppendTable(test_con$con, "ledger_events", ledgr_test_complete_fill_rows(data.frame(
    event_id = sprintf("b%02d", 1:6), run_id = "borrowed", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 1:6,
    event_type = "FILL", instrument_id = "TEST_A", side = "BUY", qty = 1, price = 100, fee = 0, event_seq = 1:6,
    stringsAsFactors = FALSE)))
  borrowed <- handle("borrowed")
  on.exit(close(borrowed), add = TRUE)
  res <- ledgr:::ledgr_extract_fills_impl(borrowed, con = test_con$con)
  testthat::expect_s3_class(res, "tbl_df")
  testthat::expect_identical(res$event_seq, 1:6)
})
# The worker sink witnesses: a two-day snapshot with a gap (bars on days 1, 2
# and 4 of four sessions), a stale-zero refuse valuation policy and a fixed
# fee, swept over two candidates (qty 1 and 2) with seed 31. `observe` makes
# every memory-sink handler save its native surfaces (typed events,
# diagnostics, completion) to `dir` when its inline summary is asked for; with
# `corrupt` it first changes the first buffered event ID, which no public
# sweep column carries. The expression runs in this process and in workers.
publication_sink_experiment <- function(snapshot) {
  ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    target[["AAA"]] <- params$qty
    target
  }, opening = ledgr::ledgr_opening(cash = 100000), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"),
  cost_model = ledgr::ledgr_cost_fixed_fee(0.25))
}
publication_sink_grid <- function() ledgr::ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
publication_sink_observe <- function(dir, corrupt = FALSE) {
  substitute({
    .witness_ns <- asNamespace("ledgr")
    .witness_original <- get("ledgr_output_handler", envir = .witness_ns)
    .witness_observer <- function(sink, ...) {
      handler <- .witness_original(sink, ...)
      if (!inherits(sink, "ledgr_output_sink_memory")) return(handler)
      summarize <- handler$inline_summary
      handler$inline_summary <- function(...) {
        if (isTRUE(CORRUPT)) {
          buffer <- get("state", envir = environment(handler$events))$event_cols
          buffer$event_id[[1L]] <- "corrupted-in-worker"
        }
        saveRDS(list(pid = Sys.getpid(), events = handler$typed_events(), diagnostics = handler$diagnostics(),
                     completion = handler$completion()), file.path(DIR, paste0(sink$run_id, ".rds")))
        summarize(...)
      }
      handler
    }
    unlockBinding("ledgr_output_handler", .witness_ns)
    assign("ledgr_output_handler", .witness_observer, envir = .witness_ns)
    lockBinding("ledgr_output_handler", .witness_ns)
    TRUE
  }, list(DIR = dir, CORRUPT = corrupt))
}
# The in-process sweep under the observer, the handler restored after it.
publication_sink_local <- function(exp, dir) {
  ns <- asNamespace("ledgr")
  original <- get("ledgr_output_handler", envir = ns)
  eval(publication_sink_observe(dir), envir = new.env())
  on.exit({
    unlockBinding("ledgr_output_handler", ns)
    assign("ledgr_output_handler", original, envir = ns)
    lockBinding("ledgr_output_handler", ns)
  }, add = TRUE)
  ledgr::ledgr_sweep(exp, publication_sink_grid(), seed = 31L)
}
publication_sink_read <- function(dir) {
  files <- sort(list.files(dir, pattern = "[.]rds$", full.names = TRUE))
  stats::setNames(lapply(files, readRDS), sub("[.]rds$", "", basename(files)))
}
publication_sink_dir <- function(prefix, envir = parent.frame()) {
  dir <- tempfile(prefix)
  dir.create(dir)
  withr::defer(unlink(dir, recursive = TRUE), envir = envir)
  dir
}
# Starts worker processes: review.
# ledgr-test-profile: review
testthat::test_that("a worker-executed memory sink delivers the same native events, diagnostics and completion as in process", {
  ledgr_test_claim("LCL-0510", block = "LTB-0519", rule = "contract-execution-event-staging", kind = "invariant",
                   faults = c("affected_contribution_dropped", "stop_affected_unspecified", "write_in_loop",
                              "zv_valued_prefix_reported", "resolved_fees_ignored"))
  testthat::skip_on_covr()
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  snapshot <- availability_runtime_fixture(days = 4L, bar_days = c(1L, 2L, 4L))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- publication_sink_experiment(snapshot)
  dirs <- list(local = publication_sink_dir("sink-local-"), worker = publication_sink_dir("sink-worker-"),
               bad = publication_sink_dir("sink-corrupt-"))
  # The workers load ledgr and then install the observer.
  parallel <- function(dir, corrupt = FALSE) {
    load <- ledgr:::ledgr_parallel_ledgr_load_expr
    observer <- publication_sink_observe(dir, corrupt)
    testthat::with_mocked_bindings(ledgr::ledgr_sweep(exp, publication_sink_grid(), seed = 31L, workers = 2L),
      ledgr_parallel_ledgr_load_expr = function(source_path) {
        bquote({
        .(load(source_path))
        .(observer)
      })
      }, .package = "ledgr")
  }
  sequential <- publication_sink_local(exp, dirs$local)
  par <- parallel(dirs$worker)
  corrupted <- parallel(dirs$bad, corrupt = TRUE)
  got <- lapply(dirs, publication_sink_read)
  for (d in got) testthat::expect_identical(names(d), c("one", "two"))
  testthat::expect_true(all(vapply(got$local, `[[`, 1L, "pid") == Sys.getpid()))
  testthat::expect_true(all(vapply(got$worker, `[[`, 1L, "pid") != Sys.getpid()))
  # The inputs exercise nonzero fills, retained diagnostics and completion.
  testthat::expect_identical(sequential$status, c("INCOMPLETE", "INCOMPLETE"))
  for (id in c("one", "two")) {
    local <- got$local[[id]]
    testthat::expect_s3_class(local$events, "ledgr_memory_events")
    testthat::expect_gt(sum(local$events$event_type == "FILL"), 0L)
    testthat::expect_gt(nrow(local$diagnostics), 0L)
    testthat::expect_false(is.null(local$completion))
    worker <- got$worker[[id]]
    testthat::expect_identical(worker$events, local$events, info = id)
    testthat::expect_identical(names(worker$events), ledgr:::ledgr_accounting_event_columns(), info = id)
    testthat::expect_identical(worker$diagnostics, local$diagnostics, info = id)
    testthat::expect_identical(worker$completion, local$completion, info = id)
    # The corrupted event ID changes the native events only.
    bad <- got$bad[[id]]
    testthat::expect_identical(bad$events$event_id[[1L]], "corrupted-in-worker", info = id)
    testthat::expect_false(identical(bad$events, local$events), info = id)
    testthat::expect_identical(bad$completion, local$completion, info = id)
  }
  testthat::expect_identical(list(par$status, par$completion_json), list(sequential$status, sequential$completion_json))
  testthat::expect_identical(list(corrupted$status, corrupted$completion_json, corrupted$final_equity),
                             list(sequential$status, sequential$completion_json, sequential$final_equity))
})
# One two-candidate sweep and two durable runs: review.
# ledgr-test-profile: review
testthat::test_that("a committed run's ledger and the same candidate's native memory events agree on every event", {
  ledgr_test_claim("LCL-0511", block = "LTB-0520", rule = "contract-execution-fold-core", kind = "invariant",
                   faults = c("drop_hold", "targets_wrong_refusal"))
  snapshot <- availability_runtime_fixture(days = 4L, bar_days = c(1L, 2L, 4L))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- publication_sink_experiment(snapshot)
  dir <- publication_sink_dir("sink-cross-")
  sweep <- publication_sink_local(exp, dir)
  native <- publication_sink_read(dir)
  for (id in c("one", "two")) {
    candidate <- sweep[sweep$candidate_id == id, , drop = FALSE]
    bt <- ledgr::ledgr_run(exp, params = candidate$params[[1L]], run_id = paste0("cross-sink-", id),
                           seed = candidate$execution_seed[[1L]])
    ledger <- as.data.frame(ledgr::ledgr_results(bt, "ledger"))
    close(bt)
    events <- native[[id]]$events
    testthat::expect_gt(sum(ledger$event_type == "FILL"), 0L)
    testthat::expect_identical(nrow(events), nrow(ledger), info = id)
    for (column in setdiff(ledgr:::ledgr_accounting_event_columns(), c("event_id", "run_id", "ts_utc", "mark_source_ts_utc"))) {
      testthat::expect_identical(events[[column]], ledger[[column]], info = paste(id, column))
    }
    for (column in c("ts_utc", "mark_source_ts_utc")) {
      testthat::expect_identical(as.numeric(events[[column]]), as.numeric(as.POSIXct(ledger[[column]], tz = "UTC")),
                                 info = paste(id, column))
    }
  }
})
# Two four-bar durable runs, the second with every cell's certification
# forced off; then store tampering on their own store: review.
# ledgr-test-profile: review
testthat::test_that("the one decoder owns the logical trace, bounded reads and summaries, and refuses corrupt evidence", {
  ledgr_test_claim("LCL-0543", block = "LTB-0554", rule = "contract-result-read-surfaces", kind = "negative",
                   faults = c("hold_position", "drop_hold", "sizing_skip_recorded"))
  bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3, instrument_id = "AAA", open = 10:13,
                     high = 11:14, low = 9:12, close = 10:13, volume = 1000)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  experiment <- function(snapshot) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      calls$n <- calls$n + 1L
      if (ctx$ts_utc == "2020-01-01T00:00:00Z") c(AAA = 1) else ctx$hold()
    }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  }
  snapshot <- ledgr::ledgr_snapshot_from_df(bars)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(experiment(snapshot), run_id = "decoder-boundary")
  on.exit(close(bt), add = TRUE)
  # The same run with every cell uncertified, so every row is physical.
  marks_clean <- ledgr:::ledgr_marks_clean
  certified <- 0L
  bt_explicit <- testthat::with_mocked_bindings(
    ledgr::ledgr_run(experiment(snapshot), run_id = "decoder-all-explicit"),
    ledgr_marks_clean = function(...) {
      certified <<- certified + 1L
      clean <- marks_clean(...)
      clean[] <- FALSE
      clean
    }, .package = "ledgr")
  on.exit(close(bt_explicit), add = TRUE)
  testthat::expect_gt(certified, 0L)
  calls_after_run <- calls$n
  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  q <- function(sql, ...) DBI::dbGetQuery(opened$con, sql, params = list(...))
  # The decoded trace of the compact run equals the all-physical run's rows
  # (an absent sizing reason stored empty reads as missing).
  physical <- q("SELECT * FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq", bt_explicit$run_id)
  physical$reasons[physical$stage == "sizing" & !nzchar(physical$reasons)] <- NA_character_
  physical$run_id <- bt$run_id
  decoded <- ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  testthat::expect_identical(as.data.frame(decoded), physical)
  compact <- q("SELECT * FROM run_diagnostic_implicit WHERE run_id = ? ORDER BY decision_seq", bt$run_id)
  testthat::expect_gt(nrow(compact), 0L)
  testthat::expect_lt(q("SELECT COUNT(*) AS n FROM run_diagnostics WHERE run_id = ?", bt$run_id)$n[[1L]], nrow(decoded))
  sizing <- ledgr:::ledgr_run_sizing_summary(bt, con = opened$con)
  testthat::expect_identical(list(sizing$available, sizing$raw_intent_unavailable, sizing$unavailable_decisions),
                             list(FALSE, TRUE, 4L))
  testthat::expect_identical(ledgr:::ledgr_diagnostic_flag_counts(opened$con, bt$run_id)$decisions[[1L]],
                             as.integer(sum(decoded$stage == "decision")))
  # A memory sink allocates no durable implicit buffer.
  memory <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("no-implicit-buffer"))
  testthat::expect_no_error(testthat::with_mocked_bindings(
    ledgr:::ledgr_columnar_diagnostic_writer(run_id = "no-implicit-buffer", output_handler = memory),
    ledgr_diagnostic_implicit_columns = function(...) stop("memory sink allocated a durable implicit buffer"), .package = "ledgr"))
  # A bounded read validates the full stored state once, returns the logical
  # subset and calls no strategy.
  first <- decoded$ts_utc[decoded$stage == "decision"][[1L]]
  coverage <- ledgr:::ledgr_diagnostic_require_coverage
  validated <- 0L
  bounded <- testthat::with_mocked_bindings(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id, instrument_id = "AAA", explain_ts_utc = first),
    ledgr_diagnostic_require_coverage = function(con, run_ids) {
      validated <<- validated + 1L
      coverage(con, run_ids)
    }, .package = "ledgr")
  testthat::expect_identical(validated, 1L)
  testthat::expect_identical(bounded, decoded[decoded$instrument_id == "AAA" & ((decoded$stage == "decision" & decoded$ts_utc == first) |
    (decoded$stage == "execution" & decoded$decision_ts_utc == first)), , drop = FALSE])
  testthat::expect_identical(calls$n, calls_after_run)
  # A mutated or missing stored summary refuses; so do a mutated and a
  # deleted implicit pair while the trace is intact.
  corrupt <- function(expr) testthat::expect_error(expr, class = "ledgr_diagnostic_corrupt")
  summary_row <- q("SELECT * FROM run_diagnostic_summary WHERE run_id = ?", bt$run_id)
  DBI::dbExecute(opened$con, "UPDATE run_diagnostic_summary SET decisions = decisions + 1 WHERE run_id = ?", params = list(bt$run_id))
  corrupt(ledgr:::ledgr_diagnostic_flag_counts(opened$con, bt$run_id))
  corrupt(ledgr:::ledgr_run_sizing_summary(bt, con = opened$con))
  DBI::dbExecute(opened$con, "DELETE FROM run_diagnostic_summary WHERE run_id = ?", params = list(bt$run_id))
  corrupt(ledgr:::ledgr_diagnostic_flag_counts(opened$con, bt$run_id))
  ledgr:::ledgr_store_append(opened$con, "run_diagnostic_summary", summary_row)
  pair <- compact[1L, , drop = FALSE]
  DBI::dbExecute(opened$con, "UPDATE run_diagnostic_implicit SET target = target + 1 WHERE run_id = ? AND decision_seq = ?",
                 params = list(bt$run_id, pair$decision_seq[[1L]]))
  corrupt(ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id))
  DBI::dbExecute(opened$con, "UPDATE run_diagnostic_implicit SET target = ? WHERE run_id = ? AND decision_seq = ?",
                 params = list(pair$target[[1L]], bt$run_id, pair$decision_seq[[1L]]))
  DBI::dbExecute(opened$con, "DELETE FROM run_diagnostic_implicit WHERE run_id = ? AND decision_seq = ?",
                 params = list(bt$run_id, pair$decision_seq[[1L]]))
  corrupt(ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id))
})
# A three-bar durable run whose strategy and writer are observed: review.
# ledgr-test-profile: review
testthat::test_that("a decision cell is certified clean only on an exact current-close mark, after P2 and before expansion", {
  ledgr_test_claim("LCL-0545", block = "LTB-0556", rule = "contract-persistence-fold-evidence", kind = "negative",
                   faults = "clean_rule_ignores_marks")
  # Clean needs a current-close mark of age exactly 0, the plain reason and no
  # risk row; age 1e-12, a missing age, mark or close are not clean.
  cell <- list(mark = 10, source = "current_close", age = 0L, reason = "decision_recorded", reasons = "decision_recorded")
  clean <- function(x) ledgr:::ledgr_marks_clean(x, 10, "AAA", character())
  testthat::expect_true(clean(cell))
  testthat::expect_false(clean(utils::modifyList(cell, list(age = 0 + 1e-12))))
  testthat::expect_false(clean(utils::modifyList(cell, list(age = NA_integer_))))
  testthat::expect_false(clean(utils::modifyList(cell, list(mark = NA_real_))))
  testthat::expect_identical(ledgr:::ledgr_marks_clean(NULL, c(10, NA_real_), c("AAA", "BBB"), character()), c(TRUE, FALSE))
  # Order: every certification follows its pulse's strategy call and precedes
  # the first diagnostic expansion, one per pulse.
  bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2, instrument_id = "AAA",
                     open = c(10, 999, 12), high = c(11, 1000, 13), low = c(9, 998, 11), close = c(10, 999, 12), volume = 1000)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$p2 <- FALSE
  seen$events <- character()
  marks_clean <- ledgr:::ledgr_marks_clean
  writer <- ledgr:::ledgr_fold_diagnostic_writer
  record <- function(f) {
    force(f)
    function(...) {
      seen$events <- c(seen$events, "expanded")
      f(...)
    }
  }
  testthat::local_mocked_bindings(
    ledgr_marks_clean = function(...) {
      testthat::expect_true(seen$p2)
      seen$events <- c(seen$events, "certified")
      marks_clean(...)
    },
    ledgr_fold_diagnostic_writer = function(...) {
      w <- writer(...)
      w$append_block <- record(w$append_block)
      w$append_implicit <- record(w$append_implicit)
      w
    }, .package = "ledgr")
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    # P2 sees the current pulse, never the distinctive next bar.
    if (identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) testthat::expect_identical(unname(ctx$close), 10)
    seen$p2 <- TRUE
    ctx$hold()
  }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero()), run_id = "certify-before-expand")
  on.exit(close(bt), add = TRUE)
  certified <- which(seen$events == "certified")
  expanded <- which(seen$events == "expanded")
  testthat::expect_gt(length(expanded), 0L)
  testthat::expect_identical(length(certified), 3L)
  testthat::expect_lt(max(certified), min(expanded))
})
