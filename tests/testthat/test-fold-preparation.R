# Fold preparation: feature resolution and explicit maps
# (contracts.md#contract-context-feature-resolution), with indicator
# declarations (contracts.md#contract-context-indicator-computation).
# Reference and invariant: surface_seeded belongs to test-fold-pulse-seeds.R;
# its exact intent comparison already includes the feature-value projection.
# Negative: resolver ownership and the pin's recorded map/declaration refusals.
# Not tested here: history-reader matrices, worker transport, catalogue
# certification or identity censuses; their old detectors remain in the mapping.

testthat::test_that("binding a second context's aliases cannot change an earlier resolver", {
  ledgr_test_claim("LCL-0653", block = "LTB-0653", rule = "contract-context-feature-resolution", kind = "negative")
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
  features <- data.frame(ts_utc = rep(ts, 2L), instrument_id = "AAA",
    feature_name = c("sma_2", "return_2"), feature_value = c(10.25, 0.05))
  ctx <- ledgr:::ledgr_pulse_context("alias-owner", ts, "AAA", bars, features, cash = 1000, equity = 1000)
  first <- ledgr_test_context_build(ctx, features = features, active_alias_map = c(trend = "sma_2"))
  other <- ledgr:::ledgr_pulse_context("other-alias-owner", ts, "AAA", bars, features, cash = 1000, equity = 1000)
  second <- ledgr_test_context_build(other, features = features, active_alias_map = c(trend = "return_2"))
  edited <- second$trend
  edited[] <- 99
  testthat::expect_identical(second$trend, c(AAA = 0.05))
  testthat::expect_identical(first$trend, c(AAA = 10.25))
  testthat::expect_identical(first$return_2, c(AAA = 0.05))
})

testthat::test_that("feature maps refuse reserved names and aliases that name another feature", {
  ledgr_test_claim("LCL-0654", block = "LTB-0654", rule = "contract-context-feature-resolution", kind = "negative")
  ledgr_test_expect_refusal("preparation", "reserved_alias",
    ledgr::ledgr_feature_map(close = ledgr::ledgr_ind_sma(2)))
  ledgr_test_expect_refusal("preparation", "alias_collision", ledgr::ledgr_feature_map(
    sma_10 = ledgr::ledgr_ind_sma(5), sma_5 = ledgr::ledgr_ind_sma(10)))
})

testthat::test_that("invalid and contradictory indicator declarations retain the pin's refusal classes and messages", {
  ledgr_test_claim("LCL-0655", block = "LTB-0655", rule = "contract-context-indicator-computation", kind = "negative")
  ledgr_test_expect_refusal("preparation", "history_contradiction",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L,
      gap_contract = "strict_window", history_class = "history_dependent"))
  ledgr_test_expect_refusal("preparation", "invalid_history",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L, history_class = "recursive"))
  ledgr_test_expect_refusal("preparation", "invalid_fields",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L, required_fields = "adj_close"))
  ledgr_test_expect_refusal("preparation", "invalid_tolerance",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L, tolerance = -1))
  ledgr_test_expect_refusal("preparation", "tolerance_without_series",
    ledgr::ledgr_indicator("bad", function(window) mean(window$close), 2L, history_class = "bounded", tolerance = 1e-8))
})
