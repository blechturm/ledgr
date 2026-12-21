# Rscript --vanilla dev/spikes/snapshot_portability/response_review_probe.R
# Stage 4. Use only disposable files and the installed Cut 50 build.
library(ledgr)
cat(R.version.string, "ledgr", as.character(packageVersion("ledgr")),
    "DuckDB", as.character(packageVersion("duckdb")), "\n")

make_run <- function(path, px, separate = NULL) {
  bars <- data.frame(
    instrument_id = "AAA", open = px, high = px, low = px, close = px,
    volume = 1000, ts_utc = as.POSIXct("2025-01-06 16:00:00", tz = "UTC") + 0:2 * 86400
  )
  s <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "study",
                              price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(s))
  exp <- ledgr_experiment(s, function(ctx, params) c(AAA = 1),
                          opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "original")
  cfg <- tryCatch(bt$config, finally = close(bt))
  if (is.null(separate)) return(invisible(NULL))
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  ledgr_snapshot_close(s)
  on.exit(NULL)
  cfg$db_path <- separate
  invisible(ledgr:::ledgr_run_config(cfg, run_id = "separate", history_substrate = substrate))
}

mixed_case <- function() {
  path <- tempfile(fileext = ".duckdb")
  source <- tempfile(fileext = ".duckdb")
  make_run(source, c(40, 11, 42), path)
  make_run(path, c(10, 11, 12))
  con <- ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  equity <- function() DBI::dbGetQuery(con, paste(
    "SELECT run_id, equity FROM equity_curve",
    "QUALIFY row_number() OVER (PARTITION BY run_id ORDER BY ts_utc DESC) = 1 ORDER BY run_id"
  ))
  print(equity())
  cat("Initial embedded control", ledgr_state_reconstruct("original", con)$equity_curve$equity, "\n")
  for (id in c("separate", "original")) {
    tryCatch(print(ledgr_state_reconstruct(id, con)$equity_curve$equity),
             error = function(e) cat(class(e)[1], conditionMessage(e), "\n"))
  }
  print(DBI::dbGetQuery(con, paste(
    "SELECT database_name, view_name FROM duckdb_views()",
    "WHERE temporary AND view_name IN ('snapshots', 'snapshot_bars', 'bars')"
  )))
  print(equity())
  DBI::dbDisconnect(con, shutdown = TRUE)
  con <- ledgr_db_init(path)
  print(equity())
  cat("Fresh connection", ledgr_state_reconstruct("original", con)$equity_curve$equity, "\n")
}
mixed_case()

shadow_case <- function() {
  path <- tempfile(fileext = ".duckdb")
  make_run(path, c(10, 11, 12))
  con <- ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  main <- DBI::dbGetQuery(con, "SELECT current_database() AS catalog")$catalog
  bars <- paste0(DBI::dbQuoteIdentifier(con, main), ".main.snapshot_bars")
  DBI::dbExecute(con, paste(
    "CREATE TEMP VIEW snapshot_bars AS SELECT * REPLACE (",
    "CASE WHEN close = 12 THEN 42 ELSE close END AS close) FROM", bars
  ))
  cat("Actual and visible close", DBI::dbGetQuery(con, paste("SELECT max(close) AS x FROM", bars))$x,
      DBI::dbGetQuery(con, "SELECT max(close) AS x FROM snapshot_bars")$x, "\n")
  cat("Forced verification of actual store", ledgr:::ledgr_snapshot_ensure_verified(
    con, "study", snapshot_db_path = path, force = TRUE
  ), "\n")
  tryCatch(cat("Reconstructed", ledgr_state_reconstruct("original", con)$equity_curve$equity, "\n"),
           error = function(e) cat(class(e)[1], conditionMessage(e), "\n"))
  DBI::dbDisconnect(con, shutdown = TRUE)
  con <- ledgr_db_init(path)
  cat("Reconnected", DBI::dbGetQuery(con, paste(
    "SELECT equity FROM equity_curve WHERE run_id = 'original' ORDER BY ts_utc"
  ))$equity, "\n")
}
shadow_case()

