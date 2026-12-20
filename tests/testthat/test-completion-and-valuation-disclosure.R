# contracts.md#contract-result-completion-and-valuation, and the comparison
# clause of contracts.md#contract-persistence-run-discovery (no execution mode)
# Stored DONE selection, economic execution times and print-only formatting.

test_that("comparison excludes unfinished runs and explicit selection refuses them", {
  fixture <- mixed_result_experiment()
  for (mode in c("clean", "freeze", "refuse")) {
    bt <- ledgr::ledgr_run(fixture$exp, params = list(mode = mode, qty = 1), run_id = mode)
    close(bt)
  }
  expect_error(ledgr::ledgr_run(fixture$exp, params = list(mode = "error", qty = 1), run_id = "error"),
    "deliberate candidate failure")
  cmp <- ledgr::ledgr_run_compare(fixture$snapshot)
  expect_setequal(cmp$run_id, c("clean", "freeze"))
  expect_identical(attr(cmp, "selection_counts")[c("attempted", "done", "incomplete", "failed")],
    list(attempted = 4L, done = 2L, incomplete = 1L, failed = 1L))
  printed <- utils::capture.output(print(cmp))
  expect_true(any(grepl("4 runs attempted:\\s+2 done,\\s+1 incomplete,\\s+1 failed", printed)))
  expect_true(any(grepl("Fill timing comparable:\\s+yes\\s+\\(same_timing_convention\\)", printed)))
  expect_identical(cmp$execution_timing_version, c(2L, 2L))
  expect_identical(cmp$execution_timing_convention, rep("availability_open_v2", 2L))
  for (id in c("refuse", "error")) {
    expect_error(ledgr::ledgr_run_compare(fixture$snapshot, run_ids = id),
      "ledgr_run_info", class = "ledgr_run_not_complete")
  }
  ordered <- ledgr::ledgr_run_compare(fixture$snapshot, run_ids = c("freeze", "clean", "freeze"))
  expect_identical(ordered$run_id, c("freeze", "clean", "freeze"))
  expect_type(ordered$total_return, "double")
  expect_type(ordered$sharpe_ratio, "double")
  expect_true(isTRUE(attr(ordered, "fill_timing_comparable")))
  expect_type(attr(ordered, "fill_timing_comparability_reason"), "character")
  expect_type(ledgr::ledgr_run_info(fixture$snapshot, "clean")$tags, "character")
  before <- ordered$config_hash
  ledgr::ledgr_run_tag(fixture$snapshot, "clean", "analysis")
  tagged <- ledgr::ledgr_run_compare(fixture$snapshot, run_ids = c("freeze", "clean", "freeze"))
  expect_type(ledgr::ledgr_run_info(fixture$snapshot, "clean")$tags, "character")
  expect_match(ledgr::ledgr_run_info(fixture$snapshot, "clean")$tags, "analysis")
  expect_identical(tagged$config_hash, before)
  expect_identical(tagged$total_return, ordered$total_return)
  incomplete <- ledgr::ledgr_run_open(fixture$snapshot, "refuse")
  on.exit(close(incomplete), add = TRUE)
  completion <- ledgr::ledgr_run_completion(incomplete)
  expect_identical(completion$complete_performance, FALSE)
  expect_identical(completion$stop_reason, "terminal_settlement_unsupported")
  info <- ledgr::ledgr_run_info(fixture$snapshot, "refuse")
  at <- function(x) as.POSIXct(x, tz = "UTC")
  expect_identical(info[c("requested_start_utc", "requested_end_utc", "achieved_start_utc", "achieved_end_utc",
    "last_fully_valued_ts_utc", "last_executed_ts_utc")], list(requested_start_utc = at("2020-01-01 16:00:00"),
    requested_end_utc = at("2020-01-10 16:00:00"), achieved_start_utc = at("2020-01-01 16:00:00"),
    achieved_end_utc = at("2020-01-03 16:00:00"), last_fully_valued_ts_utc = at("2020-01-03 16:00:00"),
    last_executed_ts_utc = at("2020-01-02 09:30:00")))
  expect_identical(info$affected_instrument_ids, "B")
  expect_identical(info$complete_performance, FALSE)
  withheld <- ledgr::ledgr_compute_metrics(incomplete)
  expect_identical(withheld$annualized_return, NA_real_)
  expect_identical(withheld$volatility, NA_real_)
  expect_identical(withheld$sharpe_ratio, NA_real_)
})

