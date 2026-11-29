# ledgr-test-file-profile: review
testthat::test_that("[LTB-0554] logical diagnostics own every production read", {
  bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
    instrument_id = "AAA",
    open = 10:13,
    high = 11:14,
    low = 9:12,
    close = 10:13,
    volume = 1000
  )
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    if (ctx$ts_utc == "2020-01-01T00:00:00Z") c(AAA = 1) else ctx$hold()
  }
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(
    ledgr_experiment(
      snapshot,
      strategy,
      opening = ledgr_opening(cash = 1000),
      cost_model = ledgr_cost_zero()
    ),
    run_id = "decoder-boundary"
  )
  on.exit(close(bt), add = TRUE)
  # LDG-3291 row R024 (seam seed v3 Section 7.1, S1): the fold certifies a
  # decision cell and its fill through ledgr_marks_clean() (P4); the mock
  # returns the real result with every element FALSE, so every decision cell
  # and fill is explicit. The old ledgr_diagnostic_clean_fill/_hold mocks go
  # with the old fold. The block asserts its mock ran.
  original_marks_clean <- ledgr:::ledgr_marks_clean
  marks_clean_calls <- 0L
  testthat::local_mocked_bindings(
    ledgr_marks_clean = function(...) {
      marks_clean_calls <<- marks_clean_calls + 1L
      clean <- original_marks_clean(...)
      clean[] <- FALSE
      clean
    },
    .package = "ledgr"
  )
  bt_explicit <- ledgr_run(
    ledgr_experiment(
      snapshot,
      strategy,
      opening = ledgr_opening(cash = 1000),
      cost_model = ledgr_cost_zero()
    ),
    run_id = "decoder-all-explicit"
  )
  on.exit(close(bt_explicit), add = TRUE)
  testthat::expect_gt(marks_clean_calls, 0L)
  calls_after_run <- calls$n

  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  physical <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq",
    params = list(bt_explicit$run_id)
  )
  absent <- physical$stage == "sizing" & !nzchar(physical$reasons)
  physical$reasons[absent] <- NA_character_
  decoded <- ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  physical$run_id <- bt$run_id
  testthat::expect_identical(as.data.frame(decoded), physical)
  compact <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM run_diagnostic_implicit WHERE run_id = ? ORDER BY decision_seq",
    params = list(bt$run_id)
  )
  testthat::expect_gt(nrow(compact), 0L)
  testthat::expect_lt(
    DBI::dbGetQuery(opened$con,
      "SELECT COUNT(*) AS n FROM run_diagnostics WHERE run_id = ?",
      params = list(bt$run_id))$n[[1L]],
    nrow(decoded)
  )
  sizing <- ledgr:::ledgr_run_sizing_summary(bt, con = opened$con)
  testthat::expect_false(sizing$available)
  testthat::expect_true(sizing$raw_intent_unavailable)
  testthat::expect_identical(sizing$unavailable_decisions, 4L)
  compact_flags <- ledgr:::ledgr_diagnostic_flag_counts(opened$con, bt$run_id)
  testthat::expect_identical(compact_flags$decisions[[1L]],
                             as.integer(sum(decoded$stage == "decision")))
  testthat::expect_no_error(testthat::with_mocked_bindings(
    ledgr:::ledgr_diagnostic_summary_from_store(opened$con, bt$run_id),
    ledgr_diagnostic_decode = function(...) {
      stop("terminal summary materialized the full logical trace")
    },
    .package = "ledgr"
  ))
  # Store-wide summaries consume the persisted, hashed summary rather than
  # re-decoding or re-validating a trace whose size grows with the run.
  testthat::expect_no_error(testthat::with_mocked_bindings(
    {
      ledgr:::ledgr_diagnostic_flag_counts(opened$con, bt$run_id)
      ledgr:::ledgr_run_sizing_summary(bt, con = opened$con)
      ledgr:::ledgr_run_completion_info_many(opened$con, bt$run_id)
    },
    ledgr_diagnostic_require_coverage = function(...) {
      stop("store-wide summary revalidated the logical trace")
    },
    ledgr_diagnostic_decode = function(...) {
      stop("store-wide summary decoded the logical trace")
    },
    .package = "ledgr"
  ))

  # Sweep folds use a memory sink. They must not allocate the durable
  # implicit-row buffer at construction.
  memory_handler <- ledgr:::ledgr_output_handler(
    ledgr:::ledgr_output_sink_memory("no-implicit-buffer")
  )
  testthat::expect_no_error(testthat::with_mocked_bindings(
    ledgr:::ledgr_columnar_diagnostic_writer(
      run_id = "no-implicit-buffer",
      output_handler = memory_handler
    ),
    ledgr_diagnostic_implicit_columns = function(...) {
      stop("memory sink allocated a durable implicit buffer")
    },
    .package = "ledgr"
  ))

  first_decision <- decoded$ts_utc[decoded$stage == "decision"][[1L]]
  coverage_call <- new.env(parent = emptyenv())
  original_coverage <- ledgr:::ledgr_diagnostic_require_coverage
  bounded <- testthat::with_mocked_bindings(
    ledgr:::ledgr_diagnostic_decode(
      opened$con,
      bt$run_id,
      instrument_id = "AAA",
      explain_ts_utc = first_decision
    ),
    ledgr_diagnostic_require_coverage = function(con, run_ids) {
      coverage_call$calls <- as.integer(coverage_call$calls %||% 0L) + 1L
      original_coverage(con, run_ids)
    },
    .package = "ledgr"
  )
  # The reader query remains bounded, while integrity validation is one full
  # stored-state check shared by this handle. A filtered first check could not
  # authorize the later full diagnostic read from the same cache entry.
  testthat::expect_identical(coverage_call$calls, 1L)
  expected <- decoded[
    decoded$instrument_id == "AAA" &
      ((decoded$stage == "decision" & decoded$ts_utc == first_decision) |
         (decoded$stage == "execution" & decoded$decision_ts_utc == first_decision)),
    ,
    drop = FALSE
  ]
  testthat::expect_identical(bounded, expected)
  testthat::expect_identical(calls$n, calls_after_run)

  # Stored summaries are derived evidence, not a second authority: missing
  # or mutated rows refuse even while the logical trace remains intact.
  summary_row <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM run_diagnostic_summary WHERE run_id = ?",
    params = list(bt$run_id)
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_summary SET decisions = decisions + 1 WHERE run_id = ?",
    params = list(bt$run_id)
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_flag_counts(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )
  testthat::expect_error(
    ledgr:::ledgr_run_sizing_summary(bt, con = opened$con),
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    "DELETE FROM run_diagnostic_summary WHERE run_id = ?",
    params = list(bt$run_id)
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_flag_counts(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )
  ledgr:::ledgr_store_append(opened$con, "run_diagnostic_summary", summary_row)

  # Coverage and association evidence fail closed. A value mutation breaks
  # the exact clean-pair relation; deleting a pair leaves sequence holes.
  first <- compact[1L, , drop = FALSE]
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET target = target + 1 WHERE run_id = ? AND decision_seq = ?",
    params = list(bt$run_id, first$decision_seq[[1L]])
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET target = ? WHERE run_id = ? AND decision_seq = ?",
    params = list(first$target[[1L]], bt$run_id, first$decision_seq[[1L]])
  )
  DBI::dbExecute(
    opened$con,
    "DELETE FROM run_diagnostic_implicit WHERE run_id = ? AND decision_seq = ?",
    params = list(bt$run_id, first$decision_seq[[1L]])
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )
  ledgr:::ledgr_store_append(opened$con, "run_diagnostic_implicit", first)

  r_files <- list.files(
    testthat::test_path("..", "..", "R"),
    pattern = "[.]R$",
    full.names = TRUE
  )
  hits <- vapply(r_files, function(path) {
    any(grepl("run_diagnostics", readLines(path, warn = FALSE), fixed = TRUE))
  }, logical(1))
  readers <- sort(basename(r_files[hits]), method = "radix")
  # Row R024 (Cut 28 gate): the census is the post-switch file list; the fold
  # engine's diagnostic writes moved from fold-engine.R to fold-loop.R.
  testthat::expect_identical(
    readers,
    sort(c(
      "availability-diagnostic-writer.R", "availability-results.R",
      "db-schema-current.R",
      "diagnostic-codec.R", "diagnostic-decoder.R",
      "fold-loop.R", "output-handler.R",
      "run-resume.R"
    ), method = "radix")
  )
})

