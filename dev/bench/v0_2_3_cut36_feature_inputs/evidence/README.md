# Cut 36: unread and repeated work in feature input preparation (LDG-3332)

2026-12-09 and 10. Windows R 4.6.1 and DuckDB 2.0.1, debug off for every
timing. Baseline `4a4655cc` (Cut 37 close), candidate `f147b19b`. The
protocol is
[cut36-feature-inputs-1](../../timing/protocols/cut36-feature-inputs-1/protocol.md),
registered at `8e3cd992` before the product edit. Result: the numerical timing keep rule
passed and the change is kept. The registered peak working set increases
exceed the probe's on two cells; the maintainer kept the change with them
on 2026-12-10.

## What changed

Two sites in `R/`, 7 lines added and 19 removed, nothing else under `R/` or
`src/` (`git diff --stat 4a4655cc f147b19b -- R/ src/`: two files):

| Site | Before | After |
| --- | --- | --- |
| `ledgr_history_segments_materialize()` (`R/history-substrate.R`) | allocated, filled and checked three integer planes (state, winner, reason) and returned three text planes | allocates, fills and checks the state plane and returns `list(state = )` |
| `ledgr_history_input_carry_calculation()` (`R/history-treatment.R`) | built `source` and `last_barrier` with `ifelse(flag, seq_len(n), NA_integer_)` | `replace(seq_len(n), !flag, NA_integer_)` |

The row selection, its order, the overwrite rule, the `n == 0` and
`any(barrier)` guards and the segment-missing refusal are as they were. No
value, order, record or refusal changes; no contract text changes; no test
changes. The feature-engine version changes, because both helpers are on
its bound list.

## Who calls the two sites

Read from the call sites at `f147b19b`:

- `ledgr_history_segments_materialize()` has one caller,
  `ledgr_history_substrate_fact_plane()`, which has two:
  `ledgr_history_substrate_expected_at()` (reads `$state`) and
  `ledgr_history_substrate_terminal_planes()` (reads `$state`). Those serve
  feature inputs (`R/history-features.R`), the history-read masks
  (`R/history-frame.R`) and the treated-field read
  (`R/history-treatment.R`). No R, test, tool or dev file reads a winner or
  reason plane from this function; the segments' winner and reason codes
  are read through `ledgr_history_segments_query()`.
- `ledgr_history_input_carry_calculation()` has two callers: feature inputs
  (one call per price field and instrument, over the whole prefix) and
  `ledgr_history_input_carry()`, which manifests the carry evidence for
  output carry. Both pass a numeric vector and two logical masks of its
  length; the function refuses misaligned or `NA` masks before the edited
  lines.

The three planes were assigned under one mask from codes that are never
`NA`, so the state plane is `NA` exactly where any plane was and the
refusal's condition is unchanged.

## Same values at the two sites, outside the suite

[check-equivalence.R](../check-equivalence.R) runs the same cases on two
installed builds, each in a fresh process, and compares every returned
value, type, attribute, name and order and every refusal's class and
message: `Rscript check-equivalence.R <repo root> <library A> <library B>`.
It exits 1 on any difference.

| Compared with the baseline | Cases | Refusals | Differing | Result |
| --- | --- | --- | --- | --- |
| candidate `f147b19b` | 28,484 | 52 (24 segment-missing) | 0 | `CUT36_EQUIVALENCE_OK` |
| scratch fault, state plane | 28,484 | 52 | 72 | `CUT36_EQUIVALENCE_DIFFERS`, exit 1 |
| scratch fault, carry source | 28,484 | 52 | 11,164 | `CUT36_EQUIVALENCE_DIFFERS`, exit 1 |
| scratch fault, terminal barrier | 28,484 | 52 | 10,807 | `CUT36_EQUIVALENCE_DIFFERS`, exit 1 |
| scratch build, neutral edit | 28,484 | 52 | 0 | `CUT36_EQUIVALENCE_OK` |

