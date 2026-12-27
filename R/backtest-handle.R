.ledgr_backtest_lifecycle_registry <- new.env(parent = emptyenv())

new_ledgr_backtest <- function(run_id, db_path, config) {
  if (!is.character(run_id) || length(run_id) != 1 || is.na(run_id) || !nzchar(run_id)) {
    rlang::abort("`run_id` must be a non-empty character scalar.", class = "ledgr_invalid_backtest")
  }
  if (!is.character(db_path) || length(db_path) != 1 || is.na(db_path) || !nzchar(db_path)) {
    rlang::abort("`db_path` must be a non-empty character scalar.", class = "ledgr_invalid_backtest")
  }
  if (!is.list(config)) {
    rlang::abort("`config` must be a list.", class = "ledgr_invalid_backtest")
  }

  state <- new.env(parent = emptyenv())
  state$con <- NULL
  state$drv <- NULL
  state$run_id <- run_id
  state$db_path <- db_path
  state$closed <- FALSE
  state$auto_checkpointed <- FALSE
  state$diagnostic_validation_depth <- 0L
  state$diagnostic_validation_cache <- new.env(hash = TRUE, parent = emptyenv())
  ledgr_backtest_register_finalizer(state)

  structure(
    list(
      run_id = run_id,
      db_path = db_path,
      config = ledgr_run_research_config(config),
      .state = state
    ),
    class = c("ledgr_backtest", "ledgr_run")
  )
}

ledgr_backtest_register_finalizer <- function(state) {
  # Keep this off R-session shutdown. DuckDB driver cleanup during shutdown can
  # be order-sensitive; this finalizer is a GC safety net, while close(bt) is
  # the deterministic checkpoint path.
  reg.finalizer(
    state,
    function(env) {
      ledgr_backtest_auto_checkpoint_state(env)
      invisible(TRUE)
    },
    onexit = FALSE
  )
  invisible(state)
}

ledgr_backtest_auto_checkpoint_state <- function(state, emit_message = TRUE) {
  if (!is.environment(state)) {
    return(invisible(FALSE))
  }
  if (isTRUE(state$closed) || isTRUE(state$auto_checkpointed)) {
    return(invisible(FALSE))
  }
  state$auto_checkpointed <- TRUE
  if (!ledgr_backtest_state_is_durable(state)) {
    suppressWarnings(try(ledgr_backtest_disconnect_state(state), silent = TRUE))
    return(invisible(FALSE))
  }
  ok <- isTRUE(suppressWarnings(try(ledgr_backtest_checkpoint_state(state), silent = TRUE)))
  suppressWarnings(try(ledgr_backtest_disconnect_state(state), silent = TRUE))
  if (ok) {
    if (isTRUE(emit_message) && ledgr_backtest_should_emit_auto_checkpoint_message()) {
      message(
        sprintf(
          "ledgr auto-checkpointed durable run '%s'. Prefer close(bt) for deterministic cleanup.",
          state$run_id
        )
      )
    }
    return(invisible(TRUE))
  }
  invisible(FALSE)
}

ledgr_backtest_should_emit_auto_checkpoint_message <- function() {
  flag <- "auto_checkpoint_message_emitted"
  if (exists(flag, envir = .ledgr_backtest_lifecycle_registry, inherits = FALSE) &&
    isTRUE(get(flag, envir = .ledgr_backtest_lifecycle_registry, inherits = FALSE))) {
    return(FALSE)
  }
  assign(flag, TRUE, envir = .ledgr_backtest_lifecycle_registry)
  TRUE
}

ledgr_backtest_state_is_durable <- function(state) {
  is.environment(state) &&
    is.character(state$db_path) &&
    length(state$db_path) == 1L &&
    !is.na(state$db_path) &&
    nzchar(state$db_path) &&
    !identical(state$db_path, ":memory:") &&
    file.exists(state$db_path)
}

