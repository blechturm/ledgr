# WS113 · Setup costs and original calibration noise

Role: record, non-binding component evidence.
Status: accepted, diagnostic review and routing only. The original misses remain open.
Authority: [Charter](probe_findings.md), [WS113 plan](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md).

**Inconclusive under the [stop rule](probe_findings.md).** The only material
setup lead changed a refusal as tested. Equivalent driver construction
and the cause of the calibration noise remain unresolved.
Retain the guards. The status grouping result belongs to WS9a.
No new calibration, verified open, gate decision or change to production.

## What the original results say

[Reanalysis](noise.R) retained every tiny pair from the [two Cut 57 windows](../../bench/cut57/README.md#installed-snapshot-comparison).
Each pair used separate R processes. [Pairs](evidence/pairs.csv) and
[statistics](evidence/noise.csv) also include both archived Cut 33 controls.

| Original same-build calibration | Bars | Facts |
| --- | ---: | ---: |
| Cut 33 median absolute gap, attempts 1 / 2 (ms) | 14.40 / 2.66 | 3.83 / 2.32 |
| Cut 57 median absolute gap (ms) | 24.34 | 11.35 |
| Pairs beyond 5 ms, out of 12 | 12 | 9 |
| First slot slower, out of 12 | 9 | 8 |
| Median first minus second (ms) | +20.20 | +3.44 |

The 5 ms limit applies to the median. Bars led each cycle, eleven times
after a warm W1 sweep. Facts followed bars. This confounds order, work
and machine state. Cut 33 had a different preceding workload. The
[runner](../../bench/timing/records/cut57-snapshot/calibration/attempt-1/harness/runner.R)
samples before launching each slot. Neither pre-slot CPU nor the largest
visible process CPU delta over the enclosing interval tracks the tiny
clocks closely (absolute Spearman correlations below 0.19 for both A/A
cells). Each slot also runs its own PowerShell probe before package loading
(`measure.R:32`). Its after-effects, short-lived processes, scheduling
and I/O inside the call are unresolved. No attribution to a specific application or to GC.

The original candidate lost 40.6 / 47.6 ms on bars and 75.5 / 64.5 ms
on facts by median with base / candidate first respectively. Both
orders show a loss. Noise alone is an inadequate explanation. This
comparison predates the setup patch. No retest of the patch here.

## Fixed work

Windows R 4.6.1, DuckDB 2.0.1. [Original base](evidence/baseline.csv)
`be7c1d87`, 24 fresh processes on the original 16 logical processors,
two disposable fixture types, stages only. The count query path varied
most (10th–90th percentile 4.89–19.19 ms versus 55.05–61.15 ms for
connection with admission). [Constant-input query](evidence/jitter.csv)
on an unrestricted host showed variation even with one DuckDB thread.
Median DBI time immediately / after 50 ms idle was 5.40 / 8.36 ms at
one thread and 5.40 / 9.03 ms at 16. The two rounds differed. No
recorded GC time in these sampled stages. The focused sample recorded
two 10 ms GC events on second passes. Short collections may be missed.
These probes cannot explain
individual historical outliers or recreate the original host.

[Focused setup](evidence/components.csv) `5359b7d3`, 12 fresh processes,
24 threads, nested first-call medians. Admission including connection
67.64 ms, of which the temporary driver cost 29.87 ms. Second store
check 1.75 ms and repeated marker query 1.33 ms. The predicates differ
in [verification](../../../R/snapshot-verification.R) and [hashing](../../../R/snapshots-hash.R).
Do not sum nested clocks or subtract them from an original pair.

- [Direct file driver](evidence/drivers.csv) cut the first connection
  median from 55.21 to 41.35 ms (six processes per first arm). It
  [refused a shared writable instance](evidence/driver_cases.csv) that
  [ledgr](../../../R/public-api.R) joined. Neither timed arm retried.
  The direct path also lacked the join handler. A separate untimed control passed the
  actual constructor refusal to the installed handler. It too refused.
  Lines 64–83 allow only storage-directory settings, whereas the direct
  refusal names `shared_home`. Reject this substitution as tested. A
  different design needs equivalent ownership, retry, attachment, lock,
  read-only and cleanup behavior. The 14 ms lead remains exploratory.
  [WS9a](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#duckdb-driver-setup) owns this follow-up.
- [Count first](evidence/counts.csv) saved 3.77 ms on tiny bars, lost
  0.43 ms on tiny facts and 5.90 ms on W1. Fixed inputs only, no claim
  of consistent reads across two queries. [Single-block SQL](evidence/local.csv)
  lost 0.54 ms for two instruments and saved 0.56 ms for 1,166.
- [Grouped lookup](fork.R) on the 278-row catalogue took 1.65 → 0.86
  (base R) / 0.83 ms (`collapse` 2.1.9) on captured columns. With
  SQL, 7.96 → 8.06 / 7.40 ms. No material lead. Block SHA runs in SQL.
- [Status conflict reporting](../../../R/availability-facts.R) on
  50k singleton IDs took 13,140 → 6.15 / 2.96 ms. With 2,000 pairs,
  117.62 → 43.45 / 40.45 ms. One installed call versus six batches per
  alternative. Group once and skip provably irrelevant groups. Most
  benefit is algorithmic. These isolated calls do not measure creation,
  cold verification or dense histories.

## Inventory

[Reproduce](reproduce.md). [Checker](check.R) reruns public answers,
driver cases and Cut 57 analysis. It detects four changed answers when
the grouped resolver is gutted. Keep the prior misses and all observations.
Demote both query shortcuts and the tested direct substitution. No checks
deleted. Before considering a retry, plan a quiet window and record
first-call variability independently. No pair selection or threshold change.

## Review

Type 1, two fresh Claude Code Opus 5.6 sessions at high effort. Briefs
drafted by Codex and accepted by the maintainer. REVISE then
PASS. F1 added the direct constructor with the installed join handler
and separated that refusal control from timing. F2–F4 clarified GC
precision, host probe timing and the inconclusive outcome. Both reviewers
reproduced the public CSV diff and gutted status grouping. The first
reviewer's initial scope check stopped during concurrent planning edits
and passed on rerun. That reviewer also used a read-only shell command
to view the spike Markdown outside the brief's checker-only shell scope.
The focused pass confirmed all four fixes. Neither reviewed new gate
results or remeasured component times.
