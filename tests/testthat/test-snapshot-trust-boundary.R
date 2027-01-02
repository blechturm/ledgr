# The snapshot trust boundary in front of the fold core: runs, sweeps and
# walk-forward sessions ensure a verified sealed snapshot before any fold work.
# contracts.md#contract-execution-snapshot-trust
#
# Independent reference: the pin's recorded refusal of a changed snapshot
# (fixtures/fold-entry/refusals.csv, snapshot_tampered; PROVENANCE.md there).

# Raises BBB's first close by one in the store at `path`, through a raw
# connection, after sealing.
tamper <- function(path) {
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, paste("UPDATE snapshot_bars SET close = close + 1",
                            "WHERE instrument_id = 'BBB' AND ts_utc = (SELECT MIN(ts_utc) FROM snapshot_bars)"))
}
trust_bars <- function() constant_bars(list(AAA = c(10, 11, 12), BBB = c(20, 21, 22)))

test_that("a sealed snapshot changed after sealing is refused with the recorded condition before any run row", {
  sealed <- tempfile(fileext = ".duckdb")
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(trust_bars(), db_path = sealed, snapshot_id = "trust"))
  # A copy this process has never verified, changed before its first use.
  path <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(sealed, path))
  tamper(path)
  ran <- FALSE
  refused <- tryCatch({
    snapshot <- ledgr::ledgr_snapshot_open(path, "trust")
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 1000),
                                   cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, run_id = "tampered"))
    ran <- TRUE
  }, error = identity)
  pin <- fixture_table("fold-entry", "refusals.csv")
  expect_identical(c(paste(class(refused), collapse = "/"), conditionMessage(refused)),
                   unlist(pin[pin$id == "snapshot_tampered", c("class", "message")], use.names = FALSE))
  expect_false(ran)
  expect_equal(store_rows(path, "SELECT COUNT(*) AS n FROM runs")$n, 0, tolerance = 0)
})

test_that("without a verified entry in the process, a run, a sweep and a walk-forward recompute the root and refuse a changed snapshot", {
  snapshot <- ledgr::ledgr_snapshot_from_df(trust_bars(), db_path = tempfile(fileext = ".duckdb"), snapshot_id = "trust")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env()
  calls$n <- 0L
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(),
        class = c("strategy_called", "condition")))
      ctx$flat()
    }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
    # The store changes after the experiment was built on the verified
    # snapshot; the process's verified entries are cleared, as in a new process.
    tamper(snapshot$db_path)
    ledgr:::ledgr_snapshot_verified_reset()
    expect_error(ledgr::ledgr_run(exp, run_id = "after-change"), "stored snapshot_hash does not match recomputed hash",
                 fixed = TRUE, class = "LEDGR_SNAPSHOT_CORRUPTED")
    expect_error(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list()))),
                 "stored snapshot_hash does not match recomputed hash", fixed = TRUE, class = "LEDGR_SNAPSHOT_CORRUPTED")
    folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-01T23:59:59Z", "2020-01-02",
      "2020-01-03", fold_seq = 1L)), constructor = list(type_id = "explicit"))
    expect_error(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return")),
                 "stored snapshot_hash does not match recomputed hash", fixed = TRUE, class = "LEDGR_SNAPSHOT_CORRUPTED")
    # None reached the strategy, and no run or walk-forward row was written.
    expect_identical(calls$n, 0L)
    for (table in c("runs", "walk_forward_sessions", "walk_forward_folds")) {
      expect_equal(store_rows(snapshot$db_path, paste("SELECT COUNT(*) AS n FROM", table))$n, 0, tolerance = 0)
    }
  }, strategy_called = function(event) {
    calls$n <- calls$n + 1L })
})
