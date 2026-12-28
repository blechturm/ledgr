args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(2L, 3L), Sys.getenv("LEDGR_INTERNAL_DEBUG") == "1")
.libPaths(c(args[[1L]], .libPaths()))
library(ledgr)
stopifnot(identical(normalizePath(dirname(find.package("ledgr"))), normalizePath(args[[1L]])))
library(DBI)

ns <- asNamespace("ledgr")
rows <- list()
observe <- function(case, observation, value) {
  rows[[length(rows) + 1L]] <<- data.frame(
    case = case, observation = observation, value = paste(value, collapse = "|")
  )
}
attempt <- function(expr) tryCatch(expr, error = identity)
outcome <- function(x) if (inherits(x, "error")) class(x)[[1L]] else "ok"
query <- function(con, sql) dbGetQuery(con, sql)[[1L]]
sql <- function(con, statement) invisible(dbExecute(con, statement))
setting_names <- c("default_order", "default_null_order", "default_collation")
setting_values <- c("ASC", "NULLS_LAST", "")
settings <- function(con) {
  values <- vapply(setting_names, function(name) {
    query(con, sprintf("SELECT current_setting('%s')", name))
  }, character(1))
  paste(values, collapse = "/")
}
pin <- function(con) {
  for (i in seq_along(setting_names)) {
    sql(con, sprintf("SET SESSION %s = '%s'", setting_names[[i]], setting_values[[i]]))
  }
}
reset_pin <- function(con) {
  for (name in setting_names) sql(con, paste("RESET SESSION", name))
}
derived <- function(caller, work, pinned = TRUE) {
  sibling <- dbConnect(caller@driver)
  on.exit(dbDisconnect(sibling, shutdown = FALSE))
  if (pinned) pin(sibling)
  work(sibling)
}
guard <- function(con) {
  expected <- paste(setting_values, collapse = "/")
  actual <- settings(con)
  if (!identical(sub("^ASCENDING/", "ASC/", actual), expected)) {
    rlang::abort(paste("Noncanonical settings in probe.", actual), class = "probe_settings_changed")
  }
}
hook <- function(name, work, entry = NULL, exit = NULL) {
  if (is.call(exit)) {
    suppressMessages(invisible(trace(name, exit = exit, where = ns, print = FALSE)))
  } else {
    suppressMessages(invisible(do.call(trace,
      list(what = name, tracer = entry, exit = exit, where = ns, print = FALSE))))
  }
  on.exit(suppressMessages(untrace(name, where = ns)))
  work()
}

bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2024-01-02", tz = "UTC") + 86400 * 0:2,
  open = 10:12, high = 10:12, low = 10:12, close = 10:12, volume = 1000)
append_snapshot <- function(con, id) {
  dbAppendTable(con, "snapshot_instruments", data.frame(snapshot_id = id, instrument_id = "AAA",
    symbol = "AAA", currency = "USD", asset_class = "EQUITY", multiplier = 1,
    tick_size = 0.01, source_text = NA_character_))
  dbAppendTable(con, "snapshot_bars", cbind(snapshot_id = id, bars))
}

