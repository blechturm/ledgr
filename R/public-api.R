ledgr_duckdb_driver <- function() {
  args <- if ("shared_home" %in% names(formals(duckdb::duckdb))) {
    list(shared_home = FALSE)
  } else {
    list()
  }
  do.call(duckdb::duckdb, args)
}

ledgr_open_duckdb_with_retry <- function(db_path, attempts = 50L, sleep_s = 0.05) {
  attempts <- as.integer(attempts)
  if (attempts < 1L) attempts <- 1L

  last_err <- NULL
  for (i in seq_len(attempts)) {
    drv <- ledgr_duckdb_driver()
    out <- tryCatch(
      {
        con <- DBI::dbConnect(drv, dbdir = db_path)
        # A file connection can replace the seed driver. Retire the seed
        # here and pass the actual driver to the connection's owner. These
        # are the connection/driver slots provided by DuckDB 2.0.x.
        actual <- con@driver
        if (!identical(actual@database_ref, drv@database_ref)) {
          suppressWarnings(try(duckdb::duckdb_shutdown(drv), silent = TRUE))
        }
        list(con = con, drv = actual)
      },
      error = function(e) {
        last_err <<- e
        try(duckdb::duckdb_shutdown(drv), silent = TRUE)
        ledgr_join_open_duckdb(db_path, e)
      }
    )
    if (!is.null(out)) return(out)
    gc()
    Sys.sleep(sleep_s)
  }
  stop(last_err)
}

# DuckDB may share a file driver across independently opened connections.
# Disconnect our connection first; shut down only a driver we were given
# to close and only once no live connection still needs the database. DuckDB
# 2.0.1 reports driver validity while it still has live connections (G20).
ledgr_close_duckdb <- function(con, drv) {
  suppressWarnings(try({
    if (!is.null(con) && DBI::dbIsValid(con)) DBI::dbDisconnect(con, shutdown = FALSE)
  }, silent = TRUE))
  suppressWarnings(try({
    if (!is.null(drv) && (is.null(con) || !DBI::dbIsValid(drv))) duckdb::duckdb_shutdown(drv)
  }, silent = TRUE))
  invisible(TRUE)
}

# duckdb 1.5.6 refuses a driver whose instance settings differ from those of a
# database already open in the session, such as a connection the user made with
# their own `duckdb::duckdb()` settings. Settings apply only when an instance is
# created, so ledgr joins the open instance instead of failing: a driver for the
# file that brings no settings of its own returns the open instance from
# DuckDB's registry, whatever settings created it. Only a refusal whose every
# refused setting is one of the storage directories ledgr sets qualifies, so
# the join never creates an instance; any other error stands.
ledgr_join_open_duckdb <- function(db_path, err) {
  message <- conditionMessage(err)
  if (!grepl("can't be applied to the database instance", message, fixed = TRUE) ||
      !grepl("take effect only when the instance is created", message, fixed = TRUE)) {
    return(NULL)
  }
  refused_part <- sub("can't be applied to the database instance.*$", "", message)
  refused <- gsub("`", "", regmatches(refused_part, gregexpr("`[^`]+`", refused_part))[[1L]], fixed = TRUE)
  storage <- c("config$extension_directory", "config$secret_directory")
  if (length(refused) == 0L || !all(refused %in% storage)) {
    return(NULL)
  }
  # The driver DuckDB returns is the one that opened the instance: shutting it
  # down would unregister the user's database, so the connection comes back
  # without a driver for ledgr to shut down.
  tryCatch(
    list(con = DBI::dbConnect(duckdb::duckdb(dbdir = db_path)), drv = NULL),
    error = function(e) NULL
  )
}

ledgr_checkpoint_duckdb <- function(con, strict = FALSE) {
  if (is.null(con) || !DBI::dbIsValid(con)) {
    return(invisible(FALSE))
  }
  out <- tryCatch(
    {
      catalog <- ledgr_run_database(con)$name
      DBI::dbExecute(con, paste("CHECKPOINT", DBI::dbQuoteIdentifier(con, catalog)))
      TRUE
    },
    error = function(e) {
      if (isTRUE(strict)) {
        rlang::abort("DuckDB checkpoint failed.", class = "ledgr_checkpoint_failed", parent = e)
      }
      FALSE
    }
  )
  invisible(out)
}

