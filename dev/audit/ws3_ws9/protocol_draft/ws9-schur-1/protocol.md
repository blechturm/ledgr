# DRAFT: ws9-schur-1

Preparation only. No registration, measurement record or speed claim.
Base is 19c05266c99693b8524e58fd34af0d61e86d17bb; rehearsal candidate is
5bec69a3e7e5846789bbb221d46d12dae865450d. The retained build must be named
and qualified before registration. Use the shared timing runner and checker
unchanged, with no overlay. The matrix always selects handwritten code.

## Clocks

`run_schur` sums four wall clocks immediately around `ledgr_run()` through
return. Snapshot creation/sealing, experiment construction and the untimed
`kind` source-verification run precede these clocks. Economic result reads
and handle closes follow each clock. Each invocation has a distinct run ID.
The composed worker uses exactly the same boundary and four calls.

`fold_schur` reads `t_engine` from the exported `ledgr_sweep()` result for
one candidate, one worker, master seed 42, first grid row, canonical R.
R/sweep.R at 19c05266:1860 starts the clock, 1861 calls
`ledgr_execute_fold(execution, output_handler)`, 1862 ends it; at 5bec69a3e
the corresponding lines are 1871-1873. The adapter calls the envelope.
Preparation at 1832-1859 / 1843-1870 is excluded. Result construction starts
at 1864 / 1875: inline summary at 1865-1870 / 1876-1881, otherwise event
extraction and summary at 1871-1887 / 1882-1898, then recording-pulse
association at 1888-1897 / 1899-1908; t_results ends at 1898 / 1909.
These 39 lines match exactly between builds. t_results is validated but is
not part of the fold clock. Completion, diagnostics and retention follow it.

This is the sweep's memory-sink engine clock. Cut 52 wrapped the durable
run's `ledgr_fold_envelope`; that clock used a durable sink and measured
inside the adapter. These clocks are not like for like and their ratios
must not be compared. There is no namespace replacement, trace or new
production instrumentation. The three owed cases exclude composed on base,
which predates the helpers argument.

After the sweep, an untimed committed run uses the candidate's returned
execution seed. Retained sweep timestamps and equity must equal that run
exactly. Its fee-inclusive projection supplies the fold work label; this
does not claim that a sweep exposes complete fill rows. Check mode also
requires equality across all cases, clocks and trials.

Eight pairs per cell produce 32 handwritten slots; composed mode launches
five fresh processes per clock (ten). The fold cell contains one sweep,
without repetition. The measured timer tick and single-fold durations are
recorded in the closing report; no repetition count is inferred from them.
The local elapsed-clock minimum positive tick was 0.01 s; single folds were
0.50/0.54/0.58 s in rehearsal. No repetitions are needed to obtain a nonzero
observation, but this resolution alone cannot resolve sub-percent changes.

## Frozen subset provenance

All source ranges below refer to
`dev/bench/timing/protocols/cut52-helpers-1/workloads.R`:

- 33-46: `cut45_book`, copied unchanged.
- 58-71 and 74-79: Schur helpers and rule, copied unchanged.
- 91-111: handwritten function and closing brace, copied unchanged inside
  `cut52_reference(shape)`; only the unused transition branch (82-90) is omitted.
- 143-152: serialization/hash unchanged; economic projection extended by
  appending `fills$fee`. Tiny nonzero fees can round out of equity and realized
  P&L, so those historical fields alone cannot establish equal economics.
- 122, 130, 133, 135-137, 140: construction expressions restricted to Schur;
  `schur_make` selects composition explicitly, never from build identity.
- 169-184 and 214-235, 256: snapshot, first grid row, source verification,
  distinct run IDs, four calls and work-string recipe restricted to full runs.

No historical file is sourced at runtime. Four instruments, 252 weekdays,
cash 100000, zero costs, seed 42, gamma 0.25 and lookback 10 preserve the
historical run cell (the second grid row was not used by that cell).
The work string is `run|schur|4|SHA256`, hashing the four ordered projections
of equity timestamps/values and fill timestamps, instrument, side, quantity,
price, realized P&L and fee. Optional `WS9_SCHUR_OBSERVATIONS` writes these same
projections after timing, for the companion's three-case check. The fold
label is `fold|schur|1|SHA256` for its one committed reference projection.
The paired harness supplies `timing_arm.txt`; for readiness only, explicitly
set `WS9_SCHUR_STAMP=SOURCE_COMMIT.txt` to use the preparation installer stamp.
The composed worker explicitly reads that preparation stamp. No missing-file
fallback is used. Clear the override before a paired window. Run debug off.
The workload refuses debug-enabled launches or an already-loaded debug build
before snapshot creation. Sidecars record PID plus process creation time in
Unix milliseconds. All observations must have distinct process identities;
handwritten PIDs match exactly, with creation times within 1 ms to allow the
ps/integer conversion difference. Builds and seconds match the paired CSV
one to one. Handwritten medians come from that CSV.
Before each composed launch the parent writes sequence, one-time token,
start time and clock to launches.csv. After return it records the accepted
process identity. Tokens are scoped to the normalized observation directory.
Check mode requires a complete sequence, unique tokens, a bijection to the
composed sidecars and matching accepted identities/clocks. It refuses missing
or copied launch records and tokens from other directories. Copying an
observation and rewriting its process identity cannot create a launch.
Use a fresh output directory; parent refuses an existing launch file. For a
rehearsal use `parent ... rehearsal` (one fresh worker per clock); otherwise
parent launches five per clock. Direct workers require their parent's token.
The shared checker remains required for paired-record validity.

## Comparisons and disposition

Report candidate handwritten/base handwritten, candidate composed/candidate
handwritten, and candidate composed/base handwritten separately on each
clock. Require identical economics in all cases and slots. Shared bounds of
1000 are validity sentinels, not a speed allowance; the Cut 52 allowance is
not reused. Use the shared checker for the paired record, then `schur.R`
for completeness, build identity and three-case economics. Its rehearsal
flag expects one observation per case and clock and makes no measurement claim.

The maintainer's revision-4 decision (2026-12-29, section 1) requires a full
repeat whenever any initial comparison exceeds 1.00. Confirmation requires
the same comparison and clock to show reproducible slowdown beyond the
demonstrated variation in two valid records. Two marginal ratios within
noise do not suffice. Return ambiguity with observations/spread to the
maintainer and refer every confirmed regression, including composed-only,
for correction before release.
