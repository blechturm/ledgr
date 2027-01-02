# contracts.md#contract-result-reconstruction
# Snapshot-backed reconstruction checked against literal quantities and cash.
# Catalogue reference: fixtures/persistence-current-format/schema-current-golden-rows.csv
# (independent table names, see PROVENANCE.md alongside the fixture).

test_that("public reconstruction rebuilds exact bar-native cash positions P&L and equity", {
  bt <- result_backtest(list(A = c(10, 12, 14)), function(ctx, params) c(A = 2))
  before <- ledgr::ledgr_results(bt, "equity")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  state <- ledgr::ledgr_state_reconstruct(bt$run_id, con)
  expect_true(all(c("positions", "cash", "pnl", "equity_curve") %in% names(state)))
  expect_identical(state$positions$qty, 2)
  expect_identical(state$equity_curve$equity, c(1000, 1000, 1004))
  expect_identical(state$equity_curve$cash, c(1000, 976, 976))
  expect_identical(state$equity_curve$positions_value, c(0, 24, 28))
  expect_identical(state$equity_curve$realized_pnl, c(0, 0, 0))
  expect_identical(state$equity_curve$unrealized_pnl, c(0, 0, 4))
  expect_identical(ledgr::ledgr_state_reconstruct(bt$run_id, con), state)
  # LDG-2983 / LDG-3207: timeline and public held flags follow the ledger.
  times <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2
  timeline <- ledgr:::ledgr_availability_positions_timeline(con, bt$run_id, times)
  expect_identical(unname(timeline$position), matrix(c(0, 2, 2), 1L))
  expect_identical(ledgr::ledgr_results(bt, "availability")$held, c(FALSE, TRUE, TRUE))
  expect_identical(ledgr::ledgr_results(bt, "equity"), before)
  expect_error(ledgr::ledgr_state_reconstruct(bt), "bt\\$run_id, con", class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_state_reconstruct(bt$run_id), "run_id, con", class = "ledgr_invalid_con")
})

test_that("an incomplete close map refuses missing bars before nonfinite values on the same pulse", {
  con <- disposable_connection()
  at <- as.POSIXct("2020-01-01", tz = "UTC")
  for (ids in list("A", c("A", "A"))) {
    DBI::dbWriteTable(con, "snapshot_bars", data.frame(snapshot_id = "bound", instrument_id = ids, ts_utc = at, close = NaN), overwrite = TRUE)
    message <- if (length(ids) == 1L) "Missing bars.close for universe" else "Missing bars.close for some instruments"
    expect_error(ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), at, at, at, "bound"),
      message, fixed = TRUE, class = "ledgr_missing_bars")
  }
  DBI::dbWriteTable(con, "snapshot_bars", data.frame(snapshot_id = "bound", instrument_id = c("A", "B"), ts_utc = at, close = c(NaN, 20)), overwrite = TRUE)
  expect_error(ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), at, at, at, "bound"),
    "bars.close must be finite", fixed = TRUE, class = "ledgr_missing_bars")
})

# LDG-2995 (audit S2-008): an opening fill later than the last valued close
# belongs to fills/ledger but must not leak into the reconstructed prefix.
test_that("fills executed after an incomplete valued prefix stay outside its rebuilt positions and cash", {
  snapshot <- availability_snapshot(list(A = c(10, 11, 12, 13), B = c(20, 21, NA, NA)),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") target[["B"]] <- 1
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["A"]] <- 1
    target
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_run_fills(bt)
  expect_identical(fills$instrument_id, c("B", "A"))
  expect_identical(fills$price, c(21, 12))
  expect_identical(fills$ts_utc, as.POSIXct(c("2020-01-02 09:30:00", "2020-01-03 09:30:00"), tz = "UTC"))
  before <- ledgr::ledgr_results(bt, "equity")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  state <- ledgr::ledgr_state_reconstruct(bt$run_id, con)
  expect_identical(state$positions$qty[match(c("A", "B"), state$positions$instrument_id)], c(0, 1))
  expect_identical(state$equity_curve$cash, c(1000, 979))
  expect_identical(state$equity_curve$equity, c(1000, 1000))
  expect_identical(ledgr::ledgr_results(bt, "equity"), before)
  expect_identical(ledgr::ledgr_run_fills(bt), fills)
})

test_that("invalid recorded fill effects refuse reconstruction before replacing any equity row", {
  bt <- result_backtest(list(A = c(10, 11, 12)), function(ctx, params) c(A = 1))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  before <- DBI::dbGetQuery(con, "SELECT * FROM equity_curve ORDER BY ts_utc")
  DBI::dbExecute(con, "UPDATE ledger_events SET cash_delta = 0 WHERE event_type = 'FILL'")
  expect_error(ledgr::ledgr_state_reconstruct(bt$run_id, con), class = "ledgr_invalid_ledger_meta")
  expect_identical(DBI::dbGetQuery(con, "SELECT * FROM equity_curve ORDER BY ts_utc"), before)
})

