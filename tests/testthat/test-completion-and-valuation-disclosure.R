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
  completion <- summary(incomplete, what = "completion")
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
  DBI::dbExecute(ledgr:::get_connection(declared_snapshot),
    "UPDATE runs SET execution_timing_version = 3 WHERE run_id = 'other'")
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

test_that("both first screens lead with the run status and show each contracted disclosure once", {
  # AAA has no mark on day 3 under a zero-session horizon, so the run stops
  # INCOMPLETE; BBB's six shares never fit the cash.
  snapshot <- availability_snapshot(list(AAA = c(10, 10, NA, 10), BBB = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 2, BBB = 6),
    opening = ledgr::ledgr_opening(50, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "first-screen")
  on.exit(close(bt), add = TRUE)
  withr::local_options(width = 80L)
  shown <- capture.output(print(summary(bt)))
  expect_identical(shown, c(
    "first-screen | INCOMPLETE (valuation_horizon_exhausted)",
    "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs",
    "Total Return: 0.00% (achieved prefix)",
    "Withheld: annualized_return, volatility, sharpe_ratio",
    "2 cash refusals (insufficient_cash)",
    "Economic events: NOT SUPPLIED - returns may omit distributions",
    "",
    "First cash refusal: ledgr_run_explain(bt, \"BBB\", \"2020-01-01 16:00:00\")",
    "See ledgr_results(bt, \"diagnostics\").",
    "",
    "Achieved-Prefix Metrics (2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z):",
    "  Total Return (prefix):    0.00%",
    "  Annualized Return:        withheld (achieved window is shorter than requested)",
    "  Max Drawdown (prefix):    0.00%",
    "",
    "Risk Metrics:",
    "  Risk-Free Rate:      0.00% annual",
    "  Annualization:       252 periods/year (US equity daily (default))",
    "  Volatility (annual): withheld (achieved window is shorter than requested)",
    "  Sharpe Ratio:        withheld (achieved window is shorter than requested)",
    "",
    "Trade Statistics:",
    "  Closed Trades:       0",
    "  Win Rate:            N/A (no trades)",
    "  Avg Trade:           N/A (no trades)",
    "",
    "Exposure:",
    "  Time in Market:      100.00%",
    "",
    "Sizing Evidence:",
    "  Decision clock:                    accepted decision mark",
    "  Currency:                          USD",
    "  Aggregation:                       exposure-weighted across priced sizing rows",
    "  Evidenced decisions (may overlap): 0",
    "  Decisions with unavailable intent: 2",
    "  Decisions with no sizing instruction: 0",
    "  Rounded-to-zero instructions:      0",
    "  Coverage (pooled):                 N/A",
    "  Coverage (minimum decision):       N/A",
    "  Coverage (last decision):          N/A",
    "  Final actual invested exposure:    28.57% (final valued pulse)",
    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
    "    Requested value:                 NA",
    "    Post-guard pre-floor value:       NA",
    "    Rounded value:                   NA",
    "    Rounding difference:             NA",
    "",
    "Execution Evidence:",
    "  Execution Clock:      declared_sessions",
    "  Fill Timing:         availability_open_v2",
    "  Timing Version:      2",
    "  Quantity steps: whole units (default).",
    "  Steps govern the sizing verbs; raw and risk targets stay literal.",
    "",
    "Valuation Evidence:",
    "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)",
    "  Universe:                    fixed basket",
    "  Stale-mark horizon:          0 sessions (declared)",
    "  Exhausted marks:             refuse",
    "  Stale instrument-sessions:   0",
    "  Frozen instrument-sessions:  0",
    "  Longest freeze:              0 sessions",
    "  Max frozen value:            0",
    "  Max frozen weight:           0.00%",
    "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
    "  Return if frozen worthless:  not applicable",
    "",
    "History Policy:",
    "  Price carry:                 5 sessions (default)",
    "  Output carry:                off (default)",
    "  Segment limit:               4 per fact, at least 16 (default)",
    "",
    "Completion Evidence:",
    "  Status:           INCOMPLETE",
    "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
    "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
    "  Last Fully Valued: 2020-01-02T16:00:00Z",
    "  Last Executed:    unknown",
    "  Performance:       incomplete",
    "  Affected IDs:      AAA",
    "",
    "Corporate-Action Evidence:",
    "Price basis: split_adjusted (declared)",
    "  Full policy record: summary(bt, what = \"actions\")"
  ))
  printed <- capture.output(print(bt))
  expect_identical(printed, c(
    "first-screen",
    "INCOMPLETE (valuation_horizon_exhausted) 2020-01-01 16:00:00 to 2020-01-02",
    "  16:00:00 UTC",
    "summary(bt, what = \"completion\")",
    "2 cash refusals (insufficient_cash)",
    "",
    "Opening Cash: $50.00",
    "Final Equity: $70.00",
    "Total Return (achieved prefix): 0.00%",
    "Max Drawdown (achieved prefix): 0.00%",
    "Closed Trades: 0",
    "First cash refusal: ledgr_run_explain(bt, \"BBB\", \"2020-01-01 16:00:00\")",
    "See ledgr_results(bt, \"diagnostics\").",
    "",
    "Economic events: NOT SUPPLIED - returns may omit distributions",
    "Price basis: split_adjusted (declared)",
    "Valuation: STOPPED - 1 holding without a permissible mark at",
    "  2020-01-03T16:00:00Z (AAA)",
    "Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared)",
    "History policy: price carry 5 sessions (default); output carry off (default);",
    "  segment limit 4 per fact, at least 16 (default)",
    "",
    "Execution Clock: declared_sessions",
    "Sizing coverage (pooled): N/A",
    "Final actual invested exposure: 28.57%",
    "Sizing intent coverage: unavailable (raw quantity targets)",
    "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
    "  bars/year)",
    "",
    "Use summary(bt) for metrics and evidence"
  ))
  route <- printed[[which(printed == 'summary(bt, what = "completion")')]]
  expect_identical(eval(parse(text = route)), summary(bt, what = "completion"))
  # A frozen holding written off by assumption: the warning keeps one lead
  # line before the return, and its details follow the lead.
  frozen_snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA, NA), CLOCK = rep(1, 5)),
    families = list(availability_terminal("AAA", day = 4L)))
  on.exit(ledgr::ledgr_snapshot_close(frozen_snapshot), add = TRUE)
  long_id <- strrep("a", 64L)
  frozen <- ledgr::ledgr_run(ledgr::ledgr_experiment(frozen_snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "freeze"), cost_model = ledgr::ledgr_cost_zero()),
    run_id = long_id)
  on.exit(close(frozen), add = TRUE)
  shown <- capture.output(print(summary(frozen)))
  expect_identical(shown, c(
    paste(long_id, "| DONE"),
    "Window: 2020-01-01 16:00:00 to 2020-01-05 16:00:00 UTC, as requested",
    "WARNING: assumption-backed: frozen marks, assumed terminal outcomes; see below.",
    "Total Return: -16.67% (requested window)",
    "0 cash refusals (insufficient_cash)",
    "Economic events: MODELED - configured settlement conventions were exercised",
    "",
    "Assumption details:",
    "  Frozen valuation: 1 holding carried at the last close beyond max_sessions = 0 for 2 instrument-sessions (exhausted = \"freeze\", the default).",
    "  Assumed terminal outcomes: 1.",
    "    AAA 2020-01-04: default: assumed worthless (frozen_terminal_position = \"write_off\", the research default).",
    "",
    "Performance Metrics:",
    "  Total Return:        -16.67%",
    "  Annualized Return:   -100.00%",
    "  Max Drawdown:        -16.67%",
    "",
    "Risk Metrics:",
    "  Risk-Free Rate:      0.00% annual",
    "  Annualization:       252 periods/year (US equity daily (default))",
    "  Volatility (annual): 132.29%",
    "  Sharpe Ratio:        -7.937",
    "",
    "Trade Statistics:",
    "  Closed Trades:       0",
    "  Win Rate:            N/A (no trades)",
    "  Avg Trade:           N/A (no trades)",
    "",
    "Exposure:",
    "  Time in Market:      60.00%",
    "",
    "Sizing Evidence:",
    "  Decision clock:                    accepted decision mark",
    "  Currency:                          USD",
    "  Aggregation:                       exposure-weighted across priced sizing rows",
    "  Evidenced decisions (may overlap): 0",
    "  Decisions with unavailable intent: 5",
    "  Decisions with no sizing instruction: 0",
    "  Rounded-to-zero instructions:      0",
    "  Coverage (pooled):                 N/A",
    "  Coverage (minimum decision):       N/A",
    "  Coverage (last decision):          N/A",
    "  Final actual invested exposure:    0.00% (final valued pulse)",
    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
    "    Requested value:                 NA",
    "    Post-guard pre-floor value:       NA",
    "    Rounded value:                   NA",
    "    Rounding difference:             NA",
    "",
    "Execution Evidence:",
    "  Execution Clock:      declared_sessions",
    "  Fill Timing:         availability_open_v2",
    "  Timing Version:      2",
    "  Quantity steps: whole units (default).",
    "  Steps govern the sizing verbs; raw and risk targets stay literal.",
    "",
    "Valuation Evidence:",
    "Valuation: FROZEN - 1 holding frozen (longest 2 sessions, max 20 or 16.67% of equity)",
    "  Universe:                    fixed basket",
    "  Stale-mark horizon:          0 sessions (declared)",
    "  Exhausted marks:             freeze",
    "  Stale instrument-sessions:   0",
    "  Frozen instrument-sessions:  2",
    "  Longest freeze:              2 sessions",
    "  Max frozen value:            20",
    "  Max frozen weight:           16.67%",
    "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
    "  Return if frozen worthless:  not applicable",
    "",
    "History Policy:",
    "  Price carry:                 5 sessions (default)",
    "  Output carry:                off (default)",
    "  Segment limit:               4 per fact, at least 16 (default)",
    "",
    "Completion Evidence:",
    "  Status:           DONE",
    "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-05T16:00:00Z",
    "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-05T16:00:00Z",
    "  Last Fully Valued: 2020-01-05T16:00:00Z",
    "  Last Executed:    unknown",
    "  Performance:       complete",
    "  Affected IDs:      none recorded",
    "",
    "Corporate-Action Evidence:",
    "Price basis: split_adjusted (declared)",
    "  Setting cash_amount:               gross",
    "  Identity cash_amount:              ledgr.corporate_action.cash_amount.gross.v001",
    "  Setting cash_posting:              effective_close",
    "  Identity cash_posting:             ledgr.corporate_action.cash_posting.effective_close.v001",
    "  Setting held_terminal_position:    last_permissible",
    "  Identity held_terminal_position:   ledgr.corporate_action.held_terminal_position.last_permissible.v002",
    "  Setting unsupported_quantity:      report_only",
    "  Identity unsupported_quantity:     ledgr.corporate_action.unsupported_quantity.report_only.v002",
    "  Setting frozen_terminal_position:  write_off",
    "  Identity frozen_terminal_position: ledgr.corporate_action.frozen_terminal_position.write_off.v001",
    "  Exercised choices:",
    "    cash_amount.gross: 0",
    "    cash_amount.refuse: 0",
    "    cash_posting.effective_close: 0",
    "    cash_posting.next_open: 0",
    "    cash_posting.refuse: 0",
    "    held_terminal_position.last_permissible: 0",
    "    held_terminal_position.last_mark: 0",
    "    held_terminal_position.haircut: 0",
    "    held_terminal_position.write_off: 0",
    "    held_terminal_position.refuse: 0",
    "    unsupported_quantity.report_only: 0",
    "    unsupported_quantity.refuse: 0",
    "    frozen_terminal_position.write_off: 1",
    "    frozen_terminal_position.last_mark: 0",
    "    frozen_terminal_position.refuse: 0",
    "  Terminal outcomes:",
    "    AAA 2020-01-04: default: assumed worthless, proceeds 0 (label bankruptcy)",
    "  Refusal reasons:",
    "    none declared: 0",
    "  Sealed refusal reasons:",
    "    none declared: 0",
    "  Late arrivals:               0",
    "  Affected marked exposure:    0",
    "  Gross cash posted:           0",
    "  Modeled terminal proceeds:   0",
    "  Positions disposed:          1",
    "  Realized model P&L:          -20",
    "  Unsupported facts:           0"
  ))
  # print(bt) states every status, DONE included, and puts the economic-event
  # headline above the sizing, schedule and calendar lines.
  done <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  printed <- capture.output(print(done))
  expect_identical(printed, c(
    "result | DONE 2020-01-01 to 2020-01-03 UTC",
    "0 cash refusals (insufficient_cash)",
    "",
    "Opening Cash: $1,000.00",
    "Final Equity: $1,001.00",
    "Total Return: 0.10%",
    "Max Drawdown: 0.00%",
    "Closed Trades: 0",
    "",
    "Economic events: NOT SUPPLIED - returns may omit distributions",
    "Price basis: UNDECLARED - distribution double counting cannot be ruled out",
    "",
    "Execution Clock: bar_native",
    "Sizing coverage (pooled): N/A",
    "Final actual invested exposure: 1.20%",
    "Sizing intent coverage: unavailable (raw quantity targets)",
    "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
    "  bars/year)",
    "",
    "Use summary(bt) for metrics and evidence"
  ))
})

