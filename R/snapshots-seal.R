#' Seal a snapshot (v0.1.1)
#'
#' Transitions a snapshot from `CREATED` to `SEALED` and stores a deterministic
#' `snapshot_hash` in a single DuckDB transaction.
#'
#' Snapshot mutability rule: sealing computes the hash while status is
#' `CREATED`. Calling `ledgr_snapshot_seal()` again on an already sealed
#' snapshot is idempotent: it ensures the current-process proof, returns the
#' existing snapshot hash, and does not mutate snapshot contents. After
#' sealing, snapshot write operations must be rejected by ledgr code paths.
#' When basic metadata such as `start_date`, `end_date`, `n_bars`, or
#' `n_instruments` is missing, sealing derives it from the imported snapshot
#' tables. Metadata does not contribute to `snapshot_hash`.
#'
#' @param con A DBI connection to DuckDB or a `ledgr_snapshot`.
#' @param snapshot_id Snapshot id (must exist and be status `CREATED` or
#'   `SEALED`) when `con` is a connection.
#' @return The computed snapshot hash (`character(1)`) when called with a DBI
#'   connection and `snapshot_id`. When called with a `ledgr_snapshot` handle,
#'   returns an invisible list with `$hash` and `$snapshot`.
#' @details
#' Errors:
#' - `LEDGR_SNAPSHOT_NOT_FOUND` if `snapshot_id` does not exist.
#' - Already sealed snapshots ensure and return their existing hash
#'   idempotently.
#' - `LEDGR_SNAPSHOT_NOT_MUTABLE` if the snapshot status is not `CREATED`.
#' - `LEDGR_SNAPSHOT_EMPTY` if there are 0 bars or 0 instruments.
#' - `LEDGR_SNAPSHOT_REFERENTIAL_INTEGRITY` if bars reference missing instruments.
#' - `LEDGR_SNAPSHOT_OHLC_INVALID` if OHLC bars are internally inconsistent,
#'   with subclass `ledgr_ohlc_non_positive` when a price is zero or negative.
#' - `LEDGR_SNAPSHOT_SEAL_FAILED` on hashing/transaction failures (snapshot is marked `FAILED`).
#'
#' @section Articles:
#' Durable experiment stores:
#' `vignette("experiment-store", package = "ledgr")`
#' `system.file("doc", "experiment-store.html", package = "ledgr")`
#'
#' @examples
#' db_path <- tempfile(fileext = ".duckdb")
#' con <- ledgr_db_init(db_path)
#' snapshot_id <- ledgr_snapshot_create(
#'   con,
#'   snapshot_id = "snapshot_20200101_000000_abcd"
#' )
#' DBI::dbAppendTable(con, "snapshot_instruments", data.frame(
#'   snapshot_id = snapshot_id,
#'   instrument_id = "AAA",
#'   symbol = "AAA",
#'   currency = "USD",
#'   asset_class = "EQUITY",
#'   multiplier = 1,
#'   tick_size = 0.01,
#'   source_text = NA_character_
#' ))
#' DBI::dbAppendTable(con, "snapshot_bars", data.frame(
#'   snapshot_id = snapshot_id,
#'   instrument_id = "AAA",
#'   ts_utc = as.POSIXct(
#'     c("2020-01-01", "2020-01-02"),
#'     tz = "UTC"
#'   ),
#'   open = c(100, 101),
#'   high = c(101, 102),
#'   low = c(99, 100),
#'   close = c(100, 101),
#'   volume = 1000
#' ))
#' ledgr_snapshot_seal(con, snapshot_id)
#' DBI::dbDisconnect(con, shutdown = TRUE)
#' @export
ledgr_snapshot_seal <- function(con, snapshot_id) {
  snapshot_obj <- NULL
  if (inherits(con, "ledgr_snapshot")) {
    snapshot_obj <- con
    snapshot_id <- con$snapshot_id
    release <- ledgr_snapshot_hold(con)
    on.exit(release(), add = TRUE)
    con <- get_connection(con)
  }
  if (!DBI::dbIsValid(con)) {
    rlang::abort("`con` must be a valid DBI connection.", class = "ledgr_invalid_con")
  }
  ledgr_store_assert_current(con)
  if (!is.character(snapshot_id) || length(snapshot_id) != 1 || is.na(snapshot_id) || !nzchar(snapshot_id)) {
    rlang::abort("`snapshot_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }

  snap <- DBI::dbGetQuery(
    con,
    paste(
      "SELECT status, snapshot_hash, sealed_at_utc, hash_rule_version",
      ledgr_sql(con, "FROM {source}snapshots WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)")
    ),
    params = list(snapshot_id)
  )
  if (nrow(snap) != 1) {
    rlang::abort(sprintf("Snapshot not found: %s", snapshot_id), class = "LEDGR_SNAPSHOT_NOT_FOUND")
  }

  status <- snap$status[[1]]
  if (identical(status, "SEALED")) {
    hash <- ledgr_snapshot_ensure_verified(
      con,
      snapshot_id
    )
    # A setting left changed while `snapshot_id` was evaluated is refused
    # before the stored hash is returned as proved.
    ledgr_store_settings_check(con)
    if (!is.null(snapshot_obj)) {
      snapshot_obj$metadata$snapshot_hash <- hash
      return(invisible(list(hash = hash, snapshot = snapshot_obj)))
    }
    return(hash)
  }
  if (!identical(status, "CREATED")) {
    rlang::abort(
      sprintf("LEDGR_SNAPSHOT_NOT_MUTABLE: snapshot status must be CREATED to seal (got %s).", status),
      class = "LEDGR_SNAPSHOT_NOT_MUTABLE"
    )
  }

  bar_count <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT COUNT(*) AS n FROM {source}snapshot_bars WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot_id)
  )$n[[1]]
  inst_count <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT COUNT(*) AS n FROM {source}snapshot_instruments WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot_id)
  )$n[[1]]

  if (isTRUE(bar_count == 0L) || isTRUE(inst_count == 0L)) {
    rlang::abort(
      "LEDGR_SNAPSHOT_EMPTY: snapshot must contain at least one bar and one instrument before sealing.",
      class = "LEDGR_SNAPSHOT_EMPTY"
    )
  }

  ledgr_snapshot_validate_for_seal(con, snapshot_id)
  ledgr_snapshot_validate_availability_for_seal(con, snapshot_id)
  metadata <- ledgr_snapshot_metadata_for_seal(con, snapshot_id)

  seal_failed <- function(msg, cause = NULL) {
    # A failure under a setting ledgr refuses says nothing about the snapshot.
    # Leave it CREATED and report the setting, with the seal error as its
    # parent. The marker is best-effort, so a check that cannot run does not
    # stop it.
    setting <- tryCatch(
      ledgr_store_settings_check(
        con,
        parent = rlang::error_cnd("LEDGR_SNAPSHOT_SEAL_FAILED", message = msg, parent = cause)
      ),
      ledgr_duckdb_setting_unsupported = function(e) e,
      error = function(e) NULL
    )
    if (inherits(setting, "condition")) rlang::cnd_signal(setting)
    # Best-effort: mark CREATED snapshot as FAILED with error_msg (no partial seal).
    try(DBI::dbExecute(con, "BEGIN TRANSACTION"), silent = TRUE)
    try(
      DBI::dbExecute(
        con,
        ledgr_sql(con, "
        UPDATE {source}snapshots
        SET status = 'FAILED',
            error_msg = ?,
            sealed_at_utc = NULL,
            snapshot_hash = NULL
        WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)
          AND status = 'CREATED'
        "),
        params = list(msg, snapshot_id)
      ),
      silent = TRUE
    )
    try(DBI::dbExecute(con, "COMMIT"), silent = TRUE)
    invisible(TRUE)
  }

  DBI::dbExecute(con, "BEGIN TRANSACTION")
  on.exit(try(DBI::dbExecute(con, "ROLLBACK"), silent = TRUE), add = TRUE)

  hash <- tryCatch(
    ledgr_snapshot_hash(con, snapshot_id),
    error = function(e) {
      msg <- sprintf("LEDGR_SNAPSHOT_SEAL_FAILED: %s", conditionMessage(e))
      try(DBI::dbExecute(con, "ROLLBACK"), silent = TRUE)
      ledgr_snapshot_verified_remove(ledgr_source_database(con)$key, snapshot_id)
      if (inherits(e, "ledgr_snapshot_hash_engine_incompatible")) stop(e)
      seal_failed(msg, e)
      rlang::abort(msg, class = "LEDGR_SNAPSHOT_SEAL_FAILED", parent = e)
    }
  )

  ledgr_metadata_update(con, snapshot_id, metadata)
  sealed_at_iso <- format(as.POSIXct(Sys.time(), tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

  DBI::dbExecute(
    con,
    ledgr_sql(con, "
    UPDATE {source}snapshots
    SET status = 'SEALED',
        sealed_at_utc = CAST(? AS TIMESTAMP),
        snapshot_hash = ?,
        error_msg = NULL
    WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)
      AND status = 'CREATED'
    "),
    params = list(sealed_at_iso, hash, snapshot_id)
  )

  check <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT status, sealed_at_utc, snapshot_hash FROM {source}snapshots WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot_id)
  )
  if (nrow(check) != 1 || !identical(check$status[[1]], "SEALED") || !identical(check$snapshot_hash[[1]], hash) || is.na(check$sealed_at_utc[[1]])) {
    msg <- "LEDGR_SNAPSHOT_SEAL_FAILED: snapshot did not transition to SEALED as expected."
    try(DBI::dbExecute(con, "ROLLBACK"), silent = TRUE)
    seal_failed(msg)
    rlang::abort(msg, class = "LEDGR_SNAPSHOT_SEAL_FAILED")
  }

  # Last statement before the commit: a setting in force rolls the seal back
  # and leaves the snapshot CREATED, with no FAILED marker.
  ledgr_store_settings_check(con)
  DBI::dbExecute(con, "COMMIT")
  on.exit(NULL, add = FALSE)
  ledgr_snapshot_verified_register(
    ledgr_run_database(con)$key,
    snapshot_id,
    hash,
    ledgr_snapshot_content_hash_rule_version
  )
  ledgr_checkpoint_duckdb(con, strict = TRUE)

  if (!is.null(snapshot_obj)) {
    snapshot_obj$metadata <- metadata
    snapshot_obj$metadata$snapshot_hash <- hash
    return(invisible(list(hash = hash, snapshot = snapshot_obj)))
  }

  hash
}

