# Result fills and sweep restoration.
# contracts.md#contract-execution-target-risk
# contracts.md#contract-persistence-current-format
# contracts.md#contract-result-fills-and-sweep-restoration
# contracts.md#contract-result-return-panels
#
# Reference: saved scalar/JSON fields, retained equity and closed-trade rows.
# Invariant: reopening and projections preserve identity, order and return values.
# Negative: recorded storage/retention refusals and malformed return panels
# (fixtures/sweep-boundaries/PROVENANCE.md).
#
# Not tested here: FIFO arithmetic (test-fold-accounting.R), eligibility
# (test-promotion-selection-status.R, LTB-1820), and PBO/DSR formulas
# (test-result-validation-diagnostics.R).

ledgr_sweep_persistence_api_bars <- function(offset = 0) {
  data.frame(
    instrument_id = rep("AAA", 6L),
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5,
    open = c(100, 101, 102, 103, 104, 105) + offset,
    high = c(101, 102, 103, 104, 105, 106) + offset,
    low = c(99, 100, 101, 102, 103, 104) + offset,
    close = c(100, 102, 101, 104, 103, 106) + offset,
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_sweep_persistence_api_sweep <- function(snapshot) {
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention("completed")
  )
}

ledgr_sweep_persistence_parity_fixture <- function(compiled_accounting_model = NULL,
                                                   n_days = 8L,
                                                   candidate_ids = NULL) {
  db_path <- tempfile(fileext = ".duckdb")
  bars <- ledgr_sweep_persistence_parity_bars(n_days)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  exp <- ledgr_sweep_persistence_parity_exp(snapshot)
  sweep <- ledgr_sweep(
    exp,
    ledgr_sweep_persistence_parity_grid(candidate_ids),
    seed = 2591L,
    retain = ledgr_sweep_retention("completed"),
    compiled_accounting_model = compiled_accounting_model
  )
  list(db_path = db_path, bars = bars, snapshot = snapshot, exp = exp, sweep = sweep)
}

ledgr_sweep_persistence_expect_ordered_event_parity <- function(fixture, candidate_id, run_prefix) {
  sweep <- fixture$sweep
  exp <- fixture$exp
  candidate <- ledgr_candidate(sweep, candidate_id)
  run_id <- paste(run_prefix, candidate_id, sep = "-")
  # This helper compares retained series against ordered-event reconstruction;
  # final-bar warnings are asserted directly in the edge-case test below.
  bt <- suppressWarnings(ledgr_run(
    exp,
    params = candidate$params,
    feature_params = candidate$feature_params,
    run_id = run_id,
    seed = candidate$execution_seed
  ))
  on.exit(close(bt), add = TRUE)

  retained <- ledgr_sweep_returns(sweep, candidates = candidate_id)
  persistent_equity <- ledgr_results(bt, "equity")
  testthat::expect_equal(
    retained,
    ledgr_sweep_persistence_expected_returns(persistent_equity, attr(sweep, "sweep_id"), candidate_id),
    tolerance = 1e-12
  )

  pulses <- sort(unique(as.POSIXct(fixture$bars$ts_utc, tz = "UTC")))
  reconstructed <- ledgr:::ledgr_equity_from_events(
    events = ledgr_results(bt, "ledger"),
    pulses_posix = pulses,
    close_mat = ledgr_sweep_persistence_close_matrix(fixture$bars, exp$universe),
    initial_cash = exp$opening$cash,
    instrument_ids = exp$universe,
    run_id = run_id
  )
  testthat::expect_equal(
    retained,
    ledgr_sweep_persistence_expected_returns(reconstructed, attr(sweep, "sweep_id"), candidate_id),
    tolerance = 1e-12
  )
}

ledgr_sweep_roundtrip_bars <- function() {
  data.frame(
    instrument_id = rep("AAA", 5L),
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:4,
    open = 100:104,
    high = 101:105,
    low = 99:103,
    close = c(100, 102, 101, 104, 103),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_sweep_roundtrip_experiment <- function(snapshot, risk_chain = ledgr_risk_none()) {
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    risk_chain = risk_chain,
    cost_model = ledgr_cost_zero()
  )
}

ledgr_sweep_roundtrip_sweep <- function(exp) {
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention("completed")
  )
}

ledgr_sweep_roundtrip_json <- function(x) {
  vapply(x, function(value) as.character(canonical_json(value)), character(1))
}

ledgr_sweep_persistence_schema_sweep <- function() {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_persistence_schema_bars())
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  list(
    snapshot = snapshot,
    sweep = ledgr_sweep(
      exp,
      grid,
      seed = 123L,
      retain = ledgr_sweep_retention("completed")
    )
  )
}

ledgr_sweep_retention_test_bars <- function(n_pulses = 6L) {
  offsets <- seq_len(n_pulses) - 1L
  data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * offsets,
    instrument_id = "AAA",
    open = 100 + offsets,
    high = 101 + offsets,
    low = 99 + offsets,
    close = 100 + offsets,
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_sweep_retention_comparable_rows <- function(x) {
  volatile <- c("t_engine", "t_results", "t_fills_extract")
  out <- as.data.frame(x[, !names(x) %in% volatile, drop = FALSE])
  out$params <- vapply(out$params, ledgr:::canonical_json, character(1))
  out$feature_params <- vapply(out$feature_params, ledgr:::canonical_json, character(1))
  out$warnings <- vapply(out$warnings, ledgr:::canonical_json, character(1))
  if ("diagnostics" %in% names(out)) {
    out$diagnostics <- vapply(out$diagnostics, ledgr:::canonical_json, character(1))
  }
  out$feature_fingerprints <- vapply(
    out$feature_fingerprints,
    function(x) ledgr:::canonical_json(as.list(x)),
    character(1)
  )
  out$provenance <- vapply(out$provenance, ledgr:::canonical_json, character(1))
  attr(out, "sweep_id") <- NULL
  attr(out, "sweep_retention") <- NULL
  attr(out, "sweep_returns") <- NULL
  attr(out, "sweep_trades") <- NULL
  out
}

ledgr_sweep_retention_comparable_key <- function(key) {
  key$source_sweep$sweep_id <- "<sweep-id>"
  key
}

ledgr_sweep_persistence_parity_bars <- function(n_days = 8L) {
  n_days <- as.integer(n_days)
  stopifnot(length(n_days) == 1L, !is.na(n_days), n_days >= 6L, n_days <= 8L)
  take <- seq_len(n_days)
  dates <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (take - 1L)
  rbind(
    data.frame(
      instrument_id = "AAA",
      ts_utc = dates,
      open = c(100, 101, 103, 102, 104, 107, 106, 108)[take],
      high = c(101, 103, 104, 103, 106, 108, 108, 109)[take],
      low = c(99, 100, 101, 101, 103, 106, 105, 107)[take],
      close = c(100, 102, 103, 102, 105, 107, 106, 108)[take],
      volume = 1000,
      stringsAsFactors = FALSE
    ),
    data.frame(
      instrument_id = "BBB",
      ts_utc = dates,
      open = c(50, 51, 50, 49, 48, 50, 52, 51)[take],
      high = c(51, 52, 51, 50, 49, 51, 53, 52)[take],
      low = c(49, 50, 49, 48, 47, 49, 51, 50)[take],
      close = c(50, 51, 50, 49, 48, 50, 52, 51)[take],
      volume = 2000,
      stringsAsFactors = FALSE
    )
  )
}

ledgr_sweep_persistence_parity_exp <- function(snapshot) {
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    day <- substr(ctx$ts_utc, 1L, 10L)
    if (identical(day, "2020-01-01")) {
      targets["AAA"] <- params$aaa_qty
      targets["BBB"] <- params$bbb_qty
    } else if (identical(day, "2020-01-03")) {
      targets["AAA"] <- params$aaa_partial_qty
      targets["BBB"] <- params$bbb_qty
    } else if (identical(day, "2020-01-05") && isTRUE(params$close_day5)) {
      targets["AAA"] <- 0
      targets["BBB"] <- 0
    }
    targets
  }
  ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 10000),
    universe = c("AAA", "BBB"),
    cost_model = ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1))
  )
}

