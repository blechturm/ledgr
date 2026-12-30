# Preparation 9 closing report

Completed on `prep/ws9-v2-common`; no commit, library installation or host-setting change.
Delivered `measure/common.R` (86 lines) and `measure/verified-open-v2.R` (110 lines).
Both have usage lines; run from the checkout root with library, full commit,
DuckDB version and E: scratch arguments. Dispatch reuses `tools/guarded_run.R`.
One workload runs at a time; idle R dispatch/guard supervisors coexist with it.
Foreign sessions are permitted. Every workload has a two-minute guard.

Target: `<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3`,
commit `5bec69a3e7e5846789bbb221d46d12dae865450d`, schema 137, DuckDB 2.0.1.
The unchanged Cut 57 builder's `tiny` selection succeeded on schema 137.
Only two-instrument, 64-bar fixtures were built, once before the rehearsal's clocks.
The installed library and historical files were not edited; power remained Balanced.
All clocks in both scripts now use `as.numeric(Sys.time())`; trace workers stay untimed.

Clock boundaries (all reachable through exported functions):

- First: `ledgr_snapshot_open(..., verify = TRUE)` through `ledgr_snapshot_info()`.
- Warm: new `ledgr_experiment()`, `ledgr_ind_returns(2L)`, `ledgr_opening()`,
  `ledgr_cost_zero()`, `ledgr_run()`, then `ledgr_results()` for fills, ledger and equity.
  Cash is projected from equity; terminal holdings sum the ledger's position deltas.
  Full named targets hold one unit of each instrument; each durable book has two fills.
- Forced: 20 verified open/info/close cycles, one batch clock, also reported per reopen.
- Close: `close(bt)` and `ledgr_snapshot_close()` measured separately. Warm excludes
  close; forced batch includes it. First retains its handle until warm finishes.

New output: `E:/ledgr-tmp/night-prep/v2/first-check/rehearsal/`; 54 CSV clock rows.
Total parent wall approximately 156.815 s (log timestamps): builder 3.355 s,
14 main workers 107.558 s, four controls 30.182 s, two untimed trace workers 15.108 s;
remaining startup/check overhead approximately 0.611 s. All 20 worker exits were zero.
Per-process supervised wall seconds, in repetition order:

- Bars main: 7.474, 7.593, 7.491, 7.535, 8.573, 7.514, 7.511.
- Facts main: 7.571, 7.500, 7.521, 8.581, 7.589, 7.531, 7.575.
- Bars controls: 7.484, 7.614; facts controls: 7.562, 7.521; traces: 7.504, 7.604.

Seconds below are median [minimum, maximum]; controls are outside the fourteen.

| Fixture / clock | Main: first, warm, forced (n=7) | Control: forced, first, warm (n=2) |
| --- | --- | --- |
| Bars / first | 0.292516 [0.254995, 0.314984] | 0.213038 [0.202482, 0.223593] |
| Bars / warm | 1.398088 [1.292973, 1.528752] | 1.416201 [1.343477, 1.488924] |
| Bars / forced batch | 4.337955 [4.045881, 4.580083] | 4.292994 [4.141031, 4.444956] |
| Facts / first | 0.313127 [0.275077, 0.346062] | 0.214855 [0.184083, 0.245626] |
| Facts / warm | 1.490560 [1.337905, 1.622433] | 1.453605 [1.406838, 1.500371] |
| Facts / forced batch | 4.516542 [4.304772, 4.827396] | 4.565610 [4.474429, 4.656791] |

Controls show lower first-slot times after forced work; other differences are descriptive.
Clocks share a process and may carry order effects; no ratio is judged.
Main warm-close medians: bars 0.058400 s, facts 0.054461 s; forced-close totals:
bars 0.001037 s, facts 0.001032 s. First-close columns are zero by retention.
Separate untimed workers trace only DBI's `dbGetQuery`, recording SQL and phase.
Snapshot-bar BLOCK hash SQL occurs once in first, 20 times in forced, zero in warm,
for each fixture. No ledgr namespace was instrumented. Check mode exited zero:
all expected files, identities and exact books agree, and CSV summaries recompute.
Missing-result and altered-root copies each refused with exit 1; wrong commit/version
also refused. Logs and reproduction runners are under `E:/ledgr-tmp/night-prep/v2/first-check/`.
No remaining design blocker. These are preparation times, replacing the eight-minute
estimate; they must be repeated for the authoritative joint Cut 64 qualification record.

## After the first check

Worked on top of `98f0ecb4b`. All four cases reproduced before edits; evidence:
`first-check/before.log`, `after.log`, `clock-refusal.log`, `post-rehearsal.log`.

- DuckDB: reproduced loaded 2.0.0 accepted while worker paths resolve 2.0.1.
  Fixed explicit-path version lookup and separate loaded-namespace check;
  the same preload now refuses requests for either 2.0.0 or 2.0.1.
- Manifest: reproduced missing facts row plus altered root/cleared trace passing.
  Fixed scheduled-fixture iteration and exactly-one-row checks; same copy exits 1.
- Clock: reproduced 10-20 ms ticks; fixed every clock in both files to Sys.time.
  Probe now sees approximately 1-3 microsecond steps; reintroduced coarse-clock
  source candidates are refused by source qualification, not a new V2 speed gate.
- Completeness: reproduced `only.rds/` accepted; fixed regular-file validation;
  the same directory now refuses. No existing checks were removed.
One whole post-fix rehearsal completed; check and both original refusals passed.
Clock rollback follow-up on `abe31b46f`: reproduced -0.005 s; rollback and equal-end probes now refuse `measure_invalid_observation`, reason `clock_end_not_later` (`E:/ledgr-tmp/night-prep/v2/rollback/{before,after}.log`).
Every measured interval requires end > start; unmeasured first-close and trace durations are NA; common/V2 remain within bounds at 94/110 lines.
Valid dispatcher/V2 worker passed (`rollback/valid-single.log`); all 20 full-run clock checks passed, but the unchanged PID-uniqueness check refused reused PID 75292, leaving the full check blocked.