test_that("bar-native close maps preserve instrument order and refuse the earliest incomplete pulse", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  times <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2
  bars <- data.frame(instrument_id = c("B", "A", "B", "A", "B", "A"),
    ts_utc = times[c(3, 1, 1, 2, 2, 3)], close = c(23, 10, 20, 11, 21, 12))
  DBI::dbWriteTable(con, "snapshot_bars", rbind(
    transform(bars, snapshot_id = "other", close = 42),
    transform(bars, snapshot_id = "bound")))
  map <- ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), times, times[[1L]], times[[3L]], "bound")
  expect_identical(map, matrix(c(10, 20, 11, 21, 12, 23), 2L, dimnames = list(c("A", "B"), NULL)))
  DBI::dbExecute(con, "DELETE FROM snapshot_bars WHERE snapshot_id = 'bound' AND instrument_id = 'B' AND ts_utc = TIMESTAMP '2020-01-02'")
  DBI::dbExecute(con, "UPDATE snapshot_bars SET close = 'NaN'::DOUBLE WHERE snapshot_id = 'bound' AND ts_utc = TIMESTAMP '2020-01-03'")
  expect_error(ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), times, times[[1L]], times[[3L]], "bound"),
    "2020-01-02T00:00:00Z", class = "ledgr_missing_bars")
  DBI::dbExecute(con, "INSERT INTO snapshot_bars VALUES ('B', TIMESTAMP '2020-01-02', 21, 'bound')")
  expect_error(ledgr:::ledgr_derived_state_dense_close_map(con, "'A','B'", c("A", "B"), times, times[[1L]], times[[3L]], "bound"),
    "2020-01-03T00:00:00Z", class = "ledgr_missing_bars")
})

test_that("declared-session reconstruction uses carried marks and stops at the last valued prefix", {
  snapshot <- availability_snapshot(list(A = c(10, NA, NA, NA), C = c(1, 2, 3, 4)),
    venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(A = 2, C = 1), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2), cost_basis = c(A = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  completion <- summary(bt, what = "completion")
  expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  state <- ledgr::ledgr_state_reconstruct(bt$run_id, con)
  expect_identical(state$equity_curve$equity, c(120, 120))
  expect_identical(state$equity_curve$ts_utc,
    c("2020-01-01T16:00:00Z", "2020-01-02T16:00:00Z"))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120))
  expect_identical(ledgr::ledgr_run_fills(bt)$price, 2)
})