testthat::test_that("[LTB-0556] implicit certification is exact and missing-safe", {
  # LDG-3291 row R025, direct half (seam seed v3 Section 7.1; LR-23): the
  # certification rule is ledgr_marks_clean(), called with decision-cell
  # fields built here (ledgr_fold_diagnostic_segment() and
  # ledgr_diagnostic_clean_fill() are deleted with the old fold). A cell is
  # clean only on a current-close mark of age exactly 0 with the plain
  # decision reason and no risk row; the exact (1e-12) and missing controls
  # stay.
  cell <- list(mark = 10, source = "current_close", age = 0L,
               reason = "decision_recorded", reasons = "decision_recorded")
  testthat::expect_true(ledgr:::ledgr_marks_clean(cell, 10, "AAA", character()))
  changed <- cell
  changed$age <- 0 + 1e-12
  testthat::expect_false(ledgr:::ledgr_marks_clean(changed, 10, "AAA", character()))
  missing <- cell
  missing$age <- NA_integer_
  testthat::expect_false(ledgr:::ledgr_marks_clean(missing, 10, "AAA", character()))
  missing <- cell
  missing$mark <- NA_real_
  testthat::expect_false(ledgr:::ledgr_marks_clean(missing, 10, "AAA", character()))
  # With no marks a cell's close is the current close: a missing close is
  # not clean.
  testthat::expect_identical(ledgr:::ledgr_marks_clean(NULL, c(10, NA_real_), c("AAA", "BBB"), character()),
                             c(TRUE, FALSE))

  bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA",
    open = c(10, 999, 12),
    high = c(11, 1000, 13),
    low = c(9, 998, 11),
    close = c(10, 999, 12),
    volume = 1000
  )
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  # Order half (seam seed v3 Section 7.2, S1): a wrapping mock of
  # ledgr_marks_clean() records "certified" and asserts the pulse's strategy
  # call has happened (the strategy below sets the flag); a wrapping mock of
  # ledgr_fold_diagnostic_writer() records "expanded" on its writer's
  # append_block() and append_implicit(). The ledgr_diagnostic_clean_hold
  # and ledgr_fold_staging_add_residual mocks go with the old fold.
  order_witness <- new.env(parent = emptyenv())
  order_witness$p2 <- FALSE
  order_witness$events <- character()
  original_marks_clean <- ledgr:::ledgr_marks_clean
  original_writer <- ledgr:::ledgr_fold_diagnostic_writer
  testthat::local_mocked_bindings(
    ledgr_marks_clean = function(...) {
      testthat::expect_true(order_witness$p2)
      order_witness$events <- c(order_witness$events, "certified")
      original_marks_clean(...)
    },
    ledgr_fold_diagnostic_writer = function(...) {
      writer <- original_writer(...)
      append_block <- writer$append_block
      append_implicit <- writer$append_implicit
      writer$append_block <- function(...) {
        order_witness$events <- c(order_witness$events, "expanded")
        append_block(...)
      }
      writer$append_implicit <- function(...) {
        order_witness$events <- c(order_witness$events, "expanded")
        append_implicit(...)
      }
      writer
    },
    .package = "ledgr"
  )
  bt <- ledgr_run(ledgr_experiment(
    snapshot,
    function(ctx, params) {
      # P2 sees the current pulse, never the distinctive next-bar outcome.
      if (identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) {
        testthat::expect_identical(unname(ctx$close), 10)
      }
      order_witness$p2 <- TRUE
      ctx$hold()
    },
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  ), run_id = "certify-before-expand")
  on.exit(close(bt), add = TRUE)
  certified <- which(order_witness$events == "certified")
  expanded <- which(order_witness$events == "expanded")
  testthat::expect_gt(length(certified), 0L)
  testthat::expect_gt(length(expanded), 0L)
  # Every certification precedes the first expansion, one per pulse.
  testthat::expect_lt(max(certified), min(expanded))
  testthat::expect_identical(length(certified), length(unique(bars$ts_utc)))
})

