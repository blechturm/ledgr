# Sweep and walk-forward result assembly

**Question.** Can the shared result assembly explain the Cut 55 training
memory jump and most of the extra time on short, wide sweeps?
[Prerequisite](probe_findings.md) met in a standalone sweep. Stop and
reframe if the peak precedes assembly or changing assembly alone cannot
remove it without changing result rows. WS9a diagnostic only.

**Green for this explanation on these fixtures.** Keep typed evidence.
Test a narrower construction path for the one-row tibbles and a bulk bind
together. No store, identity, strategy or engine change is indicated here.

## What ran

Windows R 4.6.1, tibble 3.3.1, collapse 2.1.9, DuckDB 2.0.1, ps 1.9.3.
B is df69f65b and C is 8a458b40 (same production tree as ed259ed0).
Fresh installed processes, debug off, one worker, UTC, performance cores
0–15, High performance for whole workflows. Two observations per plain arm
in opposite order, then separate profiles and exploratory interventions.
These are descriptive diagnostics, not release gates or full-history estimates.

Means from [clock.csv](observations/clock.csv), seconds and decimal MB.
Cold includes creation from synthetic bars, sealing, closing and verified
reopen. Warm starts there and includes experiment and grid setup through
the live sweep or the published two-fold session with scores and closed
test runs. No separate sweep save or reopen. Reuse requires unchanged data
and facts. Peaks cover the whole process through return, before forced GC.

| 1,000 candidates | Cold | Warm | Peak working set | Peak private |
| --- | ---: | ---: | ---: | ---: |
| Five bars, B | 11.39 | 11.03 | 239 | 248 |
| Five bars, C | 13.30 | 12.94 | 485 | 494 |
| C with bulk bind only | 12.95 | 12.60 | 240 | 249 |
| C with both changes in memory | 9.46 | 9.13 | 244 | 252 |
| Two four-day training windows, B | 29.16 | 28.75 | 360 | 377 |
| Same session, C | 32.92 | 32.58 | 505 | 516 |
| C with both changes in memory | 25.74 | 25.31 | 322 | 334 |

## Attribution

1. **Memory.** [Training calls the sweep](../../../R/walk-forward.R#L629).
   [At the bind](../../../R/sweep.R#L394), current working set rose
   230 → 479 and 279 → 536 MB in the two C windows, versus 233 → 235
   and 259 → 261 on B. In the [standalone traces](observations/events.csv)
   it remained near 227 MB through the last C result and reached 468–473 MB
   after binding. Live R heap after collection on the plain sweep was
   79.4 MB on B and 79.3 on C. The session difference was under 0.3 MB.
2. **Mechanism.** The [20 completion fields](../../../R/evaluation-completion.R#L8)
   include seven UTC timestamps. Base `rbind.data.frame` assigns by row,
   invoking `[<-.POSIXct`. Repeating six actual rows to 1,000 in fresh
   processes [reproduced](observations/bind.csv) a 281 MB peak increase.
   Removing just the timestamp classes during binding reduced that to
   23–24 MB. Keeping them and using `collapse::rowbind` added under 1 MB.
   Separate [Rprofmem traces](observations/alloc.csv) at a 1,024-byte
   threshold counted 18, 95 and 398 MB allocated under rbind for 250,
   500 and 1,000 rows, versus 6.4 MB at 1,000 with numeric timestamps.
   Those are cumulative allocations, not resident memory. Growth is steep
   over this range. The experiment does not establish an asymptotic law.
3. **Time.** [Building each tibble](../../../R/sweep.R#L2047) including
   forced arguments took 2.47 → 3.53 s per 1,000 candidates in the traces.
   Binding and projection took 0.11 → 0.36 s. The fold itself also rose
   5.15 → 5.67 s. [10 ms samples](observations/samples.csv) across the
   two standalone profiles per arm show row construction 291 → 449,
   old completion JSON 32 → 0, old projection 14 → 0, native completion
   0 → 4, fold 674 → 739. Buckets are exclusive. The clocks include nested
   calls. Walk-forward has one supplementary trace per arm. The residual
   fold cost deserves separate profiling if material on longer workloads.

## Inventory and limits

The [process-local experiment](counterfactual.R) reused the package's own
named expressions, casts and list columns with `tibble::new_tibble`, then
bound with the existing collapse import. The bulk-only arm kept the normal
constructor. The walk fixture retains its original grid capture hook in all
arms (`inspection_cost/fixtures.R`, lines 23–31). Neither intervention alters installed files. The numeric arm
is a diagnostic control only. Demoted grid publication and retained result
size as explanations for this peak. Deleted no product behavior or fields.

The 12 sweep and 8 session observations matched on the recorded CSV
projections (1,000 candidate outcomes and 18,000 training metric rows,
including execution seeds). This comparison excludes cross-version test
winners, which can differ on exact ties. Separate C verification compared
each constructed row and all 46 bound columns to the ordinary methods on
the same inputs with `identical(num.eq = FALSE)`, including the 1,000-row
sweep, both training windows and a mixed failed/incomplete/done sweep.
[The small replay](evidence/) reproduced. Removing the class of
`requested_start_utc` failed the diff on both facts and shape (line 7).
No product change, H1 retry, parallel transport claim or speed certification.
Before shipping, check the supported collapse floor, malformed rows,
warnings, parallel workers, retention, saved/reopened results and promotion.
The low-level constructor trusts column sizes. Keep that invariant explicit.

## Reproduction

Use absolute paths and separate R libraries. Set `R_LIBS` to the selected
installation, `LEDGR_INTERNAL_DEBUG=0` and `TZ=UTC`. Each invocation below
means a fresh `Rscript --vanilla`. Scratch files stay outside git.

- C, `check.R` and `check.R gut` (expected failure). The checker runs
  `witness.R` into scratch, diffs deterministic CSVs and guards package scope.
- For the original probe use `probe.R PREFIX walk 1000` in each installation.
- `runner.R OUT ARM KIND 1000 REP MODE`, where ARM is B or C and KIND is
  sweep or walk. Under one scratch root use `timed` for plain (sweep BC,
  walk CB, then reverse both for rep 2), `traces` for trace (sweep CB then
  BC, walk CB once), `whatif` for C (sweep bulk, sweep both, walk both,
  then reverse the sweep order for rep 2 and repeat walk both).
  Run C `verify` once per kind in a separate directory for full row checks.
- C, `bind.R TRACES N METHOD KIND` on the trace captures at 1,000 rows
  for base, numeric and bulk, plus base sweep at 250 and 500. Append
  `allocations` for separate profiles of the three base sweep sizes and
  numeric sweep at 1,000. These isolated replays used performance cores
  under Balanced. Zero elapsed means below clock resolution.
- `collect.R SCRATCH_ROOT OUTPUT` checks projected facts and collates
  [variable observations](observations/) separately from deterministic diffs.
