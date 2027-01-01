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
  bar_summary <- capture.output(print(ledgr::ledgr_run_info(bar_snapshot, "result")))
  expect_true(any(grepl("^Fill Timing:\\s+dense_bar_timestamp$", bar_summary)))
  expect_true(any(grepl("^Timing Version:\\s+N/A$", bar_summary)))
  declared_summary <- capture.output(print(ledgr::ledgr_run_info(declared_snapshot, "declared")))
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
  expect_identical(shown, ws136_display("first-summary"))
  expect_identical(summary(bt)$capital, list(opening_cash = 50, initial_equity = 70, final_equity = 70))
  printed <- capture.output(print(bt))
  expect_identical(printed, ws136_display("first-overview"))
  route <- sub("^Use (summary.*[)]).*$", "\\1",
    grep('^Use summary[(]bt, what = "completion"', printed, value = TRUE))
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
  expect_identical(shown, ws136_display("first-frozen"))
  # print(bt) states every status, DONE included, and puts the economic-event
  # headline above the sizing, schedule and calendar lines.
  done <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  printed <- capture.output(print(done))
  expect_identical(printed, ws136_display("first-done"))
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

  expect_identical(completion$achieved_end_utc, as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
  expect_identical(completion$last_fully_valued_ts_utc, completion$achieved_end_utc)
  objects <- list(bt, overview, completion)
  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      expected_output <- lapply(paste0("quoted-", c("overview", "summary", "completion"), "-", width),
        ws136_display)
      for (i in seq_along(objects)) {
        object <- objects[[i]]
        shown <- capture.output(display <- withVisible(print(object)))
        expect_identical(display, list(value = object, visible = FALSE))
        expect_identical(class(display$value), class(object))
        expect_identical(shown, expected_output[[i]])
        start <- which(shown == "First cash refusal:") + 1L
        finish <- start - 1L + match(TRUE, endsWith(shown[start:length(shown)], ")"))
        call_lines <- shown[start:finish]
        expect_identical(paste(c("First cash refusal:", trimws(call_lines)), collapse = " "), entry)
        # An indivisible quoted instrument argument may exceed the console width.
        over_width <- call_lines[nchar(call_lines, type = "width") > width]
        allowed <- if (nchar(argument, type = "width") + 4L > width) paste0("    ", argument) else character()
        expect_true(all(over_width %in% allowed))
        expect_identical(eval(parse(text = call_lines)), expected)
      }

      shown <- capture.output(print(bt))
      route <- sub("^Use (summary.*[)]).*$", "\\1",
        grep('^Use summary[(]bt, what = "completion"', shown, value = TRUE))
      expect_identical(eval(parse(text = route)), completion)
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
  expect_identical(ledgr:::ledgr_result_window(completion, headline$start_ts_utc, headline$end_ts_utc, 120L),
    c("", "Requested    2020-01-05 09:30:07 to 2020-01-06 09:30:07 UTC",
      "Valued       2020-01-01 09:30:07 to 2020-01-02 09:30:07 UTC"))
  expect_identical(ledgr:::ledgr_result_stop(completion, ""), list(heading = "Run stopped", sentence = "The run stopped before completion"))
})

