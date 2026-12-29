# One-off removal controls for LDG-3458 (never a suite test): each of the
# four checks is removed in turn, in the loaded namespace only, and the
# wrong result it exists to stop is shown to come back.
#
# Usage: Rscript dev/audit/ws132/removal_check.R [--duckdb-lib=<library>]
# Writes dev/audit/ws132/removal_check_<duckdb version>.csv. Debug on.
# Serial, disposable stores in the R temporary directory, under a minute.
root <- normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
                                "..", "..", ".."), winslash = "/")
lib <- sub("^--duckdb-lib=", "", grep("^--duckdb-lib=", commandArgs(TRUE), value = TRUE))
if (length(lib)) .libPaths(c(lib[[1L]], .libPaths()))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
suppressMessages(pkgload::load_all(root, quiet = TRUE))
suppressPackageStartupMessages(library(testthat))
source(file.path(root, "tests/testthat/helper-data.R"))
ns <- asNamespace("ledgr")

# A copy of an internal function with one piece of its source replaced.
without <- function(name, old, new) {
  text <- paste(as.character(attr(get(name, envir = ns), "srcref")), collapse = "\n")
  stopifnot(length(gregexpr(old, text, fixed = TRUE)[[1L]]) == 1L, grepl(old, text, fixed = TRUE))
  eval(parse(text = sub(old, new, text, fixed = TRUE)), envir = ns)
}
no_commit_check <- list(ledgr_diagnostic_validate_run = without("ledgr_diagnostic_validate_run",
  "ledgr_diagnostic_require_axis(axis_bad$unproved[[1L]], run_id)", "invisible(NULL)"))
no_read_proof <- list(ledgr_diagnostic_decode = without("ledgr_diagnostic_decode",
  "if (with_holds) \" UNION ALL BY NAME SELECT 0::INTEGER AS diagnostic_seq, ts_utc FROM unproved WHERE ts_utc IS NOT NULL\" else \"\"",
  "\"\""))
no_view_check <- list(ledgr_availability_require_axis = function(...) invisible(TRUE))
no_recovery_check <- list(ledgr_rebuild_derived_state = without("ledgr_rebuild_derived_state",
  "ledgr_diagnostic_require_coverage(con, run_id)", "invisible(NULL)"))
with_removed <- function(removed, code) {
  if (length(removed) == 0L) return(force(code))
  do.call(testthat::with_mocked_bindings, c(list(quote(force(code))), removed, list(.package = "ledgr")))
}

rows <- list()
note <- function(surface, removed, outcome) {
  rows[[length(rows) + 1L]] <<- data.frame(duckdb = as.character(utils::packageVersion("duckdb")),
    surface = surface, removed = removed, outcome = outcome)
  cat(sprintf("%-34s | removed: %-28s | %s\n", surface, removed, outcome))
}
outcome <- function(code, describe) {
  tryCatch(describe(code), ledgr_diagnostic_corrupt = function(e) {
    if (grepl("decision-axis evidence", conditionMessage(e), fixed = TRUE)) {
      paste("refused: decision axis at", format(e$ts_utc, "%Y-%m-%d", tz = "UTC"))
    } else paste("refused:", conditionMessage(e))
  }, error = function(e) paste("ERROR", class(e)[[1L]], conditionMessage(e)))
}

# Members: BBB and CCC on days one and two, CCC on day three, nobody after.
# AAA is held and never a member; `bbb` is never a member and never held.
ids <- c("AAA", "BBB", "CCC", "bbb")
snapshot <- availability_snapshot(stats::setNames(rep(list(rep(10, 5)), 4), ids),
  families = list(availability_membership(list(c("BBB", "CCC"), "CCC", character()), days = c(1L, 3L, 4L))),
  venue_id = "V", knowledge_time = NULL)
con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path)
experiment <- function() ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
  universe = ledgr::ledgr_universe_members("U"),
  opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
  cost_model = ledgr::ledgr_cost_zero())
good <- ledgr::ledgr_run(experiment(), run_id = "good")
first <- min(ledgr:::ledgr_diagnostic_decode(con, "good")$ts_utc)

# 1. Commit. The strategy is handed `bbb` where the sealed facts resolve BBB.
handed <- ledgr:::ledgr_carrier_p2_input
substituted <- list(ledgr_carrier_p2_input = function(packet, context_ids) {
  out <- handed(packet, context_ids)
  out$members[out$members == "BBB"] <- "bbb"
  out
})
commit <- function(id, removed, label) {
  note("commit of a substituted run", label, outcome(with_removed(c(substituted, removed), {
    bt <- ledgr::ledgr_run(experiment(), run_id = id)
    close(bt)
    id
  }), function(id) paste0("COMMITTED with status ",
    DBI::dbGetQuery(con, "SELECT status FROM runs WHERE run_id = ?", params = list(id))$status)))
}
commit("commit-kept", list(), "nothing")
commit("commit-removed", no_commit_check, "commit comparison")

