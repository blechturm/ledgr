# contracts.md#contract-verification-terminal-and-snapshot-gates
# Eight terminal scenarios retained as ordinary value/refusal tests.
# Independent reference: literal holdings, closes and policy arithmetic.
# Snapshot entry guards and rule-4 roots are owned by their snapshot topics.

test_that("settlement evidence pre-empts modeled loss and a refused settlement blocks the lifetime path", {
  at <- ledgr::ledgr_utc("2020-01-03T16:00:00Z")
  acquisition <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "acquired",
    subtype = "cash_acquisition", parent_instrument_id = "AAA", entitlement_time = at, effective_time = at,
    knowledge_time = at - 86400, complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_validated = FALSE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE,
    source = "test"))
  snapshot <- session_snapshot(list(AAA = c(10, 10, 9, 9)),
    extra_facts = list(acquisition, terminal_lifetime(label = "acquired")))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (refuse in c(FALSE, TRUE)) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_zero(), corporate_action_policy = ledgr::ledgr_corporate_actions(
        held_terminal_position = c(acquired = "write_off", default = if (refuse) "refuse" else "write_off")))
    bt <- ledgr::ledgr_run(exp, run_id = if (refuse) "refused" else "settled")
    on.exit(close(bt), add = TRUE)
    info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    dispositions <- ledger[ledger$event_type == "DISPOSITION", ]
    if (refuse) {
      expect_identical(info$status, "INCOMPLETE")
      expect_identical(info$stop_reason, "terminal_settlement_unsupported")
      expect_identical(nrow(dispositions), 0L)
    } else {
      expect_identical(info$status, "DONE")
      expect_identical(dispositions$source, "corporate_action_disposition")
      expect_identical(dispositions$price, 9)
      expect_identical(dispositions$disposition_basis, "evidence")
      expect_identical(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 118)
    }
    close(bt)
  }
})

test_that("default, exact-label, haircut, write-off and strict refusal change terminal economics and identity", {
  snapshot <- session_snapshot(list(AAA = c(10, 10, 10, 10)), extra_facts = list(terminal_lifetime()))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  policies <- list(ledgr::ledgr_corporate_actions_research(),
    ledgr::ledgr_corporate_actions(held_terminal_position = c(bankruptcy = "write_off", default = "last_mark")),
    ledgr::ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 0.25),
    ledgr::ledgr_corporate_actions(held_terminal_position = "write_off"), ledgr::ledgr_corporate_actions_strict())
  prices <- c(10, 0, 7.5, 0, NA_real_)
  hashes <- character()
  for (i in seq_along(policies)) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_zero(), corporate_action_policy = policies[[i]])
    bt <- ledgr::ledgr_run(exp, run_id = paste0("choice", i))
    on.exit(close(bt), add = TRUE)
    info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
    hashes <- c(hashes, info$config_hash)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    d <- ledger[ledger$event_type == "DISPOSITION", ]
    if (i == 5L) {
      expect_identical(info$status, "INCOMPLETE")
      expect_identical(info$stop_reason, "terminal_settlement_unsupported")
      expect_identical(nrow(d), 0L)
    } else {
      expect_identical(info$status, "DONE")
      expect_identical(d$price, prices[[i]])
      expect_identical(d$cash_delta, 2 * prices[[i]])
      expect_identical(d$position_delta, -2)
      expect_identical(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 100 + 2 * prices[[i]])
    }
    close(bt)
  }
  expect_identical(length(unique(hashes)), 5L)
})

test_that("an unlabeled terminal and a terminal without a permissible mark stop without a disposition", {
  for (unlabeled in c(TRUE, FALSE)) {
    snapshot <- session_snapshot(list(AAA = c(10, 10, NA, NA), CLOCK = rep(1, 4)),
      extra_facts = list(terminal_lifetime(label = if (unlabeled) NA_character_ else "bankruptcy")))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "stop")
    on.exit(close(bt), add = TRUE)
    info <- ledgr::ledgr_run_info(snapshot, "stop")
    expect_identical(info$status, "INCOMPLETE")
    expect_identical(info$stop_reason, if (unlabeled) "terminal_settlement_unsupported" else "terminal_mark_unavailable")
    expect_false(any(ledgr::ledgr_results(bt, "ledger")$event_type == "DISPOSITION"))
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120))
    close(bt)
    ledgr::ledgr_snapshot_close(snapshot)
  }
})

