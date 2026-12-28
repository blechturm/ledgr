# contracts.md#contract-public-name-shapes
# contracts.md#contract-public-indicator-and-rule-names
# Internal naming is reviewed; no private namespace census is used.

test_that("public helpers use package prefixes and durable families have open accessors", {
  exports <- getNamespaceExports("ledgr")
  helpers <- exports[!grepl("^(print|summary|plot|close|format|as_tibble|as.data.frame|\\[|dim|names|head|tail)\\.", exports)]
  expect_true(all(startsWith(helpers, "ledgr_")))
  expect_false(any(grepl("^ledgr_(extract|fetch|get)_", helpers)))
  expect_true(all(c("ledgr_run_open", "ledgr_snapshot_open", "ledgr_sweep_open",
    "ledgr_walk_forward_open", "ledgr_candidate", "ledgr_align_weights", "ledgr_passed_warmup") %in% helpers))
  expect_true(is.function(getExportedValue("ledgr", "ledgr_run_preparation")))
  expect_true("ledgr_walk_forward_list" %in% helpers)
  expect_false(any(c("ledgr_open_run", "ledgr_open_snapshot", "ledgr_get_results",
    "ledgr_extract_candidate", "ledgr_select_argmax", "ledgr_select_argmin",
    "ledgr_run_completion", "ledgr_valuation_summary", "ledgr_corporate_action_summary") %in% exports))
})

test_that("indicator constructors and registry access have distinct public roles", {
  indicator <- ledgr::ledgr_ind_sma(3L)
  expect_s3_class(indicator, "ledgr_indicator")
  expect_identical(ledgr::ledgr_indicator_get("sma_50")$id, "sma_50")
  expect_identical(indicator$requires_bars, 3L)
  expect_error(ledgr::ledgr_indicator_get("missing-indicator"), "not found", class = "ledgr_invalid_args")
})

test_that("argmax and argmin create selection rules with explicit metric and direction", {
  high <- ledgr::ledgr_rule_argmax("total_return")
  low <- ledgr::ledgr_rule_argmin("max_drawdown")
  expect_s3_class(high, "ledgr_selection_rule")
  expect_s3_class(low, "ledgr_selection_rule")
  expect_identical(high$metric, "total_return")
  expect_identical(low$metric, "max_drawdown")
  expect_identical(high$direction, "max")
  expect_identical(low$direction, "min")
  expect_error(ledgr::ledgr_rule_argmax(""), class = "ledgr_walk_forward_invalid_selection_rule")
})
