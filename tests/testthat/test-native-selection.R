# contracts.md#contract-execution-walk-forward-folds and contracts.md#contract-persistence-run-lifecycle
# contracts.md#contract-promotion-commit
# LDG-3399/3400. Prices from dev/spikes/parameter_identity/probe_previous.R.
selection_book <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10:13, rep(14, 4), 15, 14.75, 16, 17))),
                               db_path = tempfile(fileext = ".duckdb"))
}

selection_experiment <- function(s) {
  ledgr::ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    if (isTRUE(ctx$close[["AAA"]] > ctx$average[["AAA"]])) t[] <- 1
    t
  }, features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
  opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
}

selection_walk <- function(s, windows = 3:2) {
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z",
    train_window = "4 days", test_window = "4 days")
  grid <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = windows))
  ledgr::ledgr_walk_forward(selection_experiment(s), grid, folds,
                            ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 42L)
}

selection_copy <- function(s) {
  path <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(s$db_path, path))
  ledgr::ledgr_snapshot_open(path, verify = TRUE)
}

test_that("a previous selection retains both settings and uses the new test calendar and seed", {
  run <- function(windows) {
    s <- selection_book()
    on.exit(ledgr::ledgr_snapshot_close(s))
    wf <- selection_walk(s, windows)
    on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
    expect_identical(wf$folds$selection_source, c("train", "previous"))
    expect_identical(wf$selected$sharpe_ratio[2], NA_real_)
    train <- wf$scores[wf$scores$window == "train" & wf$scores$fold_seq == 2L, ]
    expect_length(unique(train$candidate_key), 2L)
    expect_identical(train$metric_value[train$metric_name == "final_equity"], c(1000, 1000))
    bt <- wf$test_runs[[2L]]
    pick <- ledgr::ledgr_candidate(wf, 2L)
    expect_identical(pick$feature_params, list(n = 2L))
    expect_identical(bt$config$feature_params, pick$feature_params)
    expect_identical(pick$provenance$walk_forward$selection_source_fold_seq, 1L)
    expect_identical(pick$execution_seed, 626765703L)
    expect_identical(bt$config$engine$seed, pick$execution_seed)
    curve <- ledgr::ledgr_results(bt, "equity")
    fills <- ledgr::ledgr_results(bt, "fills")
    expect_identical(as.Date(curve$ts_utc), as.Date("2020-01-09") + 0:3)
    expect_identical(curve$equity, c(1000, 1000, 1001.25, 1001.25))
    expect_identical(fills$price, c(14.75, 16, 17))
    list(wf$session_id, wf$selected, fills, curve, pick$feature_params)
  }
  expect_identical(run(3:2), run(2:3))
  pair <- data.frame(params_hash = "strategy", feature_params_hash = "two")
  index <- ledgr:::ledgr_walk_forward_previous_index
  expect_identical(index(transform(pair, feature_params_hash = "three"), pair), integer())
  expect_error(index(rbind(pair, pair), pair), class = "ledgr_internal_error")
})

# Every candidate trades every day: an alternating size set by `qty` plus a
# whole-unit term from the SMA(n) to close ratio, so the two strategy and two
# feature fingerprints give four distinct effective pairs and each training
# fold four distinct finite Sharpe ratios. Days 13-16 are flat: no candidate
# has a finite score there, so fold 4 reuses fold 3's pair.
comparison_walk <- function(s) {
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    avg <- ctx$avg[["AAA"]]
    t[] <- params$qty * (1 + as.integer(substr(ctx$ts_utc, 9L, 10L)) %% 2L) +
      if (is.finite(avg)) round(40 * avg / ctx$close[["AAA"]]) - 35 else 0
    t
  }, features = ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
  opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-20T23:59:59Z",
    train_window = "4 days", test_window = "4 days")
  grid <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = c(2L, 4L)),
                                  strategy = data.frame(qty = c(1, 2)))
  ledgr::ledgr_walk_forward(exp, grid, folds, ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 11L)
}

