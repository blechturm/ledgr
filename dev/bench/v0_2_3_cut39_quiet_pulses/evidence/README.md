# Cut 39: the held valuation record on scheduled skips (LDG-3335)

2026-12-10 and 11. Windows R 4.6.1 and DuckDB 2.0.1, debug off for every
timing. Baseline `cd056d51` (product `b9a257e8`), candidate `6e516740`, with
the close review's two debug corrections at `7cf432f9` (below). The
protocol is
[cut39-quiet-pulses-1](../../timing/protocols/cut39-quiet-pulses-1/protocol.md),
registered at `fbed8d3e` before the product edit. Design authority: the
[accepted held-valuation amendment](../../../../inst/design/rfc/rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment.md).

Result: the timing keep rule passed. The peak working set rose beyond its
noise on two cells and returned to the maintainer, who kept the change on
2026-12-11 ("keep").

## What changed

- **The held valuation record.** On a run valued from the valuation state,
  an eligible initial scheduled-skip view resolves the complete ordered
  axis and advances the valuation state as before, and hands downstream one
  entry per holding (`ledgr_carrier_held_valuation()`) in place of the
  decision packet's provider and valuation columns. The provider's
  `decision_view()` takes the internal `held_only` projection. The full
  view is kept on deciding and unscheduled pulses, with a corporate-action
  refusal pending, when a carried frozen holding has left the book, and in
  the re-read after a disposition.
- **Readers.** The equity reduction, the disposition step, the valuation
  stop, the freeze transitions, the skip row's evidence and P5's gross
  exposures take either form through four small helpers in
  `R/fold-marks.R`.
- **Debug.** The record is checked where it is constructed
  (`ledgr_carrier_problem()`, group `held_valuation`). On every eligible
  skip `ledgr_marks_pulse_differential()` builds both forms from the same
  pulse and positions and compares what each reader is handed, before the
  first consumer effect; a refusal is compared as an outcome.
- **The corporate-action plan** writes its five per-pulse column updates by
  index into the detached column instead of `replace()` on the whole
  57,593-row column.

Six files under `R/`, 292 lines added and 16 removed. Nothing under `src/`.

## Exact outputs and identity

- Stored outputs by Cut 34's method, two fresh baseline runs and the
  candidate in one work folder: the three runs compare 191 of 195 columns
  exactly and the two sweeps 32 of 34. The excluded columns are the named
  wall clocks (`run_provenance/created_at_utc`, `run_telemetry/elapsed_sec`,
  `run_telemetry/updated_at_utc`, `runs/created_at_utc`; `t_engine`,
  `t_results`), which also differ between the two baseline runs.
  `runs/config_json` is compared.
- `ledgr_feature_engine_version()` is `ecf366fe` on both builds. `census.R`'s
  replacement proof passes on the candidate with `census.csv` unchanged
  (323 reachable, 162 bound). No identity changes; precomputed feature
  objects stay valid.

## Debug comparison, scenarios and faults

- The whole suite passes with debug on and with debug off: 629 tests, 8,189
  expectations each, none failed or skipped. With debug on the differential
  runs on every eligible skip of every scheduled test.
- The full-history run, the short-window run and the short-window sweep
  each completed once with debug on (35.3 s, 10.2 s and 14.4 s; the
  full-history run has 6,869 skips).
- `tools/debug-comparison.R` in fresh debug-off and debug-on processes:
  identical, 12 workloads and 57 outputs. Its new `scheduled_skips` workload
  runs the eight scenarios below and compares fills, ledger, equity, the
  complete diagnostics, final positions and the completion record, or the
  refusal.
- Eight scenarios in `tests/testthat/helper-workloads.R`
  (`scheduled_skip_run()`), asserted in the fold-core topic file: no
  holding; a holding that freezes and later leaves the frozen set; a frozen
  holding sold before a skip; a labelled terminal disposed on a skip; a
  held nonmember; a membership departure and re-entry observed through an
  asset-state counter at the next decision; a valuation-horizon stop; a
  refused dividend for an instrument entitled but already sold. Each
  asserts hand-derived evidence, and its ledger, equity and ending equal
  the same decisions taken by hand on every session. The case was written
  and passed on the unchanged baseline first (24 tests, 289 expectations in
  the file). Baseline and candidate return identical tables and completion
  records for all eight, in both debug modes.
- The record's construction rules: one module test in
  `tests/testthat/test-fold-carrier.R` (the adapter's mapping, a typed empty
  record, and twelve malformed records refused).
