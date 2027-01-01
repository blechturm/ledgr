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
  sweep$win_rate <- c(NA_real_, NaN)
  sweep$avg_trade <- c(-Inf, Inf)
  sweep$warnings[[2L]] <- list(simpleWarning("original"))
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "audit")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "audit")
  candidate <- ledgr::ledgr_candidate(reopened[2:1, ], 1L)
  run <- ledgr::ledgr_promote(exp, candidate, run_id = "selected", note = "chosen from reversed rows")
  on.exit(close(run), add = TRUE)
  audit <- ledgr::ledgr_promotion_context(run)
  expect_identical(audit$promotion_context_version, "ledgr_promotion_v6")
  expect_identical(audit$source, "ledgr_promote")
  expect_identical(audit$note, "chosen from reversed rows")
  expect_identical(audit$selected_candidate$candidate_id, "two")
  expect_equal(audit$selected_candidate$candidate_row, 2, tolerance = 0)
  expect_identical(audit$selected_candidate$params, list(qty = 2))
  expect_identical(audit$selected_position, 1L)
  expect_identical(audit$selected_candidate, audit$candidate_summary[[1L]])
  expect_identical(vapply(audit$candidate_summary, `[[`, "", "candidate_id"), c("two", "one"))
  expect_identical(audit$source_sweep$sweep_id, "audit")
  expect_identical(audit$selected_candidate$warning_classes, c("condition", "simpleWarning", "warning"))
  expect_identical(audit$selected_candidate$n_warnings, 1L)
  expect_null(audit$selected_candidate$warnings)
  expect_identical(audit$selected_candidate$avg_trade, Inf)
  expect_identical(audit$selected_candidate$win_rate, NaN)
  expect_identical(audit$candidate_summary[[2L]]$win_rate, NA_real_)
  expect_identical(audit$selected_candidate$provenance, sweep$provenance[[2L]])
  expect_identical(ledgr::ledgr_run_promotion_context(exp, "selected"), audit)
  expect_identical(run$config$engine$seed, candidate$execution_seed)
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1004)
  direct <- ledgr::ledgr_run(exp, params = list(qty = 1), run_id = "direct")
  on.exit(close(direct), add = TRUE)
  expect_null(ledgr::ledgr_promotion_context(direct))
  expect_null(ledgr::ledgr_run_promotion_context(exp, "direct"))
  # LDG-3454: NULL means no stored audit; it is also what a failed audit write leaves.
  expect_null(ledgr::ledgr_run_info(snapshot, "direct")$promotion_context)
  # The bounded print reads the value only: run, source, time, note, the
  # selection and its settings, scores, the identity check and the full record.
  withr::local_options(width = 80)
  printed <- capture.output(shown <- withVisible(print(audit)))
  expect_false(shown$visible)
  expect_identical(shown$value, audit)
  expect_length(printed, 11L)
  expect_true(all(nchar(printed, type = "width") <= 80L))
  expect_identical(printed[-c(4L, 9L)], c(
    "ledgr promotion context",
    "Run:        selected",
    "Source:     sweep audit (exploratory)",
    "Note:       chosen from reversed rows",
    "Selected:   two, member 1 of 2",
    "Strategy:   {qty=2}",
    "Features:   {}",
    "Identity:   all 6 recorded identities match",
    "Full record: unclass(x); every member in x$candidate_summary."))
  expect_match(printed[[4L]], "^Promoted:   \\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}:\\d{2} UTC$")
  # Two shares earn 4 on 1000: total return +0.4%.
  expect_match(printed[[9L]], "^Scores:     sweep sharpe_ratio \\S+, total_return \\+0\\.4%$")
  # LDG-3377. Repeating the selection must preserve even the first timestamp.
  again <- ledgr::ledgr_promote(exp, candidate, run_id = "selected", note = "chosen from reversed rows")
  on.exit(close(again), add = TRUE)
  expect_identical(ledgr::ledgr_promotion_context(again), audit)
  other <- candidate
  other$selection_view$win_rate[2] <- NaN
  expect_error(ledgr::ledgr_promote(exp, other, run_id = "selected", note = "chosen from reversed rows"),
               class = "ledgr_selection_conflict")
  expect_error(ledgr::ledgr_promote(exp, candidate, run_id = "selected", note = "second story"),
    class = "ledgr_selection_conflict")
  expect_error(ledgr::ledgr_promote(exp, candidate, run_id = "direct"), class = "ledgr_selection_conflict")
  expect_identical(ledgr::ledgr_promotion_context(run), audit)
  expect_null(ledgr::ledgr_promotion_context(direct))
})

