CHANGES_REQUIRED

LDG-3307, 501a9cac..ccbbed60, Type 1. Four consequential assertion gaps. These are surviving injected product faults, not failures of the unmodified installed product.

1. tests/testthat/test-context-feature-path.R:161-171: the precompute reuse strategy never reads a feature. Adding 1000 to every finite reused feature value still passes the equity comparison because both strategies remain flat. Fix: consume each candidate's feature, check literal expected values for both widths, and make the target depend on the read. This covers contract-context-feature-path's shared preparation/reuse semantics without a reference engine.

   Exact probe: save ledgr_projection_slice as original_slice, then assignInNamespace("ledgr_projection_slice", the following function, "ledgr"):

   ```r
   function(projection, pulses_posix) {
     out <- original_slice(projection, pulses_posix)
     out$feature_values <- lapply(out$feature_values, function(x) x + 1000)
     out
   }
   ```

2. tests/testthat/test-context-strict-features.R:128-133: classification does not establish that a claimed built-in executes the canonical functions. Returning the caller's prepared definition after successful certification preserves the asserted labels while allowing replacement code to execute. The counterexample on closes 10, 11, 12, 13, using a prepared return_1 definition whose fn and series_fn return 999, produces NA, 999, 999, 999. Fix: execute tampered SMA and returns definitions through ledgr_history_compute_feature_series() on a small substrate and compare literal values. ledgr_history_substrate_for_experiment() supplies the existing product boundary; no archived engine is needed. This is contract-context-strict-features and archived LTB-0143, not an acceptable classification substitute for execution.

   Exact probe: save ledgr_feature_certify as original_certify, then replace it with:

   ```r
   function(def) {
     out <- original_certify(def)
     if (!inherits(def, "ledgr_indicator") && out$certification != "custom") {
       out$def <- def
     }
     out
   }
   ```

3. tests/testthat/test-context-indicator-computation.R:39-61 and test-context-strict-features.R:65-71: no successful computation separates stable_after from requires_bars. A calculator that ignores the declared first-valid boundary passes. A bounded mean with requires_bars = 2 and stable_after = 4 on 10, 11, 12, 13 then yields NA, 10.5, 11.5, 12.5 instead of NA, NA, NA, 12.5. Fix: add that distinct-width case, including readiness after a segment restart and the exact window passed to fn. The useful archived LTB-0310 case at test-context-strict-features.R:433-440 was dropped without a reason. The clause binds under contract-context-indicator-computation and contract-context-strict-features.

   Exact probe: save ledgr_history_feature_calculate as original_calculate, then replace it with:

   ```r
   function(cert, inputs, calc_from, output_carry = NULL, cache = NULL) {
     cert$def$stable_after <- cert$def$requires_bars
     original_calculate(cert, inputs, calc_from, output_carry, cache)
   }
   ```

4. tests/testthat/test-context-ttr-adapter.R:29-42: the cases omit the registered algorithm variants. Silently discarding wilder passes, although EMA(n = 3, wilder = TRUE) on 10, 11, 9, 13, 12, 14, 17, 16 ends at 15.46875 instead of direct TTR's approximately 14.54321. Fix: cover the registered wilder/maType variants with direct TTR calls and retain the useful segment/restart comparisons from LTB-0310. contract-context-indicator-computation requires every catalogue row to be certified; contract-context-ttr-adapter binds algorithm arguments. LDG-3307 evidence claims direct-TTR segment oracles were kept, but the new tests contain none. Needing the old certification harness is not a reason to discard these ordinary value checks.

   Exact probe: save ledgr_ttr_raw_call as original_raw, then replace it with:

   ```r
   function(bars, params, ttr_fn = NULL, x = NULL) {
     params$args$wilder <- NULL
     original_raw(bars, params, ttr_fn, x)
   }
   ```