# Routed by LDG-3309 (contracts.md#contract-persistence-run-discovery, LR-12):
# the retired execution mode is absent from the comparison and its print.
test_that("the run comparison and its print carry no execution mode", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  cmp <- ledgr::ledgr_run_compare(snapshot)
  expect_identical(cmp$run_id, "result")
  expect_identical(cmp$final_equity, 1001)
  expect_false(any(grepl("mode", names(cmp), ignore.case = TRUE)))
  printed <- capture.output(print(cmp))
  expect_true(any(grepl("result", printed, fixed = TRUE)))
  expect_false(any(grepl("mode", printed, ignore.case = TRUE)))
})

test_that("run info, reopened summaries and comparisons disclose timing conventions, and differing conventions are not comparable", {
  bar <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  close(bar)
  bar_snapshot <- ledgr::ledgr_snapshot_open(bar$db_path, bar$config$data$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(bar_snapshot), add = TRUE)
  declared_snapshot <- availability_snapshot(list(AAA = c(10, 11, 12)))
  on.exit(ledgr::ledgr_snapshot_close(declared_snapshot), add = TRUE)
  declared <- ledgr::ledgr_run(ledgr::ledgr_experiment(declared_snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero()), run_id = "declared")
  close(declared)
  timing <- c("execution_timing_version", "execution_timing_convention")
  bar_info <- ledgr::ledgr_run_info(bar_snapshot, "result")
  declared_info <- ledgr::ledgr_run_info(declared_snapshot, "declared")
  expect_identical(bar_info[timing], list(execution_timing_version = NA_integer_,
    execution_timing_convention = "dense_bar_timestamp"))
  expect_identical(declared_info[timing], list(execution_timing_version = 2L,
    execution_timing_convention = "availability_open_v2"))
  summary_lines <- function(snapshot, run_id) {
    reopened <- ledgr::ledgr_run_open(snapshot, run_id)
    on.exit(close(reopened), add = TRUE)
    trimws(utils::capture.output(summary(reopened)))
  }
  bar_summary <- summary_lines(bar_snapshot, "result")
  expect_true(any(grepl("^Fill Timing:\\s+dense_bar_timestamp$", bar_summary)))
  expect_false(any(startsWith(bar_summary, "Timing Version:")))
  declared_summary <- summary_lines(declared_snapshot, "declared")
  expect_true(any(grepl("^Fill Timing:\\s+availability_open_v2$", declared_summary)))
  expect_true(any(grepl("^Timing Version:\\s+2$", declared_summary)))
  bar_cmp <- ledgr::ledgr_run_compare(bar_snapshot)
  expect_identical(bar_cmp$execution_timing_convention, "dense_bar_timestamp")
  expect_identical(bar_cmp$execution_timing_version, NA_integer_)
  # Runs of two stores cannot share one comparison table; the selected-set
  # rule is read with their recorded conventions.
  expect_identical(ledgr:::ledgr_fill_timing_comparison(list(bar_info[timing], declared_info[timing])),
    list(comparable = FALSE, reason = "mixed_timing_conventions"))
  expect_identical(ledgr:::ledgr_fill_timing_comparison(list(declared_info[timing], declared_info[timing])),
    list(comparable = TRUE, reason = "same_timing_convention"))
  # A stored config recording another timing version, supplied at the storage
  # boundary, reads as an unknown convention and is never inferred.
  close(ledgr::ledgr_run(ledgr::ledgr_experiment(declared_snapshot, function(ctx, params) c(AAA = 2),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero()), run_id = "other"))
  DBI::dbExecute(ledgr:::get_connection(declared_snapshot), paste("UPDATE runs SET config_json = replace(config_json,",
    "'\"execution_timing_version\":2', '\"execution_timing_version\":3') WHERE run_id = 'other'"))
  expect_identical(ledgr::ledgr_run_info(declared_snapshot, "other")[timing],
    list(execution_timing_version = NA_integer_, execution_timing_convention = "unknown"))
  mixed <- ledgr::ledgr_run_compare(declared_snapshot)
  expect_identical(mixed$execution_timing_convention, c("availability_open_v2", "unknown"))
  expect_false(attr(mixed, "fill_timing_comparable"))
  expect_identical(attr(mixed, "fill_timing_comparability_reason"), "unknown_timing_convention")
  expect_true(any(grepl("Fill timing comparable:\\s+no\\s+\\(unknown_timing_convention\\)",
    utils::capture.output(print(mixed)))))
})

