# contracts.md#contract-promotion-selection-status, and the incomplete-candidate
# refusals of contracts.md#contract-result-return-panels
# Reference: clean cash 1000; bankrupt AAA costs 100 and writes off to zero;
# delisted BBB stops rather than assuming a terminal settlement.

test_that("mixed status candidates disclose counts and flags while only DONE remains eligible", {
  lifetime <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "BBB"),
    effective_from = as.POSIXct(c("2020-01-05 16:00:00", "2020-01-04 16:00:00"), tz = "UTC"),
    knowledge_time = as.POSIXct(c("2020-01-05 15:59:59", "2020-01-04 15:59:59"), tz = "UTC"),
    assertion = "known_inactive", terminal_event = c("bankruptcy", "delisted")))
  snapshot <- availability_snapshot(list(AAA = c(100, 100, rep(NA_real_, 4)),
    BBB = c(50, 50, 50, rep(NA_real_, 3)), CLOCK = rep(10, 6)), families = list(lifetime),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (params$asset == "fail") stop("deliberate candidate failure")
    targets <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T16:00:00Z" && params$asset != "clean") targets[[params$asset]] <- 1
    targets
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  valuation_policy = ledgr::ledgr_valuation_stale(1),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(clean = list(strategy = list(asset = "clean")),
    frozen = list(strategy = list(asset = "AAA")), incomplete = list(strategy = list(asset = "BBB")),
    failed = list(strategy = list(asset = "fail"))), retain = ledgr::ledgr_sweep_retention("completed"))
  expect_identical(sweep$status, c("DONE", "DONE", "INCOMPLETE", "FAILED"))
  expect_identical(sweep$valuation_state, c("current", "frozen", "current", NA_character_))
  expect_identical(sweep$frozen_instrument_sessions, c(0L, 1L, 0L, NA_integer_))
  expect_identical(sweep$assumed_terminal_outcomes, c(0L, 1L, 0L, NA_integer_))
  expect_identical(sweep$stop_reason, c(NA_character_, NA_character_, "terminal_settlement_unsupported", NA_character_))
  expect_identical(unname(sweep$affected_instrument_ids), list(character(), character(), "BBB", NA_character_))
  expect_identical(sweep$final_equity[1:2], c(1000, 900))
  expect_equal(sweep$max_frozen_equity_weight[[2]], 0.1, tolerance = 0)
  expect_identical(sweep$frozen_at_end_value[[2]], 0)
  expect_identical(names(sweep)[4:23], evaluation_fields)
  expect_identical(sweep$completion_evidence_available, c(TRUE, TRUE, TRUE, FALSE))
  expect_identical(sweep$completion_status, c("DONE", "DONE", "INCOMPLETE", NA_character_))
  expect_identical(sweep$assumptions_available, c(TRUE, TRUE, TRUE, NA))
  # LCL-0541 (the LDG-3202 correction): an incomplete candidate's annualized
  # return is a typed missing value, never 0, in memory and after reopening.
  expect_identical(sweep$annualized_return[[1]], 0)
  expect_identical(sweep$annualized_return[3:4], c(NA_real_, NA_real_))
  broken <- sweep
  broken$completion_evidence_available[1] <- FALSE
  expect_error(ledgr::ledgr_sweep_save(broken, snapshot, sweep_id = "mixed"),
               class = "ledgr_sweep_invalid_completion")
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "mixed")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "mixed")
  expect_identical(reopened$status, sweep$status)
  for (field in evaluation_fields) expect_identical(reopened[[field]], sweep[[field]], label = field)
  expect_identical(reopened$annualized_return[3:4], c(NA_real_, NA_real_))
  # LDG-3448. Even a zero volatility on a flat stopped prefix is withheld.
  for (view in list(sweep, reopened)) {
    expect_identical(view$volatility[c(1, 3)], c(0, NA_real_))
    expect_identical(view$sharpe_ratio[c(1, 3)], c(NA_real_, NA_real_))
  }
  stale <- c(annualized_return = 0, volatility = Inf, sharpe_ratio = NaN)
  for (field in names(stale)) {
    bad <- reopened
    bad[[field]][3] <- stale[[field]]
    expect_error(ledgr::ledgr_sweep_review(bad, rank_by = -final_equity),
      class = "ledgr_invalid_sweep_review_input", info = field)
    expect_error(ledgr::ledgr_sweep_filter(bad,
      ledgr::ledgr_business_objective(ledgr::ledgr_objective_max_drawdown(1))),
      class = "ledgr_invalid_sweep_filter_input", info = field)
    expect_error(ledgr::ledgr_sweep_returns_panel(bad, candidates = "clean"),
      class = "ledgr_invalid_sweep_panel_input", info = field)
    for (id in c("clean", "incomplete")) {
      result <- tryCatch(ledgr::ledgr_candidate(bad, id), error = identity)
      expect_s3_class(result, "ledgr_invalid_sweep_candidate_input")
    }
  }
  # Detached inputs can omit the rate, but cannot recycle or coerce it.
  view <- as.data.frame(reopened)
  for (rate in list(NA_real_, rep(NA, 4), matrix(NA_real_, 4, 1))) {
    bad <- unclass(view)
    bad$annualized_return <- rate
    class(bad) <- "data.frame"
    result <- tryCatch(suppressMessages(ledgr::ledgr_candidate(bad)), error = identity)
    expect_s3_class(result, "ledgr_invalid_sweep_candidate_input")
  }
  # LDG-3446: a relabelled alternative must fail before population projection,
  # even if a panel request names only the unaltered candidate.
  swapped <- reopened
  swapped$candidate_id[c(1, 3)] <- swapped$candidate_id[c(3, 1)]
  expect_error(ledgr::ledgr_sweep_returns_panel(swapped, candidates = "incomplete"),
    class = "ledgr_invalid_sweep_panel_input")
  expect_error(ledgr::ledgr_sweep_filter(swapped,
    ledgr::ledgr_business_objective(ledgr::ledgr_objective_positive_trajectory())),
    class = "ledgr_invalid_sweep_panel_input")
  expect_identical(ledgr::ledgr_sweep_returns_panel(reopened[c(2, 1), ])$candidate_ids,
    c("frozen", "clean"))
  wrong <- reopened
  wrong$status[3] <- "DONE"
  expect_error(ledgr::ledgr_sweep_review(wrong, rank_by = -final_equity),
    class = "ledgr_invalid_sweep_review_input")
  expect_error(ledgr::ledgr_sweep_filter(wrong,
    ledgr::ledgr_business_objective(ledgr::ledgr_objective_max_drawdown(1))),
    class = "ledgr_invalid_sweep_filter_input")
  expect_error(ledgr::ledgr_sweep_returns_panel(wrong, candidates = "clean"),
    class = "ledgr_invalid_sweep_panel_input")
  review <- ledgr::ledgr_sweep_review(sweep, rank_by = -final_equity)
  expect_identical(review$counts[c("attempted", "done", "incomplete", "failed", "frozen_done", "assumed_done")],
    list(attempted = 4L, done = 2L, incomplete = 1L, failed = 1L, frozen_done = 1L, assumed_done = 1L))
  expect_identical(review$ranked$candidate_id, c("clean", "frozen"))
  expect_identical(ledgr::ledgr_candidate(review, "frozen"), ledgr::ledgr_candidate(review$ranked, 2L))
  # Valuation flags travel beside the ranking.
  expect_identical(review$ranked$valuation_state, c("current", "frozen"))
  expect_identical(review$ranked$frozen_instrument_sessions, c(0L, 1L))
  expect_identical(review$ranked$assumed_terminal_outcomes, c(0L, 1L))
  expect_identical(review$issues$candidate_id, c("incomplete", "failed"))
  for (field in evaluation_fields) {
    expect_identical(review$top[[field]], sweep[[field]][1:2], label = field)
    expect_identical(review$issues[[field]], sweep[[field]][3:4], label = field)
  }
  expect_identical(review$issues$stop_reason, c("terminal_settlement_unsupported", NA_character_))
  filtered <- ledgr::ledgr_sweep_filter(sweep,
    ledgr::ledgr_business_objective(ledgr::ledgr_objective_max_drawdown(1)))
  expect_setequal(unique(filtered$tear_down$candidate_id), c("clean", "frozen"))
  expect_error(ledgr::ledgr_candidate(sweep, "incomplete", allow_failed = TRUE), class = "ledgr_incomplete_sweep_candidate")
  expect_error(ledgr::ledgr_candidate(sweep, "failed"), class = "ledgr_failed_sweep_candidate")
  failed <- ledgr::ledgr_candidate(sweep, "failed", allow_failed = TRUE)
  expect_error(ledgr::ledgr_promote(exp, failed, run_id = "failed"), class = "ledgr_promote_failed_candidate")
  # ledgr_candidate() never extracts an INCOMPLETE row, so a candidate object
  # carrying that status is built from the failed one to reach the promotion refusal.
  incomplete <- failed
  incomplete$status <- "INCOMPLETE"
  expect_error(ledgr::ledgr_promote(exp, incomplete, run_id = "incomplete"), class = "ledgr_promote_incomplete_candidate")
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
  run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, "frozen"), run_id = "eligible-frozen")
  on.exit(close(run), add = TRUE)
  expect_identical(ledgr::ledgr_run_info(snapshot, "eligible-frozen")$status, "DONE")
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 900)
  for (surface in list(sweep, review)) {
    text <- paste(capture.output(print(surface)), collapse = "\n")
    expect_match(text, "4 candidates attempted: 2 done, 1 incomplete, 1 failed.", fixed = TRUE)
  }
  # Run-list and comparison prints count stored runs by status.
  clean <- ledgr::ledgr_run(exp, params = list(asset = "clean"), run_id = "clean")
  on.exit(close(clean), add = TRUE)
  stopped <- ledgr::ledgr_run(exp, params = list(asset = "BBB"), run_id = "stopped")
  on.exit(close(stopped), add = TRUE)
  expect_error(ledgr::ledgr_run(exp, params = list(asset = "fail"), run_id = "broken"), "deliberate candidate failure")
  for (surface in list(ledgr::ledgr_run_list(snapshot), ledgr::ledgr_run_compare(snapshot))) {
    text <- paste(capture.output(print(surface)), collapse = "\n")
    expect_match(text, "4 runs attempted: 2 done, 1 incomplete, 1 failed.", fixed = TRUE)
  }
})

