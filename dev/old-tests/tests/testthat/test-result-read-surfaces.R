# Result display, diagnostic integrity and cutoff evidence
# contracts.md#contract-context-pulse-data
# contracts.md#contract-result-corporate-actions
# contracts.md#contract-result-read-surfaces
#
# Reference: authored output tables and ordered context evidence. Negative: corruption and resource
# refusals. Invariant: caller memory settings survive diagnostic reads.
#
# Not tested here: fold publication (test-fold-publication.R); metrics (test-result-standard-metrics.R);
# completion comparison (test-result-completion-and-valuation.R).

ledgr_result_output_table <- function(class_name, data) {
  ledgr:::ledgr_classed_tibble(data, class_name)
}

composition_body_occurrences <- function(fun, token) {
  text <- paste(deparse(body(fun)), collapse = "\n")
  hits <- gregexpr(token, text, fixed = TRUE)[[1L]]
  if (hits[[1L]] == -1L) 0L else length(hits)
}

# Review inspects persisted evidence for a registered run after its terminal status is changed.
# ledgr-test-profile: review
testthat::test_that("registered nonterminal runs publish empty evidence", {
  ledgr_test_claim("LCL-1601", block = "LTB-0557",
    rule = "contract-result-read-surfaces", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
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

# Review builds diagnostic streams to check implicit ordering across row boundaries.
# ledgr-test-profile: review
testthat::test_that("in-pulse implicit sequence order is exact", {
  ledgr_test_claim("LCL-1602", block = "LTB-0558",
    rule = "contract-result-read-surfaces", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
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
})

# Review builds a dynamic-universe run and compares its persisted decision order.
# ledgr-test-profile: review
testthat::test_that("dynamic context order has an independent anchor", {
  ledgr_test_claim("LCL-1603", block = "LTB-0560",
    rule = "contract-result-read-surfaces", kind = "reference",
    faults = c("batch_fault", "decision_order_run_axis", "drop_hold", "fault_before_append", "mark_metadata", "sizing_skip_recorded", "targets_wrong_refusal"))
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

# Review checks the caller memory limit around successful and refused durable diagnostic queries.
# ledgr-test-profile: review
testthat::test_that("diagnostic query preserves caller memory setting", {
  ledgr_test_claim("LCL-1604", block = "LTB-0563",
    rule = "contract-result-read-surfaces", kind = "invariant")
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

# Real DuckDB memory exhaustion is exercised separately for each diagnostic query route.
# ledgr-test-profile: review
testthat::test_that("every diagnostic query maps real DuckDB exhaustion", {
  ledgr_test_claim("LCL-1605", block = "LTB-0565",
    rule = "contract-result-read-surfaces", kind = "negative",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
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

# Review renders every public plot type from one durable run.
# ledgr-test-profile: review
testthat::test_that("plot.ledgr_backtest dispatches and returns a plot object", {
  ledgr_test_claim("LCL-1619", block = "LTB-1619",
    rule = "contract-result-read-surfaces", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  testthat::skip_if_not_installed("ggplot2")
  ledgr_test_local_graphics_device()

  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  bt <- ledgr_test_run(
    data = test_bars,
    strategy = test_strategy,
    start = "2020-01-01",
    end = "2020-01-15",
    db_path = db_path,
  cost_model = ledgr_cost_zero()
  )

  on.exit(close(bt), add = TRUE)

  out <- testthat::expect_error(suppressMessages(plot(bt)), NA)
  testthat::expect_true(inherits(out, "ggplot") || inherits(out, "gtable"))

  testthat::local_mocked_bindings(
    ledgr_has_namespace = function(pkg) {
      if (identical(pkg, "gridExtra")) return(FALSE)
      requireNamespace(pkg, quietly = TRUE)
    }
  )
  testthat::expect_message(
    out <- plot(bt),
    "gridExtra"
  )
  testthat::expect_s3_class(out, "ggplot")

  testthat::local_mocked_bindings(
    ledgr_has_namespace = function(pkg) FALSE
  )
  testthat::expect_error(
    plot(bt),
    "ggplot2",
    class = "ledgr_missing_package"
  )
})

testthat::test_that("Membership and history barrier reasons follow the facts knowable at each cutoff", {
  ledgr_test_claim("LCL-1620", block = "LTB-0391",
    rule = "contract-context-pulse-data", kind = "reference")
  # F03: the prepared membership plan keeps only the columns its cursor and
  # attached resolver read, and still answers. Set s1 (complete, AAA and
  # BBB) is known at session 1; incomplete s2 (BBB) takes effect at session
  # 3 and is known at session 4; a CCC interval runs from session 2 until
  # session 5.
  axis <- as.POSIXct("2021-03-01 21:00:00", tz = "UTC") + 0:5 * 86400
  sets <- ledgr_facts_membership_snapshots(
    data.frame(
      effective_from = axis[c(1L, 3L)], knowledge_time = axis[c(1L, 4L)],
      set_id = c("s1", "s2"), members = I(list(c("AAA", "BBB"), "BBB")),
      source = "test", stringsAsFactors = FALSE
    ),
    universe_id = "U", complete = c(TRUE, FALSE)
  )
  intervals <- ledgr_facts_membership_intervals(
    data.frame(
      instrument_id = "CCC", effective_from = axis[[2L]], effective_to = axis[[5L]],
      knowledge_time = axis[[2L]], member = TRUE, source = "test",
      stringsAsFactors = FALSE
    ),
    universe_id = "U"
  )
  plan <- ledgr:::ledgr_availability_prepared_membership_plan(
    list(membership_sets = sets$headers, membership = rbind(sets$rows, intervals$rows)),
    "U",
    c("AAA", "BBB", "CCC")
  )
  members_at <- ledgr:::ledgr_availability_prepared_membership_from_plan(plan)
  resolve <- attr(members_at, "resolve")
  at <- function(k) as.numeric(axis[[k]])
  testthat::expect_identical(members_at(at(1L)), c("AAA", "BBB"))
  testthat::expect_identical(members_at(at(4L)), c("AAA", "BBB", "CCC"))
  testthat::expect_identical(members_at(at(5L)), c("AAA", "BBB"))
  fact <- function(set, id) sets$rows$fact_id[sets$rows$set_id == set & sets$rows$instrument_id == id]
  testthat::expect_identical(
    resolve(at(4L))$winner,
    c(
      paste0("set:s1|fact:", fact("s1", "AAA")),
      paste0("set:s2|fact:", fact("s2", "BBB")),
      paste0("fact:", intervals$rows$fact_id)
    )
  )

  # F04: ordinary manifestation reads the prepared masks directly and builds
  # neither whole-history carry-source nor patch caches. AAA is inactive from
  close <- c(10, 11, NA, 13, 14, 15, 16, 17)
  late <- ledgr_facts_lifetime(data.frame(
    instrument_id = "AAA",
    effective_from = indicator_history_axis(8L)[[6L]] - 6.5 * 3600,
    knowledge_time = indicator_history_axis(8L)[[7L]] - 6.5 * 3600,
    assertion = "known_inactive", terminal_event = NA_character_,
    source = "test", stringsAsFactors = FALSE
  ))
  substrate <- indicator_history_substrate(close, lifetime = late)
  service <- ledgr:::ledgr_history_read_service(substrate)
  read <- function(field, col, layout = "wide") {
    plan <- ledgr:::ledgr_history_read_plan(
      view = ledgr:::ledgr_history_view(service, col),
      kind = "bar", name = field, lookback = Inf, instruments = "AAA",
      min_observations = 0L, min_instruments = 1L, decision_ids = "AAA",
      decision_planes = list(
        member = TRUE, admissible = TRUE, target_restriction_reason = ""
      ),
      diagnostic = identical(layout, "long"),
      manifestation = if (identical(layout, "long")) "long" else "wide"
    )
    ledgr:::ledgr_history_plan_frame(plan, layout)
  }
  # Each mask's own barrier decides the reasons. AAA has no print before
  # session 4 and a late-known inactive session 2 (known at session 6):
  restart <- ledgr_facts_lifetime(data.frame(
    instrument_id = "AAA",
    effective_from = indicator_history_axis(8L)[[2L]] - 6.5 * 3600,
    effective_to = indicator_history_axis(8L)[[3L]] - 6.5 * 3600,
    knowledge_time = indicator_history_axis(8L)[[6L]] - 6.5 * 3600,
    assertion = "known_inactive", terminal_event = NA_character_,
    source = "test", stringsAsFactors = FALSE
  ))
  service <- ledgr:::ledgr_history_read_service(
    indicator_history_substrate(c(NA, NA, NA, 13, 14, 15, 16, 17), lifetime = restart)
  )
  barrier_reason <- function(col) {
    as.character(read("close", col, "long")$barrier_reason)
  }
  testthat::expect_identical(
    barrier_reason(8L),
    c("", "lifetime_inactive", "lifetime_restart", "", "", "", "", "")
  )
  testthat::expect_identical(barrier_reason(4L), c("", "", "", ""))
})

testthat::test_that("feature inputs take the narrow carry calculation and keep carry disclosure", {
  ledgr_test_claim("LCL-0382", block = "LTB-0392",
    rule = "contract-context-pulse-data", kind = "reference")
  # F02: the canonical carry rule is one calculation; ledgr_history_input_carry()
  # manifests its evidence for reads and output carry, and feature inputs take
  # only the calculation. Close is missing at session 3, within the default
  # five-session carry horizon.
  substrate <- indicator_history_substrate(c(10, 11, NA, 13, 14))
  calculation <- ledgr:::ledgr_history_input_carry_calculation
  testthat::expect_identical(
    names(calculation(c(10, NA, 12), rep(TRUE, 3L), max_sessions = 5L)),
    c("value", "input_carried", "observed", "source", "last_barrier", "age", "can_carry")
  )
  calls <- new.env(parent = emptyenv())
  calls$full <- 0L
  calls$calculation <- 0L
  full <- ledgr:::ledgr_history_input_carry
  testthat::local_mocked_bindings(
    ledgr_history_input_carry = function(...) {
      calls$full <- calls$full + 1L
      full(...)
    },
    ledgr_history_input_carry_calculation = function(...) {
      calls$calculation <- calls$calculation + 1L
      calculation(...)
    },
    .package = "ledgr"
  )
  defs <- list(sma = ledgr_ind_sma(2L), ret = ledgr_ind_returns(1L))
  values <- ledgr:::ledgr_history_compute_feature_series(substrate, defs)
  testthat::expect_identical(calls$full, 0L)
  testthat::expect_true(calls$calculation > 0L)

  # Carry disclosure survives on the production evidence path: SMA(2)
  # consumes the carried 11 and flags it; the return family refuses it and
  # reports the excluded carried input.
  projection <- ledgr:::ledgr_projection_from_feature_matrix(
    values,
    universe = substrate$instrument_ids,
    pulses_posix = substrate$axis, feature_engine_version = "test"
  )
  bound <- ledgr:::ledgr_history_substrate_bind_features(substrate, projection)
  evidence <- function(id) {
    ledgr:::ledgr_history_feature_evidence(bound, id, 1L, 1:5, 5L)
  }
  sma <- evidence("sma")
  testthat::expect_identical(as.vector(sma$value), c(NA, 10.5, 11, 12, 13.5))
  testthat::expect_identical(as.vector(sma$input_carried), c(FALSE, FALSE, TRUE, FALSE, FALSE))
  testthat::expect_identical(as.vector(sma$missing_reason), c("not_ready", "", "", "", ""))
  ret <- evidence("ret")
  testthat::expect_identical(as.vector(ret$value), c(NA, (11 - 10) / 10, NA, NA, (14 - 13) / 13))
  testthat::expect_identical(as.vector(ret$input_carried), rep(FALSE, 5L))
  testthat::expect_identical(
    as.vector(ret$missing_reason),
    c("not_ready", "", "carried_input_excluded", "not_ready", "")
  )
})

testthat::test_that("curated result prints respect selected columns", {
  ledgr_test_claim("LCL-0106", block = "LTB-0106",
    rule = "contract-result-read-surfaces", kind = "reference")
  comparison <- ledgr_result_output_table(
    "ledgr_comparison",
    data.frame(
      run_id = "run-1",
      label = "demo",
      final_equity = 110,
      total_return = 0.1,
      sharpe_ratio = 1.2,
      max_drawdown = 0.05,
      n_trades = 3L,
      win_rate = 2 / 3,
      reproducibility_level = "full",
      strategy_source_hash = "source-hash",
      stringsAsFactors = FALSE
    )
  )
  attr(comparison, "fill_timing_comparable") <- TRUE
  attr(comparison, "fill_timing_comparability_reason") <- "same convention"

  # Base column selection, as dplyr::select() does: the check runs without
  # packages ledgr only suggests.
  selected <- comparison[c("n_trades", "run_id", "final_equity")]
  selected_output <- utils::capture.output(print(selected, width = Inf))
  selected_header <- selected_output[grepl("n_trades", selected_output, fixed = TRUE)][1]
  testthat::expect_match(
    selected_header,
    "n_trades\\s+run_id\\s+final_equity"
  )
  testthat::expect_false(any(grepl(
    "Full identity and telemetry columns",
    selected_output,
    fixed = TRUE
  )))

  curated <- c(
    "run_id", "label", "final_equity", "total_return", "sharpe_ratio",
    "max_drawdown", "n_trades", "win_rate", "reproducibility_level"
  )
  curated_only <- comparison[curated]
  curated_output <- utils::capture.output(print(curated_only, width = Inf))
  testthat::expect_false(any(grepl(
    "Full identity and telemetry columns",
    curated_output,
    fixed = TRUE
  )))
  full_output <- utils::capture.output(print(comparison, width = Inf))
  testthat::expect_true(any(grepl(
    "Full identity and telemetry columns",
    full_output,
    fixed = TRUE
  )))

  runs <- ledgr_result_output_table(
    "ledgr_run_list",
    data.frame(
      run_id = "run-1",
      label = "demo",
      tags = "example",
      status = "DONE",
      final_equity = 110,
      total_return = 0.1,
      complete_performance = TRUE,
      achieved_end_utc = as.POSIXct("2020-01-02", tz = "UTC"),
      reproducibility_level = "full",
      strategy_source_hash = "source-hash",
      stringsAsFactors = FALSE
    )
  )
  run_selected <- runs[c("status", "run_id")]
  run_output <- utils::capture.output(print(run_selected, width = Inf))
  run_header <- run_output[grepl("status", run_output, fixed = TRUE)][1]
  testthat::expect_match(run_header, "status\\s+run_id")
  testthat::expect_false(any(grepl(
    "Full identity and telemetry columns",
    run_output,
    fixed = TRUE
  )))

  testthat::expect_s3_class(runs, "ledgr_run_list")
  testthat::expect_s3_class(runs, "tbl_df")
  testthat::expect_type(runs$total_return, "double")
  testthat::expect_type(runs$final_equity, "double")
  testthat::expect_true("strategy_source_hash" %in% names(runs))

  printed <- utils::capture.output(print(runs))
  testthat::expect_true(any(grepl("# ledgr run list", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("%", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("complete_performance", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("achieved_end_utc", printed, fixed = TRUE)))
  testthat::expect_false(any(grepl("more variable", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl(
    "INCOMPLETE metrics describe the achieved prefix only.",
    printed,
    fixed = TRUE
  )))
  testthat::expect_true(any(grepl("Full identity and telemetry columns", printed, fixed = TRUE)))
  testthat::expect_s3_class(tibble::as_tibble(runs), "tbl_df")
})

testthat::test_that("metadata prints align and bound elapsed precision", {
  ledgr_test_claim("LCL-0111", block = "LTB-0111",
    rule = "contract-result-read-surfaces", kind = "reference")
  extracted <- structure(
    list(
      run_id = "run-1",
      reproducibility_level = "full",
      strategy_source_hash = "source-hash",
      strategy_params_hash = "params-hash",
      hash_verified = TRUE,
      trust = FALSE,
      strategy_source_text = "function(ctx, params) ctx$flat()",
      strategy_function = function(ctx, params) NULL,
      warnings = character()
    ),
    class = c("ledgr_extracted_strategy", "list")
  )
  extracted_output <- utils::capture.output(print(extracted))
  testthat::expect_true("Source Available: TRUE" %in% extracted_output)
  testthat::expect_true("Function:         recovered" %in% extracted_output)
  value_columns <- function(lines) {
    colons <- regexpr(":", lines, fixed = TRUE)
    tails <- substring(lines, colons + 1L)
    colons + regexpr("\\S", tails)
  }
  extracted_lines <- extracted_output[grepl("^[^:]+:", extracted_output)]
  extracted_values <- sub("^[^:]+:[ ]*", "", extracted_lines)
  extracted_columns <- value_columns(extracted_lines)
  testthat::expect_identical(length(unique(extracted_columns)), 1L)
  testthat::expect_identical(extracted_values[[7]], "TRUE")
  testthat::expect_identical(extracted_values[[8]], "recovered")

  info <- structure(
    list(
      run_id = "run-1",
      label = NA_character_,
      status = "DONE",
      archived = FALSE,
      tags = NA_character_,
      completion_evidence_available = FALSE,
      snapshot_id = "snapshot-1",
      snapshot_hash = "snapshot-hash",
      feature_set_hash = "feature-hash",
      risk_chain_hash = "risk-hash",
      config_hash = "config-hash",
      strategy_source_hash = "source-hash",
      strategy_params_hash = "params-hash",
      reproducibility_level = "full",
      execution_timing_convention = "dense_bar_timestamp",
      execution_timing_version = NA_character_,
      elapsed_sec = 0.430000000000001,
      legacy_pre_provenance = FALSE,
      error_msg = NA_character_
    ),
    class = c("ledgr_run_info", "list")
  )
  stored_elapsed <- info$elapsed_sec
  info_output <- utils::capture.output(print(info))
  testthat::expect_true("Elapsed Sec:      0.430" %in% info_output)
  metadata_lines <- info_output[grepl("^[^:]+:", info_output)]
  metadata_columns <- value_columns(metadata_lines)
  testthat::expect_length(metadata_lines, 16L)
  testthat::expect_identical(length(unique(metadata_columns)), 1L)
  testthat::expect_false(any(grepl("0.430000000000001", info_output, fixed = TRUE)))
  testthat::expect_identical(info$elapsed_sec, stored_elapsed)
})

testthat::test_that("composition timestamps use one vector formatter", {
  ledgr_test_claim("LCL-0477", block = "LTB-0487",
    rule = "contract-result-corporate-actions", kind = "reference")
  for (n in c(1L, 7L, 31L)) {
    value <- as.POSIXct("1969-10-26 01:30:00", tz = "UTC") + seq_len(n) * 3600
    expected <- vapply(
      seq_along(value),
      function(i) ledgr:::ledgr_normalize_ts_utc(value[[i]]),
      character(1)
    )
    testthat::expect_identical(
      ledgr:::ledgr_corporate_action_time_tokens(value),
      expected,
      info = paste("timestamp scale", n)
    )
  }
  testthat::expect_identical(
    ledgr:::ledgr_corporate_action_time_tokens(as.POSIXct(character(), tz = "UTC")),
    character()
  )
  testthat::expect_error(
    ledgr:::ledgr_corporate_action_time_tokens(as.POSIXct(NA, tz = "UTC")),
    "`ts_utc` could not be converted to UTC POSIXct.",
    fixed = TRUE,
    class = "ledgr_invalid_pulse_context"
  )
  testthat::expect_identical(
    composition_body_occurrences(
      ledgr:::ledgr_corporate_action_composition_report,
      "ledgr_corporate_action_time_tokens"
    ),
    1L
  )
  testthat::expect_identical(
    composition_body_occurrences(
      ledgr:::ledgr_corporate_action_time_tokens,
      "ledgr_normalize_ts_utc"
    ),
    0L
  )
  testthat::expect_identical(
    composition_body_occurrences(
      ledgr:::ledgr_corporate_action_time_tokens,
      "vapply"
    ),
    0L
  )
})
