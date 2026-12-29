#' List snapshots (v0.1.1)
#'
#' Returns snapshot metadata plus computed row counts for bars and instruments.
#' This function does not mutate the database.
#'
#' Timestamps are returned as ISO8601 UTC strings with trailing `Z`.
#'
#' @param con A DBI connection to DuckDB or a path to a DuckDB snapshot file.
#'   This function does not accept a `ledgr_snapshot` object; use
#'   `ledgr_snapshot_info(snapshot)` for a single snapshot handle.
#' @param status Optional status filter (NULL for all, or one/more of
#'   `CREATED`, `SEALED`, `FAILED`).
#' @return A tibble with live counts and a `metadata` list-column of named records.
#' @details
#' Errors:
#' - `ledgr_invalid_con` if `con` is not a valid DBI connection.
#' - `ledgr_invalid_args` if `status` is not NULL or contains invalid values.
#'
#' @examples
#' db_path <- tempfile(fileext = ".duckdb")
#' con <- ledgr_db_init(db_path)
#' ledgr_snapshot_create(con, snapshot_id = "snapshot_20200101_000000_abcd")
#' ledgr_snapshot_list(con)
#' ledgr_snapshot_list(db_path)
#' DBI::dbDisconnect(con, shutdown = TRUE)
#' @export
ledgr_snapshot_list <- function(con, status = NULL) {
  if (missing(con)) {
    rlang::abort("`con` must be a DBI connection or DuckDB file path.", class = "ledgr_invalid_args")
  }

  if (is.character(con) && length(con) == 1 && !is.na(con) && nzchar(con)) {
    db_path <- con
    if (identical(db_path, ":memory:")) {
      rlang::abort("`con` cannot be ':memory:' when passed as a path.", class = "ledgr_invalid_args")
    }
    if (!file.exists(db_path)) {
      rlang::abort(sprintf("Snapshot database file does not exist: %s", db_path), class = "LEDGR_SNAPSHOT_DB_NOT_FOUND")
    }
    opened <- ledgr_store_open(db_path, mode = "open")
    con <- opened$con
    on.exit(ledgr_run_store_close(opened), add = TRUE)
  }

  if (!DBI::dbIsValid(con)) {
    rlang::abort("`con` must be a valid DBI connection or DuckDB file path.", class = "ledgr_invalid_con")
  }
  ledgr_store_assert_current(con)

  allowed <- c("CREATED", "SEALED", "FAILED")
  where_sql <- ""
  params <- list()

  if (!is.null(status)) {
    if (!is.character(status) || length(status) < 1 || anyNA(status) || any(!nzchar(status))) {
      rlang::abort("`status` must be NULL or a non-empty character vector.", class = "ledgr_invalid_args")
    }
    status <- toupper(status)
    bad <- setdiff(unique(status), allowed)
    if (length(bad) > 0) {
      rlang::abort(
        sprintf("Invalid snapshot status filter: %s", paste(bad, collapse = ", ")),
        class = "ledgr_invalid_args"
      )
    }
    placeholders <- paste(rep("?", length(status)), collapse = ", ")
    where_sql <- paste0("WHERE s.status IN (", placeholders, ")")
    params <- as.list(status)
  }

  df <- DBI::dbGetQuery(
    con,
    paste0(
      ledgr_sql(con, "
      SELECT
        s.snapshot_id,
        s.status,
        s.created_at_utc,
        s.sealed_at_utc,
        s.snapshot_hash,
        COALESCE(b.bar_count, 0) AS bar_count,
        COALESCE(i.instrument_count, 0) AS instrument_count,
        s.created_at, s.start_date, s.end_date, s.n_bars, s.n_instruments, s.fact_family_count,
        s.quarantined_observation_count, s.price_basis, s.snapshot_hash_rule_version, s.metadata_mask, s.user_fingerprint,
        s.error_msg
      FROM {source}snapshots s
      LEFT JOIN (
        SELECT system.main.encode(snapshot_id) AS owner_id, COUNT(*) AS bar_count
        FROM {source}snapshot_bars
        GROUP BY owner_id
      ) b
        ON system.main.encode(s.snapshot_id) = b.owner_id
      LEFT JOIN (
        SELECT system.main.encode(snapshot_id) AS owner_id, COUNT(*) AS instrument_count
        FROM {source}snapshot_instruments
        GROUP BY owner_id
      ) i
        ON system.main.encode(s.snapshot_id) = i.owner_id
      "),
      where_sql,
      "
      ORDER BY s.created_at_utc, s.snapshot_id
      "
    ),
    params = params
  )

  if (nrow(df) == 0) {
    ledgr_store_settings_check(con)
    return(tibble::tibble(
      snapshot_id = character(),
      status = character(),
      created_at_utc = character(),
      sealed_at_utc = character(),
      snapshot_hash = character(),
      bar_count = integer(),
      instrument_count = integer(),
      metadata = list(),
      error_msg = character()
    ))
  }

  df <- ledgr_snapshot_header_times(df)
  df$bar_count <- as.integer(df$bar_count)
  df$instrument_count <- as.integer(df$instrument_count)

  df$metadata <- lapply(seq_len(nrow(df)), function(i) ledgr_metadata_read(con, df[i, , drop = FALSE]))
  # A setting left changed while `status` was evaluated would have ordered
  # and filtered the rows above: refuse before returning them.
  ledgr_store_settings_check(con)
  tibble::as_tibble(df[c("snapshot_id", "status", "created_at_utc", "sealed_at_utc", "snapshot_hash",
                         "bar_count", "instrument_count", "metadata", "error_msg")])
}

#' Load an existing sealed snapshot
#'
#' Reopens a snapshot that already exists in a DuckDB file. This is the durable
#' research workflow counterpart to `ledgr_snapshot_from_df()`: create and seal a
#' snapshot once, then load it by path and snapshot id in later R sessions.
#'
#' @param db_path Path to an existing DuckDB file.
#' @param snapshot_id Snapshot id to load. The snapshot must exist and be
#'   `SEALED`.
#' @param verify Logical scalar. If `TRUE`, recompute the complete current-rule
#'   snapshot hash and compare it with the stored hash before returning, even
#'   when this process already verified the same snapshot tuple. If `FALSE`,
#'   opening is metadata-only; the first snapshot-dependent use verifies cold.
#' @return A lazy `ledgr_snapshot` object.
#' @details
#' `ledgr_snapshot_open()` never creates or overwrites snapshots. It only returns
#' a handle to an existing sealed snapshot. Closing the returned object releases
#' its DuckDB connection; it does not delete the database file.
#'
#' @section Articles:
#' Durable experiment stores:
#' `vignette("experiment-store", package = "ledgr")`
#' `system.file("doc", "experiment-store.html", package = "ledgr")`
#'
#' @examples
#' db_path <- tempfile(fileext = ".duckdb")
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102),
#'   high = c(101, 102, 103),
#'   low = c(99, 100, 101),
#'   close = c(100, 101, 102),
#'   volume = 1000
#' )
#' snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
#' snapshot_id <- snapshot$snapshot_id
#' ledgr_snapshot_close(snapshot)
#'
#' snapshot <- ledgr_snapshot_open(db_path, snapshot_id, verify = TRUE)
#' ledgr_snapshot_info(snapshot)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_snapshot_open <- function(db_path, snapshot_id = NULL, verify = FALSE) {
  if (!is.character(db_path) || length(db_path) != 1 || is.na(db_path) || !nzchar(db_path)) {
    rlang::abort("`db_path` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  if (identical(db_path, ":memory:")) {
    rlang::abort("`db_path` cannot be ':memory:' when loading an existing snapshot.", class = "ledgr_invalid_args")
  }
  if (!file.exists(db_path)) {
    rlang::abort(sprintf("Snapshot database file does not exist: %s", db_path), class = "LEDGR_SNAPSHOT_DB_NOT_FOUND")
  }
  if (!is.logical(verify) || length(verify) != 1 || is.na(verify)) {
    rlang::abort("`verify` must be TRUE or FALSE.", class = "ledgr_invalid_args")
  }

  con <- ledgr_held_store(db_path)
  if (is.null(con)) {
    opened <- ledgr_store_open(db_path, mode = "open")
    con <- opened$con
    on.exit(ledgr_run_store_close(opened), add = TRUE)
  }
  record <- ledgr_snapshot_open_record(con, snapshot_id)
  snapshot_id <- record$snapshot_id

  if (isTRUE(verify)) {
    ledgr_snapshot_ensure_verified(
      con,
      snapshot_id,
      force = TRUE,
      corruption_class = "ledgr_invalid_snapshot",
      corruption_message = "Snapshot hash mismatch; snapshot may be corrupted."
    )
  }

  new_ledgr_snapshot(db_path = db_path, snapshot_id = snapshot_id, metadata = record$metadata)
}