run <- function() {
  path <- tempfile(fileext = ".duckdb")
  con <- ledgr_db_init(path)
  on.exit(if (dbIsValid(con)) dbDisconnect(con, shutdown = TRUE), add = TRUE)
  observe("build", "ledgr version", as.character(packageVersion("ledgr")))
  observe("build", "DuckDB version", as.character(packageVersion("duckdb")))
  observe("build", "debug environment", Sys.getenv("LEDGR_INTERNAL_DEBUG"))

  sql(con, "SET GLOBAL default_order = 'DESC'")
  sql(con, "SET GLOBAL default_collation = 'nocase'")
  id <- derived(con, function(x) ledgr_snapshot_create(x, "Alpha", meta = list(note = "caller")))
  observe("committed ingest", "caller sees sibling create", ledgr_snapshot_info(con, id)$status)
  dbBegin(con)
  append_snapshot(con, id)
  observe("committed ingest", "sibling bars before caller commit",
    derived(con, function(x) ledgr_snapshot_info(x, id)$bar_count))
  dbCommit(con)
  observe("committed ingest", "sibling bars after caller commit",
    derived(con, function(x) ledgr_snapshot_info(x, id)$bar_count))
  sibling_used <- NULL
  sealed <- derived(con, function(x) {
    sibling_used <<- x
    ledgr_snapshot_seal(x, id)
  })
  info <- ledgr_snapshot_info(con, id)
  observe("committed ingest", "caller sees sibling seal and hash", c(info$status, identical(info$snapshot_hash, sealed)))
  observe("committed ingest", "caller settings after derived create and seal", settings(con))
  sql(con, "RESET GLOBAL default_order")
  sql(con, "RESET GLOBAL default_collation")
  observe("cleanup", "sibling invalid and caller valid after success", c(!dbIsValid(sibling_used), dbIsValid(con)))
  failed <- attempt(derived(con, function(x) {
    sibling_used <<- x
    ledgr_snapshot_seal(x, "missing")
  }))
  observe("cleanup", "missing seal refusal and validity after error",
    c(outcome(failed), !dbIsValid(sibling_used), dbIsValid(con)))
  invisible(ledgr_snapshot_create(con, "alpha"))
  sql(con, "UPDATE snapshots SET created_at_utc = TIMESTAMP '2024-01-02'")
  snap <- ledgr_snapshot_open(path, id, verify = TRUE)
  observe("committed ingest", "verified reopen hash matches", identical(ledgr_snapshot_info(snap)$snapshot_hash, sealed))
  experiment <- function(cash) ledgr_experiment(snap, function(ctx, params) c(AAA = 1),
    opening = ledgr_opening(cash), cost_model = ledgr_cost_zero())
  close(ledgr_run(experiment(1000), run_id = "Alpha"))
  close(ledgr_run(experiment(2000), run_id = "alpha"))
  ledgr_snapshot_close(snap)
  baseline <- ledgr_state_reconstruct("Alpha", con)
  sql(con, "DELETE FROM equity_curve WHERE run_id = 'Alpha'")
  repaired <- derived(con, function(x) ledgr_state_reconstruct("Alpha", x))
  observe("committed repair", "same state and durable equity on caller",
    c(as.character(identical(baseline, repaired)),
      query(con, "SELECT equity FROM equity_curve WHERE run_id = 'Alpha' ORDER BY ts_utc ASC")))

  dbBegin(con)
  invisible(ledgr_snapshot_create(con, "pending"))
  append_snapshot(con, "pending")
  observe("active transaction", "caller info reads uncommitted append", ledgr_snapshot_info(con, "pending")$bar_count)
  observe("active transaction", "caller list includes uncommitted create", "pending" %in% ledgr_snapshot_list(con)$snapshot_id)
  observe("active transaction", "schema validation on caller", ledgr_validate_schema(con))
  observe("active transaction", "sibling info on pending row",
    outcome(attempt(derived(con, function(x) ledgr_snapshot_info(x, "pending")))))
  observe("active transaction", "sibling list includes pending row",
    derived(con, function(x) "pending" %in% ledgr_snapshot_list(x)$snapshot_id))
  sql(con, "CREATE TABLE pending_ddl (i INTEGER)")
  observe("active transaction", "schema validation of uncommitted extra table, caller and sibling",
    c(outcome(attempt(ledgr_validate_schema(con))), derived(con, ledgr_validate_schema)))
  observe("active transaction", "reconstruction outcome, caller and naive sibling",
    c(outcome(attempt(ledgr_state_reconstruct("Alpha", con))),
      outcome(attempt(derived(con, function(x) ledgr_state_reconstruct("Alpha", x))))))
  observe("active transaction", "seal SEALED snapshot on caller", identical(ledgr_snapshot_seal(con, id), sealed))
  observe("active transaction", "seal pending CREATED snapshot on sibling",
    outcome(attempt(derived(con, function(x) ledgr_snapshot_seal(x, "pending")))))
  dbRollback(con)
  observe("active transaction", "caller rollback removed all pending rows",
    c(as.character(!"pending" %in% ledgr_snapshot_list(con)$snapshot_id),
      query(con, "SELECT count(*) FROM snapshot_bars WHERE snapshot_id = 'pending'"),
      query(con, "SELECT count(*) FROM parameter_owners WHERE parent_id = 'pending'")))

  dbBegin(con)
  sibling_id <- derived(con, function(x) ledgr_snapshot_create(x, "out_of_transaction"))
  dbRollback(con)
  observe("active transaction", "sibling create survives caller rollback", sibling_id %in% ledgr_snapshot_list(con)$snapshot_id)
  dbBegin(con)
  invisible(ledgr_snapshot_create(con, "pending_seal"))
  append_snapshot(con, "pending_seal")
  observe("active transaction", "seal CREATED on caller",
    outcome(attempt(ledgr_snapshot_seal(con, "pending_seal"))))
  observe("active transaction", "caller query after nested seal BEGIN", outcome(attempt(query(con, "SELECT 1"))))
  dbRollback(con)
  dbBegin(con)
  invisible(attempt(sql(con, "INSERT INTO snapshot_bars SELECT * FROM no_such_table")))
  aborted_entries <- list(
    create = function() ledgr_snapshot_create(con, "aborted_create"),
    seal = function() ledgr_snapshot_seal(con, id),
    list = function() ledgr_snapshot_list(con),
    info = function() ledgr_snapshot_info(con, id),
    validate = function() ledgr_validate_schema(con),
    reconstruct = function() ledgr_state_reconstruct("Alpha", con)
  )
  for (name in names(aborted_entries)) {
    observe("aborted transaction", name, outcome(attempt(aborted_entries[[name]]())))
  }
  observe("aborted transaction", "naive sibling sees committed row",
    derived(con, function(x) ledgr_snapshot_info(x, id)$status))
  observe("aborted transaction", "caller still aborted", outcome(attempt(query(con, "SELECT 1"))))
  dbRollback(con)
  observe("aborted transaction", "caller owns rollback and can query again", query(con, "SELECT 1"))

  main <- query(con, "SELECT current_database()")
  sql(con, "ATTACH ':memory:' AS decoy")
  sql(con, "CREATE TABLE decoy.main.snapshots AS SELECT 42 AS sentinel")
  sql(con, "CREATE TEMP TABLE snapshots AS SELECT 73 AS sentinel")
  sql(con, "CREATE TEMP TABLE runs AS SELECT 74 AS sentinel")
  sql(con, "CREATE TEMP TABLE ledgr_schema_metadata AS SELECT 75 AS sentinel")
  sql(con, "USE decoy")
  inspect <- function(x) c(ledgr_snapshot_info(x, id)$status, ledgr_validate_schema(x),
    identical(ledgr_state_reconstruct("Alpha", x), baseline))
  observe("catalogue", "caller own store under USE and shadows", inspect(con))
  observe("catalogue", "sibling own store under caller USE and shadows", derived(con, inspect))
  observe("catalogue", "sibling default, caller temp and attached catalogue", derived(con, function(x) c(
    identical(query(x, "SELECT current_database()"), main),
    outcome(attempt(query(x, "SELECT sentinel FROM temp.main.snapshots"))),
    query(x, "SELECT sentinel FROM decoy.main.snapshots"))))
  observe("catalogue", "caller USE, temp and attached sentinel survive sibling cleanup", c(
    query(con, "SELECT current_database()"), query(con, "SELECT sentinel FROM temp.main.snapshots"),
    query(con, "SELECT sentinel FROM decoy.main.snapshots")))
  sql(con, paste("USE", dbQuoteIdentifier(con, main)))
  sql(con, "DROP TABLE temp.main.snapshots")
  sql(con, "DROP TABLE temp.main.runs")
  sql(con, "DROP TABLE temp.main.ledgr_schema_metadata")
  sql(con, "DETACH decoy")

  # Delay a peer SET until the marker gate has actually returned. The second
  # hook can reset it after the list query has materialized its row order.
  peer <- dbConnect(con@driver)
  on.exit(if (dbIsValid(peer)) dbDisconnect(peer, shutdown = FALSE), add = TRUE)
  list_ids <- function(x) ledgr_snapshot_list(x, status = c("SEALED", "CREATED"))$snapshot_id
  stable <- list_ids(con)
  flip <- function() sql(peer, "SET GLOBAL default_order = 'DESC'")
  restore <- function() sql(peer, "RESET GLOBAL default_order")
  list_with_flip <- function(x, reset = FALSE, recheck = FALSE) {
    guard(x)
    work <- function() {
      value <- list_ids(x)
      if (recheck) guard(x)
      value
    }
    value <- attempt(hook("ledgr_store_assert_current", function() {
      if (reset) hook("ledgr_snapshot_header_times", work, entry = restore) else work()
    }, exit = flip))
    after <- settings(x)
    restore()
    if (inherits(value, "simpleError")) stop(value)
    c(if (inherits(value, "error")) outcome(value) else value, after)
  }
  observe("between statements", "baseline list", stable)
  guard(con)
  lazy_status <- ledgr_snapshot_list(con, status = {
    flip()
    c("SEALED", "CREATED")
  })$snapshot_id
  observe("between statements", "ordinary lazy status argument changes order after the gate",
    c(lazy_status, settings(con)))
  restore()
  observe("between statements", "entry check only", list_with_flip(con))
  observe("between statements", "entry and exit, persistent change", list_with_flip(con, recheck = TRUE))
  observe("between statements", "entry and exit, change then reset", list_with_flip(con, reset = TRUE, recheck = TRUE))
  observe("between statements", "pinned sibling, caller changed during list",
    derived(con, function(x) list_with_flip(x, recheck = TRUE), pinned = !("unpin" %in% args[-(1:2)])))

  create_with_late_check <- function(id) {
    guard(con)
    attempt(hook("ledgr_parameter_write", function() ledgr_snapshot_create(con, id),
      exit = function() {
        flip()
        guard(con)
      }))
  }
  row_exists <- function(id) id %in% ledgr_snapshot_list(con)$snapshot_id
  owned <- create_with_late_check("owned_late")
  restore()
  observe("precommit check", "ledgr-owned create rolls back on late refusal",
    c(outcome(owned), row_exists("owned_late")))
  dbBegin(con)
  borrowed <- create_with_late_check("borrowed_late")
  restore()
  observe("precommit check", "caller transaction still contains refused create",
    c(outcome(borrowed), row_exists("borrowed_late")))
  dbRollback(con)
  observe("precommit check", "caller rollback removes refused create", !row_exists("borrowed_late"))

  flip()
  sql(peer, "SET GLOBAL default_null_order = 'NULLS_FIRST'")
  sql(peer, "SET GLOBAL default_collation = 'nocase'")
  sql(peer, "SET GLOBAL disabled_compression_methods = 'rle'")
  observe("handover", "peer settings before init", settings(peer))
  failed_init_con <- NULL
  capture <- function(x) failed_init_con <<- x
  capture_exit <- substitute(CAPTURE(returnValue()$con), list(CAPTURE = capture))
  failed_init <- attempt(hook("ledgr_open_duckdb_with_retry", function() ledgr_db_init(path), exit = capture_exit))
  observe("handover", "installed unpinned init failure and peer viability",
    c(outcome(failed_init), !dbIsValid(failed_init_con), dbIsValid(peer)))
  if (dbIsValid(failed_init_con)) dbDisconnect(failed_init_con, shutdown = FALSE)
  init <- function() ledgr_db_init(path)
  # A trace at the opener's return uses the same session while init validates.
  # The exit function runs in that traced frame when supplied as an expression.
  pin_exit <- substitute(PIN(returnValue()$con), list(PIN = pin))
  handed <- hook("ledgr_open_duckdb_with_retry", init, exit = pin_exit)
  on.exit(if (dbIsValid(handed)) dbDisconnect(handed, shutdown = FALSE), add = TRUE)
  observe("handover", "pinned init returned valid connection with settings",
    c(dbIsValid(handed), settings(handed), settings(peer)))
  reset_pin(handed)
  observe("handover", "RESET SESSION makes returned settings match fresh peer",
    c(settings(handed), derived(con, settings, pinned = FALSE)))
  restore()
  sql(peer, "RESET GLOBAL default_null_order")
  sql(peer, "RESET GLOBAL default_collation")
  observe("handover", "released and fresh session follow later global reset",
    c(settings(handed), settings(peer)))
  observe("handover", "Roaring accumulates alongside caller exclusion",
    unique(strsplit(query(peer, "SELECT current_setting('disabled_compression_methods')"), ",", fixed = TRUE)[[1L]]))
  dbDisconnect(handed, shutdown = FALSE)
  observe("handover", "caller disconnect leaves original and peer valid", c(dbIsValid(con), dbIsValid(peer)))
  dbDisconnect(peer, shutdown = FALSE)

  memory <- ledgr_db_init(":memory:")
  on.exit(dbDisconnect(memory, shutdown = TRUE), add = TRUE)
  invisible(ledgr_snapshot_create(memory, "memory"))
  observe("memory", "sibling sees committed in-memory snapshot", derived(memory, function(x) {
    ledgr_snapshot_info(x, "memory")$status
  }))
  sql(memory, "ATTACH ':memory:' AS other_memory")
  sql(memory, "USE other_memory")
  observe("memory", "snapshot info after second memory catalogue, caller and naive sibling",
    c(ledgr_snapshot_info(memory, "memory")$status, outcome(attempt(
      derived(memory, function(x) ledgr_snapshot_info(x, "memory"))
    ))))
}

run()
write.csv(do.call(rbind, rows), args[[2L]], row.names = FALSE, fileEncoding = "UTF-8")
