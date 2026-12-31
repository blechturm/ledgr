# Preparation 9 closing report

Completed on `prep/ws9-v2-common`; no commit, library installation or host-setting change.
Delivered `measure/common.R` (94 lines) and `measure/verified-open-v2.R` (110 lines).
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

New output: `E:/ledgr-tmp/night-prep/v2/pid-reuse/rehearsal/`; 54 CSV clock rows.
Total parent wall approximately 160.776 s (log timestamps): builder 3.454 s,
14 main workers 110.514 s, four controls 30.019 s, two untimed trace workers 16.142 s;
remaining startup/check overhead approximately 0.646 s. All 20 worker exits were zero.
Per-process supervised wall seconds, in repetition order:

- Bars main: 7.509, 8.536, 7.520, 7.449, 8.525, 7.547, 7.498.
- Facts main: 7.550, 7.531, 7.517, 8.596, 8.592, 8.592, 7.553.
- Bars controls: 7.481, 7.501; facts controls: 7.504, 7.532; traces: 7.569, 8.573.

Seconds below are median [minimum, maximum]; controls are outside the fourteen.

| Fixture / clock | Main: first, warm, forced (n=7) | Control: forced, first, warm (n=2) |
| --- | --- | --- |
| Bars / first | 0.318615 [0.290421, 0.348266] | 0.195477 [0.188558, 0.202395] |
| Bars / warm | 1.441165 [1.342817, 1.556537] | 1.394096 [1.346252, 1.441941] |
| Bars / forced batch | 4.468343 [3.853851, 4.774827] | 4.226539 [3.989019, 4.464059] |
| Facts / first | 0.310272 [0.264718, 0.323724] | 0.229340 [0.221914, 0.236767] |
| Facts / warm | 1.539185 [1.460925, 1.642737] | 1.541089 [1.504324, 1.577854] |
| Facts / forced batch | 4.524779 [4.423268, 4.729480] | 4.586924 [4.542539, 4.631309] |

Controls show lower first-slot times after forced work; other differences are descriptive.
Clocks share a process and may carry order effects; no ratio is judged.
Main warm-close medians: bars 0.058488 s, facts 0.060939 s; forced-close totals:
bars 0.001055 s, facts 0.001014 s. First-close columns are NA by retention.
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
PID reuse follow-up on `a1a7b2f85`: reproduced the false refusal with synthetic equal PIDs and distinct creation times (`E:/ledgr-tmp/night-prep/v2/pid-reuse/before.log`).
Workers now record PID plus `ps::ps_create_time()` in each result and clock row; all 20 process instances are checked. Distinct births pass; equal PID/equal birth refuses (`after2.log`, `post.log`); V2 remains 110 lines.
The full rerun and separate check passed (`pid-reuse/{parent.stdout,check}.log`), resolving the earlier PID-blocked status; changed timing values and accompanying totals above were replaced with this rehearsal's output.

## Third correction round

On `0499e6f46`, reproduced acceptance of creation-time shifts 0.999999, 1 and 1.000001 seconds; all now refuse. Creation-time CSV strings use 17 significant digits and exact comparison; clean identity passes (`E:/ledgr-tmp/night-prep/v2/third-correction/{before,after}.log`).
Clean common dispatcher and full V2 parent/check passed (`third-correction/{common-clean,clean.stdout,check}.log`); V2 remains 110 lines. Only creation-time serialization/comparison and the required limitation comment changed.
Stated limitation: check mode accepts a negative worker wall time in a deliberately hand-edited record; the run path already refuses a backward clock, so no run can write one.