ledgr_snapshot_metadata_for_seal <- function(con, snapshot_id) {
  metadata <- ledgr_metadata_read(con, ledgr_snapshot_metadata_rows(con, snapshot_id))

  bar_stats <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT
      COUNT(*) AS n_bars,
      MIN(ts_utc) AS start_date,
      MAX(ts_utc) AS end_date
    FROM {source}snapshot_bars
    WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)
    "),
    params = list(snapshot_id)
  )
  instrument_count <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT COUNT(*) AS n_instruments FROM {source}snapshot_instruments WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot_id)
  )$n_instruments[[1]]

  put_if_missing <- function(x, name, value) {
    existing <- x[[name]]
    missing <- is.null(existing) ||
      length(existing) == 0L ||
      (length(existing) == 1L && is.atomic(existing) && is.na(existing)) ||
      (is.character(existing) && length(existing) == 1L && !nzchar(existing))
    if (isTRUE(missing)) {
      x[[name]] <- value
    }
    x
  }

  metadata <- put_if_missing(metadata, "n_bars", as.integer(bar_stats$n_bars[[1]]))
  metadata <- put_if_missing(metadata, "n_instruments", as.integer(instrument_count))
  metadata <- put_if_missing(metadata, "start_date", bar_stats$start_date[[1]])
  metadata <- put_if_missing(metadata, "end_date", bar_stats$end_date[[1]])

  hash_rule <- ledgr_snapshot_hash_rule_version(con, snapshot_id)
  if (identical(hash_rule, ledgr_snapshot_content_hash_rule_version)) {
    availability <- ledgr_snapshot_availability_read(con, snapshot_id)
    metadata <- put_if_missing(metadata, "snapshot_hash_rule_version", hash_rule)
    quarantine_count <- as.integer(nrow(ledgr_snapshot_quarantine_counted(
      availability$snapshot_observation_quarantine
    )))
    if (nrow(availability$snapshot_fact_families) > 0L ||
        quarantine_count > 0L) {
      metadata <- put_if_missing(
        metadata,
        "fact_family_count",
        as.integer(nrow(availability$snapshot_fact_families))
      )
      metadata <- put_if_missing(
        metadata,
        "quarantined_observation_count",
        quarantine_count
      )
    }
  }

  metadata
}

