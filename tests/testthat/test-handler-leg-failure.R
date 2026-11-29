# LTB-0569 (LDG-3292 O8; Cut 28 amendment_ws49d (7)): the D3 census case
# "leg-level handler exceptions". The output handler's leg-level methods
# raise during the terminal transfer: write_fill_events of a durable run's
# handler, after its rows were appended to the store inside the run's
# transaction, and record_accounting_fact of a sweep candidate's memory
# handler. The caller gets the original condition, and nothing of the run
# is kept: the durable store holds no event, equity row or completion row
# (the run row records the failure), and the sweep candidate is a FAILED row
# with no retained returns or trades.

leg_failure_fixture <- function() {
  bars <- ledgr_sim_bars(2L, 8L, seed = 3L, start = "2021-01-04", instrument_prefix = "Q")
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"), snapshot_id = "leg_failure")
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    targets[[1L]] <- 5
    targets[[2L]] <- if (ctx$ts_utc >= "2021-01-07") 3 else 0
    targets
  }
  list(snapshot = snapshot, exp = ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1e4),
                                                   cost_model = ledgr_cost_zero()))
}

# A handler factory whose leg method raises a classed condition: on the
# durable handler after the original write and a flush (the rows are in the
# store, inside the transaction), on the memory handler before it.
leg_failure_handler <- function(seen) {
  inner <- ledgr:::ledgr_output_handler
  function(sink, ...) {
    handler <- inner(sink, ...)
    if (inherits(sink, "ledgr_output_sink_duckdb")) {
      write <- handler$write_fill_events
      handler$write_fill_events <- function(...) {
        write(...)
        handler$flush_pulse_events()
        seen$pending <- handler$pending_event_count()
        if (seen$pending > 0L) handler$flush_pending()
        rlang::abort("injected leg failure", class = "ledgr_test_leg_failure")
      }
    }
    if (inherits(sink, "ledgr_output_sink_memory")) {
      handler$record_accounting_fact <- function(...) {
        rlang::abort("injected leg failure", class = "ledgr_test_leg_failure")
      }
    }
    handler
  }
}

# ledgr-test-profile: review
testthat::test_that("[LTB-0569] a raising handler leg method reaches the caller and nothing of the run is kept", {
  fx <- leg_failure_fixture()
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  db_path <- fx$snapshot$db_path
  seen <- new.env(parent = emptyenv())
  seen$pending <- NA_integer_
  testthat::local_mocked_bindings(ledgr_output_handler = leg_failure_handler(seen), .package = "ledgr")

  # A durable run: the original condition, class and message.
  err <- tryCatch(ledgr_run(fx$exp, run_id = "leg-failure"), error = function(e) e)
  testthat::expect_s3_class(err, "ledgr_test_leg_failure")
  testthat::expect_identical(conditionMessage(err), "injected leg failure")
  # the fill rows were flushed to the store before the failure, so keeping
  # nothing below is the transaction's rollback
  testthat::expect_gt(seen$pending, 0L)
  opened <- ledgr_test_open_duckdb(db_path)
  stored <- local({
    on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
    q <- function(sql) DBI::dbGetQuery(opened$con, sql, params = list("leg-failure"))
    list(run = q("SELECT status, error_msg FROM runs WHERE run_id = ?"),
         events = q("SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ?"),
         equity = q("SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = ?"),
         completion = q("SELECT COUNT(*) AS n FROM run_completion WHERE run_id = ?"))
  })
  testthat::expect_identical(stored$run$status, "FAILED")
  testthat::expect_identical(stored$run$error_msg, "injected leg failure")
  testthat::expect_equal(stored$events$n, 0)
  testthat::expect_equal(stored$equity$n, 0)
  testthat::expect_equal(stored$completion$n, 0)

  # A sweep candidate (memory handler): a FAILED row carrying the original
  # condition, and nothing retained for it.
  sw <- ledgr_sweep(fx$exp, ledgr_grid_named(a = list(strategy = list(k = 1L))), seed = 1L,
                    retain = ledgr_sweep_retention(returns = "completed", trades = "closed"))
  rows <- as.data.frame(sw)
  testthat::expect_identical(rows$status, "FAILED")
  testthat::expect_identical(rows$error_class, "ledgr_test_leg_failure")
  testthat::expect_identical(rows$error_msg, "injected leg failure")
  testthat::expect_identical(nrow(as.data.frame(ledgr_sweep_returns(sw))), 0L)
  testthat::expect_identical(nrow(as.data.frame(ledgr_sweep_trades(sw))), 0L)
})
