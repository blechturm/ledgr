# Accounting replay of stored ledger events: the one preparer and typed
# replay behind the stored fills reader, the reader's leg projection against
# the fold's own legs, its fetch boundary, and the printed and summarized
# result read from the stored run
# (contracts.md#contract-result-fills-and-sweep-restoration,
# contracts.md#contract-execution-accounting-events,
# contracts.md#contract-result-read-surfaces), and the lot kernel's FIFO
# arithmetic by hand (contracts.md#contract-execution-fills-and-lots).
#
# Reference: the pin's recorded lot effects and leg fees (fixtures/fold-accounting-replay/,
# PROVENANCE.md there), read back through a stored ledger, exactly; result
# printing and summaries against literal lines (the pin has no record).
# Invariant: the shared checker runs on the reference runs of the fold files
# (fee reconciliation between ledger and fills legs); here the memory fold's
# legs equal the stored reader's, and the chunked read equals the whole replay.
# Negative: malformed stored rows refuse with the pin's recorded class chain
# and message (fixtures/fold-accounting-replay/refusals.csv); invalid result
# arguments and handles refuse with their classes.
#
# Not tested here: the lot kernel's recorded streams (test-fold-accounting.R,
# test-fold-carrier.R), the curated run-list and comparison prints
# (test-result-read-surfaces.R), and metrics values (test-result-standard-metrics.R).
# Stored ledger rows for the recorded streams: one run per stream, instrument
# I<pos>, one event per recorded row in step order; openings as opening
# CASHFLOW rows at their basis.
replay_ledger <- function(streams) {
  out <- list()
  for (s in unique(streams$stream)) {
    x <- streams[streams$stream == s, ]
    n <- nrow(x)
    fill <- x$op == "fill"
    qty <- as.numeric(x$qty)
    side <- ifelse(fill, ifelse(x$side == "1", "BUY", "SELL"), NA_character_)
    effects <- ledgr_test_fill_effects(side, qty, as.numeric(x$price), as.numeric(x$fee))
    out[[s]] <- ledgr:::ledgr_accounting_rows(event_id = sprintf("%s_%04d", s, seq_len(n)), run_id = s,
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + seq_len(n), event_type = ifelse(fill, "FILL", "CASHFLOW"),
      instrument_id = paste0("I", x$pos), side = side, qty = qty, price = as.numeric(x$price), fee = as.numeric(x$fee),
      event_seq = seq_len(n), cash_delta = ifelse(fill, effects$cash_delta, 0),
      position_delta = ifelse(fill, effects$position_delta, qty),
      source = ifelse(fill, NA_character_, "opening_position"))
  }
  out
}
testthat::test_that("the stored fills reader projects the pin's recorded closes, opens, realized P&L and leg fees", {
  ledgr_test_claim("LCL-0721", block = "LTB-0721", rule = "contract-result-fills-and-sweep-restoration", kind = "reference",
                   faults = c("swapped_fee_split", "simple_admits_over", "simple_close_sign"))
  streams <- ledgr_test_frozen("fold-accounting-replay", "reader-streams.csv")
  test_con <- get_test_connection()
  on.exit(close_test_connection(test_con), add = TRUE)
  for (rows in replay_ledger(streams)) DBI::dbAppendTable(test_con$con, "ledger_events", rows)
  for (s in unique(streams$stream)) {
    x <- streams[streams$stream == s & streams$op == "fill", ]
    seq <- which(streams$op[streams$stream == s] == "fill")
    # Per recorded fill: a CLOSE leg for its closed quantity (its close fee,
    # its realized close), then an OPEN leg for its opened quantity (its open
    # fee, nothing realized).
    leg <- function(action, qty, fee, pnl) {
      keep <- as.numeric(qty) > 0
      data.frame(event_seq = as.character(seq[keep]), instrument_id = paste0("I", x$pos[keep]),
                 side = ifelse(x$side[keep] == "1", "BUY", "SELL"), action = action, qty = qty[keep], price = x$price[keep],
                 fee = fee[keep], realized_pnl = pnl[keep], stringsAsFactors = FALSE)
    }
    expected <- rbind(leg("CLOSE", x$close_qty, x$leg_close_fee, x$realized_close),
                      leg("OPEN", x$open_qty, x$leg_open_fee, rep("0", nrow(x))))
    expected <- expected[order(as.integer(expected$event_seq), expected$action, method = "radix"), ]
    rownames(expected) <- NULL
    bt <- ledgr:::new_ledgr_backtest(run_id = s, db_path = test_con$db_path, config = list(data = list(snapshot_id = s)))
    got <- as.data.frame(ledgr::ledgr_run_fills(bt))
    close(bt)
    # The reader's own order: events in sequence, a reversal's CLOSE leg
    # before its OPEN leg.
    testthat::expect_identical(ledgr_test_canonical(got, names(expected)), expected, label = s)
  }
})
testthat::test_that("the one preparer gives memory and table rows one block and refuses malformed stored rows", {
  ledgr_test_claim("LCL-0722", block = "LTB-0722", rule = "contract-execution-accounting-events", kind = "negative")
  rows <- ledgr:::ledgr_accounting_rows(event_id = paste0("e", 1:4), run_id = "r",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 0:3, event_type = c("CASHFLOW", "FILL", "FILL", "CASHFLOW"),
    instrument_id = "AAA", side = c(NA, "SELL", "BUY", NA), qty = c(10, 15, 5, NA), price = c(100, 120, 110, NA),
    fee = c(0, 5, 1, 0), event_seq = 1:4, cash_delta = c(0, 1795, -551, 500), position_delta = c(10, -15, 5, 0),
    source = c("opening_position", NA, NA, "corporate_action_cash"), source_fact_id = c(NA, NA, NA, "fact-cash-1"),
    entitled_quantity = c(NA, NA, NA, 10), gross_cash_per_parent_unit = c(NA, NA, NA, 50),
    amount_policy_id = c(NA, NA, NA, "cash_amount.v002"), posting_policy_id = c(NA, NA, NA, "cash_posting.v002"),
    late_arrival = c(NA, NA, NA, FALSE), affected_marked_exposure = c(NA, NA, NA, 0))
  prepare <- ledgr:::ledgr_prepare_accounting_events
  testthat::expect_identical(prepare(tibble::as_tibble(rows), "AAA"), prepare(rows, "AAA"))
  # Openings of any basis sign are openings (operation 3).
  for (basis in c(0, -5)) {
    testthat::expect_identical(prepare(within(rows[1L, ], {
      qty <- 1
      price <- basis
      position_delta <- 1
    }))$operation, 3L)
  }
  # One row of an opening of 10 and a sale of 15 at 120 (fee 5), made
  # malformed in one field, refuses with the pin's recorded class chain and
  # message (dev/test_cut/pin_refusals/fold-accounting-replay.R builds the same rows).
  malformed <- function(i, column, value) {
    row <- ledgr:::ledgr_accounting_rows(event_id = c("e1", "e2"), run_id = "r",
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 0:1, event_type = c("CASHFLOW", "FILL"), instrument_id = "AAA",
      side = c(NA, "SELL"), qty = c(10, 15), price = c(100, 120), fee = c(0, 5), event_seq = 1:2,
      cash_delta = c(0, 1795), position_delta = c(10, -15), source = c("opening_position", NA))[i, , drop = FALSE]
    row[[column]] <- value
    prepare(row)
  }
  ledgr_test_expect_refusal("fold-accounting-replay", "unknown_type", malformed(2L, "event_type", "FEE"))
  ledgr_test_expect_refusal("fold-accounting-replay", "unknown_side", malformed(2L, "side", "SHORT"))
  ledgr_test_expect_refusal("fold-accounting-replay", "zero_qty", malformed(2L, "qty", 0))
  ledgr_test_expect_refusal("fold-accounting-replay", "zero_price", malformed(2L, "price", 0))
  ledgr_test_expect_refusal("fold-accounting-replay", "negative_fee", malformed(2L, "fee", -1))
  ledgr_test_expect_refusal("fold-accounting-replay", "opening_moves_other_qty", malformed(1L, "position_delta", 1))
  # Replay projects positions forward across pulses: an alternating ladder
  # holds one unit after every buy and none after every sell.
  ladder <- ledgr_test_complete_fill_rows(data.frame(event_id = paste0("l", 1:200), run_id = "ladder",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 1:200, event_type = "FILL", instrument_id = "AAA",
    side = rep(c("BUY", "SELL"), 100), qty = 1, price = 10, fee = 0, event_seq = 1:200, stringsAsFactors = FALSE))
  replay <- ledgr:::ledgr_replay_accounting_events(prepare(ladder, "AAA"), initial_cash = 1000)
  projected <- ledgr:::ledgr_accounting_positions_at_pulses(replay, as.POSIXct("2020-01-01", tz = "UTC") + 1:200, "AAA")
  testthat::expect_identical(as.numeric(projected), rep(c(1, 0), 100))
})
testthat::test_that("the stored fills reader returns the full fills schema eagerly for an empty run", {
  ledgr_test_claim("LCL-0723", block = "LTB-0723", rule = "contract-result-fills-and-sweep-restoration", kind = "negative")
  test_con <- get_test_connection()
  on.exit(close_test_connection(test_con), add = TRUE)
  read <- function(run_id) {
    bt <- ledgr:::new_ledgr_backtest(run_id = run_id, db_path = test_con$db_path, config = list(data = list(snapshot_id = run_id)))
    on.exit(close(bt), add = TRUE)
    ledgr::ledgr_run_fills(bt)
  }
  DBI::dbAppendTable(test_con$con, "ledger_events", ledgr_test_complete_fill_rows(data.frame(event_id = "f1",
    run_id = "one", ts_utc = as.POSIXct("2020-01-01", tz = "UTC"), event_type = "FILL", instrument_id = "AAA", side = "BUY",
    qty = 1, price = 100, fee = 0, event_seq = 1L, stringsAsFactors = FALSE)))
  one <- read("one")
  empty <- read("none")
  testthat::expect_s3_class(empty, "tbl_df")
  testthat::expect_identical(nrow(empty), 0L)
  testthat::expect_identical(lapply(empty, class), lapply(one, class))
  testthat::expect_identical(formals(ledgr::ledgr_run_fills), as.pairlist(alist(bt = )))
})
# --- blocks with their own independent oracle ----------------------------------
# The pin has no record of the memory fold's legs, of a 50,002-row store or of
# result printing, so the blocks below keep their own oracle: the same run read
# two ways, the whole replay against the chunked read, or literals.
testthat::test_that("result and recovery readers reach stored events only through the one preparer and one forward replay", {
  ledgr_test_claim("LCL-0540", block = "LTB-0551", rule = "contract-execution-accounting-events", kind = "negative")
  # A source census of the readers (the forward ladder itself is LTB-0722's).
  text <- function(fn) paste(deparse(body(fn)), collapse = "\n")
  recovery <- text(ledgr:::ledgr_run_terminal_recovery_equity)
  testthat::expect_length(gregexpr("ledgr_replay_accounting_events", recovery, fixed = TRUE)[[1L]], 1L)
  testthat::expect_match(recovery, "ledgr_accounting_positions_at_pulses", fixed = TRUE)
  testthat::expect_false(grepl("ledgr_state_asof", recovery, fixed = TRUE), info = "terminal recovery replays once, not per pulse")
  headline <- text(ledgr:::ledgr_headline_closed_trade_count)
  for (call in c("ledgr_prepare_accounting_events", "ledgr_replay_accounting_events")) testthat::expect_match(headline, call, fixed = TRUE)
  testthat::expect_false(grepl("for (", headline, fixed = TRUE))
  for (fn in list(ledgr:::ledgr_corporate_action_held_unsupported, ledgr:::ledgr_corporate_action_composition_report,
                  ledgr:::ledgr_corporate_action_summary)) {
    testthat::expect_match(text(fn), "ledgr_prepare_accounting_events", fixed = TRUE)
  }
  testthat::expect_false(exists("ledgr_corporate_action_event_meta", envir = asNamespace("ledgr"), inherits = FALSE))
  sweep <- text(ledgr:::ledgr_sweep_run_candidate)
  testthat::expect_match(sweep, "output_handler$inline_summary", fixed = TRUE, info = "the sweep candidate keeps its live projection")
  testthat::expect_match(sweep, "ledgr_sweep_summary_from_ordered_events", fixed = TRUE)
})