testthat::test_that("[LTB-0557] registered nonterminal runs publish empty evidence", {
  bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA",
    open = 10:12,
    high = 11:13,
    low = 9:11,
    close = 10:12,
    volume = 1000
  )
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  ), run_id = "empty-evidence-birth")
  on.exit(close(bt), add = TRUE)
  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)

  stored <- DBI::dbGetQuery(
    opened$con,
    "SELECT config_json, snapshot_id FROM runs WHERE run_id = ?",
    params = list(bt$run_id)
  )
  cfg <- ledgr:::ledgr_json_read_config(stored$config_json[[1L]])

  # Registration itself owns the CREATED evidence. Calling the initializer
  # here would let a missing production call pass this detector.
  created_id <- "empty-evidence-created"
  ledgr:::ledgr_run_registration(
    con = opened$con,
    cfg = cfg,
    run_id = created_id,
    seed = cfg$engine$seed,
    snapshot_id = stored$snapshot_id[[1L]],
    metric_context = ledgr_metric_context()
  )

  # Restart itself owns the replacement RUNNING evidence. The completed run
  # supplies a real registered identity; restart atomically deletes its prior
  # attempt and publishes the empty logical trace before status is exposed.
  ledgr:::ledgr_run_restart_nonterminal(
    con = opened$con,
    run_id = bt$run_id,
    is_restart = TRUE,
    start_ts_utc = bars$ts_utc[[1L]],
    opening_positions = numeric(),
    opening_cost_basis = numeric()
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE runs SET status = 'RUNNING', error_msg = NULL WHERE run_id = ?",
    params = list(bt$run_id)
  )

  cases <- c(CREATED = created_id, RUNNING = bt$run_id)
  for (status in names(cases)) {
    run_id <- unname(cases[[status]])
    listed <- ledgr_run_list(snapshot)
    testthat::expect_identical(listed$status[listed$run_id == run_id], status)
    info <- ledgr_run_info(snapshot, run_id)
    testthat::expect_identical(info$status, status)
    testthat::expect_true(is.na(
      listed$valuation_state[listed$run_id == run_id]
    ))
  }
})