test_that("the candidate comparison pairs each fold's selected training row with that fold's test and linked run", {
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10.7, 10.2, 11.5, 10.9, 12.4, 11.8,
    13.6, 12.1, 14.3, 13.2, 15.8, rep(15.8, 4), 16.4, 15.1, 17.2, 16.6))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(s))
  wf <- comparison_walk(s)
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_identical(wf$folds$selection_source, c("train", "train", "train", "previous"))
  cmp <- wf$candidate_comparison
  expect_s3_class(cmp, c("ledgr_candidate_comparison", "tbl_df"))
  # Expected values come from the score and fold tables and the linked runs.
  scores <- wf$scores[wf$scores$metric_name == "sharpe_ratio", ]
  train <- scores[scores$window == "train", ]
  test <- scores[scores$window == "test", ]
  flags <- c("valuation_state", "frozen_instrument_sessions", "max_frozen_equity_weight",
             "frozen_at_end_value", "assumed_terminal_outcomes")
  expect_identical(nrow(cmp), nrow(train))
  for (k in 1:3) {
    v <- train$metric_value[train$fold_seq == k]
    expect_true(all(is.finite(v)) && !anyDuplicated(v))
  }
  # Every recorded training key appears once per fold: the same multiset as
  # the score table, so no candidate is dropped or repeated.
  for (k in 1:4) {
    expect_identical(sort(cmp$train_candidate_key[cmp$fold_seq == k], method = "radix"),
                     sort(train$candidate_key[train$fold_seq == k], method = "radix"))
    expect_false(anyDuplicated(cmp$train_candidate_key[cmp$fold_seq == k]) > 0L)
    pairs <- paste(train$params_hash, train$feature_params_hash)[train$fold_seq == k]
    expect_identical(length(unique(pairs)), 4L)
  }
  expect_identical(length(unique(train$feature_params_hash)), 2L)
  expect_identical(length(unique(train$params_hash)), 2L)
  for (i in seq_len(nrow(cmp))) {
    row <- cmp[i, ]
    fold <- wf$folds[wf$folds$fold_seq == row$fold_seq, ]
    tr <- train[train$fold_seq == row$fold_seq & train$candidate_key == row$train_candidate_key, ]
    expect_identical(nrow(tr), 1L)
    expect_identical(c(row$candidate_label, row$params_hash, row$feature_params_hash, row$train_status),
                     c(tr$candidate_label, tr$params_hash, tr$feature_params_hash, tr$status))
    expect_identical(row$train_score, tr$metric_value)
    for (f in flags) expect_identical(row[[paste0("train_", f)]], tr[[f]])
    expect_identical(c(row$fold_status, row$selection_source, row$selection_metric),
                     c(fold$status, fold$selection_source, "sharpe_ratio"))
    expect_identical(row$train_end_utc, fold$train_end_utc)
    picked <- identical(tr$candidate_key, fold$selected_candidate_key)
    expect_identical(row$selected, picked)
    if (!picked) {
      expect_identical(row$selection_state, "not_selected")
      expect_true(all(is.na(unlist(row[c("source_fold_seq", "selection_score", "test_run_id", "test_candidate_key",
        "test_status", "test_score", paste0("test_", flags))]))))
      expect_identical(row$test_score_state, "no_test")
      next
    }
    te <- test[test$fold_seq == row$fold_seq, ]
    expect_identical(nrow(te), 1L)
    expect_false(identical(te$candidate_key, tr$candidate_key))
    expect_identical(c(row$test_candidate_key, row$test_status, row$test_run_id),
                     c(te$candidate_key, te$status, fold$test_run_id))
    expect_identical(row$test_score, te$metric_value)
    for (f in flags) expect_identical(row[[paste0("test_", f)]], te[[f]])
    bt <- ledgr::ledgr_run_open(s, fold$test_run_id)
    expect_identical(c(bt$config$strategy_params_hash, bt$config$feature_params_hash),
                     c(row$params_hash, row$feature_params_hash))
    expect_identical(ledgr::ledgr_compute_metrics(bt)$sharpe_ratio, row$test_score)
    close(bt)
  }
  picked <- cmp[cmp$selected, ]
  expect_identical(picked$fold_seq, 1:4)
  expect_identical(picked$source_fold_seq, c(1L, 2L, 3L, 3L))
  expect_identical(picked$selection_score[1:3], picked$train_score[1:3])
  expect_identical(picked$selection_state, c("observed", "observed", "observed", "previous"))
  expect_identical(picked$selection_score[4], NA_real_)
  # The previous fold ran fold 3's pair on its own test window.
  expect_identical(picked[4, c("params_hash", "feature_params_hash")], picked[3, c("params_hash", "feature_params_hash")])
  expect_identical(ledgr::ledgr_walk_forward_open(s, wf$session_id)$candidate_comparison, cmp)
})

selection_expect_invalid <- function(s, wf, damage) {
  copy <- selection_copy(s)
  on.exit(ledgr::ledgr_snapshot_close(copy))
  db <- ledgr:::get_connection(copy)
  sql <- switch(damage,
    train_scores = "DELETE FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='train'",
    test_scores = "DELETE FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='test'",
    noncriterion = "DELETE FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='test' AND metric_name='win_rate'",
    criterion_only = "DELETE FROM walk_forward_scores WHERE fold_seq=1 AND metric_name='sharpe_ratio'",
    all_scores = "DELETE FROM walk_forward_scores",
    origin = "UPDATE walk_forward_folds SET selection_source='previous' WHERE fold_seq=1",
    other = "UPDATE walk_forward_folds SET selected_candidate_key=(SELECT candidate_key
      FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='train'
      AND candidate_key<>walk_forward_folds.selected_candidate_key LIMIT 1) WHERE fold_seq=1",
    two = "UPDATE walk_forward_scores SET candidate_key='other'
      WHERE fold_seq=1 AND \"window\"='test' AND metric_name='final_equity'",
    train = c("DELETE FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='train'",
              "DELETE FROM walk_forward_evaluations WHERE fold_seq=1 AND \"window\"='train'"),
    test = c("DELETE FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='test'",
             "DELETE FROM walk_forward_evaluations WHERE fold_seq=1 AND \"window\"='test'"),
    both = c("DELETE FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='test'",
             "DELETE FROM walk_forward_evaluations WHERE fold_seq=1 AND \"window\"='test'",
             "DELETE FROM runs WHERE run_id=(SELECT test_run_id FROM walk_forward_folds WHERE fold_seq=1)"),
    orphan = "DELETE FROM walk_forward_evaluations WHERE fold_seq=1 AND \"window\"='test'",
    time = "UPDATE walk_forward_folds SET selected_at_utc=NULL WHERE fold_seq=1",
    criterion = c("DELETE FROM walk_forward_scores WHERE fold_seq=1 AND metric_name='sharpe_ratio'",
                  "DELETE FROM runs WHERE run_id=(SELECT test_run_id FROM walk_forward_folds WHERE fold_seq=1)"),
    status = "UPDATE walk_forward_evaluations SET status='FAILED' WHERE fold_seq=1 AND \"window\"='test'",
    score_error = "UPDATE walk_forward_evaluations SET error_class='scoring_fault', error_msg='broken'
      WHERE fold_seq=1 AND \"window\"='test'",
    bound = "UPDATE walk_forward_evaluations SET last_executed_ts_utc='2018-01-01' WHERE fold_seq=1 AND \"window\"='test'",
    partial_missing = c("UPDATE walk_forward_folds SET selected_at_utc=NULL, status='PARTIAL' WHERE fold_seq=1",
                        "DELETE FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='test'",
                        "DELETE FROM walk_forward_evaluations WHERE fold_seq=1 AND \"window\"='test'"),
    training = "UPDATE walk_forward_evaluations SET completion_evidence_available=FALSE
      WHERE fold_seq=1 AND \"window\"='train' AND status='DONE'",
    mismatch = "UPDATE walk_forward_evaluations SET completion_status='INCOMPLETE'
      WHERE fold_seq=1 AND \"window\"='train' AND status='DONE'",
    ids = "UPDATE walk_forward_evaluations SET affected_instrument_ids=['fake']
      WHERE fold_seq=1 AND \"window\"='test'",
    link = "UPDATE walk_forward_folds SET test_run_id=NULL WHERE fold_seq=1",
    partial = c("UPDATE walk_forward_folds SET status='PARTIAL' WHERE fold_seq=1",
                "DELETE FROM walk_forward_scores WHERE fold_seq=1 AND \"window\"='test'"),
    record = "DELETE FROM runs WHERE run_id=(SELECT test_run_id FROM walk_forward_folds WHERE fold_seq=1)")
  for (q in sql) expect_gt(DBI::dbExecute(db, q), 0)
  for (fn in list(ledgr::ledgr_walk_forward_open, ledgr::ledgr_walk_forward_scores,
                  ledgr::ledgr_walk_forward_folds)) {
    expect_error(fn(copy, wf$session_id), class = "ledgr_walk_forward_evidence_invalid")
  }
  expect_error(ledgr::ledgr_candidate(wf, 1L, snapshot = copy),
               class = "ledgr_walk_forward_evidence_invalid")
}

