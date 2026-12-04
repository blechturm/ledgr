# contracts.md#contract-promotion-selection-status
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
    failed = list(strategy = list(asset = "fail"))))
  expect_identical(sweep$status, c("DONE", "DONE", "INCOMPLETE", "FAILED"))
  expect_identical(sweep$valuation_state, c("current", "frozen", "current", NA_character_))
  expect_identical(sweep$frozen_instrument_sessions, c(0L, 1L, 0L, NA_integer_))
  expect_identical(sweep$assumed_terminal_outcomes, c(0L, 1L, 0L, NA_integer_))
  expect_identical(sweep$stop_reason, c(NA_character_, NA_character_, "terminal_settlement_unsupported", NA_character_))
  expect_identical(unname(sweep$affected_instrument_ids), list(character(), character(), "BBB", NA_character_))
  expect_identical(sweep$final_equity[1:2], c(1000, 900))
  expect_equal(sweep$max_frozen_equity_weight[[2]], 0.1, tolerance = 0)
  expect_identical(sweep$frozen_at_end_value[[2]], 0)
  columns <- match(c("completion_json", "stop_reason", "affected_instrument_ids", "valuation_state"), names(sweep))
  expect_identical(diff(columns), rep(1L, 3))
  review <- ledgr::ledgr_sweep_review(sweep, rank_by = -final_equity)
  expect_identical(review$counts[c("attempted", "done", "incomplete", "failed", "frozen_done", "assumed_done")],
    list(attempted = 4L, done = 2L, incomplete = 1L, failed = 1L, frozen_done = 1L, assumed_done = 1L))
  expect_identical(review$ranked$candidate_id, c("clean", "frozen"))
  expect_identical(review$issues$candidate_id, c("incomplete", "failed"))
  expect_identical(review$issues$stop_reason, c("terminal_settlement_unsupported", NA_character_))
  filtered <- ledgr::ledgr_sweep_filter(sweep,
    ledgr::ledgr_business_objective(ledgr::ledgr_objective_max_drawdown(1)))
  expect_setequal(unique(filtered$tear_down$candidate_id), c("clean", "frozen"))
  expect_error(ledgr::ledgr_candidate(sweep, "incomplete", allow_failed = TRUE), class = "ledgr_incomplete_sweep_candidate")
  expect_error(ledgr::ledgr_candidate(sweep, "failed"), class = "ledgr_failed_sweep_candidate")
  failed <- ledgr::ledgr_candidate(sweep, "failed", allow_failed = TRUE)
  expect_error(ledgr::ledgr_promote(exp, failed, run_id = "failed"), class = "ledgr_promote_failed_candidate")
  run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, "frozen"), run_id = "eligible-frozen")
  on.exit(close(run), add = TRUE)
  expect_identical(ledgr::ledgr_run_info(snapshot, "eligible-frozen")$status, "DONE")
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 900)
  for (surface in list(sweep, review)) {
    text <- paste(capture.output(print(surface)), collapse = "\n")
    expect_match(text, "4 candidates attempted: 2 done, 1 incomplete, 1 failed.", fixed = TRUE)
  }
})
