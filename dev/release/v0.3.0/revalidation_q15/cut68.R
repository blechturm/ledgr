source("audit-common.R")
load_fixtures("walk-forward-fold-lifecycle")
load_fixtures("diagnostic-input-gates")
load_fixtures("business-objectives")

result_tables <- c("returns", "equity", "trades", "fills", "ledger")
read_run <- function(run) setNames(lapply(result_tables, function(table)
  ledgr_results(run, table)), result_tables)

recorded <- function(s, wf, i, status, expected_trades, lines, cp = NULL, reference = NULL) {
  id <- wf$folds$test_run_id[i]
  bt <- wf$test_runs[[i]]
  eq(bt$run_id, id)
  live <- if (is.null(reference)) read_run(bt) else reference
  nonempty(live$returns, live$equity, live$fills, live$ledger)
  eq(nrow(live$trades), expected_trades)
  if (is.null(cp)) {
    cp <- copy_walk_snapshot(s)
    on.exit(ledgr_snapshot_close(cp))
  }
  for (snapshot in list(s, cp)) {
    opened <- ledgr_walk_forward_open(snapshot, wf$session_id)
    eq(opened$folds$test_run_id, wf$folds$test_run_id)
    eq(opened$test_runs[[i]], id)
    run <- ledgr_run_open(snapshot, opened$folds$test_run_id[i])
    tryCatch({
      eq(run$run_id, id)
      check(lines[["status"]], {
        eq(ledgr_run_info(snapshot, id)$status, status)
        eq(summary(run, what = "completion")$completion_status, status)
      })
      actual <- read_run(run)
      for (table in result_tables) check(lines[[table]], {
        eq(actual[[table]], live[[table]])
        eq(actual[[table]]$run_id, rep(id, nrow(actual[[table]])))
      })
    }, finally = close(run))
  }
}

scores_match <- function(original, copy, state) {
  reread <- ledgr_walk_forward_open(copy, original$session_id)
  nonempty(original$scores, original$candidate_comparison)
  eq(reread$scores, original$scores)
  eq(reread$candidate_comparison, original$candidate_comparison)
  selected <- original$candidate_comparison$test_score_state[
    original$candidate_comparison$fold_seq == 2L]
  stopifnot(state %in% selected)
}

check("68.18/withheld", fixture(
  "an incomplete test run marks fold and session PARTIAL, ends the carry chain and withholds rate metrics",
  "con <- disposable_connection", quote(scores_match(reopened, copy, "withheld"))))
check("68.18/incomplete-scoring", fixture(
  "a recorded held-out scoring error is a failed score, never withheld, live and reopened",
  "expect_fold_test_slots(ledgr::ledgr_walk_forward_open(copy",
  quote(scores_match(reopened, copy, "failed"))))
check("68.18/done-scoring", fixture(
  "failed invocation and failed scoring keep recorded IDs but expose no test handle",
  after_nested = "expect_fold_test_slots(ledgr::ledgr_walk_forward_open(copy",
  inject = quote(if (stage == "scoring") scores_match(opened, copy, "failed"))))

check("68.37 68.40/carry", fixture(
  "same-pulse dividends give identical cash and decisions through the next handover",
  "for (bt in c(list(single)", quote({
    eq(ledgr_run_fills(runs[[3]])$price, 20)
    lines <- setNames(as.list(rep("68.37 68.40/carry", 6L)), c("status", result_tables))
    recorded(snapshot, wf, 3L, "DONE", 0L, lines)
  })))

check("68.38 68.40/recovery-by-id", fixture(
  "recovery keeps a boundary fill outside the valued prefix on both clocks",
  after_nested = setNames(list(quote(reference <- read_run(bt)), quote({
    lines <- setNames(as.list(rep(paste0("68.38 68.40/declared=", declared), 6L)),
                      c("status", result_tables))
    # The fixture has already pinned the pre-repair equity and fill values
    # and compared those tables after every reconstruction.
    eq(ledgr_run_fills(bt), fills)
    eq(read()[-1L], original[-1L])
    eq(read_run(bt), reference)
    recorded(s, wf, 1L, "DONE", 0L, lines, reference = reference)
  })), c("original <- read()", "for (damage in"))))