- Four scratch faults, one-off and not committed, each failing the
  fold-core file in both debug modes:

  | Fault | Debug off | Debug on |
  | --- | --- | --- |
  | a wrong mark for the last holding in context order | 4 expectations fail | the differential stops the run |
  | the pending-refusal exception removed | the run errors on the sold instrument's mark | "differ at pulse 2: refusal" |
  | the frozen-set exception removed | the exit row loses its price and source | "differ at pulse 3: freeze" |
  | one plan column write dropping its last index | the dividend case fails | the same |

All eight behaviors the amendment lists are witnessed; none was left
unresolved at the two-hour test stop.

## Timing

Both windows are valid, 120 of 120 slots each; the same-build A/A ran
before the product edit. `CUT39_KEEP_RULE` timing: PASS on every cell.
[Aggregates](aggregates.csv) are the frozen script's own output.

| Cell | Base (s) | Candidate (s) | Paired change (ms) | A/A noise (ms) | Saving | Pairs faster |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `run_sharadar_long` | 16.406 | 13.820 | -2,573.0 | 113.8 | 15.72% | 12/12 |
| `run_sharadar_short` | 8.754 | 8.424 | -314.0 | 54.2 | 3.57% | 12/12 |
| `sweep_sharadar_short` | 9.453 | 8.612 | -834.8 | 65.4 | 8.86% | 12/12 |
| `run_dense` | 1.718 | 1.722 | +1.6 | 14.9 | -0.09% | 5/12 |
| `sweep_dense` | 2.219 | 2.222 | -7.2 | 12.1 | 0.33% | 7/12 |

The keep rule asked for 5% on the full-history run, more than its noise,
and no slowdown beyond noise elsewhere.

One window attempt per mode. The first launch of the comparison window
named a mistyped candidate commit; the driver refused it before creating a
record or running a slot, so the comparison window ran once.

## Peak working set

The frozen script exits 3: a median paired rise above the cell's A/A peak
noise on two cells.

| Cell | Base (MiB) | Candidate (MiB) | Median paired change | Range over pairs | A/A peak noise | Rule |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| `run_sharadar_long` | 1,833 | 1,947 | +117.4 | +89 to +150 | 9.4 | RETURN |
| `run_sharadar_short` | 1,581 | 1,654 | +70.6 | -282 to +90 | 5.0 | RETURN |
| `sweep_sharadar_short` | 1,302 | 1,241 | -47.3 | -111 to +32 | 6.5 | recorded |
| `run_dense` | 408 | 407 | -3.8 | -14 to +20 | 12.9 | recorded |
| `sweep_dense` | 295 | 295 | +0.6 | -1 to +2 | 0.8 | recorded |

One diagnostic run per build and cell (not a record), reporting R's vector
heap after each collection and the process peak by stage:

| | Long, baseline | Long, candidate | Short, baseline | Short, candidate |
| --- | ---: | ---: | ---: | ---: |
| Collections in the run (in the fold) | 105 (65) | 99 (58) | 50 (9) | 49 (8) |
| R vectors after a collection, highest in the fold | 733 MiB | 691 MiB | 550 MiB | 527 MiB |
| Largest collection-trigger estimate | 986 MiB | 987 MiB | 823 MiB | 823 MiB |
| Process peak entering the fold | 1,474 MiB | 1,475 MiB | 1,473 MiB | 1,474 MiB |
| Process peak leaving the fold | 1,935 MiB | 1,911 MiB | 1,689 MiB | 1,823 MiB |

The candidate holds less in R's heap after each collection and collects
less often. Under the diagnostic script the full-history candidate peaks
24 MiB below the baseline, the opposite of the registered result. This is
the pattern Cut 36 recorded: the process peak moves with the timing of
collections. The memory outside R's heap was not measured, and the cause
of the registered rise is not established. No `gc()` call or other memory
workaround is added.

Returned to the maintainer on 2026-12-11 with the measured speedup beside
the measured cost. Maintainer disposition, 2026-12-11 ("keep"): the change
is kept with the registered increases. No numerical memory rule follows
from this.

## The full-history profile beside the baseline's

One profile per build of the full-history run on the Balanced plan with the
`0xFFFF` mask, on a disposable copy of the same store (elapsed-stack
estimates from one profile each; buckets overlap):

