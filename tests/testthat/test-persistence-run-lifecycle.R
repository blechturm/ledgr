# Run metadata lifecycle: labels, archives and tags change only run metadata,
# never identity, and run open admits only completed runs
# (contracts.md#contract-persistence-run-lifecycle); the run list's columns
# and completion projection (contracts.md#contract-persistence-run-discovery);
# snapshot-first store APIs (contracts.md#contract-persistence-snapshot-workflows).
#
# Invariant: identity columns equal before and after every metadata write.
# Reference: the run list's column names and order, the tags written.
# Negative: the contracted refusal classes.
#
# Not tested here: fresh-connection visibility of metadata writes
# (test-persistence-connections.R); refusal of unmarked stores at these
# entries (test-persistence-current-format.R); run info and telemetry
# (test-persistence-telemetry-and-recovery.R).

# A durable run whose status is rewritten twice; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("ledgr_run_label sets and clears a label on runs of any status without changing identity", {
  ledgr_test_claim("LCL-1519", block = "LTB-1519", rule = "contract-persistence-run-lifecycle", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- 1
    targets
  }

  bt <- ledgr_test_run(
    data = test_bars,
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "label-run",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)
  close(bt)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  before <- ledgr_run_info(snapshot, "label-run")
  identity_cols <- c("run_id", "config_hash", "snapshot_id")

  labeled <- ledgr_run_label(snapshot, "label-run", "baseline")
  testthat::expect_s3_class(labeled, "ledgr_snapshot")
  labeled_info <- ledgr_run_info(snapshot, "label-run")
  testthat::expect_identical(labeled_info$label, "baseline")
  testthat::expect_identical(labeled_info[identity_cols], before[identity_cols])

  ledgr_run_label(snapshot, "label-run", "")
  cleared <- ledgr_run_info(snapshot, "label-run")
  testthat::expect_true(is.na(cleared$label))

  testthat::expect_error(
    ledgr_run_label(snapshot, "missing-run", "label"),
    class = "ledgr_run_not_found"
  )
  testthat::expect_error(
    ledgr_run_label(snapshot, "label-run", NA_character_),
    class = "ledgr_invalid_args"
  )

  # A failed run is labelled and a running one archived; neither status
  # changes.
  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  DBI::dbExecute(opened$con, "UPDATE runs SET status = 'FAILED', error_msg = 'bad params' WHERE run_id = 'label-run'")
  ledgr_run_label(snapshot, "label-run", "failed bad params")
  failed_label <- ledgr_run_info(snapshot, "label-run")
  testthat::expect_identical(failed_label$status, "FAILED")
  testthat::expect_identical(failed_label$label, "failed bad params")

  DBI::dbExecute(opened$con, "UPDATE runs SET status = 'RUNNING' WHERE run_id = 'label-run'")
  ledgr_run_archive(snapshot, "label-run", reason = "stale running test")
  running_archive <- ledgr_run_info(snapshot, "label-run")
  testthat::expect_identical(running_archive$status, "RUNNING")
  testthat::expect_true(running_archive$archived)
  testthat::expect_identical(running_archive$archive_reason, "stale running test")
})

