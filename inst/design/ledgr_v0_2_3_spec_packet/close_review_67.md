**Verdict: CHANGES_REQUIRED**

Type 1, 2026-12-11. Reviewed `cd056d51..30f05815`, product `6e516740`, WS67 / LDG-3335, both cut reviews and the accepted amendment. Findings concern implementation of the accepted direction; no new design decision is proposed.

1. **Medium — reader-error comparison drops semantic payload.** `R/fold-marks.R:208-210` reduces helper errors to class/message. The builder comparison at lines 178-181 also drops the entire parent condition. Amendment Section 2.5 requires success/error discrimination and the full class vector, message and semantic payload. A terminal helper can refuse with the same class/message but different affected IDs; the differential accepts it. Different semantic payloads in builder parent conditions are likewise accepted and the held error is re-signalled.

   Reproduction: `review67_debug.R` beside this report, against the installed candidate. Its two-instrument input holds terminal AAA and leaves member BBB unheld. A temporary fault at the terminal-resolver dependency supplies equal class/message but `affected_ids = AAA` versus `AAA,BBB`. The differential returns marks, rather than `ledgr_internal_error`. A second control puts that difference in a builder's parent condition; the differential re-signals `ledgr_probe_refusal`. These are detector faults, not demonstrated public-input economic divergences.

   **Exact remedy:** add this shared condition projection in `R/fold-marks.R`:

   ```r
   ledgr_marks_condition <- function(e) {
     fields <- unclass(e)
     fields[c("call", "trace")] <- NULL
     if (inherits(fields$parent, "condition")) {
       fields$parent <- ledgr_marks_condition(fields$parent)
     }
     c(list(class = class(e)), fields)
   }
   ```

   Delete the local `payload` function and compare `ledgr_marks_condition(held$error)` with `ledgr_marks_condition(full$error)`. Retain `stop(held$error)` for matching builder errors. Replace `outcome` with:

   ```r
   outcome <- function(expr) {
     tryCatch(list(value = expr),
       error = function(e) list(error = ledgr_marks_condition(e)))
   }
   ```

   Add module witnesses for unequal direct and parent payloads, unequal success/error outcomes, and matching errors. Do not weaken the existing public expectations.

2. **Medium — building the oracle changes valuation instrumentation.** `R/fold-marks.R:165-186` advances the same valuation object twice. Although history advances once, `R/availability-economics.R:82` increments `source_index_lookups` on every materialization, including an equal-pulse call. This violates Section 2.5's instrumentation-neutrality requirement; the safety comment does not account for it. In `review67_debug.R`, production records one lookup while debug records three. Both read two close cells, reach the same pulse and return identical production marks; RNG is unchanged. No current public result reads this counter, so this finding does not establish an economic defect.

   **Exact remedy:** narrowly add `R/availability-economics.R` to the correction's ticket scope. Append `count_lookups = TRUE` to `advance()` and replace its counter update with:

   ```r
   if (count_lookups) {
     source_index_lookups <<- source_index_lookups + length(source_row)
   }
   ```

   Append `count_lookups = TRUE` to `ledgr_marks_pulse()` and pass `count_lookups = count_lookups` to both `vs$advance()` calls. In the differential's `build()`, append `count_lookups = held_only` to the `ledgr_marks_pulse()` call: the production held materialization counts, the debug-only full materialization does not. Leave history advancement and all default callers unchanged. Correct the safety comment and add a module assertion that all valuation statistics after the differential equal those after the production held call. This is a proposed scope correction, not an applied change.

