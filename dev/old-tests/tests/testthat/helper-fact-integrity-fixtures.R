integrity_fact_shapes <- function() {
  matrix <- fact_matrix()
  membership_intervals <- ledgr_facts_membership_intervals(
    data.frame(
      fact_id = c("interval-aaa", "interval-bbb"),
      instrument_id = c("AAA", "BBB"),
      effective_from = fact_matrix_utc("2020-01-01 16:00:00"),
      effective_to = c(fact_matrix_utc("2020-01-04 16:00:00"), NA),
      knowledge_time = fact_matrix_utc("2019-12-31 12:00:00"),
      member = c(TRUE, FALSE),
      source = "fictional_matrix",
      stringsAsFactors = FALSE
    ),
    universe_id = "matrix_intervals"
  )

  list(
    membership_snapshots = matrix$families$membership,
    membership_intervals = membership_intervals,
    trading_status = matrix$families$trading_status,
    lifetime = matrix$families$lifetime,
    equity_corporate_actions = matrix$families$equity_corporate_actions,
    sessions = matrix$families$sessions
  )
}

integrity_fact_bundle <- function() {
  do.call(ledgr_facts, unname(integrity_fact_shapes()))
}

integrity_fact_snapshot <- function(db_path = tempfile(fileext = ".duckdb")) {
  ledgr_snapshot_from_df(
    fact_matrix_bars(),
    instruments_df = data.frame(
      instrument_id = c("AAA", "BBB", "CHILD"),
      stringsAsFactors = FALSE
    ),
    db_path = db_path,
    facts = integrity_fact_bundle(),
    invalid_observations = "quarantine", price_basis = "split_adjusted"
  )
}

integrity_oracle_path <- function(...) {
  file.path(
    ledgr_test_source_root(),
    "tests",
    "testthat",
    "fixtures",
    "ws10-fact-integrity",
    ...
  )
}

integrity_read_oracle_manifest <- function() {
  utils::read.csv(
    integrity_oracle_path("manifest.csv"),
    stringsAsFactors = FALSE,
    check.names = FALSE
  )
}

integrity_read_oracle_bytes <- function(file) {
  path <- integrity_oracle_path(file)
  size <- file.info(path)$size
  readChar(path, nchars = size, useBytes = TRUE)
}