# A one-candidate sweep and a durable run of the same experiment: review.
# ledgr-test-profile: review
testthat::test_that("the fold's own legs and the stored fills reader split each fill's fee identically", {
  ledgr_test_claim("LCL-1041", block = "LTB-1041", rule = "contract-result-fills-and-sweep-restoration", kind = "invariant",
                   faults = c("cost_columns_short", "fill_price_ulp", "drop_hold", "control_simple_unrelated_error"))
  # Buy 6, sell 3, sell 3 at a fixed fee of 0.1 on six daily bars: a closing
  # leg's fee 0.1 * close / (close + open) does not divide exactly.
  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 100 + 0:5, high = 101 + 0:5, low = 99 + 0:5,
                     close = 100 + 0:5, volume = 1000)
  targets <- stats::setNames(c(6, 6, 3, 0, 0, 0), format(ts, "%Y-%m-%d"))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    out <- ctx$flat()
    out[["AAA"]] <- targets[[substr(ctx$ts_utc, 1L, 10L)]]
    out
  }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_fixed_fee(0.1))
  # The fold's legs as the memory candidate builds them (pass-through record).
  fold <- list()
  leg_block <- ledgr:::ledgr_fill_leg_block
  testthat::with_mocked_bindings({
    sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
  }, ledgr_fill_leg_block = function(block, applied) {
    legs <- leg_block(block, applied)
    fold[[length(fold) + 1L]] <<- legs[c("event_seq", "action", "qty", "fee")]
    legs
  }, .package = "ledgr")
  testthat::expect_identical(as.character(sweep$status), "DONE")
  fold <- lapply(stats::setNames(nm = c("event_seq", "action", "qty", "fee")), function(k) unlist(lapply(fold, `[[`, k)))
  bt <- ledgr::ledgr_run(exp, run_id = "leg-fee-split")
  on.exit(close(bt), add = TRUE)
  reader <- ledgr::ledgr_results(bt, "fills")
  testthat::expect_identical(reader$action, c("OPEN", "CLOSE", "CLOSE"))
  testthat::expect_identical(as.numeric(reader$qty), c(6, 3, 3))
  testthat::expect_identical(list(as.integer(reader$event_seq), reader$action, as.numeric(reader$qty), as.numeric(reader$fee)),
                             list(as.integer(fold$event_seq), fold$action, as.numeric(fold$qty), as.numeric(fold$fee)))
})
# A 50,002-row ledger crosses the reader's fetch boundary: heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("the chunked fills reader returns the whole replay's rows across its fetch boundary", {
  ledgr_test_claim("LCL-0018", block = "LTB-0021", rule = "contract-result-fills-and-sweep-restoration", kind = "invariant")
  test_con <- get_test_connection()
  on.exit(close_test_connection(test_con), add = TRUE)
  # Three buys then three sells of one unit, repeated, at prices rising by 1e-6.
  n <- 50002L
  k <- seq_len(n)
  sides <- rep(c("BUY", "BUY", "BUY", "SELL", "SELL", "SELL"), length.out = n)
  prices <- 100 + k * 1e-6
  rows <- ledgr:::ledgr_accounting_rows(event_id = sprintf("ev_chunk_%05d", k), run_id = "chunk_boundary",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + k, event_type = "FILL", instrument_id = "AAA", side = sides, qty = 1,
    price = prices, fee = 0, event_seq = k, cash_delta = ifelse(sides == "BUY", -prices, prices),
    position_delta = ifelse(sides == "BUY", 1L, -1L))
  DBI::dbAppendTable(test_con$con, "ledger_events", rows)
  bt <- ledgr:::new_ledgr_backtest(run_id = "chunk_boundary", db_path = test_con$db_path,
                                   config = list(data = list(snapshot_id = "chunk_boundary")))
  on.exit(close(bt), add = TRUE)
  chunked <- ledgr::ledgr_run_fills(bt)
  whole <- ledgr:::ledgr_accounting_fills_from_replay(
    ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(rows, "AAA")),
    as.POSIXct(character(), tz = "UTC"))
  columns <- setdiff(names(chunked), "recording_pulse_ts_utc")
  testthat::expect_identical(chunked[, columns, drop = FALSE], whole[, columns, drop = FALSE])
  testthat::expect_true(all(is.na(chunked$recording_pulse_ts_utc)))
  testthat::expect_identical(chunked$event_seq, k)
})
testthat::test_that("metrics print and the summary answer on one screen, results before evidence, and change nothing", {
  ledgr_test_claim("LCL-0108", block = "LTB-0108", rule = "contract-result-read-surfaces", kind = "reference")
  metrics <- ledgr:::ledgr_new_metrics(list(total_return = 0.1, annualized_return = 0.2, volatility = 0.15, sharpe_ratio = 1.25,
    max_drawdown = -0.05, n_trades = 2L, win_rate = 0.5, avg_trade = 5, time_in_market = 0.75),
    ledgr:::ledgr_metric_kernel(context = ledgr::ledgr_metric_context()))
  # Metrics print as a labelled table of at most 15 lines and stay unchanged.
  before <- list(names(metrics), unclass(metrics), attributes(metrics), ledgr::ledgr_metric_context(metrics))
  output <- utils::capture.output(returned <- print(metrics))
  testthat::expect_lte(length(output), 15L)
  testthat::expect_identical(output[1:2], c("ledgr Metrics", "============="))
  labels <- c("Total Return:", "Annualized Return:", "Volatility (annual):", "Sharpe Ratio:", "Max Drawdown:", "Closed Trades:",
              "Win Rate:", "Avg Trade:", "Time in Market:")
  testthat::expect_identical(unname(vapply(labels, function(l) which(grepl(l, output, fixed = TRUE))[[1]], 1L)), 3:11)
  context_row <- output[grepl("^Context: risk-free ", output)]
  testthat::expect_length(context_row, 1L)
  testthat::expect_match(context_row, "annualization|periods/year")
  testthat::expect_match(context_row, "hash [0-9a-f]{12}$")
  testthat::expect_true("Scope: persisted equity prefix; use summary(bt) for completion-aware reporting" %in% output)
  testthat::expect_identical(returned, metrics)
  testthat::expect_identical(list(names(metrics), unclass(metrics), attributes(metrics), ledgr::ledgr_metric_context(metrics)), before)
  testthat::expect_type(unclass(metrics), "list")
  # Summary order on a mocked result: performance, then execution, then
  # corporate-action evidence, in at most 48 lines; an incomplete run with
  # completion evidence reports achieved-prefix metrics and withholds volatility.
  completion <- list(completion_evidence_available = FALSE, complete_performance = TRUE,
                     achieved_start_utc = as.POSIXct(NA, tz = "UTC"), achieved_end_utc = as.POSIXct(NA, tz = "UTC"))
  policy <- structure(list(corporate_action_fidelity = "not_supplied", price_basis = "undeclared"),
                      class = c("ledgr_corporate_action_summary", "list"))
  mocked <- structure(list(run_id = "summary-order", config = list()), class = c("ledgr_backtest", "list"))
  testthat::with_mocked_bindings({
    output <- utils::capture.output(summary(mocked))
    completion$completion_evidence_available <- TRUE
    completion$complete_performance <- FALSE
    completion$achieved_start_utc <- as.POSIXct("2020-01-01", tz = "UTC")
    completion$achieved_end_utc <- as.POSIXct("2020-01-03", tz = "UTC")
    prefix <- utils::capture.output(summary(mocked))
  }, ledgr_compute_metrics = function(...) metrics, ledgr_backtest_completion_info = function(...) completion,
  ledgr_backtest_warmup_diagnostics = function(...) ledgr:::ledgr_empty_warmup_diagnostics(),
  ledgr_execution_timing_provenance = function(...) {
    list(execution_timing_convention = "dense_bar_timestamp",
                                                         execution_timing_version = NULL)
  },
  ledgr_corporate_action_summary = function(...) policy, ledgr_run_sizing_summary = function(...) ledgr:::ledgr_sizing_summary_empty(),
  ledgr_backtest_off_session_bar_count = function(...) 0L, .package = "ledgr")
  testthat::expect_lte(length(output), 48L)
  at <- match(c("Performance Metrics:", "Execution Evidence:", "Corporate-Action Evidence:"), output)
  testthat::expect_true(at[[1L]] < at[[2L]] && at[[2L]] < at[[3L]])
  testthat::expect_false(any(grepl("Timing Version:      N/A", output, fixed = TRUE)))
  testthat::expect_identical(output[at[[3L]] + 1:3], c("Economic events: NOT SUPPLIED - returns may omit distributions",
    "Price basis: UNDECLARED - distribution double counting cannot be ruled out", "  Full policy record: ledgr_corporate_action_summary(bt)"))
  testthat::expect_false(any(grepl("  Setting ", output, fixed = TRUE)))
  testthat::expect_true(any(grepl("^Achieved-Prefix Metrics", prefix)))
  for (line in c("Total Return (prefix)", "Max Drawdown (prefix)", "Volatility (annual): withheld")) {
    testthat::expect_true(any(grepl(line, prefix, fixed = TRUE)), info = line)
  }
  # Prefix-only reporting follows completion evidence.
  only <- function(status, available, complete) {
    ledgr:::ledgr_summary_prefix_only(list(status = status, completion_evidence_available = available, complete_performance = complete))
  }
  testthat::expect_identical(c(only("FAILED", TRUE, FALSE), only("INCOMPLETE", TRUE, TRUE), only("INCOMPLETE", FALSE, FALSE)),
                             c(TRUE, FALSE, FALSE))
})

