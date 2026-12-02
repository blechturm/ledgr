# Strategy provenance and recovery (contracts.md#contract-strategy-provenance):
# what a run stores about its strategy and parameters, and what
# ledgr_run_strategy() returns from it with and without trust.
#
# Reference: the stored provenance row read back from the store, and a
# recovered strategy rerun against the original run's fills.
# Invariant: changing parameters or source changes the matching hash.
# Negative: the pin's recorded class chain and literal message for a hash
# mismatch and an unparsable trusted source
# (fixtures/strategy-surface/refusals.csv).
#
# Not tested here: the reproducibility tiers themselves
# (test-strategy-reproducibility.R), the signature rule
# (test-strategy-supported-surface.R) and the refusal of a store older than
# provenance (test-persistence-current-format.R, LTB-0262).

# Rewrites columns of one run's provenance row in a closed store and checks
# the write took.
ledgr_test_replace_run_provenance <- function(db_path, run_id, values) {
  opened <- ledgr_test_open_duckdb(db_path)
  con <- opened$con
  drv <- opened$drv
  on.exit({
    suppressWarnings(try(DBI::dbExecute(con, "CHECKPOINT"), silent = TRUE))
    suppressWarnings(try(DBI::dbDisconnect(con, shutdown = TRUE), silent = TRUE))
    suppressWarnings(try(duckdb::duckdb_shutdown(drv), silent = TRUE))
  }, add = TRUE)

  row <- DBI::dbGetQuery(
    con,
    "SELECT * FROM run_provenance WHERE run_id = ?",
    params = list(run_id)
  )
  testthat::expect_identical(nrow(row), 1L)
  for (nm in names(values)) {
    testthat::expect_true(nm %in% names(row))
    changed <- DBI::dbExecute(
      con,
      sprintf("UPDATE run_provenance SET %s = ? WHERE run_id = ?", DBI::dbQuoteIdentifier(con, nm)),
      params = list(values[[nm]], run_id)
    )
    testthat::expect_identical(as.integer(changed), 1L)
  }

  updated <- DBI::dbGetQuery(
    con,
    "SELECT * FROM run_provenance WHERE run_id = ?",
    params = list(run_id)
  )
  testthat::expect_identical(nrow(updated), 1L)
  for (nm in names(values)) {
    testthat::expect_identical(updated[[nm]][[1]], values[[nm]])
  }
  invisible(TRUE)
}

# Stores `source` as a run's strategy source with its valid hash.
rewrite_source <- function(db_path, run_id, source, ...) {
  ledgr_test_replace_run_provenance(db_path, run_id, c(list(
    strategy_source = source,
    strategy_source_hash = digest::digest(source, algo = "sha256")
  ), list(...)))
}

