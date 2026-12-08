# Cut 33 final reprofile and verification

Final executable candidate: `e9baeb53d913d8ebde1b9e41f57ced7c7c3f3dcc`.
Admitted rule-5-only comparison: `6f8e7012da12b10bc2489b646e5b22875365996e`.
The candidate was archived and installed, not loaded from a checkout. Only
the three metadata/feature files differ in product code between the two.

## Correctness

- Windows R 4.6.1 built the exact archive; `R CMD check --no-manual
  --no-build-vignettes --ignore-vignettes` ended `Status: OK`. The 77-file
  ordinary suite ran with debug on: 8,098 passes, zero failures, warnings
  or skips. This check excludes the manual and vignettes.
- `tools/debug-comparison.R`: 11 workloads, 49 outputs identical with
  debug off and on, using the same installed candidate.
- The installed arms matched 21 compared surfaces per family, including
  the snapshot root, run and fold-test config hashes, explicit run ID,
  generated walk-forward session and test-run IDs, fills, equity,
  returns, trades, ledger, availability, retained sweep outputs and
  candidate provenance. The two stores for each family are disposable
  copies of the same sealed rule-5 input. We verify the generated
  **unsaved** sweep ID against its own retained rows before excluding
  it; elapsed telemetry and selection wall timestamp are not economic
  evidence. The run IDs, config hashes and session IDs are not stripped.
  The first dense probe did not select a test run; the second matched
  everything except the unsaved-sweep ID. Neither is used as a passing
  record. The final witness demands an actual completed test run.
- The query witness still gives one checked header read and no count
  queries, versus two reads and four count queries before LDG-3329.
  The seven-shape walk found no new scale-growing R operation: the
  one-row read and scalar parse are per preparation call, not per row,
  pulse or candidate. No growing accumulator, per-row frames, pairwise
  validation, environment-held vector writes, full-axis pulse work or
  extra candidate-invariant setup was introduced. Public count SQL and
  the proof boundary stay unchanged.

## Dense reprofile

Installed, debug off, Balanced power plan, P-core affinity `0xFFFF`,
one BLAS/OpenMP thread. The daily shape is 100 instruments by 756
sessions; the minute-shaped control is 20 by 7,200 (seed 420). Each
shape repeated the baseline's five plain/profiled pairs of one-candidate
public sweeps: ten identical outcome digests per shape. The plain median
was 0.93 s daily and 1.17 s minute-shaped. Sampled daily time was spread
over signal/rank/weights (0.17 s), targeting (0.15 s), context (0.13 s)
and apply/fill (0.11 s); context led on the minute-shaped control
(0.32 s), followed by other fold work (0.22 s). These are approximate
elapsed-stack allocations, not direct phase clocks or a paired
comparison to rule 4.

The dense durable companion (the 10-bar parity strategy) clocked cold
open 0.14 s, verified run 1.90 s, serial three-candidate sweep 2.94 s and
the deliberately broad six-table result/identity read 1.33 s. Its
phase-end process high-water grew from 224 MiB at open to 402 MiB after
the run and 497 MiB after result reads; those are not incremental peaks.

## Sharadar reprofile

Use the 5,481,906-bar rule-5 point-in-time benchmark input, same
installed environment and separate disposable private copies. Preserve
the original input's length and UTC mtime. The 2024-2026 monthly
momentum profile cold-opened in 3.73 s, ran in 13.00 s after that open,
and in 12.24 s with the same verified handle; fills and equity matched.
The verified min-variance cross-check ran in 20.23 s. The separate
full-history companion cold-opened in 3.66 s and ran in 29.86 s.

Estimated warm short-window costs: 4.85 s features, 2.94 s history/fact
preparation, 1.04 s valuation/settlement and 0.90 s append/commit.
On the full history, valuation/settlement (8.37 s) and publication
(7.26 s) grow; features (4.59 s) and history/facts (3.36 s) barely move.
These are elapsed-stack estimates. The rule-5 DBI hash bucket includes
SQL ordering, encoding and hashing; it is not just retrieval.

## Sweep parent and workers

Separate installed 24-candidate implicit sweeps used the original
baseline recipe and scope. All candidates completed. Within each shape,
one- and two-worker output digests match. Both workers were observed in
each two-worker cell; the sampler detected no new unrelated R process.
Cold verification is excluded from sweep wall.

| Shape | Workers | Cold open (s) | Sweep (s) | Parent history (s) | Worker setup / stage (s) | Dispatch wall (s) | Candidate engine sum (s) | Parent / tree private peak (MiB) | Worker working-set peaks (MiB) |
| --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | --- |
| Dense daily | 1 | 0.43 | 17.52 | 0.11 | 0 / n/a | n/a | 16.98 | 325 / 325 | n/a |
| Dense daily | 2 | 0.42 | 9.86 | 0.13 | 0.46 / 0.00 | 8.73 | 17.23 | 256 / 778 | 261, 277 |
| Dense minute-shaped | 1 | 0.44 | 18.83 | 0.18 | 0 / n/a | n/a | 18.10 | 283 / 283 | n/a |
| Dense minute-shaped | 2 | 0.45 | 10.72 | 0.17 | 0.47 / 0.02 | 9.39 | 18.38 | 253 / 687 | 221, 221 |
| Sharadar | 1 | 4.16 | 39.14 | 3.22 | 0 / n/a | n/a | 29.48 | 1,654 / 1,654 | n/a |
| Sharadar | 2 | 3.91 | 30.71 | 3.34 | 0.49 / 1.06 | 20.46 | 37.13 | 2,450 / 4,232 | 1,092, 1,058 |