# LDG-3454: The by-ID reader returned audit results without resolving the run's snapshot.
test_that("the by-ID promotion reader resolves owners in the experiment snapshot", {
  path <- tempfile(fileext = ".duckdb")
  bars <- constant_bars(list(AAA = c(10, 10, 12)))
  one <- ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "one")
  on.exit(ledgr::ledgr_snapshot_close(one), add = TRUE)
  two <- ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "two")
  on.exit(ledgr::ledgr_snapshot_close(two), add = TRUE)
  experiment <- function(snapshot) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  }
  exp <- experiment(one)
  owner <- experiment(two)
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(owner, data.frame(row.names = 1)))
  run <- ledgr::ledgr_promote(owner, candidate, "owned")
  on.exit(close(run), add = TRUE)
  audit <- ledgr::ledgr_promotion_context(run)
  expect_s3_class(audit, "ledgr_promotion_context")
  expect_identical(ledgr::ledgr_run_info(two, "owned")$promotion_context, audit)
  expect_identical(ledgr::ledgr_run_promotion_context(owner, "owned"), audit)
  ledgr::ledgr_run_archive(two, "owned")
  expect_identical(ledgr::ledgr_run_promotion_context(owner, "owned"), audit)

  con <- ledgr:::get_connection(two)
  DBI::dbExecute(con, "INSERT INTO run_promotion_context
    SELECT * REPLACE ('orphan' AS run_id) FROM run_promotion_context WHERE run_id = 'owned'")
  expect_error(ledgr::ledgr_run_promotion_context(exp, "unknown"), class = "ledgr_run_not_found")
  expect_error(ledgr::ledgr_run_promotion_context(exp, "owned"), class = "ledgr_run_not_found")
  expect_error(ledgr::ledgr_run_promotion_context(owner, "orphan"), class = "ledgr_run_not_found")
})

# LDG-3454: Resolving the audit owner must preserve valid-owner audit refusals.
test_that("all promotion readers refuse incompatible versions and malformed bindings", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, data.frame(row.names = 1)))
  run <- ledgr::ledgr_promote(exp, candidate, "selected")
  on.exit(close(run), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  version <- DBI::dbGetQuery(con, "SELECT promotion_context_version FROM run_promotion_context")$promotion_context_version

  DBI::dbExecute(con, "UPDATE run_promotion_context SET promotion_context_version = 'incompatible'")
  expect_error(ledgr::ledgr_promotion_context(run), class = "ledgr_invalid_store")
  expect_error(ledgr::ledgr_run_promotion_context(exp, "selected"), class = "ledgr_invalid_store")
  expect_error(ledgr::ledgr_run_info(snapshot, "selected"), class = "ledgr_invalid_store")

  DBI::dbExecute(con, "UPDATE run_promotion_context SET promotion_context_version = ?, source_binding = 'invalid'",
    params = list(version))
  expect_error(ledgr::ledgr_promotion_context(run), class = "ledgr_parameter_evidence_invalid")
  expect_error(ledgr::ledgr_run_promotion_context(exp, "selected"), class = "ledgr_parameter_evidence_invalid")
  expect_error(ledgr::ledgr_run_info(snapshot, "selected"), class = "ledgr_parameter_evidence_invalid")
})

# LDG-3454: Full run verification would block an intact audit on unrelated run damage.
test_that("the by-ID promotion reader reads an intact audit despite unrelated run damage", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, data.frame(row.names = 1)))
  run <- ledgr::ledgr_promote(exp, candidate, "selected")
  on.exit(close(run), add = TRUE)
  audit <- ledgr::ledgr_promotion_context(run)
  expect_s3_class(audit, "ledgr_promotion_context")
  DBI::dbExecute(ledgr:::get_connection(snapshot),
    "UPDATE runs SET feature_set_hash = 'invalid' WHERE run_id = 'selected'")

  expect_identical(ledgr::ledgr_run_promotion_context(exp, "selected"), audit)
  expect_error(ledgr::ledgr_run_info(snapshot, "selected"), class = "ledgr_invalid_run")
})

