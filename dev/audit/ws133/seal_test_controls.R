# One-off controls for codex_task_4.md; not a suite helper or suite test.
# Usage: Rscript dev/audit/ws133/seal_test_controls.R . 2.0.1
setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))), "..", "..", ".."))
source("dev/audit/ws133/runtime.R")
source("tests/testthat/helper-data.R")
source("tests/testthat/helper-snapshot-hash-reference.R")

shadow_r5_operators <- function(con) {
  for (scope in c("TEMP ", "")) {
    for (op in c("||", "+", "-", "//", "%")) {
      DBI::dbExecute(con, paste0("CREATE ", scope, "MACRO \"", op, "\"(a,b) AS 77"))
    }
  }
}

ids <- c("B", "a", "A")
bars <- constant_bars(setNames(rep(list(c(1, 2, 3)), length(ids)), ids))
candidate <- direct_snapshot(instrument_rows(ids), bars, seal = FALSE,
                             path = scratch())
baseline <- direct_snapshot(instrument_rows(ids), bars, path = scratch())

with_store(candidate$path, function(con) {
  DBI::dbExecute(con, "SET threads = 2")
  brother <- DBI::dbConnect(con@driver, dbdir = candidate$path)
  on.exit(DBI::dbDisconnect(brother), add = TRUE)
  DBI::dbExecute(con, "SET default_order='DESC'")
  DBI::dbExecute(con, "SET default_null_order='NULLS_FIRST'")
  DBI::dbExecute(con, "SET default_collation='NOCASE'")
  DBI::dbExecute(con, "CREATE MACRO sha256(x) AS 'wrong'")
  shadow_r5_operators(con)

  settings <- DBI::dbGetQuery(con, paste(
    "SELECT current_setting('default_order') AS ordering,",
    "current_setting('default_null_order') AS nulls,",
    "current_setting('default_collation') AS collation"
  ))
  cat("Hostile settings:", settings$ordering, settings$nulls, settings$collation, "\n")
  macro <- DBI::dbGetQuery(con, "SELECT sha256('x') AS value")$value
  ordered <- DBI::dbGetQuery(con, "SELECT n FROM (VALUES (1), (3), (2)) t(n) ORDER BY n")$n
  stopifnot(identical(macro, "wrong"), identical(ordered, c(3L, 2L, 1L)))
  cat("Unqualified sha256('x'):", macro, "\n")
  cat("ORDER BY n (no direction):", paste(ordered, collapse = ", "), "\n")
  hash <- ledgr:::ledgr_snapshot_hash(con, candidate$snapshot_id)
  reference <- r5_reference_root(con, candidate$snapshot_id)
  stopifnot(identical(hash, baseline$root), identical(reference, baseline$root))
  cat("Assertion 3 hash and independent reference equal baseline:", hash, "\n")

  before <- DBI::dbGetQuery(con, "SELECT * FROM snapshots WHERE snapshot_id = ?",
                           params = list(candidate$snapshot_id))
  refusal <- attempt(ledgr::ledgr_snapshot_seal(con, candidate$snapshot_id))
  stopifnot(inherits(refusal, "ledgr_duckdb_setting_unsupported"))
  after <- DBI::dbGetQuery(con, "SELECT * FROM snapshots WHERE snapshot_id = ?",
                          params = list(candidate$snapshot_id))
  stopifnot(identical(after, before))
  cat("Assertion 4 without SET SESSION:", class(refusal)[[1L]], "\n")
  cat("Unmodified refusal leaves every snapshot column identical:", identical(after, before), "\n")

  original <- get("ledgr_store_settings_refuse", envir = ns)
  on.exit(set_binding("ledgr_store_settings_refuse", original), add = TRUE)
  set_binding("ledgr_store_settings_refuse", function(found, parent = NULL) invisible(NULL))
  failure1 <- attempt(testthat::expect_error(
    ledgr::ledgr_snapshot_seal(con, candidate$snapshot_id),
    class = "ledgr_duckdb_setting_unsupported"
  ))
  stopifnot(inherits(failure1, "expectation_failure"))
  after <- DBI::dbGetQuery(con, "SELECT * FROM snapshots WHERE snapshot_id = ?",
                          params = list(candidate$snapshot_id))
  failure2 <- attempt(testthat::expect_identical(after, before))
  stopifnot(inherits(failure2, "expectation_failure"),
            identical(before$status, "CREATED"), is.na(before$snapshot_hash),
            identical(after$status, "SEALED"), identical(after$snapshot_hash, baseline$root))
  cat("Refusal disabled; assertion 1:", class(failure1)[[1L]], "\n")
  cat(conditionMessage(failure1), "\n")
  cat("Refusal disabled; assertion 2:", class(failure2)[[1L]], "\n")
  cat(conditionMessage(failure2), "\n")
  changed <- names(before)[!vapply(names(before), function(name) identical(before[[name]], after[[name]]), logical(1))]
  cat("Snapshot columns changed:", paste(changed, collapse = ", "), "\n")
  cat("Status:", before$status, "->", after$status, "\n")
  cat("Stored root:", before$snapshot_hash, "->", after$snapshot_hash, "\n")
  set_binding("ledgr_store_settings_refuse", original)
})
cat("All one-off controls passed.\n")