test_that("declared-session fills keep economic opens and derive recording closes without duplicating equity", {
  snapshot <- availability_snapshot(list(A = c(10, 11, 12), B = c(20, 21, 22)),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(A = 1, B = 2),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_run_fills(bt)
  expect_identical(fills$ts_utc, rep(as.POSIXct("2020-01-02 09:30:00", tz = "UTC"), 2))
  expect_identical(fills$recording_pulse_ts_utc, rep(as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), 2))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(1000, 1000, 1003))
  expect_equal(ledgr::ledgr_compute_metrics(bt)$n_trades, 0L)
})

test_that("compact date display leaves returned timestamp instants and types intact", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  table <- ledgr::ledgr_results(bt, "equity")
  before <- table$ts_utc
  withr::local_options(list(ledgr.print_ts_utc = "auto"))
  compact <- capture.output(print(table))
  expect_false(any(grepl("00:00:00", compact, fixed = TRUE)))
  options(ledgr.print_ts_utc = "datetime")
  expect_true(any(grepl("00:00:00", capture.output(print(table)), fixed = TRUE)))
  expect_identical(table$ts_utc, before)
  expect_s3_class(tibble::as_tibble(table)$ts_utc, "POSIXct")
  expect_identical(attr(table$ts_utc, "tzone"), "UTC")
  options(ledgr.print_ts_utc = "date")
  expect_error(print(table), class = "ledgr_invalid_option")
})

# LDG-2984 / LDG-3207: association depends on the configured session axis,
# and unknown or ambiguous openings remain missing rather than restamped.
test_that("missing and ambiguous fill associations remain typed UTC missing instants", {
  sessions <- data.frame(status = "open",
    session_open = as.POSIXct(c("2020-01-01 09:30:00", "2020-01-02 09:30:00"), tz = "UTC"),
    session_close = as.POSIXct(c("2020-01-01 16:00:00", "2020-01-02 16:00:00"), tz = "UTC"))
  fills <- data.frame(event_seq = 1:2,
    ts_utc = as.POSIXct(c("2020-01-02 09:30:00", "2020-01-03 09:30:00"), tz = "UTC"), instrument_id = "A")
  timing <- list(execution_timing_convention = "availability_open_v2", execution_timing_version = 2L)
  expect_identical(ledgr:::ledgr_fill_recording_pulses_from_sessions(fills, sessions, timing),
    as.POSIXct(c("2020-01-02 16:00:00", NA_character_), tz = "UTC"))
  ambiguous <- rbind(sessions, sessions[2L, ])
  missing <- as.POSIXct(rep(NA_real_, 2), origin = "1970-01-01", tz = "UTC")
  expect_identical(ledgr:::ledgr_fill_recording_pulses_from_sessions(fills, ambiguous, timing), missing)
  expect_identical(ledgr:::ledgr_fill_recording_pulses_from_sessions(fills, sessions[FALSE, ], timing), missing)
})

