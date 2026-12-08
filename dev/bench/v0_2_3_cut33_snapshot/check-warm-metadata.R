# Run after loading either arm, e.g. Rscript -e "library(ledgr); source('...')".
# This is a dev-only query witness for the metadata read, not a timing slot.
check_cut33_metadata <- function() {
  path <- tempfile(fileext = ".duckdb")
  bars <- ledgr::ledgr_sim_bars(n_instruments = 2L, n_days = 4L, seed = 420L)
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = path)
  on.exit({
    ledgr::ledgr_snapshot_close(snapshot)
    unlink(path)
  })
  info <- ledgr::ledgr_snapshot_info(snapshot)
  query <- DBI::dbGetQuery
  snapshot_reads <- 0L
  snapshot_counts <- 0L
  got <- testthat::with_mocked_bindings(
    ledgr:::ledgr_precompute_snapshot_meta(snapshot),
    dbGetQuery = function(conn, statement, ...) {
      if (grepl("\\bFROM[[:space:]]+snapshots\\b", statement, ignore.case = TRUE)) {
        snapshot_reads <<- snapshot_reads + 1L
      }
      if (grepl("\\bCOUNT[[:space:]]*\\(", statement, ignore.case = TRUE) &&
          grepl("snapshot_bars|snapshot_instruments|snapshot_observation_quarantine", statement)) {
        snapshot_counts <<- snapshot_counts + 1L
      }
      query(conn, statement, ...)
    },
    .package = "DBI"
  )
  stopifnot(identical(got, list(snapshot_hash = info$snapshot_hash,
    start = info$start_date, end = info$end_date)))
  cat("Snapshot reads:", snapshot_reads, "count queries:", snapshot_counts, "\n")
  stopifnot(snapshot_reads == 1L, snapshot_counts == 0L)
}

check_cut33_metadata()
