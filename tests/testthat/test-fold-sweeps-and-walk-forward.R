# Fold sweeps, promotion and walk-forward: sweep candidates publish compact
# rows, the memory sink stores typed events and keeps only what its candidate
# row reads, and two workers give the sequential rows
# (contracts.md#contract-execution-event-staging); the spot_fifo selector's
# sweep equals the pin's compiled arm and is recorded only as an argument
# (contracts.md#contract-execution-compiled-accounting); promotion checks the
# candidate's seed-rule marker before any run and reproduces the candidate on
# the same calendar (contracts.md#contract-strategy-reproducibility),
# replays its risk plan and records its lineage
# (contracts.md#contract-promotion-commit), and a walk-forward candidate's
# locator carries its cost and risk
# (contracts.md#contract-promotion-candidate-evidence); a walk-forward session
# carries its test windows as one chain
# (contracts.md#contract-execution-walk-forward-folds); the inline summary and
# the fills reader agree with the events
# (contracts.md#contract-result-fills-and-sweep-restoration); results planes
# equal the replayed ledger (contracts.md#contract-result-reconstruction); a
# fixed execution payload keeps its hash
# (contracts.md#contract-execution-identity).
#
# Reference: the pin's recorded sweeps and session
# (fixtures/fold-sweeps-and-walk-forward/, PROVENANCE.md there) compared
# exactly, as canonical text; below them, literal values, the durable event
# builder's rows and promotion records.
# Invariant: the shared checkers on the promoted run and on the walk-forward
# session (the invariant checker on each test run, the lookahead checker on
# the replayed session). A sweep candidate publishes no fills, ledger or
# equity table, and a durable spot_fifo run is refused (test-fold-entry.R),
# so the candidates themselves are checked through the promoted run of
# candidate a. Below them: inline summaries against rebuilt ones, results
# planes against a per-time ledger replay, workers against sequential rows.
# Negative: the pin's recorded refusals of an old or missing seed marker
# (fixtures/fold-sweeps-and-walk-forward/refusals.csv), and no run row; the
# walk-forward locator's refusals by class.
#
# Not tested here: interruption and worker failure (test-execution-event-staging.R),
# saved-sweep persistence and restoration (test-result-fills-and-sweep-restoration.R),
# walk-forward identity and storage (test-execution-walk-forward-folds.R), the fold-sharing
# structure of run, sweep and walk-forward and the one lot kernel behind
# spot_fifo (test-fold-entry.R), and promotion's provenance markers and
# refusal order (test-fold-pulse-seeds.R).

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
  out$memory <- tryCatch(lapply(c(a = "a", b = "b"), function(id) {
    list(events = as.data.frame(handlers[[id]]$events()),
    diagnostics = as.data.frame(handlers[[id]]$diagnostics()))
  }), error = identity)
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

# Review profile: compares the surface sweep and its promotions.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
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

# Review profile: reads the surface sweep's memory sinks.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("each candidate's memory sink holds the recorded typed events and keeps only the recorded diagnostic rows", {
  ledgr_test_claim("LCL-0621", block = "LTB-0621", rule = "contract-execution-event-staging", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  memory <- surface_sweep("memory")
  bind <- function(part) {
    do.call(rbind, lapply(names(memory), function(id) {
    rows <- memory[[id]][[part]]
    if (NROW(rows) == 0L) NULL else cbind(run_id = id, rows)
  }))
  }
  for (t in list(list("events", "surface-sweep-memory-events.csv", c("run_id", "event_seq")),
                 list("diagnostics", "surface-sweep-memory-diagnostics.csv", c("run_id", "diagnostic_seq")))) {
    frozen <- ledgr_test_frozen("fold-sweeps-and-walk-forward", t[[2L]])
    testthat::expect_identical(canonical_rows(bind(t[[1L]]), frozen, t[[3L]]), frozen, label = t[[1L]])
  }
})

# Review profile: reads the surface sweep's promotion refusals.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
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

# Review profile: compares the surface sweep's promoted run.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("promoting a candidate reruns it on the same calendar with the recorded candidate equity", {
  ledgr_test_claim("LCL-0623", block = "LTB-0623", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  frozen <- ledgr_test_frozen("fold-sweeps-and-walk-forward", "surface-sweep-returns.csv")
  frozen <- frozen[frozen$candidate_id == "a", c("ts_utc", "equity")]
  rownames(frozen) <- NULL
  testthat::expect_identical(canonical_rows(surface_sweep("promoted")$equity, frozen, "ts_utc"), frozen)
})

# Review profile: checks the surface sweep's promoted run.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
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
  bars <- do.call(rbind, lapply(names(closes), function(id) {
    data.frame(ts_utc = at, instrument_id = id,
    open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
    stringsAsFactors = FALSE)
  }))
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
    test_runs <- lapply(wf$test_runs, function(bt) {
      list(
      fills = as.data.frame(ledgr::ledgr_results(bt, "fills")), ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
      equity = as.data.frame(ledgr::ledgr_results(bt, "equity")),
      diagnostics = as.data.frame(ledgr::ledgr_results(bt, "diagnostics")), opening_cash = bt$config$opening$cash)
    })
    # A test run's run and event IDs carry its session's ID, which is not the
    # same for the unchanged and the halved session (observed: wf_<12 hex>
    # prefixes differ, the fold suffixes agree); they identify, they decide
    # nothing, so the bound tables carry the fold sequence instead.
    bound <- function(what) {
      do.call(rbind, lapply(seq_along(test_runs), function(k) {
      rows <- test_runs[[k]][[what]]
      rows <- rows[setdiff(names(rows), c("run_id", "event_id"))]
      if (NROW(rows) == 0L) NULL else cbind(fold_seq = k, rows)
    }))
    }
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
  per_fold <- function(what) {
    do.call(rbind, lapply(seq_along(wf$test_runs), function(k) {
    cbind(fold_seq = k, wf$test_runs[[k]][[what]])
  }))
  }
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