The cases: the carry calculation and its evidence on every
observed/expected/terminal mask up to length four, with and without a carry
limit, and on attributed, named, matrix, all-missing, zero-length, `NA` and
misaligned inputs; the state plane on empty fact families, after a
serialization round trip, on empty and partial observation ranges, and its
refusal when a requested observation is not covered (class and message
compared); and, on every substrate of the feature-path corpus at two
knowledge cutoffs, the expected and terminal planes, the history-read
masks, the treated-field read of each field and the feature inputs of each
instrument. The fact reader's list is compared by its state plane, since
the other two planes are what the cut removes.

## The feature-path harness

On [dev/feature_parity](../../../feature_parity/README.md) as Cut 37 left
it, against the pin `d5b3a151`; commands in
[its evidence folder](../../../feature_parity/evidence/ldg3332/COMMANDS.md).

| Build | `check.R` against the pin | Observations |
| --- | --- | --- |
| baseline `4a4655cc` | `CHECK PASS`, 694 cases, 52 declared | 12,051 |
| candidate `f147b19b` | `CHECK PASS`, 694 cases, 52 declared | 12,051, byte-identical to the baseline's |
| scratch fault, state plane | `CHECK FAIL`, 26 signals | 12,046 |
| scratch fault, carry source | `CHECK FAIL`, 25 signals | 12,071 |
| scratch fault, terminal barrier | `CHECK PASS` | 12,051 |
| scratch build, neutral edit | `CHECK PASS` | 12,051 |

The scratch builds are the candidate with one wrong line each, installed
from an archive and never committed (`fault_install36.R` in that folder).
The state fault keeps the first-known segment where a later-known one
should overwrite it. The carry-source fault builds `source` from every
expected cell, so a missing cell is its own source.

Two of the four scratch builds are not the faults the ticket asks for, and
are recorded as such:

- **Neutral edit.** The first carry fault tried built `source` from every
  observed cell. It changes no value: an observed cell that is not
  admissible is itself a barrier, so the crossed-barrier rule clears the
  same sources. Both checks correctly report no difference.
- **Terminal barrier.** `last_barrier` ignoring the terminal barrier
  changes the calculation on 10,807 direct cases, all in the two groups
  that call the carry functions on synthetic masks. None of the cases that
  go through a real caller differs, the harness passes, and the whole suite
  passes (625 tests, 8,098 expectations, none failed, debug off). Reading
  the callers: a terminal is asserted by a known-inactive lifetime row, so
  the column where it starts is already a barrier through the not-expected
  rule. This is a reading and a zero count on the corpus, not a proof that
  no input reaches it. The suite's terminal-barrier case calls the matrix
  form of the carry rule only; the per-series form has no terminal-barrier
  case. Nothing was added to the suite or the corpus under this cut; the
  finding is returned to the maintainer.

## Identity record and census

- `identity.R` on both builds and `identity_check.R --mode=changed-engine`:
  `IDENTITY CHECK PASS`, 155 identities equal. The feature-engine version
  is `9eb0d600e34f43be6ed410d0618185894713198d7c699bf62368c6e53f96f7d0` on
  the baseline and
  `09e335e59a218b215b9f0043e67a5e11d3aee0d07e9332fa276929d46475bdf9` on the
  candidate.
- The baseline's precompute is refused on the candidate with
  `ledgr_precomputed_engine_mismatch` before any strategy call (0 calls).
  The baseline's store stays readable on the candidate (run with 30 equity
  rows, one saved sweep), and that saved sweep keeps its stored marker
  `9eb0d600`.
- Recorded separately: a sweep saved by the candidate and read back from
  its store carries `09e335e5`, and a precompute built by the candidate is
  accepted by the candidate (no refusal; its table equals a fresh one).
- `census.R` on the candidate with `census.csv` unchanged:
  `CENSUS CHECK PASS`, 323 reachable helpers, 162 bound by the engine
  version, none added, removed or rebound.

