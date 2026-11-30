# Refusals of test-fold-publication.R recorded from the pin (capture.R).
#
# chunk_*: the production diagnostic writer refuses a chunk size that is not
# one positive integer (ledgr_columnar_diagnostic_writer, LTB-0714).
# repeated_event, repeated_event_seq: a run store holding event_seq 1 of a
# run refuses, at the durable handler's flush, the same event again and a new
# event (another event_id) with event_seq 1 (LTB-0716).
#
# duckdb's constraint conditions carry cli bullets, which rlang renders when
# the message is read. A test reads it under testthat's reproducible output
# (cli.unicode FALSE, an ASCII "i" bullet), and so does this record.
options(cli.unicode = FALSE)
publication_writer <- function(chunk_rows) {
  sink <- list(write_run_diagnostics = function(rows) invisible(TRUE))
  ledgr:::ledgr_columnar_diagnostic_writer("publication", sink, chunk_rows = chunk_rows)
}
# A durable handler on `con` publishing one FILL of event_seq 1. The pin's
# sink also takes an execution mode, read only by its telemetry write.
publication_publish <- function(con, event_id) {
  sink_args <- list(con = con, run_id = "unique-seq", run_wall_start = as.POSIXct("2020-01-01", tz = "UTC"))
  if ("execution_mode" %in% names(formals(ledgr:::ledgr_output_sink_duckdb))) sink_args$execution_mode <- "audit_log"
  handler <- ledgr:::ledgr_output_handler(do.call(ledgr:::ledgr_output_sink_duckdb, sink_args))
  row <- ledgr:::ledgr_accounting_rows(event_id = event_id, run_id = "unique-seq",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 1, event_type = "FILL", instrument_id = "AAA", side = "BUY",
    qty = 1, price = 100, fee = 0, event_seq = 1L, cash_delta = -100, position_delta = 1)
  handler$init_buffers(1L)
  handler$buffer_event(structure(list(status = "WROTE", row = row, cash_delta = -100, position_delta = 1),
                                 class = "ledgr_ledger_write_result"))
  handler$flush_pending()
}
# A fresh store with one CREATED run row and event "unique-seq_first" of
# event_seq 1 published, then the second publication of `event_id`.
publication_repeat <- function(event_id) {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr:::ledgr_create_schema(con)
  DBI::dbExecute(con, paste("INSERT INTO runs (run_id, created_at_utc, engine_version, config_json, config_hash, status,",
    "error_msg) VALUES (?, ?, ?, ?, ?, ?, ?)"), params = list("unique-seq", as.POSIXct("2020-01-01", tz = "UTC"),
    "0.1.0", "{}", "config-hash", "CREATED", NA_character_))
  publication_publish(con, "unique-seq_first")
  publication_publish(con, event_id)
}

cases <- list(
  chunk_zero = function() publication_writer(0L),
  chunk_negative = function() publication_writer(-1L),
  chunk_fractional = function() publication_writer(1.5),
  chunk_na = function() publication_writer(NA_integer_),
  chunk_infinite = function() publication_writer(Inf),
  chunk_nan = function() publication_writer(NaN),
  chunk_two = function() publication_writer(c(1L, 2L)),
  chunk_text = function() publication_writer("7"),
  repeated_event = function() publication_repeat("unique-seq_first"),
  repeated_event_seq = function() publication_repeat("unique-seq_second")
)