test_that("a caller's catalogue, aliases and temporary tables cannot redirect a run or its reconstruction", {
  path <- tempfile(pattern = "study%{source}", fileext = ".duckdb")
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))),
    snapshot_id = "study", db_path = path)
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "embedded")
  cfg <- bt$config
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  reference <- ledgr::ledgr_results(bt, "diagnostics")
  close(bt)
  ledgr::ledgr_snapshot_close(s)
  cfg$db_path <- tempfile(fileext = ".duckdb")
  external <- function(id) {
    ledgr:::ledgr_run_config(cfg, run_id = id, history_substrate = substrate,
      snapshot_source = path)
  }
  external("split")
  # Same ID at a different root. Neither connection state nor a proof
  # retained for the first file can answer for the second.
  second <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(20, 21, 25))),
    snapshot_id = "study", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(second), add = TRUE)
  other <- ledgr::ledgr_experiment(second, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  local_run <- ledgr::ledgr_run(other, run_id = "local")
  other_cfg <- local_run$config
  close(local_run)
  other_cfg$db_path <- cfg$db_path
  other_substrate <- ledgr:::ledgr_history_substrate_for_experiment(other)
  ledgr::ledgr_snapshot_close(second)
  ledgr:::ledgr_run_config(other_cfg, run_id = "other", history_substrate = other_substrate,
    snapshot_source = second$db_path)
  golden <- utils::read.csv(testthat::test_path("fixtures", "persistence-current-format", "schema-current-golden-rows.csv"),
    colClasses = c("integer", rep("character", 3), "integer", "character", "character"),
    na.strings = character(), check.names = FALSE)
  expected_tables <- golden$object[golden$dimension == "table"]
  for (split in c(FALSE, TRUE)) {
    local({
      db <- if (split) cfg$db_path else path
      id <- if (split) "split" else "embedded"
      con <- DBI::dbConnect(duckdb::duckdb(), dbdir = db)
      on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
      catalog <- DBI::dbGetQuery(con, "SELECT current_database() db")$db
      prefix <- paste0(DBI::dbQuoteIdentifier(con, catalog), ".main.")
      tables <- DBI::dbGetQuery(con, "SELECT table_name FROM duckdb_tables() WHERE NOT internal")$table_name
      expect_identical(sort(tables), sort(expected_tables))
      for (table in tables) {
        DBI::dbExecute(con, paste("CREATE TEMP TABLE", table, "AS SELECT 73 AS sentinel"))
        expect_equal(DBI::dbGetQuery(con, paste("SELECT * FROM", table))$sentinel, 73)
      }
      DBI::dbExecute(con, "ATTACH ':memory:' AS ledgr_snapshot_src")
      DBI::dbExecute(con, "CREATE TABLE ledgr_snapshot_src.main.sentinel AS SELECT 42 AS n")
      DBI::dbExecute(con, "USE ledgr_snapshot_src")
      unregister <- ledgr:::ledgr_store_register(db, con)
      on.exit(unregister(), add = TRUE)
      if (split) {
        external("new")
      } else {
        close(ledgr::ledgr_run(exp, run_id = "new"))
        expect_setequal(ledgr::ledgr_run_list(s)$run_id, c(id, "new"))
      }
      run <- ledgr:::new_ledgr_backtest(id, db, cfg)
      on.exit(close(run), add = TRUE)
      expect_identical(ledgr::ledgr_results(run, "equity")$equity, c(1000, 1000, 1001))
      expect_identical(ledgr::ledgr_results(run, "fills")$price, 11)
      decoded <- ledgr::ledgr_results(run, "diagnostics")
      expect_identical(decoded$price, reference$price)
      expect_identical(decoded$outcome, reference$outcome)
      expect_identical(ledgr::ledgr_state_reconstruct(id, con)$equity_curve$equity, c(1000, 1000, 1001))
      expect_identical(DBI::dbGetQuery(con, paste0("SELECT equity FROM ", prefix,
        "equity_curve WHERE run_id = 'new' ORDER BY ts_utc"))$equity, c(1000, 1000, 1001))
      expect_identical(DBI::dbGetQuery(con, "SELECT current_database() db")$db, "ledgr_snapshot_src")
      expect_equal(DBI::dbGetQuery(con, "SELECT n FROM ledgr_snapshot_src.main.sentinel")$n, 42)
      for (table in tables) {
        expect_identical(DBI::dbGetQuery(con, paste("SELECT * FROM temp.main.", table, sep = "")),
          data.frame(sentinel = 73L))
      }
      if (split) {
        expect_identical(ledgr::ledgr_state_reconstruct("other", con)$equity_curve$equity, c(1000, 1000, 1004))
        expect_identical(ledgr::ledgr_state_reconstruct(id, con)$equity_curve$equity, c(1000, 1000, 1001))
        for (access in c("READ_ONLY", "READ_WRITE")) {
          DBI::dbExecute(con, paste("ATTACH", DBI::dbQuoteString(con, path), "AS caller", paste0("(", access, ")")))
          if (access == "READ_ONLY") {
            expect_identical(ledgr::ledgr_state_reconstruct(id, con)$equity_curve$equity, c(1000, 1000, 1001))
          } else {
            expect_error(ledgr::ledgr_state_reconstruct(id, con), class = "ledgr_snapshot_source_unavailable")
          }
          expect_identical(DBI::dbGetQuery(con, "SELECT run_id FROM caller.main.runs ORDER BY run_id")$run_id,
            c("embedded", "new"))
          DBI::dbExecute(con, "DETACH caller")
        }
        expect_identical(ledgr::ledgr_state_reconstruct(id, con)$equity_curve$equity, c(1000, 1000, 1001))
      }
      expect_setequal(DBI::dbGetQuery(con, "SELECT database_name FROM duckdb_databases() WHERE NOT internal")$database_name,
        c(catalog, "ledgr_snapshot_src"))
    })
  }
})

recovery_store_rows <- function(copy) {
  con <- disposable_connection(copy)
  lapply(sort(DBI::dbListTables(con)), function(table) {
    DBI::dbGetQuery(con,
      paste("SELECT rowid, * FROM", DBI::dbQuoteIdentifier(con, table), "ORDER BY rowid"))
  })
}