test_that("the overview keeps the valued period, stop and cash evidence in their own entries", {
  id <- 'Buy "this instrument" with a deliberately long identifier'
  instruments <- c("AAA", id)
  prices <- stats::setNames(list(c(10, 10, NA, 10), rep(20000, 4)), instruments)
  snapshot <- availability_snapshot(prices)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    targets <- ctx$hold()
    targets[[params$id]] <- 1
    targets
  }, opening = ledgr::ledgr_opening(10000, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
  valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"),
  cost_model = ledgr::ledgr_cost_zero())
  run_id <- strrep("r", 64L)
  bt <- ledgr::ledgr_run(exp, params = list(id = id), run_id = run_id)
  on.exit(close(bt), add = TRUE)
  completion <- summary(bt, what = "completion")
  overview <- summary(bt)
  diagnostics <- ledgr::ledgr_results(bt, "diagnostics")
  refused <- diagnostics[diagnostics$stage == "execution" & diagnostics$outcome == "no_fill" &
                           diagnostics$reason_code == "insufficient_cash", ]
  expect_identical(nrow(refused), 2L)
  first <- refused[order(refused$decision_ts_utc, refused$diagnostic_seq)[1L], ]
  expect_identical(first$instrument_id, id)
  expected <- ledgr::ledgr_run_explain(bt, first$instrument_id, first$decision_ts_utc)
  argument <- paste0(encodeString(id, quote = '"'), ",")
  time <- format(first$decision_ts_utc, "%Y-%m-%d %H:%M:%S", tz = "UTC")
  entry <- sprintf('First cash refusal: ledgr_run_explain(bt, %s "%s")', argument, time)

  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      expected_overview <- c(
        switch(as.character(width),
          "48" = c(
            substr(run_id, 1L, 48L),
            substr(run_id, 49L, 64L),
            "INCOMPLETE (valuation_horizon_exhausted)",
            "  2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC"
          ),
          "80" = c(
            run_id,
            "INCOMPLETE (valuation_horizon_exhausted) 2020-01-01 16:00:00 to 2020-01-02",
            "  16:00:00 UTC"
          ),
          "120" = c(
            run_id,
            "INCOMPLETE (valuation_horizon_exhausted) 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC"
          )
        ),
        "summary(bt, what = \"completion\")",
        "2 cash refusals (insufficient_cash)",
        "",
        "Opening Cash: $10,000.00",
        "Final Equity: $10,020.00",
        "Total Return (achieved prefix): 0.00%",
        "Max Drawdown (achieved prefix): 0.00%",
        "Closed Trades: 0",
        if (width == 120L) {
          paste("First cash refusal: ledgr_run_explain(bt,", argument)
        } else {
          c(
            "First cash refusal: ledgr_run_explain(bt,",
            paste0("  ", argument)
          )
        },
        sprintf('  "%s")', time),
        "See ledgr_results(bt, \"diagnostics\").",
        "",
        if (width == 48L) {
          c(
            "Economic events: NOT SUPPLIED - returns may omit",
            "  distributions"
          )
        } else {
          "Economic events: NOT SUPPLIED - returns may omit distributions"
        },
        "Price basis: split_adjusted (declared)",
        switch(as.character(width),
          "48" = c(
            "Valuation: STOPPED - 1 holding without a",
            "  permissible mark at 2020-01-03T16:00:00Z (AAA)",
            "Point in time: fixed basket; valuation",
            "  stale-mark horizon 0 sessions (declared)",
            "History policy: price carry 5 sessions",
            "  (default); output carry off (default); segment",
            "  limit 4 per fact, at least 16 (default)"
          ),
          "80" = c(
            "Valuation: STOPPED - 1 holding without a permissible mark at",
            "  2020-01-03T16:00:00Z (AAA)",
            "Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared)",
            "History policy: price carry 5 sessions (default); output carry off (default);",
            "  segment limit 4 per fact, at least 16 (default)"
          ),
          "120" = c(
            "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)",
            "Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared)",
            "History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16",
            "  (default)"
          )
        ),
        "",
        "Execution Clock: declared_sessions",
        "Sizing coverage (pooled): N/A",
        "Final actual invested exposure: 0.20%",
        switch(as.character(width),
          "48" = c(
            "Sizing intent coverage: unavailable (raw",
            "  quantity targets)",
            "Metric Calendar: US equity daily (default) (252",
            "  days/year * 1 bars/day = 252 bars/year)"
          ),
          "80" = c(
            "Sizing intent coverage: unavailable (raw quantity targets)",
            "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
            "  bars/year)"
          ),
          "120" = c(
            "Sizing intent coverage: unavailable (raw quantity targets)",
            "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)"
          )
        ),
        "",
        "Use summary(bt) for metrics and evidence"
      )
      expected_summary <- c(
        paste0(substr(run_id, 1L, 34L), "... | INCOMPLETE (valuation_horizon_exhausted)"),
        "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs",
        "Total Return: 0.00% (achieved prefix)",
        "Withheld: annualized_return, volatility, sharpe_ratio",
        "2 cash refusals (insufficient_cash)",
        "Economic events: NOT SUPPLIED - returns may omit distributions",
        "",
        if (width == 120L) {
          paste("First cash refusal: ledgr_run_explain(bt,", argument)
        } else {
          c(
            "First cash refusal: ledgr_run_explain(bt,",
            paste0("  ", argument)
          )
        },
        sprintf('  "%s")', time),
        "See ledgr_results(bt, \"diagnostics\").",
        paste("Run ID:", run_id),
        "",
        "Achieved-Prefix Metrics (2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z):",
        "  Total Return (prefix):    0.00%",
        "  Annualized Return:        withheld (achieved window is shorter than requested)",
        "  Max Drawdown (prefix):    0.00%",
        "",
        "Risk Metrics:",
        "  Risk-Free Rate:      0.00% annual",
        "  Annualization:       252 periods/year (US equity daily (default))",
        "  Volatility (annual): withheld (achieved window is shorter than requested)",
        "  Sharpe Ratio:        withheld (achieved window is shorter than requested)",
        "",
        "Trade Statistics:",
        "  Closed Trades:       0",
        "  Win Rate:            N/A (no trades)",
        "  Avg Trade:           N/A (no trades)",
        "",
        "Exposure:",
        "  Time in Market:      100.00%",
        "",
        "Sizing Evidence:",
        "  Decision clock:                    accepted decision mark",
        "  Currency:                          USD",
        "  Aggregation:                       exposure-weighted across priced sizing rows",
        "  Evidenced decisions (may overlap): 0",
        "  Decisions with unavailable intent: 2",
        "  Decisions with no sizing instruction: 0",
        "  Rounded-to-zero instructions:      0",
        "  Coverage (pooled):                 N/A",
        "  Coverage (minimum decision):       N/A",
        "  Coverage (last decision):          N/A",
        "  Final actual invested exposure:    0.20% (final valued pulse)",
        "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
        "    Requested value:                 NA",
        "    Post-guard pre-floor value:       NA",
        "    Rounded value:                   NA",
        "    Rounding difference:             NA",
        "",
        "Execution Evidence:",
        "  Execution Clock:      declared_sessions",
        "  Fill Timing:         availability_open_v2",
        "  Timing Version:      2",
        "  Quantity steps: whole units (default).",
        "  Steps govern the sizing verbs; raw and risk targets stay literal.",
        "",
        "Valuation Evidence:",
        "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)",
        "  Universe:                    fixed basket",
        "  Stale-mark horizon:          0 sessions (declared)",
        "  Exhausted marks:             refuse",
        "  Stale instrument-sessions:   0",
        "  Frozen instrument-sessions:  0",
        "  Longest freeze:              0 sessions",
        "  Max frozen value:            0",
        "  Max frozen weight:           0.00%",
        "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
        "  Return if frozen worthless:  not applicable",
        "",
        "History Policy:",
        "  Price carry:                 5 sessions (default)",
        "  Output carry:                off (default)",
        "  Segment limit:               4 per fact, at least 16 (default)",
        "",
        "Completion Evidence:",
        "  Status:           INCOMPLETE",
        "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
        "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
        "  Last Fully Valued: 2020-01-02T16:00:00Z",
        "  Last Executed:    unknown",
        "  Performance:       incomplete",
        "  Affected IDs:      AAA",
        "",
        "Corporate-Action Evidence:",
        "Price basis: split_adjusted (declared)",
        "  Full policy record: summary(bt, what = \"actions\")"
      )
      expected_completion <- c(
        "INCOMPLETE | Performance: incomplete",
        "2 cash refusals (insufficient_cash)",
        "",
        if (width == 48L) {
          c(
            "UTC     Requested           Achieved",
            "From    2020-01-01 16:00:00 2020-01-01 16:00:00",
            "Through 2020-01-04 16:00:00 2020-01-02 16:00:00"
          )
        } else {
          c(
            "UTC       From                Through",
            "Requested 2020-01-01 16:00:00 2020-01-04 16:00:00",
            "Achieved  2020-01-01 16:00:00 2020-01-02 16:00:00"
          )
        },
        "Last Fully Valued: 2020-01-02 16:00:00",
        "Last Executed:     unknown",
        "",
        "Stop Reason:       valuation_horizon_exhausted",
        "Affected IDs:      AAA",
        "Affected Exposure: 20",
        "Exposure Basis:    last_accepted_close_gross",
        if (width == 120L) {
          paste("First cash refusal: ledgr_run_explain(bt,", argument)
        } else {
          c(
            "First cash refusal: ledgr_run_explain(bt,",
            paste0("  ", argument)
          )
        },
        sprintf('  "%s")', time),
        "See ledgr_results(bt, \"diagnostics\")."
      )
      expected_output <- list(expected_overview, expected_summary, expected_completion)
      objects <- list(bt, overview, completion)
      for (i in seq_along(objects)) {
        object <- objects[[i]]
        shown <- capture.output(display <- withVisible(print(object)))
        expect_identical(display, list(value = object, visible = FALSE))
        expect_identical(class(display$value), class(object))
        expect_identical(shown, expected_output[[i]])
        at <- grep("^First cash refusal:", shown)
        route <- which(shown == 'See ledgr_results(bt, "diagnostics").')
        call_lines <- shown[seq.int(at, route - 1L)]
        expect_identical(paste(trimws(call_lines), collapse = " "), entry)
        # An indivisible quoted instrument argument may exceed the console width.
        over_width <- call_lines[nchar(call_lines, type = "width") > width]
        allowed <- if (nchar(argument, type = "width") > width) paste0("  ", argument) else character()
        expect_true(all(over_width %in% allowed))
        call <- sub("^First cash refusal: ", "", paste(call_lines, collapse = "\n"))
        expect_identical(eval(parse(text = call)), expected)
      }

      shown <- capture.output(print(bt))
      route <- which(shown == 'summary(bt, what = "completion")')
      expect_identical(eval(parse(text = shown[[route]])), completion)
      long <- shown[nchar(shown, type = "width") > width]
      expect_true(all(trimws(long) == paste0(encodeString(id, quote = '"'), ",")))
    })
  }
})