Tree private is the sampled simultaneous peak, not a sum of process
peaks. Worker working sets and private bytes are different metrics.
Dispatch wall includes candidate execution; the candidate engine sum
is not parallel wall. These single observations diagnose where time
and memory go; they do not choose a worker count or prove a speedup.

## Metadata phase and final warm comparison

Three alternating installed pairs per fixture measured the same
metadata preparation function, ten reads inside a verified held
connection per arm. Median per read: dense 35 to 11 ms, Sharadar 50
to 13 ms, with identical returned values. The one-call saving is small
relative to the full warm lifecycle. This repeated-read probe is not
an end-to-end timing gate.

The final installed end-to-end rerun checked the same four registered
warm cells, 12 alternating pairs per cell (96/96 slots, no retries;
16 DuckDB threads throughout). It used the earlier valid same-build
A/A record on the identical base, workload inputs and registered High
performance plan. Median wall values below are per arm, and signed
time changes and percentage savings are medians computed within pairs.

| Warm cell | Base median (s) | Final median (s) | Paired change (ms; positive is slower) | Paired saving | A/A noise (ms) | Base / final peak working set (MiB) |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Dense run | 1.728 | 1.724 | -0.7 | 0.04% | 26.5 | 447.5 / 439.4 |
| Dense sweep | 2.232 | 2.211 | -15.8 | 0.71% | 10.4 | 295.4 / 294.8 |
| Sharadar run | 10.188 | 10.710 | +491.6 | -4.80% | 102.5 | 1,518.1 / 1,536.6 |
| Sharadar sweep | 11.180 | 11.085 | -31.4 | 0.28% | 127.8 | 1,334.9 / 1,333.4 |

**At this measurement: held.** No cell meets 5%; the maintainer's
exception covers retaining the refactor for maintainability despite
that materiality miss. The final Sharadar durable run also regresses
beyond A/A noise, which the exception does not cover. All 12 pairs were
slower (308–658 ms), in both arm orders. Host samples before those
slots were 0–6% for base and 0–8% for candidate with the same foreign-R
observation, which does not establish a host-load explanation.

A separate two-pair diagnostic profile, not a gate retry or replacement,
measured 10.27 to 10.72 s and 10.22 to 10.21 s on the same workload.
The single header call fell from 48.7 to 11.6 ms and from 46.3 to
13.3 ms. In the slower profiled pair the largest sampled increase was
feature calculation/projection (3.54 to 3.86 s); publication rose from
0.76 to 0.84 s. Those increases were smaller in the other pair
(features 3.51 to 3.54 s, publication 0.70 to 0.75 s). The header read
did not account for the regression; the two profiles do not establish
a stable cause. Neither pair waives or overwrites the registered result.

The hold was resolved by the maintainer disposition below, not by a
passing replacement for this record. Future WS3 reruns cover the
affected ledgr cold snapshot/setup cells
and warm feature-preparation paths in dense and point-in-time run/sweep
cells on the final admitted build, not a new speed claim.

## Reproduction and data boundary

Use the registered `cut33-snapshot-1` four warm cells and its checker.
Windows R 4.6.1 and DuckDB 2.0.1, debug off for all timings. On the
maintainer host, the local `ledgr-research/.scratch/ws14-cut33` launchers
`run-final-reprofile.ps1 -Task Parity -Attempt 3`, `-Task Profiles`,
`-Task Phase`, `run-final-warm.ps1`, and the separately labelled
`-Task Attribution` retain the input checks and commands.
The stage profile reuses the WS14 baseline's `profile.R` and the
research `experiments/ws14-sweep-baseline/run.R`. Proof for the
paired warm records is established outside the timed interval;
all process peaks are sampled or high-water counters, not incremental
warm allocations. Raw vendor rows, private paths and stacks are not
included in this record. The original host power plan was restored.

## Focused Sharadar confirmation

The maintainer authorized one repeat of `warm_sharadar_run` after
`e3bb0b01`, with fresh A/A calibration. The registered protocol and
exact installed arms (`6f8e7012`, `e9baeb53`) did not change. Both
windows validated 24/24 slots with 12 alternating pairs and 16 DuckDB
threads; only the affected cell was rerun. The fresh A/A median
absolute difference was 82.9 ms. The base and final arm medians were
10.209 s and 10.684 s. The median paired slowdown was **423.8 ms
(4.15%)**, above the fresh noise. All twelve pairs were slower
(133.6–679.6 ms). Median process peak working set was 1,515.8 MiB
for base and 1,612.6 MiB for final. The shared timing checker
validated both windows. The authorized focused comparison against
fresh noise returns `SLOWDOWN_HOLDS`.

