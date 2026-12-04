# Feature-map authoring objects: a feature map wraps indicator definitions
# without changing their feature identity.
# contracts.md#contract-json-feature-map-objects
#
# Independent reference: a run with the equivalent plain feature list.

test_that("a feature map and the equivalent plain list give one feature identity, and the aliases enter the config", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 10 + 0:5, BBB = 20 + 0:5)),
                                            db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  run_config <- function(features, run_id) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = features,
                                   opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = run_id)
    on.exit(close(bt), add = TRUE)
    unclass(bt$config)
  }
  listed <- run_config(list(ledgr::ledgr_ind_sma(2), ledgr::ledgr_ind_returns(3)), "listed")
  mapped <- run_config(ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(2), ret = ledgr::ledgr_ind_returns(3)), "mapped")

  expect_identical(vapply(mapped$features$defs, `[[`, character(1), "id"), c("sma_2", "return_3"))
  expect_identical(mapped$features, listed$features)
  expect_match(mapped$features$feature_set_hash, "^[0-9a-f]{64}$")
  expect_identical(ledgr::ledgr_run_info(snapshot, "mapped")$feature_set_hash,
                   ledgr::ledgr_run_info(snapshot, "listed")$feature_set_hash)
  # The map's aliases are config identity of their own.
  expect_false(identical(mapped$alias_map_hash, listed$alias_map_hash))
  expect_false(identical(ledgr::ledgr_run_info(snapshot, "mapped")$config_hash, ledgr::ledgr_run_info(snapshot, "listed")$config_hash))
})