testthat::test_that("[LTB-0558] in-pulse implicit sequence order is exact", {
  axis <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3
  bars <- expand.grid(
    ts_utc = axis,
    instrument_id = c("AAA", "BBB"),
    KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE
  )
  bars <- bars[order(bars$ts_utc, bars$instrument_id), , drop = FALSE]
  bars$open <- bars$high <- bars$low <- bars$close <- 10
  bars$volume <- 1000
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  first <- format(axis[[1L]], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  bt <- ledgr_run(ledgr_experiment(
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, first)) c(AAA = 1, BBB = 1) else ctx$hold()
    },
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  ), run_id = "implicit-sequence-order")
  on.exit(close(bt), add = TRUE)
  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  rows <- DBI::dbGetQuery(
    opened$con,
    paste(
      "SELECT * FROM run_diagnostic_implicit WHERE run_id = ?",
      "ORDER BY ts_utc, instrument_id"
    ),
    params = list(bt$run_id)
  )
  group <- rows[rows$ts_utc == rows$ts_utc[[1L]], , drop = FALSE]
  testthat::expect_gte(nrow(group), 2L)
  one <- group[1L, ]
  two <- group[2L, ]
  testthat::expect_silent(ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id))

  # Each half of the order token has an authority outside the token itself.
  # Mutate them independently before the coordinated-rewrite cases below.
  axis_size <- 2L
  context_half <- function(value) ((value - 1) %/% axis_size) + 1
  axis_half <- function(value) ((value - 1) %% axis_size) + 1
  one_context_bad <- (context_half(two$decision_order) - 1L) * axis_size +
    axis_half(one$decision_order)
  two_context_bad <- (context_half(one$decision_order) - 1L) * axis_size +
    axis_half(two$decision_order)
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = -1, decision_order = -1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, one$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = ?, decision_order = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(
      one$decision_seq, two_context_bad, bt$run_id, two$decision_seq
    )
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = ?, decision_order = ?",
      "WHERE run_id = ? AND decision_seq = -1"
    ),
    params = list(two$decision_seq, one_context_bad, bt$run_id)
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    "decision-order evidence is corrupt for run `implicit-sequence-order`",
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = -1, decision_order = -1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, two$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = ?, decision_order = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(
      two$decision_seq, two$decision_order, bt$run_id, one$decision_seq
    )
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = ?, decision_order = ?",
      "WHERE run_id = ? AND decision_seq = -1"
    ),
    params = list(one$decision_seq, one$decision_order, bt$run_id)
  )

  other_axis <- if (axis_half(one$decision_order) == 1L) 2L else 1L
  axis_bad <- (context_half(one$decision_order) - 1L) * axis_size + other_axis
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_order = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(axis_bad, bt$run_id, one$decision_seq)
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    "decision-order evidence is corrupt for run `implicit-sequence-order`",
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_order = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(one$decision_order, bt$run_id, one$decision_seq)
  )
  testthat::expect_silent(ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id))

  second <- ledgr_run(ledgr_experiment(
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, first)) c(AAA = 1, BBB = 1) else ctx$hold()
    },
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  ), run_id = "implicit-sequence-order-second")
  on.exit(close(second), add = TRUE)
  second_rows <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM run_diagnostic_implicit WHERE run_id = ? ORDER BY decision_seq",
    params = list(second$run_id)
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET fill_price = fill_price + 1 WHERE run_id = ? AND decision_seq = ?",
    params = list(second$run_id, second_rows$decision_seq[[1L]])
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, c(bt$run_id, second$run_id)),
    "association evidence is corrupt for run `implicit-sequence-order-second`",
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET fill_price = fill_price - 1 WHERE run_id = ? AND decision_seq = ?",
    params = list(second$run_id, second_rows$decision_seq[[1L]])
  )

  second_one <- second_rows[1L, ]
  second_two <- second_rows[2L, ]
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = -1 WHERE run_id = ? AND decision_seq = ?",
    params = list(second$run_id, second_one$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = ? WHERE run_id = ? AND decision_seq = ?",
    params = list(second_one$decision_seq, second$run_id, second_two$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = ? WHERE run_id = ? AND decision_seq = -1",
    params = list(second_two$decision_seq, second$run_id)
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, c(bt$run_id, second$run_id)),
    "sequence evidence is corrupt for run `implicit-sequence-order-second`",
    class = "ledgr_diagnostic_corrupt"
  )

  testthat::expect_error(
    DBI::dbExecute(
      opened$con,
      "UPDATE run_diagnostic_implicit SET decision_seq = ? WHERE run_id = ? AND decision_seq = ?",
      params = list(one$decision_seq, bt$run_id, two$decision_seq)
    )
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = -1 WHERE run_id = ? AND decision_seq = ?",
    params = list(bt$run_id, one$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = ? WHERE run_id = ? AND decision_seq = ?",
    params = list(one$decision_seq, bt$run_id, two$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = ? WHERE run_id = ? AND decision_seq = -1",
    params = list(two$decision_seq, bt$run_id)
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )

  # Restore the diagnostic sequence, then coordinate a rewrite of both the
  # sequence and its stored ordinal. The ordinal is anchored independently to
  # the immutable run axis, so the coordinated rewrite must still refuse.
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = -1 WHERE run_id = ? AND decision_seq = ?",
    params = list(bt$run_id, two$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = ? WHERE run_id = ? AND decision_seq = ?",
    params = list(two$decision_seq, bt$run_id, one$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    "UPDATE run_diagnostic_implicit SET decision_seq = ? WHERE run_id = ? AND decision_seq = -1",
    params = list(one$decision_seq, bt$run_id)
  )
  testthat::expect_silent(ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id))

  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = -1, decision_order = -1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, one$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = ?, decision_order = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(one$decision_seq, one$decision_order, bt$run_id, two$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = ?, decision_order = ?",
      "WHERE run_id = ? AND decision_seq = -1"
    ),
    params = list(two$decision_seq, two$decision_order, bt$run_id)
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    "decision-order evidence is corrupt for run `implicit-sequence-order`",
    class = "ledgr_diagnostic_corrupt"
  )

  # The validator is a bounded SQL query, not an R reconstruction of the
  # implicit plane. Its result boundary is one offending run at most.
  validator_source <- paste(deparse(ledgr:::ledgr_diagnostic_decision_order_bad),
                            collapse = "\n")
  testthat::expect_match(validator_source, "duckdb_register")
  testthat::expect_match(validator_source, "duckdb_unregister")
  testthat::expect_match(validator_source, "snapshot_membership_sets")
  testthat::expect_match(validator_source, "ASOF LEFT JOIN member_states")
  # The shared DB query boundary now owns resource mapping for this query and
  # every other validation/decode statement.
  testthat::expect_match(validator_source, "ledgr_diagnostic_db_get_query")
  testthat::expect_match(validator_source, "LIMIT 1")
  testthat::expect_false(grepl(
    "SELECT member_rank FROM member_states",
    validator_source,
    fixed = TRUE
  ))
  testthat::expect_false(grepl("format(", validator_source, fixed = TRUE))
  testthat::expect_false(grepl("order(", validator_source, fixed = TRUE))
})