# Opening a handle needs recorded metadata, never a live inventory. Keep
# implicit selection as strict as listing, including unsealed siblings.
ledgr_snapshot_open_record <- function(con, snapshot_id) {
  if (!is.null(snapshot_id) &&
      (!is.character(snapshot_id) || length(snapshot_id) != 1L || is.na(snapshot_id) || !nzchar(snapshot_id))) {
    rlang::abort("`snapshot_id` must be NULL or a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  rows <- ledgr_snapshot_metadata_rows(con, snapshot_id)
  rows <- ledgr_snapshot_header_times(rows)
  metadata <- lapply(seq_len(nrow(rows)), function(i) ledgr_metadata_read(con, rows[i, , drop = FALSE]))
  if (is.null(snapshot_id)) {
    selected <- which(rows$status == "SEALED")
    if (length(selected) == 1L) {
      snapshot_id <- rows$snapshot_id[[selected]]
      if (is.na(snapshot_id) || !nzchar(snapshot_id)) {
        rlang::abort("`snapshot_id` must be NULL or a non-empty character scalar.", class = "ledgr_invalid_args")
      }
    } else if (length(selected) == 0L) {
      rlang::abort(
        "No SEALED snapshots found in this DuckDB file. Use ledgr_snapshot_list(db_path) to inspect available snapshots.",
        class = "ledgr_snapshot_not_found"
      )
    } else {
      rlang::abort(
        "Multiple SEALED snapshots found. Supply `snapshot_id`; inspect candidates with ledgr_snapshot_list(db_path).",
        class = "ledgr_snapshot_id_required"
      )
    }
  } else {
    selected <- 1L
    if (!identical(rows$status[[1L]], "SEALED")) {
      rlang::abort(
        sprintf("Snapshot '%s' must be SEALED to load; current status is %s.", snapshot_id, rows$status[[1L]]),
        class = "LEDGR_SNAPSHOT_NOT_SEALED"
      )
    }
  }
  list(snapshot_id = snapshot_id, metadata = metadata[[selected]])
}