check("68.21 68.27 68.28 68.29 68.40/stopped", local({
  s <- availability_snapshot(list(A = c(100, 100, 102, 100, 99, 98, 100, 100, 102, 100, 99, 98),
                                  B = c(100, 100, 102, 100, 99, 98, 100, 100, 102, 100, 99, NA)),
                             families = list(availability_terminal("B", 12L, "delisted")))
  on.exit(ledgr_snapshot_close(s), add = TRUE)
  ex <- ledgr_experiment(s, function(ctx, params) {
    if (substr(ctx$ts_utc, 1, 10) %in% c("2020-01-02", "2020-01-08")) return(ctx$flat())
    c(A = 0, B = 1)
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
  corporate_action_policy = ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z", "6 days", "6 days")
  wf <- ledgr_walk_forward(ex, data.frame(row.names = 1), folds, ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  eq(wf$folds$status, "PARTIAL")
  eq(ledgr_results(wf$test_runs[[1]], "trades")$realized_pnl, 2)
  lines <- list(status = "68.21", returns = "68.27", equity = "68.28",
                trades = "68.29", fills = "68.40/stopped", ledger = "68.40/stopped")
  recorded(s, wf, 1L, "INCOMPLETE", 1L, lines)
}))

retry <- function(seed) {
  s <- availability_snapshot(list(A = rep(c(100, 100, 110, 97, 103, 91, 104), 2)))
  on.exit(ledgr_snapshot_close(s), add = TRUE)
  strategy <- function(ctx, params) c(A = params$q)
  ex <- experiment(s, strategy)
  grid <- data.frame(q = 1:2)
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-14T23:59:59Z", "7 days", "7 days")
  study <- ledgr_walk_forward(ex, grid, folds, ledgr_rule_argmax("sharpe_ratio"), seed = seed)
  nonempty(study$scores, ledgr_results(study$test_runs[[1]], "fills"))
  close_walk_test_runs(study$test_runs)
  sw <- ledgr_sweep(ex, grid, seed = seed)
  ledgr_sweep_save(sw, s, "ordinary")
  choices <- list(ordinary = ledgr_candidate(ledgr_sweep_open(s, "ordinary"), 1L),
                  walk = ledgr_candidate(study, 1L))
  first <- lapply(names(choices), function(id) {
    initial <- fold_executions
    run <- ledgr_promote(ex, choices[[id]], id)
    on.exit(close(run))
    eq(fold_executions - initial, 1L)
    nonempty(ledgr_results(run, "fills"))
    ledgr_promotion_context(run)
  })
  names(first) <- names(choices)
  names_native <- c(sweep_tables, "runs", "ledger_events", "run_completion",
                    "run_promotion_context", "run_promotion_members")
  read <- function(snapshot) {
    con <- ledgr:::get_connection(snapshot)
    list(rows = native(con, names_native), walk = walk_publication_rows(con, study$session_id))
  }
  before <- read(s)
  nonempty(before$rows$run_promotion_context, before$rows$run_promotion_members, before$rows$ledger_events)
  cp <- copy_walk_snapshot(s)
  on.exit(ledgr_snapshot_close(cp), add = TRUE)
  copy_exp <- experiment(cp, strategy)
  eq(read(cp), before)
  copied <- list(ordinary = ledgr_candidate(ledgr_sweep_open(cp, "ordinary"), 1L),
                 walk = ledgr_candidate(ledgr_walk_forward_open(cp, study$session_id), 1L))
  for (id in names(copied)) check(paste0(if (id == "ordinary") "68.24" else "68.25",
                                       if (is.null(seed)) "/unseeded" else "/seeded"), local({
    eq(ledgr_candidate_reproduction_key(copied[[id]]), ledgr_candidate_reproduction_key(choices[[id]]))
    initial <- fold_executions
    run <- ledgr_promote(copy_exp, copied[[id]], id)
    on.exit(close(run))
    eq(fold_executions, initial)
    stopifnot(inherits(first[[id]]$promoted_at_utc, "POSIXct"),
              length(first[[id]]$promoted_at_utc) == 1L, !is.na(first[[id]]$promoted_at_utc))
    eq(ledgr_promotion_context(run), first[[id]])
    eq(ledgr_run_promotion_context(copy_exp, id), first[[id]])
    eq(ledgr_run_info(cp, id)$promotion_context, first[[id]])
    eq(read(cp), before)
  }))
}
fold_executions <- 0L
invisible(trace("ledgr_fold_envelope", tracer = quote(fold_executions <<- fold_executions + 1L),
                where = asNamespace("ledgr"), print = FALSE))
for (seed in list(8L, NULL)) check("68.24 68.25/retry-fixture", retry(seed))
invisible(untrace("ledgr_fold_envelope", where = asNamespace("ledgr")))

check("68.46", fixture("a retained rectangle can trim an ordered edge but cannot lose a cell or axis",
  'expect_error(region(grid$x != "warm")', quote({
    full <- region(rep(TRUE, nrow(grid)))
    eq(full$summary$good_neighbors, c(2L, 3L, 3L, 2L, 3L, 4L, 4L, 3L, 2L, 3L, 3L, 2L))
    untried <- which(grid$x == "hot" & grid$y == 20)
    eq(length(untried), 1L)
    observed <- grid[-untried, ]
    eq(nrow(observed), 11L)
    stopifnot(!grid$candidate_id[untried] %in% observed$candidate_id)
    refuses(ledgr:::ledgr_stable_region_detect(observed, rep(1, 11), c("x", "y")),
            "ledgr_stable_region_incomplete_grid")
  })))

fixture("only completed candidates enter return panels trial counts and DSR",
        "trials <-", quote({
  stopifnot(all(done$time_in_market > 0), !is.null(attr(done, "metric_context")))
  nonempty(panel$matrix)
  eq(panel$candidate_ids, c("clean", "frozen"))
  stopifnot(cor(panel$matrix[, 1], panel$matrix[, 2]) > 0.5)
  check("68.47", {
    eq(ledgr_effective_trials(mixed)$summary$effective_trials, 1L)
    actual <- tryCatch(ledgr_dsr(mixed), ledgr_validation_dsr_invalid_effective_trials = identity)
    if (inherits(actual, "error")) {
      eq(actual$effective_trials, 1L)
      eq(actual$raw_trials, 2L)
      eq(conditionMessage(actual),
         "`effective_trials` must be at least 2 and no larger than the number of completed candidates.")
      stop(actual)
    }
    reference <- ledgr_dsr(panel)
    nonempty(actual$summary)
    eq(actual, reference)
    eq(actual$summary$effective_trials_source, rep("clustered", 2))
    eq(actual$metadata$effective_trials, 1L)
  })
  check("68.48", {
    refuses(ledgr_k_ratio(mixed), "ledgr_validation_k_ratio_invalid_periods_per_year",
            message = "periods_per_year")
    actual <- ledgr_k_ratio(mixed, periods_per_year = 252)
    nonempty(actual$summary)
    eq(actual, ledgr_k_ratio(panel, periods_per_year = 252))
    eq(actual$metadata$periods_per_year, 252)
  })
}))
finish()