testthat::test_that("[LTB-0560] dynamic context order has an independent anchor", {
  dates <- as.Date("2020-01-01") + 0:2
  sessions <- ledgr_facts_sessions(
    data.frame(
      session_date = dates,
      status = "open",
      session_open = "09:30:00",
      session_close = "16:00:00",
      knowledge_time = as.POSIXct(dates, tz = "UTC") - 1,
      stringsAsFactors = FALSE
    ),
    venue_id = "XNYS"
  )
  membership <- ledgr_facts_membership_snapshots(
    data.frame(
      instrument_id = "BBB",
      effective_from = as.POSIXct(dates[[1L]], tz = "UTC"),
      knowledge_time = as.POSIXct(dates[[1L]], tz = "UTC") - 1,
      set_id = "complete_set",
      stringsAsFactors = FALSE
    ),
    universe_id = "dynamic-order",
    complete = TRUE
  )
  bars <- expand.grid(
    ts_utc = as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"),
    instrument_id = c("AAA", "BBB"),
    KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE
  )
  bars$open <- bars$high <- bars$low <- bars$close <- 10
  bars$volume <- 1000
  snapshot <- ledgr_snapshot_from_df(
    bars,
    instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr_facts(sessions, membership),
    price_basis = "split_adjusted"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    universe = ledgr_universe_members("dynamic-order"),
    opening = ledgr_opening(
      cash = 1000,
      positions = c(AAA = 1),
      cost_basis = c(AAA = 10)
    ),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(experiment, run_id = "dynamic-context-order")
  on.exit(close(bt), add = TRUE)
  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  rows <- DBI::dbGetQuery(
    opened$con,
    paste(
      "SELECT decision_seq, decision_order, instrument_id, ts_utc",
      "FROM run_diagnostic_implicit WHERE run_id = ?",
      "ORDER BY ts_utc, decision_seq"
    ),
    params = list(bt$run_id)
  )
  pulse <- rows[rows$ts_utc == rows$ts_utc[[1L]], , drop = FALSE]
  testthat::expect_identical(pulse$instrument_id, c("BBB", "AAA"))
  testthat::expect_silent(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )

  first <- pulse[1L, ]
  second <- pulse[2L, ]
  axis_size <- 2
  context_half <- function(value) ((value - 1) %/% axis_size) + 1
  axis_half <- function(value) ((value - 1) %% axis_size) + 1
  first_reordered <-
    (context_half(second$decision_order) - 1) * axis_size +
    axis_half(first$decision_order)
  second_reordered <-
    (context_half(first$decision_order) - 1) * axis_size +
    axis_half(second$decision_order)
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = -1, decision_order = -1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, first$decision_seq)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = ?, decision_order = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(
      first$decision_seq, second_reordered,
      bt$run_id, second$decision_seq
    )
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_seq = ?, decision_order = ?",
      "WHERE run_id = ? AND decision_seq = -1"
    ),
    params = list(second$decision_seq, first_reordered, bt$run_id)
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    "decision-order evidence is corrupt for run `dynamic-context-order`",
    class = "ledgr_diagnostic_corrupt"
  )
})