| Elapsed-stack estimate | Baseline `cd056d51` | Candidate `6e516740` |
| --- | ---: | ---: |
| Profiled run | 16.55 s | 14.00 s |
| Substrate preparation | 2.80 s | 2.82 s |
| Feature series | 3.21 s | 3.03 s |
| The fold | 9.51 s | 7.14 s |
| P1 | 5.42 s | 3.66 s |
| Per-pulse marks | 3.52 s | 2.04 s |
| The provider's decision view | 1.79 s | 0.96 s |
| The valuation advance | 0.87 s | 0.62 s |
| Carrier adapters (provider view, held valuation, P2 input) | 0.80 s | 0.38 s |
| Corporate-action posting | 1.03 s | 0.72 s |
| P4 | 0.89 s | 0.34 s |
| `replace()` under P4 | 0.44 s | 0.00 s |
| Publication after the loop | 1.53 s | 1.48 s |

## Final verification on `6e516740`

- Whole suite, debug off and debug on: 629 tests, 8,189 expectations each,
  none failed or skipped (693.4 s and 693.2 s).
- `R CMD build --no-build-vignettes` and `R CMD check --no-manual
  --no-build-vignettes`: both exit 0. The tests step passes 8,189
  expectations, none failed, warned or skipped. Status is 2 warnings, both
  the absence of built vignettes that follows from the build option; neither
  concerns the change.
- `tools/run-advisory-lint.R --fail-on-findings=true` on the working tree
  holding the product, tests and tools of `6e516740`: 229 files, zero
  findings, blocking mode.
- Seven shapes over the touched lines: the change removes two instances of
  shape 5 (work computed and discarded: the member-wide decision view,
  valuation, carrier view and P2 input built on a pulse that reads only its
  holdings) and one of shape 7 (five whole-column copies per pulse in the
  plan). It adds no frame, no growing accumulator, no per-row loop and no
  new environment-held vector; the readers index typed vectors of the
  holdings.

## Close review round 1 and its corrections (`7cf432f9`)

The [close review](../../../../inst/design/ledgr_v0_2_3_spec_packet/close_review_67.md)
returned `CHANGES_REQUIRED` with no finding about a result. Two findings
concern the debug comparison and are applied with the review's code:

- **Refusals are compared with their payload.** The comparison had reduced
  a refusal to class and message, and dropped parent conditions.
  `ledgr_marks_condition()` now carries the class vector, the message and
  every semantic field, parents included, for the builders and for every
  reader projection.
- **The debug build leaves the valuation's counters alone.** The second,
  debug-only materialization of a pulse counted index lookups a production
  run does not make. `advance()` and `ledgr_marks_pulse()` take
  `count_lookups` (default TRUE); the debug-only full build passes FALSE.
  This adds `R/availability-economics.R` to the ticket's file list, as the
  review proposed.

One module test in `tests/testthat/test-fold-carrier.R` holds both: equal
views return the held form with the production call's statistics; a
differing fact, one builder refusing, and equal class and message with
another payload (direct or in a parent) are each refused; equal refusals
are signalled as raised. The review's own reproduction now reports both
gaps detected and equal counters.

Re-verification on `7cf432f9`: exact outputs pass on the five cells
(191 of 195 and 32 of 34 columns, the named clocks excluded);
`tools/debug-comparison.R` identical, 12 workloads and 57 outputs; the
three Sharadar cells complete with debug on; the whole suite passes with
debug on and with debug off (630 tests, 8,197 expectations each, none
failed or skipped); blocking lint 229 files, zero findings. The package
check was not repeated: the correction changes debug paths and one
defaulted argument.

The registered timing and memory records are of `6e516740`, not `7cf432f9`.
Six scratch confirmation pairs measured a 596.5 ms median paired saving for
`7cf432f9` (arm medians 14.335 and 13.749 s). In six rotating control
rounds, `6e516740` plus one unused function was 768 ms faster by paired
median and +88 MiB in paired peak; in three rounds with GC timing enabled
those differences were 179 ms and +104 MiB. These are observations on the
full-history workload, not bounds on build variation or a replacement for
the registered A/A noise. Their cause is unestablished. They neither erase
the registered memory increases nor establish the corrected build's five-
cell gate result. The original keep disposition remains recorded. Close on
`7cf432f9` awaits explicit maintainer disposition of reusing that record or
of further evidence under decision (7)'s no-retry rule. The planned gate-
condition control is outside this record.

The review's third finding is a sentence for the contract's Typed Fold
Carrier section, stating the debug comparison the installed skip rule
points to. It is new contract text for the maintainer to accept and is
not applied.

## Maintainer disposition and the control window (2026-12-11)