# LDG-3445. A previously selected object is mutable, including on an equal retry.
test_that("promotion rechecks the supplied choice and alternatives before any run or audit change", {
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    signalCondition(structure(list(), class = c("strategy_called", "condition")))
    c(AAA = params$qty)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  x <- ledgr::ledgr_sweep(exp, data.frame(qty = 1:2))
  pick <- ledgr::ledgr_candidate(x)
  bt <- ledgr::ledgr_promote(exp, pick, "original")
  on.exit(close(bt), add = TRUE)
  audit <- ledgr::ledgr_promotion_context(bt)
  expect_identical(audit$selected_candidate$error_class, NA_character_)
  expect_identical(audit$selected_candidate$error_msg, NA_character_)
  before <- ledgr::ledgr_run_list(s)
  called <- FALSE
  withCallingHandlers({
    for (damage in c("status", "complete", "row", "missing", "ambiguous", "error", "bounds", "tag")) {
      bad <- pick
      if (damage == "status") bad$status <- NULL
      if (damage == "complete") {
        bad$row$complete_performance <- bad$selection_view$complete_performance[1] <- FALSE
      }
      if (damage == "row") bad$row$last_executed_ts_utc[1] <- NA
      if (damage == "missing") bad$row$error_msg <- bad$selection_view$error_msg <- NULL
      if (damage == "ambiguous") names(bad)[names(bad) == "warnings"] <- "status"
      if (damage == "error") bad$selection_view$error_msg[2] <- "fault"
      if (damage == "bounds") bad$selection_view$achieved_end_utc[2] <- NA
      if (damage == "tag") bad$sweep_meta$evaluation_scope <- "walk_forward"
      for (id in c("original", "unregistered")) {
        expect_error(ledgr::ledgr_promote(exp, bad, id), class = "ledgr_invalid_sweep_candidate_input",
          info = damage)
      }
    }
  }, strategy_called = function(e) called <<- TRUE)
  expect_false(called)
  expect_identical(ledgr::ledgr_run_list(s), before)
  expect_identical(ledgr::ledgr_promotion_context(bt), audit)
})

