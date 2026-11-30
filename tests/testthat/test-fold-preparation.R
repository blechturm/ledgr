# Fold preparation: feature resolution and explicit maps
# (contracts.md#contract-context-feature-resolution), with the indicator
# preparation contract (contracts.md#contract-context-indicator-computation).
# Reference: the pin's public fast/slow reads and the economics of that run,
# exactly as canonical text; fixtures/preparation/PROVENANCE.md.
# Invariant: shared accounting and no-lookahead checkers on that reference.
# Negative: a resolver never shares its alias binding with another context.
# Not tested here: the history-reader matrix, worker transport, catalogue
# certification or identity census; their old detectors remain in the mapping.

# The recorded TTR scenario and its future-input replay form one review
# workload; optional TTR must not become a required ordinary-fast claim.
# ledgr-test-profile: review
testthat::test_that("prepared aliases and concrete feature IDs expose the pin's values including warmup", {
  ledgr_test_claim("LCL-0650", block = "LTB-0650", rule = "contract-context-feature-resolution",
    kind = "reference", faults = c("feat_value_perturbed", "feat_alias_swapped", "reused_lookup", "batch_fault",
      "fault_before_append", "fill_price_ulp", "cost_columns_short",
      "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  testthat::skip_if_not_installed("TTR")
  run <- ledgr_test_reference("context_surface")
  d <- run$diagnostics
  d <- d[!is.na(d$reason_code) & d$reason_code == "strategy_intent" & grepl("#", d$reasons, fixed = TRUE), ]
  v <- strsplit(sub("#.*", "", d$reasons), ";", fixed = TRUE)
  got <- data.frame(ts_utc = d$ts_utc, fast = vapply(v, `[[`, "", 16L), slow = vapply(v, `[[`, "", 17L))
  frozen <- ledgr_test_frozen("preparation", "feature-columns.csv")
  testthat::expect_identical(ledgr_test_canonical(got, names(frozen)), frozen)
  for (table in c("fills", "equity")) {
    frozen <- ledgr_test_frozen("preparation", paste0("surface-", table, ".csv"))
    rows <- if (table == "fills") run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ] else run$equity
    testthat::expect_identical(ledgr_test_canonical(rows, names(frozen)), frozen, label = table)
  }
})

testthat::test_that("binding a second context's aliases cannot change an earlier resolver", {
  ledgr_test_claim("LCL-0653", block = "LTB-0653", rule = "contract-context-feature-resolution", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
  features <- data.frame(ts_utc = rep(ts, 2L), instrument_id = "AAA",
    feature_name = c("sma_2", "return_2"), feature_value = c(10.25, 0.05))
  ctx <- ledgr:::ledgr_pulse_context("alias-owner", ts, "AAA", bars, features, cash = 1000, equity = 1000)
  first <- ledgr_test_context_build(ctx, features = features, active_alias_map = c(trend = "sma_2"))
  invisible(first$trend)
  other <- ledgr:::ledgr_pulse_context("other-alias-owner", ts, "AAA", bars, features, cash = 1000, equity = 1000)
  second <- ledgr_test_context_build(other, features = features, active_alias_map = c(trend = "return_2"))
  edited <- second$trend
  edited[] <- 99
  testthat::expect_identical(second$trend, c(AAA = 0.05))
  testthat::expect_identical(first$trend, c(AAA = 10.25))
  testthat::expect_identical(first$return_2, c(AAA = 0.05))
})

# Shares the optional-TTR reference workload above.
# ledgr-test-profile: review
testthat::test_that("the prepared-feature reference conserves cash and reconciles fees and lot positions", {
  ledgr_test_claim("LCL-0651", block = "LTB-0651", rule = "contract-context-indicator-computation", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  testthat::expect_identical(ledgr_test_invariant_violations(ledgr_test_reference("context_surface"), 5000), character())
})

# A second durable execution perturbs later input; account for this work in review.
# ledgr-test-profile: review
testthat::test_that("halving later bars leaves the prepared-feature reference's earlier decisions and economics intact", {
  ledgr_test_claim("LCL-0652", block = "LTB-0652", rule = "contract-context-feature-resolution", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  testthat::expect_identical(ledgr_test_lookahead_violations("context_surface",
    as.POSIXct("2021-01-10", tz = "UTC")), character())
})
