# Preparation 9 closing report

Completed on `prep/ws9-v2-common`; no commit, library installation or host-setting change.
Delivered `measure/common.R` (82 lines) and `measure/verified-open-v2.R` (110 lines).
Both have usage lines; run from the checkout root with library, full commit,
DuckDB version and E: scratch arguments. Dispatch reuses `tools/guarded_run.R`.
One workload runs at a time; idle R dispatch/guard supervisors coexist with it.
Foreign sessions are permitted. Every workload has a two-minute guard.

Target: `<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3`,
commit `5bec69a3e7e5846789bbb221d46d12dae865450d`, schema 137, DuckDB 2.0.1.
The unchanged Cut 57 builder's `tiny` selection succeeded on schema 137.
Only two-instrument, 64-bar fixtures were built, once before each rehearsal's clocks.
The installed library and historical files were not edited; power remained Balanced.

Clock boundaries (all reachable through exported functions):

- First: `ledgr_snapshot_open(..., verify = TRUE)` through `ledgr_snapshot_info()`.
- Warm: new `ledgr_experiment()`, `ledgr_ind_returns(2L)`, `ledgr_opening()`,
  `ledgr_cost_zero()`, `ledgr_run()`, then `ledgr_results()` for fills, ledger and equity.
  Cash is projected from equity; terminal holdings sum the ledger's position deltas.
  Full named targets hold one unit of each instrument; each durable book has two fills.
- Forced: 20 verified open/info/close cycles, one batch clock, also reported per reopen.
- Close: `close(bt)` and `ledgr_snapshot_close()` measured separately. Warm excludes
  close; forced batch includes it. First retains its handle until warm finishes.

Retained output: `E:/ledgr-tmp/night-prep/v2/retained/`; 54 CSV clock rows.
Total parent wall approximately 150.87 s (log timestamps): builder 3.36 s,
14 main workers 101.82 s, four controls 30.02 s, two untimed trace workers 15.04 s;
remaining startup/check overhead approximately 0.63 s. All 20 worker exits were zero.
Per-process supervised wall seconds, in repetition order:

- Bars main: 7.53, 7.50, 6.37, 6.44, 7.53, 7.50, 7.53.
- Facts main: 7.50, 7.45, 6.44, 7.50, 7.50, 7.53, 7.50.
- Bars controls: 7.60, 7.47; facts controls: 7.47, 7.48; traces: 7.55, 7.49.

Seconds below are median [minimum, maximum]; controls are outside the fourteen.
| Fixture / clock | Main: first, warm, forced (n=7) | Control: forced, first, warm (n=2) |
| --- | --- | --- |
| Bars / first | 0.300 [0.220, 0.310] | 0.220 [0.220, 0.220] |
| Bars / warm | 1.280 [1.190, 1.420] | 1.420 [1.390, 1.450] |
| Bars / forced batch | 4.230 [3.650, 4.320] | 4.275 [4.250, 4.300] |
| Facts / first | 0.300 [0.250, 0.300] | 0.220 [0.220, 0.220] |
| Facts / warm | 1.390 [1.280, 1.500] | 1.420 [1.420, 1.420] |
| Facts / forced batch | 4.320 [3.590, 4.470] | 4.450 [4.420, 4.480] |

Order controls show lower first-slot times after forced work; warm/forced differences
are descriptive. Clocks share a process and may carry order effects; no ratio is judged.
Warm-close medians: 0.050 s for both main fixtures; forced-close medians zero at
clock resolution (bars maximum 0.020 s). First-close columns are zero by retention.
Separate untimed workers trace only DBI's `dbGetQuery`, recording SQL and phase.
Snapshot-bar BLOCK hash SQL occurs once in first, 20 times in forced, zero in warm,
for each fixture. No ledgr namespace was instrumented. Check mode exited zero:
all expected files, identities and exact books agree, and CSV summaries recompute.
Copied outputs with one missing result or one altered root each refused with exit 1;
wrong source-commit and DuckDB arguments also refused. Logs are beside retained output.
Earlier rehearsals (approximately 163.21 and 156.58 s) were superseded while fixing
lazy close evaluation, a live-edit read error, and floating-point close accumulation.
No remaining design blocker. These are preparation times, replacing the eight-minute
estimate; they must be repeated for the authoritative joint Cut 64 qualification record.