test_that("every strict session reader verifies the selected training pair and single test", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  wf <- selection_walk(s)
  close_walk_test_runs(wf$test_runs)
  ledgr::ledgr_snapshot_close(s)
  for (damage in c("origin", "other", "two", "train", "test", "link", "partial", "record",
                   "time", "criterion", "status", "score_error", "bound", "partial_missing", "training", "mismatch", "ids",
                   "train_scores", "test_scores", "noncriterion", "criterion_only", "all_scores")) {
    selection_expect_invalid(s, wf, damage)
  }
})

test_that("a test scored after commit retains its run obligation on a failed fold", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  local({
    testthat::local_mocked_bindings(ledgr_compute_metrics = function(...) {
      rlang::abort("scoring trap", class = "test_scoring_trap")
    }, .package = "ledgr")
    expect_error(selection_walk(s), class = "test_scoring_trap")
  })
  db <- ledgr:::get_connection(s)
  id <- DBI::dbGetQuery(db, "SELECT session_id FROM walk_forward_sessions")$session_id
  x <- ledgr::ledgr_walk_forward_open(s, id)
  expect_identical(x$folds$status, "FAILED")
  expect_true(any(x$scores$window == "test"))
  rows <- x$scores[x$scores$window == "test", ]
  expect_identical(rows$status, rep("FAILED", 9L))
  expect_identical(rows$completion_status, rep("DONE", 9L))
  expect_identical(rows$error_class, rep("test_scoring_trap", 9L))
  expect_identical(rows$metric_value, rep(NA_real_, 9L))
  expect_identical(rows$assumptions_available, rep(FALSE, 9L))
  # The comparison reads the persisted failure: the selected row keeps its
  # failed test evaluation and linked run; the other row has no test.
  picked <- x$candidate_comparison[x$candidate_comparison$selected, ]
  expect_identical(nrow(x$candidate_comparison), 2L)
  expect_identical(c(picked$fold_status, picked$test_status, picked$test_score_state),
                   c("FAILED", "FAILED", "failed"))
  expect_identical(picked$test_candidate_key, rows$candidate_key[[1]])
  expect_identical(picked$test_run_id, x$folds$test_run_id)
  expect_identical(picked$train_candidate_key, x$folds$selected_candidate_key)
  expect_identical(x$candidate_comparison$test_score_state[!x$candidate_comparison$selected], "no_test")
  expect_error(ledgr::ledgr_candidate(x, 1L), class = "ledgr_walk_forward_candidate_not_found")
  ledgr::ledgr_snapshot_close(s)
  for (damage in c("link", "other", "two", "record", "test", "both", "orphan", "time", "criterion",
                   "criterion_only", "noncriterion")) selection_expect_invalid(s, x, damage)
})

test_that("promotion refuses a feature record changed by the target's scalar admission", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  make <- function(features) {
    ledgr::ledgr_experiment(s, function(ctx, params) ctx$flat(), features = features,
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  }
  g <- ledgr::ledgr_grid_named(x = list(feature = list(n = c(window = 2L))))
  pick <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(make(list()), g))
  expect_identical(pick$feature_params, list(n = c(window = 2L)))
  target <- make(ledgr::ledgr_feature_map(avg = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))))
  testthat::local_mocked_bindings(ledgr_run = function(...) stop("unexpected run"), .package = "ledgr")
  expect_error(ledgr::ledgr_promote(target, pick, "changed"), class = "ledgr_invalid_sweep_candidate_input")
  expect_equal(nrow(ledgr::ledgr_run_list(s)), 0L)
})