## Exact outputs

For each of the five protocol workloads, two baseline runs and one
candidate run were digested column by column, with Cut 34's method:
`CUT36_PARITY_ALL_OK`. Runs: 13 surfaces, 195 columns, 191 exact; the four
that differ are wall-clock columns that also differ between the two
baseline runs (`run_provenance/created_at_utc`, `run_telemetry/elapsed_sec`,
`run_telemetry/updated_at_utc`, `runs/created_at_utc`). The surfaces include
the stored `ledger_events` rows in physical order, fills, equity,
completion, diagnostics and the run's configuration. Sweeps: 34 columns;
the Sharadar sweep has 32 exact (`t_engine` and `t_results` are clocks) and
the dense sweep 33 (`t_engine`). The dense sweep's `t_results` is also a
clock; it happened to agree in all three runs, so the method compared it
and it is named here as a clock that agreed, not as a result column.
`tools/debug-comparison.R` on the candidate:
`DEBUG_COMPARISON_IDENTICAL`, 11 workloads and 49 outputs, debug off
against on.

## Timing

[Aggregates](aggregates.csv): twelve alternating fresh-process pairs per
cell, 120/120 slots successful in the same-build A/A window and in the
comparison window. The shared checker validated both records and
[check-pairs.R](../check-pairs.R) printed `CUT36_KEEP_RULE_PASS`. The host
used the registered High performance plan and the `0xFFFF` mask; the
original plan was restored after each window. Change is candidate minus
base at the paired median.

| Cell | Base median | Candidate median | A/A noise | Change | Saving | Pairs faster |
| --- | --- | --- | --- | --- | --- | --- |
| `run_sharadar_long` | 17.95 s | 16.95 s | 128.0 ms | -976.2 ms | 5.42% | 12/12 |
| `run_sharadar_short` | 10.06 s | 9.10 s | 53.8 ms | -943.7 ms | 9.40% | 12/12 |
| `run_dense` | 1.75 s | 1.74 s | 10.5 ms | -4.3 ms | 0.24% | 8/12 |
| `sweep_sharadar_short` | 10.58 s | 9.49 s | 72.3 ms | -1,128.5 ms | 10.54% | 12/12 |
| `sweep_dense` | 2.23 s | 2.24 s | 30.1 ms | -8.5 ms | 0.38% | 9/12 |

Keep rule: `run_sharadar_short` saves at least 5% and more than its A/A
noise; no other cell is slower by more than its A/A noise. Both hold. The
dense cells do not move: this is a point-in-time saving. On `sweep_dense`
the candidate's unpaired median is 5 ms above the base's while the paired
median change is -8.5 ms; both are inside the cell's 30 ms noise.

One attempt per window, no pair dropped or rerun, with one event before
the record: the first A/A window was stopped by the maintainer after 11 of
120 slots because other R timing runs were on the host, and restarted from
slot 1 on a free host. The stopped slots are kept aside and are not part of
either record. The comparison window started behind a guard that waited for
five minutes with no R process on the host.

## Peak working set (report-only)

Median process high-water working set after the timed call, MiB, base to
candidate in the comparison window:

| Cell | Base | Candidate | Rise | Probe (base to candidate) |
| --- | --- | --- | --- | --- |
| `run_sharadar_long` | 1,856 | 1,970 | +115 | 1,852 to 1,973 (+121) |
| `run_sharadar_short` | 1,516 | 1,770 | +254 | 1,562 to 1,780 (+218) |
| `sweep_sharadar_short` | 1,260 | 1,370 | +110 | 1,285 to 1,371 (+86) |
| `run_dense` | 432 | 419 | -12 | not reported |
| `sweep_dense` | 291 | 295 | +5 | not reported |