testthat::test_that("a run's print is read from stored evidence, fits one screen and leaves the handle unchanged", {
  ledgr_test_claim("LCL-0107", block = "LTB-0107", rule = "contract-result-read-surfaces", kind = "reference",
                   faults = c("zv_metrics_not_withheld", "fill_price_ulp"))
  # Four daily bars of AAA held at 1 from 1,000 of cash.
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3, open = 100 + 0:3,
                     high = 101 + 0:3, low = 99 + 0:3, close = 100 + 0:3, volume = 1000, stringsAsFactors = FALSE)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  daily <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- 1
    targets
  }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero()), list(), run_id = "daily-print")
  on.exit(close(daily), add = TRUE)
  m <- ledgr::ledgr_compute_metrics(daily)
  frozen <- unserialize(serialize(daily, NULL))
  # Print reads stored evidence: the metrics computation refuses meanwhile.
  testthat::with_mocked_bindings({
    output <- utils::capture.output(print(daily))
    completion <- ledgr:::ledgr_backtest_completion_info(daily)
    completion$completion_evidence_available <- TRUE
    completion$complete_performance <- FALSE
    prefix <- testthat::with_mocked_bindings(paste(utils::capture.output(print(daily)), collapse = "\n"),
                                             ledgr_run_completion_info = function(...) completion, .package = "ledgr")
  }, ledgr_compute_metrics = function(...) rlang::abort("print(bt) must not replay fills", class = "ledgr_print_replayed_fills"),
  .package = "ledgr")
  blob <- paste(output, collapse = "\n")
  testthat::expect_lte(length(output), 20L)
  for (fixed in c("Run ID:", "Opening Cash:", "Final Equity:", sprintf("%.2f%%", m$total_return * 100),
                  sprintf("%.2f%%", m$max_drawdown * 100), "Sizing coverage (pooled):", "Final actual invested exposure:",
                  "US equity daily (default)", "Economic events: NOT SUPPLIED - returns may omit distributions",
                  "Price basis: UNDECLARED - distribution double counting cannot be ruled out")) {
    testthat::expect_match(blob, fixed, fixed = TRUE)
  }
  for (pattern in c("Period:.*2020-01-01 to 2020-01-04", "Execution Clock:.*bar_native", sprintf("Closed Trades:.*%d", m$n_trades),
                    "Sizing intent coverage:.*unavailable")) {
    testthat::expect_match(blob, pattern)
  }
  testthat::expect_false(grepl("Execution Mode:", blob, fixed = TRUE))
  testthat::expect_identical(daily, frozen)
  testthat::expect_match(prefix, "Total Return (achieved prefix):", fixed = TRUE)
  testthat::expect_match(prefix, "Max Drawdown (achieved prefix):", fixed = TRUE)
  # An intraday period is labelled with full UTC times.
  testthat::expect_identical(ledgr:::ledgr_result_period_label(as.POSIXct("2020-01-01 09:30:00", tz = "UTC"),
    as.POSIXct("2020-01-01 12:30:00", tz = "UTC")), "2020-01-01T09:30:00Z to 2020-01-01T12:30:00Z")
  # The headline closed-trade count is the replay's closing legs: an opening
  # of 4, a sale of 10 (closes 4) and a buy of 9 (closes 6).
  events <- ledgr:::ledgr_accounting_rows(event_id = paste0("headline_", 1:3), run_id = "headline",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 1:3, event_type = c("CASHFLOW", "FILL", "FILL"), instrument_id = "AAA",
    side = c(NA, "SELL", "BUY"), qty = c(4, 10, 9), price = c(10, 12, 11), fee = 0, event_seq = 1:3,
    cash_delta = c(0, 120, -99), position_delta = c(4, -10, 9), source = c("opening_position", NA, NA), .n = 3L)
  replay <- ledgr:::ledgr_replay_accounting_events(ledgr:::ledgr_prepare_accounting_events(events))
  testthat::expect_identical(ledgr:::ledgr_headline_closed_trade_count(events), as.integer(sum(replay$close_qty > 0)))
})

