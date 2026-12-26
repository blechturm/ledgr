# contracts.md#contract-execution-walk-forward-folds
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
    on.exit(lapply(wf$test_runs, close), add = TRUE)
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
  invisible(lapply(wf$test_runs, close))
  ledgr::ledgr_snapshot_close(s)
  for (damage in c("origin", "other", "two", "train", "test", "link", "partial", "record",
                   "time", "criterion", "status", "bound", "partial_missing", "training", "mismatch", "ids",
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
  expect_identical(rows$assumptions_available, rep(FALSE, 9L))
  expect_error(ledgr::ledgr_candidate(x, 1L), class = "ledgr_walk_forward_candidate_not_found")
  ledgr::ledgr_snapshot_close(s)
  for (damage in c("link", "other", "record", "test", "both", "orphan", "time", "criterion",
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
  invisible(lapply(wf$test_runs, close))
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
    expect_identical(audit$selected_position, 1L)
    expect_identical(a$candidate_row, p$fold_seq)
    expect_identical(a$candidate_row, i)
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
    changed$provenance$walk_forward$fold_seq <- 4L
    expect_error(ledgr::ledgr_promote(exp, changed, "changed"), class = "ledgr_seed_rule_mismatch")
  }
  expect_false("changed" %in% ledgr::ledgr_run_list(copy)$run_id)
})

test_that("a detached view proves every pair and selects by position without inventing ordinals", {
  s <- selection_book()
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- selection_experiment(s)
  spec <- function(i) list(feature = list(n = 2L, unused_json = list(i, NULL, NA_real_, c(0, -0))),
                           strategy = list(tag = as.Date("2001-01-01")))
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
  detached <- function(x) tibble::tibble(candidate_id = x$candidate_id, params = x$params,
    execution_seed = x$execution_seed, provenance = x$provenance)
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
      } else "ledgr_invalid_sweep_candidate_input"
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
  make <- function(s) ledgr::ledgr_experiment(s, function(ctx, params) {
    draw <- withr::with_seed(ctx$pulse_seed, sample.int(3L, 1L))
    c(AAA = if (isTRUE(ctx$average[["AAA"]] > 0)) draw + params$qty else 0)
  }, features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
  opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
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
  invisible(lapply(wf$test_runs, close))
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
  failure <- expect_error(ledgr:::ledgr_walk_forward_write_session(selection_experiment(s),
    session, folds, transform(ev, candidate_label = "replaced"), bad), "duplicate key",
    fixed = TRUE, class = "duckdb_error")
  expect_identical(failure$error_type, "CONSTRAINT")
  expect_identical(read("walk_forward_sessions"), session)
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
