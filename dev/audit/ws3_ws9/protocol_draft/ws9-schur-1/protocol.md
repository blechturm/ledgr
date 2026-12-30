# DRAFT: ws9-schur-1

Preparation only. No registration, measurement record or speed claim.
Base is 19c05266c99693b8524e58fd34af0d61e86d17bb; rehearsal candidate is
5bec69a3e7e5846789bbb221d46d12dae865450d. The retained build must be named
and qualified before registration. Use the shared timing runner and checker
unchanged, with no overlay. The matrix always selects handwritten code.

## Clock and deferred cell

`run_schur` sums four wall clocks immediately around `ledgr_run()` through
return. Snapshot creation/sealing, experiment construction and the untimed
`kind` source-verification run precede these clocks. Economic result reads
and handle closes follow each clock. Each invocation has a distinct run ID.
The composed worker uses exactly the same boundary and four calls.

The requested envelope clock is deferred, not represented by a zero, an NA,
or a replacement loop clock. `ledgr_execute_fold()` calls the unexported
`ledgr_fold_envelope(execution, output_handler)` after private preparation.
Public `ledgr_run()` also performs preparation, registration and finalisation;
public `ledgr_fold()` constructs walk-forward windows. The exported
`ledgr_backtest_bench()` reports `t_loop`, starting after envelope setup and
ending before its equity/result assembly: it cannot reproduce the historical
envelope boundary. Statistical profile samples cannot recover exact endpoints.
The smallest requested instrumentation is a product clock bracketing the
single envelope call, with an exposed elapsed value; maintainer disposition
is needed. No such instrumentation is implemented here.

Eight pairs produce 16 handwritten full-run slots. The intended complete
design remains two cells/32 slots and five composed observations per clock
(ten processes). Pending the fold decision, only the run cell and five
composed run observations are executable; neither closes `schur_fold`.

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
projections after timing, for the companion's three-case check.
The paired harness supplies `timing_arm.txt`; for readiness only, explicitly
set `WS9_SCHUR_STAMP=SOURCE_COMMIT.txt` to use the preparation installer stamp.
The composed worker explicitly reads that preparation stamp. No missing-file
fallback is used. Clear the override before a paired window. Run debug off.
The workload refuses debug-enabled launches or an already-loaded debug build
before snapshot creation. Sidecars record PID plus process creation time in
Unix milliseconds. All observations must have distinct process identities;
handwritten identities, builds and seconds must match the paired CSV one to
one. Handwritten medians come from that CSV; composed medians use its five
distinct sidecars. The shared checker remains required for record validity.

## Comparisons and disposition

Report candidate handwritten/base handwritten, candidate composed/candidate
handwritten, and candidate composed/base handwritten separately on each
clock. Require identical economics in all cases and slots. Shared bounds of
1000 are validity sentinels, not a speed allowance; the Cut 52 allowance is
not reused. Use the shared checker for the paired record, then `schur.R`
for completeness, build identity and three-case economics. Its rehearsal
flag expects one observation in each case and makes no measurement claim.

The maintainer's revision-4 decision (2026-12-29, section 1) requires a full
repeat whenever any initial comparison exceeds 1.00. Confirmation requires
the same comparison and clock to show reproducible slowdown beyond the
demonstrated variation in two valid records. Two marginal ratios within
noise do not suffice. Return ambiguity with observations/spread to the
maintainer and refer every confirmed regression, including composed-only,
for correction before release. Missing fold evidence remains unresolved.
