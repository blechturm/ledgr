#' Snapshot info
#'
#' Returns snapshot metadata plus computed row counts for bars and instruments.
#' This function does not mutate the database.
#'
#' Timestamps are returned as ISO8601 UTC strings with trailing `Z`.
#' Call it as `ledgr_snapshot_info(snapshot)` for a `ledgr_snapshot` handle, or
#' as `ledgr_snapshot_info(con, snapshot_id)` for a raw DuckDB connection.
#'
#' @param con A DBI connection to DuckDB or a `ledgr_snapshot`.
#' @param snapshot_id Snapshot id (must exist) when `con` is a connection.
#' @return A 1-row tibble with:
#'   snapshot_id, status, created_at_utc, sealed_at_utc, snapshot_hash,
#'   hash_rule_version, verified_in_process,
#'   bar_count, instrument_count, off_session_bar_count, start_date, end_date,
#'   metadata, error_msg.
#'
#' `bar_count` and `instrument_count` are live counts from the snapshot tables.
#' `off_session_bar_count` counts sealed bars that fall on no declared
#' open-session close; they are never a pulse of an availability-aware run, and
#' [ledgr_snapshot_quarantine()] lists them with reason `off_session_bar`.
#' `start_date` and `end_date` are parsed from seal metadata when present.
#' `metadata[[1]]` contains the named record, including your own notes.
#' A recorded `n_bars` or `n_instruments` can differ from the live count.
#' These notes are outside `snapshot_hash`. Verification covers sealed
#' inputs and their declared evidence. It cannot authenticate a vendor.
#' `verified_in_process` is `TRUE` only when the current process holds the
#' exact snapshot-store, snapshot-id, stored-root, and rule tuple in its private
#' PID-bound verified set. Reading metadata does not establish that proof, and
#' the value is never persisted or serialized.
#' @details
#' Errors:
#' - `ledgr_invalid_con` if `con` is not a valid DBI connection.
#' - `ledgr_invalid_args` if `snapshot_id` is not a non-empty character scalar.
#' - `LEDGR_SNAPSHOT_NOT_FOUND` if `snapshot_id` does not exist.
#'
#' @section Articles:
#' Durable experiment stores:
#' `vignette("experiment-store", package = "ledgr")`
#' `system.file("doc", "experiment-store.html", package = "ledgr")`
#'
#' @examples
#' bars <- ledgr_sim_bars(n_instruments = 1, n_days = 3, seed = 1)
#' snapshot <- ledgr_snapshot_from_df(bars)
#' ledgr_snapshot_info(snapshot)
#' ledgr_snapshot_close(snapshot)
#'
#' db_path <- tempfile(fileext = ".duckdb")
#' con <- ledgr_db_init(db_path)
#' snapshot_id <- ledgr_snapshot_create(
#'   con,
#'   snapshot_id = "snapshot_20200101_000000_abcd"
#' )
#' ledgr_snapshot_info(con, snapshot_id)
#' DBI::dbDisconnect(con, shutdown = TRUE)
#' @export
ledgr_snapshot_info <- function(con, snapshot_id) {
  if (inherits(con, "ledgr_snapshot")) {
    snapshot_id <- con$snapshot_id
    release <- ledgr_snapshot_hold(con)
    on.exit(release(), add = TRUE)
    con <- get_connection(con)
  }
  store_key <- ledgr_source_database(con)$key
  df <- ledgr_snapshot_read_header(con, snapshot_id, with_counts = TRUE)
  df <- ledgr_snapshot_header_times(df)
  df$bar_count <- as.integer(df$bar_count)
  df$instrument_count <- as.integer(df$instrument_count)
  df$hash_rule_version <- as.integer(df$hash_rule_version)
  df$verified_in_process <- ledgr_snapshot_verified_contains(
    store_key,
    snapshot_id,
    df$snapshot_hash[[1L]],
    df$hash_rule_version[[1L]]
  )
  df$off_session_bar_count <- as.integer(DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT COUNT(*) AS n FROM {source}snapshot_observation_quarantine WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR) AND reason = ?"),
    params = list(snapshot_id, ledgr_off_session_reason)
  )$n[[1L]])
  metadata <- ledgr_metadata_read(con, df)
  df$metadata <- list(metadata)
  df$start_date <- ledgr_snapshot_info_meta_chr(metadata, "start_date")
  df$end_date <- ledgr_snapshot_info_meta_chr(metadata, "end_date")
  # A setting left changed while `snapshot_id` was evaluated is refused
  # before the row is returned.
  ledgr_store_settings_check(con)

  tibble::as_tibble(df[, c(
    "snapshot_id",
    "status",
    "created_at_utc",
    "sealed_at_utc",
    "snapshot_hash",
    "hash_rule_version",
    "verified_in_process",
    "bar_count",
    "instrument_count",
    "off_session_bar_count",
    "start_date",
    "end_date",
    "metadata",
    "error_msg"
  ), drop = FALSE])
}