# LDG-3448. An alternative's numeric rates escaped validation even when
# its compact summary binding was intact and the selected member was valid.
test_that("promotion admits omitted rates and rejects stale alternatives before reuse or execution", {
  s <- availability_snapshot(list(A = 10:13, B = c(10, 10, NA, NA)))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    signalCondition(structure(list(), class = c("strategy_called", "condition")))
    if (params$b) c(A = 0, B = 1) else c(A = 1, B = 0)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  view <- as.data.frame(ledgr::ledgr_sweep(exp, data.frame(b = c(FALSE, TRUE))))
  expect_identical(view$status, c("DONE", "INCOMPLETE"))
  choose <- function(rows) suppressMessages(ledgr::ledgr_candidate(rows, 1L))
  full <- choose(view)
  view$volatility <- NULL
  pick <- choose(view)
  expect_null(pick$sweep_meta)
  run <- ledgr::ledgr_promote(exp, pick, "winner")
  on.exit(close(run), add = TRUE)
  audit <- ledgr::ledgr_promotion_context(run)
  alternative <- audit$candidate_summary[[2]]
  expect_identical(alternative$status, "INCOMPLETE")
  expect_false("volatility" %in% names(alternative))
  expect_identical(alternative$sharpe_ratio, NA_real_)
  before <- ledgr::ledgr_run_list(s)
  called <- FALSE
  withCallingHandlers({
    # A legitimate omission changes the compact audit and keeps the same draw.
    other <- view
    other$total_return <- NULL
    expect_identical(ledgr::ledgr_candidate_reproduction_key(choose(other)),
      ledgr::ledgr_candidate_reproduction_key(pick))
    expect_error(ledgr::ledgr_promote(exp, choose(other), "winner"), class = "ledgr_selection_conflict")
    stale <- c(annualized_return = 0, volatility = Inf, sharpe_ratio = NaN)
    for (field in names(stale)) {
      bad <- if (field == "volatility") full else pick
      bad$selection_view[[field]][2] <- stale[[field]]
      expect_error(choose(bad$selection_view), class = "ledgr_invalid_sweep_candidate_input", info = field)
      for (id in c(field, "winner")) {
        result <- tryCatch(close(ledgr::ledgr_promote(exp, bad, id)), error = identity)
        expect_s3_class(result, "ledgr_invalid_sweep_candidate_input")
      }
    }
    again <- ledgr::ledgr_promote(exp, pick, "winner")
    on.exit(close(again), add = TRUE)
    expect_identical(ledgr::ledgr_promotion_context(again), audit)
  }, strategy_called = function(e) called <<- TRUE)
  expect_false(called)
  expect_identical(ledgr::ledgr_run_list(s), before)
  expect_identical(ledgr::ledgr_run_promotion_context(exp, "winner"), audit)

  # Change only a native column, first a declared rate on the stopped
  # alternative, then an undeclared rate on the completed member.
  con <- ledgr:::get_connection(s)
  for (damage in c("annualized_return = 0 WHERE member = 2",
                   "sharpe_ratio = 'NaN'::DOUBLE WHERE member = 2",
                   "volatility = 'Infinity'::DOUBLE WHERE member = 1")) {
    sql <- paste("UPDATE run_promotion_members SET", damage, "AND run_id = 'winner'")
    expect_identical(DBI::dbExecute(con, sql), 1)
    invalid <- "ledgr_parameter_evidence_invalid"
    expect_error(ledgr::ledgr_promotion_context(run), class = invalid, info = damage)
    expect_error(ledgr::ledgr_run_promotion_context(exp, "winner"), class = invalid, info = damage)
    expect_error(ledgr::ledgr_run_info(s, "winner"), class = invalid, info = damage)
    retry <- tryCatch(close(ledgr::ledgr_promote(exp, pick, "winner")), error = identity)
    expect_s3_class(retry, invalid)
    DBI::dbExecute(con, "UPDATE run_promotion_members SET annualized_return = NULL, sharpe_ratio = NULL
      WHERE member = 2 AND run_id = 'winner'")
    DBI::dbExecute(con, "UPDATE run_promotion_members SET volatility = NULL WHERE member = 1 AND run_id = 'winner'")
    expect_identical(ledgr::ledgr_promotion_context(run), audit)
  }
})

test_that("the promotion print bounds physical lines and keeps the start and end of long identifiers", {
  # A forty-line note, a 100-character run ID and a 60-character label.
  run_id <- paste0("run-", strrep("R", 92L), "-end")
  label <- paste0("label-", strrep("L", 50L), "-tail")
  context <- structure(list(run_id = run_id, source = "ledgr_promote",
    promoted_at_utc = as.POSIXct("2020-01-01", tz = "UTC"), note = paste(rep("x", 40L), collapse = "\n"),
    selected_position = 1L,
    selected_candidate = list(candidate_id = label, params = list(qty = 1), feature_params = list(),
                              provenance = list(evaluation_scope = "exploratory")),
    source_sweep = list(sweep_id = "s", evaluation_scope = "exploratory"), candidate_summary = list(list()),
    identity_check = list(candidate = list(), mismatched = character(), not_recorded = character(),
                          strategy_differences = character())), class = c("ledgr_promotion_context", "list"))
  withr::local_options(width = 80)
  shown <- capture.output(print(context))
  expect_lte(length(shown), 13L)
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_identical(shown[5:7], c("Note:       x", "            x", "            x ..."))
  expect_match(shown[[2L]], "^Run:        run-RRR+\\.\\.\\.R+-end$")
  expect_match(shown[[8L]], "^Selected:   label-LL+\\.\\.\\.L+-tail, member 1 of 1$")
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
  expect_true("Identity:   differs in opening_hash" %in% capture.output(print(audit)))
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
      expect_equal(DBI::dbGetQuery(conn, "SELECT count(*) n FROM run_promotion_members")$n, 1)
      expect_equal(DBI::dbGetQuery(conn, "SELECT count(*) n FROM parameter_nodes WHERE owner_kind='promotion'")$n, 2)
      stop("audit write failed")
    }
    execute(conn, statement, ...)
  }, .package = "DBI")
  run <- NULL
  expect_warning(run <- ledgr::ledgr_promote(exp, candidate, run_id = "audit-failure"),
    class = "ledgr_promotion_context_write_failed")
  on.exit(close(run), add = TRUE)
  expect_true(reached)
  db <- ledgr:::get_connection(snapshot)
  for (table in c("parameter_nodes", "parameter_owners")) {
    expect_equal(DBI::dbGetQuery(db, paste("SELECT count(*) n FROM", table, "WHERE owner_kind='promotion'"))$n, 0)
  }
  expect_equal(DBI::dbGetQuery(db, "SELECT count(*) n FROM run_promotion_members")$n, 0)
  expect_equal(DBI::dbGetQuery(db, "SELECT count(*) n FROM parameter_nodes
    WHERE owner_kind='promotion_record'")$n, 0)
  expect_identical(ledgr::ledgr_run_info(snapshot, "audit-failure")$params, list())
  expect_identical(ledgr::ledgr_run_info(snapshot, "audit-failure")$status, "DONE")
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1002)
  expect_null(ledgr::ledgr_promotion_context(run))
  # LDG-3454: the by-ID readers report the same absent audit as for a direct run.
  expect_null(ledgr::ledgr_run_promotion_context(exp, "audit-failure"))
  expect_null(ledgr::ledgr_run_info(snapshot, "audit-failure")$promotion_context)
  expect_error(ledgr::ledgr_promote(exp, candidate, run_id = "audit-failure"), class = "ledgr_selection_conflict")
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
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_no_warning(run <- ledgr::ledgr_promote(do.call(ledgr::ledgr_experiment, base), ledgr::ledgr_candidate(wf, 1L),
    run_id = "walk-forward"))
  on.exit(close(run), add = TRUE)
  context <- ledgr::ledgr_promotion_context(run)
  expect_identical(context$selected_candidate$provenance, ledgr::ledgr_candidate(wf, 1L)$provenance)
  check <- context$identity_check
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

test_that("a selection supplies inputs while the experiment supplies the signal quantities", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(qty) {
    ledgr::ledgr_experiment(snapshot,
      ledgr::ledgr_signal_strategy(function(ctx) "LONG", long_qty = qty),
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  }
  a <- make(1)
  b <- make(2)
  sw <- ledgr::ledgr_sweep(a, data.frame(row.names = 1), seed = 42L)
  plain <- as.data.frame(sw)
  attributes(plain) <- attributes(plain)[c("names", "row.names", "class")]
  ledgr::ledgr_sweep_save(sw, snapshot, "signals")
  views <- list(memory = sw, detached = plain, saved = ledgr::ledgr_sweep_open(snapshot, "signals"))
  for (id in names(views)) {
    picked <- suppressMessages(ledgr::ledgr_candidate(views[[id]], 1L))
    if (id == "detached") expect_null(picked$sweep_meta)
    bt <- NULL
    expect_warning(bt <- ledgr::ledgr_promote(b, picked, id), "long_qty",
      class = "ledgr_promote_identity_mismatch")
    on.exit(close(bt), add = TRUE)
    check <- ledgr::ledgr_promotion_context(bt)$identity_check
    expect_identical(check$strategy_differences, "long_qty")
    expect_identical(check$selected_strategy$digest, attr(sw, "strategy_hash"))
    expect_identical(check$executed_strategy$digest, ledgr::ledgr_run_strategy(snapshot, id)$strategy_identity)
    expect_identical(bt$config$engine$seed, picked$execution_seed)
    expect_identical(ledgr::ledgr_results(bt, "fills")$qty, 2)
    expect_identical(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 1004)
    close(bt)
  }
})

# LDG-3380. The DONE fast return accepted an equal audit with a broken completion.
test_that("only a genuinely unfinished run can acquire its first selection on restart", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sw <- ledgr::ledgr_sweep(exp, data.frame(qty = c(1, 2)), seed = 9L)
  picked <- ledgr::ledgr_candidate(sw, 1L)
  close(ledgr::ledgr_run(exp, params = picked$params, seed = picked$execution_seed, run_id = "interrupted"))
  con <- ledgr:::get_connection(snapshot)
  promote <- function(candidate = picked) ledgr::ledgr_promote(exp, candidate, "interrupted")
  for (state in c("DONE", "RUNNING", "FAILED")) {
    DBI::dbExecute(con, "UPDATE runs SET status = ?", params = list(state))
    expect_error(promote(), class = "ledgr_selection_conflict")
    expect_null(ledgr::ledgr_run_promotion_context(exp, "interrupted"))
  }
  DBI::dbExecute(con, "DELETE FROM run_completion")
  expect_error(promote(ledgr::ledgr_candidate(sw, 2L)), class = "ledgr_run_hash_mismatch")
  expect_null(ledgr::ledgr_run_promotion_context(exp, "interrupted"))
  bt <- promote()
  on.exit(close(bt), add = TRUE)
  audit <- ledgr::ledgr_promotion_context(bt)
  expect_identical(audit$selected_candidate$candidate_id, picked$candidate_id)
  expect_identical(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 1002)
  # Same selected row and economics, different selection view.
  other <- ledgr::ledgr_candidate(sw[2:1, ], 2L)
  expect_error(promote(other), class = "ledgr_selection_conflict")
  DBI::dbExecute(con, "UPDATE run_completion SET complete_performance = FALSE")
  expect_error(promote(), class = "ledgr_run_terminal_evidence_invalid")
  DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED'")
  expect_error(promote(other), class = "ledgr_selection_conflict")
  DBI::dbExecute(con, "DELETE FROM run_completion")
  expect_error(promote(), class = "ledgr_selection_conflict")
  expect_identical(ledgr::ledgr_promotion_context(bt), audit)
})