# Two durable runs, so review.
# ledgr-test-profile: review
testthat::test_that("the run list shows every run with its completion projection, and an idempotent archive hides a run without changing identity", {
  ledgr_test_claim("LCL-1520", block = "LTB-1520", rule = "contract-persistence-run-lifecycle", kind = "invariant",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  bt <- ledgr_test_run(
    data = test_bars,
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "archive-run",
    cost_model = ledgr_cost_zero()
  )
  close(bt)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  other <- ledgr_test_run(
    snapshot = snapshot,
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "kept-run",
    cost_model = ledgr_cost_zero()
  )
  close(other)

  runs <- ledgr_run_list(snapshot)
  testthat::expect_s3_class(runs, "tbl_df")
  testthat::expect_true(all(c("archive-run", "kept-run") %in% runs$run_id))
  testthat::expect_true(all(c(
    "run_id", "snapshot_hash", "status", "reproducibility_level",
    "strategy_source_hash", "strategy_params_hash", "feature_set_hash", "config_hash",
    "final_equity", "total_return", "max_drawdown", "n_trades"
  ) %in% names(runs)))
  testthat::expect_false(any(c("config_json", "dependency_versions_json", "strategy_params_json") %in% names(runs)))
  completion_fields <- c(
    "completion_evidence_available", "completion_status",
    "requested_start_utc", "requested_end_utc", "achieved_start_utc",
    "achieved_end_utc", "stop_reason", "last_fully_valued_ts_utc",
    "last_executed_ts_utc", "complete_performance", "affected_instrument_ids",
    "valuation_state", "frozen_instrument_sessions", "max_frozen_equity_weight",
    "frozen_at_end_value", "assumed_terminal_outcomes"
  )
  testthat::expect_identical(utils::tail(names(runs), 16L), completion_fields)
  testthat::expect_true(all(runs$valuation_state == "current"))
  testthat::expect_true(all(runs$completion_evidence_available))
  testthat::expect_s3_class(runs$requested_start_utc, "POSIXct")
  testthat::expect_s3_class(runs$achieved_end_utc, "POSIXct")
  testthat::expect_type(runs$complete_performance, "logical")
  testthat::expect_type(runs$affected_instrument_ids, "list")
  testthat::expect_true(all(vapply(
    runs$affected_instrument_ids,
    function(ids) identical(ids, character()),
    logical(1)
  )))

  before <- ledgr_run_info(snapshot, "archive-run")
  identity_cols <- c("run_id", "config_hash", "snapshot_id")

  archived_snapshot <- ledgr_run_archive(snapshot, "archive-run", reason = "bad parameter test")
  testthat::expect_s3_class(archived_snapshot, "ledgr_snapshot")
  archived <- ledgr_run_info(snapshot, "archive-run")
  testthat::expect_true(archived$archived)
  testthat::expect_identical(archived$archive_reason, "bad parameter test")
  testthat::expect_false(is.na(archived$archived_at_utc))
  testthat::expect_identical(archived[identity_cols], before[identity_cols])

  visible <- ledgr_run_list(snapshot)
  testthat::expect_false("archive-run" %in% visible$run_id)
  testthat::expect_true("kept-run" %in% visible$run_id)

  all_runs <- ledgr_run_list(snapshot, include_archived = TRUE)
  testthat::expect_true("archive-run" %in% all_runs$run_id)
  testthat::expect_true(all_runs$archived[all_runs$run_id == "archive-run"])

  reopened <- ledgr_run_open(snapshot, "archive-run")
  testthat::expect_s3_class(reopened, "ledgr_backtest")
  close(reopened)

  ledgr_run_archive(snapshot, "archive-run", reason = "second reason")
  archived_again <- ledgr_run_info(snapshot, "archive-run")
  testthat::expect_identical(archived_again$archived_at_utc, archived$archived_at_utc)
  testthat::expect_identical(archived_again$archive_reason, archived$archive_reason)

  testthat::expect_error(
    ledgr_run_archive(snapshot, "missing-run"),
    class = "ledgr_run_not_found"
  )
  testthat::expect_error(
    ledgr_run_archive(snapshot, "archive-run", reason = NA_character_),
    class = "ledgr_invalid_args"
  )
})

# A durable run reopened before and after its status changes; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("ledgr_run_open refuses a failed run and opens an archived completed run", {
  ledgr_test_claim("LCL-1521", block = "LTB-1521", rule = "contract-persistence-run-lifecycle", kind = "negative",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  bt <- ledgr_test_run(
    data = test_bars,
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "status-run",
    cost_model = ledgr_cost_zero()
  )
  close(bt)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)

  DBI::dbExecute(opened$con, "UPDATE runs SET archived = TRUE WHERE run_id = 'status-run'")
  archived <- ledgr_run_open(snapshot, "status-run")
  testthat::expect_s3_class(archived, "ledgr_backtest")
  close(archived)

  DBI::dbExecute(
    opened$con,
    "UPDATE runs SET status = 'FAILED', error_msg = 'bad params' WHERE run_id = 'status-run'"
  )
  testthat::expect_error(
    ledgr_run_open(snapshot, "status-run"),
    class = "ledgr_run_not_complete"
  )
  info <- ledgr_run_info(snapshot, "status-run")
  testthat::expect_identical(info$error_msg, "bad params")
})