# Blocks below keep an independent oracle where the pin has no record: the
# expected values are literals, hand arithmetic or a comparison stated in the
# block, on the smallest input that carries the rule.

# AAA on `n` daily bars from 2020-01-01: open 100 + day index, high one above,
# low one below, close equal to open unless given.
aaa_bars <- function(n, close = 100 + seq_len(n) - 1) {
  open <- 100 + seq_len(n) - 1
  data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (seq_len(n) - 1), instrument_id = "AAA",
             open = open, high = open + 1, low = open - 1, close = close, volume = 1000, stringsAsFactors = FALSE)
}
# Holds params$qty of AAA on every pulse.
qty_strategy <- function(ctx, params) {
  targets <- ctx$flat()
  targets["AAA"] <- params$qty
  targets
}
# Asks for 1,000 AAA on the first pulse, then holds: a weight cap binds.
capped_strategy <- function(ctx, params) {
  if (!identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) return(ctx$hold())
  targets <- ctx$flat()
  targets["AAA"] <- 1000
  targets
}

testthat::test_that("a memory sink stores typed events equal to the durable rows, before and after a flush and across buffer growth", {
  ledgr_test_claim("LCL-0983", block = "LTB-0983", rule = "contract-execution-event-staging", kind = "reference",
                   faults = "cost_columns_short")
  # An opening row, then one fill of 1 AAA sold at 12 with a 0.25 fee; the
  # expected row is the durable builder's one-row block.
  handler <- ledgr_output_handler(ledgr_output_sink_memory("typed-memory"))
  opening <- ledgr_opening_position_event_rows(run_id = "typed-memory", ts_utc = as.POSIXct("2020-01-01", tz = "UTC"),
                                               positions = c(AAA = 2), cost_basis = c(AAA = 10), event_seq_start = 1L)
  handler$append_event_rows(opening)
  handler$init_buffers(1L)
  fill <- ledgr_test_next_open_fill(desired_qty_delta = -1, commission_fixed = 0.25,
                                    next_bar = list(instrument_id = "AAA", ts_utc = "2020-01-02T00:00:00Z", open = 12))
  block <- ledgr_fill_event_payload("typed-memory", fill$fill, fill$i, fill$instrument_id, 2L)
  block$ts_utc <- .POSIXct(block$ts_utc, tz = "UTC")
  handler$write_fill_events(fill$fill, fill$i, fill$instrument_id, 2L)
  testthat::expect_identical(nrow(handler$events()), 1L, info = "the opening row is visible before the flush, the fill not yet")
  handler$flush_pulse_events()
  events <- handler$events()
  typed <- handler$typed_events()
  testthat::expect_s3_class(events, "tbl_df")
  testthat::expect_equal(as.data.frame(events), as.data.frame(tibble::as_tibble(rbind(opening, ledgr_event_row_df(block)))),
                         ignore_attr = TRUE)
  testthat::expect_identical(events$event_seq, c(1L, 2L))
  testthat::expect_identical(events$event_type, c("CASHFLOW", "FILL"))
  testthat::expect_s3_class(typed, "ledgr_memory_events")
  testthat::expect_false("meta_json" %in% names(typed))
  testthat::expect_identical(typed$source, c("opening_position", NA_character_))
  pulses <- as.POSIXct(c("2020-01-01", "2020-01-02"), tz = "UTC")
  testthat::expect_equal(ledgr_fills_from_events(typed, pulses), ledgr_fills_from_events(events, pulses))

  # 1,025 one-fill pulses, each event distinct in instrument, time, quantity,
  # price and fee: every column survives growth past the first capacity.
  growth <- ledgr_output_handler(ledgr_output_sink_memory("typed-memory-growth"))
  growth$init_buffers(1025L)
  expected <- vector("list", 1025L)
  for (i in seq_len(1025L)) {
    fill <- ledgr_test_next_open_fill(desired_qty_delta = i, spread_bps = 0, commission_fixed = i / 100,
      next_bar = list(instrument_id = sprintf("inst-%04d", i), ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + i, open = 100 + i))
    block <- ledgr_fill_event_payload("typed-memory-growth", fill$fill, fill$i, fill$instrument_id, i)
    block$ts_utc <- .POSIXct(block$ts_utc, tz = "UTC")
    block$mark_source_ts_utc <- .POSIXct(block$mark_source_ts_utc, tz = "UTC")
    expected[[i]] <- block[ledgr_output_event_columns]
    growth$write_fill_events(fill$fill, fill$i, fill$instrument_id, i)
    growth$flush_pulse_events()
  }
  events <- growth$events()
  expected <- do.call(rbind.data.frame, c(expected, list(stringsAsFactors = FALSE)))
  testthat::expect_equal(as.POSIXct(events$ts_utc, tz = "UTC"), as.POSIXct(expected$ts_utc, tz = "UTC"))
  testthat::expect_identical(as.integer(events$event_seq), expected$event_seq)
  for (name in c("qty", "price", "fee")) testthat::expect_equal(events[[name]], expected[[name]], info = name)
  for (name in setdiff(ledgr_accounting_event_columns(), c("ts_utc", "qty", "price", "fee", "event_seq", "mark_source_ts_utc"))) {
    testthat::expect_identical(events[[name]], expected[[name]], info = name)
  }
  testthat::expect_identical(as.numeric(events$mark_source_ts_utc), as.numeric(expected$mark_source_ts_utc))
})