test_that("promoted walk-forward selections preserve typed missing scores and first audit", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  wf <- selection_walk(s)
  close_walk_test_runs(wf$test_runs)
  ledgr::ledgr_snapshot_close(s)
  copy <- selection_copy(s)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  exp <- selection_experiment(copy)
  opened <- ledgr::ledgr_walk_forward_open(copy, wf$session_id)
  for (i in 1:2) {
    pick <- ledgr::ledgr_candidate(opened, i, selection_rationale = "compare out of sample")
    p <- pick$provenance$walk_forward
    expect_identical(pick$execution_seed, c(778526531L, 626765703L)[i])
    expect_identical(is.na(p$selected_train_metric_value), i == 2L)
    expect_identical(is.na(p$selected_test_metric_value), i == 1L)
    id <- paste0("full", i)
    expect_no_warning(bt <- ledgr::ledgr_promote(exp, pick, id))
    expect_identical(bt$config$engine$seed, pick$execution_seed)
    expect_identical(bt$config$feature_params, list(n = 2L))
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity,
                     c(1000, 1000, 1000, 1001, rep(1002, 6), 1003.25, 1003.25))
    expect_identical(ledgr::ledgr_results(bt, "fills")$price, c(12, 14, 14.75, 16, 17))
    audit <- ledgr::ledgr_promotion_context(bt)
    expect_identical(audit, ledgr::ledgr_run_promotion_context(exp, id))
    a <- audit$selected_candidate
    expect_identical(a$params, list())
    expect_identical(a$feature_params, list(n = 2L))
    expect_identical(a$provenance$walk_forward, p)
    # LDG-3445. Require typed test evidence without changing the compact binding.
    expect_identical(pick$row$error_class, NA_character_)
    expect_identical(pick$row$error_msg, NA_character_)
    expect_identical(a[c("error_class", "error_msg")], list(error_class = NULL, error_msg = NULL))
    expect_identical(audit$selected_position, 1L)
    expect_identical(a$candidate_row, p$fold_seq)
    expect_identical(a$candidate_row, i)
    # The bounded print gives the fold, the rationale and both scores by role;
    # the missing score reads as unavailable.
    lines <- capture.output(print(audit))
    expect_true(any(grepl(sprintf("^Source:     walk-forward session \\S+, fold %d$", i), lines)))
    expect_true(any(grepl("^Rationale:  .+: compare out of sample$", lines)))
    expect_true(any(grepl(if (i == 1L) "^Scores:     sharpe_ratio train \\S+, test unavailable$" else
      "^Scores:     sharpe_ratio train unavailable, test \\S+$", lines)))
    key <- ledgr::ledgr_candidate_reproduction_key(pick)
    expect_identical(key$candidate$candidate_row, i)
    markers <- c("candidate_seed_contract", "pulse_seed_contract")
    expect_identical(a$provenance[markers], key$seed[markers])
    expect_identical(audit$source_sweep[markers], key$seed[markers])
    close(bt)
    expect_no_warning(again <- ledgr::ledgr_promote(exp, pick, id))
    expect_identical(ledgr::ledgr_promotion_context(again), audit)
    close(again)
    # A finite zero is not a recorded absence. Change all copies coherently.
    for (field in c(if (i == 1L) "selected_test_metric_value" else "selected_train_metric_value",
                    "selection_rationale")) {
      changed <- pick
      changed$provenance$walk_forward[[field]] <- if (field == "selection_rationale") "other" else 0
      changed$row$provenance[[1]] <- changed$selection_view$provenance[[1]] <- changed$provenance
      expect_error(ledgr::ledgr_promote(exp, changed, id), class = "ledgr_selection_conflict")
    }
    expect_identical(ledgr::ledgr_run_promotion_context(exp, id), audit)
    changed <- pick
    # The run ID contains only a key prefix. Its suffix is still binding.
    changed$provenance$walk_forward$test_candidate_key <- paste0(p$test_candidate_key, "0")
    changed$row$provenance[[1]] <- changed$selection_view$provenance[[1]] <- changed$provenance
    expect_error(ledgr::ledgr_promote(exp, changed, "changed"), class = "ledgr_invalid_sweep_candidate_input")
    changed <- pick
    changed$provenance$walk_forward$fold_seq <- 4L
    expect_error(ledgr::ledgr_promote(exp, changed, "changed"), class = "ledgr_seed_rule_mismatch")
  }
  expect_false("changed" %in% ledgr::ledgr_run_list(copy)$run_id)
})

