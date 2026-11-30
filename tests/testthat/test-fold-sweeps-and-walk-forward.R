# Fold sweeps, promotion and walk-forward: sweep candidates run the one fold
# on a memory sink and return compact rows, the memory sink keeps only what
# its candidate row reads (contracts.md#contract-execution-event-staging);
# the spot_fifo selector accounts with the one R lot kernel
# (contracts.md#contract-execution-compiled-accounting); promotion checks the
# candidate's seed-rule marker before any run and reproduces the candidate on
# the same calendar (contracts.md#contract-strategy-reproducibility); a
# walk-forward session carries its test windows as one chain
# (contracts.md#contract-execution-walk-forward-folds).
#
# Reference: the pin's recorded sweeps and session
# (fixtures/fold-sweeps-and-walk-forward/, PROVENANCE.md there) compared
# exactly, as canonical text.
# Invariant: none beyond the reference runs of the other fold topics; a sweep
# publishes no ledger table for the shared checker.
# Negative: the contracted refusal classes of an old or missing seed marker,
# and no run row written.
#
# Not tested here: parallel workers and interruption (review profile,
# test-sweep-parallel.R), saved-sweep persistence and restoration
# (test-sweep-persistence-*.R), walk-forward identity, storage and candidate
# extraction (test-walk-forward-*.R), and the fold-sharing structure of run,
# sweep and walk-forward (test-execution-spec.R, review profile).

canonical_rows <- function(df, frozen, order_by) {
  df <- as.data.frame(df)
  df <- df[do.call(order, c(unname(as.list(df[order_by])), list(method = "radix"))), , drop = FALSE]
  ledgr_test_canonical(df, names(frozen))
}

# A result, or the failure of an expectation when its call did not complete
# as the pin recorded it (the block then stops).
completed <- function(result, what) {
  if (inherits(result, "error")) {
    testthat::fail(sprintf("%s did not complete as recorded: %s", what, conditionMessage(result)))
    testthat::skip("the call did not complete")
  }
  result
}

# The pin's witness_sweep: the surface witness (helper-shared-fixtures.R) as a
# sweep over k = 1 and k = 2 with master seed 17, completed returns and closed
# trades retained, after the caller seeded its stream with 8; the memory
# sink of each candidate observed at its handler, as the A0 harness did.
# Then, on the same snapshot: candidate a promoted with an old and with a
# missing seed marker (each refusal and the run list after it), and promoted
# as extracted (its equity curve). Runs once per file; each part keeps its
# own outcome, the condition when it failed.
surface_sweep_execute <- function() {
  withr::local_preserve_seed()
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_test_references$surface_seeded$experiment(snapshot)
  handlers <- new.env(parent = emptyenv())
  make_handler <- ledgr_output_handler
  out <- list()
  out$sweep <- tryCatch({
    testthat::local_mocked_bindings(ledgr_output_handler = function(sink, ...) {
      handler <- make_handler(sink, ...)
      if (inherits(sink, "ledgr_output_sink_memory")) handlers[[sink$run_id]] <- handler
      handler
    }, .package = "ledgr")
    set.seed(8L)
    sweep <- ledgr::ledgr_sweep(experiment, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1)), b = list(strategy = list(k = 2))),
      seed = 17L, retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
    list(candidates = sweep, returns = ledgr::ledgr_sweep_returns(sweep), trades = ledgr::ledgr_sweep_trades(sweep))
  }, error = identity)
  out$memory <- tryCatch(lapply(c(a = "a", b = "b"), function(id) list(events = as.data.frame(handlers[[id]]$events()),
    diagnostics = as.data.frame(handlers[[id]]$diagnostics()))), error = identity)
  candidate <- tryCatch(ledgr::ledgr_candidate(out$sweep$candidates, "a"), error = identity)
  out$refusals <- tryCatch({
    if (inherits(candidate, "error")) stop(candidate)
    lapply(c(old = "old", missing = "missing"), function(marker) {
      changed <- candidate
      changed$provenance["seed_contract"] <- list(if (marker == "old") "ledgr_seed_v1" else NULL)
      list(condition = tryCatch(ledgr::ledgr_promote(experiment, changed, run_id = paste0("promoted-", marker)), error = identity),
           runs = nrow(ledgr::ledgr_run_list(snapshot)))
    })
  }, error = identity)
  out$promoted_equity <- tryCatch({
    if (inherits(candidate, "error")) stop(candidate)
    promoted <- ledgr::ledgr_promote(experiment, candidate, run_id = "promoted-a")
    on.exit(close(promoted), add = TRUE)
    as.data.frame(ledgr::ledgr_results(promoted, "equity"))
  }, error = identity)
  out
}