testthat::test_that("a memory sweep keeps only the diagnostic rows its candidate row reads and numbers them as if all were kept", {
  ledgr_test_claim("LCL-0211", block = "LTB-0211", rule = "contract-execution-event-staging", kind = "invariant")
  # Eight rows in two writes and one exception row: the kept rows are the
  # stale and frozen marks, the disposition and the stop.
  handler <- ledgr_output_handler(ledgr_output_sink_memory("scale"))
  rows <- data.frame(
    run_id = "scale", diagnostic_seq = 1:8, ts_utc = as.POSIXct("2021-01-04 21:00", tz = "UTC") + 86400 * 0:7,
    instrument_id = c("A", "B", "A", "C", "B", "A", "D", "E"),
    stage = c("decision", "decision", "decision", "valuation", "decision", "execution", "valuation", "decision"),
    outcome = c("recorded", "recorded", "recorded", "disposed", "recorded", "filled", "stopped", "recorded"),
    reason_code = c("decision_recorded", "decision_recorded", "decision_recorded", "terminal_disposition",
                    "decision_recorded", "", "valuation_horizon_exhausted", "decision_recorded"),
    quantity = c(10, 0, 5, 3, 7, 2, 4, NA), price = 1,
    mark_source = c("stale_close", "stale_close", "current_close", "", "frozen_close", "", "", "frozen_close"),
    mark_age = c(2L, 3L, 0L, NA, 9L, NA, NA, 4L), stringsAsFactors = FALSE)
  handler$write_run_diagnostics(rows[1:5, ])
  handler$write_run_diagnostics(rows[6:8, ])
  exception <- rows[7, ]
  exception$diagnostic_seq <- 9L
  handler$write_exception_diagnostic(exception)
  kept <- handler$diagnostics()
  testthat::expect_identical(kept$diagnostic_seq, c(1L, 4L, 5L, 7L, 9L))
  full <- rbind(rows, rows[7, ])
  full$diagnostic_seq <- seq_len(nrow(full))
  testthat::expect_identical(ledgr_valuation_inputs_from_diagnostics(kept), ledgr_valuation_inputs_from_diagnostics(full))
  testthat::expect_identical(ledgr_stopped_instrument_ids(kept), ledgr_stopped_instrument_ids(full))
  testthat::expect_null(ledgr_output_handler(ledgr_output_sink_memory("empty"))$diagnostics())
})

testthat::test_that("the inline sweep summary of an opening and a reversing fill equals the summary rebuilt from its events", {
  ledgr_test_claim("LCL-0984", block = "LTB-0984", rule = "contract-result-fills-and-sweep-restoration", kind = "invariant",
                   faults = c("cost_columns_short", "simple_admits_over"))
  # 2 AAA opened at 10, then 3 sold at 12 with a 0.25 fee: the fill closes 2
  # and opens 1 short.
  run_id <- "inline-accounting-summary"
  handler <- ledgr_output_handler(ledgr_output_sink_memory(run_id))
  pulses <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:1
  handler$append_event_rows(ledgr_opening_position_event_rows(run_id = run_id, ts_utc = pulses[[1L]], positions = c(AAA = 2),
                                                              cost_basis = c(AAA = 10), event_seq_start = 1L))
  handler$init_buffers(1L)
  book <- ledgr_lot_book_from_opening(instrument_ids = "AAA", positions = c(AAA = 2), cost_basis = c(AAA = 10))
  realized_1 <- book$realized_pnl
  basis_1 <- book$total_cost_basis
  fill <- ledgr_test_next_open_fill(desired_qty_delta = -3, commission_fixed = 0.25,
                                    next_bar = list(instrument_id = "AAA", ts_utc = "2020-01-02T00:00:00Z", open = 12))
  lot <- ledgr_lot_fill(book, pos = 1L, side = fill$fill$side, qty = fill$fill$qty, price = fill$fill$price, fee = fill$fill$fee)
  written <- handler$write_fill_events(fill$fill, fill$i, fill$instrument_id, 2L)
  handler$record_accounting_fact(written, lot$applied)
  handler$flush_pulse_events()
  equity <- ledgr_carrier_new(list(ts = as.numeric(pulses), cash = c(1000, 1000 + written$cash_delta),
    positions_value = c(20, -12), realized_pnl = c(realized_1, lot$book$realized_pnl),
    cost_basis = c(basis_1, lot$book$total_cost_basis), n = 2L), "equity", NA_integer_)
  events <- handler$typed_events()
  kernel <- ledgr_metric_kernel(context = ledgr_metric_context(), pulses = pulses)
  rebuilt <- ledgr_sweep_summary_from_ordered_events(events = events, pulses_posix = pulses,
    close_mat = matrix(c(10, 12), nrow = 1L, dimnames = list("AAA", NULL)), initial_cash = 1000, instrument_ids = "AAA",
    run_id = run_id, metric_kernel = kernel)
  inline <- handler$inline_summary(run_id, kernel, equity)
  for (part in c("equity", "fills", "metrics", "final_equity")) testthat::expect_equal(inline[[part]], rebuilt[[part]], info = part)
  testthat::expect_null(attr(events, "ledgr_event_realized"))
  testthat::expect_null(attr(events, "ledgr_event_cost_basis"))
  testthat::expect_equal(inline$fills$action, c("CLOSE", "OPEN"))
  testthat::expect_equal(inline$fills$qty, c(2, 1))
})