ledgr_sweep_persistence_parity_grid <- function(candidate_ids = NULL) {
  cases <- list(
    flat = list(aaa_qty = 0, aaa_partial_qty = 0, bbb_qty = 0, close_day5 = TRUE),
    partial = list(aaa_qty = 4, aaa_partial_qty = 2, bbb_qty = 2, close_day5 = TRUE),
    open_end = list(aaa_qty = 1, aaa_partial_qty = 1, bbb_qty = 0, close_day5 = FALSE)
  )
  if (!is.null(candidate_ids)) cases <- cases[candidate_ids]
  specs <- lapply(cases, function(x) list(strategy = x))
  do.call(ledgr_grid_named, specs)
}

ledgr_sweep_persistence_close_matrix <- function(bars, universe) {
  pulses <- sort(unique(as.POSIXct(bars$ts_utc, tz = "UTC")))
  out <- matrix(
    NA_real_,
    nrow = length(universe),
    ncol = length(pulses),
    dimnames = list(universe, vapply(pulses, ledgr:::ledgr_normalize_ts_utc, character(1)))
  )
  for (j in seq_along(universe)) {
    rows <- bars[as.character(bars$instrument_id) == universe[[j]], , drop = FALSE]
    rows <- rows[order(as.POSIXct(rows$ts_utc, tz = "UTC")), , drop = FALSE]
    out[j, ] <- as.numeric(rows$close)
  }
  out
}

ledgr_sweep_persistence_expected_returns <- function(equity, sweep_id, candidate_id) {
  equity_values <- as.numeric(equity$equity)
  tibble::tibble(
    sweep_id = rep(as.character(sweep_id), length(equity_values)),
    candidate_id = rep(as.character(candidate_id), length(equity_values)),
    status = rep("DONE", length(equity_values)),
    ts_utc = as.POSIXct(equity$ts_utc, tz = "UTC"),
    equity = equity_values,
    period_return = c(NA_real_, ledgr:::compute_period_returns(equity_values))
  )
}

ledgr_sweep_persistence_schema_bars <- function() {
  data.frame(
    instrument_id = rep("AAA", 6L),
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5,
    open = c(100, 101, 102, 103, 104, 105),
    high = c(101, 102, 103, 104, 105, 106),
    low = c(99, 100, 101, 102, 103, 104),
    close = c(100, 102, 101, 104, 103, 106),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

# Identical three-bar, two-candidate sweeps are executed once per retention
# setting. Only detached result tables are cached; every store is closed.
sweep_retention_reference <- local({
  cache <- new.env(parent = emptyenv())
  function(retain = "completed") {
    if (!exists(retain, cache, inherits = FALSE)) {
      snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
      on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
      strategy <- function(ctx, params) {
        targets <- ctx$flat()
        targets["AAA"] <- params$qty
        targets
      }
      exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
        cost_model = ledgr_cost_zero())
      grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
      cache[[retain]] <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention(retain))
    }
    cache[[retain]]
  }
})

# Saved-sweep API reads and writes durable artifacts.
# ledgr-test-profile: review
testthat::test_that("saved sweeps save, list, open, and inspect compact artifacts", {
  ledgr_test_claim("LCL-1831", block = "LTB-1831",
    rule = "contract-result-fills-and-sweep-restoration", kind = "reference",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(),
    db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "api_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  sweep <- ledgr_sweep_persistence_api_sweep(snapshot)
  original_sweep_id <- attr(sweep, "sweep_id")

  saved_id <- ledgr_sweep_save(sweep, snapshot, sweep_id = "saved_api", note = "reviewed")
  testthat::expect_identical(saved_id, "saved_api")
  testthat::expect_identical(attr(sweep, "sweep_id"), original_sweep_id)
  default_id <- ledgr_sweep_save(sweep, snapshot)
  testthat::expect_identical(default_id, original_sweep_id)

  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(
    con,
    "UPDATE sweeps SET created_at_utc = CAST('2020-01-01 00:00:00' AS TIMESTAMP) WHERE sweep_id = ?",
    params = list("saved_api")
  )
  DBI::dbExecute(
    con,
    "UPDATE sweeps SET created_at_utc = CAST('2020-01-02 00:00:00' AS TIMESTAMP) WHERE sweep_id = ?",
    params = list(original_sweep_id)
  )

  saved <- ledgr_sweep_list(snapshot)
  testthat::expect_s3_class(saved, "ledgr_sweep_list")
  testthat::expect_identical(
    names(saved),
    c(
      "sweep_id", "created_at_utc", "engine_version", "sweep_schema_version",
      "n_candidates", "n_completed", "retention_returns", "retention_trades", "note"
    )
  )
  testthat::expect_identical(saved$sweep_id, c(original_sweep_id, "saved_api"))
  testthat::expect_identical(saved$n_candidates, c(2L, 2L))
  testthat::expect_identical(saved$n_completed, c(2L, 2L))
  testthat::expect_identical(saved$retention_returns, c("completed", "completed"))
  testthat::expect_identical(saved$retention_trades, c("none", "none"))
  testthat::expect_identical(saved$note, c(NA_character_, "reviewed"))

  reopened <- ledgr_sweep_open(snapshot, "saved_api")
  testthat::expect_s3_class(reopened, "ledgr_sweep_results")
  testthat::expect_s3_class(reopened, "ledgr_saved_sweep_results")
  testthat::expect_identical(attr(reopened, "sweep_id"), "saved_api")
  testthat::expect_identical(reopened$candidate_id, sweep$candidate_id)
  testthat::expect_identical(reopened$candidate_row, sweep$candidate_row)
  testthat::expect_identical(reopened$status, sweep$status)
  testthat::expect_equal(reopened$total_return, sweep$total_return)
  testthat::expect_identical(attr(reopened, "snapshot_id"), attr(sweep, "snapshot_id"))
  testthat::expect_identical(attr(reopened, "snapshot_hash"), attr(sweep, "snapshot_hash"))
  testthat::expect_identical(attr(reopened, "identity_rule_version"), 6L)
  testthat::expect_identical(attr(reopened, "cost_model_hash"), attr(sweep, "cost_model_hash"))
  testthat::expect_identical(attr(reopened, "metric_context_hash"), attr(sweep, "metric_context_hash"))
  testthat::expect_identical(attr(reopened, "sweep_retention"), ledgr_sweep_retention("completed"))

  original_returns <- ledgr_sweep_returns(sweep)
  reopened_returns <- ledgr_sweep_returns(reopened)
  testthat::expect_identical(unique(reopened_returns$sweep_id), "saved_api")
  original_returns$sweep_id <- "saved_api"
  testthat::expect_equal(reopened_returns, original_returns)
  testthat::expect_true(is.na(reopened_returns$period_return[[1]]))

  info <- ledgr_sweep_info(reopened)
  testthat::expect_s3_class(info, "ledgr_sweep_info")
  testthat::expect_identical(info$sweep_id, "saved_api")
  testthat::expect_identical(info$n_candidates, 2L)
  testthat::expect_identical(info$n_completed, 2L)
  testthat::expect_identical(info$retention_returns, "completed")
  testthat::expect_identical(info$retention_trades, "none")
  testthat::expect_true(isTRUE(info$saved_artifact$saved))
  testthat::expect_error(ledgr_sweep_info("saved_api"), class = "ledgr_invalid_args")

  printed <- utils::capture.output(print(reopened))
  testthat::expect_true(any(grepl("Retention returns: completed", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Retention trades: none", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Snapshot hash:", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Cost model hash:", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Saved artifact: schema", printed, fixed = TRUE)))

  info_print <- utils::capture.output(print(info))
  testthat::expect_true(any(grepl("ledgr Sweep Info", info_print, fixed = TRUE)))
  testthat::expect_true(any(grepl("Retention trades:  none", info_print, fixed = TRUE)))
  testthat::expect_true(any(grepl("Saved artifact", info_print, fixed = TRUE)))

  DBI::dbExecute(
    con,
    "UPDATE sweeps SET identity_rule_version = 3 WHERE sweep_id = 'saved_api'"
  )
  testthat::expect_error(
    ledgr_sweep_open(snapshot, "saved_api"),
    class = "ledgr_sweep_schema_incompatible"
  )
})

# Exercises several saved-sweep validation failures and checks for partial writes.
# ledgr-test-profile: review
testthat::test_that("saved sweep validation fails before partial writes", {
  ledgr_test_claim("LCL-1832", block = "LTB-1832",
    rule = "contract-persistence-current-format", kind = "negative")
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(),
    db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "validation_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  sweep <- ledgr_sweep_persistence_api_sweep(snapshot)

  bad_ids <- list(
    NA_character_,
    "",
    "   ",
    c("a", "b"),
    paste(rep("x", 257L), collapse = ""),
    paste0("bad", intToUtf8(233L))
  )
  for (i in seq_along(bad_ids)) {
    bad_id <- bad_ids[[i]]
    ledgr_test_expect_refusal("sweep-boundaries", paste0("ltb_1832_bad_", i),
      ledgr_sweep_save(sweep, snapshot, sweep_id = bad_id))
  }
  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1832_note",
    ledgr_sweep_save(sweep, snapshot, sweep_id = "bad-note", note = c("a", "b")))
  testthat::expect_identical(nrow(ledgr_sweep_list(snapshot)), 0L)

  ledgr_sweep_save(sweep, snapshot, sweep_id = "dup")
  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1832_duplicate",
    ledgr_sweep_save(sweep, snapshot, sweep_id = "dup"))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1832_missing",
    ledgr_sweep_open(snapshot, "missing"))
})

