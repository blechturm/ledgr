ledgr_run_snapshot_guard <- function(con,
                                     snapshot_id,
                                     instrument_ids,
                                     start_ts_utc,
                                     end_ts_utc,
                                     fail_run,
                                     availability_active = FALSE) {
  ids_sql <- paste(
    DBI::dbQuoteString(con, instrument_ids),
    collapse = ", "
  )
  missing_inst <- DBI::dbGetQuery(
    con,
    paste0(
      "SELECT u.instrument_id FROM ",
      "(SELECT UNNEST([", ids_sql, "]) AS instrument_id) u ",
      ledgr_sql(con, "LEFT JOIN {source}snapshot_instruments si "),
      "ON si.instrument_id = u.instrument_id AND si.snapshot_id = ? ",
      "WHERE si.instrument_id IS NULL"
    ),
    params = list(snapshot_id)
  )$instrument_id
  if (length(missing_inst) > 0) {
    fail_run(
      paste0(
        "LEDGR_SNAPSHOT_COVERAGE_ERROR: universe instruments not present ",
        "in snapshot_instruments: ", paste(missing_inst, collapse = ", ")
      ),
      class = "LEDGR_SNAPSHOT_COVERAGE_ERROR"
    )
  }

  start_iso <- ledgr_normalize_ts_utc(start_ts_utc)
  end_iso <- ledgr_normalize_ts_utc(end_ts_utc)
  start_str <- sub("Z$", "", sub("T", " ", start_iso))
  end_str <- sub("Z$", "", sub("T", " ", end_iso))

  pulses <- DBI::dbGetQuery(
    con,
    paste0(
      ledgr_sql(con, "SELECT DISTINCT ts_utc FROM {source}snapshot_bars "),
      "WHERE snapshot_id = ? AND instrument_id IN (", ids_sql, ") ",
      "AND ts_utc >= CAST(? AS TIMESTAMP) ",
      "AND ts_utc <= CAST(? AS TIMESTAMP) ",
      "ORDER BY ts_utc"
    ),
    params = list(snapshot_id, start_str, end_str)
  )$ts_utc
  if (length(pulses) == 0) {
    fail_run(
      paste0(
        "LEDGR_SNAPSHOT_COVERAGE_ERROR: no bars found in snapshot for ",
        "requested universe/time range."
      ),
      class = "LEDGR_SNAPSHOT_COVERAGE_ERROR"
    )
  }
  if (!isTRUE(availability_active) && length(pulses) < 2L) {
    fail_run(
      paste0(
        "Execution window must contain at least two pulses for next-bar ",
        "fill semantics."
      ),
      class = "ledgr_run_window_too_short"
    )
  }

  invisible(TRUE)
}
