CHANGES_REQUIRED

Type 1, range 501a9cac..6b41de60. Four findings; no product change requested.

1. **The P3/P5 gap is avoidable through public inputs.** `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:11123` and `:11141`; missing tests in `tests/testthat/test-fold-core.R`. With 1e16 cash, sell one A at 1 and buy one B at 1e16 - 2: P3 stops INCOMPLETE with `affordability_reconciliation_failed`, recorded cash 4 and virtual cash 2. With the buy ordered first (A at 1e16, opening B at 1), P3 passes and P5 raises `ledgr_affordability_reconciliation_failed`, parent `ledgr_invalid_fold_execution`, with the recorded message. Adding a held C of 1e308 marked at 1.9 also reaches that refusal before the non-finite reconciliation refusal. All three reproduce in debug 0 and 1, without mocks. `sum()` and the ordered scans can round differently. The P3 fault below passes all existing bundle tests. Add these public cases, checking the stop's processed prefix/no P4 effects and the P5 class/message/precedence; replace the missing-boundary claims. Authority: `contracts.md#contract-execution-fold-core` P3/P5 and `#contract-execution-fold-carrier` ordered scans.

   Exact public reproducer after loading installed ledgr and sourcing the new `helper-data.R`:

   ```r
   reconcile <- function(prices, held, target) {
     s <- ledgr::ledgr_snapshot_from_df(constant_bars(prices),
       db_path = tempfile(fileext = ".duckdb"))
     on.exit(ledgr::ledgr_snapshot_close(s))
     e <- ledgr::ledgr_experiment(s, function(ctx, params) target,
       opening = ledgr::ledgr_opening(cash = 1e16, positions = held,
         cost_basis = setNames(rep(1, length(held)), names(held))),
       cost_model = ledgr::ledgr_cost_zero())
     b <- tryCatch(ledgr::ledgr_run(e, run_id = "probe"), error = identity)
     if (inherits(b, "error")) return(b)
     on.exit(close(b), add = TRUE)
     list(info = ledgr::ledgr_run_info(s, "probe"),
          diagnostics = as.data.frame(ledgr::ledgr_results(b, "diagnostics")))
   }
   reconcile(list(A = rep(1, 3), B = rep(1e16 - 2, 3)), c(A = 1), c(A = 0, B = 1))
   reconcile(list(A = rep(1e16, 3), B = rep(1, 3)), c(B = 1), c(A = 1, B = 0))
   reconcile(list(A = rep(1e16, 3), B = rep(1, 3), C = rep(1.9, 3)),
             c(B = 1, C = 1e308), c(A = 1, B = 0, C = 1e308))
   ```

2. **Stored disposition refusals claimed as kept are absent.** `tests/testthat/test-fold-accounting.R:466` tests only FILL and opening rows. The evidence at `tickets.yml:11128` claims disposition witness/quantity disagreements (LTB-1007), but neither is exercised through prepare/replay; archived LTB-0704's stored-replay refusal ordering is also lost without a disposition. Dropping every stored disposition's realization witness passes the bundle (probe below). A stored purchase of 2 at 10 followed by disposition of 2 at 12 with witness 999 must refuse; the mutant accepts it and realizes 4. Add direct stored-event tests for wrong realization, quantity disagreement and the earlier-event precedence, retaining the canonical lot-operation tests. Correct the evidence. Authority: `contracts.md#contract-execution-accounting-events` stored-row validation and `#contract-execution-fold-carrier` replay order.

3. **Month schedules can stop deciding entirely and pass.** `tests/testthat/test-fold-core.R:399`: month-start and month-end are checked only on an axis proving neither boundary, with empty expected decisions. The compiler mutation below makes both always FALSE and passes the bundle. Positive month boundaries from archived `test-strategy-schedule.R:71` were not retained or rejected. Add hand masks spanning January/February, with a proved month start and end and a partial trailing month (also exercise parameter resolution to a month rule). Authority: `contracts.md#contract-execution-fold-core` schedule rules.

4. **The newly used UTF-8 affordability fixture cannot be read in the supplied process's C locale.** `tests/testthat/helper-data.R:11`, reached from `test-fold-core.R:48`. Both prescribed debug runs error with `invalid input found on input connection`, then `more columns than column names`; the ten affordability cases never execute. The CSV is valid UTF-8. `fileEncoding = "UTF-8"` converts into the native C encoding, which cannot represent its cafe-accent identifier. Replacing that argument with `encoding = "UTF-8"` in scratch reads all ten rows and makes the bundle clean in both modes. Keep the fixture bytes unchanged, fix the reader, and refresh clean-result evidence with the locale recorded.

