# Cut 35: discarded per-pulse work in P1 valuation (LDG-3331)

2026-12-08 and 09. Windows R 4.6.1 and DuckDB 2.0.1, debug off for every
timing. Baseline `06cafefd` (Cut 34 close), candidate `36f6db98`. The
protocol is
[cut35-p1-valuation-1](../../timing/protocols/cut35-p1-valuation-1/protocol.md),
registered at `04fe9cec` before the product edit. Result: the keep rule
passed and the change is kept.

## What changed

Five sites on the P1 path computed a value that is fixed for the run, or
ran a set operation on an empty set, at every pulse. Each now uses a
cheaper spelling of the same value:

| Site | Before | After |
| --- | --- | --- |
| `advance()` in the valuation state | `as.POSIXct(..., origin = "1970-01-01")`, parsing the origin each pulse | `.POSIXct(..., tz = "UTC")` |
| `ledgr_marks_frozen()` | two `setdiff()` calls each pulse | `setdiff()` only when its first set is not empty |
| the prepared provider's `decision_view()` | `setdiff()` and the stable-ID sort each pulse | `held[!held %in% members]`, sorted only when there is one |
| the corporate-action plan's `has_disposition()` | `any()` over every row each pulse | the value computed when the plan is built |
| the plan's six per-pulse row lists | read by pulse name (`[[as.character(index)]]`) | one slot per pulse, read by position |

No value, order, record or refusal changes; no contract text changes. The
plan answers an index that is not a pulse position (zero, past the last
pulse, negative, `NA`, fractional) with no rows, as before.

## Same values at the five sites, outside the suite

[check-equivalence.R](../check-equivalence.R) calls the five sites in both
installed builds and compares every returned value, type, attribute, name
and refusal leaf by leaf:
`Rscript check-equivalence.R <repo root> <library A> <library B>`.

| Compared | Cases | Refusals | Differing | Result |
| --- | --- | --- | --- | --- |
| baseline product against candidate `36f6db98` | 1,970 | 7 | 0 | `CUT35_EQUIVALENCE_OK` |
| baseline product against the scratch probe build `00b6e6c1` | 1,970 | 7 | case sets differ | `CUT35_EQUIVALENCE_DIFFERS`, exit 1 |

The cases: `advance()` on axes of length zero, one and several with five
refusals; eight frozen-set transitions including empty operands; the
decision view of a membership provider and a fixed-basket provider on nine
position shapes (duplicate, `NA`, empty and unnamed names) at two times;
eight corporate-action plan walks (active and inactive dispositions, not
held, late starts, a carried opening, coinciding clocks, entitlement only)
with completed disposition postings and the clock-missing and
entitlement-missing refusals; and fifteen odd indices on four plans. The
probe build read the lists by bare position; every one of its differing
leaves is in the odd-index group (zero, negative, past the end, fractional),
and the candidate has none. The baseline library is `46cd0745`, whose `R/` and
`src/` are identical at `06cafefd`.

## Who calls the five sites

Read from the call sites at `36f6db98`:

- `advance()`: the fold's marks (`R/fold-marks.R`), run finalisation
  (`R/run-finalize.R`), the availability result readers
  (`R/availability-results.R`) and the one-pulse frozen-holdings helper
  (`R/availability-economics.R`). Each passes a character axis of any
  length, zero included.
- `ledgr_marks_frozen()`: one caller, the fold loop. `before` is the run's
  frozen set: `character()` or a carried opening's set at the start, then
  the previous call's `now`. The two differences are read only when not
  empty.
- `decision_view()`: the fold's marks, the result readers and the same
  helper, each with a named position vector.
- `has_disposition()`: the fold's disposition step and the plan's own
  `event_kinds()`.
- The six row lists: read only inside the plan, from `check_clocks()`,
  `post()`, `post_disposition()`, `check_quantity_effects()` and
  `bind_boundary()`. The fold calls them with its pulse position `i`
  (`seq_len(n_pulse)`), `i + 1L` only while `i < n_pulse`, and `1L` only
  when there is a pulse. The plan is built in three places (run, sweep,
  walk-forward) and read by the one fold. No caller passes an index that
  is not a pulse position; the no-row answer for one is kept anyway.