test_that("status formatting uses the equity bounds even when completion gives other bounds", {
  time <- as.POSIXct(paste0("2020-01-0", 1:6, " 09:30:07"), tz = "UTC")
  headline <- list(start_ts_utc = time[1L], end_ts_utc = time[2L])
  completion <- list(completion_evidence_available = TRUE, completion_status = "INCOMPLETE",
    stop_reason = "recorded_stop", achieved_start_utc = time[3L], achieved_end_utc = time[4L],
    requested_start_utc = time[5L], requested_end_utc = time[6L])
  line <- ledgr:::ledgr_backtest_overview_header("bounds", headline, completion, 120L)
  expect_identical(line,
    "bounds | INCOMPLETE (recorded_stop) 2020-01-01 09:30:07 to 2020-01-02 09:30:07 UTC")
})

test_that("a clean overview shows DONE and zero cash refusals without routes", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$hold())
  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      shown <- capture.output(display <- withVisible(print(bt)))
      expect_identical(display, list(value = bt, visible = FALSE))
      expect_identical(shown[[1L]], "result | DONE 2020-01-01 to 2020-01-03 UTC")
      expect_identical(shown[[2L]], "0 cash refusals (insufficient_cash)")
      expect_false(any(grepl('WARNING:|summary\\(bt, what =|ledgr_run_explain\\(|ledgr_results\\(bt,|History policy:', shown)))
      for (object in list(summary(bt), summary(bt, what = "completion"))) {
        output <- capture.output(display <- withVisible(print(object)))
        expect_identical(display, list(value = object, visible = FALSE))
        expect_identical(grep("cash refusals (insufficient_cash)", output, fixed = TRUE, value = TRUE),
                         "0 cash refusals (insufficient_cash)")
        expect_false(any(grepl("WARNING:|ledgr_(run_explain|results)\\(", output)))
        if (inherits(object, "ledgr_run_completion")) {
          expect_match(grep("^Exposure Basis:", output, value = TRUE), "not applicable$")
        }
      }
    })
  }
})