testthat::test_that("the fills reader returns the same fills under hostile collapse settings", {
  ledgr_test_claim("LCL-0986", block = "LTB-0986", rule = "contract-result-fills-and-sweep-restoration", kind = "invariant")
  events <- ledgr_accounting_rows(event_id = sprintf("event_%02d", 1:4), run_id = "hostile-collapse-fills",
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3, event_type = "FILL", instrument_id = "AAA",
    side = c("BUY", "SELL", "SELL", "BUY"), qty = c(2, 1, 3, 1), price = c(10, 12, 11, 9), fee = c(0, 0.1, 0.2, 0),
    event_seq = 1:4, cash_delta = c(-20, 11.9, 32.8, -9), position_delta = c(2, -1, -3, 1))
  pulses <- as.POSIXct(events$ts_utc, tz = "UTC")
  expected <- ledgr_fills_from_events(events, pulses)
  old <- collapse::set_collapse()
  on.exit(do.call(collapse::set_collapse, old), add = TRUE)
  collapse::set_collapse(nthreads = 2L, na.rm = TRUE, sort = FALSE, stable.algo = FALSE)
  testthat::expect_equal(ledgr_fills_from_events(events, pulses), expected)
})

testthat::test_that("the configuration hash of a fixed scalar execution payload stays the recorded literal", {
  ledgr_test_claim("LCL-0981", block = "LTB-0981", rule = "contract-execution-identity", kind = "reference")
  cost <- ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1.25))
  cfg <- list(db_path = "db.duckdb", engine = list(seed = 1L, tz = "UTC"), universe = list(instrument_ids = "A"),
    backtest = list(start_ts_utc = "2020-01-01T00:00:00Z", end_ts_utc = "2020-01-02T00:00:00Z", pulse = "EOD", initial_cash = 1000),
    timing_model = ledgr_timing_next_open(),
    cost_model = list(cost_model_hash = ledgr_cost_model_hash(cost), cost_plan_json = ledgr_cost_plan_json(cost)),
    risk_chain = ledgr_config_risk_identity(),
    corporate_actions = ledgr_corporate_action_policy_identity(ledgr_corporate_actions_research()),
    data = list(source = "snapshot", snapshot_hash = "test-hash"), identity_rule_version = 6L,
    history = ledgr_history_policy_identity(ledgr_history_policy()), strategy = list(id = "x", params = list()))
  testthat::expect_identical(config_hash(cfg), "a16a50233d3f38ae6005c16f5b35dd12d6b92b22479668c683ea628f067c15d4")
})

# The ledger replayed up to `time` (an independent per-time reference): the
# positions of `ids` after every event at or before it.
positions_asof <- function(con, run_id, ids, time, replay = ledgr_replay_accounting_events) {
  events <- DBI::dbGetQuery(con, "SELECT * FROM ledger_events WHERE run_id = ? AND ts_utc <= ? ORDER BY event_seq",
                            params = list(run_id, as.POSIXct(time, tz = "UTC")))
  out <- stats::setNames(rep(0, length(ids)), ids)
  if (nrow(events) == 0L) return(out)
  replayed <- replay(ledgr_prepare_accounting_events(events, ids))
  out[names(replayed$positions)] <- replayed$positions
  out
}