ledgr_backtest_checkpoint_state <- function(state, strict = FALSE) {
  if (!is.environment(state)) {
    return(invisible(FALSE))
  }
  if (!is.null(state$con) && DBI::dbIsValid(state$con)) {
    return(ledgr_checkpoint_duckdb(state$con, strict = strict))
  }
  if (!ledgr_backtest_state_is_durable(state)) {
    return(invisible(FALSE))
  }
  opened <- ledgr_store_open(state$db_path, mode = "open")
  on.exit(ledgr_close_duckdb(opened$con, opened$drv), add = TRUE)
  ledgr_checkpoint_duckdb(opened$con, strict = strict)
}

ledgr_backtest_disconnect_state <- function(state) {
  if (!is.environment(state)) {
    return(invisible(FALSE))
  }
  ledgr_close_duckdb(state$con, state$drv)
  state$con <- NULL
  state$drv <- NULL
  invisible(TRUE)
}

backtest_state <- function(bt) {
  state <- bt$.state
  if (is.null(state) || !is.environment(state)) {
    state <- new.env(parent = emptyenv())
    state$con <- NULL
    state$drv <- NULL
    state$run_id <- bt$run_id
    state$db_path <- bt$db_path
    state$closed <- FALSE
    state$auto_checkpointed <- FALSE
    state$diagnostic_validation_depth <- 0L
    state$diagnostic_validation_cache <- new.env(hash = TRUE, parent = emptyenv())
    ledgr_backtest_register_finalizer(state)
    bt$.state <- state
  }
  state
}

ledgr_backtest_open <- function(bt) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }

  state <- backtest_state(bt)
  con <- state$con
  if (!is.null(con) && DBI::dbIsValid(con)) {
    ledgr_store_assert_current(con, bt$db_path)
    return(list(con = con, opened_new = FALSE))
  }

  opened <- ledgr_store_open(bt$db_path, mode = "open")
  state$con <- opened$con
  state$drv <- opened$drv
  attr(state$con, "ledgr_duckdb_drv") <- opened$drv

  list(con = state$con, opened_new = TRUE)
}

# Holds a backtest's read connection for one call, like ledgr_snapshot_hold():
# the first read opens it, later reads in the call share it, and the returned
# closer releases it. A call that reads nothing opens nothing.
ledgr_backtest_hold <- function(bt) {
  state <- backtest_state(bt)
  if (isTRUE(state$held)) {
    return(function() invisible(FALSE))
  }
  state$held <- TRUE
  function() {
    state$held <- FALSE
    if (!is.null(state$operation)) {
      operation <- state$operation
      state$operation <- NULL
      operation$close()
    }
    if (isTRUE(state$held_open)) {
      state$held_open <- FALSE
      ledgr_backtest_disconnect_state(state)
    }
    invisible(TRUE)
  }
}

