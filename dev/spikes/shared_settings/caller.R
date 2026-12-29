# Investigation B, second part: entry points that take the caller's own
# connection. A session pin cannot be used there without changing the
# caller's connection. What do these entry points do today under a caller
# setting, can caller code run between their statements, and would a second
# connection derived from the caller's be a way out?
#
# Usage: Rscript --vanilla dev/spikes/shared_settings/caller.R <ledgr library> <out dir> [<library to put first>]
# Writes caller_<build>_duckdb<version>.csv and derived_duckdb<version>.csv.
# One process, disposable store, a few seconds.

a <- commandArgs(trailingOnly = TRUE)
if (length(a) >= 3L) .libPaths(c(normalizePath(a[[3L]], winslash = "/"), .libPaths()))
lib <- normalizePath(a[[1L]], winslash = "/"); out_dir <- a[[2L]]
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
duck <- as.character(utils::packageVersion("duckdb"))
attempt <- function(expr) tryCatch(expr, error = function(e) paste("REFUSED:", class(e)[[1L]]))
key <- function(x) if (is.character(x) && length(x) == 1L && startsWith(x, "REFUSED")) x else
  substr(digest::digest(x, algo = "sha256"), 1L, 12L)

# A store made the ordinary way, then closed, then opened by the caller.
ids <- c("Alpha", "alpha", "BETA", "beta")
pit <- ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-19", seed = 7L, cases = character())
path <- tempfile(fileext = ".duckdb")
snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path, snapshot_id = "shared",
  facts = ledgr_facts(ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC")))
make <- function(cash) ledgr_experiment(snapshot, function(ctx, params) {
  target <- ctx$flat(); target[c(1L, length(target))] <- c(1, 2); target
}, opening = ledgr_opening(cash = cash), cost_model = ledgr_cost_zero())
close(ledgr_run(make(1e6), run_id = "Alpha")); close(ledgr_run(make(2e6), run_id = "alpha"))
ledgr_snapshot_close(snapshot)

con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
signalled <- 0L
entries <- list(
  "ledgr_snapshot_list(con)" = function() as.data.frame(ledgr_snapshot_list(con)),
  "ledgr_snapshot_info(con, id)" = function() unclass(ledgr_snapshot_info(con, "shared")),
  "ledgr_validate_schema(con)" = function() ledgr_validate_schema(con),
  "ledgr_state_reconstruct('Alpha', con)" = function() ledgr_state_reconstruct("Alpha", con),
  "ledgr_state_reconstruct('alpha', con)" = function() ledgr_state_reconstruct("alpha", con),
  "ledgr_snapshot_create(con)" = function() { ledgr_snapshot_create(con, snapshot_id = paste0("low_", sample.int(1e9, 1L))); "created" }
)
call_entry <- function(f) {
  signalled <<- 0L
  value <- attempt(withCallingHandlers(f(), message = function(m) { signalled <<- signalled + 1L; invokeRestart("muffleMessage") },
    warning = function(w) { signalled <<- signalled + 1L; invokeRestart("muffleWarning") }))
  list(value = key(value), signalled = signalled)
}
rows <- list()
baseline <- lapply(entries, call_entry)
for (setting in c("none", "default_order = 'DESC'", "default_collation = 'nocase'")) {
  if (setting != "none") DBI::dbExecute(con, paste("SET", setting))
  for (name in names(entries)) {
    now <- call_entry(entries[[name]])
    after <- if (setting == "none") "" else as.character(DBI::dbGetQuery(con,
      sprintf("SELECT current_setting('%s') AS s", trimws(sub("=.*", "", setting))))$s)
    rows[[length(rows) + 1L]] <- data.frame(entry = name, setting = setting, observed = now$value,
      same_as_none = identical(now$value, baseline[[name]]$value) || name == "ledgr_snapshot_create(con)" && now$value == key("created"),
      conditions_signalled_during_call = now$signalled, caller_setting_after = after, stringsAsFactors = FALSE)
  }
  if (setting != "none") DBI::dbExecute(con, paste("RESET", trimws(sub("=.*", "", setting))))
}
result <- do.call(rbind, rows)
result$ledgr <- build; result$duckdb <- duck
utils::write.csv(result, file.path(out_dir, sprintf("caller_%s_duckdb%s.csv", build, duck)), row.names = FALSE, fileEncoding = "UTF-8")
options(width = 200)
print(result[1:6], row.names = FALSE, right = FALSE)

# Would a second connection derived from the caller's be a way out?
derived <- attempt(DBI::dbConnect(con@driver))
notes <- list()
say <- function(question, answer) notes[[length(notes) + 1L]] <<- data.frame(question = question, answer = as.character(answer),
  stringsAsFactors = FALSE)
say("a second connection can be opened from the caller's connection", !is.character(derived))
if (!is.character(derived)) {
  DBI::dbExecute(con, "SET default_order = 'DESC'"); DBI::dbExecute(con, "SET default_collation = 'nocase'")
  for (s in c("SET SESSION default_order = 'ASC'", "SET SESSION default_null_order = 'NULLS_LAST'", "SET SESSION default_collation = ''")) DBI::dbExecute(derived, s)
  q <- "SELECT run_id FROM runs WHERE run_id = 'Alpha' ORDER BY run_id"
  say("pinned derived connection: rows matching run_id = 'Alpha' under the caller's nocase", nrow(DBI::dbGetQuery(derived, q)))
  say("caller's own connection: rows matching run_id = 'Alpha' under its nocase", nrow(DBI::dbGetQuery(con, q)))
  say("caller still sees its own settings", paste(DBI::dbGetQuery(con, "SELECT current_setting('default_order') AS a, current_setting('default_collation') AS b"), collapse = "/"))
  DBI::dbExecute(con, "RESET default_order"); DBI::dbExecute(con, "RESET default_collation")
  DBI::dbExecute(con, "CREATE TEMP TABLE caller_temp AS SELECT 1 AS x")
  say("derived connection sees the caller's temporary table", !is.character(attempt(DBI::dbGetQuery(derived, "SELECT * FROM caller_temp"))))
  DBI::dbBegin(con)
  DBI::dbExecute(con, "CREATE TABLE in_caller_transaction AS SELECT 1 AS x")
  say("derived connection sees a table the caller created in an open transaction", !is.character(attempt(DBI::dbGetQuery(derived, "SELECT * FROM in_caller_transaction"))))
  DBI::dbRollback(con)
  DBI::dbDisconnect(derived)
  say("caller's connection still valid after the derived one closes", DBI::dbIsValid(con))
}
derived_out <- do.call(rbind, notes); derived_out$duckdb <- duck
utils::write.csv(derived_out, file.path(out_dir, sprintf("derived_duckdb%s.csv", duck)), row.names = FALSE, fileEncoding = "UTF-8")
print(derived_out[1:2], row.names = FALSE, right = FALSE)
DBI::dbDisconnect(con, shutdown = TRUE)