Exact passing fault probes: copy `tests/` to a temporary root, apply only finding 4's reader replacement there, load the shared installed package in a fresh process, inject ONE of these overrides, then run the copied six bundle files through `testthat::test_dir(..., package = "ledgr", load_package = "installed", stop_on_failure = FALSE)`. Filter: `^(compiled-accounting|execution-entry-points|fold-accounting|fold-carrier|fold-core|snapshot-trust-boundary)$`. Each produced **63 tests, 1,110 expectations, zero failures/errors/skips**. These are review mutations, not proposed test mocks.

```r
# P3: replace a mismatched scan result with recorded cash (debug 0).
original <- ledgr:::ledgr_plan_pulse
assignInNamespace("ledgr_plan_pulse", function(...) {
  out <- original(...)
  a <- list(...)
  recorded <- a$cash + sum(out$fill$cash_delta)
  if (is.finite(recorded) && is.finite(out$expected_final_cash) &&
      !isTRUE(all.equal(recorded, out$expected_final_cash, tolerance = 1e-8)))
    out$expected_final_cash <- recorded
  out
}, "ledgr")

# Stored replay: discard realization witnesses (debug 1).
original <- ledgr:::ledgr_replay_accounting_events
assignInNamespace("ledgr_replay_accounting_events", function(prepared, ...) {
  prepared$realized_model_pnl[prepared$operation == 4L] <- NA_real_
  original(prepared, ...)
}, "ledgr")

# Schedules: never decide under either month rule (debug 0).
original <- ledgr:::ledgr_compile_strategy_schedule
assignInNamespace("ledgr_compile_strategy_schedule", function(declaration, ...) {
  out <- original(declaration, ...)
  if (!is.null(declaration) && declaration$type_id %in% c("month_start", "month_end")) {
    out$decision_due[] <- FALSE
    out$decision_pulse_count <- 0L
    out$scheduled_skip_count <- as.integer(length(out$decision_due))
  }
  out
}, "ledgr")
```

A separate control swapping the returned close/open fee allocations in `ledgr_fill_leg_fees()` fails four accounting tests with seven assertion failures and no errors. Thus the probes distinguish assertion detections from injection failures.

**Accepted as-is:** no pilot case is repeated; the 601-line accounting file remains a coherent accounting topic. The new helpers construct scenarios, collect ordinary tables or manage resources; no reference engine, cache or control plane was transferred. Mining commit 85438bb4 precedes test commit 6b41de60. Test/line/helper counts match the evidence. The reported `spot_fifo` availability refusal is real and the fixed-basket overflow test is appropriate; the contract-note route to LDG-3310 is reasonable. Accept the four unread moved CSVs: Cut 30 decision 4 moves needed fixture folders as data; it does not require each member to have a reader. Their rejection/ownership is recorded, and fixture values are unchanged.

The prescribed unmodified runs each had 63 tests, 1,082 expectations and one error (finding 4), taking 63.1 s off / 45.6 s on. With only the scratch reader correction, clean runs each passed 63 tests / 1,110 expectations, no skips. Per-file elapsed seconds below are sums of testthat's recorded test elapsed times for those clean copies; concurrent bundles inflate them, and time is not gated.

| File | Debug 0 | Debug 1 |
| --- | ---: | ---: |
| test-fold-accounting.R | 19.70 | 23.54 |
| test-fold-core.R | 9.52 | 12.84 |
| test-fold-carrier.R | 2.91 | 3.45 |
| test-compiled-accounting.R | 4.27 | 4.06 |
| test-execution-entry-points.R | 3.41 | 4.38 |
| test-snapshot-trust-boundary.R | 0.85 | 1.08 |

`tools/debug-comparison.R --lib=C:/Users/maxth/ledgr-wt/cut30-shared/lib` passed unchanged: 6 workloads / 28 compared outputs.

Checked: binding README/RFC/Cut 30 decisions and eight contract groups; pilot diff; mining order and relevant archived regressions, ticket/heavy cases and helpers (read only); all six bundle files, helper growth, moved fixtures/provenance and debug comparison; numeric oracles, tolerances, mocks, cleanup, duplication and evidence counts; public reproducers and scratch fault executions. Worktree and frozen product were not edited.