test_that("a detached view proves every pair and selects by position without inventing ordinals", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- selection_experiment(s)
  spec <- function(i) {
    list(feature = list(n = 2L, unused_json = list(i, NULL, NA_real_, c(0, -0))),
         strategy = list(tag = as.Date("2001-01-01")))
  }
  g <- ledgr::ledgr_grid_named(first = spec(1L), second = spec(2L), third = spec(3L))
  x <- ledgr::ledgr_sweep(exp, g)
  expect_length(unique(vapply(x$provenance, `[[`, "", "feature_set_hash")), 1L)
  expect_no_error(capture.output(print(x)))
  ledgr::ledgr_sweep_save(x, s, sweep_id = "unused")
  ledgr::ledgr_snapshot_close(s)
  copy <- selection_copy(s)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  exp <- selection_experiment(copy)
  y <- ledgr::ledgr_sweep_open(copy, "unused")
  expect_true(identical(x$feature_params, y$feature_params, num.eq = FALSE))
  detached <- function(x) {
    tibble::as_tibble(x)[c("candidate_id", "params", "execution_seed",
      "provenance", "status", evaluation_fields, "error_class", "error_msg")]
  }
  view <- detached(y)[3:1, ]
  choose <- function(tbl) suppressMessages(ledgr::ledgr_candidate(tbl, 2L))
  expect_error(choose(view), class = "ledgr_seed_rule_mismatch")
  view$feature_params <- y$feature_params[3:1]
  pick <- choose(view)
  expect_null(pick$candidate_row)
  expect_identical(pick$selected_position, 2L)
  expect_null(pick$sweep_meta)
  expect_null(ledgr::ledgr_candidate_reproduction_key(pick)$candidate$candidate_row)
  local({
    testthat::local_mocked_bindings(ledgr_run = function(...) stop("unexpected run"), .package = "ledgr")
    for (damage in c("alternative", "object", "row", "position", "hash", "seed", "drop")) {
      bad <- pick
      if (damage == "alternative") bad$selection_view$feature_params[[1]]$unused_json <- NULL
      if (damage == "object") bad$feature_params$unused_json <- NULL
      if (damage == "row") bad$row$feature_params[[1]]$unused_json <- NULL
      if (damage == "position") bad$selected_position <- 1L
      if (damage == "hash") bad$selection_view$provenance[[1]]$feature_params_hash <- NULL
      if (damage == "seed") bad$execution_seed <- 7L
      if (damage == "drop") bad$selection_view$feature_params <- NULL
      expected <- if (damage %in% c("object", "seed", "alternative", "hash")) {
        "ledgr_seed_rule_mismatch"
      } else {
        "ledgr_invalid_sweep_candidate_input"
      }
      expect_error(ledgr::ledgr_promote(exp, bad, damage), class = expected)
    }
  })
  expect_equal(nrow(ledgr::ledgr_run_list(copy)), 0L)
  bt <- ledgr::ledgr_promote(exp, pick, "detached")
  on.exit(close(bt), add = TRUE)
  expect_identical(bt$config$params, x$params[[2L]])
  expect_identical(bt$config$feature_params, x$feature_params[[2L]])
  audit <- ledgr::ledgr_promotion_context(bt)
  expect_identical(ledgr::ledgr_run_promotion_context(exp, "detached"), audit)
  expect_identical(audit$selected_position, 2L)
  expect_identical(audit$selected_candidate, audit$candidate_summary[[2L]])
  expect_null(audit$selected_candidate$candidate_row)
  expect_identical(vapply(audit$candidate_summary, `[[`, "", "candidate_id"), c("third", "second", "first"))
  expect_true(identical(lapply(audit$candidate_summary, `[[`, "feature_params"),
                        x$feature_params[3:1], num.eq = FALSE))
  expect_no_warning(close(ledgr::ledgr_promote(exp, pick, "detached")))
  expect_error(ledgr::ledgr_promote(exp, choose(view[3:1, ]), "detached"), class = "ledgr_selection_conflict")
  expect_error(ledgr::ledgr_promote(exp, choose(view[1:2, ]), "detached"), class = "ledgr_selection_conflict")
  expect_identical(audit, ledgr::ledgr_promotion_context(bt))

  plain <- ledgr::ledgr_experiment(copy, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  empty <- detached(ledgr::ledgr_sweep(plain, data.frame(qty = 1:2)))[2:1, ]
  clean <- ledgr::ledgr_promote(plain, choose(empty), "empty")
  on.exit(close(clean), add = TRUE)
  retained <- ledgr::ledgr_promotion_context(clean)
  expect_identical(retained$selected_position, 2L)
  expect_null(retained$selected_candidate$candidate_row)
  expect_identical(retained$selected_candidate$params, list(qty = 1L))
  expect_identical(retained$selected_candidate$feature_params, list())
  expect_identical(ledgr::ledgr_results(clean, "fills")$qty, 1)
  db <- ledgr:::get_connection(copy)
  expect_equal(DBI::dbExecute(db, "DELETE FROM parameter_owners WHERE owner_kind='promotion'
    AND parent_id='detached' AND member=1 AND role='feature'"), 1)
  expect_error(ledgr::ledgr_promotion_context(bt), class = "ledgr_parameter_evidence_invalid")
  expect_error(ledgr::ledgr_run_promotion_context(exp, "detached"), class = "ledgr_parameter_evidence_invalid")
})

test_that("on equal calendars a seeded copied sweep promotes the executed settings and draws", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  make <- function(s) {
    ledgr::ledgr_experiment(s, function(ctx, params) {
      draw <- withr::with_seed(ctx$pulse_seed, sample.int(3L, 1L))
      c(AAA = if (isTRUE(ctx$average[["AAA"]] > 0)) draw + params$qty else 0)
    }, features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  }
  exp <- make(s)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(qty = 2L), feature = list(n = 2L)))
  sw <- ledgr::ledgr_sweep(exp, grid, seed = 42L, retain = ledgr::ledgr_sweep_retention("completed"))
  ledgr::ledgr_sweep_save(sw, s, sweep_id = "draw")
  live <- ledgr::ledgr_candidate(sw)
  ledgr::ledgr_snapshot_close(s)
  copy <- selection_copy(s)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  exp <- make(copy)
  pick <- ledgr::ledgr_candidate(ledgr::ledgr_sweep_open(copy, "draw"))
  expect_identical(pick$params, live$params)
  expect_identical(pick$feature_params, live$feature_params)
  expect_identical(pick$execution_seed, live$execution_seed)
  bt <- ledgr::ledgr_promote(exp, pick, "copied")
  on.exit(close(bt), add = TRUE)
  direct <- ledgr::ledgr_run(exp, params = list(qty = 2L), feature_params = list(n = 2L),
                             seed = live$execution_seed, run_id = "direct")
  on.exit(close(direct), add = TRUE)
  expect_identical(bt$config$params, list(qty = 2L))
  expect_identical(bt$config$feature_params, list(n = 2L))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, ledgr::ledgr_sweep_returns(sw)$equity)
  for (what in c("equity", "fills", "diagnostics")) {
    data <- function(run) {
      rows <- as.data.frame(ledgr::ledgr_results(run, what))
      rows[setdiff(names(rows), c("run_id", "event_id"))]
    }
    expect_identical(data(bt), data(direct))
  }
})

