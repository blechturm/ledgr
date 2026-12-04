# contracts.md#contract-persistence-run-lifecycle
# Independent reference: metadata operations leave recorded identity/economics intact.

test_that("labels, archives and tags preserve identity and artifacts and archived runs still open", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "metadata")
  on.exit(close(bt), add = TRUE)
  before <- ledgr::ledgr_run_info(snapshot, "metadata")
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_identical(before$tags, NA_character_)
  ledgr::ledgr_run_label(snapshot, "metadata", "baseline")
  expect_identical(ledgr::ledgr_run_info(snapshot, "metadata")$label, "baseline")
  ledgr::ledgr_run_label(snapshot, "metadata", NULL)
  expect_identical(ledgr::ledgr_run_info(snapshot, "metadata")$label, NA_character_)
  ledgr::ledgr_run_tag(snapshot, "metadata", c(" first ", "second", "first"))
  expect_identical(ledgr::ledgr_run_tags(snapshot, "metadata")$tag, c("first", "second"))
  expect_identical(ledgr::ledgr_run_info(snapshot, "metadata")$tags, "first, second")
  ledgr::ledgr_run_untag(snapshot, "metadata", "second")
  expect_identical(ledgr::ledgr_run_tags(snapshot)$tag, "first")
  ledgr::ledgr_run_untag(snapshot, "metadata")
  empty <- ledgr::ledgr_run_tags(snapshot, "metadata")
  expect_identical(empty$tag, character())
  expect_identical(empty$run_id, character())
  ledgr::ledgr_run_archive(snapshot, "metadata", reason = "retain")
  ledgr::ledgr_run_archive(snapshot, "metadata", reason = "retain")
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
  expect_identical(ledgr::ledgr_run_list(snapshot, include_archived = TRUE)$run_id, "metadata")
  reopened <- ledgr::ledgr_run_open(snapshot, "metadata")
  on.exit(close(reopened), add = TRUE)
  expect_identical(ledgr::ledgr_results(reopened, "equity"), equity)
  after <- ledgr::ledgr_run_info(snapshot, "metadata")
  for (field in c("run_id", "snapshot_id", "config_hash", "strategy_source_hash", "strategy_params_hash", "risk_chain_hash")) {
    expect_identical(after[[field]], before[[field]], info = field)
  }
  expect_error(ledgr::ledgr_run_tag(snapshot, "metadata", "bad,tag"), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_run_tag(snapshot, "metadata", ""), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_run_untag(snapshot, "metadata", character()), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_run_tags(snapshot, "absent"), class = "ledgr_run_not_found")
  expect_error(ledgr::ledgr_run_label(snapshot, "absent", "label"), class = "ledgr_run_not_found")
  expect_error(ledgr::ledgr_run_open(snapshot, "absent"), class = "ledgr_run_not_found")
})

test_that("failed runs report their original error and cannot open as completed handles", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("original failure"),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_run(exp, run_id = "failed"), "original failure")
  expect_identical(ledgr::ledgr_run_info(snapshot, "failed")$status, "FAILED")
  expect_error(ledgr::ledgr_run_open(snapshot, "failed"), class = "ledgr_run_not_complete")
})
