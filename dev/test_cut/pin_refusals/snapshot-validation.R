# Direct seal refusals use two instruments on one whole-second session.
seal_case <- function(update = NULL, instrument = "AAA", append = FALSE) {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr:::ledgr_create_schema(con)
  id <- ledgr::ledgr_snapshot_create(con, "snapshot_20250101_000000_abcd")
  if (!is.null(update)) {
    DBI::dbAppendTable(con, "snapshot_instruments", data.frame(
      snapshot_id = id, instrument_id = c("AAA", "BBB"), symbol = c("AAA", "BBB"),
      currency = "USD", asset_class = "EQUITY", multiplier = 1, tick_size = 0.01,
      meta_json = NA_character_))
    DBI::dbAppendTable(con, "snapshot_bars", data.frame(
      snapshot_id = id, instrument_id = c("BBB", "AAA"),
      ts_utc = as.POSIXct("2020-01-01", tz = "UTC"), open = c(10, 1), high = c(11, 1.1),
      low = c(9, 0.9), close = c(10.5, 1.05), volume = c(100, 200)))
    if (append) {
      DBI::dbAppendTable(con, "snapshot_bars", data.frame(
        snapshot_id = id, instrument_id = "ZZZ", ts_utc = as.POSIXct("2020-01-01", tz = "UTC"),
        open = 1, high = 1, low = 1, close = 1, volume = 1))
    } else {
      DBI::dbExecute(con, paste("UPDATE snapshot_bars", update,
        "WHERE snapshot_id = ? AND instrument_id = ?"), params = list(id, instrument))
    }
  }
  ledgr::ledgr_snapshot_seal(con, id)
}
marker_case <- function(rule) {
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    open = 1, high = 1, low = 1, close = 1, volume = 100)
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "rule-refusal")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  DBI::dbExecute(ledgr:::get_connection(snapshot),
    "UPDATE snapshots SET hash_rule_version = ? WHERE snapshot_id = ?", params = list(rule, snapshot$snapshot_id))
  ledgr:::ledgr_snapshot_verified_reset()
  ledgr::ledgr_snapshot_open(path, snapshot$snapshot_id, verify = TRUE)
}
cases <- list(
  seal_zero = function() seal_case("SET low = 0, close = 0"),
  seal_negative = function() seal_case("SET open = -1, low = -1"),
  seal_high = function() seal_case("SET high = low - 1"),
  seal_low = function() seal_case("SET low = high + 1", instrument = "BBB"),
  seal_subsecond = function() seal_case("SET ts_utc = CAST('2020-01-01 00:00:00.250' AS TIMESTAMP)"),
  seal_instrument = function() seal_case("append", append = TRUE),
  seal_empty = function() seal_case(),
  normalize_subsecond = function() ledgr:::ledgr_snapshot_normalize_ts_utc(
    as.POSIXct("2020-01-01", tz = "UTC") + c(0, 0.5)),
  adapter_subsecond = function() ledgr::ledgr_snapshot_from_df(data.frame(
    instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + c(0.25, 86400),
    open = 1, high = 1, low = 1, close = 1, volume = 1)),
  marker_missing = function() marker_case(NA_integer_),
  marker_one = function() marker_case(1L),
  marker_three = function() marker_case(3L),
  marker_unknown = function() marker_case(99L),
  hash_timestamp_string = function() ledgr:::ledgr_snapshot_hash_encode_time("2020-01-01T00:00:00Z")
)