# LDG-3371: recovery used to rewrite equal rows and trust a warm seal on writes.
test_that("reconstruction repairs only a different projection and rolls back an interrupted replacement", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  path <- bt$db_path
  close(bt)
  sql <- "SELECT rowid, * FROM equity_curve ORDER BY ts_utc"
  original <- store_rows(path, sql)
  expect_identical(original$equity, c(1000, 1000, 1001))
  recover <- function() {
    con <- disposable_connection(path)
    ledgr::ledgr_state_reconstruct("result", con)
  }
  expect_identical(recover()$equity_curve$equity, original$equity)
  expect_identical(store_rows(path, sql), original)
  for (change in c("DELETE FROM equity_curve", "DELETE FROM equity_curve WHERE equity > 1000",
                   "UPDATE equity_curve SET cash = cash + 0.0000000001")) {
    local({
      con <- disposable_connection(path)
      DBI::dbExecute(con, change)
    })
    damaged <- store_rows(path, sql)
    expect_false(identical(damaged[-1L], original[-1L]))
    testthat::with_mocked_bindings({
      expect_error(recover(), "append failed")
    }, ledgr_store_append = function(...) stop("append failed"), .package = "ledgr")
    expect_identical(store_rows(path, sql), damaged)
    expect_identical(recover()$equity_curve$equity, original$equity)
    expect_identical(store_rows(path, sql)[-1L], original[-1L])
  }
  # The snapshot authenticates no ledger, and the ledger is the authority for
  # reconstruction. A changed purchase price and debit leave a valid seal but
  # contradict the fill the run's own trace recorded: recovery refuses before
  # any replay, repair or publication and leaves every stored row as it was
  # (Cut 64 LDG-3458, maintainer disposition 2026-12-29).
  local({
    con <- disposable_connection(path)
    DBI::dbExecute(con, "UPDATE ledger_events SET price = 10, cash_delta = -10 WHERE event_type = 'FILL'")
  })
  edited <- recovery_store_rows(path)
  expect_error(recover(), "association evidence is corrupt for run `result`", fixed = TRUE,
    class = "ledgr_diagnostic_corrupt")
  expect_identical(recovery_store_rows(path), edited)
  # An alteration coherent with that retained evidence evades the available
  # checks: reconstruction follows the ledger and adds one dollar to ending wealth.
  local({
    con <- disposable_connection(path)
    DBI::dbExecute(con, "UPDATE run_diagnostic_implicit SET fill_price = 10 WHERE run_id = 'result'")
  })
  expect_identical(recover()$equity_curve$equity, c(1000, 1001, 1002))
  expect_identical(store_rows(path, sql)$equity, c(1000, 1001, 1002))
})

test_that("an active or aborted transaction belongs to the caller, even before the store gate", {
  con <- disposable_connection()
  DBI::dbExecute(con, "CREATE TABLE mine (i INTEGER)")
  DBI::dbBegin(con)
  DBI::dbExecute(con, "INSERT INTO mine VALUES (73)")
  expect_error(ledgr::ledgr_state_reconstruct("x", con), class = "ledgr_invalid_con")
  expect_identical(DBI::dbGetQuery(con, "SELECT i FROM mine")$i, 73L)
  expect_error(DBI::dbExecute(con, "INSERT INTO mine VALUES ('bad')"), class = "duckdb_error")
  expect_error(ledgr::ledgr_state_reconstruct("x", con), class = "ledgr_invalid_con")
  expect_error(DBI::dbGetQuery(con, "SELECT i FROM mine"), class = "duckdb_error")
  DBI::dbRollback(con)
  expect_identical(DBI::dbGetQuery(con, "SELECT i FROM mine")$i, integer())
})

test_that("a verified original cannot authorise a damaged copy or an ambiguous terminal prefix", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  close(bt)
  original <- bt$db_path
  snapshot <- ledgr::ledgr_snapshot_open(original, bt$config$data$snapshot_id, verify = TRUE)
  ledgr::ledgr_snapshot_close(snapshot)
  for (damage in c("cold", "warm", "root", "completion", "status")) {
    for (destination in c("intact", "absent", "partial")) {
      copy <- tempfile(fileext = ".duckdb")
      expect_true(file.copy(original, copy))
      local({
        con <- disposable_connection(copy)
        if (damage == "warm") {
          expect_identical(ledgr::ledgr_state_reconstruct("result", con)$equity_curve$equity, c(1000, 1000, 1001))
        }
        if (destination == "absent") DBI::dbExecute(con, "DELETE FROM equity_curve")
        if (destination == "partial") DBI::dbExecute(con, "DELETE FROM equity_curve WHERE equity = 1001")
        DBI::dbExecute(con, switch(damage,
          root = "UPDATE runs SET snapshot_hash = 'wrong'",
          completion = "DELETE FROM run_completion",
          status = "UPDATE runs SET status = 'INCOMPLETE'",
          "UPDATE snapshot_bars SET close = 42 WHERE ts_utc = (SELECT max(ts_utc) FROM snapshot_bars)"))
      })
      before <- recovery_store_rows(copy)
      local({
        con <- disposable_connection(copy)
        expect_error(ledgr::ledgr_state_reconstruct("result", con), class = switch(damage,
          root = "ledgr_run_snapshot_mismatch", completion = , status = "ledgr_run_terminal_evidence_invalid",
          "LEDGR_SNAPSHOT_CORRUPTED"))
      })
      expect_identical(recovery_store_rows(copy), before)
    }
  }
})