# Checks saved-sweep refusals after raw identity and schema mutations.
# ledgr-test-profile: review
testthat::test_that("saved sweep open validates snapshot identity and schema compatibility", {
  ledgr_test_claim("LCL-1833", block = "LTB-1833",
    rule = "contract-persistence-current-format", kind = "negative")
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(),
    db_path = db_path,
    snapshot_id = "open_snapshot"
  )
  other_snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(offset = 10),
    db_path = db_path,
    snapshot_id = "other_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(other_snapshot), add = TRUE)
  sweep <- ledgr_sweep_persistence_api_sweep(snapshot)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "open_me")

  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1833_1",
    ledgr_sweep_open(other_snapshot, "open_me"))

  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = 'not-the-saved-hash' WHERE snapshot_id = 'open_snapshot'"
  )
  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1833_2",
    ledgr_sweep_open(snapshot, "open_me"))
  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = 'open_snapshot'",
    params = list(attr(sweep, "snapshot_hash"))
  )

  DBI::dbExecute(
    con,
    "UPDATE sweeps SET sweep_schema_version = ? WHERE sweep_id = 'open_me'",
    params = list(ledgr:::ledgr_saved_sweep_schema_version + 1L)
  )
  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1833_3",
    ledgr_sweep_open(snapshot, "open_me"))

  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 1 WHERE sweep_id = 'open_me'")
  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1833_4",
    ledgr_sweep_open(snapshot, "open_me"))
  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 2 WHERE sweep_id = 'open_me'")
  for (sql in c("ALTER TABLE sweeps DROP COLUMN risk_chain_hash", "ALTER TABLE sweeps DROP COLUMN risk_plan_json",
                "ALTER TABLE sweep_candidates DROP COLUMN risk_chain_hash", "ALTER TABLE sweep_candidates DROP COLUMN risk_plan_json")) {
    try(DBI::dbExecute(con, sql), silent = TRUE)
  }
  testthat::expect_error(ledgr_sweep_open(snapshot, "open_me"),
    "Missing columns in sweep_candidates: risk_chain_hash, risk_plan_json", fixed = TRUE)

  local({
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_roundtrip_bars(),
    db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "legacy_trade_retention_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_sweep_roundtrip_experiment(snapshot)
  sweep <- ledgr_sweep_roundtrip_sweep(exp)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "legacy_trade_retention")

  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(con, "DROP TABLE sweep_trades")
  legacy_retention <- as.character(ledgr:::canonical_json(list(
    retention_schema_version = 1L,
    returns = "completed"
  )))
  DBI::dbExecute(
    con,
    "
    UPDATE sweeps
    SET sweep_schema_version = 2, retention_json = ?
    WHERE sweep_id = 'legacy_trade_retention'
    ",
    params = list(legacy_retention)
  )

  testthat::expect_error(
    ledgr_sweep_open(snapshot, "legacy_trade_retention"),
    "Missing table: sweep_trades",
    fixed = TRUE
  )
  })
})

# Retains the heavy profile for retained-series parity with several durable accounting runs.
# ledgr-test-profile: heavy_protocol
testthat::test_that("retained series match ordered-event reconstruction on R accounting", {
  ledgr_test_claim("LCL-1834", block = "LTB-1834",
    rule = "contract-result-fills-and-sweep-restoration", kind = "invariant",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "fill_price_ulp"))
  fixture <- ledgr_sweep_persistence_parity_fixture()
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  on.exit(unlink(fixture$db_path), add = TRUE)

  for (candidate_id in as.character(fixture$sweep$candidate_id)) {
    ledgr_sweep_persistence_expect_ordered_event_parity(fixture, candidate_id, "r-reconstructed")
  }
})

