# Investigation B probe: a peer changes an instance setting between two of
# ledgr's statements, on a connection ledgr opened itself.
#
# Usage: Rscript --vanilla dev/spikes/shared_settings/between.R <ledgr library> <out dir> [pin] [<library to put first>]
#
# Writes between_<ledgr build>_duckdb<version>[_pinned].csv. One process,
# serial, one disposable store in tempdir(), seconds.
#
# Two runs differ only in the case of their ID ("Alpha", "alpha") and in
# cash. The equity of "Alpha" is read through its live handle. A trace hook
# at the start of the internal reader makes the peer execute SET after the
# public call has been admitted and before its SELECT: the between-statement
# case. `pin` is the candidate repair as a positive control, changing no
# installed code: a second hook on the package's one connection opener sets
# three SESSION-scoped values on every connection ledgr opens.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 2L)
extra <- a[-(1:2)]
pin <- "pin" %in% extra
extra <- setdiff(extra, "pin")
if (length(extra)) .libPaths(c(normalizePath(extra[[1L]], winslash = "/"), .libPaths()))
lib <- normalizePath(a[[1L]], winslash = "/"); out_dir <- a[[2L]]
stopifnot(dir.exists(out_dir))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
tag <- sprintf("%s_duckdb%s%s", build, as.character(utils::packageVersion("duckdb")), if (pin) "_pinned" else "")
ns <- asNamespace("ledgr")
if (pin) suppressMessages(trace("ledgr_open_duckdb_with_retry", where = ns, print = FALSE,
  exit = quote({
    opened_now <- returnValue()
    for (statement in c("SET SESSION default_order = 'ASC'", "SET SESSION default_null_order = 'NULLS_LAST'",
      "SET SESSION default_collation = ''")) DBI::dbExecute(opened_now$con, statement)
  })))

path <- tempfile(fileext = ".duckdb")
pit <- ledgr_sim_pit_inputs(c("AAA", "BBB"), from = "2024-01-02", to = "2024-01-12", seed = 7L, cases = character())
sessions <- ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC")
snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path, snapshot_id = "plain",
  facts = ledgr_facts(sessions))
hold_first <- function(ctx, params) {
  target <- ctx$flat()
  target[1L] <- 1
  target
}
run <- function(cash, id) ledgr_run(ledgr_experiment(snapshot, hold_first, opening = ledgr_opening(cash = cash),
  cost_model = ledgr_cost_zero()), run_id = id)
book <- run(1e6, "Alpha")
other <- run(2e6, "alpha")
control <- as.data.frame(ledgr_results(book, "equity"))
lower <- as.data.frame(ledgr_results(other, "equity"))
stopifnot(nrow(control) > 1L, !any(control$equity == lower$equity))
close(other)

owned <- get("ledgr_snapshot_connection", envir = ns)(snapshot)$con
peer <- DBI::dbConnect(owned@driver)
armed <- ""
interleave <- function() if (nzchar(armed)) DBI::dbExecute(peer, paste("SET", armed))
suppressMessages(trace("ledgr_backtest_equity", tracer = bquote((.(interleave))()), print = FALSE, where = ns))
observe <- function(setting, phase) {
  answer <- tryCatch(as.data.frame(ledgr_results(book, "equity")), error = function(e) class(e)[[1L]])
  if (is.character(answer)) return(data.frame(setting, phase, rows = NA_integer_, run_ids = paste("REFUSED:", answer),
    other_book_rows = NA_integer_, equals_control = FALSE, peer_value = NA_character_, stringsAsFactors = FALSE))
  data.frame(setting, phase, rows = nrow(answer), run_ids = paste(unique(answer$run_id), collapse = "/"),
    other_book_rows = sum(answer$equity %in% lower$equity),
    equals_control = identical(answer$equity, control$equity) && identical(as.numeric(answer$ts_utc), as.numeric(control$ts_utc)),
    peer_value = as.character(DBI::dbGetQuery(peer, sprintf("SELECT current_setting('%s') AS v", trimws(sub("=.*", "", setting))))$v),
    stringsAsFactors = FALSE)
}
out <- list()
for (setting in c("default_collation = 'nocase'", "default_order = 'DESC'", "default_null_order = 'NULLS_FIRST'")) {
  out[[length(out) + 1L]] <- observe(setting, "before")
  armed <- setting
  out[[length(out) + 1L]] <- observe(setting, "peer SET between ledgr's statements")
  armed <- ""
  out[[length(out) + 1L]] <- observe(setting, "next call, setting still in force")
  DBI::dbExecute(peer, paste("RESET", trimws(sub("=.*", "", setting))))
  out[[length(out) + 1L]] <- observe(setting, "after RESET")
}
suppressMessages(untrace("ledgr_backtest_equity", where = ns))
DBI::dbDisconnect(peer)
close(book)
ledgr_snapshot_close(snapshot)

result <- do.call(rbind, out)
result$pinned <- pin; result$build <- build; result$duckdb <- as.character(utils::packageVersion("duckdb"))
utils::write.csv(result, file.path(out_dir, sprintf("between_%s.csv", tag)), row.names = FALSE, fileEncoding = "UTF-8")
print(result[c("setting", "phase", "rows", "run_ids", "other_book_rows", "equals_control", "peer_value")], row.names = FALSE, right = FALSE)
