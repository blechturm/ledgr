# WS11b promotion-context investigation (maintainer decision 2, 2026-12-28).
# Five persisted states through the three public readers:
#   ledgr_promotion_context(bt), ledgr_run_promotion_context(exp, id),
#   ledgr_run_info(snapshot, id)$promotion_context.
# Usage: Rscript probe.R <audit lib> <scratch dir> <out.csv>
args <- commandArgs(TRUE)
.libPaths(c(args[[1]], .libPaths()))
scratch <- args[[2]]
dir.create(file.path(scratch, "tmp"), recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(scratch, "tmp"), TZ = "UTC")
suppressPackageStartupMessages(library(ledgr))

outcome <- function(expr) {
  tryCatch({
    v <- withCallingHandlers(expr, warning = function(w) invokeRestart("muffleWarning"))
    if (is.null(v)) "NULL" else paste0("record (", class(v)[[1L]], ")")
  }, error = function(e) paste0("ERROR ", class(e)[[1L]]))
}
rows <- list()
record <- function(case, reader, result) {
  rows[[length(rows) + 1L]] <<- data.frame(case = case, reader = reader, result = result)
}
readers <- function(case, snapshot, exp, id, bt = NULL) {
  record(case, "ledgr_promotion_context(bt)", if (is.null(bt)) "n/a (no handle)" else outcome(ledgr_promotion_context(bt)))
  record(case, "ledgr_run_promotion_context(exp, id)", outcome(ledgr_run_promotion_context(exp, id)))
  record(case, "ledgr_run_info(snapshot, id)$promotion_context",
         outcome(ledgr_run_info(snapshot, id)$promotion_context))
}

bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
                   instrument_id = "AAA", open = 10, high = 12, low = 10, close = c(10, 10, 12, 12), volume = 1)
db <- file.path(scratch, "store.duckdb")
if (file.exists(db)) invisible(file.remove(db))
s <- ledgr_snapshot_from_df(bars, db_path = db, snapshot_id = "one")
ex <- ledgr_experiment(s, function(ctx, params) c(AAA = 1), opening = ledgr_opening(1000),
                       cost_model = ledgr_cost_zero())

# 1. Existing direct run.
direct <- ledgr_run(ex, run_id = "direct")
readers("1 direct run", s, ex, "direct", direct)

# 2. Existing promoted run with a valid audit.
cand <- ledgr_candidate(ledgr_sweep(ex, data.frame(row.names = 1)), 1L)
promoted <- ledgr_promote(ex, cand, run_id = "promoted")
readers("2 promoted run, audit stored", s, ex, "promoted", promoted)

# 3. Existing promoted run whose audit write failed (planted as in
# test-promotion-commit-and-audit.R: the audit insert raises).
execute <- DBI::dbExecute
warned <- NULL
failed <- testthat::with_mocked_bindings(
  withCallingHandlers(
    ledgr_promote(ex, cand, run_id = "audit-failed"),
    warning = function(w) { warned <<- class(w)[[1L]]; invokeRestart("muffleWarning") }),
  dbExecute = function(conn, statement, ...) {
    if (grepl("run_promotion_context", statement, fixed = TRUE)) stop("planted audit write failure")
    execute(conn, statement, ...)
  },
  .package = "DBI")
record("3 promoted run, audit write failed", "warning at promotion", warned %||% "none")
readers("3 promoted run, audit write failed", s, ex, "audit-failed", failed)

# Is there persisted evidence that separates 1 from 3?
fields <- function(id) {
  i <- unclass(ledgr_run_info(s, id))
  drop <- c("run_id", "created_at_utc", "elapsed_sec", "db_path", "config", "dependency_versions")
  i[setdiff(names(i), drop)]
}
a <- fields("direct"); b <- fields("audit-failed")
differ <- names(a)[!vapply(names(a), function(k) identical(a[[k]], b[[k]]), logical(1))]
record("1 vs 3", "run_info fields that differ (excluding ids, times, paths)",
       if (length(differ)) paste(differ, collapse = ", ") else "none")

# 4. Nonexistent run ID.
readers("4 nonexistent run ID", s, ex, "no-such-run")

# 5a. A run of another snapshot in the same store file.
s2 <- ledgr_snapshot_from_df(bars, db_path = db, snapshot_id = "two")
ex2 <- ledgr_experiment(s2, function(ctx, params) c(AAA = 1), opening = ledgr_opening(1000),
                        cost_model = ledgr_cost_zero())
cand2 <- ledgr_candidate(ledgr_sweep(ex2, data.frame(row.names = 1)), 1L)
other <- ledgr_promote(ex2, cand2, run_id = "other-snapshot")
record("5a promoted run of snapshot two, read via snapshot one", "ledgr_run_promotion_context(exp_one, id)",
       outcome(ledgr_run_promotion_context(ex, "other-snapshot")))
record("5a promoted run of snapshot two, read via snapshot one", "ledgr_run_info(snapshot_one, id)$promotion_context",
       outcome(ledgr_run_info(s, "other-snapshot")$promotion_context))
close(other)

# 5b. Malformed audit: a non-current context version on a stored row.
close(direct); close(promoted); close(failed)
con <- ledgr:::get_connection(s)
version <- DBI::dbGetQuery(con, "SELECT promotion_context_version v FROM run_promotion_context WHERE run_id = 'promoted'")$v
invisible(DBI::dbExecute(con, "UPDATE run_promotion_context SET promotion_context_version = 'tampered' WHERE run_id = 'promoted'"))
readers("5b promoted run, audit version tampered", s, ex, "promoted", ledgr_run_open(s, "promoted"))

# 5c. Contradictory: an audit row whose run row is gone (orphan audit).
orphan <- tryCatch({
  DBI::dbExecute(con, "UPDATE run_promotion_context SET promotion_context_version = ? WHERE run_id = 'promoted'",
                 params = list(version))
  DBI::dbExecute(con, "INSERT INTO run_promotion_context SELECT * REPLACE ('ghost' AS run_id) FROM run_promotion_context WHERE run_id = 'other-snapshot'")
  "planted"
}, error = function(e) paste("not plantable:", conditionMessage(e)))
record("5c orphan audit (no run row)", "plant", orphan)
if (identical(orphan, "planted")) {
  record("5c orphan audit (no run row)", "ledgr_run_promotion_context(exp, id)", outcome(ledgr_run_promotion_context(ex2, "ghost")))
  record("5c orphan audit (no run row)", "ledgr_run_info(snapshot, id)$promotion_context",
         outcome(ledgr_run_info(s2, "ghost")$promotion_context))
}

out <- do.call(rbind, rows)
write.csv(out, args[[3]], row.names = FALSE)
print(out, right = FALSE, row.names = FALSE)
ledgr_snapshot_close(s); ledgr_snapshot_close(s2)