# 2. SQL reads. The sealed sets now name `bbb` where the run was handed BBB:
# the same width, and every earlier count, order and close still agrees.
members_first_day <- function(rows) paste(rows$instrument_id[rows$stage == "decision" & rows$ts_utc == first], collapse = ",")
reads <- list(
  "full read" = function() members_first_day(ledgr:::ledgr_diagnostic_decode(con, "good")),
  "instrument-filtered read" = function() paste(nrow(ledgr:::ledgr_diagnostic_decode(con, "good", instrument_id = "bbb")),
    "rows for bbb"),
  "empty-filtered read" = function() paste(nrow(ledgr:::ledgr_diagnostic_decode(con, "good", instrument_id = "ZZZ")), "rows"),
  "point read" = function() paste(nrow(ledgr:::ledgr_diagnostic_decode(con, "good", instrument_id = "bbb",
    explain_ts_utc = first)), "row for bbb at the first pulse"))
DBI::dbExecute(con, "UPDATE snapshot_membership SET instrument_id = 'bbb' WHERE instrument_id = 'BBB'")
for (name in names(reads)) {
  note(name, "nothing", outcome(reads[[name]](), function(x) paste("RETURNED", x)))
  note(name, "commit comparison", outcome(with_removed(no_commit_check, reads[[name]]()),
    function(x) paste("RETURNED", x)))
  note(name, "commit comparison, read proof", outcome(with_removed(c(no_commit_check, no_read_proof), reads[[name]]()),
    function(x) paste("RETURNED", x)))
}

# 3. The R availability views, with the SQL checks out of the way.
views <- list(
  "availability result" = function() {
    av <- ledgr::ledgr_results(good, "availability")
    paste("members at the first pulse:", paste(av$instrument_id[av$member & av$ts_utc == first], collapse = ","))
  },
  "explanation" = function() paste("bbb member at the first pulse:", ledgr::ledgr_run_explain(good, "bbb", first)$member))
sql_removed <- c(no_commit_check, no_read_proof)
for (name in names(views)) {
  note(name, "SQL checks", outcome(with_removed(sql_removed, views[[name]]()), function(x) paste("RETURNED", x)))
  note(name, "SQL checks, R view check", outcome(with_removed(c(sql_removed, no_view_check), views[[name]]()),
    function(x) paste("RETURNED", x)))
}
DBI::dbExecute(con, "UPDATE snapshot_membership SET instrument_id = 'BBB' WHERE instrument_id = 'bbb'")
note("full read", "nothing, facts restored", outcome(reads[["full read"]](), function(x) paste("RETURNED", x)))

# 4. Recovery of an interrupted publication of a DONE fold with a damaged digest.
second <- sort(unique(ledgr:::ledgr_diagnostic_decode(con, "good")$ts_utc))[[2L]]
published <- function(id) paste0("status ", DBI::dbGetQuery(con, "SELECT status FROM runs WHERE run_id = ?", params = list(id))$status,
  ", equity rows ", DBI::dbGetQuery(con, "SELECT count(*) AS n FROM equity_curve WHERE run_id = ?", params = list(id))$n)
close(good)
recover <- function(id, removed, label) {
  DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED' WHERE run_id = ?", params = list(id))
  DBI::dbExecute(con, "DELETE FROM equity_curve WHERE run_id = ?", params = list(id))
  DBI::dbExecute(con, "DELETE FROM run_telemetry WHERE run_id = ?", params = list(id))
  note(paste("recovery,", id), label, paste0(outcome(with_removed(removed, {
    ledgr::ledgr_state_reconstruct(id, con)
    "RECOVERED"
  }), identity), "; ", published(id)))
}
DBI::dbExecute(con, sprintf("UPDATE run_diagnostic_pulses SET member_digest = '%s' WHERE run_id = 'good' AND ts_utc = ?",
  ledgr:::ledgr_member_digest("CCC")), params = list(second))
recover("good", list(), "nothing")
recover("good", no_recovery_check, "recovery check")

utils::write.csv(do.call(rbind, rows), file.path(root, "dev/audit/ws132",
  sprintf("removal_check_%s.csv", as.character(utils::packageVersion("duckdb")))), row.names = FALSE)
DBI::dbDisconnect(con, shutdown = TRUE)
ledgr::ledgr_snapshot_close(snapshot)