# A second durable run whose S3 surfaces were in the heavy protocol before: review.
# ledgr-test-profile: review
testthat::test_that("a stored run's summary reads line by line as recorded and its S3 result surfaces are tidy tables", {
  ledgr_test_claim("LCL-1042", block = "LTB-1042", rule = "contract-result-read-surfaces", kind = "reference",
                   faults = "fill_price_ulp")
  # Six compact TEST_A bars held at 100.
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snap <- ledgr::ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = db_path)
  on.exit(ledgr::ledgr_snapshot_close(snap), add = TRUE)
  bt <- ledgr_test_run(snapshot = snap, strategy = function(ctx, params) c(TEST_A = 100), universe = "TEST_A",
                       start = "2020-01-01", end = "2020-01-06", db_path = db_path, cost_model = ledgr::ledgr_cost_zero())
  printed <- utils::capture.output(print(bt))
  testthat::expect_true(any(grepl("ledgr Backtest Results", printed)) && any(grepl("Run ID", printed)))
  testthat::expect_identical(utils::capture.output(summary(bt)), c(
    "ledgr Backtest Summary", "======================", "", "Performance Metrics:", "  Total Return:        -0.26%",
    "  Annualized Return:   -12.37%", "  Max Drawdown:        -0.35%", "", "Risk Metrics:", "  Risk-Free Rate:      0.00% annual",
    "  Annualization:       252 periods/year (US equity daily (default))", "  Volatility (annual): 2.66%",
    "  Sharpe Ratio:        -4.958", "", "Trade Statistics:", "  Closed Trades:       0", "  Win Rate:            N/A (no trades)",
    "  Avg Trade:           N/A (no trades)", "", "Exposure:", "  Time in Market:      83.33%", "", "Sizing Evidence:",
    "  Decision clock:                    accepted decision mark", "  Currency:                          USD",
    "  Aggregation:                       exposure-weighted across priced sizing rows",
    "  Evidenced decisions (may overlap): 0", "  Decisions with unavailable intent: 6",
    "  Decisions with no sizing instruction: 0", "  Rounded-to-zero instructions:      0",
    "  Coverage (pooled):                 N/A", "  Coverage (minimum decision):       N/A",
    "  Coverage (last decision):          N/A", "  Final actual invested exposure:    10.04% (final valued pulse)",
    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
    "    Requested value:                 NA", "    Post-guard pre-floor value:       NA",
    "    Rounded value:                   NA", "    Rounding difference:             NA", "", "Execution Evidence:",
    "  Execution Clock:      bar_native", "  Fill Timing:         dense_bar_timestamp", "", "Completion Evidence:",
    "  Status:           DONE", "  Requested Window: 2020-01-01T00:00:00Z to 2020-01-06T00:00:00Z",
    "  Achieved Window:  2020-01-01T00:00:00Z to 2020-01-06T00:00:00Z", "  Stop Reason:      none",
    "  Last Fully Valued: 2020-01-06T00:00:00Z", "  Last Executed:    2020-01-02T00:00:00Z", "  Performance:       complete",
    "  Affected IDs:      none recorded", "", "Corporate-Action Evidence:",
    "Economic events: NOT SUPPLIED - returns may omit distributions",
    "Price basis: UNDECLARED - distribution double counting cannot be ruled out",
    "  Full policy record: ledgr_corporate_action_summary(bt)"))
  eq <- tibble::as_tibble(bt, "equity")
  testthat::expect_s3_class(eq, "tbl_df")
  testthat::expect_true(all(c("running_max", "drawdown") %in% names(eq)))
  returns <- tibble::as_tibble(bt, "returns")
  testthat::expect_s3_class(returns, "tbl_df")
  testthat::expect_identical(names(returns), c("ts_utc", "equity", "period_return"))
  testthat::expect_s3_class(returns$ts_utc, "POSIXct")
  testthat::expect_equal(returns$equity, eq$equity)
  testthat::expect_true(is.na(returns$period_return[[1L]]))
  testthat::expect_equal(returns$period_return[-1L], ledgr:::compute_period_returns(eq$equity))
  retained <- ledgr:::ledgr_sweep_retained_returns_from_equity(eq[, c("ts_utc", "equity")], candidate_id = "candidate-1",
                                                               candidate_row = 1L)
  testthat::expect_equal(as.list(returns), as.list(retained[c("ts_utc", "equity", "period_return")]))
  result <- ledgr::ledgr_results(bt, what = "returns")
  testthat::expect_s3_class(result, "ledgr_result_returns")
  testthat::expect_s3_class(result, "ledgr_result_table")
  testthat::expect_identical(tibble::as_tibble(result), returns)
  fills <- tibble::as_tibble(bt, "fills")
  testthat::expect_s3_class(fills, "tbl_df")
  testthat::expect_true("realized_pnl" %in% names(fills))
  testthat::expect_s3_class(tibble::as_tibble(bt, what = "trades"), "tbl_df")
  ledger <- tibble::as_tibble(bt, "ledger")
  testthat::expect_s3_class(ledger, "tbl_df")
  testthat::expect_true("event_seq" %in% names(ledger))
  bench <- ledgr::ledgr_backtest_bench(bt)
  testthat::expect_s3_class(bench, "tbl_df")
  testthat::expect_true(all(c("component", "mean", "median", "p99") %in% names(bench)))
  # Invalid arguments and handles refuse with their classes.
  testthat::expect_error(ledgr::ledgr_compute_metrics(bt, metrics = "advanced"), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr::ledgr_backtest_bench(list()), class = "ledgr_invalid_backtest")
  testthat::expect_error(ledgr:::ledgr_backtest_open(list()), class = "ledgr_invalid_backtest")
  testthat::expect_error(ledgr:::close.ledgr_backtest(list(), cost_model = ledgr::ledgr_cost_zero()), class = "ledgr_invalid_backtest")
  testthat::expect_error(ledgr:::summary.ledgr_backtest(list(), cost_model = ledgr::ledgr_cost_zero()), class = "ledgr_invalid_backtest")
  testthat::expect_error(ledgr::ledgr_backtest_bench(ledgr:::new_ledgr_backtest("missing-telemetry", db_path, config = bt$config)),
                         class = "ledgr_invalid_args")
  testthat::expect_error(tibble::as_tibble(bt, "unknown"))
  testthat::expect_error(tibble::as_tibble(bt, type = "equity"), class = "rlib_error_dots_nonempty")
  refused <- rlang::catch_cnd(ledgr::ledgr_results(bt, what = "metrics"))
  testthat::expect_s3_class(refused, "ledgr_invalid_result_table")
  testthat::expect_match(conditionMessage(refused), "ledgr_compute_metrics", fixed = TRUE)
  refused <- rlang::catch_cnd(ledgr::ledgr_results(bt, what = "features"))
  testthat::expect_s3_class(refused, "ledgr_invalid_result_table")
  testthat::expect_match(conditionMessage(refused), "ledgr_pulse_snapshot", fixed = TRUE)
  testthat::expect_match(conditionMessage(refused), "ledgr_pulse_features", fixed = TRUE)
  testthat::expect_error(close(bt), NA)
})
# --- the lot kernel's FIFO arithmetic, by hand ------------------------------
#
# The pin's kernel streams (test-fold-accounting.R, test-fold-carrier.R) do
# not reach deep lot queues, fractional opposing lots or public runs over
# opening lots, so these keep their hand-computed values.
# Daily bars from 2020-01-01 at constant-per-day prices (open = high = low =
# close), volume 1000.
fifo_bars <- function(prices) {
  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (seq_along(prices[[1L]]) - 1L)
  do.call(rbind, lapply(names(prices), function(id) {
    data.frame(instrument_id = id, ts_utc = ts, open = prices[[id]],
    high = prices[[id]], low = prices[[id]], close = prices[[id]], volume = 1000, stringsAsFactors = FALSE)
  }))
}
# One run from the given opening; its CLOSE legs and reconstructed state.
fifo_opening_run <- function(prices, strategy, opening, run_id) {
  db_path <- ledgr_test_fresh_path(run_id)
  snapshot <- ledgr::ledgr_snapshot_from_df(fifo_bars(prices), db_path = db_path)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot = snapshot, strategy = strategy, opening = opening,
                                                 cost_model = ledgr::ledgr_cost_zero()), run_id = run_id)
  fills <- ledgr::ledgr_results(bt, what = "fills")
  close(bt)
  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  list(closes = fills[fills$action == "CLOSE", , drop = FALSE], rebuilt = ledgr::ledgr_state_reconstruct(run_id, opened$con))
}
# Two durable runs beside the kernel arithmetic: review.
# ledgr-test-profile: review
testthat::test_that("the lot kernel closes FIFO, reverses, drains deep and fractional queues and opening lots by hand arithmetic", {
  ledgr_test_claim("LCL-0016", block = "LTB-0019", rule = "contract-execution-fills-and-lots", kind = "reference",
                   faults = c("simple_admits_over", "simple_close_sign"))
  ns <- asNamespace("ledgr")
  lots <- function(book) {
    live <- ns$ledgr_lot_book_live(book, 1L)
    list(qty = live$qty, price = live$price)
  }
  # An opening of 10 at 100, sold 15 at 120 (fee 5), bought 2 at 110 (fee 1)
  # and 3 at 130.
  book <- ns$ledgr_lot_opening(ns$ledgr_lot_book(1L), 1L, 10, 100)$book
  out <- ns$ledgr_lot_fill(book, 1L, -1L, 15, 120, 5)
  book <- out$book
  testthat::expect_equal(out$applied$realized_close, 200)
  testthat::expect_equal(c(book$realized_pnl, book$net_by_inst[[1L]], book$total_cost_basis), c(195, -5, -600))
  testthat::expect_equal(lots(book), list(qty = -5, price = 120))
  out <- ns$ledgr_lot_fill(book, 1L, 1L, 2, 110, 1)
  book <- out$book
  testthat::expect_equal(out$applied$realized_close, 20)
  testthat::expect_equal(c(book$realized_pnl, book$net_by_inst[[1L]], book$total_cost_basis), c(214, -3, -360))
  book <- ns$ledgr_lot_fill(book, 1L, 1L, 3, 130, 0)$book
  testthat::expect_equal(c(book$realized_pnl, book$total_cost_basis, book$net_by_inst[[1L]]), c(184, 0, 0))
  testthat::expect_identical(ns$ledgr_lot_book_live_count(book, 1L), 0L)
  # 512 lots bought at 101..612 and sold one by one at 1000.
  deep <- ns$ledgr_lot_book(1L)
  prices <- seq_len(512) + 100
  for (p in prices) deep <- ns$ledgr_lot_fill(deep, 1L, 1L, 1, p, 0)$book
  for (p in prices) deep <- ns$ledgr_lot_fill(deep, 1L, -1L, 1, 1000, 0)$book
  testthat::expect_equal(c(deep$realized_pnl, deep$total_cost_basis), c(sum(1000 - prices), 0))
  testthat::expect_identical(ns$ledgr_lot_book_live_count(deep, 1L), 0L)
  testthat::expect_false(any(c("cash", "positions") %in% names(deep)))
  # A fractional multi-lot reversal: the live lots, not a separate scalar, say
  # how much a fill closes; live lots keep one sign and sum to the position.
  frac <- ns$ledgr_lot_book(1L)
  side <- c(rep("SELL", 4), rep("BUY", 2), "SELL")
  qty <- c(2.117, 0.129, 0.520, 2.254, 4.151, 1.016, 0.500)
  price <- c(54.45, 28.01, 29.28, 47.48, 40.96, 16.13, 20)
  for (i in seq_along(qty)) {
    frac <- ns$ledgr_lot_fill(frac, 1L, ns$ledgr_lot_side(side[[i]]), qty[[i]], price[[i]], 0)$book
    live <- lots(frac)$qty
    scale <- abs(c(frac$net_by_inst[[1L]], live))
    testthat::expect_lte(abs(frac$net_by_inst[[1L]] - sum(live)), 4 * .Machine$double.eps * max(c(1, scale[is.finite(scale)])))
    testthat::expect_lte(length(unique(sign(live))), 1L)
  }
  testthat::expect_equal(c(frac$realized_pnl, frac$total_cost_basis), c(57.65642, -7.06), tolerance = 1e-12)
  testthat::expect_equal(lots(frac), list(qty = -0.353, price = 20), tolerance = 1e-12)
  # Close and open quantities: AAA long 3.5 (2 at 100, 1.5 at 102) sold 2 is a
  # pure close; sold 5 closes 3.5 and opens 1.5. Signed openings +2 and -1
  # sold 2 close 2, open nothing and finish at -1.
  held <- ns$ledgr_lot_fill(ns$ledgr_lot_fill(ns$ledgr_lot_book(3L), 1L, 1L, 2, 100, 0.5)$book, 1L, 1L, 1.5, 102, 0)$book
  held <- ns$ledgr_lot_fill(held, 2L, -1L, 3, 50, 0.25)$book
  split <- function(out) c(out$applied$close_qty, out$applied$open_qty)
  testthat::expect_identical(split(ns$ledgr_lot_fill(held, 1L, -1L, 2, 105)), c(2, 0))
  testthat::expect_identical(split(ns$ledgr_lot_fill(held, 1L, -1L, 5, 105)), c(3.5, 1.5))
  signed <- ns$ledgr_lot_book_from_opening("S", lots = list(instrument_id = c("S", "S"), qty = c(2, -1), price = c(10, 10)))
  out <- ns$ledgr_lot_fill(signed, 1L, -1L, 2, 10)
  testthat::expect_identical(out$book$net_by_inst, -1)
  testthat::expect_identical(split(out), c(2, 0))
  # The kernel computes no cash: no kernel function names a cash symbol (a
  # planted cash statement is seen), and an opening of 3 at 12 replays with
  # its zero cash effect (a replay charging the opening's notional is seen).
  kernel <- c("ledgr_lot_apply", "ledgr_lot_opening", "ledgr_lot_fill", "ledgr_lot_disposition", "ledgr_lot_input",
              "ledgr_lot_applied", "ledgr_lot_blocks", "ledgr_lot_simple", "ledgr_lot_general", "ledgr_lot_first_failure",
              "ledgr_lot_fill_checked")
  cash_names <- function(f) grep("cash", all.names(body(f)), value = TRUE)
  testthat::expect_length(unlist(lapply(mget(kernel, envir = ns), cash_names)), 0L)
  planted <- ns$ledgr_lot_general
  body(planted) <- as.call(c(as.name("{"), str2lang("cash <- cash - qty * price"), as.list(body(planted))[-1L]))
  testthat::expect_gt(length(cash_names(planted)), 0L)
  opening <- ns$ledgr_prepare_accounting_events(ns$ledgr_accounting_rows(event_id = "o1", run_id = "r",
    ts_utc = as.POSIXct("2020-01-02", tz = "UTC"), event_type = "CASHFLOW", instrument_id = "AAA", side = NA_character_,
    qty = 3, price = 12, fee = 0, event_seq = 1L, source = "opening_position", cash_delta = 0, position_delta = 3), "AAA")
  cash_after <- function(replay) replay(opening, initial_cash = 100)$cash_after
  testthat::expect_identical(cash_after(ns$ledgr_replay_accounting_events), 100)
  charged <- ns$ledgr_replay_accounting_events
  body(charged) <- str2lang(sub("ledgr_cash_scan(initial_cash, prepared$cash_delta)",
    "ledgr_cash_scan(initial_cash, prepared$cash_delta - prepared$lot_qty * prepared$lot_price)",
    paste(deparse(body(charged), width.cutoff = 500L), collapse = "\n"), fixed = TRUE))
  testthat::expect_false(identical(cash_after(charged), 100))
  # Public runs over opening lots. An opening of 50 at 40 accumulated to 100
  # at 60, sold 50 at 70 and 50 at 80: the opening lot drains first.
  run <- fifo_opening_run(list(AAA = c(60, 60, 70, 80)),
    function(ctx, params) {
      targets <- ctx$hold()
      by_ts <- c("2020-01-01T00:00:00Z" = 100, "2020-01-02T00:00:00Z" = 50, "2020-01-03T00:00:00Z" = 0)
      if (ctx$ts_utc %in% names(by_ts)) targets["AAA"] <- unname(by_ts[[ctx$ts_utc]])
      targets
    }, ledgr::ledgr_opening(cash = 10000, positions = c(AAA = 50), cost_basis = c(AAA = 40)), "fifo-opening-accumulation")
  testthat::expect_equal(run$closes$qty, c(50, 50))
  testthat::expect_equal(run$closes$price, c(70, 80))
  testthat::expect_equal(run$closes$realized_pnl, c(1500, 1000))
  testthat::expect_equal(run$rebuilt$positions$qty[run$rebuilt$positions$instrument_id == "AAA"], 0)
  testthat::expect_equal(run$rebuilt$equity_curve$realized_pnl[[nrow(run$rebuilt$equity_curve)]], 2500)
  # AAA 100 at 50 and BBB 200 at 30 sold flat at 60 and 40 keep their own lots.
  run <- fifo_opening_run(list(AAA = c(60, 60, 60), BBB = c(40, 40, 40)), function(ctx, params) ctx$flat(),
    ledgr::ledgr_opening(cash = 10000, positions = c(AAA = 100, BBB = 200), cost_basis = c(AAA = 50, BBB = 30)),
    "fifo-opening-multi-instrument")
  closes <- run$closes[order(run$closes$instrument_id), , drop = FALSE]
  testthat::expect_identical(closes$instrument_id, c("AAA", "BBB"))
  testthat::expect_equal(closes$qty, c(100, 200))
  testthat::expect_equal(closes$realized_pnl, c(1000, 2000))
  testthat::expect_equal(run$rebuilt$equity_curve$realized_pnl[[nrow(run$rebuilt$equity_curve)]], 3000)
})