testthat::test_that("the availability positions timeline comes from one ledger replay and equals replaying the ledger up to each time, dust and all", {
  ledgr_test_claim("LCL-0209", block = "LTB-0209", rule = "contract-result-reconstruction", kind = "invariant",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "corporate_rows_after_fills",
                              "cost_columns_short", "fault_before_append", "fill_price_ulp", "fill_seq_contiguous",
                              "marks_from_close", "no_dust_snap", "raw_notice_with_evidence", "reused_lookup",
                              "sizing_rows_after_decisions", "targets_wrong_refusal", "worker_capacity_lowered"))
  # scale_test_events_snapshot() (helper-pit-events.R): AAA, BBB, CCC on
  # fifteen sessions, BBB missing the sixth, CCC known inactive from the
  # tenth. A rotating rebalance trades and CCC is disposed.
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  rotate <- function(ctx, params) {
    day <- as.integer(format(as.Date(substr(ctx$ts_utc, 1, 10)), "%d"))
    weights <- if (day %% 2L == 0L) c(AAA = 0.6, BBB = 0.2, CCC = 0.2) else c(AAA = 0.2, BBB = 0.5, CCC = 0.3)
    ids <- ctx$universe[ctx$buyable]
    ledgr_target_rebalance(ctx, weights = ledgr_weights(weights[ids], universe = ctx$universe), invest_fraction = 0.9)
  }
  bt <- ledgr_run(ledgr_experiment(snapshot, rotate, universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(2), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)),
    run_id = "timeline")
  on.exit(close(bt), add = TRUE)
  con <- get_connection(snapshot)
  times <- sort(unique(ledgr_results(bt, "diagnostics")$ts_utc))
  testthat::expect_gt(nrow(ledgr_results(bt, "fills")), 5L)
  testthat::expect_true(any(ledgr_results(bt, "ledger")$event_type == "DISPOSITION"))
  replay <- ledgr_replay_accounting_events
  replays <- 0L
  testthat::local_mocked_bindings(ledgr_replay_accounting_events = function(...) {
    replays <<- replays + 1L
    replay(...)
  }, .package = "ledgr")
  timeline <- ledgr_availability_positions_timeline(con, "timeline", times)
  testthat::expect_identical(replays, 1L, info = "the timeline reads positions from one ledger replay")
  for (i in seq_along(times)) {
    testthat::expect_identical(timeline$position[, i], positions_asof(con, "timeline", timeline$ids, times[[i]], replay),
                               info = format(times[[i]]))
  }
  # Ten buys of 0.1 and one sale of 1: the dust closes with its lot, so AAA is
  # flat at the end, as the replay says.
  synthetic <- DBI::dbGetQuery(con, "SELECT * FROM ledger_events WHERE run_id = 'timeline' AND event_type = 'FILL' LIMIT 1")[rep(1L, 11L), ]
  synthetic$run_id <- "synthetic"
  synthetic$event_id <- sprintf("synthetic_%08d", 1:11)
  synthetic$event_seq <- 1:11
  synthetic$ts_utc <- as.POSIXct("2021-02-01 21:00", tz = "UTC") + 86400 * c(0:9, 9)
  synthetic$instrument_id <- "AAA"
  synthetic$side <- c(rep("BUY", 10L), "SELL")
  synthetic$qty <- c(rep(0.1, 10L), 1)
  synthetic$price <- 10
  synthetic$fee <- 0
  effects <- ledgr_test_fill_effects(synthetic$side, synthetic$qty, synthetic$price, synthetic$fee)
  synthetic$cash_delta <- effects$cash_delta
  synthetic$position_delta <- effects$position_delta
  DBI::dbAppendTable(con, "ledger_events", synthetic)
  at <- as.POSIXct("2021-02-01 21:00", tz = "UTC") + 86400 * c(-1, 0:9)
  fractional <- ledgr_availability_positions_timeline(con, "synthetic", at)
  for (i in seq_along(at)) {
    testthat::expect_identical(fractional$position[, i], positions_asof(con, "synthetic", fractional$ids, at[[i]], replay))
  }
  testthat::expect_identical(unname(fractional$position["AAA", 11L]), 0)
  replayed <- replay(ledgr_prepare_accounting_events(
    DBI::dbGetQuery(con, "SELECT * FROM ledger_events WHERE run_id = 'synthetic' ORDER BY event_seq")))
  testthat::expect_identical(unname(ledgr_accounting_positions_at_pulses(replayed, at, "AAA")[1L, ]),
                             unname(fractional$position["AAA", ]))
  # Timestamps decreasing in event order are refused, with no per-time fallback.
  backwards <- synthetic[1:3, ]
  backwards$run_id <- "backwards"
  backwards$event_id <- sprintf("backwards_%08d", 1:3)
  backwards$ts_utc <- as.POSIXct("2021-03-01 21:00", tz = "UTC") + 86400 * c(2, 0, 1)
  DBI::dbAppendTable(con, "ledger_events", backwards)
  testthat::expect_error(ledgr_availability_positions_timeline(con, "backwards", at), class = "ledgr_invalid_accounting_event")
})