# Isolate full snapshot verification from price/diagnostic consistency.
cold_case <- function() {
  path <- tempfile(fileext = ".duckdb")
  make_run(path, c(10, 11, 12))
  change_volume <- function() {
    con <- ledgr_db_init(path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    DBI::dbExecute(con, "UPDATE snapshot_bars SET volume = 999 WHERE close = 12")
  }
  stopifnot(change_volume() == 1)
  read_one <- function(path, what) {
    library(ledgr)
    tryCatch({
      s <- ledgr_snapshot_open(path, "study", verify = what == "forced")
      on.exit(ledgr_snapshot_close(s))
      bt <- ledgr_run_open(s, "original")
      on.exit(close(bt), add = TRUE, after = FALSE)
      switch(what, completion = ledgr_run_completion(bt)$completion_status,
             explanation = nrow(ledgr_run_explain(bt, "AAA")),
             forced = "ok", nrow(ledgr_results(bt, what)))
    }, error = function(e) class(e)[1])
  }
  for (what in c("equity", "fills", "completion", "diagnostics", "explanation", "forced")) {
    cat(what, callr::r(read_one, list(path, what)), "\n")
  }
}
cold_case()

# F7. Does verifying the author file give a separate copy a usable proof?
copy_case <- function() {
  path <- tempfile(fileext = ".duckdb")
  copy <- tempfile(fileext = ".duckdb")
  make_run(path, c(10, 11, 12))
  stopifnot(file.copy(path, copy))
  cat("Cold copy, original present", callr::r(function(path) {
    library(ledgr)
    con <- ledgr_db_init(path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    tryCatch(ledgr_state_reconstruct("original", con)$equity_curve$equity,
             error = function(e) paste(class(e)[1], substr(conditionMessage(e), 1L, 130L)))
  }, list(copy)), "\n")
  s <- ledgr_snapshot_open(path, "study", verify = TRUE)
  ledgr_snapshot_close(s)
  con <- ledgr_db_init(copy)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  stopifnot(DBI::dbExecute(con, paste(
    "UPDATE snapshot_bars SET open = 42, high = 42, low = 42, close = 42 WHERE close = 12"
  )) == 1L)
  tryCatch(cat("Warm original, unverified copy",
               ledgr_state_reconstruct("original", con)$equity_curve$equity, "\n"),
           error = function(e) cat(class(e)[1], conditionMessage(e), "\n"))
  DBI::dbDisconnect(con, shutdown = TRUE)
  con <- ledgr_db_init(copy)
  cat("Copy after reconnect", DBI::dbGetQuery(con,
    "SELECT equity FROM equity_curve WHERE run_id = 'original' ORDER BY ts_utc")$equity, "\n")
}

# F10. Substitute the bars and their valid root, keeping the recorded run intact.
inventory_case <- function() {
  path <- tempfile(fileext = ".duckdb")
  other <- tempfile(fileext = ".duckdb")
  make_run(path, c(10, 11, 12))
  make_run(other, c(10, 11, 42))
  root <- function(path) {
    s <- ledgr_snapshot_open(path, "study", verify = TRUE)
    on.exit(ledgr_snapshot_close(s))
    ledgr_snapshot_info(s)$snapshot_hash
  }
  before <- root(path)
  after <- root(other)
  stopifnot(!identical(before, after))
  substitute <- function() {
    con <- ledgr_db_init(path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    DBI::dbWithTransaction(con, {
      DBI::dbExecute(con, paste(
        "UPDATE snapshot_bars SET open = 42, high = 42, low = 42, close = 42 WHERE close = 12"
      ))
      DBI::dbExecute(con, "UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = 'study'",
                     params = list(after))
    })
  }
  substitute()
  s <- ledgr_snapshot_open(path, "study", verify = TRUE)
  on.exit(ledgr_snapshot_close(s))
  cat("List shows replacement root", identical(ledgr_run_list(s)$snapshot_hash, after), "\n")
  cat("Info shows replacement root", identical(ledgr_run_info(s, "original")$snapshot_hash, after), "\n")
  bt <- ledgr_run_open(s, "original")
  on.exit(close(bt), add = TRUE, after = FALSE)
  cat("Handle retains original root", identical(bt$config$data$snapshot_hash, before), "\n")
}
copy_case()
inventory_case()

# F9. Does a matching source root tell us which side of a disagreement changed?
ledger_case <- function() {
  path <- tempfile(fileext = ".duckdb")
  make_run(path, c(10, 11, 12))
  con <- ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  equity <- function() DBI::dbGetQuery(con,
    "SELECT equity FROM equity_curve WHERE run_id = 'original' ORDER BY ts_utc")$equity
  cat("Before changing the fill", equity(), "\n")
  stopifnot(DBI::dbExecute(con, paste(
    "UPDATE ledger_events SET price = 10, cash_delta = -10",
    "WHERE run_id = 'original' AND event_type = 'FILL' AND price = 11"
  )) == 1L)
  cat("Unchanged equity before rebuild", equity(), "\n")
  cat("Forced proof with changed ledger", ledgr:::ledgr_snapshot_ensure_verified(
    con, "study", snapshot_db_path = path, force = TRUE
  ), "\n")
  tryCatch(cat("Reconstructed", ledgr_state_reconstruct("original", con)$equity_curve$equity, "\n"),
           error = function(e) cat(class(e)[1], conditionMessage(e), "\n"))
  DBI::dbDisconnect(con, shutdown = TRUE)
  con <- ledgr_db_init(path)
  cat("After reconnect", equity(), "\n")
}
ledger_case()