testthat::test_that("[LTB-0561] public readers validate one stored diagnostic state once", {
  bars <- expand.grid(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
    instrument_id = c("AAA", "BBB"),
    KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE
  )
  bars <- bars[order(bars$ts_utc, bars$instrument_id), , drop = FALSE]
  bars$open <- bars$high <- bars$low <- bars$close <- 10
  bars$volume <- 1000
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  ), run_id = "diagnostic-validation-reuse")
  on.exit(close(bt), add = TRUE)

  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  original <- ledgr:::ledgr_diagnostic_decision_order_bad
  testthat::local_mocked_bindings(
    ledgr_diagnostic_decision_order_bad = function(...) {
      calls$n <- calls$n + 1L
      original(...)
    },
    .package = "ledgr"
  )
  first_ts <- bars$ts_utc[[1L]]
  opened_before <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened_before$close(), add = TRUE)
  memory_limit_before <- DBI::dbGetQuery(
    opened_before$con,
    "SELECT current_setting('memory_limit') AS value"
  )$value[[1L]]
  testthat::expect_no_error(ledgr_run_explain(bt, "AAA", first_ts))
  testthat::expect_identical(calls$n, 1L)
  testthat::expect_no_error(ledgr_run_explain(bt, "AAA"))
  testthat::expect_no_error(capture.output(print(bt)))
  testthat::expect_no_error(capture.output(summary(bt)))
  testthat::expect_no_error(ledgr_compute_metrics(bt))
  result_tables <- c(
    "equity", "returns", "fills", "trades", "ledger", "diagnostics",
    "availability"
  )
  for (what in result_tables) {
    testthat::expect_no_error(ledgr_results(bt, what))
    testthat::expect_no_error(tibble::as_tibble(bt, what = what))
  }
  testthat::expect_no_error(ledgr_run_completion(bt))
  testthat::expect_no_error(ledgr_valuation_summary(bt))
  testthat::expect_no_error(ledgr_corporate_action_summary(bt))
  testthat::expect_identical(calls$n, 1L)
  testthat::expect_identical(
    DBI::dbGetQuery(
      opened_before$con,
      "SELECT current_setting('memory_limit') AS value"
    )$value[[1L]],
    memory_limit_before
  )

  # Changing the persisted state token invalidates the handle cache. Coverage
  # remains the authority, so the first following public read refuses.
  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_coverage SET logical_count = logical_count + 1",
      "WHERE run_id = ?"
    ),
    params = list(bt$run_id)
  )
  testthat::expect_error(
    ledgr_results(bt, "diagnostics"),
    "coverage is corrupt",
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_coverage SET logical_count = logical_count - 1",
      "WHERE run_id = ?"
    ),
    params = list(bt$run_id)
  )

  # The run/snapshot store stamp changes on a direct compact-row write, so the
  # already-opened handle cannot hide corruption behind its prior proof.
  row <- DBI::dbGetQuery(
    opened$con,
    paste(
      "SELECT decision_seq, target FROM run_diagnostic_implicit",
      "WHERE run_id = ? ORDER BY decision_seq LIMIT 1"
    ),
    params = list(bt$run_id)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = target + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, row$decision_seq[[1L]])
  )
  testthat::expect_error(
    ledgr_results(bt, "diagnostics"),
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(row$target[[1L]], bt$run_id, row$decision_seq[[1L]])
  )
  reopened <- ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  testthat::expect_no_error(ledgr_results(reopened, "diagnostics"))
  testthat::expect_identical(calls$n, 2L)
  testthat::expect_no_error(ledgr_results(reopened, "diagnostics"))
  testthat::expect_identical(calls$n, 2L)
  close(reopened)

  # Direct internal decodes deliberately remain cold. Only a public run-handle
  # scope can reuse its exact persisted-state proof.
  direct_before <- calls$n
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )
  testthat::expect_identical(calls$n, direct_before + 2L)

  # A would-be cache hit inside an explicit transaction validates cold. An
  # uncommitted corruption therefore cannot hide behind the handle proof.
  release_tx <- ledgr:::ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_tx(), add = TRUE)
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )
  DBI::dbBegin(opened$con)
  testthat::expect_true(
    ledgr:::ledgr_diagnostic_explicit_transaction(opened$con)
  )
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = target + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, row$decision_seq[[1L]])
  )
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbRollback(opened$con)
  release_tx()

  # A validation that succeeds only because an explicit transaction repairs
  # durable corruption must not publish a proof for the persisted state.  The
  # rollback exposes the corruption again and the next read must validate and
  # refuse it rather than reuse the transaction-local result.
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = target + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, row$decision_seq[[1L]])
  )
  DBI::dbExecute(opened$con, "CHECKPOINT")
  release_publish <- ledgr:::ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_publish(), add = TRUE)
  DBI::dbBegin(opened$con)
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(row$target[[1L]], bt$run_id, row$decision_seq[[1L]])
  )
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)
  )
  DBI::dbRollback(opened$con)
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id),
    class = "ledgr_diagnostic_corrupt"
  )
  release_publish()
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(row$target[[1L]], bt$run_id, row$decision_seq[[1L]])
  )
  DBI::dbExecute(opened$con, "CHECKPOINT")

  # A checkpoint can remove the WAL, so the durable main-file stamp itself
  # must invalidate the proof. A fresh handle then refuses the first read.
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = target + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(bt$run_id, row$decision_seq[[1L]])
  )
  DBI::dbExecute(opened$con, "CHECKPOINT")
  corrupted <- ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(corrupted), add = TRUE)
  testthat::expect_error(
    ledgr_results(corrupted, "diagnostics"),
    class = "ledgr_diagnostic_corrupt"
  )
  close(corrupted)
  DBI::dbExecute(
    opened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET target = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(row$target[[1L]], bt$run_id, row$decision_seq[[1L]])
  )
  DBI::dbExecute(opened$con, "CHECKPOINT")
})