testthat::test_that("a dense run's results plane replays the ledger once and its held flags equal replaying each ledger prefix", {
  ledgr_test_claim("LCL-0216", block = "LTB-0216", rule = "contract-result-reconstruction", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp",
                              "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  # A dense run on a witness_daily copy (bars only, so no availability
  # facts), alternating 3 A and 3 B by the day's parity.
  dense_snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  flip <- function(ctx, params) {
    target <- ctx$flat()
    target[[if (as.integer(format(as.Date(substr(ctx$ts_utc, 1, 10)), "%d")) %% 2L == 0L) "A" else "B"]] <- 3
    target
  }
  dense <- suppressWarnings(ledgr_run(ledgr_experiment(dense_snapshot, flip, cost_model = ledgr_cost_zero(),
                                                       opening = ledgr_opening(cash = 10000)), run_id = "dense_once"))
  on.exit(close(dense), add = TRUE)
  testthat::expect_gt(nrow(ledgr_results(dense, "fills")), 4L)
  replay <- ledgr_replay_accounting_events
  replays <- 0L
  testthat::local_mocked_bindings(ledgr_replay_accounting_events = function(...) {
    replays <<- replays + 1L
    replay(...)
  }, .package = "ledgr")
  plane <- ledgr_results(dense, "availability")
  testthat::expect_identical(replays, 1L, info = "the dense plane replays the ledger once, not once per time")
  testthat::expect_true(any(plane$held))
  dense_con <- get_connection(dense)
  expected_held <- logical(nrow(plane))
  times <- unique(plane$ts_utc)
  for (k in seq_along(times)) {
    time <- times[[k]]
    rows <- which(plane$ts_utc == time)
    ids <- as.character(plane$instrument_id[rows])
    expected_held[rows] <- unname(positions_asof(dense_con, dense$run_id, ids, time, replay)[ids] != 0)
  }
  testthat::expect_identical(plane$held, expected_held)
})

# Heavy protocol: a sweep saved, reopened and reviewed, then a promotion from the review.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a ranked review of a reopened sweep keeps its lineage, and promotion from it records the sweep, the ranked order and its risk", {
  ledgr_test_claim("LCL-0978", block = "LTB-0978", rule = "contract-promotion-commit", kind = "reference",
                   faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append",
                              "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(aaa_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  risk <- ledgr_risk_max_weight(0.20)
  make <- function(risk_chain) {
    ledgr_experiment(snapshot, qty_strategy, risk_chain = risk_chain, cost_model = ledgr_cost_zero(),
                                                opening = ledgr_opening(cash = 100000))
  }
  sweep <- ledgr_sweep(make(risk), ledgr_grid_named(low = list(strategy = list(qty = 1)), high = list(strategy = list(qty = 2))),
                       seed = 123L)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "review_lineage_saved")
  reopened <- ledgr_sweep_open(snapshot, "review_lineage_saved")
  before <- serialize(reopened, NULL)
  review <- ledgr_sweep_review(reopened, rank_by = -candidate_row, n = 1L)
  testthat::expect_s3_class(review$ranked, "ledgr_sweep_results")
  testthat::expect_false(inherits(review$top, "ledgr_sweep_results"))
  for (a in c("sweep_id", "risk_chain_hash", "risk_plan_json")) {
    testthat::expect_null(attr(review$top, a, exact = TRUE), label = paste("the top view's", a))
  }
  testthat::expect_identical(review$ranked$candidate_id, c("high", "low"))
  testthat::expect_identical(attr(review$ranked, "sweep_id", exact = TRUE), "review_lineage_saved")
  testthat::expect_identical(attr(review$ranked, "risk_chain_hash", exact = TRUE), ledgr_risk_chain_hash(risk))
  testthat::expect_identical(serialize(reopened, NULL), before, info = "review leaves the reopened sweep unchanged")
  testthat::expect_error(ledgr_candidate(review$top, 1L), class = "ledgr_invalid_sweep_candidate_input")
  bt <- ledgr_promote(make(ledgr_risk_none()), ledgr_candidate(review$ranked, 1L), run_id = "review-lineage-promotion")
  on.exit(close(bt), add = TRUE)
  context <- ledgr_promotion_context(bt)
  testthat::expect_identical(context$source_sweep$sweep_id, "review_lineage_saved")
  testthat::expect_identical(context$selected_candidate$candidate_id, "high")
  testthat::expect_identical(vapply(context$candidate_summary, `[[`, character(1), "candidate_id"), c("high", "low"))
  testthat::expect_identical(context$selected_candidate$risk_chain_hash, ledgr_risk_chain_hash(risk))
})

# Heavy protocol: a sweep saved and reopened, then its candidate promoted with its risk plan.
# ledgr-test-profile: heavy_protocol
testthat::test_that("promoting a reopened sweep's candidate replays its risk plan and reaches its final equity", {
  ledgr_test_claim("LCL-0982", block = "LTB-0982", rule = "contract-promotion-commit", kind = "reference")
  snapshot <- ledgr_snapshot_from_df(aaa_bars(5L, close = c(100, 102, 101, 104, 103)), db_path = tempfile(fileext = ".duckdb"),
                                     snapshot_id = "promotion_risk_snapshot")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  risk <- ledgr_risk_max_weight(ledgr_param("cap"))
  make <- function(risk_chain) {
    ledgr_experiment(snapshot, capped_strategy, risk_chain = risk_chain,
                                                cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 100000))
  }
  sweep <- ledgr_sweep(make(risk), ledgr_grid_named(low = list(strategy = list(cap = 0.10)), high = list(strategy = list(cap = 0.20))),
                       seed = 123L, retain = ledgr_sweep_retention("completed"))
  ledgr_sweep_save(sweep, snapshot, sweep_id = "promotion_risk_saved")
  candidate <- ledgr_candidate(ledgr_sweep_open(snapshot, "promotion_risk_saved"), "high")
  bt <- suppressWarnings(ledgr_promote(make(ledgr_risk_none()), candidate, run_id = "reopened-risk-promotion"))
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(bt$config$risk_chain$risk_chain_hash, ledgr_risk_chain_hash(risk))
  testthat::expect_identical(bt$config$risk_chain$risk_plan_json, ledgr_risk_plan_json(risk))
  equity <- ledgr_results(bt, "equity")$equity
  testthat::expect_equal(equity[[length(equity)]], candidate$row$final_equity[[1]], tolerance = 1e-12)
  context <- ledgr_promotion_context(bt)
  testthat::expect_identical(context$selected_candidate$risk_plan_json, ledgr_risk_plan_json(risk))
  testthat::expect_identical(context$source_sweep$risk_chain_hash, ledgr_risk_chain_hash(risk))
})