test_that("complete sessions publish atomically and projections join on the full key", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  wf <- selection_walk(s)
  close_walk_test_runs(wf$test_runs)
  con <- ledgr:::get_connection(s)
  read <- function(name) tibble::as_tibble(DBI::dbReadTable(con, name))
  ev <- read("walk_forward_evaluations")
  met <- read("walk_forward_scores")
  expect_identical(nrow(ev), 6L)
  expect_identical(nrow(met), 54L)
  expect_false(any(evaluation_fields %in% names(met)))
  expect_identical(names(ev)[16:35], evaluation_fields)
  expect_identical(ledgr::ledgr_walk_forward_scores(s, wf$session_id), wf$scores)
  expect_identical(ledgr::ledgr_walk_forward_open(s, wf$session_id)$selected, wf$selected)

  # Refuse the last insert after replacing the evaluations. Every table
  # must still describe the first publication.
  session <- read("walk_forward_sessions")
  folds <- read("walk_forward_folds")
  bad <- rbind(met, met[1L, ])
  grid <- ledgr::ledgr_walk_forward_grid(s, wf$session_id)
  independent <- ledgr::ledgr_run_open(s, folds$test_run_id[1L])
  on.exit(close(independent), add = TRUE)
  equity <- ledgr::ledgr_results(independent, "equity")
  closed <- list()
  append <- DBI::dbAppendTable
  close_run <- ledgr:::close.ledgr_backtest
  local({
    local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
      if (inherits(name, "Id") && identical(name@name[["table"]], "walk_forward_scores")) {
        rlang::abort("last session append failed", class = "planted_session_write_failure")
      }
      append(conn, name, value, ...)
    }, .package = "DBI")
    local_mocked_bindings(close.ledgr_backtest = function(con, ...) {
      close_run(con, ...)
      closed[[con$run_id]] <<- con$.state
    }, .package = "ledgr")
    expect_error(selection_walk(s), class = "planted_session_write_failure")
  })
  expect_setequal(names(closed), folds$test_run_id)
  for (state in closed) {
    expect_true(state$closed)
    expect_null(state$con)
  }
  expect_true(DBI::dbIsValid(con))
  expect_identical(ledgr::ledgr_results(independent, "equity"), equity)
  expect_identical(read("walk_forward_sessions"), session)
  expect_identical(read("walk_forward_folds"), folds)
  expect_identical(read("walk_forward_evaluations"), ev)
  expect_identical(read("walk_forward_scores"), met)
  expect_identical(ledgr::ledgr_walk_forward_grid(s, wf$session_id), grid)

  failure <- expect_error(ledgr:::ledgr_walk_forward_write_session(selection_experiment(s),
    session, folds, transform(ev, candidate_label = "replaced"), bad, grid), "duplicate key",
    fixed = TRUE, class = "duckdb_error")
  expect_identical(failure$error_type, "CONSTRAINT")
  expect_identical(read("walk_forward_sessions"), session)
  expect_identical(ledgr::ledgr_walk_forward_grid(s, wf$session_id), grid)
  DBI::dbExecute(con, "UPDATE walk_forward_sessions SET selection_metric=NULL")
  unscored <- ledgr::ledgr_walk_forward_open(s, wf$session_id)
  expect_identical(unscored$selection_metric, NA_character_)
  expect_identical(unscored$scores, wf$scores)
  # Without a recorded criterion every training candidate stays, unscored.
  blind <- unscored$candidate_comparison
  expect_identical(nrow(blind), nrow(wf$candidate_comparison))
  expect_identical(blind$train_candidate_key, wf$candidate_comparison$train_candidate_key)
  expect_identical(blind$selection_metric, rep(NA_character_, 4L))
  expect_identical(blind$train_score, rep(NA_real_, 4L))
  expect_identical(blind$train_score_state, rep("missing_criterion", 4L))
  expect_identical(blind$selected, wf$candidate_comparison$selected)
  expect_identical(blind$test_score_state, ifelse(blind$selected, "missing_criterion", "no_test"))
  expect_true(all(is.na(blind$selection_score)))
  expect_identical(ledgr::ledgr_walk_forward_grid(s, wf$session_id), grid)
  DBI::dbExecute(con, "UPDATE walk_forward_sessions SET selection_metric='sharpe_ratio'")
  expect_identical(read("walk_forward_folds"), folds)
  expect_identical(read("walk_forward_evaluations"), ev)
  expect_identical(read("walk_forward_scores"), met)
  expect_identical(ledgr::ledgr_walk_forward_scores(s, wf$session_id), wf$scores)

  # Same key across all four scopes, same labels, shuffled rows and
  # nonfinite metrics. Nothing except the composite key identifies a row.
  join <- ledgr:::ledgr_walk_forward_join_scores
  k <- c("session_id", "fold_seq", "window", "candidate_key")
  small <- ev[rep(1L, 4L), ]
  small$session_id <- c("A", "B", "A", "A")
  small$window <- c("train", "train", "test", "train")
  small$fold_seq <- c(1L, 1L, 1L, 2L)
  small$affected_instrument_ids <- list(NA_character_, character(), c("C", "A"), "B")
  small$last_executed_ts_utc <- as.POSIXct("2020-01-01", tz = "UTC") + 1:4 / 8
  met <- small[k]
  met$metric_name <- "total_return"
  met$metric_value <- c(0, NA_real_, Inf, -Inf)
  full <- join(small[4:1, ], met)
  expect_identical(full$affected_instrument_ids, small$affected_instrument_ids)
  expect_identical(full$last_executed_ts_utc, small$last_executed_ts_utc)
  expect_identical(full$metric_value, met$metric_value)
  expect_identical(join(small, met[c(3, 1), ]), full[c(3, 1), ])
  expect_error(join(small, rbind(met, met[1, ])), class = "ledgr_walk_forward_evidence_invalid")
  expect_error(join(rbind(small, small[1, ]), met), class = "ledgr_walk_forward_evidence_invalid")
  met$candidate_key <- "wrong"
  expect_error(join(small, met), class = "ledgr_walk_forward_evidence_invalid")

  # No evaluation needs no metric. An undefined value still has a row.
  expect_identical(join(ev[0L, ], read("walk_forward_scores")[0L, ]), wf$scores[0L, ])
  expect_true(anyNA(wf$scores$metric_value))
  expect_match(paste(capture.output(print(wf)), collapse = "\n"), "4 train evaluations attempted")
})