The candidate's medians are within 10 MiB of the probe's on all three
Sharadar cells. The rise is larger than the probe's on the short-window run
(+254 against +218) and the sweep (+110 against +86) because the base
medians are lower in this window: the same build's short-window median was
1,585 and 1,570 in the two arms of the A/A window, 1,562 in the probe and
1,516 here. The median of the per-pair differences is +197 on the
short-window run and +103 on the sweep. The registered
increases exceed the probe's on the short-window run and sweep, so they
are outside the 2026-12-09 acceptance of a rise repeating the probe and
were returned to the maintainer. Maintainer disposition 2026-12-10
("keep it, go ahead with the close"): the change is kept with the
registered increases. No numerical memory rule follows from this.

One stage-marked diagnostic run of the short-window workload per build
(not a record):

| | Baseline `4a4655cc` | Candidate `f147b19b` |
| --- | --- | --- |
| R heap high-water during the run | 950 MiB | 950 MiB |
| Working set entering the fold | 1,154 MiB | 1,145 MiB |
| Process peak entering the fold | 1,557 MiB | 1,568 MiB |
| Process peak leaving the fold | 1,559 MiB | 1,779 MiB |
| Garbage collections during the run | 62 | 57 |

The higher peak is reached inside the fold with the same R heap high-water
and five fewer collections. That fits later collection after less
allocation, not more live memory. It is not proven, and its cause is not
established. No `gc()` call or other memory workaround is added.

Before the disposition the maintainer also saw two further scratch
variants of the same diagnostic (not a record, not in the repository; the
product code is the same in every row):

| Diagnostic script | Baseline peak | Candidate peak |
| --- | --- | --- |
| As above | 1,559 MiB | 1,779 MiB |
| One `gc()` on entering the fold | 1,665 MiB | 1,729 MiB |
| One finalizer registered before the run, stage marks on stderr; two runs | 1,620 and 1,632 MiB | 1,621 and 1,627 MiB |

In the four runs of the last row the largest reported vector heap usage
after a collection was 591.7 MiB on the baseline and 603.8 MiB on the
candidate. The largest collection-trigger estimates from gcinfo's rounded
percentages were about 823 MiB on both builds; the triggers were not logged
directly. Each build's two runs printed the same collection sequence and
still differed in process peak by 12 MiB on the baseline and 6 MiB on the
candidate. Across the three scripts the baseline's peak spans 1,559 to 1,665
MiB and the candidate's 1,621 to 1,779 MiB on unchanged product code. Under
the third script the observed ranges overlap: 1,620 to 1,632 MiB and 1,621
to 1,627 MiB. Memory outside R's heap was not measured, and the cause is not
established.

## The short-window profile beside the probe's

One profile per build of the short-window run: the timing cell's strategy,
parameters and feature, on the Balanced plan with the `0xFFFF` mask, on a
disposable copy of the same store. The probe's profile is of `36f6db98`,
whose `R/` and `src/` are identical at the baseline; the baseline was
profiled again on the day of the candidate's.

| Elapsed-stack estimate | Probe profile (`36f6db98`, 12-09) | Baseline (`4a4655cc`, 12-10) | Candidate (`f147b19b`, 12-10) |
| --- | --- | --- | --- |
| Feature calculation (`ledgr_history_compute_feature_series`) | 4.69 s | 4.21 s | 3.45 s |
| of which feature inputs | 2.72 s | 2.51 s | 1.52 s |
| of which the carry calculation | 0.78 s | 0.64 s | 0.43 s |
| of which feature calculation proper | 1.41 s | 1.15 s | 1.43 s |
| The fact reader, all callers | 1.82 s | 1.75 s | 0.73 s |
| The history-read masks inside the fold, which call the fact reader | 0.78 s | 0.70 s | 0.40 s |
| History and bar preparation (`ledgr_history_substrate_for_experiment`) | 3.31 s | 2.95 s | 2.90 s |
| The fold (`ledgr_execute_fold`) | 2.45 s | 2.13 s | 1.86 s |
| Profiled run | 11.61 s | 10.37 s | 9.28 s |