# Heavy protocol: a sequential and a two-worker sweep.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a two-worker sweep keeps a parameterised risk chain's identity, its row order and the sequential results", {
  ledgr_test_claim("LCL-0980", block = "LTB-0980", rule = "contract-execution-event-staging", kind = "invariant",
                   faults = c("risk_not_applied", "zv_valued_prefix_reported"))
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  testthat::skip_if(requireNamespace("covr", quietly = TRUE) && covr::in_covr(),
                    "covr subprocess tracing can corrupt coverage shard readback")
  snapshot <- ledgr_snapshot_from_df(aaa_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  risk <- ledgr_risk_max_weight(ledgr_param("cap"))
  exp <- ledgr_experiment(snapshot, capped_strategy, risk_chain = risk, cost_model = ledgr_cost_zero(),
                          opening = ledgr_opening(cash = 100000))
  grid <- ledgr_grid_named(low = list(strategy = list(cap = 0.10)), high = list(strategy = list(cap = 0.20)))
  sequential <- ledgr_sweep(exp, grid, seed = 123L)
  parallel <- ledgr_sweep(exp, grid, seed = 123L, workers = 2L)
  # The candidate rows without timings, warnings, provenance and worker
  # attributes, with list columns as canonical JSON.
  comparable <- function(x) {
    out <- as.data.frame(x[, !names(x) %in% c("warnings", "provenance", "t_engine", "t_results", "t_fills_extract",
      "staged_invariant_bytes", "staged_payload_census", "history_worker_support"), drop = FALSE])
    out$params <- vapply(out$params, canonical_json, character(1))
    out$feature_params <- vapply(out$feature_params, canonical_json, character(1))
    out$feature_fingerprints <- vapply(out$feature_fingerprints, function(x) canonical_json(as.list(x)), character(1))
    for (a in c("sweep_id", "snapshot_id", "snapshot_hash", "strategy_hash", "staged_invariant_bytes",
                "staged_payload_census", "history_worker_support")) attr(out, a) <- NULL
    out
  }
  key <- function(x) {
    out <- ledgr_candidate_reproduction_key(ledgr_candidate(x, "high"))
    out$source_sweep$sweep_id <- "<sweep-id>"
    out
  }
  testthat::expect_equal(comparable(parallel), comparable(sequential))
  testthat::expect_identical(parallel$candidate_id, c("low", "high"))
  testthat::expect_identical(parallel$candidate_row, 1:2)
  testthat::expect_identical(parallel$risk_chain_hash, rep(ledgr_risk_chain_hash(risk), 2L))
  testthat::expect_gt(sequential$final_equity[[2]], sequential$final_equity[[1]])
  testthat::expect_identical(key(parallel), key(sequential))
})

# Heavy protocol: five sweeps. The selector runs the R lot kernel on both
# arms (the compiled arm is inert), so the block witnesses that the selector
# is accepted, recorded and admission-checked, and that an option cannot set it.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a sweep records the spot_fifo selector only when passed as an argument, refuses an unknown model and equals the R path", {
  ledgr_test_claim("LCL-0985", block = "LTB-0985", rule = "contract-execution-compiled-accounting", kind = "reference")
  pulses <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3
  snapshot <- ledgr_snapshot_from_df(data.frame(ts_utc = pulses, instrument_id = "AAA", open = 10:13, high = 10:13 + 0.5,
    low = 10:13 - 0.5, close = 10:13, volume = 1000), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  targets <- stats::setNames(c(2, -1, 1, 1), vapply(pulses, ledgr_normalize_ts_utc, character(1)))
  exp <- ledgr_experiment(snapshot, function(ctx, params) stats::setNames(targets[[ctx$ts_utc]], "AAA"), features = list(),
                          opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_fixed_fee(0.25))
  grid <- ledgr_grid_named(candidate = list(strategy = list()))
  r_path <- ledgr_sweep(exp, grid, seed = 123L)
  same <- function(path, label) {
    testthat::expect_identical(as.character(path$status), as.character(r_path$status), label = label)
    testthat::expect_equal(path$final_equity, r_path$final_equity, label = label)
    testthat::expect_equal(path$n_trades, r_path$n_trades, label = label)
  }
  selected <- ledgr_sweep(exp, grid, seed = 123L, compiled_accounting_model = "spot_fifo")
  same(selected, "argument")
  testthat::expect_identical(attr(selected, "execution_assumptions")$compiled_accounting_model, "spot_fifo")
  withr::local_options(list(ledgr.internal.compiled_accounting_model = "spot_fifo"))
  ignored <- ledgr_sweep(exp, grid, seed = 123L)
  same(ignored, "option")
  testthat::expect_null(attr(ignored, "execution_assumptions")$compiled_accounting_model)
  withr::local_options(list(ledgr.internal.compiled_accounting_model = NULL))
  same(ledgr_sweep(exp, grid, seed = 123L), "option cleared")
  testthat::expect_null(getOption("ledgr.internal.compiled_accounting_model", NULL))
  testthat::expect_error(ledgr_sweep(exp, grid, seed = 123L, compiled_accounting_model = "futures_margin"),
                         class = "ledgr_unsupported_accounting_model")
})