test_that("review and sweep prints show each issue's status and cause at 80 columns and name the issue table", {
  # BBB is delisted on day 4 under a refuse policy, so the candidate holding
  # it stops; another fails; another warns once and completes.
  snapshot <- availability_snapshot(list(BBB = c(50, 50, 50, rep(NA_real_, 3)), CLOCK = rep(10, 6)),
    families = list(availability_terminal("BBB", day = 4L, label = "delisted")),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (params$mode == "fail") stop("deliberate candidate failure")
    if (params$mode == "warn" && ctx$ts_utc == "2020-01-02T16:00:00Z") warning("deliberate candidate warning")
    targets <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T16:00:00Z" && params$mode == "stop") targets[["BBB"]] <- 1
    targets
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  sweep <- suppressWarnings(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(
    clean = list(strategy = list(mode = "clean")), stopped = list(strategy = list(mode = "stop")),
    failed = list(strategy = list(mode = "fail")), warned = list(strategy = list(mode = "warn")))))
  expect_identical(sweep$status, c("DONE", "INCOMPLETE", "FAILED", "DONE"))
  review <- ledgr::ledgr_sweep_review(sweep, rank_by = -final_equity)
  # The returned issue table keeps its columns and values.
  expect_identical(names(review$issues), c("strategy_params", "feature_params", "candidate_id", "candidate_row",
    "status", evaluation_fields, "error_class", "error_msg", "warnings"))
  expect_identical(review$issues$candidate_id, c("stopped", "failed", "warned"))
  expect_identical(ledgr::ledgr_candidate(review, "warned"), ledgr::ledgr_candidate(review$ranked, 2L))
  expect_identical(review$issues$strategy_params, c("mode=\"stop\"", "mode=\"fail\"", "mode=\"warn\""))
  expect_identical(review$issues$stop_reason, c("terminal_settlement_unsupported", NA, NA))
  expect_identical(review$issues$error_class[2:3], c("ledgr_strategy_error", NA))
  withr::local_options(width = 80)
  text <- capture.output(print(review))
  expect_true(all(nchar(text, type = "width") <= 80L))
  issue <- function(ids) vapply(ids, function(id) match(TRUE, startsWith(text, paste0("  ", id, " "))), integer(1))
  # Each issue line gives the cause (for a failure the strategy's own message
  # after the error class); the next line gives the row's settings.
  expect_match(text[[issue("stopped")]], "^  stopped +INCOMPLETE +stop: terminal_settlement_unsupported$")
  expect_match(text[[issue("failed")]], "^  failed +FAILED +ledgr_strategy_error: deliberate candidate failure")
  expect_match(text[[issue("warned")]], "^  warned +DONE +warning: deliberate candidate warning$")
  expect_identical(text[issue(c("stopped", "failed", "warned")) + 1L],
    c("    settings: {mode=\"stop\"}", "    settings: {mode=\"fail\"}", "    settings: {mode=\"warn\"}"))
  # The named route gives a failed row's full settings.
  expect_match(paste(text, collapse = " "), paste("Full settings: ledgr_candidate(sweep, \"<candidate_id>\",",
    "allow_failed = TRUE). Error messages and all warnings: review$issues."), fixed = TRUE)
  expect_identical(ledgr::ledgr_candidate(sweep, "failed", allow_failed = TRUE)$params, list(mode = "fail"))
  # A reopened sweep previews the same typed settings.
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "issues")
  reopened <- capture.output(print(ledgr::ledgr_sweep_review(ledgr::ledgr_sweep_open(snapshot, "issues"),
    rank_by = -final_equity)))
  expect_identical(reopened[startsWith(reopened, "    settings: ")], text[startsWith(text, "    settings: ")])
  # A long error class leaves room for the message.
  long <- tibble::tibble(!!!ledgr:::ledgr_evaluation_completion(),
    candidate_id = c("f", "g"), status = "FAILED", error_class = strrep("c", 90L),
    error_msg = c("meaningful diagnostic", paste("long diagnostic", strrep("detail ", 15L))),
    params = list(list(qty = 1), list(qty = 2)), feature_params = list(list(), list()))
  shown <- capture.output(print(ledgr::ledgr_sweep_review(long, rank_by = candidate_id)))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_true(any(grepl("^  f +FAILED +c+\\.\\.\\.c+: meaningful diagnostic$", shown)))
  expect_true(any(grepl("^  g +FAILED +c+\\.\\.\\.c+: long diagnostic detail.*\\.\\.\\.$", shown)))
  # The sweep print states counts, the issue pointer and the row order before
  # the rows, and wraps the hidden-column list after them.
  shown <- capture.output(print(sweep))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  first_table <- match(TRUE, startsWith(shown, "# A tibble"))
  expect_lt(match("# i Failures and warnings: ledgr_sweep_review(x, rank_by = ...)$issues.", shown), first_table)
  expect_lt(match(TRUE, startsWith(shown, "# i 4 candidates attempted")), first_table)
  expect_lt(match(TRUE, startsWith(shown, "# i Rows are printed in their current table order")), first_table)
  hidden <- match(TRUE, startsWith(shown, "# i Hidden columns"))
  expect_true(startsWith(shown[[hidden + 1L]], "#   "))
  clean <- capture.output(print(sweep[1L, ]))
  expect_false(any(grepl("$issues", clean, fixed = TRUE)))
})