test_that("freeze and resumption transfer no cash and a one-shot zero target never queues an exit", {
  snapshot <- session_snapshot(list(AAA = c(10, NA, NA, NA, 12, 12), CLOCK = rep(1, 6)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-03T16:00:00Z") target[["AAA"]] <- 0
    target
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy,
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "one-shot")
  on.exit(close(bt), add = TRUE)
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_identical(equity$cash, rep(100, 6))
  expect_identical(equity$equity, c(120, 120, 120, 120, 124, 124))
  expect_identical(nrow(ledgr::ledgr_results(bt, "fills")), 0L)
  availability <- as.data.frame(ledgr::ledgr_results(bt, "availability"))
  aaa <- availability[availability$instrument_id == "AAA", ]
  expect_true(any(aaa$mark_source == "frozen_close"))
  expect_identical(tail(aaa$mark_source, 1), "current_close")
})

test_that("a frozen holding remains visible and the rebalance reserves its exposure once", {
  snapshot <- session_snapshot(list(AAA = c(10, NA, NA, NA), BBB = rep(20, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (ctx$ts_utc != "2020-01-03T16:00:00Z") return(ctx$hold())
    if (!ctx$held[["AAA"]] || ctx$buyable[["AAA"]] || ctx$holding_value[["AAA"]] != 20) stop("frozen context lost")
    ledgr::ledgr_target_rebalance(ctx, c(BBB = 1), capital_base = "remaining_equity")
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy,
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "reserved")
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$instrument_id, "BBB")
  expect_identical(fills$qty, 5)
  expect_identical(tail(ledgr::ledgr_results(bt, "equity")$cash, 1), 0)
})

test_that("a terminal while frozen uses the declared fallback and an explicit choice takes precedence", {
  snapshot <- session_snapshot(list(AAA = c(10, NA, NA, NA, NA), CLOCK = rep(1, 5)),
    extra_facts = list(terminal_lifetime(day = 4L)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  policies <- list(ledgr::ledgr_corporate_actions_research(),
    ledgr::ledgr_corporate_actions(frozen_terminal_position = "last_mark"),
    ledgr::ledgr_corporate_actions(held_terminal_position = c(bankruptcy = "last_mark", default = "last_permissible")))
  for (i in seq_along(policies)) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero(),
      corporate_action_policy = policies[[i]])
    bt <- ledgr::ledgr_run(exp, run_id = paste0("frozen", i))
    on.exit(close(bt), add = TRUE)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    d <- ledger[ledger$event_type == "DISPOSITION", ]
    expect_identical(d$price, if (i == 1L) 0 else 10)
    expect_identical(d$disposition_basis, if (i == 3L) "label" else "frozen_fallback")
    close(bt)
  }
})

test_that("memory, durable reopen and restart agree across freeze and resumption", {
  snapshot <- session_snapshot(list(AAA = c(10, NA, NA, 12, 12), BBB = c(5, NA, NA, NA, NA), CLOCK = rep(1, 5)),
    extra_facts = list(terminal_lifetime(id = "BBB", day = 4L)))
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

test_that("mixed sweep counts stay visible while return panels reject incomplete and failed candidates", {
  snapshot <- session_snapshot(list(AAA = c(10, 10, NA, NA), CLOCK = c(1, 2, 1, 2)),
    extra_facts = list(terminal_lifetime()))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (params$mode == "fail") stop("candidate failed")
    targets <- ctx$hold()
    if (params$mode == "incomplete" && ctx$ts_utc == "2020-01-01T16:00:00Z") targets[["AAA"]] <- 1
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero(), corporate_action_policy = ledgr::ledgr_corporate_actions_strict())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(done = list(strategy = list(mode = "done")),
    incomplete = list(strategy = list(mode = "incomplete")), failed = list(strategy = list(mode = "fail"))),
    retain = ledgr::ledgr_sweep_retention("completed"))
  expect_identical(as.character(sweep$status), c("DONE", "INCOMPLETE", "FAILED"))
  expect_output(print(sweep), "3 candidates attempted: 1 done, 1 incomplete, 1 failed", fixed = TRUE)
  expect_error(ledgr::ledgr_sweep_returns_panel(sweep, candidates = "incomplete"),
    class = "ledgr_sweep_returns_candidate_not_completed")
  expect_error(ledgr::ledgr_sweep_returns_panel(sweep, candidates = "failed"),
    class = "ledgr_sweep_returns_candidate_not_completed")
  expect_identical(ledgr::ledgr_sweep_returns(sweep, candidates = "done")$candidate_id, rep("done", 4))
})