# LDG-3411/3412. Admission is independent of observed scores and test runs.
test_that("a portable grid records all admitted settings once and only its reader hydrates them", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  run <- function(labels, windows) {
    grid <- do.call(ledgr::ledgr_grid_named, setNames(lapply(windows, function(n) {
      list(strategy = list(), feature = list(n = n))
    }), labels))
    folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z",
      train_window = "4 days", test_window = "4 days")
    wf <- ledgr::ledgr_walk_forward(selection_experiment(s), grid, folds,
      ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 42L)
    on.exit(close_walk_test_runs(wf$test_runs))
    expect_identical(wf$selection_metric, "sharpe_ratio")
    wf$session_id
  }
  labels <- c("sch\u00f6n", "alpha")
  expect_error(run(rep("same", 2L), 2:3), class = "ledgr_duplicate_executable_grid_labels")
  con <- ledgr:::get_connection(s)
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) n FROM walk_forward_grid")$n, 0)
  id <- run(rev(labels), 2:3)
  expect_identical(ledgr::ledgr_walk_forward_grid(s, id)$candidate_label, rev(labels))
  expect_identical(run(labels, 3:2), id)
  expect_identical(run(labels, 3:2), id)
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) n FROM parameter_owners WHERE owner_kind='walk_grid'")$n, 4)
  ledgr::ledgr_snapshot_close(s)
  copy <- selection_copy(s)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  calls <- character()
  original <- ledgr:::ledgr_parameter_read
  testthat::local_mocked_bindings(
    ledgr_parameter_read = function(con, kind, ...) {
      calls <<- c(calls, kind)
      original(con, kind, ...)
    },
    ledgr_store_append = function(...) stop("unexpected write"),
    ledgr_walk_forward_eval_fold = function(...) stop("unexpected execution"),
    .package = "ledgr")
  wf <- ledgr::ledgr_walk_forward_open(copy, id)
  expect_identical(wf$selection_metric, "sharpe_ratio")
  expect_identical(ledgr::ledgr_walk_forward_folds(copy, id), wf$folds)
  expect_identical(ledgr::ledgr_walk_forward_scores(copy, id), wf$scores)
  expect_identical(ledgr::ledgr_candidate(wf, 2L)$feature_params, list(n = 2L))
  expect_true("run" %in% calls)
  expect_false("walk_grid" %in% calls)
  calls <- character()
  grid <- ledgr::ledgr_walk_forward_grid(copy, id)
  expect_identical(calls, "walk_grid")
  expect_s3_class(grid, "tbl_df")
  expect_identical(names(grid), c("session_id", "candidate_label", "params_hash",
                                 "feature_params_hash", "params", "feature_params"))
  expect_identical(grid$session_id, rep(id, 2L))
  expect_identical(grid$candidate_label, labels)
  expect_identical(grid$params, list(list(), list()))
  expect_identical(grid$feature_params, list(list(n = 3L), list(n = 2L)))
  expect_length(unique(grid$params_hash), 1L)
  expect_length(unique(grid$feature_params_hash), 2L)
  ledgr::ledgr_snapshot_close(copy)
  text <- capture.output(print(grid))
  expect_equal(sum(grepl(id, text, fixed = TRUE)), 1L)
  expect_true(any(grepl(labels[1L], text, fixed = TRUE)))
  expect_true(any(grepl("n=3", text, fixed = TRUE)))
  expect_lte(length(capture.output(print(grid[rep(1:2, 20L), ]))), 9L)
  # Long generated labels and settings stay within 80 columns.
  long <- tibble::new_tibble(list(session_id = rep(id, 2L),
    candidate_label = c("feature_81865c745d54/strategy_7d497dcbc029", "feature_7e9e065d1ad8/strategy_2c20acba1fab"),
    params_hash = grid$params_hash, feature_params_hash = grid$feature_params_hash,
    params = list(list(lookback_window_for_trend_estimation = 20L, qty = 10), list(qty = 0)),
    feature_params = list(list(fast_n = 5L, slow_n = 20L, label = "a fairly long descriptive string"),
                          list(fast_n = 10L))), nrow = 2L, class = "ledgr_walk_forward_grid")
  withr::local_options(width = 80)
  shown <- capture.output(print(long))
  expect_length(shown, 5L)
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_identical(shown[[5L]], "  Full labels: x$candidate_label")
  # Wide characters count twice: a 45-character label of double-width
  # characters keeps its start and end within the line.
  wide <- long
  wide$candidate_label <- c(strrep("界", 45L), "short")
  shown <- capture.output(print(wide))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_match(shown[[3L]], "^  界+\\.\\.\\.界+ ")
  expect_identical(shown[[5L]], "  Full labels: x$candidate_label")
})

test_that("grid evidence rejects missing, extra, malformed, swapped and foreign settings", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  wf <- selection_walk(s)
  close_walk_test_runs(wf$test_runs)
  id <- wf$session_id
  ledgr::ledgr_snapshot_close(s)
  # In each case change only one family, leaving ordinary evidence intact.
  mutations <- list(
    "DELETE FROM parameter_owners WHERE owner_kind='walk_grid' AND member=1",
    "DELETE FROM parameter_nodes WHERE owner_kind='walk_grid' AND member=2 AND role='strategy'",
    "UPDATE parameter_nodes SET size=10 WHERE owner_kind='walk_grid' AND node=1",
    "UPDATE parameter_nodes SET ints=[5] WHERE owner_kind='walk_grid' AND kind='integer'",
    "UPDATE parameter_owners SET binding='foreign' WHERE owner_kind='walk_grid'",
    "UPDATE parameter_nodes SET parent_id='foreign' WHERE owner_kind='walk_grid' AND role='feature'",
    "INSERT INTO parameter_nodes SELECT * REPLACE (3 AS member) FROM parameter_nodes WHERE owner_kind='walk_grid' AND member=2",
    "INSERT INTO parameter_owners SELECT * REPLACE (3 AS member) FROM parameter_owners WHERE owner_kind='walk_grid' AND member=1",
    "UPDATE parameter_nodes SET ints=[5-ints[1]] WHERE owner_kind='walk_grid' AND kind='integer'")
  check <- function(sql, cls, ordinary = TRUE) {
    copy <- selection_copy(s)
    on.exit(ledgr::ledgr_snapshot_close(copy))
    expect_gt(DBI::dbExecute(ledgr:::get_connection(copy), sql), 0)
    expect_error(ledgr::ledgr_walk_forward_grid(copy, id), class = cls)
    if (ordinary) expect_identical(ledgr::ledgr_walk_forward_scores(copy, id), wf$scores)
  }
  for (sql in mutations) check(sql, "ledgr_parameter_evidence_invalid")
  for (sql in c("DELETE FROM walk_forward_grid WHERE member=1",
                "INSERT INTO walk_forward_grid SELECT * REPLACE (3 AS member) FROM walk_forward_grid WHERE member=1",
                "UPDATE walk_forward_grid SET candidate_label='duplicate'",
                "UPDATE walk_forward_grid SET candidate_label='changed' WHERE member=2",
                "UPDATE walk_forward_grid SET feature_params_hash=(SELECT feature_params_hash FROM walk_forward_grid WHERE member=1)",
                "UPDATE walk_forward_grid SET params_hash=feature_params_hash",
                "UPDATE walk_forward_sessions SET grid_count=3")) check(sql, "ledgr_walk_forward_invalid_session")
  check("UPDATE walk_forward_evaluations SET feature_params_hash=params_hash WHERE \"window\"='train'",
        "ledgr_walk_forward_invalid_session", FALSE)
})