Probes used separate fresh processes, the shared frozen library, assignInNamespace(), and a temporary copy of tests/. Each replacement was installed before sourcing C:/Users/maxth/ledgr-wt/cut30-shared/run_tests.R with the scratch root and debug argument. Each fault independently passed all 128 bundle tests / 1,492 expectations with debug 0. Relevant topic files also passed each fault with debug 1: feature-path for (1), strict-features for (2), indicator-computation + strict-features + feature-path for (3), TTR-adapter + strict-features for (4). A control adding 1 to ledgr_ttr_raw_call() output was detected by the direct-TTR parity assertions.

Accept as-is: direct TTR is an independent oracle here, including the MACD histogram derivation; these helpers do not recreate an indicator engine. The focused DBI reads check physical rows after refusals and close their connections. The hand-built sizing lists are reasonable arithmetic inputs, supplemented by real pulse-context and durable sizing checks. Fixture CSV moves are byte-preserving. The mined list was committed first (27570e2c), then tests (ccbbed60). The 128-test, 1,492-expectation and 3,531-line counts match. The scope across fourteen topics supports the size; repeated empty-warmup and parameterized-map setups are small, not a consequential duplication finding. No new reference engine or control plane was found.

The malformed warmup-plane refusal remains an explicitly reported coverage gap. It was not exercised in this review. Also correct the evidence's statement that every TTR-topic test is gated: six are; the seventh, ledgr_feature_id(), needs no TTR and correctly runs without that skip.

Elapsed seconds per file, unmodified tests. Every column passed 128 tests / 1,492 expectations, no skips. The inherited default process reported locale C after unsupported C.UTF-8 startup settings; two additional processes explicitly selected English_United States.utf8. No UTF-8 fixture-read failure occurred. Concurrent machine load makes these descriptive timings only.

| File (test- prefix and .R suffix omitted) | C debug 0 | C debug 1 | UTF-8 debug 0 | UTF-8 debug 1 |
| --- | ---: | ---: | ---: | ---: |
| context-feature-path | 9.96 | 10.39 | 9.55 | 9.98 |
| context-feature-resolution | 2.86 | 3.07 | 2.95 | 2.97 |
| context-indicator-computation | 13.76 | 13.90 | 12.77 | 12.62 |
| context-inspection | 6.74 | 6.44 | 5.98 | 5.90 |
| context-prepared-views | 2.64 | 2.60 | 2.38 | 2.42 |
| context-pulse-data | 12.54 | 12.62 | 11.40 | 11.56 |
| context-strict-features | 10.51 | 10.18 | 9.53 | 9.51 |
| context-ttr-adapter | 11.33 | 11.20 | 10.48 | 10.58 |
| strategy-decision-axis | 9.35 | 9.47 | 8.67 | 8.98 |
| strategy-feature-maps | 2.99 | 2.92 | 2.73 | 2.89 |
| strategy-outputs | 15.65 | 14.51 | 15.35 | 16.26 |
| strategy-provenance | 12.44 | 10.78 | 13.81 | 12.96 |
| strategy-reproducibility | 36.21 | 24.61 | 37.76 | 25.63 |
| strategy-supported-surface | 4.07 | 2.96 | 4.29 | 2.86 |
| Runner total, including overhead | 152.0 | 136.5 | 148.8 | 136.1 |

Checked:

- Contract clauses, tests/README.md, synthesis Sections 2/5/6, Cut 30 decisions 1/4/5/6, LDG-3303 acceptance and LDG-3307 evidence; pilot and relevant archive bodies read, never executed.
- Mining order, retained/rejected cases, fixture provenance and unchanged values, helpers, numeric oracles, skips, cleanup and repeated scenarios. Missing behaviours above need evidence corrections as well as assertions.
- Debug off/on, C and UTF-8, four independent surviving mutations and a detected TTR control; debug comparison independently returned IDENTICAL, five workloads / 25 outputs.

Worktree left unchanged. Only this report was written persistently.