test_that("a summary lead keeps the stop, compact window, return basis and withheld metrics together", {
  snapshot <- availability_snapshot(list(AAA = c(10, 10, NA, 10), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  id <- strrep("x", 64L)
  bt <- ledgr::ledgr_run(exp, run_id = id)
  on.exit(close(bt), add = TRUE)
  overview <- summary(bt)
  co <- summary(bt, what = "completion")
  expect_identical(co$achieved_start_utc, co$requested_start_utc)
  expect_lt(as.numeric(co$achieved_end_utc), as.numeric(co$requested_end_utc))
  expect_false(is.na(co$last_fully_valued_ts_utc))
  expect_true(is.na(co$last_executed_ts_utc))

  expected_summary <- c(
    paste0(substr(id, 1L, 34L), "... | INCOMPLETE (valuation_horizon_exhausted)"),
    "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs",
    "Total Return: 0.00% (achieved prefix)",
    "Withheld: annualized_return, volatility, sharpe_ratio",
    "0 cash refusals (insufficient_cash)",
    "Economic events: NOT SUPPLIED - returns may omit distributions",
    "",
    paste("Run ID:", id),
    "",
    "Achieved-Prefix Metrics (2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z):",
    "  Total Return (prefix):    0.00%",
    "  Annualized Return:        withheld (achieved window is shorter than requested)",
    "  Max Drawdown (prefix):    0.00%",
    "",
    "Risk Metrics:",
    "  Risk-Free Rate:      0.00% annual",
    "  Annualization:       252 periods/year (US equity daily (default))",
    "  Volatility (annual): withheld (achieved window is shorter than requested)",
    "  Sharpe Ratio:        withheld (achieved window is shorter than requested)",
    "",
    "Trade Statistics:",
    "  Closed Trades:       0",
    "  Win Rate:            N/A (no trades)",
    "  Avg Trade:           N/A (no trades)",
    "",
    "Exposure:",
    "  Time in Market:      100.00%",
    "",
    "Sizing Evidence:",
    "  Decision clock:                    accepted decision mark",
    "  Currency:                          USD",
    "  Aggregation:                       exposure-weighted across priced sizing rows",
    "  Evidenced decisions (may overlap): 0",
    "  Decisions with unavailable intent: 2",
    "  Decisions with no sizing instruction: 0",
    "  Rounded-to-zero instructions:      0",
    "  Coverage (pooled):                 N/A",
    "  Coverage (minimum decision):       N/A",
    "  Coverage (last decision):          N/A",
    "  Final actual invested exposure:    16.67% (final valued pulse)",
    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
    "    Requested value:                 NA",
    "    Post-guard pre-floor value:       NA",
    "    Rounded value:                   NA",
    "    Rounding difference:             NA",
    "",
    "Execution Evidence:",
    "  Execution Clock:      declared_sessions",
    "  Fill Timing:         availability_open_v2",
    "  Timing Version:      2",
    "  Quantity steps: whole units (default).",
    "  Steps govern the sizing verbs; raw and risk targets stay literal.",
    "",
    "Valuation Evidence:",
    "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)",
    "  Universe:                    fixed basket",
    "  Stale-mark horizon:          0 sessions (declared)",
    "  Exhausted marks:             refuse",
    "  Stale instrument-sessions:   0",
    "  Frozen instrument-sessions:  0",
    "  Longest freeze:              0 sessions",
    "  Max frozen value:            0",
    "  Max frozen weight:           0.00%",
    "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
    "  Return if frozen worthless:  not applicable",
    "",
    "History Policy:",
    "  Price carry:                 5 sessions (default)",
    "  Output carry:                off (default)",
    "  Segment limit:               4 per fact, at least 16 (default)",
    "",
    "Completion Evidence:",
    "  Status:           INCOMPLETE",
    "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
    "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
    "  Last Fully Valued: 2020-01-02T16:00:00Z",
    "  Last Executed:    unknown",
    "  Performance:       incomplete",
    "  Affected IDs:      AAA",
    "",
    "Corporate-Action Evidence:",
    "Price basis: split_adjusted (declared)",
    "  Full policy record: summary(bt, what = \"actions\")"
  )

  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      shown <- capture.output(display <- withVisible(print(overview)))
      expect_identical(display, list(value = overview, visible = FALSE))
      expect_identical(shown, expected_summary)
      end <- which(startsWith(shown, "Economic events:"))
      lead <- shown[seq_len(end)]
      expect_lte(length(lead), 8L)
      expect_true(all(nzchar(lead)))
      expect_lte(max(nchar(lead)), 80L)
      evidence <- shown[seq.int(which(shown == "Completion Evidence:"), length(shown))]
      for (key in c("requested", "achieved")) {
        bounds <- c(co[[paste0(key, "_start_utc")]], co[[paste0(key, "_end_utc")]])
        expected <- paste(format(bounds, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), collapse = " to ")
        label <- paste0(tools::toTitleCase(key), " Window:")
        expect_identical(trimws(sub(paste0(".*", label), "", grep(label, evidence, value = TRUE, fixed = TRUE))),
                         expected)
      }

      focused <- capture.output(display <- withVisible(print(co)))
      expect_identical(display, list(value = co, visible = FALSE))
      expect_identical(focused[1:2], c("INCOMPLETE | Performance: incomplete", "0 cash refusals (insufficient_cash)"))
      stamp <- function(field) format(co[[field]], "%Y-%m-%d %H:%M:%S", tz = "UTC")
      if (width == 48L) {
        for (pair in c("start", "end")) {
          row <- if (pair == "start") "From" else "Through"
          fields <- c(paste0("requested_", pair, "_utc"), paste0("achieved_", pair, "_utc"))
          expect_identical(sub(paste0("^", row, " +"), "", grep(paste0("^", row, " "), focused, value = TRUE)),
                           paste(vapply(fields, stamp, ""), collapse = " "))
        }
      } else {
        for (window in c("requested", "achieved")) {
          label <- tools::toTitleCase(window)
          fields <- paste0(window, c("_start_utc", "_end_utc"))
          expect_identical(sub(paste0("^", label, " +"), "", grep(paste0("^", label, " "), focused, value = TRUE)),
                           paste(vapply(fields, stamp, ""), collapse = " "))
        }
      }
      expect_match(grep("^Last Fully Valued:", focused, value = TRUE), stamp("last_fully_valued_ts_utc"), fixed = TRUE)
      expect_match(grep("^Last Executed:", focused, value = TRUE), "unknown$")
      expect_match(grep("^Stop Reason:", focused, value = TRUE), "valuation_horizon_exhausted$")
      expect_match(grep("^Affected IDs:", focused, value = TRUE), "AAA$")
      expect_match(grep("^Exposure Basis:", focused, value = TRUE), "last_accepted_close_gross$")
      expect_lte(max(nchar(focused, type = "width")), width)
      expect_false(any(grepl("ledgr_(run_explain|results)\\(", focused)))
    })
  }

  zero <- co
  zero$affected_exposure <- 0
  unknown <- co
  unknown$affected_exposure <- NA_real_
  for (case in list(list(zero, "0"), list(unknown, "unknown"))) {
    shown <- capture.output(print(case[[1L]]))
    expect_identical(sub("^Affected Exposure: +", "", grep("^Affected Exposure:", shown, value = TRUE)), case[[2L]])
  }

})