# LDG-3360: a completed window could hide rejected purchases in every headline.
test_that("cash refusals count primary execution reasons on live and reopened runs", {
  check <- function(snapshot, strategy, expected_ids, id, fee = 0, stopped = FALSE) {
    on.exit(ledgr::ledgr_snapshot_close(snapshot))
    opening <- if (stopped) {
      ledgr::ledgr_opening(50, positions = c(AAA = 2), cost_basis = c(AAA = 10))
    } else {
      ledgr::ledgr_opening(50)
    }
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = opening,
      cost_model = if (fee > 0) ledgr::ledgr_cost_fixed_fee(fee) else ledgr::ledgr_cost_zero(),
      valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
    bt <- ledgr::ledgr_run(exp, run_id = id)
    on.exit(close(bt), add = TRUE, after = FALSE)
    expected <- length(expected_ids)
    for (reopen in c(FALSE, TRUE)) {
      if (reopen) {
        close(bt)
        bt <- ledgr::ledgr_run_open(snapshot, id)
      }
      d <- ledgr::ledgr_results(bt, "diagnostics")
      if (!reopen) original <- d else expect_identical(d, original)
      rejected <- d$stage == "execution" & d$outcome == "no_fill"
      expect_identical(d$instrument_id[rejected & d$reason_code == "insufficient_cash"], expected_ids)
      if (id == "halt") {
        expect_identical(d$reason_code[rejected], "trading_halted")
        expect_identical(d$reasons[rejected], "trading_halted|insufficient_cash")
      }
      if (id == "mixed") expect_identical(ledgr::ledgr_results(bt, "fills")$instrument_id, "AAA")
      co <- ledgr::ledgr_run_completion(bt)
      expect_identical(co$completion_status, if (stopped) "INCOMPLETE" else "DONE")
      expect_identical(co$affected_instrument_ids, if (stopped) "AAA" else character())
      expect_identical(co$insufficient_cash_count, expected)
      check_display <- function(display, object) {
        lines <- capture.output(result <- withVisible(display))
        expect_false(result$visible)
        expect_identical(result$value, object)
        line <- grep("insufficient_cash", lines, value = TRUE, fixed = TRUE)
        expect_length(line, 1L)
        expect_match(line, paste0("\\b", expected, "\\b"))
        if (expected > 0L) expect_match(line, "diagnostics")
      }
      check_display(print(bt), bt)
      check_display(summary(bt), bt)
      check_display(print(co), co)
    }
    info <- ledgr::ledgr_run_info(snapshot, id)
    expect_false("insufficient_cash_count" %in% names(info))
    expect_false(any(grepl("insufficient_cash", capture.output(print(info)), fixed = TRUE)))
  }

  # 5 * 10 fits exactly until the fee. Holding requests no purchase.
  check(availability_snapshot(list(AAA = c(10, 10))), function(ctx, params) c(AAA = 5), "AAA", "fee", fee = 1)
  check(availability_snapshot(list(AAA = rep(10, 3))), function(ctx, params) ctx$hold(), character(), "hold")
  # Two executions. At six each neither fits. At four, AAA fills once and BBB fails twice.
  pair <- function() availability_snapshot(list(AAA = rep(10, 3), BBB = rep(10, 3)))
  check(pair(), function(ctx, params) c(AAA = 6, BBB = 6), rep(c("AAA", "BBB"), 2), "repeated")
  check(pair(), function(ctx, params) c(AAA = 4, BBB = 4), c("BBB", "BBB"), "mixed")
  # The second refusal executes on the session where AAA exhausts its valuation horizon.
  check(availability_snapshot(list(AAA = c(10, 10, NA, 10), BBB = rep(10, 4))),
    function(ctx, params) c(AAA = 2, BBB = 6), c("BBB", "BBB"), "stop", stopped = TRUE)

  day <- as.POSIXct("2020-01-01", tz = "UTC")
  status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", source = "venue",
    status = c("active", "halted"), effective_from = day + c(0, 86400),
    effective_to = day + c(86400, NA_real_), knowledge_time = day + c(-86400, 86400)))
  check(availability_snapshot(list(AAA = c(10, 100)), families = list(status)),
    function(ctx, params) if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(AAA = 4) else ctx$hold(),
    character(), "halt")
})