ledgr_snapshot_validate_for_seal <- function(con, snapshot_id) {
  missing_inst <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT DISTINCT b.instrument_id
    FROM {source}snapshot_bars b
    LEFT JOIN {source}snapshot_instruments i
      ON system.main.encode(i.snapshot_id) = system.main.encode(b.snapshot_id)
     AND system.main.encode(i.instrument_id) = system.main.encode(b.instrument_id)
    WHERE system.main.encode(b.snapshot_id) = system.main.encode(?::VARCHAR)
      AND i.instrument_id IS NULL
    ORDER BY b.instrument_id
    "),
    params = list(snapshot_id)
  )$instrument_id

  if (length(missing_inst) > 0) {
    rlang::abort(
      sprintf(
        "LEDGR_SNAPSHOT_REFERENTIAL_INTEGRITY: snapshot_bars references instruments absent from snapshot_instruments: %s",
        paste(missing_inst, collapse = ", ")
      ),
      class = "LEDGR_SNAPSHOT_REFERENTIAL_INTEGRITY"
    )
  }

  bad_subsecond <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT instrument_id, ts_utc
    FROM {source}snapshot_bars
    WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)
      AND ts_utc != date_trunc('second', ts_utc)
    ORDER BY instrument_id, ts_utc
    LIMIT 5
    "),
    params = list(snapshot_id)
  )

  if (nrow(bad_subsecond) > 0) {
    examples <- paste(
      paste0(
        bad_subsecond$instrument_id,
        "@",
        format(as.POSIXct(bad_subsecond$ts_utc, tz = "UTC"), "%Y-%m-%dT%H:%M:%OSZ", tz = "UTC")
      ),
      collapse = ", "
    )
    rlang::abort(
      sprintf("LEDGR_SNAPSHOT_SUBSECOND_TS: snapshot_bars contains sub-second timestamps: %s", examples),
      class = c("LEDGR_SNAPSHOT_SUBSECOND_TS", "LEDGR_SUBSECOND_TIMESTAMP")
    )
  }

  bad_ohlc <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "
    SELECT instrument_id, ts_utc, (LEAST(open, high, low, close) <= 0) AS non_positive
    FROM {source}snapshot_bars
    WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)
      AND NOT (
        high >= open
        AND high >= low
        AND high >= close
        AND low <= open
        AND low <= high
        AND low <= close
        AND low > 0
      )
    ORDER BY non_positive DESC, instrument_id, ts_utc
    LIMIT 5
    "),
    params = list(snapshot_id)
  )

  if (nrow(bad_ohlc) > 0 && isTRUE(as.logical(bad_ohlc$non_positive[[1L]]))) {
    examples <- paste(
      paste0(
        bad_ohlc$instrument_id[as.logical(bad_ohlc$non_positive)],
        "@",
        format(as.POSIXct(bad_ohlc$ts_utc[as.logical(bad_ohlc$non_positive)], tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
      ),
      collapse = ", "
    )
    rlang::abort(
      sprintf("LEDGR_SNAPSHOT_OHLC_INVALID: snapshot_bars contains non-positive prices: %s", examples),
      class = c("ledgr_ohlc_non_positive", "LEDGR_SNAPSHOT_OHLC_INVALID")
    )
  }
  if (nrow(bad_ohlc) > 0) {
    examples <- paste(
      paste0(
        bad_ohlc$instrument_id,
        "@",
        format(as.POSIXct(bad_ohlc$ts_utc, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
      ),
      collapse = ", "
    )
    rlang::abort(
      sprintf("LEDGR_SNAPSHOT_OHLC_INVALID: snapshot_bars contains invalid OHLC rows: %s", examples),
      class = "LEDGR_SNAPSHOT_OHLC_INVALID"
    )
  }

  invisible(TRUE)
}
