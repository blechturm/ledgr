source("audit-common.R")
load_fixtures("fills-and-sweep-restoration")
review_fixture <- "a review choice preserves the full ordered population and its promotion audit"

check("63.36", fixture(review_fixture, "for (source in", quote({
  for (input in list(sweep, reopened, plain)) {
    review <- ledgr_sweep_review(input, key(candidate_row), n = 1L)
    eq(review$ranked$candidate_row, c(3L, 1L, 2L))
    id <- input$candidate_id[1L]
    ranked <- suppressMessages(ledgr_candidate(review$ranked, 2L))
    eq(ranked$candidate_id, id)
    if (arm == "red63") {
      refuses(ledgr_candidate(review, 2), "ledgr_invalid_sweep_candidate_input")
      refuses(ledgr_candidate(review, id), "ledgr_invalid_sweep_candidate_input")
    } else {
      expect_identical(suppressMessages(ledgr_candidate(review, 2)), ranked)
      expect_identical(suppressMessages(ledgr_candidate(review, id)),
                       suppressMessages(ledgr_candidate(review$ranked, id)))
    }
  }
})))

if (arm == "candidate") check("63.10", fixture(review_fixture, "for (source in", quote({
  other_exp <- experiment(s, function(ctx, params) c(A = 1, B = 0))
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-07T23:59:59Z", "3 days", "3 days")
  other <- ledgr_walk_forward(other_exp, data.frame(row.names = 1), folds,
                              ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(other$test_runs), add = TRUE)
  nonempty(other$scores, other$folds, ledgr_results(other$test_runs[[1]], "fills"))
  con <- ledgr:::get_connection(s)
  publication <- function() walk_publication_rows(con, other$session_id)
  unrelated <- setdiff(names(publication()), c("runs", "run_completion"))
  read <- function() list(session = publication(), snapshot = native(con, sweep_tables))
  first <- read()
  nonempty(first$session$walk_forward_sessions, first$snapshot$snapshots, first$snapshot$sweeps)
  review <- ledgr_sweep_review(reopened, key(candidate_row), n = 1L)
  id <- review$ranked$candidate_id[1]
  by_rank <- suppressMessages(ledgr_candidate(review$ranked, 1L))
  eq(read(), first)
  audit <- promote(by_rank, "review-audit")
  run <- ledgr_run_open(s, "review-audit")
  nonempty(ledgr_results(run, "fills"))
  close(run)
  before <- read()
  eq(before$session[unrelated], first$session[unrelated])
  eq(before$snapshot[setdiff(sweep_tables, c("parameter_owners", "parameter_nodes"))],
     first$snapshot[setdiff(sweep_tables, c("parameter_owners", "parameter_nodes"))])
  withCallingHandlers({
    for (selector in list(1L, id)) {
      choice <- suppressMessages(ledgr_candidate(review, selector))
      eq(choice, by_rank)
      eq(promote(choice, "review-audit"), audit)
      eq(read(), before)
    }
    original <- suppressMessages(ledgr_candidate(reopened, id))
    refuses(promote(original, "review-audit"), "ledgr_selection_conflict")
  }, strategy_called = function(e) stop("Retry executed strategy"))
  eq(read(), before)
  eq(ledgr_run_promotion_context(exp, "review-audit"), audit)
  close_walk_test_runs(other$test_runs)
  ledgr_snapshot_close(s)
  eq(store_rows(s$db_path, "SELECT * FROM snapshots ORDER BY ALL"), first$snapshot$snapshots)
  eq(store_rows(s$db_path, "SELECT * FROM walk_forward_sessions ORDER BY ALL"),
     first$session$walk_forward_sessions)
})))
finish()