test_that("the issue print previews a row's typed settings within the width while the issue table keeps its text", {
  # A failed row with a date, a quantity and a long note: the returned
  # settings text is the placeholder; the print renders the record.
  long <- tibble::tibble(!!!ledgr:::ledgr_evaluation_completion(),
    candidate_id = "a", status = "FAILED", error_class = "error", error_msg = "detail",
    total_return = NA_real_,
    params = list(list(start = as.Date("2020-01-01"), qty = 5, label = strrep("a long arbitrary note ", 4L))),
    feature_params = list(list(fast_n = 10L, slow_n = 25L)))
  review <- ledgr::ledgr_sweep_review(long, rank_by = total_return)
  expect_identical(review$issues$strategy_params, "<truncated; use ledgr_candidate()>")
  expect_identical(review$issues$feature_params, "fast_n=10, slow_n=25")
  withr::local_options(width = 80)
  shown <- capture.output(print(review))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_true("    settings: {start=2020-01-01, qty=5, ...}; features {fast_n=10, slow_n=25}" %in% shown)
  expect_match(paste(shown, collapse = " "),
    "Full settings: the params and feature_params columns of the reviewed table.", fixed = TRUE)
})

test_that("a sweep with sixteen parameters keeps candidate, status, lead metrics and three settings on its first 20 lines at 80 columns", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12, 13))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  knobs <- stats::setNames(as.list(rep(1L, 15L)), sprintf("knob%02d", 1:15))
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = c(list(qty = 1), knobs)),
    two = list(strategy = c(list(qty = 2), knobs))))
  withr::local_options(width = 80)
  first <- utils::head(capture.output(print(sweep)), 20L)
  expect_true(all(nchar(first, type = "width") <= 80L))
  header <- grep("candidate_id", first)[[1L]]
  expect_match(first[[header]], "qty +knob01 +knob02 +candidate_id +status +sharpe_ratio +total_return")
  expect_match(first[[header + 2L]], " one +DONE ")
  # Each parameter and metric shows as a column or is named by the overflow list.
  for (key in c("qty", names(knobs), "max_drawdown", "n_trades")) {
    expect_true(any(grepl(paste0("\\b", key, "\\b"), first)), label = key)
  }
  shown <- utils::head(capture.output(print(ledgr::ledgr_sweep_review(sweep, rank_by = -sharpe_ratio))), 20L)
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_match(shown[[grep("candidate_id", shown)[[1L]]]],
    "rank +qty +knob01 +knob02 +candidate_id +status +total_return +sharpe_ratio")
  # With more room the other metrics come before a fourth setting.
  withr::local_options(width = 100)
  shown <- capture.output(print(ledgr::ledgr_sweep_review(sweep, rank_by = -sharpe_ratio)))
  expect_match(shown[[grep("candidate_id", shown)[[1L]]]],
    "rank +qty +knob01 +knob02 +candidate_id +status +total_return +sharpe_ratio +max_drawdown +n_trades")
})