# Heavy protocol: a walk-forward session, a reopen and a promotion.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a walk-forward candidate carries its cost and risk into promotion, and its locator checks overrides and stores", {
  ledgr_test_claim("LCL-0987", block = "LTB-0987", rule = "contract-promotion-candidate-evidence", kind = "reference",
                   faults = c("drop_hold", "reused_lookup"))
  # AAA on twelve daily bars from 2020-01-01, open and close 100 + day; two
  # explicit folds; trade 1 AAA at a close of 101 or more, or stay idle.
  bars <- aaa_bars(12L, close = 100 + 1:12)
  bars$open <- bars$close
  bars$high <- bars$close + 1
  bars$low <- bars$close - 1
  snapshot <- ledgr_snapshot_from_df(bars)
  snapshot_closed <- FALSE
  on.exit(if (!snapshot_closed) ledgr_snapshot_close(snapshot), add = TRUE)
  threshold <- function(ctx, params) {
    target <- ctx$flat()
    if (ctx$close[["AAA"]] >= params$threshold) target["AAA"] <- params$qty
    target
  }
  cost <- ledgr_cost_notional_bps_fee(7)
  risk <- ledgr_risk_max_weight(0.4)
  folds <- ledgr_fold_list(list(
    ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-07", fold_seq = 1L),
    ledgr_fold("2020-01-04", "2020-01-07", "2020-01-08", "2020-01-10", fold_seq = 2L)), constructor = list(type_id = "explicit"))
  wf <- ledgr_walk_forward(ledgr_experiment(snapshot, threshold, opening = ledgr_opening(cash = 10000), cost_model = cost,
                                            risk_chain = risk),
    grid = ledgr_grid_named(trade = list(strategy = list(qty = 1, threshold = 101)),
                            idle = list(strategy = list(qty = 0, threshold = 999))),
    folds = folds, selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 45L)
  testthat::expect_error(ledgr_candidate(wf), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_candidate(wf, fold_seq = "latest"), class = "ledgr_walk_forward_latest_without_rationale")
  candidate <- ledgr_candidate(wf, fold_seq = "latest", selection_rationale = "use latest completed fold")
  testthat::expect_s3_class(candidate, "ledgr_sweep_candidate")
  testthat::expect_identical(candidate$status, "DONE")
  testthat::expect_identical(candidate$params, list(qty = 1, threshold = 101))
  testthat::expect_identical(candidate$provenance$cost_model_hash, ledgr_cost_model_hash(cost))
  testthat::expect_identical(candidate$provenance$risk_chain_hash, ledgr_risk_chain_hash(risk))
  testthat::expect_identical(candidate$provenance$walk_forward$selection_rationale, "use latest completed fold")
  reopened <- ledgr_candidate(ledgr_walk_forward_open(snapshot, wf$session_id), fold_seq = 1L)
  testthat::expect_s3_class(reopened, "ledgr_sweep_candidate")
  testthat::expect_identical(reopened$params, candidate$params)
  promoted <- ledgr_promote(ledgr_experiment(snapshot, threshold, opening = ledgr_opening(cash = 10000),
                                             cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_none()),
                            candidate, run_id = "promoted-wf-candidate")
  testthat::expect_identical(promoted$config$cost_model$cost_model_hash, ledgr_cost_model_hash(cost))
  testthat::expect_identical(promoted$config$risk_chain$risk_chain_hash, ledgr_risk_chain_hash(risk))
  close(promoted)
  invisible(lapply(wf$test_runs, close))
  ledgr_snapshot_close(snapshot)
  snapshot_closed <- TRUE
  # The locator: a copy of the store as an override; a snapshot with other
  # bars, a changed recorded hash and a missing store are refused.
  override_path <- tempfile(fileext = ".duckdb")
  testthat::expect_true(file.copy(snapshot$db_path, override_path, overwrite = TRUE))
  override <- ledgr_snapshot_open(override_path, snapshot$snapshot_id, verify = FALSE)
  on.exit(ledgr_snapshot_close(override), add = TRUE)
  testthat::expect_s3_class(ledgr_candidate(wf, fold_seq = 1L, snapshot = override), "ledgr_sweep_candidate")
  changed <- bars
  changed$close <- changed$close + 1
  mismatch <- ledgr_snapshot_from_df(changed)
  on.exit(ledgr_snapshot_close(mismatch), add = TRUE)
  testthat::expect_error(ledgr_candidate(wf, fold_seq = 1L, snapshot = mismatch),
                         class = "ledgr_walk_forward_snapshot_override_mismatch")
  tampered <- wf
  attr(tampered, "snapshot_hash") <- strrep("0", 64L)
  testthat::expect_error(ledgr_candidate(tampered, fold_seq = 1L), class = "ledgr_walk_forward_snapshot_hash_mismatch")
  missing <- wf
  attr(missing, "db_path") <- tempfile(fileext = ".duckdb")
  testthat::expect_error(ledgr_candidate(missing, fold_seq = 1L), class = "LEDGR_SNAPSHOT_DB_NOT_FOUND")
})