test_that("a clean overview shows DONE and zero cash refusals without routes", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$hold())
  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      shown <- capture.output(display <- withVisible(print(bt)))
      expect_identical(display, list(value = bt, visible = FALSE))
      expect_identical(shown[1:2], c("result | DONE", "2020-01-01 to 2020-01-03 UTC"))
      expect_length(grep("cash refusals", shown, fixed = TRUE), 0L)
      expect_false(any(grepl('WARNING:|summary\\(bt, what =|ledgr_run_explain\\(|ledgr_results\\(bt,|History policy:', shown)))
      for (object in list(summary(bt), summary(bt, what = "completion"))) {
        output <- capture.output(display <- withVisible(print(object)))
        expect_identical(display, list(value = object, visible = FALSE))
        expect_length(grep("cash refusals (insufficient_cash)", output, fixed = TRUE), 0L)
        expect_false(any(grepl("WARNING:|ledgr_run_explain", output)))
        if (inherits(object, "ledgr_run_completion")) {
          expect_false(any(grepl("^  (Reason|Affected Exposure|Exposure Basis) ", output)))
        } else {
          expect_false(any(startsWith(output, 'See ledgr_results(bt, "diagnostics")')))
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
  expect_identical(co$achieved_end_utc, as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
  expect_identical(co$last_fully_valued_ts_utc, co$achieved_end_utc)
  expect_true(is.na(co$last_executed_ts_utc))
  for (width in c(48L, 80L, 120L)) {
    withr::with_options(list(width = width), {
      shown <- capture.output(display <- withVisible(print(overview)))
      expect_identical(display, list(value = overview, visible = FALSE))
      expect_identical(shown, ws136_display(paste0("held-summary-", width)))
      for (lines in list(shown, capture.output(print(bt)))) {
        joined <- paste(trimws(lines), collapse = " ")
        for (window in c("requested", "achieved")) {
          endpoints <- c(co[[paste0(window, "_start_utc")]], co[[paste0(window, "_end_utc")]])
          label <- if (window == "requested") "Requested" else "Valued"
          bounds <- paste(format(endpoints, "%Y-%m-%d %H:%M:%S", tz = "UTC"), collapse = " to ")
          expect_match(gsub(" +", " ", joined), paste(label, bounds, "UTC"), fixed = TRUE)
        }
      }
      focused <- capture.output(display <- withVisible(print(co)))
      expect_identical(focused, ws136_display(paste0("held-focused-", width)))
      expect_identical(display, list(value = co, visible = FALSE))
      expect_identical(focused[1L], shown[1L])
      expect_identical(co$run_id, bt$run_id)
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
          label <- if (window == "achieved") "Valued" else "Requested"
          fields <- paste0(window, c("_start_utc", "_end_utc"))
          expect_identical(sub(paste0("^", label, " +"), "", grep(paste0("^", label, " "), focused, value = TRUE)),
                           paste(vapply(fields, stamp, ""), collapse = "   "))
        }
      }
      expect_length(grep("^Last Fully Valued ", focused), 0L)
      expect_identical(grep("^Last Execution ", focused, value = TRUE), "Last Execution     none recorded")
      reason <- grep("^  Reason +No permissible", focused)
      expected_reason <- if (width == 48L) {
        c("  Reason             No permissible price", "                     available")
      } else {
        "  Reason             No permissible price available"
      }
      expect_identical(focused[reason + seq_along(expected_reason) - 1L], expected_reason)
      expect_identical(grep("^  Reason Code ", focused, value = TRUE), "  Reason Code        valuation_horizon_exhausted")
      expect_match(grep("^  Affected IDs", focused, value = TRUE), "AAA$")
      basis <- grep("^  Exposure Basis", focused)
      expect_match(paste(trimws(focused[basis:(basis + 1L)]), collapse = " "), "Last accepted close (gross)", fixed = TRUE)
      expect_lte(max(nchar(focused, type = "width")), width)
      expect_false(any(grepl("ledgr_run_explain", focused, fixed = TRUE)))
    })
  }

  reasons <- rbind(
    c("valuation_horizon_exhausted", "No permissible price for AAA", "No permissible price available"),
    c("terminal_mark_unavailable", "The price needed to settle AAA was unavailable",
      "The price needed for settlement was unavailable"),
    c("terminal_settlement_unsupported", "No supported settlement applied to AAA",
      "No supported settlement applied"),
    c("corporate_action_cash_refused", "The corporate-action policy blocked a cash settlement for AAA",
      "The corporate-action policy blocked a cash settlement"),
    c("corporate_action_quantity_refused", "The corporate-action policy blocked an action on AAA",
      "The corporate-action policy blocked an action"),
    c("risk_mark_unavailable", "Risk checks found no permitted price for a new or larger position in AAA",
      "Risk checks found no permitted price for a new or larger position"),
    c("affordability_reconciliation_failed", rep("Recorded cash differed from the expected balance by more than allowed", 2L)),
    c("future_code", rep("The run stopped before completion", 2L)),
    c(NA_character_, NA_character_, "not recorded"))
  for (i in seq_len(nrow(reasons))) {
    probe <- co
    probe$stop_reason <- reasons[i, 1L]
    probe$affected_instrument_ids <- character()
    probe$affected_exposure <- NA_real_
    probe$affected_exposure_basis <- NA_character_
    probe$affected_exposure_ts_utc[] <- NA
    expect_identical(ledgr:::ledgr_result_stop(probe, "AAA")$sentence,
      if (is.na(probe$stop_reason)) NULL else reasons[i, 2L])
    for (width in c(48L, 80L, 120L)) {
      lines <- withr::with_options(list(width = width), capture.output(print(probe)))
      reason <- which(grepl("^  Reason( +|$)", lines))[1L]
      code <- which(grepl("^  Reason Code( +|$)", lines))
      ids <- grep("^  Affected IDs", lines)
      joined <- function(from, to, label) {
        trimws(sub(label, "", paste(trimws(lines[from:to]), collapse = " "), fixed = TRUE))
      }
      expect_identical(joined(reason, code - 1L, "Reason"), reasons[i, 3L])
      expect_match(lines[reason], "^  Reason {13}[^ ]")
      if (code > reason + 1L) {
        expect_true(all(grepl("^ {21}[^ ]", lines[seq.int(reason + 1L, code - 1L)])))
      }
      expect_identical(joined(code, ids - 1L, "Reason Code"),
        if (is.na(probe$stop_reason)) "not recorded" else probe$stop_reason)
      expect_lte(max(nchar(lines[reason:(ids - 1L)], type = "width")), width)
    }
  }

  zero <- co
  zero$affected_exposure <- 0
  unknown <- co
  unknown$affected_exposure <- NA_real_
  for (case in list(list(zero, "$0.00"), list(unknown, "unknown"))) {
    shown <- capture.output(print(case[[1L]]))
    expect_identical(sub("^  Affected Exposure +", "", grep("^  Affected Exposure", shown, value = TRUE)), case[[2L]])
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
      at <- grep("^  Affected IDs", shown)
      end <- grep("^  Affected Exposure", shown)
      entry <- shown[seq.int(at, end - 1L)]
      entry[[1L]] <- sub("^  Affected IDs", "", entry[[1L]])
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
      first_detail <- grep("^  Frozen valuation:", printed)
      headline <- printed[seq_len(first_detail - 1L)]
      expect_identical(paste(trimws(headline), collapse = " "),
                       "WARNING: this result relies on declared valuation or terminal assumptions.")
      expect_lte(max(nchar(headline, type = "width")), width)
      expect_length(grep("^WARNING:", printed), 1L)
      opening_cash <- grep("^Opening Cash ", printed)
      expect_lt(first_detail, opening_cash)
      detail <- paste(trimws(printed[first_detail:(opening_cash - 1L)]), collapse = " ")
      expect_match(detail, 'exhausted = "freeze"', fixed = TRUE)
      expect_match(detail, 'frozen_terminal_position = "write_off"', fixed = TRUE)
      terminal <- grep("^    AAA .*default: assumed worthless", printed)
      if (width <= 80L) expect_match(printed[terminal + 1L], "^ {6}[^ ]")
      expect_lt(grep("frozen_terminal_position", printed, fixed = TRUE), opening_cash)
      shown <- capture.output(print(summary(bt)))
      warning <- grep("^WARNING:", shown)
      details <- which(shown == "Assumption details:")
      returns <- grep("^  Total Return ", shown)
      expect_length(warning, 1L)
      expect_lt(warning, details)
      opening_cash <- grep("^  Opening Cash ", shown)
      expect_lt(details, opening_cash)
      expect_lt(details, returns)
      expect_match(paste(trimws(shown[warning:(details - 1L)]), collapse = " "),
        "frozen marks, assumed terminal outcomes", fixed = TRUE)
      declarations <- paste(trimws(shown[seq.int(details + 1L, opening_cash - 1L)]), collapse = " ")
      expect_match(declarations, 'exhausted = "freeze"', fixed = TRUE)
      expect_match(declarations, 'frozen_terminal_position = "write_off"', fixed = TRUE)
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
  expect_identical(focused, c("unevidenced | DONE", "", "Completion evidence unavailable.",
    "Coverage of the requested period cannot be verified.", "Cash refusal count unavailable."))
  for (width in c(48L, 80L, 120L)) {
    expected_overview <- ws136_display(paste0("missing-overview-", width))
    expected_summary <- ws136_display(paste0("missing-summary-", width))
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
      co <- summary(bt, what = "completion")
      last_valued <- tail(ledgr::ledgr_results(bt, "equity")$ts_utc, 1L)
      expect_identical(co$achieved_end_utc, last_valued)
      expect_identical(co$last_fully_valued_ts_utc, last_valued)
      if (id == "mixed") {
        fills <- ledgr::ledgr_results(bt, "fills")
        expect_identical(fills$instrument_id, "AAA")
        expect_identical(co$last_executed_ts_utc, fills$ts_utc)
      }
      expect_identical(co$completion_status, if (stopped) "INCOMPLETE" else "DONE")
      expect_identical(co$affected_instrument_ids, if (stopped) "AAA" else character())
      expect_identical(co$insufficient_cash_count, expected)
      expect_identical(co$first_insufficient_cash_instrument_id,
        if (expected > 0L) expected_ids[[1L]] else NA_character_)
      expect_identical(co$first_insufficient_cash_decision_ts_utc, first_time)
      s <- summary(bt)
      expect_identical(s$completion, co)
      check_display <- function(display, object, view) {
        lines <- capture.output(result <- withVisible(display))
        expect_false(result$visible)
        expect_identical(result$value, object)
        expect_identical(lines, ws136_display(paste(id, view, sep = "-")))
        if (expected > 0L) {
          expect_identical(grep("cash refusal[s]? [(]insufficient_cash[)]", trimws(lines), value = TRUE),
            sprintf("%d cash refusal%s (insufficient_cash)", expected, if (expected == 1L) "" else "s"))
          # The printed call is executable and explains the first refusal.
          start <- which(lines == "First cash refusal:") + 1L
          finish <- start - 1L + match(TRUE, endsWith(lines[start:length(lines)], ")"))
          call_lines <- lines[start:finish]
          why <- eval(parse(text = call_lines), list(bt = bt))
          expect_identical(why$instrument_id, expected_ids[[1L]])
          expect_identical(why$ts_utc, first_time)
          expect_identical(why$execution_outcome, "no_fill")
          expect_identical(why$execution_reason, "insufficient_cash")
        }
      }
      check_display(print(bt), bt, "overview")
      check_display(print(s), s, "summary")
      check_display(print(co), co, "completion")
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

test_that("a missing bar-native completion still validates the diagnostic summary", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  on.exit(close(bt))
  con <- disposable_connection(bt$db_path)
  DBI::dbExecute(con, "DELETE FROM run_completion")
  DBI::dbExecute(con, "DELETE FROM run_diagnostic_summary")
  expect_error(print(bt), class = "ledgr_diagnostic_corrupt")
})

test_that("financial displays preserve missing equity and share ordered drawdown", {
  bt <- result_backtest(list(AAA = c(10, 11, 12, 13, 14)), function(ctx, params) c(AAA = 1))
  on.exit(close(bt))
  con <- disposable_connection(bt$db_path)
  times <- ledgr::ledgr_results(bt, "equity")$ts_utc
  set_equity <- function(values) {
    DBI::dbExecute(con,
      "UPDATE equity_curve SET equity = ? WHERE ts_utc = ?", params = list(values, times))
  }
  set_equity(c(NA_real_, 111, 109, 110, NA_real_))
  expect_warning(report <- summary(bt), "no non-missing arguments to min")
  expect_identical(report$capital[c("initial_equity", "final_equity")],
    list(initial_equity = NA_real_, final_equity = NA_real_))
  expect_warning(shown <- capture.output(print(bt)), "no non-missing arguments to min")
  expect_identical(gsub(" +", " ", grep("^(Initial|Final) Equity", shown, value = TRUE)),
    c("Initial Equity unavailable", "Final Equity unavailable"))
  set_equity(c(110, NA_real_, 109, 110, 112))
  expect_identical(ledgr::ledgr_compute_metrics(bt)$max_drawdown, 0)
  expect_output(print(bt), "Max Drawdown +0[.]00%")
})

test_that("finite values that exceed fixed display width use scientific notation", {
  rendered <- withr::with_options(list(width = 48L),
    ledgr:::ledgr_financial_rows(c("Annualized Return" = 1.371183e307,
      "Max Drawdown" = -0.5, "Average Trade" = 1e200), c("%", "%", "$"), "  "))
  expect_match(rendered[[1L]], "1.37e+309%", fixed = TRUE)
  expect_match(rendered[[2L]], "-50.00%", fixed = TRUE)
  expect_match(rendered[[3L]], "$1.00e+200", fixed = TRUE)
  expect_true(all(nzchar(rendered) & nchar(rendered) <= 48L))
  amounts <- ledgr:::ledgr_financial_rows(
    c("Initial Equity" = 999999999999.99, "Final Equity" = 100400000, "Opening Cash" = 100000001), "$", "  ")
  expect_identical(sub("^.*[$]", "$", amounts), c("$999,999,999,999.99", "$100,400,000.00", "$100,000,001.00"))
  expect_lte(max(nchar(amounts, type = "width")), 48L)
  expect_match(ledgr:::ledgr_financial_rows(c("Closed Trades" = 100000001), "count"), "100,000,001$", fixed = FALSE)
  expect_match(ledgr:::ledgr_financial_rows(c("Total Return" = 9999999999), "%"), "999999999900.00%", fixed = TRUE)
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(1, 16.55))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(0, positions = c(AAA = 1), cost_basis = c(AAA = 1)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE, after = FALSE)
  expect_true(is.finite(ledgr::ledgr_compute_metrics(bt)$annualized_return))
  for (object in list(bt, summary(bt))) {
    shown <- withr::with_options(list(width = 48L), capture.output(print(object)))
    expect_match(grep("Annualized Return", shown, value = TRUE), "1.37e+309%", fixed = TRUE)
    expect_lte(max(nchar(shown, type = "width")), 48L)
    expect_false(any(!nzchar(shown[-1L]) & !nzchar(shown[-length(shown)])))
  }
})

test_that("the financial stop sentence quotes a comma inside one affected ID", {
  completion <- list(stop_reason = "valuation_horizon_exhausted",
    affected_instrument_ids = c("A, B", "C"),
    affected_exposure_ts_utc = as.POSIXct("2020-01-03", tz = "UTC"))
  expect_true('No permissible price for "A, B", C (valuation_horizon_exhausted).' %in%
    ledgr:::ledgr_result_stop_block(completion, 120L))
})

test_that("financial missing labels share the percentage endpoint at supported widths", {
  values <- c("Long label with percentage" = 0, "Annualized Return" = NA_real_,
    "Win Rate" = NA_real_, "Sharpe Ratio" = NA_real_, "Closed Trades" = 100000001)
  for (width in c(48L, 80L, 120L)) for (indent in c("", "  ")) {
    withr::with_options(list(width = width), {
      lines <- ledgr:::ledgr_financial_rows(values, c("%", "%", "%", "ratio", "count"), indent,
        withheld = "Annualized Return", unavailable = "unavailable (no closed trades)")
      starts <- regexpr("withheld|unavailable|N/A", lines[2:4])
      expect_identical(as.integer(starts + attr(starts, "match.length") - 1L),
        rep(nchar(lines[1L]), 3L))
      expect_match(lines[3L], "unavailable (no closed trades)", fixed = TRUE)
      expect_match(lines[5L], "100,000,001$", fixed = FALSE)
      wide <- ledgr:::ledgr_financial_rows(c("Initial Equity" = 999999999999.99,
        "Total Return" = 0, "Annualized Return" = NA_real_), c("$", "%", "%"), indent,
        withheld = "Annualized Return")
      expect_identical(nchar(wide[2:3]), rep(nchar(wide[2L]), 2L))
      expect_lte(max(nchar(wide)), width)
    })
  }
})
