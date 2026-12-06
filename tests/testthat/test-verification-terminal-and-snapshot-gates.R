# contracts.md#contract-verification-terminal-and-snapshot-gates
# Independent reference: literal holdings, closes and policy arithmetic.
# Snapshot entry guards and rule-4 roots are owned by their snapshot topics.
# Eight terminal cases and their owning test titles (ordinary tests, no registry):
# 1 Settlement: "scheduled settlement evidence preempts modeled writeoffs and a refused settlement blocks the lifetime path"
# 2 Policies: "terminal labels match exactly and default, haircut, write-off and strict policies change economics and identity"
# 3 Missing label/mark: "unlabeled inactivity and an unavailable terminal mark stop before any terminal transaction"
# 4 Freeze/resume/non-queueing: "stale marks freeze without transactions, resume on a fresh bar and never queue a one-shot exit"
# 5 Reservation: "a frozen holding remains visible and the rebalance reserves its exposure once"
# 6 Frozen terminal: "frozen terminals use fallbacks only for mark-dependent choices and explicit last_mark ignores mark age"
# 7 Memory/reopen/restart: "memory, durable reopen and restart agree across freeze and resumption"
# 8 Diagnostic inputs: "only completed candidates enter return panels trial counts and DSR"

test_that("memory, durable reopen and restart agree across freeze and resumption", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12, 12), BBB = c(5, NA, NA, NA, NA), CLOCK = rep(1, 5)),
    families = list(availability_terminal(ids = "BBB", day = 4L)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2, BBB = 4), cost_basis = c(AAA = 10, BBB = 5)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  clean <- ledgr::ledgr_run(exp, run_id = "clean")
  on.exit(close(clean), add = TRUE)
  append <- ledgr:::ledgr_store_append
  reached <- FALSE
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_run(exp, run_id = "restarted"), "diagnostic transfer failed", fixed = TRUE)
  }, ledgr_store_append = function(con, table, value, ...) {
    if (identical(table, "run_diagnostics")) {
      reached <<- TRUE
      stop("diagnostic transfer failed")
    }
    append(con, table, value, ...)
  }, .package = "ledgr")
  expect_true(reached)
  restarted <- ledgr::ledgr_run(exp, run_id = "restarted")
  on.exit(close(restarted), add = TRUE)
  opened <- ledgr::ledgr_run_open(snapshot, "clean")
  on.exit(close(opened), add = TRUE)
  reference <- run_tables(clean)
  event_columns <- c("ts_utc", "event_type", "instrument_id", "qty", "price", "fee", "cash_delta", "position_delta", "source")
  diagnostic_columns <- setdiff(names(reference$diagnostics), c("run_id", "associated_event_id"))
  disposition <- reference$ledger[reference$ledger$event_type == "DISPOSITION", ]
  expect_identical(disposition$instrument_id, "BBB")
  expect_identical(disposition$price, 0)
  expect_identical(disposition$position_delta, -4)
  for (bt in list(clean, restarted, opened)) {
    tables <- run_tables(bt)
    expect_identical(tables$equity$equity, c(140, 140, 140, 124, 124))
    expect_identical(tables$ledger[event_columns], reference$ledger[event_columns])
    expect_identical(tables$diagnostics[diagnostic_columns], reference$diagnostics[diagnostic_columns])
    expect_identical(ledgr::ledgr_valuation_summary(bt)$valuation_state, "frozen")
    expect_equal(ledgr::ledgr_corporate_action_summary(bt)$terminal_outcomes$quantity, 4, tolerance = 0)
  }
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())),
    retain = ledgr::ledgr_sweep_retention("completed"))
  expect_identical(sweep$final_equity, 124)
  expect_identical(ledgr::ledgr_sweep_returns(sweep)$equity, c(140, 140, 140, 124, 124))
})