# LDG-3371: external and embedded rows can coexist in the same run file.
test_that("a substituted split source cannot change any destination or redirect the next recovery", {
  make <- function(last) {
    ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, last))),
      snapshot_id = "same", db_path = tempfile(fileext = ".duckdb"))
  }
  study <- function(s) {
    ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1),
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  }
  source <- make(12)
  local_store <- make(15)
  wrong <- make(42)
  ledgr::ledgr_snapshot_close(wrong)
  exp <- study(source)
  bt <- ledgr::ledgr_run(exp, run_id = "source")
  cfg <- bt$config
  close(bt)
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  ledgr::ledgr_snapshot_close(source)
  close(ledgr::ledgr_run(study(local_store), run_id = "embedded"))
  ledgr::ledgr_snapshot_close(local_store)
  path <- local_store$db_path
  cfg$db_path <- path
  ledgr:::ledgr_run_config(cfg, run_id = "split", history_substrate = substrate,
    snapshot_source = source$db_path)
  check <- function(con, id, final) {
    expect_identical(ledgr::ledgr_state_reconstruct(id, con)$equity_curve$equity, c(1000, 1000, final))
  }
  projection <- "SELECT rowid, * FROM equity_curve ORDER BY rowid"
  local({
    con <- disposable_connection(path)
    DBI::dbExecute(con, "DELETE FROM equity_curve WHERE run_id = 'split' AND equity > 1000")
  })
  partial <- store_rows(path, projection)
  expect_identical(sum(partial$run_id == "split"), 2L)
  local({
    con <- disposable_connection(path)
    DBI::dbExecute(con, "CREATE TEMP VIEW snapshot_bars AS SELECT 42 AS close")
    prior <- DBI::dbGetQuery(con, "SELECT database_name FROM duckdb_databases() ORDER BY 1")
    testthat::with_mocked_bindings({
      interrupted <- tryCatch(ledgr::ledgr_state_reconstruct("split", con), interrupt = identity)
      expect_s3_class(interrupted, "interrupt")
    }, ledgr_store_append = function(...) rlang::interrupt(), .package = "ledgr")
    expect_identical(DBI::dbGetQuery(con, "SELECT database_name FROM duckdb_databases() ORDER BY 1"), prior)
    expect_identical(DBI::dbGetQuery(con, projection), partial)
  })
  expect_identical(store_rows(path, projection), partial)
  local({
    con <- disposable_connection(path)
    DBI::dbExecute(con, "CREATE TEMP VIEW snapshot_bars AS SELECT 42 AS close")
    DBI::dbExecute(con, "DELETE FROM equity_curve")
    check(con, "split", 1001)
    check(con, "embedded", 1004)
    expect_equal(DBI::dbGetQuery(con, "SELECT close FROM snapshot_bars")$close, 42)
  })
  good <- tempfile(fileext = ".duckdb")
  expect_true(file.rename(source$db_path, good))
  expect_true(file.copy(wrong$db_path, source$db_path))
  for (fault in c("wrong", "corrupt", "missing")) {
    if (fault == "corrupt") {
      expect_true(file.copy(good, source$db_path, overwrite = TRUE))
      local({
        con <- disposable_connection(source$db_path)
        DBI::dbExecute(con, "UPDATE snapshot_bars SET volume = volume + 1")
      })
    }
    if (fault == "missing") expect_true(file.rename(source$db_path, tempfile(fileext = ".duckdb")))
    for (destination in c("intact", "partial", "absent")) {
      copy <- tempfile(fileext = ".duckdb")
      expect_true(file.copy(path, copy))
      local({
        con <- disposable_connection(copy)
        if (destination != "intact") DBI::dbExecute(con, paste("DELETE FROM equity_curve WHERE run_id = 'split'",
          if (destination == "partial") "AND equity > 1000" else ""))
      })
      before <- recovery_store_rows(copy)
      local({
        con <- disposable_connection(copy)
        aliases <- function() DBI::dbGetQuery(con, "SELECT database_name FROM duckdb_databases() ORDER BY 1")
        prior <- aliases()
        expect_error(ledgr::ledgr_state_reconstruct("split", con), class = switch(fault,
          wrong = "ledgr_run_snapshot_mismatch", missing = "ledgr_snapshot_source_unavailable",
          corrupt = "LEDGR_SNAPSHOT_CORRUPTED"))
        expect_identical(aliases(), prior)
        check(con, "embedded", 1004)
      })
      expect_identical(recovery_store_rows(copy), before)
    }
  }
  # Store-only refusal leaves every row intact. Live registration records
  # its own source failure before publication, as for an embedded source.
  local({
    con <- disposable_connection(path)
    DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING', error_msg = 'lost' WHERE run_id = 'split'")
  })
  before <- recovery_store_rows(path)
  retry <- function() {
    ledgr:::ledgr_run_config(cfg, run_id = "split", history_substrate = substrate,
      snapshot_source = source$db_path)
  }
  local({
    con <- disposable_connection(path)
    expect_error(ledgr::ledgr_state_reconstruct("split", con), class = "ledgr_snapshot_source_unavailable")
  })
  expect_identical(recovery_store_rows(path), before)
  expect_error(retry(), class = "ledgr_snapshot_source_unavailable")
  failed <- store_rows(path, "SELECT status, error_msg FROM runs WHERE run_id = 'split'")
  expect_identical(failed$status, "FAILED")
  expect_match(failed$error_msg, "missing")
  runs <- which(vapply(before, function(x) "config_binding" %in% names(x) && "error_msg" %in% names(x), logical(1)))
  expect_length(runs, 1L)
  before[[runs]][before[[runs]]$run_id == "split", names(failed)] <- failed
  expect_identical(recovery_store_rows(path), before)
  expect_true(file.rename(good, source$db_path))
  retry()
  expect_identical(store_rows(path, "SELECT status FROM runs WHERE run_id = 'split'")$status, "DONE")
})