# Saves and reopens a seeded sweep with retained series and scalar identity.
# ledgr-test-profile: review
testthat::test_that("reopened sweeps round-trip scalar rows, identity, and retained series", {
  ledgr_test_claim("LCL-1835", block = "LTB-1835",
    rule = "contract-result-fills-and-sweep-restoration", kind = "reference",
    faults = c("batch_fault", "control_simple_unrelated_error", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_roundtrip_bars(),
    db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "roundtrip_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_sweep_roundtrip_experiment(snapshot)
  sweep <- ledgr_sweep_roundtrip_sweep(exp)

  ledgr_sweep_save(sweep, snapshot, sweep_id = "roundtrip_saved", note = "round trip")
  reopened <- ledgr_sweep_open(snapshot, "roundtrip_saved")

  scalar_cols <- c(
    "candidate_id", "candidate_row", "status", "completion_json", "final_equity",
    "total_return", "annualized_return", "volatility", "sharpe_ratio",
    "max_drawdown", "n_trades", "win_rate", "avg_trade",
    "time_in_market", "execution_seed", "error_class", "error_msg"
  )
  for (name in scalar_cols) {
    testthat::expect_equal(reopened[[name]], sweep[[name]], tolerance = 1e-12, info = name)
  }
  testthat::expect_identical(
    ledgr_sweep_roundtrip_json(reopened$params),
    ledgr_sweep_roundtrip_json(sweep$params)
  )
  testthat::expect_identical(
    ledgr_sweep_roundtrip_json(reopened$feature_params),
    ledgr_sweep_roundtrip_json(sweep$feature_params)
  )
  testthat::expect_identical(
    ledgr_sweep_roundtrip_json(reopened$feature_fingerprints),
    ledgr_sweep_roundtrip_json(sweep$feature_fingerprints)
  )
  testthat::expect_identical(
    ledgr_sweep_roundtrip_json(reopened$provenance),
    ledgr_sweep_roundtrip_json(sweep$provenance)
  )

  parity_attrs <- c(
    "snapshot_id", "snapshot_hash", "universe", "master_seed",
    "seed_contract", "evaluation_scope", "strategy_hash",
    "feature_union_hash", "feature_engine_version", "metric_context_hash",
    "metric_context_version", "cost_model_hash", "cost_plan_json",
    "risk_chain_hash", "risk_plan_json", "sweep_retention"
  )
  for (name in parity_attrs) {
    testthat::expect_identical(
      attr(reopened, name, exact = TRUE),
      attr(sweep, name, exact = TRUE),
      info = name
    )
  }
  testthat::expect_identical(attr(reopened, "sweep_id", exact = TRUE), "roundtrip_saved")
  testthat::expect_true(isTRUE(attr(reopened, "saved_sweep", exact = TRUE)$saved))
  testthat::expect_type(attr(reopened, "execution_assumptions", exact = TRUE), "list")
  testthat::expect_identical(
    names(attr(reopened, "execution_assumptions", exact = TRUE)),
    names(ledgr_json_read_nested(canonical_json(attr(sweep, "execution_assumptions", exact = TRUE))))
  )
  testthat::expect_identical(
    attr(reopened, "scoring_range", exact = TRUE)$start,
    attr(sweep, "scoring_range", exact = TRUE)$start
  )
  testthat::expect_identical(
    attr(reopened, "scoring_range", exact = TRUE)$end,
    attr(sweep, "scoring_range", exact = TRUE)$end
  )

  original_returns <- ledgr_sweep_returns(sweep)
  original_returns$sweep_id <- "roundtrip_saved"
  reopened_returns <- ledgr_sweep_returns(reopened)
  testthat::expect_equal(reopened_returns, original_returns, tolerance = 1e-12)
  testthat::expect_true(is.na(reopened_returns$period_return[[1]]))

  testthat::expect_equal(
    ledgr_sweep_returns_wide(reopened, value = "equity"),
    ledgr_sweep_returns_wide(structure(sweep, sweep_id = "roundtrip_saved"), value = "equity"),
    tolerance = 1e-12
  )
  testthat::expect_equal(
    ledgr_sweep_returns_matrix(reopened),
    ledgr_sweep_returns_matrix(sweep),
    tolerance = 1e-12
  )
  testthat::expect_equal(
    ledgr_sweep_returns_data_frame(reopened, value = "equity"),
    ledgr_sweep_returns_data_frame(sweep, value = "equity"),
    tolerance = 1e-12
  )

  local({
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_roundtrip_bars(),
    db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "trade_roundtrip_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) {
      targets["AAA"] <- params$qty
    } else if (identical(ctx$ts_utc, "2020-01-02T00:00:00Z")) {
      targets["AAA"] <- 0
    } else if (identical(ctx$ts_utc, "2020-01-03T00:00:00Z")) {
      targets["AAA"] <- params$qty
    } else if (identical(ctx$ts_utc, "2020-01-04T00:00:00Z")) {
      targets["AAA"] <- 0
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  sweep <- ledgr_sweep(
    exp,
    ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2))),
    seed = 123L,
    retain = ledgr_sweep_retention(returns = "completed", trades = "closed")
  )

  ledgr_sweep_save(sweep, snapshot, sweep_id = "trade_roundtrip_saved")
  reopened <- ledgr_sweep_open(snapshot, "trade_roundtrip_saved")

  original_trades <- ledgr_sweep_trades(sweep)
  original_trades$sweep_id <- "trade_roundtrip_saved"
  reopened_trades <- ledgr_sweep_trades(reopened)
  testthat::expect_equal(reopened_trades, original_trades, tolerance = 1e-12)
  testthat::expect_identical(attr(reopened, "sweep_retention", exact = TRUE)$trades, "closed")
  testthat::expect_identical(reopened_trades$trade_seq[reopened_trades$candidate_id == "a"], c(1L, 2L))

  filtered <- reopened[reopened$candidate_id == "b", ]
  testthat::expect_identical(unique(ledgr_sweep_trades(filtered)$candidate_id), "b")
  })
})

# Mutates saved-sweep risk evidence and checks that reopening refuses drift.
# ledgr-test-profile: review
testthat::test_that("saved sweeps fail closed on provenance risk drift", {
  ledgr_test_claim("LCL-1836", block = "LTB-1836",
    rule = "contract-execution-target-risk", kind = "negative")
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_roundtrip_bars(),
    db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "schema2_provenance_drift_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_sweep_roundtrip_experiment(snapshot)
  sweep <- ledgr_sweep_roundtrip_sweep(exp)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "schema2_provenance_drift")

  con <- ledgr:::get_connection(snapshot)
  stored <- DBI::dbGetQuery(
    con,
    "
    SELECT provenance_json
    FROM sweep_candidates
    WHERE sweep_id = 'schema2_provenance_drift'
      AND candidate_row = 1
    "
  )
  provenance <- ledgr:::ledgr_json_read_nested(stored$provenance_json[[1]])
  provenance$risk_chain_hash <- ledgr:::ledgr_risk_chain_hash(ledgr_risk_long_only())
  DBI::dbExecute(
    con,
    "
    UPDATE sweep_candidates
    SET provenance_json = ?
    WHERE sweep_id = 'schema2_provenance_drift'
      AND candidate_row = 1
    ",
    params = list(as.character(ledgr:::canonical_json(provenance)))
  )

  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1836_risk",
    ledgr_sweep_open(snapshot, "schema2_provenance_drift"))
})