testthat::test_that("[LTB-0562] availability readers share one exact handle proof", {
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(
    ledgr_experiment(
      snapshot,
      function(ctx, params) ctx$hold(),
      universe = ledgr_universe_members("u"),
      valuation_policy = ledgr_valuation_stale(),
      opening = ledgr_opening(cash = 1000),
      cost_model = ledgr_cost_zero()
    ),
    run_id = "diagnostic-validation-availability"
  )
  on.exit(close(bt), add = TRUE)

  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  original <- ledgr:::ledgr_diagnostic_decision_order_bad
  testthat::local_mocked_bindings(
    ledgr_diagnostic_decision_order_bad = function(...) {
      calls$n <- calls$n + 1L
      original(...)
    },
    .package = "ledgr"
  )

  testthat::expect_no_error(ledgr_valuation_summary(bt))
  testthat::expect_identical(calls$n, 1L)
  for (i in seq_len(2L)) {
    testthat::expect_no_error(ledgr_run_completion(bt))
    testthat::expect_no_error(ledgr_corporate_action_summary(bt))
    testthat::expect_no_error(capture.output(print(bt)))
    testthat::expect_no_error(capture.output(summary(bt)))
    testthat::expect_no_error(ledgr_compute_metrics(bt))
    for (what in c(
      "equity", "returns", "fills", "trades", "ledger", "diagnostics",
      "availability"
    )) {
      testthat::expect_no_error(ledgr_results(bt, what))
      testthat::expect_no_error(tibble::as_tibble(bt, what = what))
    }
  }
  testthat::expect_identical(calls$n, 1L)

  # Each exported reader owns the validation scope explicitly.  This is
  # separate from the one-call assertion above: a nested reader may otherwise
  # make a missing outer scope look correct by warming the same handle proof.
  scope_calls <- new.env(parent = emptyenv())
  scope_calls$n <- 0L
  original_scope <- ledgr:::ledgr_backtest_diagnostic_validation_scope
  testthat::with_mocked_bindings(
    {
      testthat::expect_no_error(ledgr_valuation_summary(bt))
      testthat::expect_no_error(ledgr_run_completion(bt))
      testthat::expect_no_error(ledgr_corporate_action_summary(bt))
      for (what in c(
        "equity", "returns", "fills", "trades", "ledger", "diagnostics",
        "availability"
      )) {
        testthat::expect_no_error(ledgr_results(bt, what))
        testthat::expect_no_error(tibble::as_tibble(bt, what = what))
      }
    },
    ledgr_backtest_diagnostic_validation_scope = function(bt) {
      scope_calls$n <- scope_calls$n + 1L
      original_scope(bt)
    },
    .package = "ledgr"
  )
  # Three standalone readers, plus an outer and inner scope for each
  # ledgr_results() call, plus one direct as_tibble() scope for each table.
  testthat::expect_identical(scope_calls$n, 24L)
})