# A durable run tagged and untagged through every reader; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("run tags are trimmed, deduplicated, character-typed metadata that leaves identity unchanged", {
  ledgr_test_claim("LCL-1522", block = "LTB-1522", rule = "contract-persistence-run-lifecycle", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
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
    strategy_params = list(qty = 1),
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "tagged-run",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)
  close(bt)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  # The tags column is character before any tag exists.
  testthat::expect_type(ledgr_run_list(snapshot)$tags, "character")
  testthat::expect_type(ledgr_run_info(snapshot, "tagged-run")$tags, "character")

  before <- ledgr_run_info(snapshot, "tagged-run")
  identity_cols <- c("config_hash", "snapshot_id", "strategy_source_hash", "strategy_params_hash")
  tagged <- ledgr_run_tag(snapshot, "tagged-run", c(" baseline ", "demo", "demo"))
  testthat::expect_s3_class(tagged, "ledgr_snapshot")
  tagged_info <- ledgr_run_info(snapshot, "tagged-run")
  testthat::expect_identical(tagged_info$tags, "baseline, demo")

  tags <- ledgr_run_tags(snapshot, "tagged-run")
  testthat::expect_s3_class(tags, "tbl_df")
  testthat::expect_identical(tags$tag, c("baseline", "demo"))
  testthat::expect_true(all(tags$run_id == "tagged-run"))

  all_tags <- ledgr_run_tags(snapshot)
  testthat::expect_identical(all_tags$tag, c("baseline", "demo"))

  runs <- ledgr_run_list(snapshot)
  testthat::expect_type(runs$tags, "character")
  testthat::expect_identical(runs$tags[runs$run_id == "tagged-run"], "baseline, demo")

  opened <- ledgr_test_open_duckdb(db_path)
  testthat::expect_identical(
    DBI::dbGetQuery(opened$con, "SELECT COUNT(*) AS n FROM run_tags WHERE run_id = 'tagged-run'")$n[[1]],
    2
  )
  ledgr_test_close_duckdb(opened$con, opened$drv)

  opened <- ledgr_test_open_duckdb(db_path)
  run_identity <- as.list(DBI::dbGetQuery(
    opened$con,
    "
    SELECT
      r.config_hash,
      r.snapshot_id
    FROM runs r
    WHERE r.run_id = 'tagged-run'
    "
  )[1, , drop = TRUE])
  provenance_identity <- as.list(DBI::dbGetQuery(
    opened$con,
    "
    SELECT
      p.strategy_source_hash,
      p.strategy_params_hash
    FROM runs r
    JOIN run_provenance p ON p.run_id = r.run_id
    WHERE r.run_id = 'tagged-run'
    "
  )[1, , drop = TRUE])
  ledgr_test_close_duckdb(opened$con, opened$drv)
  after_identity <- c(run_identity[c("config_hash", "snapshot_id")], provenance_identity)
  for (col in identity_cols) {
    testthat::expect_identical(after_identity[[col]], before[[col]])
  }

  ledgr_run_untag(snapshot, "tagged-run", "demo")
  untagged <- ledgr_run_info(snapshot, "tagged-run")
  testthat::expect_identical(untagged$tags, "baseline")
  testthat::expect_identical(ledgr_run_tags(snapshot, "tagged-run")$tag, "baseline")

  ledgr_run_untag(snapshot, "tagged-run")
  cleared <- ledgr_run_info(snapshot, "tagged-run")
  testthat::expect_true(is.na(cleared$tags))
  testthat::expect_identical(nrow(ledgr_run_tags(snapshot, "tagged-run")), 0L)
})

# A durable run to tag; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("run tag calls refuse empty or comma-bearing tags, an empty untag and a missing run", {
  ledgr_test_claim("LCL-1523", block = "LTB-1523", rule = "contract-persistence-run-lifecycle", kind = "negative",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  bt <- ledgr_test_run(
    data = test_bars,
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "tag-validation",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  testthat::expect_error(
    ledgr_run_tag(snapshot, "tag-validation", c("ok", "")),
    class = "ledgr_invalid_args"
  )
  testthat::expect_error(
    ledgr_run_tag(snapshot, "tag-validation", "bad,tag"),
    class = "ledgr_invalid_args"
  )
  testthat::expect_error(
    ledgr_run_tag(snapshot, "missing-run", "baseline"),
    class = "ledgr_run_not_found"
  )
  testthat::expect_error(
    ledgr_run_untag(snapshot, "missing-run", "baseline"),
    class = "ledgr_run_not_found"
  )
  testthat::expect_error(
    ledgr_run_tags(snapshot, "missing-run"),
    class = "ledgr_run_not_found"
  )
  testthat::expect_error(
    ledgr_run_untag(snapshot, "tag-validation", character(0)),
    class = "ledgr_invalid_args"
  )
})

testthat::test_that("experiment-store APIs refuse a db_path where a snapshot is required and name ledgr_snapshot_open", {
  ledgr_test_claim("LCL-1524", block = "LTB-1524", rule = "contract-persistence-snapshot-workflows", kind = "negative")
  db_path <- tempfile(fileext = ".duckdb")

  testthat::expect_error(
    ledgr_run_list(db_path),
    "ledgr_snapshot_open",
    class = "ledgr_snapshot_required"
  )
})

testthat::test_that("the run list and run info carry tags as character whether or not a run is tagged", {
  ledgr_test_claim("LCL-0134", block = "LTB-0134", rule = "contract-persistence-run-discovery", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- 1
    targets
  }
  bt <- ledgr_test_run(
    data = ledgr_test_compact_bars(),
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "tags-type",
    cost_model = ledgr_cost_zero()
  )
  close(bt)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  testthat::expect_type(ledgr_run_list(snapshot)$tags, "character")
  testthat::expect_type(ledgr_run_info(snapshot, "tags-type")$tags, "character")

  ledgr_run_tag(snapshot, "tags-type", "baseline")
  testthat::expect_type(ledgr_run_list(snapshot)$tags, "character")
  testthat::expect_identical(ledgr_run_list(snapshot)$tags, "baseline")
  testthat::expect_identical(ledgr_run_info(snapshot, "tags-type")$tags, "baseline")
})
