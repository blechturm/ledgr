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

completion_route_count <- function(lines) {
  output <- paste(lines, collapse = "\n")
  route <- "\\bsummary\\s*\\(\\s*bt\\s*,\\s*what\\s*=\\s*[\"']completion[\"']\\s*\\)"
  length(regmatches(output, gregexpr(route, output, perl = TRUE))[[1L]])
}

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
  once <- function(lines, pattern) expect_identical(sum(grepl(pattern, lines, fixed = TRUE)), 1L, label = pattern)
  # The lead runs from the run line to the economic-event line: at most eight
  # lines of at most 80 characters, none blank, then a blank line.
  lead_of <- function(shown) {
    end <- grep("^Economic events: ", shown)
    expect_length(end, 1L)
    expect_length(strsplit(shown[[1L]], " | ", fixed = TRUE)[[1L]], 2L)
    expect_lte(end, 8L)
    expect_identical(shown[[end + 1L]], "")
    lead <- shown[seq_len(end)]
    expect_false(any(lead == ""))
    expect_lte(max(nchar(lead)), 80L)
    lead
  }
  shown <- capture.output(print(summary(bt)))
  lead <- lead_of(shown)
  expect_identical(lead[[1L]], "first-screen | INCOMPLETE (valuation_horizon_exhausted)")
  expect_identical(lead[[2L]],
    "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs")
  expect_identical(grep("^Window:", shown), 2L)
  windows <- grep("^  (Requested|Achieved) Window:", shown)
  expect_identical(sub("^  (Requested|Achieved) Window: +", "\\1 Window: ", shown[windows]), c(
    "Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
    "Achieved Window: 2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z"))
  evidence_at <- grep("^Completion Evidence:$", shown)
  expect_lt(length(lead), evidence_at)
  expect_lt(evidence_at, windows[[1L]])
  for (pattern in c("Total Return: ", "(achieved prefix)", "Withheld: annualized_return, volatility, sharpe_ratio",
                    "Economic events: NOT SUPPLIED")) {
    expect_true(any(grepl(pattern, lead, fixed = TRUE)), label = pattern)
  }
  # The point hint follows the lead.
  expect_match(shown[[length(lead) + 2L]], "^First cash refusal: ledgr_run_explain\\(bt, \"BBB\"")
  # The stop reason appears once, in the status line, ahead of the pre-stop
  # mark state; the STOPPED headline keeps its pulse and holdings, and the
  # other contracted lines appear once.
  once(shown, "valuation_horizon_exhausted")
  expect_lt(2L, grep("Valuation: STOPPED", shown, fixed = TRUE))
  expect_identical(lead[[length(lead) - 1L]], "2 cash refusals (insufficient_cash)")
  once(shown, "insufficient_cash")
  for (pattern in c("Economic events:", "Valuation: STOPPED", "Price basis:",
                    "Stale-mark horizon:", "History Policy", "2020-01-03T16:00:00Z (AAA)")) {
    once(shown, pattern)
  }
  printed <- capture.output(print(bt))
  status_at <- grep("^INCOMPLETE \\(", printed)
  expect_identical(status_at, 2L)
  expect_identical(printed[[1L]], "first-screen")
  after_status <- which(!startsWith(printed[-seq_len(status_at)], " "))[1L] + status_at
  status <- paste(trimws(printed[seq.int(status_at, after_status - 1L)]), collapse = " ")
  expect_identical(status, paste("INCOMPLETE (valuation_horizon_exhausted)",
    "2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC"))
  route <- printed[[after_status]]
  expect_identical(route, "summary(bt, what = \"completion\")")
  expect_identical(completion_route_count(printed), 1L)
  expect_identical(eval(parse(text = route)), summary(bt, what = "completion"))
  once(printed, "valuation_horizon_exhausted")
  expect_identical(grep("insufficient_cash", printed, value = TRUE, fixed = TRUE),
    "2 cash refusals (insufficient_cash)")
  expect_identical(printed[[after_status + 1L]], "2 cash refusals (insufficient_cash)")
  valuation_at <- grep("^Valuation: STOPPED", printed)
  expect_length(valuation_at, 1L)
  price_basis_at <- grep("^Price basis:", printed)
  expect_lt(grep("^Economic events:", printed), price_basis_at)
  expect_lt(price_basis_at, valuation_at)
  valuation <- printed[seq.int(valuation_at, grep("^Point in time:", printed) - 1L)]
  expect_identical(paste(trimws(valuation), collapse = " "),
    "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)")
  for (pattern in c("Economic events:", "Valuation: STOPPED", "Price basis:",
                    "2020-01-03T16:00:00Z (AAA)")) {
    once(printed, pattern)
  }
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
  lead <- lead_of(shown)
  expect_identical(lead[[1L]], paste(long_id, "| DONE"))
  expect_length(grep("^Run ID: ", shown), 0L)
  warning <- grep("^WARNING: assumption-backed: frozen marks, assumed terminal outcomes", lead)
  expect_length(warning, 1L)
  expect_lt(warning, grep("^Total Return: ", lead))
  details <- grep("^Assumption details:$", shown)
  expect_identical(details, length(lead) + 2L)
  expect_match(shown[[details + 1L]], "exhausted = \"freeze\"", fixed = TRUE)
  expect_true(any(grepl("frozen_terminal_position", shown, fixed = TRUE)))
  expect_lt(details, min(grep("Metrics", shown, fixed = TRUE)))
  once(shown, "WARNING")
  # print(bt) states every status, DONE included, and puts the economic-event
  # headline above the sizing, schedule and calendar lines.
  done <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  printed <- capture.output(print(done))
  expect_identical(printed[[1L]], "result | DONE 2020-01-01 to 2020-01-03 UTC")
  expect_identical(completion_route_count(printed), 0L)
  headline <- grep("Economic events:", printed, fixed = TRUE)
  expect_lt(headline, min(grep("^(Sizing coverage|Final actual invested exposure|Metric Calendar)", printed)))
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
  expect_gt(nrow(refused), 0L)
  first <- refused[order(refused$decision_ts_utc, refused$diagnostic_seq)[1L], ]
  expect_identical(first$instrument_id, id)
  expected <- ledgr::ledgr_run_explain(bt, first$instrument_id, first$decision_ts_utc)
  argument <- paste0(encodeString(id, quote = '"'), ",")
  time <- format(first$decision_ts_utc, "%Y-%m-%d %H:%M:%S", tz = "UTC")
  entry <- sprintf('First cash refusal: ledgr_run_explain(bt, %s "%s")', argument, time)

  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      for (object in list(bt, overview, completion)) {
        shown <- capture.output(display <- withVisible(print(object)))
        expect_identical(display, list(value = object, visible = FALSE))
        expect_identical(class(display$value), class(object))
        expect_identical(grep("cash refusals (insufficient_cash)", shown, fixed = TRUE, value = TRUE),
                         sprintf("%d cash refusals (insufficient_cash)", nrow(refused)))
        at <- grep("^First cash refusal:", shown)
        route <- which(shown == 'See ledgr_results(bt, "diagnostics").')
        expect_length(at, 1L)
        expect_length(route, 1L)
        if (inherits(object, "ledgr_backtest_summary")) {
          end <- which(startsWith(shown, "Economic events:"))
          expect_length(end, 1L)
          expect_lte(end, 8L)
          expect_true(all(nzchar(shown[seq_len(end)])))
          expect_lte(max(nchar(shown[seq_len(end)])), 80L)
          expect_identical(at, end + 2L)
        }
        call_lines <- shown[seq.int(at, route - 1L)]
        expect_identical(paste(trimws(call_lines), collapse = " "), entry)
        expect_true(all(startsWith(call_lines[-1L], "  ")))
        # An indivisible quoted instrument argument may exceed the console width.
        over_width <- call_lines[nchar(call_lines, type = "width") > width]
        allowed <- if (nchar(argument, type = "width") > width) paste0("  ", argument) else character()
        expect_true(all(over_width %in% allowed))
        call <- sub("^First cash refusal: ", "", paste(call_lines, collapse = "\n"))
        expect_identical(eval(parse(text = call)), expected)
      }

      shown <- capture.output(print(bt))
      status <- grep("^INCOMPLETE \\(valuation_horizon_exhausted\\)", shown)
      expect_length(status, 1L)
      expect_identical(paste0(shown[seq_len(status - 1L)], collapse = ""), run_id)
      route <- which(shown == 'summary(bt, what = "completion")')
      expect_length(route, 1L)
      period <- paste(trimws(shown[seq.int(status, route - 1L)]), collapse = " ")
      expect_identical(period, paste("INCOMPLETE (valuation_horizon_exhausted)",
        "2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC"))
      expect_identical(eval(parse(text = shown[[route]])), completion)
      expect_match(shown[[route + 1L]], "cash refusals (insufficient_cash)", fixed = TRUE)
      expect_identical(sum(grepl("valuation_horizon_exhausted", shown, fixed = TRUE)), 1L)
      expect_match(grep("^Opening Cash:", shown, value = TRUE), "$10,000.00", fixed = TRUE)
      labels <- c("Economic events:", "Price basis:", "Valuation: STOPPED", "Point in time:",
                  "History policy:", "Execution Clock:", "Sizing coverage", "Metric Calendar:")
      positions <- vapply(labels, function(label) which(startsWith(shown, label)), integer(1))
      expect_true(all(diff(positions) > 0L))
      valuation <- paste(trimws(shown[seq.int(positions[[3L]], positions[[4L]] - 1L)]), collapse = " ")
      expect_match(valuation, "2020-01-03T16:00:00Z (AAA)", fixed = TRUE)
      expect_false(any(grepl("^(Strategy schedule:|Decision pulses:|WARNING:)", shown)))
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

  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      shown <- capture.output(display <- withVisible(print(overview)))
      expect_identical(display, list(value = overview, visible = FALSE))
      end <- grep("^Economic events:", shown)
      expect_length(end, 1L)
      lead <- shown[seq_len(end)]
      expect_lte(length(lead), 8L)
      expect_true(all(nzchar(lead)))
      expect_lte(max(nchar(lead)), 80L)
      expect_match(lead[1L], "^x+\\.\\.\\. \\| INCOMPLETE \\(valuation_horizon_exhausted\\)$")
      expect_identical(shown[end + 1L], "")
      expect_identical(shown[end + 2L], paste("Run ID:", id))
      expect_identical(grep("^Run ID:", shown), end + 2L)
      expect_identical(lead[2L],
        "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs")
      expect_identical(grep("^Total Return:", lead, value = TRUE), "Total Return: 0.00% (achieved prefix)")
      expect_identical(grep("^Withheld:", lead, value = TRUE),
        "Withheld: annualized_return, volatility, sharpe_ratio")
      expect_identical(sum(grepl("withheld (achieved window is shorter than requested)", shown, fixed = TRUE)), 3L)
      expect_identical(sum(grepl("valuation_horizon_exhausted", shown, fixed = TRUE)), 1L)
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
  withr::local_options(width = 80L)
  status <- "DONE (completion evidence unavailable)"
  for (object in list(bt, s)) {
    shown <- capture.output(display <- withVisible(print(object)))
    expect_identical(display, list(value = object, visible = FALSE))
    cash <- grep("insufficient_cash", shown, fixed = TRUE)
    expect_length(cash, 1L)
    expect_identical(shown[cash], "unavailable cash refusals (insufficient_cash)")
    if (identical(object, bt)) {
      header <- shown[seq_len(cash - 1L)]
      expect_identical(header[[1L]], "unevidenced")
      expect_true(all(startsWith(header[-(1:2)], "  ")))
      expect_lte(max(nchar(header, type = "width")), 80L)
      expect_identical(paste(trimws(header[-1L]), collapse = " "), paste(
        status, "2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC"))
    } else {
      header <- paste("unevidenced |", status)
      expect_identical(which(shown == header), 1L)
    }
    expect_false(any(grepl("^First cash refusal:|ledgr_(run_explain|results)\\(", shown)))
    expect_identical(completion_route_count(shown), 0L)
  }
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
      co <- summary(bt, what = "completion")
      expect_identical(co$completion_status, if (stopped) "INCOMPLETE" else "DONE")
      expect_identical(co$affected_instrument_ids, if (stopped) "AAA" else character())
      expect_identical(co$insufficient_cash_count, expected)
      # Every case's first counted refusal is decided on the first session.
      first_time <- as.POSIXct(if (expected > 0L) "2020-01-01 16:00:00" else NA_character_, tz = "UTC")
      expect_identical(co$first_insufficient_cash_instrument_id,
        if (expected > 0L) expected_ids[[1L]] else NA_character_)
      expect_identical(co$first_insufficient_cash_decision_ts_utc, first_time)
      s <- summary(bt)
      expect_identical(s$completion, co)
      check_display <- function(display, object) {
        lines <- capture.output(result <- withVisible(display))
        expect_false(result$visible)
        expect_identical(result$value, object)
        line <- grep("insufficient_cash", lines, value = TRUE, fixed = TRUE)
        expect_length(line, 1L)
        expect_identical(line, sprintf("%d cash refusals (insufficient_cash)", expected))
        hint <- grep("ledgr_run_explain(", lines, fixed = TRUE)
        expect_identical(grep("^First cash refusal:", lines), hint)
        diagnostics <- 'See ledgr_results(bt, "diagnostics").'
        route <- grep("ledgr_results(", lines, fixed = TRUE)
        if (expected > 0L) {
          expect_identical(lines[route], diagnostics)
          # The printed call is executable and explains the first refusal.
          expect_length(hint, 1L)
          expect_lt(hint, route)
          call_lines <- lines[seq.int(hint, route - 1L)]
          expect_true(all(startsWith(call_lines[-1L], "  ")))
          expect_identical(paste(trimws(call_lines), collapse = " "), sprintf(
            'First cash refusal: ledgr_run_explain(bt, "%s", "2020-01-01 16:00:00")', expected_ids[[1L]]))
          call_lines[[1L]] <- sub("^First cash refusal: ", "", call_lines[[1L]])
          why <- eval(parse(text = call_lines), list(bt = bt))
          expect_identical(why$instrument_id, expected_ids[[1L]])
          expect_identical(why$ts_utc, first_time)
          expect_identical(why$execution_outcome, "no_fill")
          expect_identical(why$execution_reason, "insufficient_cash")
        } else {
          expect_length(hint, 0L)
          expect_length(route, 0L)
        }
        lines
      }
      check_display(print(bt), bt)
      check_display(print(s), s)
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