# A valuation stop happens before the failed pulse's equity row. Recreate
# the crash window after the fold transaction, before status publication.
test_that("a proven interrupted publication preserves the opening or valued book and all later fills", {
  for (empty in c(TRUE, FALSE)) local({
    snapshot <- availability_snapshot(list(A = c(10, 11, 12, 13),
      B = if (empty) c(NA, NA, 20, 20) else c(20, 21, NA, NA)), knowledge_time = NULL)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      x <- ctx$hold()
      if (ctx$ts_utc == "2020-01-02T16:00:00Z") x[["A"]] <- 1
      x
    }, opening = ledgr::ledgr_opening(1000, positions = c(B = 2), cost_basis = c(B = 19)),
      valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"),
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, params = list(one = list(3L), mixed = list(1L, 2.5)), run_id = "publish")
    on.exit(close(bt), add = TRUE)
    equity <- ledgr::ledgr_results(bt, "equity")
    fills <- ledgr::ledgr_run_fills(bt)
    expect_identical(equity$equity, if (empty) numeric() else c(1040, 1042))
    expect_identical(fills$instrument_id, if (empty) character() else "A")
    path <- bt$db_path
    original <- store_rows(path, "SELECT * FROM ledger_events ORDER BY event_seq")
    read_state <- function() ledgr::ledgr_state_reconstruct("publish", disposable_connection(path))
    for (status in c("FAILED", "RUNNING")) {
      local({
        con <- disposable_connection(path)
        DBI::dbExecute(con, "UPDATE runs SET status = ?, error_msg = 'lost'", params = list(status))
        DBI::dbExecute(con, "UPDATE run_telemetry SET status = ?", params = list(status))
        DBI::dbExecute(con, "DELETE FROM equity_curve")
      })
      before <- store_rows(path, "SELECT * FROM run_telemetry")
      state <- read_state()
      expect_identical(state$positions, data.frame(instrument_id = c("A", "B"), qty = c(0, 2)))
      expect_identical(state$cash$cash, if (empty) numeric() else c(1000, 1000))
      expect_identical(state$equity_curve$equity, equity$equity)
      expect_identical(store_rows(path, "SELECT status, error_msg FROM runs"),
        data.frame(status = "INCOMPLETE", error_msg = NA_character_))
      before$status <- "INCOMPLETE"
      expect_identical(store_rows(path, "SELECT * FROM run_telemetry"), before)
      expect_identical(store_rows(path, "SELECT * FROM ledger_events ORDER BY event_seq"), original)
      expect_identical(ledgr::ledgr_run_fills(bt), fills)
      expect_identical(ledgr::ledgr_results(bt, "equity"), equity)
      after <- recovery_store_rows(path)
      expect_identical(read_state(), state)
      expect_identical(recovery_store_rows(path), after)
    }
    if (!empty) {
      local({
        con <- disposable_connection(path)
        DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED', error_msg = 'lost'")
        DBI::dbExecute(con, paste("UPDATE run_completion SET achieved_end_utc = intended_start_utc,",
                                  "last_fully_valued_ts_utc = intended_start_utc"))
      })
      before <- recovery_store_rows(path)
      expect_error(read_state(), class = "ledgr_run_terminal_evidence_invalid")
      expect_error(ledgr::ledgr_run(exp, params = list(one = list(3L), mixed = list(1L, 2.5)), run_id = "publish"),
                   class = "ledgr_run_terminal_evidence_invalid")
      expect_identical(recovery_store_rows(path), before)
    }
  })
})

