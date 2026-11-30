# Fold sweeps, promotion and walk-forward: sweep candidates publish compact
# rows, and the memory sink keeps only what its candidate row reads
# (contracts.md#contract-execution-event-staging); the spot_fifo selector's
# sweep equals the pin's compiled arm
# (contracts.md#contract-execution-compiled-accounting); promotion checks the
# candidate's seed-rule marker before any run and reproduces the candidate on
# the same calendar (contracts.md#contract-strategy-reproducibility); a
# walk-forward session carries its test windows as one chain
# (contracts.md#contract-execution-walk-forward-folds).
#
# Reference: the pin's recorded sweeps and session
# (fixtures/fold-sweeps-and-walk-forward/, PROVENANCE.md there) compared
# exactly, as canonical text.
# Invariant: the shared checkers on the promoted run and on the walk-forward
# session (the invariant checker on each test run, the lookahead checker on
# the replayed session). A sweep candidate publishes no fills, ledger or
# equity table, and a durable spot_fifo run is refused (test-fold-entry.R),
# so the candidates themselves are checked through the promoted run of
# candidate a.
# Negative: the pin's recorded refusals of an old or missing seed marker
# (fixtures/fold-sweeps-and-walk-forward/refusals.csv), and no run row.
#
# Not tested here: parallel workers and interruption (review profile,
# test-sweep-parallel.R), saved-sweep persistence and restoration
# (test-sweep-persistence-*.R), walk-forward identity, storage and candidate
# extraction (test-walk-forward-*.R), the fold-sharing structure of run,
# sweep and walk-forward and the one lot kernel behind spot_fifo
# (test-execution-spec.R, review profile), and promotion's provenance markers
# and refusal order (test-pulse-seed-v2.R, retained).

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
# trades retained, after the caller seeded its stream with 8 under the
# default kinds; the memory sink of each candidate observed at its handler,
# as the A0 harness did. Then, on the same snapshot: candidate a promoted with
# an old and with a missing seed marker (each condition and the run list
# after it), and promoted as extracted (its tables). Runs once per file; each
# part keeps its own outcome, the condition when it failed.
surface_sweep_execute <- function() {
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
    withr::local_seed(8L, .rng_kind = "Mersenne-Twister", .rng_normal_kind = "Inversion", .rng_sample_kind = "Rejection")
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
      promoted <- tryCatch(ledgr::ledgr_promote(experiment, changed, run_id = paste0("promoted-", marker)), error = identity)
      if (inherits(promoted, "ledgr_backtest")) close(promoted)
      list(condition = promoted, runs = nrow(ledgr::ledgr_run_list(snapshot)))
    })
  }, error = identity)
  out$promoted <- tryCatch({
    if (inherits(candidate, "error")) stop(candidate)
    promoted <- ledgr::ledgr_promote(experiment, candidate, run_id = "promoted-a")
    on.exit(close(promoted), add = TRUE)
    list(fills = as.data.frame(ledgr::ledgr_results(promoted, "fills")),
         ledger = as.data.frame(ledgr::ledgr_results(promoted, "ledger")),
         equity = as.data.frame(ledgr::ledgr_results(promoted, "equity")))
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

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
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

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("each candidate's memory sink holds the recorded typed events and keeps only the recorded diagnostic rows", {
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

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("promotion refuses a sweep candidate with an old or missing seed-rule marker, as recorded, before any run row", {
  ledgr_test_claim("LCL-0622", block = "LTB-0622", rule = "contract-strategy-reproducibility", kind = "negative")
  testthat::skip_if_not_installed("TTR")
  for (marker in c("old", "missing")) {
    refusal <- surface_sweep("refusals")[[marker]]
    # The promotion ran in the shared execution above; its condition is
    # signalled again here as it was caught.
    ledgr_test_expect_refusal("fold-sweeps-and-walk-forward", paste0("promote_marker_", marker),
                              if (inherits(refusal$condition, "condition")) stop(refusal$condition) else refusal$condition)
    testthat::expect_identical(refusal$runs, 0L, label = marker)
  }
})

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("promoting a candidate reruns it on the same calendar with the recorded candidate equity", {
  ledgr_test_claim("LCL-0623", block = "LTB-0623", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  frozen <- ledgr_test_frozen("fold-sweeps-and-walk-forward", "surface-sweep-returns.csv")
  frozen <- frozen[frozen$candidate_id == "a", c("ts_utc", "equity")]
  rownames(frozen) <- NULL
  testthat::expect_identical(canonical_rows(surface_sweep("promoted")$equity, frozen, "ts_utc"), frozen)
})

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("the promoted candidate's run conserves cash, reconciles its fees and keeps every position equal to its lots", {
  ledgr_test_claim("LCL-0631", block = "LTB-0631", rule = "contract-execution-accounting-events", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  testthat::expect_identical(ledgr_test_invariant_violations(surface_sweep("promoted"), 5000), character())
})

# The promoted run is a ledgr_run() of the surface witness with candidate a's
# recorded execution seed (its k = 1 is the strategy's default). Review: it
# runs again on unchanged and on halved bars.
# ledgr-test-profile: review
testthat::test_that("halving later bars changes nothing up to the cutoff in the promoted candidate's run", {
  ledgr_test_claim("LCL-0632", block = "LTB-0632", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  candidates <- ledgr_test_frozen("fold-sweeps-and-walk-forward", "surface-sweep-candidates.csv")
  promoted <- utils::modifyList(ledgr_test_references$surface_seeded,
    list(run_id = "promoted-a", seed = as.integer(candidates$execution_seed[candidates$candidate_id == "a"])))
  testthat::expect_identical(ledgr_test_lookahead_violations("promoted_a", as.POSIXct("2021-01-10", tz = "UTC"), def = promoted),
                             character())
})

testthat::test_that("a spot_fifo sweep accounts multi-lot partial closes as the pin's compiled arm recorded them", {
  ledgr_test_claim("LCL-0624", block = "LTB-0624", rule = "contract-execution-compiled-accounting", kind = "reference")
  # The pin's s5_compiled_lots: the slice-4 bars (A, B, C on ten daily 16:00
  # UTC bars from 2020-01-01), 10,000 cash and a ten-day plan. A sweep
  # publishes no run tables and a durable spot_fifo run is refused, so the
  # shared checkers have no run to read here.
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

# The pin's witness_walk_forward, a scenario on witness_daily whose execution
# is a whole session, not one ledgr_run(): qty 2 or 4 of A, two explicit
# folds, the second test window carrying the first's end state, seed 24. It
# returns the session's folds and scores, each test run's tables (with its
# configured opening cash), read before the handles close, and, for the
# lookahead checker, the two test runs' tables bound in window order with
# their fold sequence (the windows do not overlap).
walk_forward_def <- list(fixture = "witness_daily", run_id = "lw-walk-forward", seed = 24L,
  execute = function(path, snapshot_id) {
    snapshot <- ledgr::ledgr_snapshot_open(path, snapshot_id)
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
    wf <- ledgr::ledgr_walk_forward(experiment,
      grid = ledgr::ledgr_grid_named(small = list(strategy = list(qty = 2)), large = list(strategy = list(qty = 4))),
      folds = folds, selection_rule = ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 24L)
    on.exit(lapply(wf$test_runs, close), add = TRUE, after = FALSE)
    test_runs <- lapply(wf$test_runs, function(bt) list(
      fills = as.data.frame(ledgr::ledgr_results(bt, "fills")), ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
      equity = as.data.frame(ledgr::ledgr_results(bt, "equity")),
      diagnostics = as.data.frame(ledgr::ledgr_results(bt, "diagnostics")), opening_cash = bt$config$opening$cash))
    # A test run's run and event IDs carry its session's ID, which is not the
    # same for the unchanged and the halved session (observed: wf_<12 hex>
    # prefixes differ, the fold suffixes agree); they identify, they decide
    # nothing, so the bound tables carry the fold sequence instead.
    bound <- function(what) do.call(rbind, lapply(seq_along(test_runs), function(k) {
      rows <- test_runs[[k]][[what]]
      rows <- rows[setdiff(names(rows), c("run_id", "event_id"))]
      if (NROW(rows) == 0L) NULL else cbind(fold_seq = k, rows)
    }))
    list(fills = bound("fills"), ledger = bound("ledger"), equity = bound("equity"), diagnostics = bound("diagnostics"),
         folds = as.data.frame(wf$folds), scores = as.data.frame(wf$scores), test_runs = test_runs)
  })

# The session once per file.
walk_forward <- local({
  done <- NULL
  function() {
    if (is.null(done)) done <<- tryCatch(ledgr_test_scenario_run(walk_forward_def), error = identity)
    completed(done, "the walk-forward session")
  }
})

# Review profile: a walk-forward session runs a training sweep per fold and
# a durable test run per fold.
# ledgr-test-profile: review
testthat::test_that("a carried walk-forward session selects, scores and runs its test windows as the pin recorded", {
  ledgr_test_claim("LCL-0625", block = "LTB-0625", rule = "contract-execution-walk-forward-folds", kind = "reference")
  wf <- walk_forward()
  per_fold <- function(what) do.call(rbind, lapply(seq_along(wf$test_runs), function(k) {
    cbind(fold_seq = k, wf$test_runs[[k]][[what]])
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

# Review profile: reads the walk-forward session above.
# ledgr-test-profile: review
testthat::test_that("each carried walk-forward test run conserves cash, reconciles its fees and keeps positions equal to its lots", {
  ledgr_test_claim("LCL-0633", block = "LTB-0633", rule = "contract-execution-accounting-events", kind = "invariant")
  wf <- walk_forward()
  for (k in seq_along(wf$test_runs)) {
    testthat::expect_identical(ledgr_test_invariant_violations(wf$test_runs[[k]], wf$test_runs[[k]]$opening_cash), character(),
                               label = paste("fold", k))
  }
})

# Review profile: the whole session runs again on the unchanged and on the
# halved snapshot. The cutoff, 2021-01-14, lies inside the carried second test
# window: everything before it (both training windows, so both selections,
# the whole first test run and the carried opening of the second) is
# compared, and the carried run's rows up to the cutoff must not change.
# ledgr-test-profile: review
testthat::test_that("halving later bars changes nothing up to the cutoff in a carried walk-forward session's test runs", {
  ledgr_test_claim("LCL-0634", block = "LTB-0634", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("lw_walk_forward", as.POSIXct("2021-01-14", tz = "UTC"),
                                                             def = walk_forward_def), character())
})