#' Initialize or open a ledgr DuckDB database
#'
#' Opens a DuckDB database at `db_path`, creates the current schema when the
#' file is empty, and otherwise requires the current typed version bindings.
#'
#' @param db_path Path to a DuckDB database file (or `":memory:"`).
#' @return A DBI connection.
#' @examples
#' db_path <- tempfile(fileext = ".duckdb")
#' con <- ledgr_db_init(db_path)
#' ledgr_validate_schema(con)
#' DBI::dbDisconnect(con, shutdown = TRUE)
#' @export
ledgr_db_init <- function(db_path) {
  if (!is.character(db_path) || length(db_path) != 1 || is.na(db_path) || !nzchar(db_path)) {
    rlang::abort("`db_path` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }

  opened <- ledgr_store_open(db_path, mode = "create")
  ok <- FALSE
  on.exit(if (!ok) ledgr_close_duckdb(opened$con, opened$drv), add = TRUE)
  con <- opened$con
  drv <- opened$drv
  attr(con, "ledgr_duckdb_drv") <- drv

  if (!isTRUE(opened$created_current)) {
    ledgr_validate_schema_once(con)
  }
  # On success the raw connection belongs to the caller. Creation and
  # validation ran under ledgr's pinned settings; hand the connection over
  # following the instance again, so it behaves like any supplied connection.
  ledgr_store_settings_release(con)
  ok <- TRUE
  con
}

#' Reconstruct derived state for a run
#'
#' Recomputes one run's equity curve from its recorded ledger and verified
#' snapshot. It can repair the equity curve or finish publishing a committed fold.
#'
#' @param run_id Run identifier.
#' @param con A writable DuckDB connection outside a transaction.
#' @return A list with `positions`, `cash`, `pnl`, and `equity_curve`.
#' @details
#' This operation can write to the run store. For inspection use
#' `ledgr_results(bt, "equity")`. Recovery always recomputes the complete
#' snapshot hash, even after verification. It checks the recorded source,
#' replays the ledger and checks completion against the run calendar.
#' A refusal leaves the store unchanged. An active or aborted caller
#' transaction raises `ledgr_invalid_con`. Snapshot verification cannot
#' detect a consistent edit to ledger events, config or results.
#'
#' * **Repair.** For `DONE` or `INCOMPLETE`, only missing, partial or incorrect
#'   equity rows are replaced. An equal projection is left untouched.
#' * **Finish publication.** For `FAILED` or `RUNNING` after the fold committed,
#'   verify the stored identity and publish equity, the intended terminal status
#'   and status telemetry in one transaction. This needs neither the strategy
#'   nor its packages. It creates no selection audit. [ledgr_run_open()] only
#'   opens a terminal run. If the fold never committed, use [ledgr_run()] with
#'   the original experiment and run ID to restart from the beginning.
#'
#' A verified `INCOMPLETE` stop before the first valuation returns opening
#' positions and zero-row cash, P&L and equity tables. No timestamp is
#' invented. Fills after the last valued pulse remain in the ledger and
#' fills and do not enter the returned state.
#'
#' Reconstruction uses the same verified calendar as reopening an incomplete
#' run. With declared sessions, each holding uses its last observed close,
#' including history before the window, through the last fully valued pulse.
#' A bar-native run needs a close for every instrument at every pulse.
#' A final execution opportunity after the window adds no valuation.
#'
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102, 103),
#'   high = c(101, 102, 103, 104),
#'   low = c(99, 100, 101, 102),
#'   close = c(100, 101, 102, 103),
#'   volume = 1000
#' )
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets["AAA"] <- 1
#'   targets
#' }
#' snapshot <- ledgr_snapshot_from_df(bars)
#' exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
#' bt <- ledgr_run(exp)
#' tibble::as_tibble(bt, what = "equity")
#'
#' # Low-level reconstruction requires an explicit DBI connection.
#' con <- ledgr_db_init(bt$db_path)
#' state <- ledgr_state_reconstruct(bt$run_id, con)
#' state$positions
#' DBI::dbDisconnect(con, shutdown = TRUE)
#' close(bt)
#' @export
ledgr_state_reconstruct <- function(run_id, con) {
  if (missing(run_id)) {
    rlang::abort("`run_id` must be supplied. Use ledgr_state_reconstruct(run_id, con).", class = "ledgr_invalid_args")
  }
  if (inherits(run_id, "ledgr_backtest")) {
    rlang::abort(
      "`ledgr_state_reconstruct()` is a low-level DBI recovery helper. Use ledgr_state_reconstruct(bt$run_id, con) or tibble::as_tibble(bt, what = \"equity\").",
      class = "ledgr_invalid_args"
    )
  }
  if (missing(con)) {
    rlang::abort("`con` must be supplied. Use ledgr_state_reconstruct(run_id, con).", class = "ledgr_invalid_con")
  }
  if (!inherits(con, "DBIConnection") || !DBI::dbIsValid(con)) {
    rlang::abort("`con` must be a valid DBI connection.", class = "ledgr_invalid_con")
  }
  if (!ledgr_binding_text(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  # A trial BEGIN would abort the caller's transaction. An already aborted
  # transaction also refuses the two read-only transaction ID queries.
  active <- tryCatch(ledgr_diagnostic_explicit_transaction(con), error = function(e) TRUE)
  if (active) {
    rlang::abort("Recovery requires a connection outside a transaction.", class = "ledgr_invalid_con")
  }
  ledgr_store_assert_current(con)
  # ATTACH and DETACH surround the transaction. This first lookup only
  # selects an attachment. Re-read the authoritative record inside it.
  row <- ledgr_run_source_row(con, run_id)
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("run_id not found in runs table: %s", run_id), class = "ledgr_invalid_args")
  }
  record <- ledgr_recorded_source(row, ledgr_run_header_source(row))
  bound <- ledgr_bind_source(con, record)
  on.exit(bound$release(), add = TRUE)
  ledgr_recover_run(bound$con, run_id, record)
}

ledgr_reconstructed_state <- function(rebuilt, universe) {
  eq <- rebuilt$equity_curve
  eq$ts_utc <- ledgr_projection_pulse_names(eq$ts_utc)
  if (nrow(eq) > 0) {
    eq$cash <- as.numeric(eq$cash)
    eq$positions_value <- as.numeric(eq$positions_value)
    eq$equity <- as.numeric(eq$equity)
    eq$realized_pnl <- as.numeric(eq$realized_pnl)
    eq$unrealized_pnl <- as.numeric(eq$unrealized_pnl)
  }
  eq <- eq[, c("ts_utc", "cash", "positions_value", "equity", "realized_pnl", "unrealized_pnl"), drop = FALSE]

  pos <- rebuilt$positions
  pos_all <- stats::setNames(rep(0, length(universe)), universe)
  if (length(pos) > 0) {
    pos_all[names(pos)] <- as.numeric(pos)
  }

  list(
    positions = data.frame(
      instrument_id = universe,
      qty = as.numeric(pos_all),
      stringsAsFactors = FALSE
    ),
    cash = eq[, c("ts_utc", "cash")],
    pnl = eq[, c("ts_utc", "realized_pnl", "unrealized_pnl")],
    equity_curve = eq
  )
}