After round 2 the maintainer decided three things ("agreed to all"):

- **The close on `7cf432f9` reuses the registered timing and memory record
  of `6e516740`.** In a production run the two builds differ by one
  defaulted argument and one `if` per valuation advance. No window measured
  `7cf432f9`, and the scratch pairs above are no evidence for it either
  way.
- **The review's contract sentence is accepted as written** and installed
  after the carrier table in Typed Fold Carrier.
- **The control window's result is added to this record.**

The control used the shared harness, this cut's frozen protocol and
checker, and the gate's host settings (High performance, performance
cores). Two windows, each valid with 120 of 120 slots: `6e516740` against
itself for its same-build noise, then `6e516740` against the control build
(`6e516740` plus one function that nothing calls; `efed87d6` on
`claude/layout-control`, not for merge).

| cell | `6e516740` (s) | control (s) | median paired change (ms) | same-build noise (ms) | median peak change (MiB) | same-build noise (MiB) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `run_sharadar_long` | 13.829 | 13.837 | -19.9 | 66.0 | -1.1 | 7.9 |
| `run_sharadar_short` | 8.429 | 8.395 | -21.9 | 85.1 | +4.1 | 9.4 |
| `sweep_sharadar_short` | 8.598 | 8.607 | +1.5 | 61.2 | -1.0 | 38.6 |
| `run_dense` | 1.722 | 1.717 | -3.7 | 16.0 | +0.1 | 9.1 |
| `sweep_dense` | 2.216 | 2.221 | +8.9 | 25.7 | +0.1 | 0.6 |

Every change is inside the same-build noise. Under the gate's conditions
the difference seen in the scratch rounds does not appear. Those rounds ran
on the Balanced plan without pinned affinity, which the
[benchmark methodology](../../../../inst/design/manual/benchmark_methodology.qmd#product-timing-on-the-maintainer-host)
excludes as gate evidence; their cause remains unestablished. The checker
printed MISS for the full-history run because its keep rule asks for a 5%
saving, which a control cannot have; that is no verdict. The window says
nothing about `7cf432f9`. Private records:
`E:/ledgr-data/sharadar/experiments/WS14-layout-control/`.

Final head `f1ecc9bb`: no file under `R/`, `src/`, `tests/` or `tools/`
differs from `7cf432f9`; blocking lint with `--source-commit`, 229 files and
zero findings. The package check built from f1ecc9bb exits 0: the tests step
passes 8,197 expectations with none failed, and the two vignette warnings
are those of the earlier check on 6e516740. The maintainer accepted the
close on 2026-12-11 on the condition that this package check passes.

## Contract text, identity and handoff

- The amendment's Section 3 text is installed in
  `inst/design/contracts.md` as written (Fold Core: the scheduled-skip
  rule, the stage description and the two kinds of run; Typed Fold Carrier:
  the decision packet's writer cell, the new held valuation row, the
  carrier groups sentence and the transitional adapters), with row V-1a in
  the history representation map.
- The installed skip rule says "The record and debug comparison follow
  Typed Fold Carrier". The carrier section now states the comparison in
  one sentence after the carrier table: the close review's text, accepted
  by the maintainer on 2026-12-11.
- Identity impact: none. One NEWS line. WS3 owns the affected
  point-in-time peer cells before certification; this record is not a peer
  or public speed claim.

## Remaining options

Owned by the
[WS14 checkpoint](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws14-performance-convergence-checkpoint)
and not cut here. Seconds are from the candidate's profile (14.00 s):

- **Per-pulse marks, 2.04 s.** What remains is many small calls on about
  ten holdings per session, not one operation: resolving lifetime facts
  (0.51 s), advancing the valuation (0.62 s), building the record (0.33 s),
  membership, ordering and time conversion (0.36 s). Instrument matching is
  not a visible cost.
- **Corporate-action posting, 0.72 s.**
- **Publication after the loop, 1.48 s**, and the diagnostic checks.
- **Substrate and features, 5.85 s**, unchanged by this cut.
- The maintainer scheduled a finer measurement of the per-pulse work on the
  dense shapes and on this run after this cut (macro plan, 2026-12-11).

## Reproduction and data boundary

Timing: the shared runner and checker under `dev/bench/timing/` from the
protocol's committed tree, then `check-pairs.R <attempt> <observations>
[<A/A attempt> <A/A observations>]`. Raw windows, per-slot sidecars, output
digests, profile stacks and diagnostic logs stay on the private drive and
in local scratch; no private path, row or vendor value is committed.
