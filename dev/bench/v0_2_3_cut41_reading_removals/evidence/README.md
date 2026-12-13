# Cut 41 evidence: the reading pass's plain removals (LDG-3337)

Baseline `fb4b2113` (product `5811b926`). Candidate `81dee06b`. Windows R
4.6.1, DuckDB 2.0.1. The reading pass and its sorted list are in
[../reading/](../reading/reading_pass_list.md).

The timing record compares these two builds with Cut 42's DuckDB setting on
both and one formatting commit on the candidate: B `0b2525b1` and C
`131f0c71` ([Cut 42's handoff](../../v0_2_3_cut42_roaring_stopgap/README.md#the-cut-41-handoff-decision-9)).
The formatting commit braces the branches of `ledgr_cash_reconciles()` (item
A-02) after the blocking lint found their style; with it the product diff of
this cut is 160 lines added and 122 removed. Everything below up to the
timing sections was measured on `81dee06b` before those two additions; Cut
42's evidence shows stored outputs, engine version and fingerprint equal
from `81dee06b` through `131f0c71`. The close review then strengthened one
debug comparison (A-20): the final candidate is `2fc398a0`, which differs
from C under `R/` in that comparison only (14 lines added and 5 removed in
`R/availability-provider-prepared.R`; 169 added and 122 removed against B).
See [Close review](#close-review).

## The 36 candidates

31 done, 5 not: two dropped by the cut review as wrong (C-03, A-15), two
dropped by the maintainer because suite tests call the interfaces they change
(A-12, C-01), one dropped at implementation (C-18). No test changed. The
product diff is 156 lines added and 122 removed in 13 files under `R/`, 34
lines more. The reading pass estimated 28 fewer: the conditions and debug
comparisons the cut review required cost more than the removals save, most of
it in the provider.

"Net" is production lines, attributed per item; the per-file totals are
exact. "Witness" names what would fail if the item changed a value: `suite`
is the whole suite in both debug modes, `six cells` the exact-output
comparison, `provider probe` and `risk probe` the comparisons below.

| Item | Outcome | Changed symbols (file) | Net | Why every value is unchanged | Witness |
| --- | --- | --- | ---: | --- | --- |
| A-01 | done | `ledgr_validate_strategy_targets` (strategy-contracts.R) | +3 | The helper accept path has just compared `names(u)` with the axis; resetting the attributes to those names gives `u[universe]` without the lookup. Storage type is kept. | six cells; suite (test-strategy-outputs.R) |
| A-02 | done | `ledgr_cash_reconciles` (new), `p3_plan`, `p5_commit` (fold-loop.R) | +15 | The scalar case of `isTRUE(all.equal(target, current, tolerance))` as the cut review wrote it: recorded cash is the target at P3, posted cash at P5; other operand shapes go to `all.equal()`. Both refusals, their order and the exact-equality short circuit are unchanged. Debug compares with `all.equal()` on every evaluation. | debug check (fault `cash`); 300,625 operand pairs in `scalar_equal_check.R`; six cells |
| A-03 | done | `p4_apply` (fold-loop.R) | +1 | On a scheduled skip `differs` is empty and there is no fill, the only two readers of the clean marks. | six cells (scheduled Sharadar cells) |
| A-04 | done | `p3_plan` (fold-loop.R) | +1 | On a scheduled skip P2 hands `sq = tq = pos_start`, so the actionable set is empty; the stage still runs and returns its empty plan. | six cells |
| A-05 | done | `p5_commit` (fold-loop.R) | +1 | On a scheduled skip the three gross exposures have equal operands, also with a risk plan and on the held valuation record. | six cells; reconciliation columns compared exactly |
| A-06 | done | `p5_commit` (fold-loop.R) | +2 | NULL is tested before the two `inherits()` calls; every non-NULL update takes the same branch as before. | suite (test-context-planes-and-strategy-state.R) |
| A-07 | done | `p2_decide` (fold-loop.R) | 0 | Three locals moved below the skip return, which reads none of them. | six cells |
| A-09 | done | envelope, `pulse_context` (fold-loop.R); `ledgr_refresh_pulse_context_lookup`, `ledgr_pulse_context_id_to_idx` removed (pulse-context.R) | -18 | The lookup field had no reader; the helper's only other use was an argument no caller passed. | suite (test-context-pulse-data.R, fixtures and inspection) |
| A-10 | done | `pulse_context` (fold-loop.R); `ledgr_pulse_context_build`, `ledgr_attach_feature_helpers` (pulse-context.R) | -6 | `projection_idx` and `readable_feature_names` were written to the lookup and never read from it. | suite; six cells |
| A-11 | done | envelope, `pulse_context` (fold-loop.R); `ledgr_pulse_context_cache_set`, `ledgr_refresh_pulse_context_lookup` (pulse-context.R) | -13 | The read counters had no reader. | suite; six cells |
| A-12 | dropped by the maintainer | | | The planner tests pass a run-axis `next_open`; the edit changes that argument's meaning. | |
| A-13 | done | `prepared_positions_at` (new), `facts_at` (new), `decision_view` (availability-provider-prepared.R) | +16 | Membership is resolved as key positions; the decision view hands them to the facts lookup when `unique()` dropped nothing from the axis, and falls back to `match()` otherwise. `provider$facts` keeps its arguments and result. An ID outside the key keeps an NA position. Debug compares the carried positions with `match()`. | debug check (fault `positions`); provider probe; six cells |
| A-14 | done | `facts_at` (availability-provider-prepared.R) | +3 | An indexed fill of the positive winners gives the vector `ifelse()` with `pmax()` gave; compiled winners are zero or an index. | provider probe; six cells |
| A-15 | dropped by the cut review | | | A provider built with duplicate fixed members relies on `unique()`. | |
| A-16 | done | `decision_view` (availability-provider-prepared.R) | +4 | When `unique()` dropped nothing, the axis is the members followed by the held nonmembers, so the member flags are a prefix; otherwise `axis %in% members` as before. Debug compares the two. | debug check (fault `members`); provider probe |
| A-17 | done | `ledgr_marks_pulse` (fold-marks.R) | 0 | The view's `held` is keyed by the axis in axis order; `unname()` gives what the lookup by name gave. | six cells; suite with debug on (the carrier's key check) |
| A-20 | done | `ledgr_availability_prepared_cursor` (availability-provider-prepared.R) | +27 | The cursor remembers the earliest boundary no cursor has passed, recomputed after every re-seek and every advancing scan. A nondecreasing cutoff strictly below it skips the scan; equality scans. Debug compares the cursor and its readable codes after a skipped scan with a full scan from the cursor before the seek (close review F2, nine of the lines). | debug check (fault `cursor`); provider probe (rewinds, repeats, an open followed by an earlier close) |
| A-21 | done | `prepared_facts`, `decision_view`, `execution_view` (availability-provider-prepared.R) | +5 | Each view converts its cutoff once and passes seconds inside the provider. The `cutoff` field of `facts` and of the execution view keeps its class, tzone and value. `fold-carrier.R` did not need to change. The close review's F1 (a cutoff class whose conversion answers differently on a second call) was overruled by the maintainer: every caller is inside ledgr and passes a plain POSIXct. | provider probe; six cells |
| A-22 | done | `ledgr_availability_restrictions` (availability-provider.R) | +2 | The lifetime branch writes nothing when no entry is inactive; a missing lifetime still takes the old lines. | provider probe; six cells |
| C-01 | dropped by the maintainer | | | Three suite calls pass the emitter's `tick` argument. | |
| C-02 | done | `ledgr_target_size` (strategy-helpers.R) | -3 | Three initial values were assigned again before their only readers. | suite (test-strategy-outputs.R, test-execution-and-target-semantics.R); six cells |
| C-03 | dropped by the cut review | | | Names read after a dispatched numeric conversion are not proved unique. | |
| C-04 | done | `ledgr_target_size` (strategy-helpers.R) | 0 | The origin string was replaced by the origin list on the next line; attribute order is unchanged. | suite; six cells |
| C-05 | done | `ledgr_select_ranked` (strategy-helpers.R) | 0 | `is.null(n) == is.null(fraction)` is the same predicate. | suite |
| C-06 | done | valuation `advance` (availability-economics.R) | -1 | The integer subtraction already gives NA where no close was observed. | six cells; suite |
| C-07 | done | `ledgr_lot_general` (lot-accounting.R) | 0 | The tail copy is read only under the kernel's `debug` flag and is now made under it. | suite with debug on |
| C-08 | done | plan `post_cash` (corporate-action-settlement.R) | -1 | The three source columns are read at the held rows instead of through a full row subset. | six cells (502 cash postings in the scheduled full-history run); suite |
| C-09 | done | plan `post_disposition` (corporate-action-settlement.R) | -1 | As C-08, one column. | suite (test-valuation-and-terminal-outcomes.R) |
| C-10 | done | plan `post_cash` (corporate-action-settlement.R) | +1 | The gross cash column is coerced once and used twice. | six cells |
| C-11 | done | `ledgr_position_fact_field` (position-facts.R) | +1 | `entry_price` reads holdings, the unknown-basis mask and cost basis; the anchors are no longer prepared for it. | suite (test-context-pulse-data.R) |
| C-12 | done | `ledgr_position_fact_field` (position-facts.R) | +1 | The exit fields read only the exit anchors. The unknown-field refusal stays. | suite (test-context-pulse-data.R) |
| C-13 | done | envelope, `loop_explicit_block` (fold-loop.R) | 0 | The schema names are read once per run. | six cells (diagnostic records) |
| C-14 | done | `loop_explicit_block` (fold-loop.R) | 0 | The block is built in schema order, so reselecting by the schema names was an identity. | six cells; the writer's debug schema check |
| C-15 | done | durable sink (output-handler.R) | -3 | The durable sink's keep rule kept every row; without it the fold's existing NULL guard skips the copy. The memory sink's rule stays. | six cells (`run_diagnostics`, 83,636 rows in the unscheduled run); suite |
| C-18 | dropped at implementation | | | Written as the cut review requires (prototypes, only unsupplied defaults expanded), the replacement took about 5% longer than the code it replaces at 1 to 1,000 rows (`c18_micro.log`). It removes no work. | |
| C-21 | done | `ledgr_apply_risk_plan` (risk-model.R) | +6 | The equity and close-shape checks run once when equity, close and IDs are not classed objects; a classed operand keeps them at every max-weight step. The first check stays at the first max-weight step and every price check stays. | risk probe; suite (test-target-risk-transformation.R) |

## Exact outputs

`parity_all41.R`: two baseline runs and one candidate run per cell in fresh
processes, one digest per stored column and per public result column.

| Cell | Columns compared exactly | Excluded as unstable between the two baseline runs |
| --- | --- | --- |
| scheduled full-history run | 191 of 195 | three timestamps, elapsed seconds |
| short-window run | 191 of 195 | the same |
| dense run | 191 of 195 | the same |
| short-window sweep | 32 of 34 | `t_engine`, `t_results` |
| dense sweep | 32 of 34 | see below |
| unscheduled full-history run | 191 of 195 | three timestamps, elapsed seconds |

The dense sweep's first comparison reported `sweep/t_results` as different.
It is the elapsed time of the results stage (`sweep.R`,
`telemetry$t_results`), read from a 10 ms clock, and both baseline runs
happened to record the same value, so the comparison did not name it
unstable. A third baseline run and three more candidate runs settle it: the
candidate recorded four different values in four runs, one of them the
baseline's, and the other 32 columns are equal across all seven runs.

`ledgr_feature_engine_version()` is `ecf366fe` on both builds. `census.R`
with `--lib` on the candidate: 323 reachable, 162 bound, replacement proof
passes.

## Debug

- `tools/debug-comparison.R` on the candidate: identical, 12 workloads, 57
  compared outputs.
- The six cells each complete once with debug on.
- Each of the four debug comparisons fails under a fault patched into the
  loaded namespace and not kept (`fault41.R`, `fault41.log`): the scalar test
  without its relative branch; reversed member positions; inverted member
  flags; a cursor that skips a scan it must make (two instruments, boundaries
  at 5 and 7, seek 1 then 6). Each fault raised that item's own
  `ledgr_internal_error`.
- C-18's debug comparison was not added, with the item dropped.
- After the close review, on `2fc398a0`: the four faults fail as before, and
  the review's own planted fault (a cursor moved one step inside the skip
  branch; one instrument, boundaries -Inf and 5, seek 1 then 3) is refused
  with debug on. C accepted it and read the wrong code.

## Outside the six workloads

- Provider (`provider_probe41.R`): the provider of the short-window run,
  taken from the fold, answers 96 calls of `decision_view` (full and held
  only, with holdings inside and outside the membership), `execution_view`
  and `facts` (with a repeated ID and an unknown ID) at 16 cutoffs:
  ascending, repeated, a next-open cutoff followed by an earlier close, and
  rewinds of years. One digest of all results: equal on the baseline, the
  candidate and the candidate with debug on.
- Risk plan (`risk_probe41.R`): 13 direct calls with up to four steps, each
  refusal, and a classed close whose `length()` answers differently on
  successive calls (the cut review's case, which refuses on both builds). One
  digest: equal.
- Corporate cash and dispositions, declared state on skips and changing axes,
  fixture contexts, position-fact fields and pulse inspection are exercised by
  the suite cases named in the table; the suite is unchanged and passes.

Suite on the candidate: 631 tests, 8,222 expectations, 0 failed, 0 skipped,
with debug on and with debug off.

## A DuckDB failure found on the unscheduled run

Not caused by this cut, and not fixed by it. The unscheduled full-history
run sometimes stops with DuckDB's `Data Corruption Error: Corrupted Roaring
segment: invalid run bounds or ordering`. It is raised at publication, by
the query of `ledgr_diagnostic_require_coverage()` inside the run's
transaction; that run writes 3,619,427 implicit diagnostic rows. During this
cut's verification it happened once on the candidate (its first exact-output
run; the rerun passed and matches the baseline) and once on the baseline (run
3 of 8 in `repeat41.log`, where the candidate passed 8 of 8). The scheduled
cells have not shown it.

A repeat loop of that one workload overnight (2026-12-11 to 12-12), on builds
without this cut's change:

| Build (product) | Store on | DuckDB threads | Failures |
| --- | --- | --- | ---: |
| baseline (`5811b926`) | E: | default (24) | 3 of 157 |
| baseline (`5811b926`) | E: | 1 | 2 of 157 |
| baseline (`5811b926`) | D: | default | 1 of 146 |
| before Cut 39 (`cd056d51`) | E: | default | 1 of 125 |

All seven stopped at the same query. Each failed store was kept and read back
in full without a read error: 27 of its 33 tables equal the input store and
the other six differ by the failed run's own row. So the fault does not
follow this cut, Cut 39 or 40, drive E: or the thread count, and a failed run
leaves the store intact.

The cause is in DuckDB 2.0.1: for a partly-null column whose filled rows come
in blocks, it sometimes writes a compressed null-marker segment (Roaring)
that it then rejects. It reproduces without ledgr and with made-up data,
showed no failure on DuckDB 2.0.0, and did not occur with that compression
disabled. The macro plan records it under
[WS17](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws17-stored-diagnostic-trace-redesign-maintainer-2026-12-12).
The stopgap is [Cut 42](../../v0_2_3_cut42_roaring_stopgap/README.md),
closed 2026-12-12; the upstream report is the maintainer's decision and not
part of this cut.

## Timing

Record: protocol
[cut41-reading-removals-2](../../timing/protocols/cut41-reading-removals-2/protocol.md),
2026-12-12, harness checkout `29330362`. Baseline B `0b2525b1` (`fb4b2113`
plus Cut 42's setting), candidate C `131f0c71` (`81dee06b` plus the same
setting and one formatting commit). One A/A window on B (22:12 to 22:57 UTC)
and one gate window B against C (22:57 to 23:40 UTC), each tried once: 144
slots each, all completed, no slot dead, late or retried. Host: no foreign R
process in either window's raw rows or host snapshots.
[aggregates.csv](aggregates.csv) holds the frozen checker's report rows for
both windows.

Paired medians over 12 pairs per cell; "noise" is the A/A window's median
absolute paired difference.

| Cell | B, s | C, s | Change, ms | Saving | Noise, ms | Faster pairs | Timing |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| unscheduled full-history run | 32.989 | 31.624 | -1336.2 | 4.07% | 108.5 | 12 of 12 | PASS |
| scheduled full-history run | 12.877 | 12.508 | -349.2 | 2.72% | 75.3 | 12 of 12 | PASS |
| short-window sweep | 8.269 | 8.174 | -110.7 | 1.34% | 76.0 | 12 of 12 | PASS |
| dense sweep | 2.211 | 2.123 | -92.5 | 4.20% | 17.7 | 12 of 12 | PASS |
| short-window run | 8.267 | 8.228 | -29.6 | 0.36% | 40.0 | 9 of 12 | PASS |
| dense run | 1.722 | 1.704 | -16.9 | 0.99% | 33.4 | 9 of 12 | PASS |

Decision (6)'s timing rule is met: no cell's median is slower than its
noise, and the unscheduled full-history run is faster by more than its noise
in at least seven pairs. The short-window run and the dense run are inside
their noise. The checker's line is `CUT41_MEMORY_RETURN` (exit 3), not
`CUT41_KEEP`: see the next section.

## Peak working set: returned to the maintainer

| Cell | B, MiB | C, MiB | Median paired change | Range over pairs | Noise | |
| --- | ---: | ---: | ---: | --- | ---: | --- |
| scheduled full-history run | 1822.8 | 1986.8 | +163.3 | +152.3 to +183.7 | 8.5 | RETURN |
| short-window run | 1634.3 | 1668.0 | +36.6 | -49.5 to +129.7 | 14.9 | RETURN |
| dense run | 415.0 | 414.2 | +0.5 | -16.3 to +12.4 | 20.6 | recorded |
| short-window sweep | 1266.5 | 1263.8 | -0.4 | -97.3 to +52.9 | 25.8 | recorded |
| dense sweep | 295.7 | 296.2 | +0.5 | -4.8 to +8.4 | 1.3 | recorded |
| unscheduled full-history run | 5497.5 | 5432.7 | -73.9 | -137.9 to +19.1 | 32.3 | recorded |

Under decision (7) a median paired rise above the cell's A/A noise returns
to the maintainer. Two cells do; the scheduled full-history run rises in
every pair.

One diagnostic, not a record (`cell_heap41.R`, scratch): the scheduled
full-history run in a fresh process, two runs per build, with the R heap's
high-water mark reset before the timed call.

| Build | R heap high-water, MiB | In use after the run, MiB | Collections during the run | Process peak, MiB |
| --- | ---: | ---: | ---: | --- |
| B | 1107.5, 1107.5 | 79.2, 79.2 | 93, 93 | 1885 to 1946 over four runs |
| C | 1107.6, 1104.1 | 79.4, 79.4 | 87, 90 | 1934 to 2005 over four runs |

What it shows: the largest R heap at any collection and the heap in use
afterwards are equal on both builds, and C runs fewer collections. What it
does not show: which change moves the process peak, or why the diagnostic's
process peaks differ from the window's (B is about 100 MiB higher here than
in the window, and the difference between the builds is smaller and
noisier). The cause is not established. For scale, the same cell's baseline
peak was 1948.4 MiB before Cut 40, whose change lowered it by 137.4 MiB.

Maintainer disposition, 2026-12-13. Asked "Do you accept the memory rise and
keep Cut 41's changes, or do you want the cause tracked down first, or the
cut reverted?", the maintainer answered: "we'll keep cut41 since the core
RAM issue lies somewhere else". The batch is kept with the registered rise;
no numerical memory rule follows.

The "somewhere else" was measured the same day on C and is recorded with the
diagnostic-records seed
([probe output](../../../spikes/diagnostic_records/seed_v2_probe/check_results.txt)).
The scheduled full-history run's peak is reached inside the diagnostic
validation at publication: its decision-order query raises the peak by 408
MiB to 1,937 MiB, from a working set of 1,094 MiB before the validation. The
unscheduled run's peak, 5,777 MiB in that probe, is reached the same way.
That locates where the peak is set on C. It does not establish why C's peak
is higher than B's on the scheduled run.

## Profiles

Decision (10): one scheduled and one unscheduled profile per build, taken on
2026-12-13 with [the reading pass's script](../reading/profile_read.R) as the
reading pass used it. The scheduled profile is three runs, the unscheduled
one run; one sample is about 15.5 ms. B `0b2525b1`, C `131f0c71`. A Codex
review was running on the host, so these are sample decompositions and not
timing evidence. Counts below about ten samples are inside sampling noise.

| | Unscheduled, B | Unscheduled, C | Scheduled, B | Scheduled, C |
| --- | ---: | ---: | ---: | ---: |
| Profile samples | 2,248 | 2,112 | 2,630 | 2,520 |
| Wall per run, s | 34.86 | 32.75 | 13.59 | 13.01 |
| `ledgr_fold_envelope` | 1,750 | 1,640 | 1,274 | 1,177 |
| `provider$decision_view` | 130 | 68 | 233 | 157 |

The items for which the list gives a profile size, as inclusive samples:

| Item | Samples counted | Unscheduled, B | Unscheduled, C | Scheduled, B | Scheduled, C |
| --- | --- | ---: | ---: | ---: | ---: |
| A-02 | `all.equal` under `p3_plan` and `p5_commit` | 22 | 0 | 1 | 0 |
| A-14 | `ifelse` under the facts lookup (`prepared_facts` on B, `facts_at` on C) | 23 | 0 | 23 | 0 |
| A-20 | `lifetime_cursor$seek` | 14 | 1 | 24 | 5 |
| A-21 | `as.POSIXct` under the two provider views | 14 | 10 | 30 | 25 |
| A-04 | `which` under `p3_plan` | 5 | 10 | 3 | 2 |
| A-15 | dropped | | | | |

A-02, A-14 and A-20 fall to nothing or nearly. `ledgr_cash_reconciles`, which
replaces the two `all.equal()` calls, has 2 samples in the unscheduled
profile on C and none in the scheduled one. A-21's conversions fall by a few
samples, inside sampling noise. A-04 cannot be read from these profiles: the
unscheduled run has no scheduled skip, so its `which` samples are the
deciding pulses' own, and on the scheduled run the count is two or three
samples in about 2,500. The other items carry per-call estimates or no time
in the list and have no profile figure.

## Close review

[close_review_69.md](../../../../inst/design/ledgr_v0_2_3_spec_packet/close_review_69.md):
CHANGES_REQUIRED at `e72c9666` (independent clean-context Codex, Type 1,
brief drafted by Claude). Two findings, both in
`R/availability-provider-prepared.R`. Everything else was found clean,
including the timing record, which the review recomputed from the private
rows.

- F1 (A-21). For a cutoff of a class whose conversion to POSIXct answers
  differently on a second call, C's provider views answer differently from
  B's. The review built two such classes and called the views directly.
  **Overruled by the maintainer on 2026-12-13.** Every caller of the views
  is inside ledgr (the fold, the corporate-action valuation and the
  availability inspection of a stored run) and passes a plain POSIXct that
  ledgr made; the provider is not exported. Told that, the maintainer said
  "we have the rule to trust our internals"; asked "Should I put the removed speed-up back and reject that finding on the grounds that it is an internal hand-off?", the maintainer answered "I overrule it. we keep it and keep the timings". A-21 stays
  as implemented. The review's patch for F1 had been applied in `c3012ab2`
  and is reverted in `2fc398a0`.
- F2 (A-20). The debug check of a skipped cursor seek looked one step ahead
  from the current cursor; decision (3) prescribes a comparison with a scan
  from the cursor before the seek. Applied with the review's patch.
- Decision (9). The review changed a file under `R/` after the timing, so
  whether the record stands returned to the maintainer. Asked whether to
  measure again on the corrected build or keep the measurements with a
  note, the maintainer answered "no I am doing other stuff with the machine", and then "I overrule it. we keep it and keep the timings". The timing
  record stands. `2fc398a0` differs from the timed candidate C in the debug
  comparison and in one line that also runs with debug off,
  `if (.ledgr_debug) cur_before <- cur`, a test of a constant once per
  cursor seek.

Re-verification of `2fc398a0`, untimed (`chain41_c2.sh`): engine version and
store fingerprint equal on B, C and `2fc398a0`; stored outputs exact against
two runs of C on the six cells (191 of 195 columns on the runs, the rest the
named clocks); the provider probe's digest equal on B and on `2fc398a0` with
debug off and on; `tools/debug-comparison.R` identical (12 workloads, 57
outputs); the census check passes; the six cells each complete with debug
on. The review's reproducers on `2fc398a0`: the 64 ordinary provider cases
give B's digest, the two contrived cutoff classes answer as on C (F1,
overruled), and the planted cursor fault is refused with debug on (F2).

Round 2,
[close_review_69_round2.md](../../../../inst/design/ledgr_v0_2_3_spec_packet/close_review_69_round2.md):
PASS at `fe8d8db4`, no finding. It confirms F2 as written, the product
difference from C as those hunks only, and, asked independently, that it
found no caller outside ledgr's own code and no public route that carries an
unconverted user time to the provider's operations.

## Final verification

- Whole suite on `2fc398a0`, debug on and debug off: 631 tests, 8,224
  expectations each, none failed or skipped (886 and 862 s on the unpinned
  host; not timing evidence). The two expectations beyond the 8,222 above
  are Cut 42's.
- `R CMD build --no-build-vignettes` and `R CMD check --no-manual
  --no-build-vignettes` on `2fc398a0`, the final candidate with the NEWS
  line: both exit 0. The tests step passes 8,224 expectations, none failed,
  warned or skipped. Status is 2 warnings, both the absence of built
  vignettes that follows from the build option.
- `tools/run-advisory-lint.R --fail-on-findings=true` on the working tree
  of `2fc398a0`: 229 files, zero findings, blocking mode.
- Seven shapes over the touched lines: the change removes work that was
  computed and discarded or recomputed on every pulse (unread lookups and
  counters, the cursor scan when no boundary is passed, two conversions of
  the pulse time per view, a fill through `ifelse()`) and a full-row subset
  read for three columns. It adds no frame, accumulator, per-row or
  per-instrument loop, per-element formatting, JSON, pairwise validator or
  write into an environment-held vector. The cursor's remembered boundary is
  one number per cursor, recomputed in one vector pass after a re-seek or an
  advancing scan. The risk plan's loop is the existing loop over a plan's
  steps. The debug comparison's scan runs with debug on only.

## Identity and handoff

- Identity impact: none. Stored outputs, configuration and run identities,
  the store fingerprint and the feature-engine version are equal (above, and
  Cut 42's evidence from `81dee06b` through `131f0c71`). This cut changes no
  contract text. One NEWS line, whose two figures follow the timing record.
- WS3 owns the affected point-in-time peer cells before certification; this
  record is not a peer or public speed claim.
- The list's section 2 (A-08, A-23 to A-27, C-16, C-17, C-19, C-20, C-23)
  goes to the sweep-architecture RFC as input; its
  [index row](../../../../inst/design/rfc/README.md#sweep-architecture)
  names the list.
- The DuckDB failure is its own defect, recorded under Cut 42 and macro WS17.
- This is the last WS14 pass. The macro plan's next choice returns to the
  maintainer.

## Remaining options

Not taken by this cut and listed for the maintainer:

- The five items not done: A-12 and C-01 (suite tests call the interfaces
  they change), C-03 and A-15 (wrong as listed), C-18 (removes no work as
  the cut review requires it written).
- The list's section 3 (A-18, A-19, A-28, C-22), each of which needs a
  contract or amendment change. A-28, the complete context built on a
  scheduled skip, is the largest at about 0.45 s of the scheduled run.
- The cause of the peak working-set rise on the scheduled runs, which is
  not established.
- The diagnostic validation's memory at publication and at a first read,
  which WS17's seed now carries.

## Reproduction and data boundary

Scripts, logs and installed libraries are in the scratch folder
`C:/Users/maxth/ledgr-wt/quiet-shared/` (`chain41.sh`, `parity_all41.R`,
`fault41.R`, `provider_probe41.R`, `risk_probe41.R`, `repeat41.sh`,
`run-window41b.ps1`, `run-window41b-chain.ps1`, `aggregates41b.R`,
`cell_heap41.R`, `profiles41.sh`, `final41.sh`, `chain41_c2.sh`, with their logs; the
close review's reproducers are in its `reviews/` subfolder). Private
records stay outside the repository under the Sharadar experiments folder
`WS14-cut41-reading-removals-2` (and `WS14-cut41-reading-removals` for
protocol 1). This folder holds aggregates and function names only.

## Earlier windows under protocol 1

Protocol `cut41-reading-removals-1` produced an A/A record on `fb4b2113`
and no comparison. Five gate windows each lost one slot of the unscheduled
run to the DuckDB error above and were set aside whole under the
maintainer's dispositions; no timing was read from any of them. They are
preserved and unused. Cut 42 then put the setting on both builds and
registered the successor protocol.

| Gate window | Slots completed | Dead slot | Build of the dead slot |
| --- | ---: | ---: | --- |
| 1 | 107 | 108 | candidate |
| 2 | 58 | 59 | baseline |
| 3 | 35 | 36 | candidate |
| 4 | 34 | 35 | baseline |
| 5 | 131 | 132 | candidate |