3. **Low — the contract's comparison cross-reference has no local rule.** `contracts.md:158-159` says the record and debug comparison follow Typed Fold Carrier; that section describes the record but omits the comparison. The installed diff otherwise matches amendment Section 3 exactly. This omission is in the accepted replacement text itself, rather than an unauthorized implementation edit.

   **Exact proposed sentence for maintainer acceptance**, inserted after the carrier table:

   > On every eligible initial scheduled-skip view, debug compares the full-path and held-path ordered context, mapping, complete held mask, every held-record field and reader projections, including error outcomes, exactly as specified in the [held-valuation amendment, Section 2.5](rfc/rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment.md#2-what-the-amendment-binds); it preserves production effects and instrumentation and consumes the held representation after successful comparison.

   This sentence is not applied. Findings 1 and 2 must be resolved before claiming its instrumentation/error guarantees are implemented.

Checked without another finding:

- **Fidelity/readers:** selection follows cash posting and quantity checks, including both exceptions. The adapter, complete axis, typed empty record, all-instrument history advance, both full disposition re-reads and final-axis alignment follow Sections 2.1-2.4/2.7. All named readers through P5 have their required inputs; no additional unheld reader or public-input economic counterexample was found. Deciding, unscheduled and complete-close paths are preserved; the provider retains four operations and axis order.
- **Debug/construction:** comparison precedes the corresponding consumer effects and consumes held marks. Equal-cutoff seeks preserve answers; no posting, callback or boundary is duplicated. Equal inputs suffice for the unchanged event builder, P4 binding and strategy-state alignment, whose other inputs are shared. Scheduled mark metadata is determined by the compared resolution/valuation fields. No further missing projection was established. Construction verifies exact schema/order, plain types, lengths, missingness, finite present doubles, mapping/coverage, dictionary bounds, age and priced/mark invariants.
- **Tests:** fresh candidate fold-core/carrier passes both modes, 34 tests / 986 expectations each; fresh baseline fold-core passes both, 24 / 289. No failures/errors/skips. Eight rule-named public scenarios have hand-derived evidence; re-entry state is observed through the next fill. Module cases cover mapping, empty columns and twelve malformed records. No weakened expectation or source-reading test. Retained eight-scenario records are identical across baseline and both candidate modes.
- **Timing:** the shared checker passes both 120-slot windows. Independent raw-pair/sidecar arithmetic matches committed aggregates. Long run saves 15.7223%, -2573.049 ms against 113.838 ms noise, 12/12 faster. Short run and Sharadar sweep save 3.5685% and 8.8633%, both 12/12. Dense changes are +1.580 ms against 14.883 ms noise and -7.246 against 12.066. Decision (7) passes; protocol/statistics remain frozen at `fbed8d3e`.
- **Memory:** paired peak changes reproduce +117.359, +70.627, -47.266, -3.781, +0.605 MiB (long, short, Sharadar sweep, dense run, dense sweep). The first two correctly return; the recorded maintainer disposition is “keep”, 2026-12-11. GC/heap/stage figures reproduce the table. The cause remains unestablished; no numerical waiver follows. One gate record/120 slots is consistent with the refused typo launch; the overwritten log cannot establish the typo independently.
- **Evidence:** independently checked five digest triplets: 191/195 run columns and 32/34 sweep columns, only baseline-unstable named clocks excluded, configuration included. Logs support both suites (629/8,189), debug comparison (12 workloads/57 outputs), three completed debug cells, all four faults in both modes, census PASS (323/162), successful build/check with only two vignette warnings, and blocking lint (229 files/zero findings). Profile logs record 16.55 versus 14.00 seconds.
- **Scope/records:** only the named six R files, three test/helper files and debug tool changed; nothing under src. All five plan writes preserve values/order; private ownership and base copy-on-modify protect aliases. Both libraries have the same complete `ecf366fe...` engine hash and schema 128; no configuration/store identity change. Amendment status, parent notices, decisions/RFC indexes, NEWS and V-1a correctly record implementation/keep with close pending, subject to findings above.
- **Seven shapes:** no new production (1) row frames/accumulators, (2) full-table subset per ID, (3) per-element time parsing, (4) repetitive JSON or (6) pairwise validator. (5) Member-wide view/P2 work is removed on skips; debug intentionally builds both. (7) Plan writes detach owned columns before indexed assignment. New field loops have fixed schema size. No new envelope binding, cache or execution engine.

Limits: no timing job, whole-suite run, package check, private-store write, power change or worktree mutation. Suite/package/fault/profile claims were checked from retained records; profiles were not independently re-bucketed. The new detector faults are synthetic module probes. Only files under quiet-shared were written. Reproduction scripts and their arithmetic/checker logs are beside this report; the worktree remains clean.