# Feature preparation needs only the status, root and seal metadata. For
# public info, read the header and its live bar and instrument counts together.
ledgr_snapshot_read_header <- function(con, snapshot_id, with_counts = FALSE) {
  ledgr_store_assert_current(con)
  if (!is.character(snapshot_id) || length(snapshot_id) != 1L || is.na(snapshot_id) || !nzchar(snapshot_id)) {
    rlang::abort("`snapshot_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  statement <- if (with_counts) {
    ledgr_sql(con, "
    SELECT
      s.snapshot_id,
      s.status,
      s.created_at_utc,
      s.sealed_at_utc,
      s.snapshot_hash,
      s.hash_rule_version,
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
    WHERE system.main.encode(s.snapshot_id) = system.main.encode(?::VARCHAR)
    ")
  } else {
    ledgr_sql(con, "SELECT status, snapshot_hash, start_date, end_date, price_basis FROM {source}snapshots WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)")
  }
  row <- DBI::dbGetQuery(con, statement, params = list(snapshot_id))
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Snapshot not found: %s", snapshot_id), class = "LEDGR_SNAPSHOT_NOT_FOUND")
  }
  row
}

ledgr_snapshot_info_meta_chr <- function(metadata, field) {
  value <- metadata[[field]]
  if (is.null(value) || length(value) != 1L || is.na(value) || !nzchar(as.character(value))) {
    return(NA_character_)
  }
  if (inherits(value, "POSIXct")) ledgr_normalize_ts_utc(value) else as.character(value)
}

# The first and last sealed bar timestamps inside [start, end] (UTC), one
# aggregate over snapshot_bars (a few ms at Sharadar scale); NA when the range holds no bar.
ledgr_snapshot_bar_range <- function(con, snapshot_id, start_ts_utc, end_ts_utc) {
  as_utc <- function(x) as.POSIXct(ledgr_normalize_ts_utc(x), tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  out <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT MIN(ts_utc) AS first, MAX(ts_utc) AS last FROM {source}snapshot_bars WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR) AND ts_utc >= ? AND ts_utc <= ?"),
    params = list(snapshot_id, as_utc(start_ts_utc), as_utc(end_ts_utc))
  )
  list(first = as.POSIXct(out$first[[1L]], tz = "UTC"), last = as.POSIXct(out$last[[1L]], tz = "UTC"))
}

ledgr_snapshot_header_times <- function(df) {
  df$created_at_utc <- vapply(df$created_at_utc, ledgr_normalize_ts_utc, character(1))
  df$sealed_at_utc <- vapply(
    df$sealed_at_utc,
    function(x) {
      if (is.null(x) || (is.atomic(x) && length(x) == 1 && is.na(x))) return(NA_character_)
      ledgr_normalize_ts_utc(x)
    },
    character(1)
  )
  df
}

# One envelope at seal or explicit open, all envelopes for implicit
# selection. Order sibling checks as in ledgr_snapshot_list().
ledgr_snapshot_metadata_rows <- function(con, snapshot_id) {
  ledgr_store_assert_current(con)
  sql <- ledgr_sql(con, paste(
    "SELECT snapshot_id, status, created_at_utc, sealed_at_utc,",
    paste(names(ledgr_metadata_fields), collapse = ", "),
    ", metadata_mask, user_fingerprint FROM {source}snapshots"
  ))
  if (is.null(snapshot_id)) {
    return(DBI::dbGetQuery(con, paste(sql, "ORDER BY created_at_utc, snapshot_id")))
  }
  row <- DBI::dbGetQuery(con, paste(sql,
    "WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"), params = list(snapshot_id))
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Snapshot not found: %s", snapshot_id), class = "LEDGR_SNAPSHOT_NOT_FOUND")
  }
  row
}
