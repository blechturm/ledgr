# Run with ONLY ledgr's installed recursive runtime dependencies and base R.
library(ledgr)
ns <- asNamespace("ledgr")
stopifnot(!requireNamespace("yyjsonr", quietly = TRUE),
          !grepl("json", packageDescription("ledgr")$Imports, ignore.case = TRUE),
          !any(grepl("json", ls(ns, all.names = TRUE), ignore.case = TRUE)))
for (name in ls(ns, all.names = TRUE)) {
  obj <- get(name, ns)
  if (is.function(obj)) {
    lines <- deparse(body(obj), width.cutoff = 500L)
    if (name == "ledgr_evidence_input") lines <- gsub("meta_json|provenance_json", "", lines)
    if (any(grepl("json", lines, ignore.case = TRUE))) stop(name)
  }
}
path <- tempfile(fileext = ".duckdb")
bars <- data.frame(instrument_id = "I", ts_utc = as.POSIXct("2024-01-01", tz = "UTC") + 86400 * 0:2,
                   open = 10, high = 10, low = 10, close = 10, volume = 100)
s <- ledgr_snapshot_from_df(bars, db_path = path)
ledgr_snapshot_close(s)
s <- ledgr_snapshot_open(path, verify = TRUE)
con <- ledgr:::get_connection(s)
fields <- DBI::dbGetQuery(con, "SELECT table_name, column_name, data_type FROM information_schema.columns WHERE table_schema='main'")
stopifnot(nrow(fields) > 100L, !any(grepl("json", unlist(fields), ignore.case = TRUE)),
          nrow(ledgr_snapshot_info(s)) == 1L)
ledgr_snapshot_close(s)
cat(length(unique(fields$table_name)), "tables,", nrow(fields), "columns. Native create, seal and verified reopen passed without yyjsonr.\n")