ledgr_backtest_read_connection <- function(bt, supplied = NULL) {
  if (!inherits(bt, "ledgr_backtest")) {
    rlang::abort("`bt` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }
  state <- backtest_state(bt)
  if (!is.null(state$operation)) {
    record <- attr(state$operation$con, "ledgr_source_record", exact = TRUE)
    if (!identical(bt$run_id, state$operation$id) ||
        !ledgr_snapshot_config_agrees(bt$config, record$id, record$root) ||
        (!is.null(supplied) && !identical(supplied, state$operation$con))) {
      ledgr_snapshot_mismatch()
    }
    return(list(con = state$operation$con, temporary = FALSE, close = function() invisible(FALSE)))
  }
  if (!is.null(supplied) && (!DBI::dbIsValid(supplied) ||
      !ledgr_same_db_path(ledgr_store_path(supplied), bt$db_path))) ledgr_snapshot_mismatch()
  con <- supplied %||% state$con
  if (is.null(con) || !DBI::dbIsValid(con)) con <- ledgr_held_store(bt$db_path)
  temporary <- is.null(con) && !isTRUE(state$held) && !identical(bt$db_path, ":memory:")
  if (temporary) {
    opened <- ledgr_store_open(bt$db_path, mode = "open")
    con <- opened$con
  } else if (is.null(con)) {
    opened <- ledgr_backtest_open(bt)
    con <- opened$con
    if (isTRUE(state$held)) state$held_open <- opened$opened_new
  }
  ok <- FALSE
  on.exit(if (!ok && temporary) ledgr_close_duckdb(con, opened$drv), add = TRUE)
  ledgr_store_assert_current(con)
  row <- ledgr_run_source_row(con, bt$run_id)
  if (nrow(row) != 1L) rlang::abort("Run not found.", class = "ledgr_run_not_found")
  cfg <- ledgr_run_header_source(row)
  record <- ledgr_recorded_source(row, cfg, bt$config)

  # Local results never acquire a source. The first dependent reader binds
  # and proves it, and nested readers borrow that same scoped connection.
  attr(con, "ledgr_diagnostic_validation_state") <- state
  attr(con, "ledgr_source_record") <- record
  # The run's persisted status from the row just read, for the completion
  # value when completion evidence is unavailable; no further query.
  attr(con, "ledgr_run_status") <- as.character(row$status[[1L]])
  bound <- NULL
  attr(con, "ledgr_read_source") <- function() {
    if (is.null(bound)) {
      binding <- ledgr_bind_source(con, record)
      proved <- FALSE
      on.exit(if (!proved) binding$release(), add = TRUE)
      ledgr_prove_source(binding$con)
      bound <<- binding
      proved <- TRUE
    }
    bound$con
  }
  close <- function() {
    if (temporary) on.exit(ledgr_close_duckdb(con, opened$drv), add = TRUE)
    if (!is.null(bound)) bound$release()
  }
  if (isTRUE(state$held)) {
    state$operation <- list(id = bt$run_id, con = con, close = close)
    close <- function() invisible(FALSE)
  }
  ok <- TRUE
  list(con = con, temporary = temporary, close = close)
}

# Public result surfaces share one exact diagnostic validation per opened run
# handle and stored diagnostic state. Direct internal decoder calls do not enter
# this scope, so corruption probes remain cold validations.
ledgr_backtest_diagnostic_validation_scope <- function(bt) {
  state <- backtest_state(bt)
  release <- ledgr_backtest_hold(bt)
  state$diagnostic_validation_depth <-
    as.integer(state$diagnostic_validation_depth %||% 0L) + 1L
  released <- FALSE
  function() {
    if (!released) {
      state$diagnostic_validation_depth <- max(
        0L,
        as.integer(state$diagnostic_validation_depth %||% 0L) - 1L
      )
      release()
      released <<- TRUE
    }
    invisible(TRUE)
  }
}

#' Close a backtest result connection
#'
#' Releases any open DuckDB connection held by a `ledgr_backtest` object and
#' checkpoints a durable run file when possible. Completed run artifacts are
#' already durable when `ledgr_run()` returns; `close(bt)` is resource
#' management for explicit opens, tests, and long sessions.
#' The underlying DuckDB file is not deleted.
#'
#' @param con A `ledgr_backtest` object.
#' @param ... Unused.
#' @return The input object, invisibly.
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102),
#'   high = c(101, 102, 103),
#'   low = c(99, 100, 101),
#'   close = c(100, 101, 102),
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
#' close(bt)
#' @export
close.ledgr_backtest <- function(con, ...) {
  if (!inherits(con, "ledgr_backtest")) {
    rlang::abort("`con` must be a ledgr_backtest object.", class = "ledgr_invalid_backtest")
  }

  state <- backtest_state(con)
  if (isTRUE(state$closed)) {
    return(invisible(con))
  }
  on.exit({
    ledgr_backtest_disconnect_state(state)
    state$closed <- TRUE
  }, add = TRUE)
  ledgr_backtest_checkpoint_state(state, strict = TRUE)
  invisible(con)
}
