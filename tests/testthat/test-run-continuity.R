# Walk-forward fold selection record (contracts.md#contract-execution-walk-forward-folds):
# a fold without a selectable candidate, its scores and the session identity
# of the no-selection policy, and the stored selection source.
#
# Reference: literal fold, score and identity rows written in the block.
# Negative: the store's own constraints refuse an unknown selection source,
# status or duplicate fold (asserted by error only; duckdb owns the message).
#
# Not tested here: walk-forward execution of the policies, carry windows and
# restart (test-fold-finalisation.R), sweep and walk-forward orchestration
# (test-fold-sweeps-and-walk-forward.R).

testthat::test_that("a previous or none fold reports no train selection score, and the no-selection policy moves session identity only when it is not fail", {
  ledgr_test_claim("LCL-0200", block = "LTB-0200", rule = "contract-execution-walk-forward-folds", kind = "reference")
  # A previous fold's candidate has an INCOMPLETE train row with a finite
  # value; a none fold has no selected row.
  utc <- function(x) as.POSIXct(x, tz = "UTC")
  folds <- tibble::tibble(
    fold_seq = 1:3, fold_id = c("f1", "f2", "f3"),
    train_start_utc = utc(c("2020-01-01", "2020-02-01", "2020-03-01")),
    train_end_utc = utc(c("2020-01-31", "2020-02-29", "2020-03-31")),
    test_start_utc = utc(c("2020-02-01", "2020-03-01", "2020-04-01")),
    test_end_utc = utc(c("2020-02-29", "2020-03-31", "2020-04-30")),
    selected_candidate_key = c(NA, "k2", "k3"), test_run_id = c(NA, "r2", "r3"), status = "DONE",
    selection_source = c("none", "train", "previous"))
  scores <- tibble::tibble(
    fold_seq = c(2L, 2L, 3L, 3L), window = c("train", "test", "train", "test"),
    candidate_key = c("k2", "t2", "k3", "t3"), candidate_label = "cand", metric_name = "sharpe_ratio",
    metric_value = c(1.5, 0.5, 2.5, 0.25), status = c("DONE", "DONE", "INCOMPLETE", "DONE"))
  degradation <- ledgr:::ledgr_walk_forward_degradation_table(folds, scores, "sharpe_ratio")
  testthat::expect_identical(degradation$selection_source, c("none", "train", "previous"))
  testthat::expect_identical(degradation$train_metric_value[2:3], c(1.5, NA_real_))
  testthat::expect_identical(degradation$test_metric_value[2:3], c(0.5, 0.25))
  train_wide <- tibble::tibble(candidate_key = c("k3", "other"), candidate_id = "cand",
                               sharpe_ratio = c(2.5, 1), status = c("INCOMPLETE", "DONE"))
  previous_row <- ledgr:::ledgr_walk_forward_previous_selection(train_wide, "k3", "sharpe_ratio")
  testthat::expect_identical(previous_row$candidate_key, "k3")
  testthat::expect_identical(previous_row$sharpe_ratio, NA_real_, info = "a previous fold has no selection score")
  selected <- ledgr:::ledgr_walk_forward_selected_from_rows(folds, scores, "sharpe_ratio")
  testthat::expect_identical(selected$fold_seq, 2:3, info = "a none fold has no selected row")
  testthat::expect_identical(selected$selection_source, c("train", "previous"))
  testthat::expect_identical(selected$sharpe_ratio, c(1.5, NA_real_))

  # "fail" leaves the session payload without the policy; "previous" moves the ID.
  id_args <- list(snapshot_hash = "s", experiment_hash = "e", param_grid_hash = "g", fold_list_hash = "f",
                  selection_rule_hash = "r", metric_context_hash = "m", cost_model_hash = "c",
                  risk_chain_hash = "k", master_seed = 1L, ledgr_version = "0")
  fail_payload <- do.call(ledgr:::ledgr_walk_forward_session_payload, c(id_args, list(no_selection = "fail")))
  testthat::expect_false("no_selection" %in% names(fail_payload))
  testthat::expect_false(identical(
    do.call(ledgr:::ledgr_walk_forward_session_id, c(id_args, list(no_selection = "fail"))),
    do.call(ledgr:::ledgr_walk_forward_session_id, c(id_args, list(no_selection = "previous")))))

  # The current schema stores selection_source directly and constrains it.
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)
  testthat::expect_true("selection_source" %in% ledgr_test_store_columns(con, "walk_forward_folds"))
  DBI::dbExecute(con, "
    INSERT INTO walk_forward_folds (
      session_id, fold_id, fold_seq, scheme, train_start_utc, train_end_utc, test_start_utc, test_end_utc,
      train_scoring_start_utc, test_scoring_start_utc, opening_state_policy, selection_source, status
    ) VALUES ('s', 'f1', 1, 'rolling', '2020-01-01', '2020-01-31', '2020-02-01', '2020-02-29', '2020-01-01',
      '2020-02-01', 'carry_test_state', 'train', 'DONE')")
  testthat::expect_error(DBI::dbExecute(con, "UPDATE walk_forward_folds SET selection_source = 'guess'"))
  testthat::expect_error(DBI::dbExecute(con, "UPDATE walk_forward_folds SET status = 'MAYBE'"))
  testthat::expect_error(DBI::dbExecute(con, "INSERT INTO walk_forward_folds SELECT * FROM walk_forward_folds"))
})