test_that("a different complete superset cannot stand in for the requested session even without scores", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  wf <- selection_walk(s)
  close_walk_test_runs(wf$test_runs)
  id <- wf$session_id
  con <- ledgr:::get_connection(s)
  larger <- selection_walk(s, 3:1)
  close_walk_test_runs(larger$test_runs)
  large <- ledgr::ledgr_walk_forward_grid(s, larger$session_id)
  original <- ledgr::ledgr_walk_forward_grid(s, id)
  expect_identical(large$feature_params[1:2], original$feature_params)
  hash <- function(x) {
    digest::digest(serialize(x, NULL, version = 2L)[-(1:14)],
      algo = "sha256", serialize = FALSE)
  }
  replacement <- function() {
    ledgr::ledgr_snapshot_close(s)
    copy <- selection_copy(s)
    on.exit(ledgr::ledgr_snapshot_close(copy))
    con <- ledgr:::get_connection(copy)
    DBI::dbBegin(con)
    # Write real, correctly rebound owners and both valid digests. Only
    # the original session ID distinguishes this from an admitted grid.
    map <- as.data.frame(large[1:4])
    map$session_id <- id
    map$member <- 1:3
    DBI::dbExecute(con, "DELETE FROM walk_forward_grid WHERE session_id=?", params = list(id))
    DBI::dbAppendTable(con, "walk_forward_grid", map[c(1L, 5L, 2:4)])
    for (table in c("parameter_nodes", "parameter_owners")) {
      DBI::dbExecute(con, paste("DELETE FROM", table, "WHERE owner_kind='walk_grid' AND parent_id=?"),
                     params = list(id))
    }
    hashes <- c(map$params_hash, map$feature_params_hash)
    roles <- rep(c("strategy", "feature"), each = 3L)
    values <- c(large$params, large$feature_params)
    ledgr:::ledgr_parameter_write(con, "walk_grid", id, rep(1:3, 2L), roles, hashes, values)
    expect_identical(ledgr:::ledgr_parameter_read(con, "walk_grid", id, rep(1:3, 2L), roles, hashes), values)
    pairs <- sort(paste0(map$params_hash, map$feature_params_hash), method = "radix")
    strategy <- DBI::dbGetQuery(con, "SELECT strategy_hash FROM walk_forward_sessions WHERE session_id=?",
                                params = list(id))$strategy_hash
    binding <- hash(list("ledgr.walk_grid", 1L, id, strategy, 3L, map$candidate_label,
                         map$params_hash, map$feature_params_hash))
    DBI::dbExecute(con, paste("UPDATE walk_forward_sessions SET grid_count=3, grid_binding=?,",
      "param_grid_hash=? WHERE session_id=?"), params = list(binding, hash(list("ledgr.grid", 2L, pairs)), id))
    DBI::dbCommit(con)
    expect_error(ledgr::ledgr_walk_forward_grid(copy, id), class = "ledgr_walk_forward_invalid_session")
    expect_identical(ledgr::ledgr_walk_forward_grid(copy, larger$session_id), large)
  }
  replacement()
  # Interrupt before evaluation on an exact restart. Replacement drops
  # all previous folds and scores, never the independent committed runs.
  before <- ledgr::ledgr_run_list(s)$run_id
  local({
    testthat::local_mocked_bindings(ledgr_walk_forward_eval_fold = function(...) rlang::interrupt(),
                                   .package = "ledgr")
    expect_s3_class(tryCatch(selection_walk(s), interrupt = identity), "interrupt")
  })
  interrupted <- ledgr::ledgr_walk_forward_open(s, id)
  expect_identical(interrupted$status, "INTERRUPTED")
  expect_identical(nrow(interrupted$scores), 0L)
  expect_identical(nrow(interrupted$folds), 0L)
  expect_identical(names(interrupted$candidate_comparison), names(wf$candidate_comparison))
  expect_identical(interrupted$candidate_comparison, wf$candidate_comparison[0L, ])
  expect_identical(ledgr::ledgr_walk_forward_grid(s, id), original)
  expect_identical(ledgr::ledgr_run_list(s)$run_id, before)
  replacement()
  local({
    copy <- selection_copy(s)
    on.exit(ledgr::ledgr_snapshot_close(copy))
    DBI::dbExecute(ledgr:::get_connection(copy),
      "DELETE FROM parameter_nodes WHERE owner_kind='walk_grid' AND parent_id=?", params = list(id))
    expect_error(ledgr::ledgr_walk_forward_grid(copy, id), class = "ledgr_parameter_evidence_invalid")
  })
  restart <- selection_walk(s)
  close_walk_test_runs(restart$test_runs)
  expect_identical(restart$scores, wf$scores)
  expect_identical(ledgr::ledgr_run_list(s)$run_id, before)
  expect_identical(ledgr::ledgr_walk_forward_grid(s, id), original)
  append <- ledgr:::ledgr_store_append
  open <- ledgr:::ledgr_walk_forward_run_or_open
  # LDG-3443: even the final append must roll back earlier replacements,
  # including the reordered native parameter records.
  publication <- walk_publication_rows(ledgr:::get_connection(s), id)
  view <- ledgr::ledgr_walk_forward_open(s, id)
  for (fail_at in c("walk_forward_grid", "parameter_nodes", "walk_forward_scores")) {
    states <- list()
    local({
      testthat::local_mocked_bindings(ledgr_walk_forward_run_or_open = function(...) {
        run <- open(...)
        states[[length(states) + 1L]] <<- run$.state
        run
      }, ledgr_store_append = function(con, name, value, ...) {
        if (name == fail_at) stop("interrupted grid append")
        append(con, name, value, ...)
      }, .package = "ledgr")
      expect_error(selection_walk(s, 2:3), "interrupted grid append")
    })
    expect_length(states, 2L)
    expect_true(all(vapply(states, function(state) state$closed, TRUE)))
    expect_identical(walk_publication_rows(ledgr:::get_connection(s), id), publication)
    expect_identical(ledgr::ledgr_walk_forward_open(s, id), view)
    expect_identical(ledgr::ledgr_walk_forward_grid(s, id), original)
    expect_identical(ledgr::ledgr_walk_forward_open(s, id)$scores, wf$scores)
    expect_identical(ledgr::ledgr_run_list(s)$run_id, before)
  }
})
