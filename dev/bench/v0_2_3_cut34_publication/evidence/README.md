# Cut 34: one store append per event batch (LDG-3330)

2026-12-08. Windows R 4.6.1 and DuckDB 2.0.1, debug off for every timing.
Baseline `5f90ad6a` (Cut 33 close), candidate `46cd0745`. The protocol is
[cut34-publication-1](../../timing/protocols/cut34-publication-1/protocol.md),
registered at `340ec3a8` before the product edit. Result: the keep rule
passed and the change is kept.

## What changed

On a durable run the terminal transfer made one `DBI::dbAppendTable()` on
`ledger_events` per alternation between a run of fills and accepted
corporate-action rows. The draining handler now stages both kinds in one
buffer and appends when the next block would pass the 65,536-row batch
bound, then once at the end. Event rows, their order, the one transaction
and every refusal are unchanged; no contract text changes.

## Combined batching, outside the suite

[check-appends.R](../check-appends.R) runs a public 8-day one-instrument
durable run with a dividend every day and a fill every pulse, and counts
`ledger_events` appends at the DBI boundary.

| Build | Appends | Rows | Check |
| --- | --- | --- | --- |
| baseline `5f90ad6a` | 11 | 12 | fails |
| candidate `46cd0745` | 1 | 12 | `CUT34_APPENDS_OK` |
| candidate with the per-run flush restored (scratch copy) | 6 | 12 | fails |

## Exact outputs

For each of the five protocol workloads, two baseline runs and one
candidate run were digested column by column. Runs: 13 surfaces, 195
columns, 191 exact; the four that differ are wall-clock columns that also
differ between the two baseline runs (`run_provenance/created_at_utc`,
`run_telemetry/elapsed_sec`, `run_telemetry/updated_at_utc`,
`runs/created_at_utc`). The surfaces include the stored `ledger_events`
rows in physical order. Sweeps: 34 columns, 32 exact; `t_engine` and
`t_results` are clocks. Stored event rows: 4,981 (full-history Sharadar),
477 (short window), 4,603 (dense).

## Timing

[Aggregates](aggregates.csv): twelve alternating fresh-process pairs per
cell, 120/120 slots successful in the same-build A/A window and in the
comparison window. The shared checker validated both records and
[check-pairs.R](../check-pairs.R) printed `CUT34_KEEP_RULE_PASS`. The host
used the registered High performance plan and the `0xFFFF` mask; the
original plan was restored after each window. Change is candidate minus
base at the paired median.

| Cell | Base median | A/A noise | Change | Saving | Pairs faster |
| --- | --- | --- | --- | --- | --- |
| `run_sharadar_long` | 25.61 s | 137.6 ms | -6,035.6 ms | 23.57% | 12/12 |
| `run_sharadar_short` | 10.74 s | 107.8 ms | -571.4 ms | 5.32% | 12/12 |
| `run_dense` | 1.74 s | 12.2 ms | -17.3 ms | 1.00% | 8/12 |
| `sweep_sharadar_short` | 10.83 s | 106.5 ms | -163.4 ms | 1.50% | 9/12 |
| `sweep_dense` | 2.19 s | 16.8 ms | +5.5 ms | -0.25% | 3/12 |

Keep rule: `run_sharadar_long` saves at least 10% and more than its A/A
noise; no other cell is slower by more than its A/A noise. Both hold. The
dense sweep's +5.5 ms is inside its 16.8 ms noise and is not a measured
slowdown or saving. One attempt per window; no pair was dropped or rerun.

## Peak working set (report-only)

Median process high-water working set after the timed call, MiB, base to
candidate in the comparison window: full-history run 1,827 to 1,850;
short-window run 1,542 to 1,700; dense run 442 to 413; Sharadar sweep
1,308 to 1,337; dense sweep 291 to 289.

The short-window run's increase is the one to note: candidate range
1,620-1,731 against base 1,518-1,667, while the two same-build arms of the
A/A window had medians 1,576 and 1,597. One unpaired diagnostic run per
build found the same R heap high-water mark (944 MiB) on both and a
process peak of 1,549 (base) against 1,646 MiB (candidate). The increase
is therefore outside the R heap; its cause was not established. These are
high-water counters that include the verified open, not incremental
allocations of the timed call.