# LDG-3468 guards the focused affected-ID entry against overflow on long held IDs.
test_that("focused completion wraps affected IDs without losing them", {
  check <- function(ids) {
    prices <- c(stats::setNames(rep(list(c(10, 10, NA, 10)), length(ids)), ids),
                list(CLOCK = rep(1, 4L)))
    snapshot <- availability_snapshot(prices)
    withr::defer(ledgr_snapshot_close(snapshot))
    opening <- ledgr_opening(100, positions = stats::setNames(rep(1, length(ids)), ids),
                             cost_basis = stats::setNames(rep(10, length(ids)), ids))
    exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), opening = opening,
                            valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"),
                            cost_model = ledgr_cost_zero())
    bt <- ledgr_run(exp)
    withr::defer(close(bt))
    completion <- summary(bt, what = "completion")
    expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
    expect_identical(sort(completion$affected_instrument_ids), sort(ids))

    for (width in c(48L, 80L, 120L)) {
      shown <- withr::with_options(list(width = width), capture.output(print(completion)))
      at <- grep("^Affected IDs:", shown)
      end <- grep("^Affected Exposure:", shown)
      entry <- shown[seq.int(at, end - 1L)]
      entry[[1L]] <- sub("^Affected IDs:", "", entry[[1L]])
      recovered <- strsplit(paste0(sub("^ +", "", entry), collapse = ""), ", *")[[1L]]
      expect_identical(recovered, completion$affected_instrument_ids)
      expect_lte(max(nchar(shown, type = "width")), width)
    }
  }
  check(strrep("L", 64L))
  check(c(sprintf("HELD-%03d", seq_len(96L)), strrep("M", 60L)))
})