test_that("a crowded sweep shows settings, metrics, row order and the issue pointer in its first 20 lines", {
  # Eighteen completed candidates; only the last one warns.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12, 13))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (params$warn && ctx$ts_utc == "2020-01-02T00:00:00Z") warning("late candidate warning")
    c(AAA = params$qty)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  grid <- do.call(ledgr::ledgr_grid_named, stats::setNames(lapply(1:18, function(i) {
    list(strategy = list(qty = i, slot = 2L * i, noop = 3L * i, warn = i == 18L))
  }), sprintf("setting-%02d", 1:18)))
  sweep <- suppressWarnings(ledgr::ledgr_sweep(exp, grid))
  expect_identical(which(lengths(sweep$warnings) > 0L), 18L)
  withr::local_options(width = 80)
  first <- utils::head(capture.output(print(sweep)), 20L)
  expect_true(all(nchar(first, type = "width") <= 80L))
  expect_true("# i 18 candidates attempted: 18 done, 0 incomplete, 0 failed." %in% first)
  expect_true("# i Failures and warnings: ledgr_sweep_review(x, rank_by = ...)$issues." %in% first)
  expect_true(any(startsWith(first, "# i Rows are printed in their current table order")))
  # The candidate, status and lead metrics stay beside the first three
  # settings; the overflow list names the others.
  expect_true(any(grepl("^ +noop +qty +slot +candidate_id +status +sharpe_ratio +total_return", first)))
  everything <- capture.output(print(sweep))
  for (key in c("warn", "n_trades")) expect_true(any(grepl(paste0("\\b", key, "\\b"), everything)), label = key)
})