# Reopens a saved sweep to check base and dplyr row operations.
# ledgr-test-profile: review
testthat::test_that("reopened sweeps survive dplyr and base row operations", {
  ledgr_test_claim("LCL-0008", block = "LTB-0008",
    rule = "contract-result-fills-and-sweep-restoration", kind = "reference",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_roundtrip_bars(),
    db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "survivability_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  risk <- ledgr_risk_long_only()
  exp <- ledgr_sweep_roundtrip_experiment(snapshot, risk_chain = risk)
  sweep <- ledgr_sweep_roundtrip_sweep(exp)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "survive_saved")
  reopened <- ledgr_sweep_open(snapshot, "survive_saved")

  stripped <- tibble::as_tibble(reopened[2L, ])
  attr(stripped, "risk_chain_hash") <- NULL
  attr(stripped, "risk_plan_json") <- NULL
  restored <- ledgr:::ledgr_sweep_results_restore(stripped, reopened)
  testthat::expect_identical(
    attr(restored, "risk_chain_hash", exact = TRUE),
    attr(reopened, "risk_chain_hash", exact = TRUE)
  )
  testthat::expect_identical(
    attr(restored, "risk_plan_json", exact = TRUE),
    attr(reopened, "risk_plan_json", exact = TRUE)
  )

  historical <- reopened
  attr(historical, "risk_chain_hash") <- NULL
  attr(historical, "risk_plan_json") <- NULL
  restored_historical <- ledgr:::ledgr_sweep_results_restore(
    tibble::as_tibble(historical[2L, ]),
    historical
  )
  testthat::expect_null(attr(restored_historical, "risk_chain_hash", exact = TRUE))
  testthat::expect_null(attr(restored_historical, "risk_plan_json", exact = TRUE))

  filtered <- dplyr::filter(reopened, candidate_id == "b")
  testthat::expect_s3_class(filtered, "ledgr_sweep_results")
  testthat::expect_identical(attr(filtered, "sweep_id", exact = TRUE), "survive_saved")
  testthat::expect_identical(ledgr_sweep_info(filtered)$grid$candidate_rows, 2L)
  testthat::expect_identical(unique(ledgr_sweep_returns(filtered)$candidate_id), "b")
  candidate <- ledgr_candidate(filtered, "b")
  testthat::expect_identical(candidate$candidate_row, 2L)
  testthat::expect_identical(candidate$sweep_meta$sweep_id, "survive_saved")
  testthat::expect_identical(candidate$selection_view$candidate_id, "b")
  testthat::expect_identical(
    candidate$sweep_meta$risk_chain_hash,
    ledgr:::ledgr_risk_chain_hash(risk)
  )
  testthat::expect_identical(
    candidate$sweep_meta$risk_plan_json,
    ledgr:::ledgr_risk_plan_json(risk)
  )

  arranged <- dplyr::arrange(reopened, dplyr::desc(total_return))
  arranged_candidate <- ledgr_candidate(arranged, 1L)
  testthat::expect_identical(arranged$candidate_row, c(2L, 1L))
  testthat::expect_identical(arranged_candidate$candidate_id, "b")
  testthat::expect_identical(arranged_candidate$selection_view$candidate_row, c(2L, 1L))

  sliced <- dplyr::slice(reopened, 2L)
  testthat::expect_identical(ledgr_sweep_info(sliced)$grid$candidate_ids, "b")
  testthat::expect_identical(unique(ledgr_sweep_returns(sliced)$candidate_id), "b")

  base_subset <- reopened[2L, ]
  testthat::expect_s3_class(base_subset, "ledgr_sweep_results")
  testthat::expect_identical(attr(base_subset, "sweep_id", exact = TRUE), "survive_saved")
  testthat::expect_identical(ledgr_sweep_info(base_subset)$grid$candidate_rows, 2L)
  testthat::expect_identical(unique(ledgr_sweep_returns(base_subset)$candidate_id), "b")

  in_memory_subset <- sweep[2L, ]
  testthat::expect_s3_class(in_memory_subset, "ledgr_sweep_results")
  testthat::expect_identical(
    attr(in_memory_subset, "sweep_id", exact = TRUE),
    attr(sweep, "sweep_id", exact = TRUE)
  )
  testthat::expect_identical(ledgr_sweep_info(in_memory_subset)$grid$candidate_rows, 2L)
  testthat::expect_identical(unique(ledgr_sweep_returns(in_memory_subset)$candidate_id), "b")

  for (view in list(filtered, arranged, sliced, base_subset, in_memory_subset)) {
    testthat::expect_identical(
      attr(view, "risk_chain_hash", exact = TRUE),
      ledgr:::ledgr_risk_chain_hash(risk)
    )
    testthat::expect_identical(
      attr(view, "risk_plan_json", exact = TRUE),
      ledgr:::ledgr_risk_plan_json(risk)
    )
  }
})

# Inspects saved JSON projections and refuses denormalized identity drift.
# ledgr-test-profile: review
testthat::test_that("saved sweep storage projections use canonical JSON and validate denormalized identity", {
  ledgr_test_claim("LCL-1838", block = "LTB-1838",
    rule = "contract-execution-target-risk", kind = "reference")
  fixture <- ledgr_sweep_persistence_schema_sweep()
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  sweep <- fixture$sweep

  parent <- ledgr:::ledgr_sweep_storage_parent_row(sweep)
  candidates <- ledgr:::ledgr_sweep_storage_candidate_rows(sweep)
  returns <- ledgr:::ledgr_sweep_storage_return_rows(sweep)

  json_cols <- intersect(ledgr:::ledgr_sweep_storage_json_columns, names(parent))
  for (col in json_cols) {
    testthat::expect_identical(
      parent[[col]][[1]],
      as.character(ledgr:::canonical_json(parent[[col]][[1]])),
      info = col
    )
  }
  candidate_json_cols <- intersect(ledgr:::ledgr_sweep_storage_json_columns, names(candidates))
  for (col in candidate_json_cols) {
    testthat::expect_identical(
      candidates[[col]][[1]],
      as.character(ledgr:::canonical_json(candidates[[col]][[1]])),
      info = col
    )
  }

  testthat::expect_identical(candidates$candidate_row, c(1L, 2L))
  testthat::expect_identical(candidates$cost_model_hash, rep(attr(sweep, "cost_model_hash"), 2L))
  testthat::expect_identical(candidates$metric_context_hash, rep(attr(sweep, "metric_context_hash"), 2L))
  testthat::expect_identical(parent$sweep_schema_version[[1]], ledgr:::ledgr_saved_sweep_schema_version)
  testthat::expect_identical(parent$identity_rule_version[[1]], 6L)
  testthat::expect_identical(parent$risk_chain_hash[[1]], attr(sweep, "risk_chain_hash", exact = TRUE))
  testthat::expect_identical(parent$risk_plan_json[[1]], attr(sweep, "risk_plan_json", exact = TRUE))
  testthat::expect_identical(candidates$risk_chain_hash, rep(attr(sweep, "risk_chain_hash", exact = TRUE), 2L))
  testthat::expect_identical(candidates$risk_plan_json, rep(attr(sweep, "risk_plan_json", exact = TRUE), 2L))
  testthat::expect_identical(
    candidates$params_json[[1]],
    as.character(ledgr:::canonical_json(list(qty = 1)))
  )
  testthat::expect_identical(
    returns$pulse_index[returns$candidate_row == 1L],
    seq_len(sum(returns$candidate_row == 1L))
  )

  corrupted <- sweep
  candidate_features <- attr(corrupted, "candidate_features", exact = TRUE)
  candidate_features$feature_set_hash[[1]] <- "not-the-provenance-hash"
  attr(corrupted, "candidate_features") <- candidate_features
  testthat::expect_error(
    ledgr:::ledgr_sweep_storage_candidate_rows(corrupted),
    class = "ledgr_sweep_storage_identity_mismatch"
  )

  corrupted_risk <- sweep
  corrupted_risk$risk_chain_hash[[1]] <- ledgr:::ledgr_risk_chain_hash(ledgr_risk_long_only())
  testthat::expect_error(
    ledgr:::ledgr_sweep_storage_candidate_rows(corrupted_risk),
    class = "ledgr_sweep_storage_identity_mismatch"
  )

  corrupted_plan <- sweep
  corrupted_plan$provenance[[1]]$risk_plan_json <- ledgr:::ledgr_risk_plan_json(ledgr_risk_long_only())
  testthat::expect_error(
    ledgr:::ledgr_sweep_storage_candidate_rows(corrupted_plan),
    class = "ledgr_sweep_storage_identity_mismatch"
  )
})

testthat::test_that("ledgr_sweep_retention constructs stable retention objects", {
  ledgr_test_claim("LCL-1839", block = "LTB-1839",
    rule = "contract-result-fills-and-sweep-restoration", kind = "reference")
  default <- ledgr_sweep_retention()
  explicit_none <- ledgr_sweep_retention("none")
  completed <- ledgr_sweep_retention("completed")
  trade_retention <- ledgr_sweep_retention(returns = "completed", trades = "closed")

  testthat::expect_s3_class(default, "ledgr_sweep_retention")
  testthat::expect_identical(default, explicit_none)
  testthat::expect_identical(default$retention_schema_version, 2L)
  testthat::expect_identical(default$returns, "none")
  testthat::expect_identical(default$trades, "none")
  testthat::expect_identical(completed$returns, "completed")
  testthat::expect_identical(trade_retention$trades, "closed")
  testthat::expect_identical(
    ledgr:::canonical_json(completed),
    ledgr:::canonical_json(ledgr_sweep_retention("completed"))
  )

  testthat::expect_error(
    ledgr_sweep_retention("bad"),
    class = "ledgr_invalid_sweep_retention"
  )
  testthat::expect_error(
    ledgr_sweep_retention(c("none", "completed")),
    class = "ledgr_invalid_sweep_retention"
  )
  testthat::expect_error(
    ledgr_sweep_retention(NA_character_),
    class = "ledgr_invalid_sweep_retention"
  )
  testthat::expect_error(
    ledgr_sweep_retention(1),
    class = "ledgr_invalid_sweep_retention"
  )
  testthat::expect_error(
    ledgr_sweep_retention(trades = "bad"),
    class = "ledgr_invalid_sweep_retention"
  )

  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))

  testthat::expect_error(
    ledgr_sweep(exp, grid, retain = "completed"),
    class = "ledgr_invalid_sweep_retention"
  )
  invalid <- structure(list(retention_schema_version = 1L, returns = "bad"), class = "ledgr_sweep_retention")
  testthat::expect_error(
    ledgr_sweep(exp, grid, retain = invalid),
    class = "ledgr_invalid_sweep_retention"
  )
})

