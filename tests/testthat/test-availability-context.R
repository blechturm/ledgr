# Strategy state grammar (contracts.md#contract-availability-context-and-state):
# the maintained trailing-stop and Turtle strategy ports keep their recorded
# outcomes under declared asset state and structured result patches.
#
# Reference: the frozen fill counts and the Turtle fill-sequence digest of the
# recorded port outcomes (dev/bench/v0_2_3_ws5/semantic_ports.R).
#
# Not tested here: context planes and state validation on the fold
# (test-fold-context.R) and structured strategy results
# (test-fold-strategy-outputs.R).

ports_path <- testthat::test_path(
  "..", "..", "dev", "bench", "v0_2_3_ws5", "semantic_ports.R"
)

# Two full strategy ports on the original fixture shape.
# ledgr-test-profile: review
testthat::test_that("the trailing-stop and Turtle ports keep their recorded fills under the declared state grammar", {
  ledgr_test_claim("LCL-0533", block = "LTB-0543", rule = "contract-availability-context-and-state",
                   kind = "reference",
                   faults = c("batch_fault", "context_lost_at_growth", "cost_columns_short", "decision_on_run_axis", "decision_order_run_axis", "drop_hold", "fault_before_append", "fill_price_ulp", "marks_from_close", "outside_context_actionable", "raw_notice_with_evidence", "reused_lookup", "state_not_aligned", "targets_wrong_refusal", "worker_capacity_lowered"))
  testthat::expect_true(file.exists(ports_path))
  env <- new.env(parent = globalenv())
  sys.source(ports_path, envir = env)
  result <- env$ws5_run_semantic_ports()

  testthat::expect_identical(nrow(result$trailing), 58L)
  testthat::expect_identical(nrow(result$turtle), 741L)
  testthat::expect_identical(
    result$turtle_fill_digest,
    "063721a2f68cd5977b703f5b5b44373d08786aa6cdbb0f52597f85241800bb6e"
  )
  testthat::expect_true(all(c("BUY", "SELL") %in% result$trailing$side))
  testthat::expect_true(all(c("BUY", "SELL") %in% result$turtle$side))
  source <- paste(readLines(ports_path, warn = FALSE), collapse = "\n")
  testthat::expect_no_match(source, "ctx$state_prev", fixed = TRUE)
  testthat::expect_no_match(source, "ctx$vec", fixed = TRUE)
  testthat::expect_no_match(source, "ledgr_select_top_n", fixed = TRUE)
  testthat::expect_match(source, "ledgr_strategy_result(target, peak = peak)", fixed = TRUE)
  testthat::expect_match(source, "ledgr_strategy_result(target, stop = stop)", fixed = TRUE)
  testthat::expect_match(source, "asset_state = list(peak = NA_real_)", fixed = TRUE)
  testthat::expect_match(source, "asset_state = list(stop = NA_real_)", fixed = TRUE)
})
