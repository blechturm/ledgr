stopifnot(Sys.getenv("LEDGR_INTERNAL_DEBUG") == "1", nzchar(Sys.getenv("TMPDIR")))
library(ledgr)
library(DBI)

main <- function() {
  scratch <- tempfile("cut70-statements-")
  stopifnot(dir.create(scratch))
  on.exit(unlink(scratch, recursive = TRUE))
  path <- file.path(scratch, "resume.duckdb")
  con <- ledgr_db_init(path)
  on.exit(dbDisconnect(con, shutdown = FALSE), add = TRUE, after = FALSE)
  peer <- dbConnect(duckdb::duckdb(dbdir = path))
  on.exit(dbDisconnect(peer, shutdown = FALSE), add = TRUE, after = FALSE)
  ns <- asNamespace("ledgr")
  change <- function(statement) invisible(dbExecute(peer, statement))
  observe <- function(label, value) cat(sprintf("%s = %s\n", label, paste(value, collapse = " | ")))
  settings <- function() unlist(dbGetQuery(con, paste(
    "SELECT current_setting('default_order'), current_setting('default_null_order'),",
    "current_setting('default_collation')"
  )), use.names = FALSE)
  outcome <- function(expr) tryCatch({force(expr); "ok"}, error = function(e) class(e)[[1L]])

  observe("ledgr / duckdb / debug", c(as.character(packageVersion("ledgr")), as.character(packageVersion("duckdb")), "1"))
  ledgr_snapshot_create(con, "Alpha")
  ledgr_snapshot_create(con, "alpha")
  dates <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2
  for (id in c("Alpha", "alpha")) {
    close <- if (id == "Alpha") c(11, 12) else 23
    at <- if (id == "Alpha") dates[1:2] else dates[3L]
    dbAppendTable(con, "snapshot_bars", data.frame(
      snapshot_id = id, instrument_id = "X", ts_utc = at,
      open = close, high = close, low = close, close = close, volume = 100
    ))
  }
  axis <- function() format(ns$ledgr_pulse_timestamps(
    con, "Alpha", "X", "2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z"
  ), "%Y-%m-%d", tz = "UTC")
  marks <- function() as.numeric(ns$ledgr_derived_state_availability_marks(
    con, "'X'", "X", dates, dates[[3L]], "Alpha", dates
  ))
  baseline_settings <- settings()
  baseline_axis <- axis()
  baseline_marks <- marks()
  change("SET default_order = 'DESC'")
  reversed <- axis()
  protected_axis <- dbGetQuery(con, paste(
    "SELECT DISTINCT ts_utc FROM snapshot_bars WHERE encode(snapshot_id) = encode('Alpha')",
    "AND encode(instrument_id) IN (encode('X')) ORDER BY ts_utc ASC NULLS LAST"
  ))$ts_utc
  change("RESET default_order")
  observe("pulse query before / descending", c(baseline_axis, reversed))
  stopifnot(identical(reversed, rev(baseline_axis)),
            identical(format(protected_axis, "%Y-%m-%d", tz = "UTC"), baseline_axis),
            identical(settings(), baseline_settings))

  change("SET default_collation = 'nocase'")
  changed_marks <- marks()
  protected_marks <- dbGetQuery(con, paste(
    "SELECT close FROM snapshot_bars WHERE encode(snapshot_id) = encode('Alpha')",
    "AND encode(instrument_id) IN (encode('X')) ORDER BY ts_utc ASC NULLS LAST"
  ))$close
  change("RESET default_collation")
  observe("marks before / nocase / byte-key control", c(baseline_marks, changed_marks, protected_marks))
  stopifnot(identical(baseline_marks, c(11, 12, 12)), identical(changed_marks, c(11, 12, 23)),
            identical(protected_marks, baseline_marks[1:2]), identical(settings(), baseline_settings))

  dbExecute(con, "ATTACH ':memory:' AS \"r\u00e9sum\u00e9\"")
  dbExecute(con, "CREATE TABLE \"r\u00e9sum\u00e9\".main.only_decoy(i INTEGER)")
  valid <- outcome(ledgr_validate_schema(con))
  change("SET default_collation = 'noaccent'")
  catalogues <- unique(dbGetQuery(con, paste(
    "SELECT table_catalog FROM system.information_schema.tables",
    "WHERE table_catalog = 'resume' AND table_schema = 'main'",
    "ORDER BY encode(table_catalog) ASC"
  ))$table_catalog)
  changed_schema <- outcome(ledgr_validate_schema(con))
  change("RESET default_collation")
  observe("catalogue predicate under noaccent", catalogues)
  observe("schema validation before / noaccent", c(valid, changed_schema))
  stopifnot(identical(valid, "ok"), length(catalogues) == 2L, changed_schema != "ok",
            identical(settings(), baseline_settings))

  divide <- function() unlist(dbGetQuery(con, paste(
    "SELECT 3 / 2 AS integer_operands,",
    "3::DOUBLE / NULLIF(2::DOUBLE, 0) - 1 AS drawdown_shape,",
    "3::DOUBLE / NULLIF(0::DOUBLE, 0) - 1 AS zero_peak"
  )), use.names = FALSE)
  baseline_divide <- divide()
  dbExecute(con, "SET integer_division = true")
  dbExecute(con, "SET ieee_floating_point_ops = false")
  changed_divide <- divide()
  dbExecute(con, "RESET integer_division")
  dbExecute(con, "RESET ieee_floating_point_ops")
  observe("division before / changed", c(baseline_divide, changed_divide))
  stopifnot(identical(baseline_divide, c(1.5, 0.5, NA_real_)),
            identical(changed_divide, c(1, 0.5, NA_real_)))
}

main()