# Two durable runs.
# ledgr-test-profile: review
testthat::test_that("a run passes its params to function(ctx, params), list() by default, and stores the strategy's provenance", {
  ledgr_test_claim("LCL-1924", block = "LTB-1924", rule = "contract-strategy-provenance", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    qty <- sum(abs(params$qty))
    id <- paste0("TEST", "_A")
    if (!is.na(qty)) {
      targets[id] <- qty
    }
    targets
  }

  bt <- ledgr_test_run(
    data = test_bars,
    strategy = strategy,
    strategy_params = list(qty = 2),
    start = "2020-01-01",
    end = "2020-01-05",
    initial_cash = 10000,
    db_path = db_path,
    run_id = "params-run",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)

  ledger <- tibble::as_tibble(bt, what = "ledger")
  fills <- ledger[ledger$event_type == "FILL" & ledger$instrument_id == "TEST_A", , drop = FALSE]
  testthat::expect_true(any(as.numeric(fills$qty) == 2))

  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  provenance <- DBI::dbGetQuery(
    opened$con,
    "SELECT * FROM run_provenance WHERE run_id = 'params-run'"
  )

  testthat::expect_equal(nrow(provenance), 1L)
  testthat::expect_identical(provenance$strategy_type[[1]], "functional")
  testthat::expect_identical(provenance$reproducibility_level[[1]], "tier_1")
  testthat::expect_identical(provenance$strategy_source_capture_method[[1]], "deparse_function")
  testthat::expect_true(grepl("function", provenance$strategy_source[[1]], fixed = TRUE))
  testthat::expect_true(grepl("params", provenance$strategy_source[[1]], fixed = TRUE))
  testthat::expect_match(provenance$strategy_source_hash[[1]], "^[0-9a-f]{64}$")
  testthat::expect_match(provenance$strategy_params_hash[[1]], "^[0-9a-f]{64}$")
  testthat::expect_true(grepl("\"qty\":2", provenance$strategy_params_json[[1]], fixed = TRUE))
  testthat::expect_identical(provenance$ledgr_version[[1]], as.character(utils::packageVersion("ledgr")))
  testthat::expect_identical(provenance$R_version[[1]], as.character(getRversion()))

  created <- DBI::dbGetQuery(
    opened$con,
    "
    SELECT r.created_at_utc AS run_created_at_utc,
           p.created_at_utc AS provenance_created_at_utc
    FROM runs r
    JOIN run_provenance p ON p.run_id = r.run_id
    WHERE r.run_id = 'params-run'
    "
  )
  testthat::expect_identical(
    as.numeric(created$provenance_created_at_utc[[1]]),
    as.numeric(created$run_created_at_utc[[1]])
  )

  # Omitted params reach the strategy as list().
  empty_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(empty_path), add = TRUE)
  empty_params <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- if (identical(params, list())) 1 else 0
    targets
  }
  empty_bt <- ledgr_test_run(
    data = test_bars,
    strategy = empty_params,
    start = "2020-01-01",
    end = "2020-01-05",
    initial_cash = 10000,
    db_path = empty_path,
    run_id = "empty-params-run",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(empty_bt), add = TRUE)
  empty_ledger <- tibble::as_tibble(empty_bt, what = "ledger")
  empty_fills <- empty_ledger[empty_ledger$event_type == "FILL" & empty_ledger$instrument_id == "TEST_A", , drop = FALSE]
  testthat::expect_true(any(as.numeric(empty_fills$qty) == 1))
})

# Three durable runs, each on its own snapshot.
# ledgr-test-profile: heavy_protocol
testthat::test_that("changing params changes the params hash and changing source changes the source hash", {
  ledgr_test_claim("LCL-1925", block = "LTB-1925", rule = "contract-strategy-provenance", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  strategy_a <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- params$qty
    targets
  }
  strategy_b <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- params$qty + 1
    targets
  }

  run_provenance <- function(strategy, strategy_params, run_id) {
    db_path <- tempfile(fileext = ".duckdb")
    on.exit(unlink(db_path), add = TRUE)
    bt <- ledgr_test_run(
      data = test_bars,
      strategy = strategy,
      strategy_params = strategy_params,
      start = "2020-01-01",
      end = "2020-01-05",
      db_path = db_path,
      run_id = run_id,
      cost_model = ledgr_cost_zero()
    )
    on.exit(close(bt), add = TRUE)
    close(bt)

    opened <- ledgr_test_open_duckdb(db_path)
    on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
    DBI::dbGetQuery(
      opened$con,
      "
      SELECT run_id, strategy_source_hash, strategy_params_hash
      FROM run_provenance
      WHERE run_id = ?
      ",
      params = list(run_id)
    )
  }

  provenance <- rbind(
    run_provenance(strategy_a, list(qty = 1), "hash-a"),
    run_provenance(strategy_a, list(qty = 2), "hash-b"),
    run_provenance(strategy_b, list(qty = 1), "hash-c")
  )

  testthat::expect_false(identical(
    provenance$strategy_params_hash[provenance$run_id == "hash-a"],
    provenance$strategy_params_hash[provenance$run_id == "hash-b"]
  ))
  testthat::expect_false(identical(
    provenance$strategy_source_hash[provenance$run_id == "hash-a"],
    provenance$strategy_source_hash[provenance$run_id == "hash-c"]
  ))
})