## Exact outputs

For each of the five protocol workloads, two baseline runs and one
candidate run were digested column by column, with Cut 34's method. Runs:
13 surfaces, 195 columns, 191 exact; the four that differ are wall-clock
columns that also differ between the two baseline runs
(`run_provenance/created_at_utc`, `run_telemetry/elapsed_sec`,
`run_telemetry/updated_at_utc`, `runs/created_at_utc`). The surfaces
include the stored `ledger_events` rows in physical order, fills, equity,
completion, diagnostics and the run's configuration. Sweeps: 34 columns;
the Sharadar sweep has 32 exact (`t_engine` and `t_results` are clocks)
and the dense sweep 33 (`t_engine`); each excluded column also differs
between the two baseline runs. Stored
event rows: 4,981 (full-history Sharadar), 477 (short window), 4,603
(dense). `ledgr_feature_engine_version()` is equal on both builds.

## Timing

[Aggregates](aggregates.csv): twelve alternating fresh-process pairs per
cell, 120/120 slots successful in the same-build A/A window and in the
comparison window. The shared checker validated both records and
[check-pairs.R](../check-pairs.R) printed `CUT35_KEEP_RULE_PASS`. The host
used the registered High performance plan and the `0xFFFF` mask; the
original plan was restored after each window. Change is candidate minus
base at the paired median.

| Cell | Base median | Candidate median | A/A noise | Change | Saving | Pairs faster |
| --- | --- | --- | --- | --- | --- | --- |
| `run_sharadar_long` | 19.59 s | 17.65 s | 57.1 ms | -1,946.8 ms | 9.97% | 12/12 |
| `run_sharadar_short` | 10.21 s | 9.94 s | 141.2 ms | -239.0 ms | 2.33% | 11/12 |
| `run_dense` | 1.72 s | 1.74 s | 12.6 ms | +12.4 ms | -0.72% | 5/12 |
| `sweep_sharadar_short` | 10.84 s | 10.33 s | 103.1 ms | -486.1 ms | 4.47% | 12/12 |
| `sweep_dense` | 2.22 s | 2.20 s | 11.1 ms | -6.9 ms | 0.31% | 7/12 |

Keep rule: `run_sharadar_long` saves at least 5% and more than its A/A
noise; no other cell is slower by more than its A/A noise. Both hold. The
dense run's +12.4 ms is inside its 12.6 ms noise by 0.2 ms: not a measured
slowdown under the rule, and a thin margin. In the same-build A/A window
that cell's two arms differed by 12.3 ms at the median in the other
direction. One attempt per window; no pair was dropped or rerun.

## Peak working set (report-only)

Median process high-water working set after the timed call, MiB, base to
candidate in the comparison window: full-history run 1,852 to 1,852;
short-window run 1,703 to 1,658; dense run 421 to 415; Sharadar sweep
1,327 to 1,295; dense sweep 289 to 290.

On the short-window run the two arms of the same-build A/A window had
medians 1,622 and 1,694, and the per-slot range in the comparison window
is 1,602-1,757 (base) and 1,515-1,694 (candidate). The counter moves by
that much between runs of one build, so Cut 34's carried-forward rise on
this cell (1,542 to 1,700) is not separable from it here; its cause is
still not established.

## P1 beside Cut 34's profile

One fresh full-history profile of the candidate, the same cell as Cut 34's:
same `profile.R`, strategy, parameters, Balanced plan, mask and
environment, on a disposable copy of the same store. Fill and equity
digests equal Cut 34's.

