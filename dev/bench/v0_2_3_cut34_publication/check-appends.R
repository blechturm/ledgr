# Cut 34 dev check (LDG-3330), outside the test suite: a public durable run
# whose cash dividends interleave with fills, with no opening position, must
# reach the store as one ledger_events append below the 65,536-row bound, in
# event-sequence order. The contract only asks for batches of at most 65,536
# rows; this check records the implementation property the cut adds. It fails
# on a build that flushes once per fill or corporate-action run.
# Usage: Rscript --vanilla check-appends.R [<library holding the ledgr build>]
lib <- commandArgs(trailingOnly = TRUE)
if (length(lib)) library(ledgr, lib.loc = lib[[1L]]) else library(ledgr)
options(ledgr.debug = FALSE)

days <- 8L
close <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * (seq_len(days) - 1L)
bars <- data.frame(instrument_id = "AAA", ts_utc = close, open = 10, high = 10, low = 10, close = 10,
                   volume = 1000, stringsAsFactors = FALSE)
known <- as.POSIXct("2019-12-01", tz = "UTC")
sessions <- ledgr_facts_sessions(data.frame(session_date = as.Date("2020-01-01") + seq_len(days) - 1L,
  status = "open", session_open = "09:30:00", session_close = "16:00:00", knowledge_time = known),
  "V", timezone = "UTC", knowledge = "evidenced")
paid <- 2:7
dividends <- ledgr_facts_equity_corporate_actions(data.frame(fact_id = paste0("dividend-", paid),
  subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = close[paid],
  effective_time = close[paid], knowledge_time = known, complete = TRUE,
  provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE,
  source = "declared"))
snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "AAA"),
  facts = ledgr_facts(sessions, dividends), price_basis = "split_adjusted",
  db_path = tempfile(fileext = ".duckdb"))
# Hold one share on odd days and two on even days: a fill at every pulse and
# a held position at every dividend.
exp <- ledgr_experiment(snapshot, function(ctx, params) {
  c(AAA = if (as.integer(substr(as.character(ctx$ts_utc), 9L, 10L)) %% 2L == 1L) 1 else 2)
}, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())

seen <- new.env(parent = emptyenv())
seen$appends <- list()
assign(".cut34_appends", seen, envir = .GlobalEnv)
invisible(suppressMessages(trace("dbAppendTable", where = asNamespace("DBI"), print = FALSE, tracer = quote({
  if (identical(name, "ledger_events")) {
    seen <- get(".cut34_appends", envir = .GlobalEnv)
    seen$appends[[length(seen$appends) + 1L]] <- value$event_seq
  }
}))))
run <- ledgr_run(exp, run_id = "cut34-appends")
invisible(suppressMessages(untrace("dbAppendTable", where = asNamespace("DBI"))))
ledger <- as.data.frame(ledgr_results(run, "ledger"))
close(run)
ledgr_snapshot_close(snapshot)

cash <- ledger$source %in% "corporate_action_cash"
alternations <- sum(diff(cash) != 0L)
sizes <- lengths(seen$appends)
cat(sprintf("ledger rows %d (fills %d, cash rows %d), fill/cash alternations %d, ledger_events appends %d (rows %s)\n",
  nrow(ledger), sum(!cash), sum(cash), alternations, length(sizes), paste(sizes, collapse = ",")))
# The fixture must interleave, or one append proves nothing.
stopifnot(identical(ledger$event_seq, seq_len(nrow(ledger))), sum(cash) >= 4L, alternations >= 6L)
ok <- length(sizes) == 1L && identical(as.integer(seen$appends[[1L]]), ledger$event_seq)
cat(if (ok) "CUT34_APPENDS_OK\n" else "CUT34_APPENDS_SPLIT\n")
if (!ok) quit(status = 1L)