test_that("the warning names both assumptions before the return and keeps declaring arguments below the lead", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA, NA), CLOCK = rep(1, 5)),
    families = list(availability_terminal("AAA", day = 4L)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "freeze"),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "assumptions")
  on.exit(close(bt), add = TRUE)
  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      printed <- capture.output(print(bt))
      first_detail <- grep('exhausted = "freeze"', printed, fixed = TRUE)
      headline <- printed[seq_len(first_detail - 1L)]
      expect_identical(paste(trimws(headline), collapse = " "),
                       "WARNING: this result relies on declared valuation or terminal assumptions.")
      expect_lte(max(nchar(headline, type = "width")), width)
      expect_length(grep("^WARNING:", printed), 1L)
      expect_lt(first_detail, grep("^Opening Cash:", printed))
      expect_lt(grep("frozen_terminal_position", printed, fixed = TRUE), grep("^Opening Cash:", printed))
      shown <- capture.output(print(summary(bt)))
      end <- which(startsWith(shown, "Economic events:"))
      lead <- shown[seq_len(end)]
      expect_lte(length(lead), 8L)
      expect_true(all(nzchar(lead)))
      expect_lte(max(nchar(lead)), 80L)
      warning <- grep("^WARNING:", shown)
      expect_length(warning, 1L)
      expect_lt(warning, grep("^Total Return:", shown))
      expect_match(shown[warning], "frozen marks, assumed terminal outcomes", fixed = TRUE)
      expect_identical(shown[end + 2L], "Assumption details:")
      metrics <- grep("^Performance Metrics:", shown)
      pre_metrics <- shown[seq.int(end + 1L, metrics - 1L)]
      expect_true(any(grepl('exhausted = "freeze"', pre_metrics, fixed = TRUE)))
      expect_true(any(grepl("frozen_terminal_position", pre_metrics, fixed = TRUE)))
    })
  }
})

test_that("without completion evidence both prints show the recorded status and an unavailable cash count", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero()), run_id = "unevidenced")
  on.exit(close(bt), add = TRUE)
  expect_equal(DBI::dbExecute(ledgr:::get_connection(snapshot),
    "DELETE FROM run_completion WHERE run_id = 'unevidenced'"), 1)
  expect_identical(ledgr::ledgr_run_info(snapshot, "unevidenced")$status, "DONE")
  # The completion value holds the run's persisted status; its evidence
  # fields stay typed missing.
  completion <- summary(bt, what = "completion")
  expect_false(completion$completion_evidence_available)
  expect_identical(completion$completion_status, "DONE")
  expect_identical(completion$requested_end_utc, as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"))
  expect_identical(completion$insufficient_cash_count, NA_integer_)
  s <- summary(bt)
  expect_identical(s$completion, completion)
  focused <- capture.output(display <- withVisible(print(completion)))
  expect_identical(display, list(value = completion, visible = FALSE))
  expect_identical(focused, c("DONE | Performance: unavailable", "unavailable cash refusals (insufficient_cash)"))
  expected_summary <- c(
    "unevidenced | DONE (completion evidence unavailable)",
    "Total Return: 2.00% (persisted equity; completion evidence unavailable)",
    "unavailable cash refusals (insufficient_cash)",
    "Economic events: NOT SUPPLIED - returns may omit distributions",
    "",
    "Performance Metrics:",
    "  Total Return:        2.00%",
    "  Annualized Return:   427.73%",
    "  Max Drawdown:        0.00%",
    "",
    "Risk Metrics:",
    "  Risk-Free Rate:      0.00% annual",
    "  Annualization:       252 periods/year (US equity daily (default))",
    "  Volatility (annual): 9.12%",
    "  Sharpe Ratio:        18.330",
    "",
    "Trade Statistics:",
    "  Closed Trades:       0",
    "  Win Rate:            N/A (no trades)",
    "  Avg Trade:           N/A (no trades)",
    "",
    "Exposure:",
    "  Time in Market:      75.00%",
    "",
    "Sizing Evidence:",
    "  Decision clock:                    accepted decision mark",
    "  Currency:                          USD",
    "  Aggregation:                       exposure-weighted across priced sizing rows",
    "  Evidenced decisions (may overlap): 0",
    "  Decisions with unavailable intent: 4",
    "  Decisions with no sizing instruction: 0",
    "  Rounded-to-zero instructions:      0",
    "  Coverage (pooled):                 N/A",
    "  Coverage (minimum decision):       N/A",
    "  Coverage (last decision):          N/A",
    "  Final actual invested exposure:    12.75% (final valued pulse)",
    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
    "    Requested value:                 NA",
    "    Post-guard pre-floor value:       NA",
    "    Rounded value:                   NA",
    "    Rounding difference:             NA",
    "",
    "Execution Evidence:",
    "  Execution Clock:      declared_sessions",
    "  Fill Timing:         availability_open_v2",
    "  Timing Version:      2",
    "  Quantity steps: whole units (default).",
    "  Steps govern the sizing verbs; raw and risk targets stay literal.",
    "",
    "Valuation Evidence:",
    "Valuation: CURRENT - every held mark was a current close",
    "  Universe:                    fixed basket",
    "  Stale-mark horizon:          5 sessions (default)",
    "  Exhausted marks:             freeze",
    "  Stale instrument-sessions:   0",
    "  Frozen instrument-sessions:  0",
    "  Longest freeze:              0 sessions",
    "  Max frozen value:            0",
    "  Max frozen weight:           0.00%",
    "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
    "  Return if frozen worthless:  not applicable",
    "",
    "History Policy:",
    "  Price carry:                 5 sessions (default)",
    "  Output carry:                off (default)",
    "  Segment limit:               4 per fact, at least 16 (default)",
    "",
    "Corporate-Action Evidence:",
    "Price basis: split_adjusted (declared)",
    "  Full policy record: summary(bt, what = \"actions\")"
  )

  for (width in c(48L, 80L, 120L)) {
    expected_overview <- c(
      switch(as.character(width),
        "48" = c(
          "unevidenced",
          "DONE (completion evidence unavailable)",
          "  2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC"
        ),
        "80" = c(
          "unevidenced",
          "DONE (completion evidence unavailable) 2020-01-01 16:00:00 to 2020-01-04",
          "  16:00:00 UTC"
        ),
        "120" = "unevidenced | DONE (completion evidence unavailable) 2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC"
      ),
      "unavailable cash refusals (insufficient_cash)",
      "",
      "Opening Cash: $100.00",
      "Final Equity: $102.00",
      "Total Return: 2.00%",
      "Max Drawdown: 0.00%",
      "Closed Trades: 0",
      "",
      if (width == 48L) {
        c(
          "Economic events: NOT SUPPLIED - returns may omit",
          "  distributions"
        )
      } else {
        "Economic events: NOT SUPPLIED - returns may omit distributions"
      },
      "Price basis: split_adjusted (declared)",
      switch(as.character(width),
        "48" = c(
          "Valuation: CURRENT - every held mark was a",
          "  current close",
          "Point in time: fixed basket; valuation",
          "  stale-mark horizon 5 sessions (default)",
          "History policy: price carry 5 sessions",
          "  (default); output carry off (default); segment",
          "  limit 4 per fact, at least 16 (default)"
        ),
        "80" = c(
          "Valuation: CURRENT - every held mark was a current close",
          "Point in time: fixed basket; valuation stale-mark horizon 5 sessions (default)",
          "History policy: price carry 5 sessions (default); output carry off (default);",
          "  segment limit 4 per fact, at least 16 (default)"
        ),
        "120" = c(
          "Valuation: CURRENT - every held mark was a current close",
          "Point in time: fixed basket; valuation stale-mark horizon 5 sessions (default)",
          "History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16",
          "  (default)"
        )
      ),
      "",
      "Execution Clock: declared_sessions",
      "Sizing coverage (pooled): N/A",
      "Final actual invested exposure: 12.75%",
      switch(as.character(width),
        "48" = c(
          "Sizing intent coverage: unavailable (raw",
          "  quantity targets)",
          "Metric Calendar: US equity daily (default) (252",
          "  days/year * 1 bars/day = 252 bars/year)"
        ),
        "80" = c(
          "Sizing intent coverage: unavailable (raw quantity targets)",
          "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
          "  bars/year)"
        ),
        "120" = c(
          "Sizing intent coverage: unavailable (raw quantity targets)",
          "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)"
        )
      ),
      "",
      "Use summary(bt) for metrics and evidence"
    )
    withr::with_options(list(width = width), {
      printed <- capture.output(display <- withVisible(print(bt)))
      expect_identical(display, list(value = bt, visible = FALSE))
      expect_identical(printed, expected_overview)

      shown <- capture.output(display <- withVisible(print(s)))
      expect_identical(display, list(value = s, visible = FALSE))
      expect_identical(shown, expected_summary)
    })
  }
})