test_that("an empty prefix still needs a matching stop and cannot establish DONE", {
  s <- availability_snapshot(list(A = c(NA, 10, 10), B = rep(1, 3)), knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  ex <- ledgr::ledgr_experiment(s, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(100, positions = c(A = 2), cost_basis = c(A = 9)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  close(ledgr::ledgr_run(ex, run_id = "empty"))
  con <- disposable_connection(s$db_path)
  DBI::dbExecute(con, "INSERT INTO equity_curve SELECT run_id, intended_start_utc, 0, 0, 0, 0, 0 FROM run_completion")
  expect_identical(nrow(ledgr::ledgr_state_reconstruct("empty", con)$cash), 0L)
  expect_identical(nrow(DBI::dbReadTable(con, "equity_curve")), 0L)
  DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING'")
  DBI::dbExecute(con, "UPDATE run_completion SET intended_terminal_status = 'DONE', complete_performance = TRUE, stop_reason = NULL")
  expect_error(ledgr::ledgr_state_reconstruct("empty", con), class = "ledgr_run_terminal_evidence_invalid")
  DBI::dbExecute(con, paste("UPDATE run_completion SET intended_terminal_status = 'INCOMPLETE',",
    "complete_performance = FALSE, stop_reason = 'valuation_horizon_exhausted'"))
  DBI::dbExecute(con, "DELETE FROM run_diagnostics WHERE outcome = 'stopped'")
  for (status in c("FAILED", "INCOMPLETE")) {
    DBI::dbExecute(con, "UPDATE runs SET status = ?", params = list(status))
    expect_error(ledgr::ledgr_state_reconstruct("empty", con), class = "ledgr_diagnostic_corrupt")
    expect_identical(DBI::dbReadTable(con, "runs")$status, status)
  }
})

test_that("publication rolls back as a unit and a scheduled run can reopen after a lost telemetry write", {
  s <- availability_snapshot(list(A = c(10, 11, 12, 13)), knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  ex <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = 1),
    schedule = ledgr::ledgr_schedule_dates(as.Date("2020-01-01")),
    features = list(ledgr::ledgr_ind_sma(2)),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  execute <- DBI::dbExecute
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_run(ex, run_id = "crash"), "lost publication")
  }, dbExecute = function(conn, statement, ...) {
    if (grepl("DELETE FROM .*equity_curve WHERE run_id =", statement)) stop("lost publication")
    execute(conn, statement, ...)
  }, .package = "DBI")
  path <- s$db_path
  recover <- function() ledgr::ledgr_state_reconstruct("crash", disposable_connection(path))
  expect_identical(store_rows(path, "SELECT status FROM runs")$status, "FAILED")
  expect_identical(store_rows(path, "SELECT status FROM run_telemetry")$status, "FAILED")
  expect_error(ledgr::ledgr_run_open(s, "crash"), class = "ledgr_run_not_complete")
  # LDG-3405. Refuse before publishing any status, telemetry or curve.
  local({
    con <- disposable_connection(path)
    expect_identical(DBI::dbExecute(con, "UPDATE run_features SET required_fields = ['volume']"), 1)
    damaged <- recovery_store_rows(path)
    expect_error(recover(), class = "ledgr_invalid_run")
    expect_identical(recovery_store_rows(path), damaged)
    expect_identical(DBI::dbGetQuery(con, "SELECT status FROM runs")$status, "FAILED")
    DBI::dbExecute(con, "UPDATE run_features SET required_fields = ['close']")
    for (field in c("versions_binding", "context_binding")) {
      table <- if (field == "versions_binding") "run_provenance" else "runs"
      prior <- DBI::dbGetQuery(con, paste("SELECT", field, "FROM", table))[[1L]]
      update <- paste("UPDATE", table, "SET", field, "= ?")
      DBI::dbExecute(con, update, params = list(strrep("f", 64L)))
      damaged <- recovery_store_rows(path)
      expect_error(recover(), class = if (field == "versions_binding") {
        "ledgr_parameter_evidence_invalid"
      } else {
        "ledgr_invalid_metric_context"
      })
      expect_identical(recovery_store_rows(path), damaged)
      DBI::dbExecute(con, update, params = list(prior))
    }
  })
  before <- recovery_store_rows(path)
  testthat::with_mocked_bindings({
    expect_error(recover(), "before commit")
  }, dbCommit = function(conn, ...) {
    expect_identical(DBI::dbGetQuery(conn, "SELECT status FROM runs")$status, "DONE")
    expect_identical(DBI::dbGetQuery(conn, "SELECT status FROM run_telemetry")$status, "DONE")
    expect_identical(DBI::dbGetQuery(conn, "SELECT equity FROM equity_curve ORDER BY ts_utc")$equity,
      c(100, 100, 101, 102))
    stop("before commit")
  }, .package = "DBI")
  expect_identical(recovery_store_rows(path), before)
  local({
    con <- disposable_connection(path)
    DBI::dbExecute(con, "DELETE FROM run_telemetry")
    DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING'")
    DBI::dbBegin(con)
    DBI::dbExecute(con, "UPDATE runs SET error_msg = 'mine'")
    expect_error(ledgr::ledgr_state_reconstruct("crash", con), class = "ledgr_invalid_con")
    expect_identical(DBI::dbReadTable(con, "runs")$error_msg, "mine")
    DBI::dbRollback(con)
  })
  fail <- function(...) stop("research code or execution entered")
  testthat::with_mocked_bindings({
    state <- recover()
  }, ledgr_strategy_check = fail, ledgr_strategy_requirements = fail, ledgr_strategy_parse_definition = fail,
    ledgr_strategy_build = fail, ledgr_fold_envelope = fail, ledgr_run_restart_nonterminal = fail, .package = "ledgr")
  expect_identical(state$equity_curve$equity, c(100, 100, 101, 102))
  info <- ledgr::ledgr_run_info(s, "crash")
  expect_identical(info$status, "DONE")
  expect_identical(info$decision_pulse_count, 1L)
  expect_identical(info$scheduled_skip_count, 3L)
  expect_true(is.na(info$elapsed_sec))
  expect_true(is.na(store_rows(path, "SELECT updated_at_utc FROM run_telemetry")$updated_at_utc))
  close(ledgr::ledgr_run_open(s, "crash"))
  expect_identical(recover(), state)
})