| Elapsed-stack estimate | Cut 34 (`46cd0745`) | Cut 35 (`36f6db98`) |
| --- | --- | --- |
| P1 (`p1_value`) | 8.52 s (548 samples) | 6.05 s (390 samples) |
| of which `ledgr_marks_pulse` | 5.25 s | 3.94 s |
| of which the provider's decision view | 2.44 s | 2.03 s |
| of which advancing the valuation state | 1.88 s | 1.27 s |
| of which `ledgr_facts_post` | 1.38 s | 1.12 s |
| of which `ledgr_facts_dispose` | 0.62 s | 0.34 s |
| Feature calculation and projection | 4.62 s | 4.67 s |
| History and fact preparation | 3.28 s | 3.37 s |
| Other store I/O | 1.40 s | 1.30 s |
| Durable publication | 0.51 s | 0.53 s |
| Profiled run | 23.13 s | 20.55 s |

One profile per build at about 15.5 ms per sample; the buckets are
descriptive, and the binding measurement is the paired record above. The
profile runs `n = 8` at investment fraction 0.60 on Balanced; the timing
cells run `n = 10` at 0.95 on High performance.

## Final verification on `36f6db98`

- Whole suite against the installed candidate, fresh process each: debug
  off 625 tests, 8,098 expectations, none failed or skipped; debug on the
  same counts, none failed or skipped. The suite's files are unchanged
  from the baseline.
- `tools/debug-comparison.R`: identical, 11 workloads and 49 outputs,
  debug off against on.
- Package, at `c2d561ad` (the same `R/`): `R CMD build
  --no-build-vignettes`, then `R CMD check --no-manual
  --no-build-vignettes`: no error and no note; the tests step passes
  (8,098, none failed, warned or skipped). Status is 2 warnings, both the
  absence of built vignettes that follows from the build option (Quarto is
  not on this host's path); neither concerns the change.
- `tools/run-advisory-lint.R --source-commit=c2d561ad
  --fail-on-findings=true`: 229 files, zero findings, blocking mode.
- Seven shapes over the touched lines: the change removes five instances
  of shape 5 (work recomputed on every call or computed and discarded) and
  adds none of the seven. The six row lists are built once at plan build
  by one `split()` each into a locally owned list; no loop, frame,
  environment-held scalar write or validator is added. `by_pulse()` and
  `rows_at()` have six callers each. No mode branch or compiled code; the
  one stored value (`any_disposition`) is fixed when the plan is built;
  one implementation at each shared site.
- Refusals by inspection and by the equivalence check: the clock-missing
  and entitlement-missing refusals and the valuation state's five input
  refusals keep their class and message; no refusal
  is added for an index that is not a pulse position.
- Disposition eligibility is assigned once when the plan is built and not
  reassigned, so the precomputed flag equals the old per-call `any()`,
  `NA` included.

## Identity, handoff and remaining options

Identity impact: none. No stored format, hash, schema, config or
execution-identity field changes, stored rows are exact, and the
feature-engine version is unchanged.

WS3 owns the affected peer cells on the admitted build before
certification; this record is not a peer or public speed claim.

Remaining options, owned by the
[WS14 checkpoint](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws14-performance-convergence-checkpoint)
and not cut here:

- **Feature calculation and history preparation.** 4.7 s and 3.4 s of the
  profiled full-history run, unchanged by Cuts 34 and 35 and paid by the
  short-window run as well. The maintainer has named this the next
  candidate; it needs a probe before any cut.
- **The provider's coded view.** The candidate profile attributes 2.03 s
  to the decision view and 0.40 s to the carrier's provider view, together
  157 of 390 P1 samples (40.3%). These inclusive function costs do not
  isolate the codes-to-labels round trip or measure a redesign's saving.
  The coded-view redesign remains an uncut option requiring a probe.
- **Remaining store I/O.** 1.3 s of other store I/O and 0.5 s of
  publication.

## Reproduction and data boundary

Timing: the shared runner and checker under `dev/bench/timing/` from the
protocol's committed tree, then `check-pairs.R <attempt> <observations>
<A/A attempt>`. The equivalence check: `Rscript check-equivalence.R <repo
root> <library A> <library B>` against two installed builds. Raw windows,
per-slot sidecars, output digests, profile stacks and the launchers are
retained locally and privately; store paths, vendor rows and stacks are
not part of this record.
