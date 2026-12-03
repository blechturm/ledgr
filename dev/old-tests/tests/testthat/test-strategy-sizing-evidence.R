# Sizing evidence the public target helpers attach to their targets
# (contracts.md#contract-strategy-outputs): one typed row per effective sized
# instrument, with requested, post-guard and rounded quantities, price,
# held quantity and reason.
# Reference: hand-sized quantities and literal reason codes.
# Not tested here: validation of supplied evidence and its persistence,
# summaries and notices (test-fold-strategy-outputs.R).

# Equity 1000 and cash 400; AAA (10 at 10), BBB (5 at 20), OLD (4 at 5, no
# longer a member) and MISS (2 held, no mark).
sizing_evidence_context <- function() {
  list(
    universe = c("AAA", "BBB", "OLD", "MISS"),
    equity = 1000,
    cash = 400,
    close = c(AAA = 10, BBB = 20, OLD = 5, MISS = NA_real_),
    position = c(AAA = 10, BBB = 5, OLD = 4, MISS = 2),
    held = c(AAA = TRUE, BBB = TRUE, OLD = TRUE, MISS = TRUE),
    member = c(AAA = TRUE, BBB = TRUE, OLD = FALSE, MISS = TRUE),
    buyable = c(AAA = TRUE, BBB = TRUE, OLD = FALSE, MISS = TRUE),
    holding_value = c(AAA = 100, BBB = 100, OLD = 20, MISS = 30),
    .notes = new.env(parent = emptyenv())
  )
}

testthat::test_that("the target helpers attach exact typed sizing evidence for rounded, rounded-to-zero, liquidated, unavailable and guard-bound instruments", {
  ledgr_test_claim("LCL-0529", block = "LTB-0539", rule = "contract-strategy-outputs", kind = "reference")
  ctx <- sizing_evidence_context()
  target <- ledgr_target_rebalance(
    ctx,
    weights = c(AAA = 0.4, BBB = 0.001, MISS = 0.2),
    keep = "OLD",
    index_leavers = "sell",
    capital_base = "remaining_equity"
  )
  evidence <- attr(target, "sizing_evidence", exact = TRUE)

  testthat::expect_s3_class(evidence, "ledgr_sizing_evidence")
  testthat::expect_identical(
    names(evidence),
    c(
      "instrument_id", "requested_quantity", "pre_floor_quantity",
      "rounded_quantity", "price", "position_before", "reason_code"
    )
  )
  testthat::expect_identical(evidence$instrument_id, c("AAA", "BBB", "MISS"))
  testthat::expect_equal(evidence$requested_quantity, c(39.2, 0.049, NA_real_))
  testthat::expect_equal(evidence$pre_floor_quantity, c(39.2, 0.049, NA_real_))
  testthat::expect_identical(evidence$rounded_quantity, c(39, 0, 2))
  testthat::expect_identical(evidence$price, c(10, 20, NA_real_))
  testthat::expect_identical(evidence$position_before, c(10, 5, 2))
  testthat::expect_identical(
    evidence$reason_code,
    c("sizing_rounded", "sizing_rounded_to_zero_liquidation", "sizing_unavailable")
  )

  zero <- ledgr_target_rebalance(
    ctx,
    weights = c(MISS = 0),
    keep = "OLD",
    index_leavers = "sell"
  )
  zero_evidence <- attr(zero, "sizing_evidence", exact = TRUE)
  miss <- match("MISS", zero_evidence$instrument_id)
  testthat::expect_identical(zero_evidence$reason_code[[miss]], "sizing_liquidation")
  testthat::expect_true(is.na(zero_evidence$price[[miss]]))
  testthat::expect_identical(zero_evidence$rounded_quantity[[miss]], 0)

  empty <- sizing_evidence_context()
  empty$position["BBB"] <- 0
  empty$holding_value["BBB"] <- 0
  addition <- ledgr_target_adjust(
    empty,
    add_value = c(BBB = 1),
    capital_base = "total_equity"
  )
  addition_evidence <- attr(addition, "sizing_evidence", exact = TRUE)
  testthat::expect_identical(
    addition_evidence$reason_code,
    "sizing_rounded_to_zero_addition"
  )

  guarded <- sizing_evidence_context()
  guarded$equity <- 100
  guarded$position <- c(AAA = 0, BBB = 0, OLD = 0, MISS = 8)
  guarded$held <- guarded$position != 0
  guarded$holding_value <- c(AAA = 0, BBB = 0, OLD = 0, MISS = 80)
  guarded_target <- ledgr_target_rebalance(
    guarded,
    weights = c(AAA = 0.8, MISS = 0.2),
    capital_base = "total_equity"
  )
  guarded_evidence <- attr(guarded_target, "sizing_evidence", exact = TRUE)
  aaa <- match("AAA", guarded_evidence$instrument_id)
  testthat::expect_identical(guarded_evidence$requested_quantity[[aaa]], 8)
  testthat::expect_identical(guarded_evidence$pre_floor_quantity[[aaa]], 2)
  testthat::expect_identical(guarded_evidence$rounded_quantity[[aaa]], 2)

  flat_exit <- sizing_evidence_context()
  flat_exit$position[c("AAA", "OLD", "MISS")] <- 0
  flat_exit$held <- flat_exit$position != 0
  flat_exit$holding_value[c("AAA", "OLD", "MISS")] <- 0
  exited <- ledgr_target_adjust(
    flat_exit,
    exit = stats::setNames(rep(TRUE, 4L), flat_exit$universe)
  )
  exit_evidence <- attr(exited, "sizing_evidence", exact = TRUE)
  testthat::expect_identical(exit_evidence$instrument_id, "BBB")
  testthat::expect_identical(exit_evidence$reason_code, "sizing_liquidation")

  malformed <- evidence
  malformed$reason_code[[1L]] <- "not_a_sizing_reason"
  testthat::expect_error(
    ledgr:::ledgr_validate_sizing_evidence(
      malformed,
      targets = target,
      context_ids = ctx$universe,
      position = ctx$position,
      mark = ctx$close
    ),
    class = "ledgr_invalid_strategy_result"
  )
})