# Retains the heavy profile for scalar parity between retained and unretained sweeps.
# ledgr-test-profile: heavy_protocol
testthat::test_that("completed retention is accepted without changing scalar identity", {
  ledgr_test_claim("LCL-1840", block = "LTB-1840",
    rule = "contract-result-fills-and-sweep-restoration", kind = "invariant")
  none <- sweep_retention_reference("none")
  completed <- sweep_retention_reference()

  testthat::expect_identical(attr(none, "sweep_retention"), ledgr_sweep_retention("none"))
  testthat::expect_identical(attr(completed, "sweep_retention"), ledgr_sweep_retention("completed"))
  testthat::expect_equal(
    ledgr_sweep_retention_comparable_rows(completed),
    ledgr_sweep_retention_comparable_rows(none)
  )
  testthat::expect_identical(
    attr(completed, "execution_assumptions"),
    attr(none, "execution_assumptions")
  )
  testthat::expect_null(attr(completed, "execution_assumptions")$sweep_retention)

  key_none <- ledgr_candidate_reproduction_key(ledgr_candidate(none, "a"))
  key_completed <- ledgr_candidate_reproduction_key(ledgr_candidate(completed, "a"))
  testthat::expect_equal(
    ledgr_sweep_retention_comparable_key(key_completed),
    ledgr_sweep_retention_comparable_key(key_none)
  )

  testthat::expect_identical(attr(none, "sweep_retention"), ledgr_sweep_retention())

  testthat::expect_identical(
    names(none),
    c(
      "candidate_id", "candidate_row", "status", "completion_json",
      "stop_reason", "affected_instrument_ids", "valuation_state",
      "frozen_instrument_sessions", "max_frozen_equity_weight",
      "frozen_at_end_value", "assumed_terminal_outcomes", "final_equity", "total_return",
      "annualized_return", "volatility", "sharpe_ratio", "max_drawdown",
      "n_trades", "win_rate", "avg_trade", "time_in_market",
      "execution_seed", "error_class", "error_msg", "params",
      "feature_params", "warnings", "diagnostics", "feature_fingerprints", "risk_chain_hash",
      "provenance", "t_engine", "t_results", "t_fills_extract"
    )
  )

})

# Retains the heavy profile for long and wide projections of the cached retained sweep.
# ledgr-test-profile: heavy_protocol
testthat::test_that("completed retention exposes long and wide return series", {
  ledgr_test_claim("LCL-1841", block = "LTB-1841",
    rule = "contract-result-return-panels", kind = "reference")
  out <- sweep_retention_reference()
  long <- ledgr_sweep_returns(out)

  testthat::expect_s3_class(long, "tbl_df")
  testthat::expect_identical(
    names(long),
    c("sweep_id", "candidate_id", "status", "ts_utc", "equity", "period_return")
  )
  testthat::expect_identical(unique(long$sweep_id), attr(out, "sweep_id"))
  testthat::expect_identical(unique(long$candidate_id), c("a", "b"))
  testthat::expect_identical(nrow(long), length(unique(long$ts_utc)) * 2L)

  for (candidate_id in c("a", "b")) {
    rows <- long[long$candidate_id == candidate_id, , drop = FALSE]
    summary_row <- out[out$candidate_id == candidate_id, , drop = FALSE]
    testthat::expect_true(is.na(rows$period_return[[1]]))
    testthat::expect_equal(
      rows$period_return[-1],
      ledgr:::compute_period_returns(rows$equity),
      tolerance = 1e-12
    )
    testthat::expect_equal(rows$equity[[nrow(rows)]], summary_row$final_equity[[1]], tolerance = 1e-12)
  }

  only_b <- ledgr_sweep_returns(out, candidates = "b")
  testthat::expect_identical(unique(only_b$candidate_id), "b")

  wide_returns <- ledgr_sweep_returns_wide(out, candidates = c("b", "a"))
  testthat::expect_identical(names(wide_returns), c("ts_utc", "b", "a"))
  testthat::expect_true(is.na(wide_returns$b[[1]]))
  testthat::expect_equal(
    wide_returns$b,
    only_b$period_return,
    tolerance = 1e-12
  )

  wide_equity <- ledgr_sweep_returns_wide(out, candidates = c("b", "a"), value = "equity")
  testthat::expect_identical(names(wide_equity), c("ts_utc", "b", "a"))
  testthat::expect_equal(wide_equity$b, only_b$equity, tolerance = 1e-12)

  panel <- ledgr_sweep_returns_panel(out, candidates = c("b", "a"))
  testthat::expect_s3_class(panel, "ledgr_sweep_returns_panel")
  testthat::expect_identical(panel$candidate_ids, c("b", "a"))
  testthat::expect_identical(panel$completed_candidate_ids, c("a", "b"))
  testthat::expect_identical(panel$excluded_candidate_ids, character())
  testthat::expect_true(panel$first_row_dropped)
  testthat::expect_identical(colnames(panel$matrix), c("b", "a"))
  testthat::expect_identical(nrow(panel$matrix), length(unique(long$ts_utc)) - 1L)
  testthat::expect_equal(unname(panel$matrix[, "b"]), only_b$period_return[-1L], tolerance = 1e-12)
  testthat::expect_identical(
    rownames(panel$matrix),
    format(as.POSIXct(only_b$ts_utc[-1L], tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )

  projected_matrix <- ledgr_sweep_returns_matrix(out, candidates = c("b", "a"))
  testthat::expect_identical(dimnames(projected_matrix), dimnames(panel$matrix))
  projected_matrix_values <- projected_matrix
  attr(projected_matrix_values, "ledgr_return_panel") <- NULL
  testthat::expect_equal(projected_matrix_values, panel$matrix, tolerance = 1e-12)
  testthat::expect_identical(attr(projected_matrix, "ledgr_return_panel")$candidate_ids, c("b", "a"))
  testthat::expect_identical(attr(projected_matrix, "ledgr_return_panel")$value, "returns")

  projected_frame <- ledgr_sweep_returns_data_frame(out, candidates = c("b", "a"))
  testthat::expect_true(is.data.frame(projected_frame))
  testthat::expect_false(inherits(projected_frame, "tbl_df"))
  testthat::expect_identical(names(projected_frame), c("b", "a"))
  testthat::expect_equal(projected_frame$b, only_b$period_return[-1L], tolerance = 1e-12)

})

testthat::test_that("ledgr_return_panel constructs source-neutral return evidence", {
  ledgr_test_claim("LCL-1842", block = "LTB-1842",
    rule = "contract-result-return-panels", kind = "reference")
  returns <- cbind(
    a = c(0.01, -0.02, 0.03, 0.00),
    b = c(0.02, -0.01, 0.01, 0.02)
  )
  panel <- ledgr_return_panel(returns)

  testthat::expect_s3_class(panel, "ledgr_return_panel")
  testthat::expect_identical(panel$source, "user_return_panel")
  testthat::expect_identical(panel$value, "returns")
  testthat::expect_identical(panel$labels, sprintf("period_%06d", 1:4))
  testthat::expect_identical(rownames(panel$matrix), panel$labels)
  testthat::expect_identical(panel$candidate_ids, c("a", "b"))
  testthat::expect_match(panel$panel_hash, "^[0-9a-f]{64}$")
  testthat::expect_true(all(is.na(panel$sweep_id)))
  testthat::expect_null(panel$input_identity)

  dates <- as.Date("2020-01-01") + 0:3
  dated <- ledgr_return_panel(as.data.frame(returns), ts = dates)
  testthat::expect_identical(
    dated$labels,
    format(as.POSIXct(dates, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
  testthat::expect_false(identical(panel$panel_hash, dated$panel_hash))

  long <- tibble::tibble(
    candidate_id = rep(c("a", "b"), each = 4L),
    period_label = rep(panel$labels, 2L),
    period_return = c(returns[, "a"], returns[, "b"])
  )
  long_panel <- ledgr_return_panel(long)
  testthat::expect_identical(long_panel$panel_hash, panel$panel_hash)
  testthat::expect_equal(long_panel$matrix, panel$matrix, tolerance = 1e-12)

  local({
  sweep <- sweep_retention_reference()
  panel <- ledgr_sweep_returns_panel(sweep)
  direct <- ledgr_return_panel(panel$matrix, ts = panel$ts_utc)

  testthat::expect_s3_class(panel, "ledgr_return_panel")
  testthat::expect_s3_class(panel, "ledgr_sweep_returns_panel")
  testthat::expect_identical(panel$source, "retained_sweep_returns")
  testthat::expect_identical(panel$sweep_id, attr(sweep, "sweep_id"))
  testthat::expect_identical(panel$input_identity$sweep_id, attr(sweep, "sweep_id"))
  testthat::expect_identical(panel$panel_hash, direct$panel_hash)
  })
})

testthat::test_that("ledgr_return_panel fails loudly on malformed input", {
  ledgr_test_claim("LCL-1843", block = "LTB-1843",
    rule = "contract-result-return-panels", kind = "negative")
  returns <- matrix(c(0.01, 0.02, 0.03, 0.04), ncol = 2)

  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1843_1",
    ledgr_return_panel(returns))
  colnames(returns) <- c("a", "a")
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1843_2",
    ledgr_return_panel(returns))
  colnames(returns) <- c("a", "b")
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1843_3",
    ledgr_return_panel(returns, ts = c("x", "y")))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1843_4",
    ledgr_return_panel(data.frame(candidate_id = "a", period_return = 0.01, extra = 1)))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1843_5",
    ledgr_return_panel(data.frame(candidate_id = c("a", "a"), period_return = c(0.01, 0.02), period_label = "p1")))

  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1843_6",
    ledgr_return_panel(data.frame(candidate_id = "a", x = 1)))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1843_7",
    ledgr_pbo(returns, S = 4L))
  panel <- ledgr_return_panel(returns)
  panel$panel_hash <- paste(rep("0", 64), collapse = "")
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1843_8",
    ledgr_pbo(panel, S = 4L))
})