# One part of the sweep's outcome, or the failure of an expectation when that
# part did not complete as the pin recorded it (the block then stops).
surface_sweep <- local({
  done <- NULL
  function(part) {
    if (is.null(done)) done <<- surface_sweep_execute()
    if (inherits(done[[part]], "error")) {
      testthat::fail(sprintf("the surface sweep's %s did not complete as recorded: %s", part, conditionMessage(done[[part]])))
      testthat::skip("the sweep did not complete")
    }
    done[[part]]
  }
})

testthat::test_that("a sweep's candidates publish the recorded rows, returns and closed trades", {
  ledgr_test_claim("LCL-0620", block = "LTB-0620", rule = "contract-execution-event-staging", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  out <- surface_sweep("sweep")
  tables <- list(
    list(out$candidates, "surface-sweep-candidates.csv", "candidate_id"),
    list(out$returns, "surface-sweep-returns.csv", c("candidate_id", "ts_utc")),
    list(out$trades, "surface-sweep-trades.csv", c("candidate_id", "trade_seq")))
  for (t in tables) {
    frozen <- ledgr_test_frozen("fold-sweeps-and-walk-forward", t[[2L]])
    testthat::expect_identical(canonical_rows(t[[1L]], frozen, t[[3L]]), frozen, label = t[[2L]])
  }
})

testthat::test_that("each candidate's memory sink holds the recorded typed events and keeps only the diagnostic rows its row reads", {
  ledgr_test_claim("LCL-0621", block = "LTB-0621", rule = "contract-execution-event-staging", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  memory <- surface_sweep("memory")
  bind <- function(part) do.call(rbind, lapply(names(memory), function(id) {
    rows <- memory[[id]][[part]]
    if (NROW(rows) == 0L) NULL else cbind(run_id = id, rows)
  }))
  for (t in list(list("events", "surface-sweep-memory-events.csv", c("run_id", "event_seq")),
                 list("diagnostics", "surface-sweep-memory-diagnostics.csv", c("run_id", "diagnostic_seq")))) {
    frozen <- ledgr_test_frozen("fold-sweeps-and-walk-forward", t[[2L]])
    testthat::expect_identical(canonical_rows(bind(t[[1L]]), frozen, t[[3L]]), frozen, label = t[[1L]])
  }
})

testthat::test_that("promotion refuses a sweep candidate with an old or missing seed-rule marker before any run row", {
  ledgr_test_claim("LCL-0622", block = "LTB-0622", rule = "contract-strategy-reproducibility", kind = "negative")
  testthat::skip_if_not_installed("TTR")
  for (marker in c("old", "missing")) {
    refusal <- surface_sweep("refusals")[[marker]]
    testthat::expect_s3_class(refusal$condition, "ledgr_seed_rule_mismatch")
    testthat::expect_s3_class(refusal$condition, "ledgr_invalid_args")
    testthat::expect_identical(refusal$runs, 0L, label = marker)
  }
})

testthat::test_that("promoting a candidate reruns it on the same calendar with the recorded candidate equity", {
  ledgr_test_claim("LCL-0623", block = "LTB-0623", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  frozen <- ledgr_test_frozen("fold-sweeps-and-walk-forward", "surface-sweep-returns.csv")
  frozen <- frozen[frozen$candidate_id == "a", c("ts_utc", "equity")]
  rownames(frozen) <- NULL
  testthat::expect_identical(canonical_rows(surface_sweep("promoted_equity"), frozen, "ts_utc"), frozen)
})

testthat::test_that("a spot_fifo sweep accounts multi-lot partial closes as the pin's compiled arm recorded them", {
  ledgr_test_claim("LCL-0624", block = "LTB-0624", rule = "contract-execution-compiled-accounting", kind = "reference")
  # The pin's s5_compiled_lots: the slice-4 bars (A, B, C on ten daily 16:00
  # UTC bars from 2020-01-01), 10,000 cash and a ten-day plan.
  at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
  closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
  bars <- do.call(rbind, lapply(names(closes), function(id) data.frame(ts_utc = at, instrument_id = id,
    open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
    stringsAsFactors = FALSE)))
  path <- ledgr_test_fresh_path("s5_compiled_lots")
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)),
    price_basis = "split_adjusted", db_path = path, snapshot_id = "s5_compiled_lots"))
  snapshot <- ledgr::ledgr_snapshot_open(path, "s5_compiled_lots")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  days <- format(at, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    day <- match(ctx$ts_utc, days)
    plan <- list(c(A = 4, B = 3), c(A = 9, C = 2), c(A = 6, B = 7), c(A = 12, C = 5), c(A = 3, B = 2),
                 c(A = 8, C = 1), c(A = 2, B = 6), c(A = 10, C = 4), c(A = 5, B = 1), c(A = 0, C = 0))
    if (!is.na(day)) for (id in names(plan[[day]])) target[[id]] <- plan[[day]][[id]]
    target
  }
  experiment <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e4),
                                        cost_model = ledgr::ledgr_cost_zero())
  sweep <- completed(tryCatch(ledgr::ledgr_sweep(experiment, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L))),
    seed = 5L, retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"),
    compiled_accounting_model = "spot_fifo", stop_on_error = TRUE), error = identity), "the spot_fifo sweep")
  tables <- list(
    list(sweep, "spot-fifo-candidates.csv", "candidate_id"),
    list(ledgr::ledgr_sweep_returns(sweep), "spot-fifo-returns.csv", c("candidate_id", "ts_utc")),
    list(ledgr::ledgr_sweep_trades(sweep), "spot-fifo-trades.csv", c("candidate_id", "trade_seq")))
  for (t in tables) {
    frozen <- ledgr_test_frozen("fold-sweeps-and-walk-forward", t[[2L]])
    testthat::expect_identical(canonical_rows(t[[1L]], frozen, t[[3L]]), frozen, label = t[[2L]])
  }
})