test_that("a real interrupted promotion retries with its original inputs and checks the audit on reuse", {
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (!is.null(findRestart("ledgr.test.promotion_interrupt"))) rlang::interrupt()
    c(AAA = params$qty)
  }
  make <- function(day) {
    ledgr::ledgr_experiment(snapshot, strategy,
      schedule = ledgr::ledgr_schedule_dates(as.Date(day)), opening = ledgr::ledgr_opening(1000),
      cost_model = ledgr::ledgr_cost_zero())
  }
  a <- make("2021-01-04")
  b <- make("2021-01-05")
  sw <- ledgr::ledgr_sweep(a, data.frame(qty = 2), seed = 41L)
  selected <- ledgr::ledgr_candidate(sw)
  withRestarts({
    got <- tryCatch(ledgr::ledgr_promote(b, selected, "retry"), interrupt = identity)
    expect_s3_class(got, "interrupt")
  }, ledgr.test.promotion_interrupt = identity)
  expect_identical(ledgr::ledgr_run_info(snapshot, "retry")$status, "FAILED")
  expect_null(ledgr::ledgr_run_promotion_context(b, "retry"))
  bt <- NULL
  expect_warning(bt <- ledgr::ledgr_promote(b, selected, "retry"), "schedule_hash",
    class = "ledgr_promote_identity_mismatch")
  on.exit(close(bt), add = TRUE)
  audit <- ledgr::ledgr_promotion_context(bt)
  expect_identical(audit$identity_check$mismatched, "schedule_hash")
  expect_identical(ledgr::ledgr_results(bt, "fills")$price, 12)
  expect_identical(ledgr::ledgr_results(bt, "fills")$qty, 2)
  expect_warning(close(ledgr::ledgr_promote(b, selected, "retry")), class = "ledgr_promote_identity_mismatch")
  expect_identical(ledgr::ledgr_promotion_context(bt), audit)
  ledgr::ledgr_sweep_save(sw, snapshot, "different-source")
  other <- ledgr::ledgr_candidate(ledgr::ledgr_sweep_open(snapshot, "different-source"))
  expect_error(ledgr::ledgr_promote(b, other, "retry"), class = "ledgr_selection_conflict")
  expect_identical(ledgr::ledgr_promotion_context(bt), audit)
})
