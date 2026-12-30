# Preparation 24 closing report

Outcome: full-run preparation rehearsed; isolated envelope clock deferred under
the brief's explicit fallback. The Schur night step remains incomplete.
No measurement, registration, host-setting change, harness change or commit.
Only this checkout was edited; no product, test or historical files changed.

The draft is `dev/audit/ws3_ws9/protocol_draft/ws9-schur-1/` (four files).
`workloads.R` has 121 lines; `night/measure/schur.R` has 58 lines.
Handwritten code is forced on both arms. Eight pairs retain 16 run slots;
the absent fold cell would add 16. Composed parent mode dispatches five
serial fresh workers for the run clock; rehearsal used one only.

Both probes executed `ledgr_snapshot_from_df`, `ledgr_experiment`, `ledgr_run`,
`ledgr_backtest_bench` and `ledgr_results` on four instruments/252 weekdays.
Base stamp: 19c05266c99693b8524e58fd34af0d61e86d17bb (maintainer installation).
Candidate stamp: 5bec69a3e7e5846789bbb221d46d12dae865450d.
The full-run clock sums four calls to `ledgr_run`, excluding construction,
the source-check run, result reads and closes. Each call uses a fresh ID.

Neither build exports `ledgr_fold_envelope` or `ledgr_execute_fold`.
`ledgr_fold` constructs walk-forward windows. `ledgr_backtest_bench` exposes
`t_loop`, which omits envelope setup and result assembly on both builds.
No public call isolates the historical envelope boundary. The seam is
`ledgr_execute_fold` -> `ledgr_fold_envelope(execution, output_handler)`.
Smallest instrumentation: clock around that single call and expose elapsed;
this question goes to the maintainer. No namespace instrumentation was built.

Final rehearsal sizing only (seconds; shared host, Balanced unchanged):
handwritten base: process wall 9.969, workload wall 9.1, four-call clock 5.234;
handwritten candidate: process wall 11.205, workload wall 10.4, clock 6.104;
composed candidate: process wall 10.531, four-call clock 5.667.
Every own R worker ran serially; no fixture approached two minutes.
Three-case check: REHEARSAL_ECONOMICS_EQUAL, three observations.
Existing `cut43_gate/label_check.R`: LABELS_EQUAL 1 of 1.
Frozen function bodies/formals match the historical subset; protocol validates.

Evidence retained at `E:/ledgr-tmp/night-prep/schur/`: probe-{base,candidate}.log,
final-handwritten-{base,candidate}.log, final-composed.log, final-observations/,
final-check.log, labels.log, label-comparison.csv and subset-check.log.
Fault copies and final-refusal-{fill,missing,composed}.log are retained:
changed fill -> economic projection hash differs (exit 1); missing observation
-> missing or unexpected observation (1); altered composed economics with a
recomputed hash -> three-case economic projection differs (1).

No complete replacement for PENDING is authorized while the fold clock is open.
The exact run-subset chain below is written only, not launched or inserted.
Before a future registered window, create a fresh empty `E:/ledgr-tmp/night-prep/schur-record/observations`, set `WS9_SCHUR_OBSERVATIONS` to it, clear `WS9_SCHUR_STAMP`, and set `LEDGR_INTERNAL_DEBUG=0`. Freeze/commit/register inputs first; replace the rehearsal candidate when retained.

`"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/bench/timing/runner.R --protocol=dev/audit/ws3_ws9/protocol_draft/ws9-schur-1 --base=19c05266c99693b8524e58fd34af0d61e86d17bb --candidate=5bec69a3e7e5846789bbb221d46d12dae865450d --label=schur-run-1 --out=E:/ledgr-tmp/night-prep/schur-record/paired && "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/bench/timing/check.R --protocol=dev/audit/ws3_ws9/protocol_draft/ws9-schur-1 --record=E:/ledgr-tmp/night-prep/schur-record/paired/attempt-1 && "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/schur.R parent ../ws3-ws9-env/lib-5bec69a3 . E:/ledgr-tmp/night-prep/schur-record/observations && "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/schur.R check . E:/ledgr-tmp/night-prep/schur-record/observations 19c05266c99693b8524e58fd34af0d61e86d17bb 5bec69a3e7e5846789bbb221d46d12dae865450d E:/ledgr-tmp/night-prep/schur-record/paired/attempt-1/raw.csv`