# A durable run whose stored provenance is rewritten.
# ledgr-test-profile: review
testthat::test_that("without trust ledgr_run_strategy returns the stored source and tier warnings without parsing or evaluating it", {
  ledgr_test_claim("LCL-1926", block = "LTB-1926", rule = "contract-strategy-provenance", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- params$qty
    targets
  }

  bt <- ledgr_test_run(
    data = test_bars,
    strategy = strategy,
    strategy_params = list(qty = 2),
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "extract-tier-1",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)
  close(bt)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  extracted <- ledgr_run_strategy(snapshot, "extract-tier-1")
  testthat::expect_s3_class(extracted, "ledgr_extracted_strategy")
  testthat::expect_false("strategy_function" %in% names(extracted))
  testthat::expect_identical(extracted$reproducibility_level, "tier_1")
  testthat::expect_equal(extracted$strategy_params$qty, 2)
  testthat::expect_true(grepl("function", extracted$strategy_source_text, fixed = TRUE))
  testthat::expect_true(extracted$hash_verified)
  testthat::expect_identical(extracted$trust, FALSE)

  printed <- utils::capture.output(print(extracted))
  testthat::expect_true(any(grepl("ledgr Extracted Strategy", printed, fixed = TRUE)))
  testthat::expect_false(any(grepl("targets <- ctx", printed, fixed = TRUE)))

  # A Tier 2 record carries its warning with and without trust.
  rewrite_source(db_path, "extract-tier-1", "function(ctx, params) { targets <- ctx$flat(); targets }",
                 strategy_source_capture_method = "deparse_function", reproducibility_level = "tier_2")
  tier_2 <- ledgr_run_strategy(snapshot, "extract-tier-1")
  testthat::expect_identical(tier_2$reproducibility_level, "tier_2")
  testthat::expect_true(any(grepl("may depend on external state", tier_2$warnings, fixed = TRUE)))
  testthat::expect_true(any(grepl("Warnings:", utils::capture.output(print(tier_2)), fixed = TRUE)))
  trusted <- ledgr_run_strategy(snapshot, "extract-tier-1", trust = TRUE)
  testthat::expect_true(is.function(trusted$strategy_function))
  testthat::expect_true(any(grepl("may depend on external state", trusted$warnings, fixed = TRUE)))

  # Without trust, source that cannot parse is returned as text.
  rewrite_source(db_path, "extract-tier-1", "function(ctx, params) {")
  untrusted <- ledgr_run_strategy(snapshot, "extract-tier-1", trust = FALSE)
  testthat::expect_identical(untrusted$strategy_source_text, "function(ctx, params) {")
  testthat::expect_false("strategy_function" %in% names(untrusted))
})

# A durable run whose stored provenance is rewritten.
# ledgr-test-profile: review
testthat::test_that("ledgr_run_strategy refuses a stored source whose hash does not match, and a trusted source that cannot parse", {
  ledgr_test_claim("LCL-1927", block = "LTB-1927", rule = "contract-strategy-provenance", kind = "negative",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  external_qty <- 0
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- external_qty
    targets
  }
  bt <- ledgr_test_run(
    data = test_bars,
    strategy = strategy,
    strategy_params = list(),
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "extract-mismatch",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)
  close(bt)

  ledgr_test_replace_run_provenance(
    db_path,
    "extract-mismatch",
    list(
      strategy_source = "function(ctx, params) ctx$flat()",
      strategy_source_hash = "definitely-not-the-current-source-hash"
    )
  )
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  ledgr_test_expect_refusal("strategy-surface", "source_hash_mismatch", ledgr_run_strategy(snapshot, "extract-mismatch"))

  rewrite_source(db_path, "extract-mismatch", "function(ctx, params) {")
  ledgr_test_expect_refusal("strategy-surface", "trusted_source_unparsable",
                            ledgr_run_strategy(snapshot, "extract-mismatch", trust = TRUE))
})