testthat::test_that("[LTB-0563] diagnostic query preserves caller memory setting", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  setting <- function() {
    DBI::dbGetQuery(
      con,
      "SELECT current_setting('memory_limit') AS value"
    )$value[[1L]]
  }
  original <- setting()
  on.exit({
    DBI::dbExecute(
      con,
      paste("SET memory_limit =", DBI::dbQuoteString(con, original))
    )
    DBI::dbDisconnect(con, shutdown = TRUE)
  }, add = TRUE)

  DBI::dbExecute(con, "SET memory_limit = '3000MB'")
  before <- setting()
  testthat::expect_identical(
    ledgr:::ledgr_diagnostic_query(setting()),
    before
  )
  testthat::expect_identical(setting(), before)

  testthat::expect_error(
    ledgr:::ledgr_diagnostic_query(stop("ordinary")),
    "ordinary"
  )
  testthat::expect_identical(setting(), before)

  interrupted <- FALSE
  tryCatch(
    ledgr:::ledgr_diagnostic_query(rlang::interrupt()),
    interrupt = function(cnd) interrupted <<- TRUE
  )
  testthat::expect_true(interrupted)
  testthat::expect_identical(setting(), before)

  DBI::dbExecute(con, "SET memory_limit = '512MiB'")
  before <- setting()
  testthat::expect_identical(
    ledgr:::ledgr_diagnostic_query(setting()),
    before
  )
  testthat::expect_identical(setting(), before)
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_query(
      stop("Out of Memory Error: synthetic witness")
    ),
    "exhausted DuckDB's available memory",
    class = "ledgr_diagnostic_resource_exhausted"
  )

  coverage <- data.frame(
    run_id = character(), logical_count = integer(),
    codec_rule_version = integer()
  )
  summaries <- data.frame(run_id = character(), summary_hash = character())
  testthat::expect_null(
    ledgr:::ledgr_diagnostic_persisted_state(con, coverage, summaries)
  )
})

testthat::test_that("[LTB-0565] every diagnostic query maps real DuckDB exhaustion", {
  # Keep every query on the validation/decode path behind the one backend
  # boundary.  The executable witness below then proves that a real DuckDB
  # refusal, rather than only a synthetic R error, reaches the public class.
  query_functions <- c(
    "ledgr_diagnostic_explicit_transaction",
    "ledgr_diagnostic_persisted_state",
    "ledgr_diagnostic_decision_order_bad",
    "ledgr_diagnostic_require_coverage",
    "ledgr_diagnostic_decode",
    "ledgr_diagnostic_next_seq",
    "ledgr_diagnostic_summary_from_store",
    "ledgr_diagnostic_summary_read"
  )
  for (name in query_functions) {
    fn <- get(name, envir = asNamespace("ledgr"), inherits = FALSE)
    testthat::expect_false(
      grepl("DBI::dbGetQuery", paste(deparse(body(fn)), collapse = "\n"), fixed = TRUE),
      info = name
    )
  }

  bars <- as.data.frame(ledgr_sim_bars(
    n_instruments = 100L,
    n_days = 900L,
    seed = 20261105L
  ))
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(ledgr_experiment(
    snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000),
    cost_model = ledgr_cost_zero()
  ), run_id = "diagnostic-real-resource-exhaustion")
  on.exit(close(bt), add = TRUE)
  cold <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(cold$close(), add = TRUE)
  DBI::dbExecute(cold$con, "SET memory_limit = '16MB'")
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(cold$con, bt$run_id),
    "exhausted DuckDB's available memory",
    class = "ledgr_diagnostic_resource_exhausted"
  )
  cold$close()

  # Seed an exact proof at the caller's ordinary limit, then lower only this
  # fresh connection's limit.  Validation is reused, so this refusal comes
  # from the final logical decode rather than an earlier integrity query.
  warm <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(warm$close(), add = TRUE)
  release <- ledgr:::ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release(), add = TRUE)
  testthat::expect_no_error(
    ledgr:::ledgr_diagnostic_require_coverage(warm$con, bt$run_id)
  )
  DBI::dbExecute(warm$con, "SET memory_limit = '16MB'")
  testthat::expect_error(
    ledgr:::ledgr_diagnostic_decode(warm$con, bt$run_id),
    "exhausted DuckDB's available memory",
    class = "ledgr_diagnostic_resource_exhausted"
  )
  release()
  warm$close()
})