# Retains the heavy profile for return-only and closed-trade retention sweeps.
# ledgr-test-profile: heavy_protocol
testthat::test_that("closed-trade retention exposes deterministic minimal trade evidence", {
  ledgr_test_claim("LCL-1844", block = "LTB-1844",
    rule = "contract-result-fills-and-sweep-restoration", kind = "reference",
    faults = c("batch_fault", "control_simple_unrelated_error", "control_unrelated", "cost_columns_short", "fault_before_append", "simple_close_sign", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars(5L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) {
      targets["AAA"] <- params$qty
    } else if (identical(ctx$ts_utc, "2020-01-02T00:00:00Z")) {
      targets["AAA"] <- 0
    } else if (identical(ctx$ts_utc, "2020-01-03T00:00:00Z")) {
      targets["AAA"] <- params$qty
    } else if (identical(ctx$ts_utc, "2020-01-04T00:00:00Z")) {
      targets["AAA"] <- 0
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  none <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  retained <- ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention(returns = "completed", trades = "closed")
  )
  trades <- ledgr_sweep_trades(retained)

  testthat::expect_error(
    ledgr_sweep_trades(none),
    class = "ledgr_sweep_trades_unretained"
  )
  testthat::expect_identical(
    names(trades),
    c(
      "sweep_id", "candidate_id", "candidate_row", "trade_seq",
      "close_ts_utc", "realized_pnl", "win_loss"
    )
  )
  testthat::expect_identical(unique(trades$sweep_id), attr(retained, "sweep_id"))
  testthat::expect_identical(unique(trades$candidate_id), c("a", "b"))
  testthat::expect_identical(trades$trade_seq[trades$candidate_id == "a"], c(1L, 2L))
  testthat::expect_identical(trades$trade_seq[trades$candidate_id == "b"], c(1L, 2L))
  testthat::expect_equal(
    trades$realized_pnl[trades$candidate_id == "a"],
    c(1, 1),
    tolerance = 1e-12
  )
  testthat::expect_identical(trades$win_loss[trades$candidate_id == "a"], c("WIN", "WIN"))

  only_b <- ledgr_sweep_trades(retained, candidates = "b")
  testthat::expect_identical(unique(only_b$candidate_id), "b")
  testthat::expect_identical(only_b$trade_seq, c(1L, 2L))

  corrupted <- retained
  retained_trades <- attr(corrupted, "sweep_trades", exact = TRUE)
  retained_trades <- retained_trades[retained_trades$candidate_id != "b", , drop = FALSE]
  attr(corrupted, "sweep_trades") <- retained_trades
  testthat::expect_error(
    ledgr_sweep_trades(corrupted),
    class = "ledgr_sweep_trades_candidate_not_retained"
  )

  testthat::expect_equal(
    ledgr_sweep_retention_comparable_rows(retained),
    ledgr_sweep_retention_comparable_rows(none)
  )
})

# Retains the heavy profile for unretained, failed-candidate and trade-only sweeps.
# ledgr-test-profile: heavy_protocol
testthat::test_that("retained return accessors fail loudly for unretained, missing, and failed candidates", {
  ledgr_test_claim("LCL-1845", block = "LTB-1845",
    rule = "contract-result-fills-and-sweep-restoration", kind = "negative")
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    if (isTRUE(params$fail)) {
      stop("candidate failed")
    }
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(
    good = list(strategy = list(qty = 1, fail = FALSE)),
    bad = list(strategy = list(qty = 1, fail = TRUE))
  )

  unretained <- ledgr_sweep(exp, grid, seed = 123L)
  retained <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))

  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1845_1",
    ledgr_sweep_returns(unretained))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1845_2",
    ledgr_sweep_returns_panel(unretained))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1845_3",
    ledgr_sweep_returns(retained, candidates = "missing"))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1845_4",
    ledgr_sweep_returns(retained, candidates = "bad"))
  retained_trades <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention(trades = "closed"))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1845_5",
    ledgr_sweep_trades(unretained))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1845_6",
    ledgr_sweep_trades(retained_trades, candidates = "missing"))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1845_7",
    ledgr_sweep_trades(retained_trades, candidates = "bad"))

  long <- ledgr_sweep_returns(retained)
  testthat::expect_identical(unique(long$candidate_id), "good")
  testthat::expect_false("bad" %in% long$candidate_id)

  panel <- ledgr_sweep_returns_panel(retained)
  testthat::expect_identical(panel$candidate_ids, "good")
  testthat::expect_identical(panel$completed_candidate_ids, "good")
  testthat::expect_identical(panel$excluded_candidate_ids, "bad")
})