test_that("walk-forward training ranks only DONE candidates and score rows carry the full completion block", {
  # AAA closes and opens at 10 * k on day k. "stopper" buys two AAA and one
  # BBB on day 1 and sells AAA on day 2 (bought at 20, sold at 30: avg_trade
  # 20), then stops when the BBB it holds is delisted on day 4. "steady" buys
  # and sells one AAA (avg_trade 10) and completes. "broken" fails.
  snapshot <- availability_snapshot(list(AAA = 10 * (1:8), BBB = c(5, 5, 5, 5, NA, NA, NA, NA)),
    families = list(availability_terminal("BBB", day = 4L, label = "delisted")),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (params$qty == 0) stop("deliberate training failure")
    targets <- ctx$hold()
    targets[["AAA"]] <- if (ctx$ts_utc < "2020-01-02") params$qty else 0
    if (params$bbb && ctx$ts_utc < "2020-01-02") targets[["BBB"]] <- 1
    targets
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  grid <- ledgr::ledgr_grid_named(stopper = list(strategy = list(qty = 2, bbb = TRUE)),
    steady = list(strategy = list(qty = 1, bbb = FALSE)), broken = list(strategy = list(qty = 0, bbb = FALSE)))
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-05T16:00:00Z", "2020-01-06",
    "2020-01-08T16:00:00Z", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, grid, folds, ledgr::ledgr_rule_argmax("avg_trade"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_identical(ledgr::ledgr_candidate(wf, 1L)$params, list(bbb = FALSE, qty = 1))
  scores <- wf$scores
  train <- scores[scores$window == "train" & scores$metric_name == "avg_trade", ]
  train <- train[order(train$candidate_label), ]
  expect_identical(train$candidate_label, c("broken", "steady", "stopper"))
  expect_identical(train$status, c("FAILED", "DONE", "INCOMPLETE"))
  expect_identical(train$metric_value, c(NA_real_, 10, 20))
  cmp <- wf$candidate_comparison
  stopped <- cmp[cmp$candidate_label == "stopper", ]
  expect_identical(stopped$train_score_state, "incomplete")
  expect_identical(stopped$train_score, 20)
  expect_identical(train$stop_reason, c(NA_character_, NA_character_, "terminal_settlement_unsupported"))
  expect_identical(train$affected_instrument_ids[[3]], "BBB")
  expect_identical(train$valuation_state[2:3], c("current", "current"))
  expect_identical(train$frozen_instrument_sessions[2:3], c(0L, 0L))
  expect_identical(train$assumed_terminal_outcomes[2:3], c(0L, 0L))
  expect_identical(names(scores)[18:37], evaluation_fields)
  text <- paste(capture.output(print(wf)), collapse = "\n")
  expect_match(text, "3 train evaluations attempted: 1 done, 1 incomplete, 1 failed.", fixed = TRUE)
  expect_match(text, "1 test runs attempted: 1 done, 0 incomplete, 0 failed.", fixed = TRUE)
})

test_that("walk-forward score rows carry all five valuation flags by value, also when reopened", {
  # One AAA bought at 100 on day 2 is held; AAA has no print from day 4, so
  # under a one-session stale horizon it is frozen on day 5, the last training
  # session: one frozen session, 100 of 1000 equity (weight 0.1), value 100.
  snapshot <- availability_snapshot(list(AAA = c(100, 100, 100, NA, NA, NA, NA, NA), CLOCK = rep(10, 8)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    targets <- ctx$hold()
    if (ctx$ts_utc < "2020-01-02") targets[["AAA"]] <- 1
    targets
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  valuation_policy = ledgr::ledgr_valuation_stale(1))
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-05T16:00:00Z", "2020-01-06",
    "2020-01-08T16:00:00Z", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  for (scores in list(wf$scores, ledgr::ledgr_walk_forward_scores(snapshot, wf$session_id))) {
    rows <- as.data.frame(scores)[scores$metric_name == "final_equity", ]
    rows <- rows[order(rows$window), ]
    expect_identical(rows$window, c("test", "train"))
    expect_identical(rows$metric_value, c(1000, 1000))
    expect_identical(rows$valuation_state, c("current", "frozen"))
    expect_identical(rows$frozen_instrument_sessions, c(0L, 1L))
    expect_equal(rows$max_frozen_equity_weight, c(0, 0.1), tolerance = 0)
    expect_identical(rows$frozen_at_end_value, c(0, 100))
    expect_identical(rows$assumed_terminal_outcomes, c(0L, 0L))
  }
  con <- ledgr:::get_connection(snapshot)
  expect_identical(DBI::dbExecute(con, "UPDATE walk_forward_evaluations
    SET assumed_terminal_outcomes=1 WHERE \"window\"='test'"), 1)
  expect_error(ledgr::ledgr_walk_forward_scores(snapshot, wf$session_id),
               class = "ledgr_walk_forward_evidence_invalid")
})

# LDG-3453: constant settings could take the preview slots of varying ones.
test_that("preview preference follows rendered settings, preview row limits and stable ties", {
  s <- availability_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    if (params$qty == 4L) stop("preview fixture failure")
    ctx$flat()
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(
    one = list(strategy = list(qty = 1L)), two = list(strategy = list(qty = 2L)),
    three = list(strategy = list(qty = 3L)), broken = list(strategy = list(qty = 4L))))
  expect_identical(sweep$status, c("DONE", "DONE", "DONE", "FAILED"))

  # Vary just the presentation inputs. The evaluation, ranking and issue
  # evidence comes from the executed sweep.
  clipped <- function(letter) paste0(strrep("a", 30L), letter, strrep("z", 30L))
  records <- list(
    list(a_clip = clipped("x"), b_keep = "same", m_date = as.Date("2024-01-01"),
      y_list = list(1), z_word = "red"),
    list(a_clip = clipped("y"), b_keep = "same", m_date = as.Date("2024-01-01"),
      y_list = list(2), z_word = "red", n_gap = 0),
    list(a_clip = clipped("z"), b_keep = "same", m_date = as.Date("2024-01-03"),
      y_list = list(3, 4), z_word = "blue", n_gap = 0))
  sweep$params[1:3] <- records
  withr::local_options(width = 120L, pillar.print_max = 2L, pillar.print_min = 2L)
  for (reverse in c(FALSE, TRUE)) {
    if (reverse) sweep$params[1:3] <- lapply(records, rev)
    review <- ledgr::ledgr_sweep_review(sweep, rank_by = n_trades, n = 3L)
    expect_identical(review$top$candidate_id, c("one", "two", "three"))
    for (x in list(sweep, review)) {
      header <- function(...) {
        shown <- capture.output(print(x, ...))
        trimws(shown[[grep("^# A tibble:", shown)[[1L]] + 1L]])
      }
      first <- if (reverse) "z_word +y_list +m_date" else "m_date +y_list +z_word"
      one <- if (reverse) "z_word +y_list +m_date" else "a_clip +b_keep +m_date"
      two <- if (reverse) "n_gap +z_word +y_list" else "n_gap +a_clip +b_keep"
      expect_match(header(n = 3L), paste0("^(rank +)?", first, " +"))
      expect_match(header(n = 1L), paste0("^(rank +)?", one, " +"))
      expect_match(header(), paste0("^(rank +)?", two, " +"))
      # Removing the missing/present difference leaves all variation below
      # the preview (the two raw strings still differ before clipping).
      quiet <- sweep
      quiet$params[[2L]]$n_gap <- NULL
      quiet_view <- if (inherits(x, "ledgr_sweep_review")) {
        ledgr::ledgr_sweep_review(quiet, rank_by = n_trades, n = 3L)
      } else {
        quiet
      }
      shown <- capture.output(returned <- print(quiet_view))
      label <- trimws(shown[[grep("^# A tibble:", shown)[[1L]] + 1L]])
      expect_match(label, paste0("^(rank +)?", one, " +"))
      expect_true(any(grepl(if (inherits(x, "ledgr_sweep_review")) "preview fixture failure" else
        "Failures and warnings:", shown, fixed = TRUE)))
      expect_true(all(nchar(shown, type = "width") <= 120L))
      if (inherits(x, "ledgr_sweep_review")) {
        expect_identical(returned, quiet_view)
      } else {
        expect_identical(returned$params, quiet_view$params)
        expect_identical(returned$status, quiet_view$status)
      }
    }
  }
})
