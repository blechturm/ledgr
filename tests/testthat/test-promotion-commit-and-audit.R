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
  expect_identical(audit$promotion_context_version, "ledgr_promotion_v4")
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
  # LDG-3377. Repeating the selection must preserve even the first timestamp.
  again <- ledgr::ledgr_promote(exp, candidate, run_id = "selected", note = "chosen from reversed rows")
  on.exit(close(again), add = TRUE)
  expect_identical(ledgr::ledgr_promotion_context(again), audit)
  expect_error(ledgr::ledgr_promote(exp, candidate, run_id = "selected", note = "second story"),
    class = "ledgr_selection_conflict")
  expect_error(ledgr::ledgr_promote(exp, candidate, run_id = "direct"), class = "ledgr_selection_conflict")
  expect_identical(ledgr::ledgr_promotion_context(run), audit)
  expect_null(ledgr::ledgr_promotion_context(direct))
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

test_that("each changed candidate identity warns, is recorded as the only mismatch and still commits", {
  snapshot <- availability_snapshot(list(AAA = c(10, 10, 12, 12), BBB = c(5, 5, 5, 5)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  buy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- 1
    targets
  }
  base <- list(snapshot = snapshot, strategy = buy, opening = ledgr::ledgr_opening(1000),
    cost_model = ledgr::ledgr_cost_zero())
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(do.call(ledgr::ledgr_experiment, base),
    data.frame(row.names = 1)), 1L)
  changes <- list(
    strategy_hash = list(strategy = function(ctx, params) {
      targets <- ctx$flat()
      targets[["AAA"]] <- 1
      targets[["BBB"]] <- 0
      targets
    }),
    feature_set_hash = list(features = list(ledgr::ledgr_ind_sma(2))),
    universe_hash = list(universe = "AAA"),
    valuation_policy_hash = list(valuation_policy = ledgr::ledgr_valuation_stale(2)),
    corporate_action_policy_hash = list(corporate_action_policy = ledgr::ledgr_corporate_actions_strict()),
    opening_hash = list(opening = ledgr::ledgr_opening(2000)))
  for (field in names(changes)) {
    changed <- do.call(ledgr::ledgr_experiment, utils::modifyList(base, changes[[field]]))
    run <- NULL
    expect_warning(run <- ledgr::ledgr_promote(changed, candidate, run_id = field), field, fixed = TRUE,
      class = "ledgr_promote_identity_mismatch")
    check <- ledgr::ledgr_promotion_context(run)$identity_check
    expect_identical(check$mismatched, field)
    expect_identical(check$not_recorded, character())
    expect_false(identical(check$candidate[[field]], check$promoting[[field]]))
    # One share bought at 10 marks at 12, from the opening's cash.
    expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), if (field == "opening_hash") 2002 else 1002)
    close(run)
  }
  expect_identical(ledgr::ledgr_run_list(snapshot)$status, rep("DONE", 6L))
  # A walk-forward candidate records only strategy and feature-set identity.
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-02T16:00:00Z", "2020-01-03",
    "2020-01-04T16:00:00Z", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(do.call(ledgr::ledgr_experiment, base), data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  expect_no_warning(run <- ledgr::ledgr_promote(do.call(ledgr::ledgr_experiment, base), ledgr::ledgr_candidate(wf, 1L),
    run_id = "walk-forward"))
  on.exit(close(run), add = TRUE)
  check <- ledgr::ledgr_promotion_context(run)$identity_check
  expect_identical(sort(names(check$candidate)), c("feature_set_hash", "strategy_hash"))
  expect_identical(check$mismatched, character())
  expect_setequal(check$not_recorded, c("universe_hash", "valuation_policy_hash", "corporate_action_policy_hash",
    "opening_hash"))
})

# Mined H43 (archived LTB-1858). No contracts.md clause states this refusal;
# the wording item is recorded for LDG-3311 in LDG-3304's evidence.
test_that("promotion refuses a candidate from another snapshot unless the caller opts out, and one without a snapshot hash", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  other <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 13))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(other), add = TRUE)
  strategy <- function(ctx, params) c(AAA = 1)
  make <- function(snap) {
    ledgr::ledgr_experiment(snap, strategy, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  }
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(make(snapshot), data.frame(row.names = 1)), 1L)
  e <- expect_error(ledgr::ledgr_promote(make(other), candidate, run_id = "elsewhere"),
    class = "ledgr_candidate_snapshot_mismatch")
  expect_match(conditionMessage(e), "require_same_snapshot = FALSE", fixed = TRUE)
  expect_identical(nrow(ledgr::ledgr_run_list(other)), 0L)
  run <- ledgr::ledgr_promote(make(other), candidate, run_id = "elsewhere", require_same_snapshot = FALSE)
  on.exit(close(run), add = TRUE)
  # One share bought at 10 marks at the other snapshot's 13.
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1003)
  for (hash in list(NULL, NA_character_)) {
    unhashed <- candidate
    unhashed$provenance["snapshot_hash"] <- list(hash)
    expect_error(ledgr::ledgr_promote(make(snapshot), unhashed, run_id = "unhashed"),
      class = "ledgr_candidate_missing_snapshot_hash")
  }
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})