# ledgr-test-profile: review
testthat::test_that("a carried walk-forward session selects, scores and runs its test windows as the pin recorded", {
  ledgr_test_claim("LCL-0625", block = "LTB-0625", rule = "contract-execution-walk-forward-folds", kind = "reference")
  # Review profile: a walk-forward session runs a training sweep per fold and
  # a durable test run per fold. The pin's witness_walk_forward.
  snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    targets[["A"]] <- params$qty
    targets
  }
  experiment <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 5000),
                                        cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr_fold_list(list(
    ledgr::ledgr_fold("2021-01-04T00:00:00Z", "2021-01-07T00:00:00Z", "2021-01-08T00:00:00Z", "2021-01-11T00:00:00Z", fold_seq = 1L),
    ledgr::ledgr_fold("2021-01-08T00:00:00Z", "2021-01-11T00:00:00Z", "2021-01-12T00:00:00Z", "2021-01-17T00:00:00Z", fold_seq = 2L)
  ), constructor = list(type_id = "explicit"))
  wf <- completed(tryCatch(ledgr::ledgr_walk_forward(experiment,
    grid = ledgr::ledgr_grid_named(small = list(strategy = list(qty = 2)), large = list(strategy = list(qty = 4))),
    folds = folds, selection_rule = ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 24L), error = identity),
    "the walk-forward session")
  on.exit(lapply(wf$test_runs, close), add = TRUE, after = FALSE)
  per_fold <- function(what) do.call(rbind, lapply(seq_along(wf$test_runs), function(k) {
    cbind(fold_seq = k, as.data.frame(ledgr::ledgr_results(wf$test_runs[[k]], what)))
  }))
  tables <- list(
    list(wf$folds, "walk-forward-folds.csv", "fold_seq"),
    list(wf$scores, "walk-forward-scores.csv", c("fold_seq", "window", "candidate_key", "metric_name")),
    list(per_fold("ledger"), "walk-forward-ledger-events.csv", c("fold_seq", "event_seq")),
    list(per_fold("equity"), "walk-forward-equity-curve.csv", c("fold_seq", "ts_utc")))
  for (t in tables) {
    frozen <- ledgr_test_frozen("fold-sweeps-and-walk-forward", t[[2L]])
    testthat::expect_identical(canonical_rows(t[[1L]], frozen, t[[3L]]), frozen, label = t[[2L]])
  }
})