## Publication bucket beside Cut 33's

One fresh full-history profile of the candidate, the same cell as Cut 33's
`sharadar_long` stage profile: same `profile.R`, strategy, parameters,
Balanced plan, mask and environment, on a disposable copy of the same
store. Fill and equity digests equal Cut 33's.

| Elapsed-stack estimate | Cut 33 (`e9baeb53`) | Cut 34 (`46cd0745`) |
| --- | --- | --- |
| Durable publication: append and commit | 7.26 s (467 samples) | 0.51 s (33 samples) |
| P1 marks and valuation | 7.92 s | 7.87 s |
| P1 action and settlement | 0.45 s | 0.65 s |
| Feature calculation and projection | 4.59 s | 4.62 s |
| History and fact preparation | 3.36 s | 3.28 s |
| Other store I/O | 1.40 s | 1.40 s |
| Profiled run | 29.86 s | 23.13 s |

One profile per build at about 15.5 ms per sample; the buckets are
descriptive, and the binding measurement is the paired record above.

## Final verification on `46cd0745`

- Whole suite against the installed candidate, fresh process each: debug
  off 625 tests, 8,098 expectations, none failed or skipped; debug on the
  same counts, none failed or skipped. The suite's files are unchanged
  from the baseline.
- `tools/debug-comparison.R`: identical, 11 workloads and 49 outputs,
  debug off against on.
- Package: `R CMD build --no-build-vignettes`, then
  `R CMD check --no-manual --no-build-vignettes`: no error and no note;
  the tests step passes (8,098, none failed, warned or skipped). Status is
  2 warnings, both the absence of built vignettes that follows from the
  build option (Quarto is not on this host's path); neither concerns the
  change.
- `tools/run-advisory-lint.R --source-commit=46cd0745
  --fail-on-findings=true`: 229 files, zero findings, blocking mode.
- Seven shapes over the touched lines: none present. Accepted rows and
  fill blocks are written by index range, one `setv` per column per block;
  the only loop is over the fixed event columns; the room check is one
  comparison per block; no frame is built per row, nothing is recomputed,
  and no validator or environment-held scalar write is added. `make_room`
  has two callers and `stage_event_rows` replaces two copies of one body.
  No mode branch, cache or compiled code.
- Refusals by inspection: the cumulative fill-only P5 limit check in
  `R/fold-loop.R` is untouched, with its class, message and position
  before commitment. The suite's durable cash-row case (three cash rows
  and two fills against room four), its memory-sink refusal and the
  batch-boundary case with its later-batch rollback pass unchanged.

## Identity, handoff and remaining options

Identity impact: none. No stored format, hash, schema, config or
execution-identity field changes, and stored rows are exact.

WS3 owns the affected durable-run peer cells on the admitted build before
certification; this record is not a peer or public speed claim.

Remaining options, owned by the
[WS14 checkpoint](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws14-performance-convergence-checkpoint)
and not cut here:

- **P1 marks and valuation.** Now the largest sampled cost of the
  full-history run (7.9 s). The existing R-side probes remain the
  candidate, not a compiled redesign.
- **History and candidate reuse.** Features 4.6 s and history and fact
  preparation 3.3 s, unchanged by this cut.
- **Remaining store I/O.** 1.4 s of other store I/O and 0.5 s of
  publication; the short-window run's peak working set above belongs with
  any further look at the durable sink.

The maintainer chooses whether another bounded WS14 pass follows.

## Reproduction and data boundary

Timing: the shared runner and checker under `dev/bench/timing/` from the
protocol's committed tree, then `check-pairs.R <attempt> <observations>
<A/A attempt>`. The append check: `Rscript check-appends.R` against an
installed build. Raw windows, per-slot sidecars, output digests, profile
stacks and the launchers are retained locally and privately; store paths,
vendor rows and stacks are not part of this record.