# Retains the heavy profile for a retained sweep with a deliberately ragged return grid.
# ledgr-test-profile: heavy_protocol
testthat::test_that("retained-return panels fail closed for ragged complete grids", {
  ledgr_test_claim("LCL-1846", block = "LTB-1846",
    rule = "contract-result-return-panels", kind = "negative",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  out <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  ragged <- out
  retained <- attr(ragged, "sweep_returns", exact = TRUE)
  last_b <- max(retained$ts_utc[retained$candidate_id == "b"])
  retained <- retained[!(retained$candidate_id == "b" & retained$ts_utc == last_b), , drop = FALSE]
  attr(ragged, "sweep_returns") <- retained

  err <- rlang::catch_cnd(ledgr_sweep_returns_panel(ragged, candidates = c("a", "b")))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb_1846_ragged", stop(err))
  testthat::expect_s3_class(err, "ledgr_sweep_returns_incomplete_panel")
  testthat::expect_s3_class(err, "ledgr_validation_pbo_incomplete_panel")
  testthat::expect_true("b" %in% err$candidate_ids)
  testthat::expect_true(length(err$missing_timestamps$b) > 0L)

  permissive <- ledgr_sweep_returns_matrix(ragged, candidates = c("a", "b"), complete = FALSE)
  testthat::expect_identical(colnames(permissive), c("a", "b"))
  testthat::expect_true(is.na(permissive[nrow(permissive), "b"]))
})

# Builds a retained sweep for the optional xts projection.
# ledgr-test-profile: review
testthat::test_that("xts retained-return projection labels external evidence when available", {
  ledgr_test_claim("LCL-1847", block = "LTB-1847",
    rule = "contract-result-return-panels", kind = "reference")
  testthat::skip_if_not_installed("xts")

  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  out <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  only_b <- ledgr_sweep_returns(out, candidates = "b")
  projected_xts <- ledgr_sweep_returns_xts(out, candidates = c("b", "a"))

  testthat::expect_s3_class(projected_xts, "xts")
  testthat::expect_equal(as.numeric(projected_xts[, "b"]), only_b$period_return[-1L], tolerance = 1e-12)
  testthat::expect_identical(attr(projected_xts, "ledgr_external_evidence")$package, "xts")
  testthat::expect_identical(attr(projected_xts, "ledgr_return_panel")$candidate_ids, c("b", "a"))
})

# Review profile inspects optional-adapter package metadata without executing a sweep.
# ledgr-test-profile: review
testthat::test_that("return projection adapters remain optional and out of imports", {
  ledgr_test_claim("LCL-1848", block = "LTB-1848",
    rule = "contract-result-return-panels", kind = "reference")
  root <- testthat::test_path("..", "..")
  description_path <- file.path(root, "DESCRIPTION")
  testthat::skip_if_not(
    file.exists(description_path),
    "source package metadata not available during installed-package tests"
  )
  description <- read.dcf(description_path)
  imports <- trimws(unlist(strsplit(description[, "Imports"], "[,\n]")))
  suggests <- trimws(unlist(strsplit(description[, "Suggests"], "[,\n]")))
  testthat::expect_true("xts" %in% suggests)
  testthat::expect_false("xts" %in% imports)

  testthat::expect_false("pbo" %in% imports)
  testthat::expect_false("quantstrat" %in% imports)
  testthat::expect_false("quantstrat" %in% suggests)
  namespace <- readLines(file.path(root, "NAMESPACE"), warn = FALSE)
  testthat::expect_false(any(grepl("^import(From)?\\((xts|pbo|quantstrat)([,)]|$)", namespace)))
})

# Retains the heavy profile for final-bar retained returns beside a failed candidate.
# ledgr-test-profile: heavy_protocol
testthat::test_that("retained returns keep final equity row with final-bar no-fill warning", {
  ledgr_test_claim("LCL-1849", block = "LTB-1849",
    rule = "contract-result-fills-and-sweep-restoration", kind = "reference",
    faults = c("batch_fault", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    if (isTRUE(params$fail)) stop("candidate failed")
    targets <- ctx$flat()
    if (identical(ctx$ts_utc, "2020-01-06T00:00:00Z")) {
      targets["AAA"] <- params$qty
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list(qty = 1, fail = FALSE)), failed = list(strategy = list(qty = 1, fail = TRUE)))

  out <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  long <- ledgr_sweep_returns(out)

  testthat::expect_identical(nrow(long), 6L)
  testthat::expect_identical(long$ts_utc[[nrow(long)]], as.POSIXct("2020-01-06", tz = "UTC"))
  testthat::expect_equal(long$equity[[nrow(long)]], out$final_equity[[1]], tolerance = 1e-12)
  testthat::expect_true("final_pulse_no_execution" %in%
    out$diagnostics[[1]]$reason_code)

  testthat::expect_identical(as.character(out$status), c("DONE", "FAILED"))
  testthat::expect_identical(unique(as.character(long$candidate_id)), "candidate")
  testthat::expect_error(ledgr_sweep_returns(out, candidates = "failed"),
    class = "ledgr_sweep_returns_candidate_not_completed")
})

# Retains the heavy profile for a four-candidate retained sweep with reserved labels.
# ledgr-test-profile: heavy_protocol
testthat::test_that("wide return projections reversibly escape reserved candidate ids", {
  ledgr_test_claim("LCL-1850", block = "LTB-1850",
    rule = "contract-result-return-panels", kind = "invariant",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("sweep_three"), "sweep_three")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  reserved_prefix_id <- "..ledgr_candidate_6162"
  utf8_reserved_id <- paste0("..ledgr_candidate_", intToUtf8(233L))
  specs <- stats::setNames(
    lapply(1:4, function(qty) list(strategy = list(qty = qty))),
    c("ts_utc", reserved_prefix_id, utf8_reserved_id, "plain")
  )
  grid <- do.call(ledgr_grid_named, specs)
  sweep <- ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention("completed")
  )
  long <- ledgr_sweep_returns(sweep)
  wide <- ledgr_sweep_returns_wide(sweep)
  encoded_ts <- ledgr:::ledgr_sweep_wide_candidate_name("ts_utc")
  encoded_prefix <- ledgr:::ledgr_sweep_wide_candidate_name(reserved_prefix_id)
  encoded_utf8 <- ledgr:::ledgr_sweep_wide_candidate_name(utf8_reserved_id)

  testthat::expect_identical(
    names(wide),
    c("ts_utc", encoded_ts, encoded_prefix, encoded_utf8, "plain")
  )
  testthat::expect_identical(wide$ts_utc, unique(as.POSIXct(long$ts_utc, tz = "UTC")))
  for (pair in list(
    c("ts_utc", encoded_ts),
    c(reserved_prefix_id, encoded_prefix),
    c(utf8_reserved_id, encoded_utf8),
    c("plain", "plain")
  )) {
    rows <- long[long$candidate_id == pair[[1]], , drop = FALSE]
    testthat::expect_equal(wide[[pair[[2]]]], rows$period_return, tolerance = 1e-12)
    testthat::expect_identical(ledgr:::ledgr_sweep_wide_candidate_id(pair[[2]]), pair[[1]])
  }
  testthat::expect_identical(
    colnames(ledgr_sweep_returns_matrix(sweep)),
    c("ts_utc", reserved_prefix_id, utf8_reserved_id, "plain")
  )
  testthat::expect_identical(
    unique(long$candidate_id),
    c("ts_utc", reserved_prefix_id, utf8_reserved_id, "plain")
  )
  testthat::expect_identical(ledgr_candidate(sweep, "ts_utc")$candidate_id, "ts_utc")
  ledgr_sweep_save(sweep, snapshot, sweep_id = "reserved-wide-roundtrip")
  reopened <- ledgr_sweep_open(snapshot, "reserved-wide-roundtrip")
  testthat::expect_identical(ledgr_sweep_returns_wide(reopened), wide)
  testthat::expect_identical(
    unique(ledgr_sweep_returns(reopened)$candidate_id),
    c("ts_utc", reserved_prefix_id, utf8_reserved_id, "plain")
  )
  testthat::expect_error(
    ledgr:::ledgr_sweep_wide_candidate_id("..ledgr_candidate_not-hex"),
    class = "ledgr_invalid_sweep_projection"
  )
})