test_that("publication refuses uncommitted attempts and contradictory proof without mutating the store", {
  bt <- result_backtest(list(A = c(10, 11, 12)), function(ctx, params) c(A = 1))
  original <- bt$db_path
  close(bt)
  for (fault in c("missing", "config", "hash", "calendar", "created", "source", "fill")) local({
    path <- tempfile(fileext = ".duckdb")
    expect_true(file.copy(original, path))
    local({
      con <- disposable_connection(path)
      DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED'")
      DBI::dbExecute(con, "DELETE FROM equity_curve")
      if (fault == "config") {
        cfg <- stored_record(con, "result")
        expect_equal(cfg$backtest$initial_cash, 1000)
        cfg$backtest$initial_cash <- 2000
        stored_record(con, "result", value = cfg)
      } else {
        DBI::dbExecute(con, switch(fault,
          missing = "DELETE FROM run_completion",
          hash = "UPDATE runs SET config_hash = 'other'",
          calendar = "UPDATE run_completion SET intended_end_utc = intended_start_utc",
          created = "UPDATE runs SET status = 'CREATED'",
          source = "UPDATE snapshot_bars SET close = 42",
          fill = "UPDATE run_completion SET last_executed_ts_utc = NULL"))
      }
    })
    before <- recovery_store_rows(path)
    local({
      con <- disposable_connection(path)
      expect_error(ledgr::ledgr_state_reconstruct("result", con),
        regexp = if (fault == "missing") "ledgr_run" else NULL,
        class = switch(fault, config = , hash = "ledgr_run_hash_mismatch", source = "LEDGR_SNAPSHOT_CORRUPTED",
          "ledgr_run_terminal_evidence_invalid"))
    })
    expect_identical(recovery_store_rows(path), before)
  })
})

test_that("publication preserves array types in custom indicators on both entry points", {
  s <- availability_snapshot(list(A = 10:15, B = 14:19), knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  ind <- ledgr::ledgr_indicator("levels", function(window, params) mean(window$close) + params$levels[[1L]],
    requires_bars = 2, params = list(levels = list(1L, 2.5)), history_class = "bounded", required_fields = "close")
  ex <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = 1, B = 2),
    features = ledgr::ledgr_feature_map(levels = ind, ret = ledgr::ledgr_ind_returns(1)),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  run <- function() {
    ledgr::ledgr_run(ex, params = list(label = 'quoted "[1,2]"', nested = list(list(3L))),
                     run_id = "indicator")
  }
  bt <- run()
  on.exit(close(bt), add = TRUE)
  equity <- ledgr::ledgr_results(bt, "equity")
  con <- disposable_connection(s$db_path)
  for (entry in c("store", "live", "damaged")) {
    DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED'")
    DBI::dbExecute(con, "DELETE FROM equity_curve")
    if (entry == "damaged") {
      expect_equal(DBI::dbExecute(con, paste(
        "UPDATE parameter_nodes SET kind='double', doubles=[1.0], ints=NULL",
        "WHERE owner_kind='run_indicator' AND kind='integer' AND ints=[1]",
        "AND parent_node IN (SELECT node FROM parameter_nodes",
        "WHERE owner_kind='run_indicator' AND kind='list' AND node>1)"
      )), 1)
      expect_error(ledgr::ledgr_state_reconstruct("indicator", con), class = "ledgr_parameter_evidence_invalid")
      expect_identical(DBI::dbReadTable(con, "runs")$status, "FAILED")
    } else {
      if (entry == "live") close(run()) else ledgr::ledgr_state_reconstruct("indicator", con)
      expect_identical(ledgr::ledgr_results(bt, "equity"), equity)
      expect_identical(DBI::dbReadTable(con, "runs")$status, "DONE")
    }
  }
})