One profile per build at about 15.5 ms per sample; the buckets are
descriptive, and the binding measurement is the paired record above. The
probe profile ran about a second slower than the baseline's profile of the
same code a day later, so differences of a few tenths between columns are
not findings.

## Final verification on `f147b19b`

- Whole suite against the installed candidate, fresh process each: debug
  off 625 tests, 8,098 expectations, none failed or skipped; debug on the
  same counts, none failed or skipped. The suite's files are unchanged
  from the baseline.
- `tools/debug-comparison.R`: identical, 11 workloads and 49 outputs,
  debug off against on.
- Package, at `f147b19b`: `R CMD build --no-build-vignettes`, then
  `R CMD check --no-manual --no-build-vignettes`: no error and no note; the
  tests step passes (8,098, none failed, warned or skipped). Status is 2
  warnings, both the absence of built vignettes that follows from the
  build option (Quarto is not on this host's path); neither concerns the
  change.
- `tools/run-advisory-lint.R --source-commit=f147b19b
  --fail-on-findings=true`: 229 files, zero findings, blocking mode.
- Seven shapes over the touched lines: the change removes one instance of
  shape 5 (work computed and discarded: two integer planes filled and two
  text planes built on every call of the fact reader, read by no caller)
  and replaces two `ifelse()` calls with index assignment, the cheaper
  spelling of the same vectors. It adds none of the seven. The fact
  reader's loop over the requested instruments and their segment rows is
  as it was, one assignment shorter per segment; no loop, frame,
  environment-held write or validator is added. No mode branch, cache or
  compiled code; one implementation at each shared site.
- Refusals by inspection and by the equivalence check: the segment-missing
  refusal keeps its class, message and condition (24 refusing cases equal
  on both builds), and the carry calculation's misaligned-mask refusal sits
  before the edited lines.

## Identity, handoff and remaining options

Identity impact: the feature-engine version only. Precomputed feature
objects built before the change refuse with
`ledgr_precomputed_engine_mismatch` and must be rebuilt, and a newly saved
sweep records the new value in its metadata. No snapshot identity, run
configuration identity, store format (128), stored run output or sweep
result value changes. One NEWS line carries the speed and the
engine-version change together.

WS3 owns the affected point-in-time peer cells on the admitted build before
certification; this record is not a peer or public speed claim.

Remaining options, owned by the
[WS14 checkpoint](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws14-performance-convergence-checkpoint)
and not cut here. Seconds are from the candidate's short-window profile
(9.28 s):

- **Feature inputs, 1.52 s.** The expected and terminal planes are still
  resolved one instrument at a time over the whole prefix (0.84 s), and the
  carry calculation runs once per price field and instrument (0.43 s).
- **Feature calculation proper, 1.43 s.** Field admission, run detection
  and segment output.
- **Bar preparation, 1.77 s.** 0.93 s is the bar query inside DuckDB; the
  rest builds the bar planes. One scratch replay of the run's eight bar
  queries with and without their `ORDER BY` (a probe, not a record) took
  1.31 s either way and hydrated identical planes, so the ordering is not
  the cost.
- **Reading diagnostics back after the run, 0.53 s,** and 0.36 s writing
  the diagnostic summary inside publication.
- **P1 valuation inside the fold, 0.62 s,** and the provider's coded view.
- **Starting the calculation later than the data start, or bounding it by
  a feature's lookback.** Needs an RFC: the execution-window contract fixes
  one history start.

## Reproduction and data boundary

Timing: the shared runner and checker under `dev/bench/timing/` from the
protocol's committed tree, then `check-pairs.R <attempt> <observations>
<A/A attempt>`. The equivalence check: `Rscript check-equivalence.R <repo
root> <library A> <library B>` against two installed builds. Raw windows,
per-slot sidecars, output digests, profile stacks, the stopped A/A slots
and the launchers are retained locally and privately; store paths, vendor
rows and stacks are not part of this record.
