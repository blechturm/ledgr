# contracts.md#contract-promotion-commit
# Reference: selected row 2 is qty 2; two shares earn 4 on 10,10,12.

test_that("promotion records the original row and reordered selection view after a successful run", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list(qty = 1)),
    two = list(strategy = list(qty = 2))), seed = 9L)
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "audit")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "audit")
  candidate <- ledgr::ledgr_candidate(reopened[2:1, ], 1L)
  run <- ledgr::ledgr_promote(exp, candidate, run_id = "selected", note = "chosen from reversed rows")
  on.exit(close(run), add = TRUE)
  audit <- ledgr::ledgr_promotion_context(run)
  expect_identical(audit$promotion_context_version, "ledgr_promotion_v3")
  expect_identical(audit$source, "ledgr_promote")
  expect_identical(audit$note, "chosen from reversed rows")
  expect_identical(audit$selected_candidate$candidate_id, "two")
  expect_equal(audit$selected_candidate$candidate_row, 2, tolerance = 0)
  expect_identical(audit$selected_candidate$params_json, '{"qty":2.0}')
  expect_identical(vapply(audit$candidate_summary, `[[`, "", "candidate_id"), c("two", "one"))
  expect_identical(audit$source_sweep$sweep_id, "audit")
  expect_identical(ledgr::ledgr_run_promotion_context(exp, "selected"), audit)
  expect_identical(run$config$engine$seed, candidate$execution_seed)
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1004)
  direct <- ledgr::ledgr_run(exp, params = list(qty = 1), run_id = "direct")
  on.exit(close(direct), add = TRUE)
  expect_null(ledgr::ledgr_promotion_context(direct))
  expect_null(ledgr::ledgr_run_promotion_context(exp, "direct"))
})

test_that("a changed opening warns, records identity differences and still commits", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) c(AAA = 1)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(1000),
    cost_model = ledgr::ledgr_cost_zero())
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, data.frame(row.names = 1)), 1L)
  changed <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(2000),
    cost_model = ledgr::ledgr_cost_zero())
  run <- NULL
  expect_warning(run <- ledgr::ledgr_promote(changed, candidate, run_id = "changed-opening"),
    class = "ledgr_promote_identity_mismatch")
  on.exit(close(run), add = TRUE)
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 2002)
  audit <- ledgr::ledgr_promotion_context(run)
  expect_identical(audit$identity_check$mismatched, "opening_hash")
  failing <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("run failed after selection"),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  expect_error(suppressWarnings(ledgr::ledgr_promote(failing, candidate, run_id = "failed-promotion")),
    "run failed after selection")
  expect_identical(DBI::dbGetQuery(ledgr:::get_connection(snapshot),
    "SELECT run_id FROM run_promotion_context")$run_id, "changed-opening")
})

test_that("a promotion-context database failure warns and leaves the committed run DONE", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, data.frame(row.names = 1)), 1L)
  execute <- DBI::dbExecute
  reached <- FALSE
  local_mocked_bindings(dbExecute = function(conn, statement, ...) {
    if (grepl("run_promotion_context", statement, fixed = TRUE)) {
      reached <<- TRUE
      stop("audit write failed")
    }
    execute(conn, statement, ...)
  }, .package = "DBI")
  run <- NULL
  expect_warning(run <- ledgr::ledgr_promote(exp, candidate, run_id = "audit-failure"),
    class = "ledgr_promotion_context_write_failed")
  on.exit(close(run), add = TRUE)
  expect_true(reached)
  expect_identical(ledgr::ledgr_run_info(snapshot, "audit-failure")$status, "DONE")
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1002)
  expect_null(ledgr::ledgr_promotion_context(run))
})