# LDG-3360: a completed window could hide rejected purchases in every headline.
test_that("cash refusals count primary execution reasons on live and reopened runs", {
  # These physical layouts exercise the 80-column overview and explanation call.
  withr::local_options(width = 80L)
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
    # The first refusal is decided on the first session.
    first_time <- as.POSIXct(if (expected > 0L) "2020-01-01 16:00:00" else NA_character_, tz = "UTC")
    count_line <- sprintf("%d cash refusals (insufficient_cash)", expected)
    if (expected > 0L) {
      first_refusal <- sprintf('First cash refusal: ledgr_run_explain(bt, "%s", "%s")',
        expected_ids[[1L]], format(first_time, "%Y-%m-%d %H:%M:%S", tz = "UTC"))
      diagnostics <- 'See ledgr_results(bt, "diagnostics").'
    }
    expected_overview <- c(
      switch(id,
        fee =,
        halt = paste(id, "| DONE 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC"),
        hold =,
        repeated =,
        mixed = paste(id, "| DONE 2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC"),
        stop = c(
          id,
          "INCOMPLETE (valuation_horizon_exhausted) 2020-01-01 16:00:00 to 2020-01-02",
          "  16:00:00 UTC",
          "summary(bt, what = \"completion\")"
        )
      ),
      count_line,
      "",
      "Opening Cash: $50.00",
      if (id == "stop") {
        c(
          "Final Equity: $70.00",
          "Total Return (achieved prefix): 0.00%",
          "Max Drawdown (achieved prefix): 0.00%"
        )
      } else {
        c(
          "Final Equity: $50.00",
          "Total Return: 0.00%",
          "Max Drawdown: 0.00%"
        )
      },
      "Closed Trades: 0",
      if (!(id %in% c("hold", "halt"))) c(
        first_refusal,
        diagnostics
      ),
      "",
      "Economic events: NOT SUPPLIED - returns may omit distributions",
      "Price basis: split_adjusted (declared)",
      if (id == "stop") {
        c(
          "Valuation: STOPPED - 1 holding without a permissible mark at",
          "  2020-01-03T16:00:00Z (AAA)"
        )
      } else {
        "Valuation: CURRENT - every held mark was a current close"
      },
      "Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared)",
      "History policy: price carry 5 sessions (default); output carry off (default);",
      "  segment limit 4 per fact, at least 16 (default)",
      "",
      "Execution Clock: declared_sessions",
      "Sizing coverage (pooled): N/A",
      switch(id,
        fee =,
        hold =,
        repeated =,
        halt = "Final actual invested exposure: 0.00%",
        mixed = "Final actual invested exposure: 80.00%",
        stop = "Final actual invested exposure: 28.57%"
      ),
      "Sizing intent coverage: unavailable (raw quantity targets)",
      "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
      "  bars/year)",
      "",
      "Use summary(bt) for metrics and evidence"
    )
    expected_summary <- c(
      switch(id,
        fee =,
        halt = c(
          paste(id, "| DONE"),
          "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC, as requested",
          "Total Return: 0.00% (requested window)"
        ),
        hold =,
        repeated =,
        mixed = c(
          paste(id, "| DONE"),
          "Window: 2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC, as requested",
          "Total Return: 0.00% (requested window)"
        ),
        stop = c(
          paste(id, "| INCOMPLETE (valuation_horizon_exhausted)"),
          "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs",
          "Total Return: 0.00% (achieved prefix)",
          "Withheld: annualized_return, volatility, sharpe_ratio"
        )
      ),
      count_line,
      "Economic events: NOT SUPPLIED - returns may omit distributions",
      if (!(id %in% c("hold", "halt"))) c(
        "",
        first_refusal,
        diagnostics
      ),
      "",
      if (id == "stop") {
        c(
          "Achieved-Prefix Metrics (2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z):",
          "  Total Return (prefix):    0.00%",
          "  Annualized Return:        withheld (achieved window is shorter than requested)",
          "  Max Drawdown (prefix):    0.00%"
        )
      } else {
        c(
          "Performance Metrics:",
          "  Total Return:        0.00%",
          "  Annualized Return:   0.00%",
          "  Max Drawdown:        0.00%"
        )
      },
      "",
      "Risk Metrics:",
      "  Risk-Free Rate:      0.00% annual",
      "  Annualization:       252 periods/year (US equity daily (default))",
      switch(id,
        fee =,
        halt = c(
          "  Volatility (annual): NA%",
          "  Sharpe Ratio:        N/A"
        ),
        hold =,
        repeated =,
        mixed = c(
          "  Volatility (annual): 0.00%",
          "  Sharpe Ratio:        N/A"
        ),
        stop = c(
          "  Volatility (annual): withheld (achieved window is shorter than requested)",
          "  Sharpe Ratio:        withheld (achieved window is shorter than requested)"
        )
      ),
      "",
      "Trade Statistics:",
      "  Closed Trades:       0",
      "  Win Rate:            N/A (no trades)",
      "  Avg Trade:           N/A (no trades)",
      "",
      "Exposure:",
      switch(id,
        fee =,
        hold =,
        repeated =,
        halt = "  Time in Market:      0.00%",
        mixed = "  Time in Market:      66.67%",
        stop = "  Time in Market:      100.00%"
      ),
      "",
      "Sizing Evidence:",
      "  Decision clock:                    accepted decision mark",
      "  Currency:                          USD",
      "  Aggregation:                       exposure-weighted across priced sizing rows",
      "  Evidenced decisions (may overlap): 0",
      if (id %in% c("fee", "stop", "halt")) {
        "  Decisions with unavailable intent: 2"
      } else {
        "  Decisions with unavailable intent: 3"
      },
      "  Decisions with no sizing instruction: 0",
      "  Rounded-to-zero instructions:      0",
      "  Coverage (pooled):                 N/A",
      "  Coverage (minimum decision):       N/A",
      "  Coverage (last decision):          N/A",
      switch(id,
        fee =,
        hold =,
        repeated =,
        halt = "  Final actual invested exposure:    0.00% (final valued pulse)",
        mixed = "  Final actual invested exposure:    80.00% (final valued pulse)",
        stop = "  Final actual invested exposure:    28.57% (final valued pulse)"
      ),
      "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
      "    Requested value:                 NA",
      "    Post-guard pre-floor value:       NA",
      "    Rounded value:                   NA",
      "    Rounding difference:             NA",
      "",
      "Execution Evidence:",
      "  Execution Clock:      declared_sessions",
      "  Fill Timing:         availability_open_v2",
      "  Timing Version:      2",
      "  Quantity steps: whole units (default).",
      "  Steps govern the sizing verbs; raw and risk targets stay literal.",
      "",
      "Valuation Evidence:",
      if (id == "stop") {
        "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)"
      } else {
        "Valuation: CURRENT - every held mark was a current close"
      },
      "  Universe:                    fixed basket",
      "  Stale-mark horizon:          0 sessions (declared)",
      "  Exhausted marks:             refuse",
      "  Stale instrument-sessions:   0",
      "  Frozen instrument-sessions:  0",
      "  Longest freeze:              0 sessions",
      "  Max frozen value:            0",
      "  Max frozen weight:           0.00%",
      "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
      "  Return if frozen worthless:  not applicable",
      "",
      "History Policy:",
      "  Price carry:                 5 sessions (default)",
      "  Output carry:                off (default)",
      "  Segment limit:               4 per fact, at least 16 (default)",
      "",
      "Completion Evidence:",
      switch(id,
        fee =,
        halt = c(
          "  Status:           DONE",
          "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
          "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
          "  Last Fully Valued: 2020-01-02T16:00:00Z",
          "  Last Executed:    unknown",
          "  Performance:       complete",
          "  Affected IDs:      none recorded"
        ),
        hold =,
        repeated = c(
          "  Status:           DONE",
          "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-03T16:00:00Z",
          "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-03T16:00:00Z",
          "  Last Fully Valued: 2020-01-03T16:00:00Z",
          "  Last Executed:    unknown",
          "  Performance:       complete",
          "  Affected IDs:      none recorded"
        ),
        mixed = c(
          "  Status:           DONE",
          "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-03T16:00:00Z",
          "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-03T16:00:00Z",
          "  Last Fully Valued: 2020-01-03T16:00:00Z",
          "  Last Executed:    2020-01-02T09:30:00Z",
          "  Performance:       complete",
          "  Affected IDs:      none recorded"
        ),
        stop = c(
          "  Status:           INCOMPLETE",
          "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
          "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
          "  Last Fully Valued: 2020-01-02T16:00:00Z",
          "  Last Executed:    unknown",
          "  Performance:       incomplete",
          "  Affected IDs:      AAA"
        )
      ),
      "",
      "Corporate-Action Evidence:",
      "Price basis: split_adjusted (declared)",
      "  Full policy record: summary(bt, what = \"actions\")"
    )
    expected_completion <- c(
      if (id == "stop") {
        "INCOMPLETE | Performance: incomplete"
      } else {
        "DONE | Performance: complete"
      },
      count_line,
      "",
      "UTC       From                Through",
      switch(id,
        fee =,
        halt = c(
          "Requested 2020-01-01 16:00:00 2020-01-02 16:00:00",
          "Achieved  2020-01-01 16:00:00 2020-01-02 16:00:00",
          "Last Fully Valued: 2020-01-02 16:00:00",
          "Last Executed:     unknown"
        ),
        hold =,
        repeated = c(
          "Requested 2020-01-01 16:00:00 2020-01-03 16:00:00",
          "Achieved  2020-01-01 16:00:00 2020-01-03 16:00:00",
          "Last Fully Valued: 2020-01-03 16:00:00",
          "Last Executed:     unknown"
        ),
        mixed = c(
          "Requested 2020-01-01 16:00:00 2020-01-03 16:00:00",
          "Achieved  2020-01-01 16:00:00 2020-01-03 16:00:00",
          "Last Fully Valued: 2020-01-03 16:00:00",
          "Last Executed:     2020-01-02 09:30:00"
        ),
        stop = c(
          "Requested 2020-01-01 16:00:00 2020-01-04 16:00:00",
          "Achieved  2020-01-01 16:00:00 2020-01-02 16:00:00",
          "Last Fully Valued: 2020-01-02 16:00:00",
          "Last Executed:     unknown"
        )
      ),
      "",
      switch(id,
        fee =,
        repeated =,
        mixed = c(
          "Stop Reason:       none",
          "Affected IDs:      none recorded",
          "Affected Exposure: not applicable",
          "Exposure Basis:    not applicable",
          first_refusal,
          diagnostics
        ),
        hold =,
        halt = c(
          "Stop Reason:       none",
          "Affected IDs:      none recorded",
          "Affected Exposure: not applicable",
          "Exposure Basis:    not applicable"
        ),
        stop = c(
          "Stop Reason:       valuation_horizon_exhausted",
          "Affected IDs:      AAA",
          "Affected Exposure: 20",
          "Exposure Basis:    last_accepted_close_gross",
          first_refusal,
          diagnostics
        )
      )
    )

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
      co <- summary(bt, what = "completion")
      expect_identical(co$completion_status, if (stopped) "INCOMPLETE" else "DONE")
      expect_identical(co$affected_instrument_ids, if (stopped) "AAA" else character())
      expect_identical(co$insufficient_cash_count, expected)
      expect_identical(co$first_insufficient_cash_instrument_id,
        if (expected > 0L) expected_ids[[1L]] else NA_character_)
      expect_identical(co$first_insufficient_cash_decision_ts_utc, first_time)
      s <- summary(bt)
      expect_identical(s$completion, co)
      check_display <- function(display, object, expected_output) {
        lines <- capture.output(result <- withVisible(display))
        expect_false(result$visible)
        expect_identical(result$value, object)
        expect_identical(lines, expected_output)
        if (expected > 0L) {
          # The printed call is executable and explains the first refusal.
          call_lines <- grep("^First cash refusal: ", lines, value = TRUE)
          call_lines[[1L]] <- sub("^First cash refusal: ", "", call_lines[[1L]])
          why <- eval(parse(text = call_lines), list(bt = bt))
          expect_identical(why$instrument_id, expected_ids[[1L]])
          expect_identical(why$ts_utc, first_time)
          expect_identical(why$execution_outcome, "no_fill")
          expect_identical(why$execution_reason, "insufficient_cash")
        }
      }
      check_display(print(bt), bt, expected_overview)
      check_display(print(s), s, expected_summary)
      check_display(print(co), co, expected_completion)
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