The previous wider 491.6 ms, 4.80% miss remains in the record. Peak
working set also rose by 96.8 MiB in this confirmation; neither direct
diagnostic reproduced an increase of that size. The
maintainability exception for missing the 5% saving does not dispose
this independent regression. The original snapshot's size and UTC
mtime were unchanged and the host plan was restored. The local
`run-focused-sharadar.ps1` and `check-focused-sharadar.R` in
`ledgr-research/.scratch/ws14-cut33` preserve the invocation and
aggregate check. This confirmation stood as a miss for maintainer
disposition.

## Direct Sharadar follow-ups and maintainer disposition

The direct diagnostic comparison isolates the shared-header refactor:
installed `2bed4a34` versus `e9baeb53`, not the registered
`6f8e7012` comparison. Both records use the same schema-128 fixture,
2024-2026 monthly momentum, verified proof before timing, 16 DuckDB
threads, the High performance plan and P-core mask `0xFFFF`. Each
record completed 12 alternating fresh-process pairs. No profiler ran
inside either clocked window.

| Direct diagnostic | Old median (s) | Final median (s) | Paired median change | Final slower | Median peak working set (MiB) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Registered workload, diagnostic arms | 10.307 | 10.972 | +510.8 ms (+5.01%) | 12/12 | 1,526.8 / 1,534.6 |
| Same workload, native telemetry read after timing | 11.105 | 11.028 | -25.2 ms (-0.23%) | 5/12 | 1,551.2 / 1,547.9 |

In the telemetry record, paired median changes were -90 ms for feature
preflight, +75 ms for the fold and publication (slower in 10/12 pairs),
0 ms for finalization and -1.4 ms outside those clocks. The fold clock
includes the write transaction and does not split execution from writes.
Medians of the separate paired deltas need not add to the wall-time
median. Config hash, fills and equity matched across all 24 telemetry
slots (672 pulses). In both records the original fixture's size and UTC
mtime stayed unchanged, and the host plan was restored.

The first direct comparison reproduced a slowdown; the telemetry repeat
did not establish a stable penalty. Neither replaces the registered
warm miss or supplies a speed claim. The first direct run used
`run-direct-refactor.ps1` and the shared checker; the telemetry run used
`run-direct-profile.ps1 -Telemetry` and `summarize-direct-telemetry.R`.
The local launchers and aggregate CSVs live in
`ledgr-research/.scratch/ws14-cut33`. Neither diagnostic uses a new
gate or changes the earlier noise records. No raw vendor data is
included here.

On 2026-12-08 the maintainer accepted retaining `e9baeb53` with both
direct results recorded and no more reruns. This is a separate
candidate-specific disposition of the Sharadar warm timing miss; the
existing 5% maintainability exception and thresholds are unchanged.
The cause of the earlier slowdown is unresolved. The
[final independent Type 1 review](../../../../inst/design/ledgr_v0_2_3_spec_packet/close_review_61.md)
returned PASS_AFTER_PATCHES; the record patches and blocking lint below
clear its conditions without changing the product.

## Final formatting check

On the clean evidence commit `71a084ff`, the lint inputs (`R/`,
`tests/`, `tools/` and `.lintr`) match the exact executable candidate
`e9baeb53`. Using Windows R 4.6.1 and lintr 3.4.0, the existing
`tools/run-advisory-lint.R --source-commit=71a084ff --fail-on-findings=true`
returned exit 0: 229 files, zero findings, blocking mode. The local
`ledgr-research/.scratch/ws14-cut33/final-ws61-lint` report preserves
the command's metadata and result. This is a local formatting pass,
not hosted CI or a performance rerun.

## Remaining options and disposition

The [WS14 checkpoint](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws14-performance-convergence-checkpoint)
owns these options, not a second Cut 33 ticket:

- **Durable publication and P1 valuation.** On the full-history Sharadar
  run, sampled costs were 7.26 s for publication and 8.37 s for valuation
  and settlement. Publication is the first DuckDB follow-up candidate:
  separate append, validation and commit before selecting a change.
  Keep the existing P1 R-side probes as the alternative, not a compiled
  redesign. Neither sampled cost is a measured saving.
- **History and candidate reuse.** Features are about 4.6-4.85 s and
  history/facts about 3 s, even on the short window; the two-worker
  Sharadar sweep spends 3.34 s on parent history and 0.49 / 1.06 s on
  worker setup / staging. Bounded history must preserve causal and
  pre-score values and fall back to full history where a bound cannot
  be proved. Sweep reuse may move only candidate-invariant work.
  Dense shows a different profile; evaluate it separately.
- **Narrow DuckDB follow-ups.** Seal-time metadata counts belong to the
  rebuild path, not warm execution. Hydration-sort removal still needs
  an order-independent check; direct ingest is lower priority unless
  rebuild profiling makes it material.

No option is cut or approved for implementation here. The maintainer
chooses whether a named option warrants another bounded WS14 pass or
whether to proceed toward release rehearsal under the macro plan.
WS3 owns affected peer cells on the admitted build before certification;
the production lake rebuild remains at the final format freeze.