# Two durable runs on their own snapshot.
# ledgr-test-profile: review
testthat::test_that("trusted recovery verifies the hash and resolves what Tier 1 allows and nothing more", {
  ledgr_test_claim("LCL-0133", block = "LTB-0133", rule = "contract-strategy-provenance", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(db_path, paste0(db_path, ".wal")), force = TRUE), add = TRUE)
  closes <- c(100 + 0:11, 100 - 0:11 / 2)
  bars <- data.frame(
    ts_utc = rep(as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:11, 2L),
    instrument_id = rep(c("AAA", "BBB"), each = 12L),
    open = closes, high = closes + 1, low = closes - 1, close = closes, volume = 1000
  )
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path, snapshot_id = "recovery")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  # Tier 1: the helper pipeline, the context warmup form and an unqualified
  # recommended-R function.
  strategy <- function(ctx, params) {
    returns <- ledgr_signal_return(ctx, lookback = 5)
    if (!ledgr_passed_warmup(ctx, returns)) {
      return(ctx$flat())
    }
    qty <- median(c(params$qty, params$qty))
    ctx |>
      ledgr_selection(where = returns > params$min_return, missing = "exclude") |>
      ledgr_target_quantity(ctx, qty)
  }
  testthat::expect_identical(ledgr_strategy_preflight(strategy)$tier, "tier_1")
  experiment <- function(fn) {
    ledgr_experiment(
      snapshot, fn,
      features = list(ledgr_ind_returns(5)),
      opening = ledgr_opening(cash = 10000),
      cost_model = ledgr_cost_zero()
    )
  }
  params <- list(min_return = 0, qty = 3)
  original <- suppressWarnings(ledgr_run(experiment(strategy), params = params, run_id = "original"))
  on.exit(close(original), add = TRUE)

  trusted <- ledgr_run_strategy(snapshot, "original", trust = TRUE)
  testthat::expect_true(trusted$hash_verified)
  testthat::expect_true(trusted$trust)
  testthat::expect_identical(names(formals(trusted$strategy_function)), c("ctx", "params"))
  rerun <- suppressWarnings(ledgr_run(
    experiment(trusted$strategy_function),
    params = trusted$strategy_params,
    run_id = "recovered"
  ))
  on.exit(close(rerun), add = TRUE)
  fills <- function(bt) {
    out <- as.data.frame(ledgr_results(bt, "fills"))
    out[, setdiff(names(out), c("run_id", "event_id")), drop = FALSE]
  }
  testthat::expect_gt(nrow(fills(original)), 0L)
  testthat::expect_identical(fills(rerun), fills(original))

  # A stored source that reaches a global object or a ledgr internal recovers,
  # but cannot resolve either name.
  assign("ledgr_test_recovery_global", 1, envir = globalenv())
  on.exit(rm("ledgr_test_recovery_global", envir = globalenv()), add = TRUE)
  close(rerun)
  close(original)
  rewrite_source(db_path, "original", "function(ctx, params) ledgr_test_recovery_global")
  testthat::expect_error(
    ledgr_run_strategy(snapshot, "original", trust = TRUE)$strategy_function(NULL, list()),
    "ledgr_test_recovery_global"
  )
  rewrite_source(db_path, "original", "function(ctx, params) ledgr_strategy_tier1_package(\"sum\")")
  testthat::expect_error(
    ledgr_run_strategy(snapshot, "original", trust = TRUE)$strategy_function(NULL, list()),
    "ledgr_strategy_tier1_package"
  )

  # trust = FALSE parses and evaluates nothing: source that cannot parse is
  # returned as text.
  rewrite_source(db_path, "original", "function(ctx, params) {")
  untrusted <- ledgr_run_strategy(snapshot, "original", trust = FALSE)
  testthat::expect_identical(untrusted$strategy_source_text, "function(ctx, params) {")
  testthat::expect_false("strategy_function" %in% names(untrusted))
})
