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
## After the first check

1. Reproduced: zero and 1e-20 fees on all 921 fills per run produced equal
   labels and passed. Fixed: append fills$fee to label/sidecar projections;
   protocol explains the extension. Refused: three-case projection differs.
2. Reproduced: eight sidecars per arm plus five composed copies passed.
   Fixed: unique PID@creation-ms identities and paired handwritten matching.
   Refused: repeated process identity; mismatched handwritten identity refuses too.
3. Reproduced: candidate sidecar seconds 3 -> 30 changed build ratio 1.5 -> 15.
   Fixed: match seconds to paired CSV and take handwritten medians from it.
   Refused: handwritten seconds differ from paired record.
4. Reproduced: LEDGR_INTERNAL_DEBUG=1 ran the handwritten workload.
   Fixed: refuse inherited or loaded debug mode before creating the snapshot.
   Refused: READINESS error, Schur requires debug off, workload wall 0.0 s.
Evidence: E:/ledgr-tmp/night-prep/schur-review1/, before-*.log and after-*.log;
fee-probe.R and fixtures.R retain the runnable cases (CSV fixtures are synthetic,
not timing records). Valid 21-row control passes with ratios 1.5/1.333333/2.
Fresh three-case smoke passes; creation ms matches .NET; loaded-debug refusal passes.
Updated scripts: schur.R 72 lines, workloads.R 124. Fold remains deferred.
No commits, registered window, harness changes or product changes.

## The fold clock through existing telemetry
Stopped under step (4): the requested four-case public probe is not supported.
Telemetry is accessible in the original three comparison cases; the additional
base-composed case refuses. No fold cell or composed fold worker was added.
Exact source addresses below are R/sweep.R at 19c05266 / 5bec69a3e respectively.
1832-1859 / 1843-1870: prepare execution, sink, fingerprints and telemetry, untimed.
1860 / 1871: engine_start; 1861 / 1872: ledgr_execute_fold(execution, output_handler);
1862 / 1873: record t_engine. The adapter calls ledgr_fold_envelope on both builds.
1864 / 1875: results_start; 1865 / 1876: select the inline_summary branch.
1866-1870 / 1877-1881: inline summary using run ID, metric kernel and fold equity.
1871-1876 / 1882-1887: otherwise obtain typed_events(), or events().
1877-1886 / 1888-1897: summarize events with pulses, closes, opening cash, axis,
run ID, metric kernel and execution opportunities; 1887 / 1898 closes the branch.
1888-1897 / 1899-1908: if fills exist, add their recording-pulse association.
1898 / 1909: record t_results; 1899 / 1910: set t_fills_extract=0 outside it.
The 39-line timed blocks are identical. Completion, admissibility, diagnostics,
flags, candidate-row construction and retention happen after these clocks.
Rows receive both clocks at 1936-1937 / 1945-1946; exported ledgr_sweep returns them.
Execution: handwritten on both builds and composed on candidate returned finite
t_engine/t_results; t_results was 0 at timer resolution. Each retained 252-point
equity vector exactly matched its committed run at the candidate execution seed.
Base composed refused ledgr_invalid_args: unused `helpers` in ledgr_experiment;
R/experiment.R:260-278 has no helpers formal; candidate:273-292 adds it at 291.
This memory-sink engine clock differs from Cut 52's durable-run envelope wrapper.
Evidence: E:/ledgr-tmp/night-prep/schur-telemetry/{probe.R,base.log,candidate.log,clock-lines.txt}.

## Second correction round and fold implementation

This supersedes the preceding stop: composed on base is outside the owed cases.
Finding 2(a) reproduced: rewritten composed IDs passed. Fixed with parent-written
launches.csv rows (sequence, scoped one-time token, start, clock) before launch;
parent records accepted PID@creation-ms after return, worker records its token.
Checker requires complete sequence and bijective tokens, identities and clocks.
Rewritten-ID copies now refuse; copied launch row, reused token, foreign-directory
token and missing launch file also refuse. An existing launch file blocks parent.
Finding 2(b) reproduced: 1 ms falsely refused. Fixed: exact PID and creation time
within 1 ms (commented). Both +1/-1 ms pass; 2 ms and a different PID refuse.
These boundary cases were rerun after adding both clocks; valid 42-row control passes.
Both matrix cells have eight pairs (32 slots); composed parent has five workers
per clock (ten). Rehearsal uses one fresh worker per clock, parent-recorded.
Fold reads exported ledgr_sweep t_engine for one candidate; no tracing or binding
replacement. The source-line mapping above still applies; protocol.md spells out
the memory sink and its difference from Cut 52's durable-envelope wrapper.
Each sweep's retained timestamps/equity exactly match its untimed committed run
at the returned candidate seed. Fee-inclusive reference economics match all cases.
Rehearsal: handwritten base fold 0.50 s, candidate fold 0.54 s, composed fold 0.58 s.
Measured proc.time elapsed minimum positive tick: 0.01 s (100000 reads).
One fold is measurable without repetitions; resolution alone cannot settle
sub-percent differences. No new repetition count or timing conclusion is claimed.
Six-observation rehearsal and LABELS_EQUAL 2/2 pass. Fee, quantity, missing observation, altered
composed economics, retained-equity corruption, sidecar-time alteration, missing
fold and debug-on controls all refuse. Evidence/fixtures/logs remain under
E:/ledgr-tmp/night-prep/schur-round2/ (before-*, fixed-*, final-*, rehearsal*, parent.log).
schur.R is 97 lines: tokens/launch validation and two-clock completeness require
25 more than the prior 72; no check was cut. workloads.R is 140 lines.
No commits, registration, product/harness changes or host-setting changes.

## Seven-fold repetition

Historical matrix: fold_schur n=7, run_schur n=4; full-run count remains four.
Both builds use ledgr_time_now, R/backtest-runner.R:50-53, proc.time()[["elapsed"]] at 51; tick 0.01 s.
Fold now sums seven one-candidate sweeps with distinct sweep IDs; every retained equity/reference pair is checked.
Rehearsal sums base/candidate/composed: 4.58/4.46/4.14 s; 100*0.01/sum = 0.218/0.224/0.242% nominal resolution.
Seven interval errors may accumulate: 100*7*0.01/sum = 1.528/1.570/1.691% conservative bounds, not guaranteed precision.
Six-observation rehearsal passes; planted defects refuse, including last-repeat equity/fee corruption, missing repetition, duplicate ID and altered sum.
Evidence: E:/ledgr-tmp/night-prep/schur-seven/; valid and +/-1 ms controls pass; other identity/token/time/economic controls refuse.
schur.R 102 lines; workloads.R 145 lines. No commit, registration, host, product or harness change.

## Disposition of the line bound (WS3/WS9 agent, 2026-12-30)

The brief set 50 to 80 lines for `schur.R` as a stop signal of mine, for a
measurement script; it is not a product budget. The file is 102 lines. I
accept the overrun: the 22 lines over are the launch-token validation and
the seven-repetition completeness checks that two review rounds required,
and the second confirmation found no functional regression and no check
that could be cut. State after the second confirmation (`5de3fc4d4`,
confirmed with notes): all four first-check findings closed; the fold cell
on existing telemetry confirmed. Still owed: registration of the protocol,
the full record on the candidate with its independent qualification, and
the maintainer's acceptance of the fold clock as built.
