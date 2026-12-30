# Part 27 closing report (preparation only, 2026-12-30)

Branch `prep/ws3-grids`; integrated build `5bec69a3e7e5846789bbb221d46d12dae865450d`, DuckDB 2.0.0. No measurement finding or registration.
Only `measure/grids.R` (237 lines), `measure/grid-phases.R` (149) and this report are delivered. Parts 26/28, product code, common dispatcher and night sheets are untouched; no commit, install, power-plan or affinity change.
`grids.R` freezes cut33_momentum, seed 420, one experiment plus one public precomputed feature payload per observation; completed returns and closed trades retained.
The dense input is rebuilt, not reproduced: public ledgr_sim_bars(100,756,seed=420), split_adjusted, public sealing and verified reopening; revision-3 ws3_input_digest/ws3_require are reused.
The grid cycles n=8/10/12, with a unique candidate parameter ignored by the frozen strategy. Thus 10/100/1,000 submissions repeat three economic settings; no execution-count inference.
Preparation clock: ledgr_snapshot_open(verify=TRUE), ledgr_snapshot_info, ledgr_experiment, ledgr_precompute_features. Sweep clock: ledgr_sweep through returned candidate summaries/diagnostics/retained returns/trades, including backend cleanup; snapshot close is outside it.
Parity covers every candidate column, nested provenance and diagnostics, retained rows, seeds, submitted order and remaining sweep metadata, exactly, across all repetitions and workers.
Excluded time fields: t_engine (fold duration), t_results (summary duration), t_fills_extract (extraction duration). Excluded identity: sweep_id attribute and sweep_returns/sweep_trades$sweep_id (new owning sweep per call). Economic timestamps and candidate IDs remain.
Frame names/row.names/class are representation; the three transport attributes staged_invariant_bytes, staged_payload_census and history_worker_support are kept raw, outside candidate parity. They describe worker transport/support, not candidate economics.
`grid-phases.R` uses separate Rprof processes, public preparation/sweep clocks and public candidate telemetry. Inclusive sampled functions overlap; neither shares nor normalization denominators establish savings or isolated fixed costs.

Final rehearsal launcher wall seconds, by observation 1..5 (sizing only):
| Candidates / workers | Seconds |
| --- | --- |
| 10 / 1 | 11.60, 10.54, 10.54, 10.50, 10.53 |
| 10 / 2 | 7.36, 7.42, 7.50, 8.45, 7.44 |
| 10 / 4 | 6.37, 6.33, 6.41, 6.32, 6.36 |
| 100 / 1 | 87.70, 83.47, 83.69, 83.63, 87.81 |
| 100 / 2 | 48.61, 46.50, 45.50, 45.59, 54.98 |
| 100 / 4 | 28.11, 27.95, 28.06, 25.91, 29.19 |
All 30 observations exited 0; exact whole-result parity passed across all workers/repetitions. Separate sweep-clock median/min/max are in rehearsal/summary.csv under the scratch root.
All 15 grid defects refused: final equity, execution seed, order, missing status, retained axis, nested provenance, build/input declaration, nonfinite clock, RNG, reused process, diagnostic quantity, retained trade P&L, missing/extra result and nonzero exit; copied outputs/refusal.txt retained in rehearsal-faults/.
Final 100/1 phase-profile launcher walls: 96.33,98.52 seconds; 10-candidate production startup profiles: 2 workers 9.58, 4 workers 7.43 seconds. These include the whole public workflow, not isolated daemon/dispatch clocks.
Phase/startup exact equality passed; all 15 planted copies refused: candidate parity, empty profile, missing seam disclosure, changed normalization and nonzero exit at each setting; copied outputs/refusal.txt are retained beside the clean directories. Together with the grid controls, 30 planted outputs refused.
Evidence root: `E:/ledgr-tmp/night-prep/27/`; clean final directories are rehearsal/, final-phases-100/, final-startup-2/, final-startup-4/. Logs, raw RDS, Rprof, CSVs, all failed preliminary attempts and the executable verify-final.R remain local.
Preliminary 100/1 profiles: 97.18,101.29 seconds. Preliminary 10-candidate walls: 11.58/8.47/6.39 (1/2/4 workers); failed attempts 12.66 (parameter-name order check) and 12.64 (editing a running script caused a parse failure), all preserved. Scripts were frozen before the final batch.
Initial exploratory probe captured preparation 1.50 and sweep 9.86 seconds, not launcher wall time. R startup locale warnings are preserved in logs.

Missing exact G4 figures (obligations 5/22): fixed candidate cost at ledgr_sweep_candidate_execution; context/strategy and P1-P5 at ledgr_fold_envelope's local closures; diagnostic initialization/writes/materialization at loop_expand/loop_publish and output_handler$diagnostics. Public sweep owns them; Rprof cannot yield disjoint boundary clocks or counts of all generated diagnostics.
Missing M4 figures (26): launch/ready at ledgr_parallel_worker_setup/ledgr_parallel_mirai_start, replication acknowledgements at ledgr_parallel_mirai_stage_history, isolated submit/collect at ledgr_sweep_eval_candidate_tasks_parallel, actual first/later worker jobs at ledgr_sweep_worker_eval_candidate_task. A public sweep restarts its backend; submitted order and t_engine are not worker chronology.
Missing M7 figures (27): wire serializer bytes and native action read counts at ledgr_sweep_stage_history_tasks, mirai::mirai serialization and ledgr_history_worker_stage. Returned staged bytes/census are R object serialization evidence, not actual wire traffic or action-use counts.
Remedy: opt-in boundary timestamps, worker PID/job/start/end events, transport byte and diagnostic/action-use counters at those seams; none built. Implementation/qualification price is unpriced, not zero. Four analogous synthetic rechecks took 211.86 seconds here; instrumentation/private recheck costs remain unknown. Exact function/reason/remedy/obligation rows are also retained in each phase .seams.csv; these figures remain owed under Q7.
Actual engine threads, native job peaks, worker overlap and eight-worker margin remain outstanding: effective connection settings need public disclosure at ledgr_open_duckdb_with_retry, memory coverage needs the private observer. Environment thread settings are recorded unchanged, not asserted to be effective engine settings. The supplied dispatcher/guard use idle R supervisors; only one measuring job ran at a time, with its requested 2/4 workers excepted.

Copy-ready PowerShell commands from checkout root, using a fresh output root (not night-sheet edits or overnight authorization):
```powershell
$R = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$L = '../ws3-ws9-env/lib-5bec69a3'; $D = '../ws3-ws9-env/lib-duckdb-2.0.0'; $C = '5bec69a3e7e5846789bbb221d46d12dae865450d'
$S = 'E:/ledgr-tmp/night-prep/27/replay'; New-Item -ItemType Directory -Force $S | Out-Null
$env:TMPDIR=$S; $env:TMP=$S; $env:TEMP=$S
$G = 'dev/audit/ws3_ws9/night/measure/grids.R'; $P = 'dev/audit/ws3_ws9/night/measure/grid-phases.R'
& $R --vanilla $G init $L $D $C "$S/input.rds" "$S/grids" "$S/fixture"
& $R --vanilla $G dispatch $L $D $C "$S/input.rds" "$S/grids" "$S/grids-results" 10,100 5
& $R --vanilla $G check $L $D $C "$S/input.rds" "$S/grids" "$S/grids-results" 10,100 5
& $R --vanilla $G faults $L $D $C "$S/input.rds" "$S/grids" "$S/grids-results" 10,100 5
& $R --vanilla $G plan $L $D $C "$S/input.rds" "$S/grids" "$S/booked"
& $R --vanilla $P profile $L $D $C "$S/input.rds" "$S/grids/100.csv" "$S/phases" 1
& $R --vanilla $P check $L $D $C "$S/input.rds" "$S/grids/100.csv" "$S/phases" 1 "$S/grids-results/n100_w1_r1.rds"
& $R --vanilla $P faults $L $D $C "$S/input.rds" "$S/grids/100.csv" "$S/phases" 1 "$S/grids-results/n100_w1_r1.rds"
foreach ($w in 2,4) { & $R --vanilla $P startup $L $D $C "$S/input.rds" "$S/grids/10.csv" "$S/startup-$w" $w; & $R --vanilla $P check $L $D $C "$S/input.rds" "$S/grids/10.csv" "$S/startup-$w" $w "$S/grids-results/n10_w1_r1.rds"; & $R --vanilla $P faults $L $D $C "$S/input.rds" "$S/grids/10.csv" "$S/startup-$w" $w "$S/grids-results/n10_w1_r1.rds" }
```
The plan lists all nine cells/five fresh observations and exact worker commands in booked-commands.csv. Its 15 thousand-candidate observations were not run; they need booked time and a longer guard/dispatcher. common.R hard-caps workers at two minutes and has no booked-duration route; it was not changed or duplicated.
Private reuse takes the same input/grid arguments: an RDS with store,id,root,source,digest,exact scored axis,instruments,experiment_args (public opening/universe/schedule/valuation declarations), plus a plain unique parameter CSV including n. Use the same universe/grid on both private windows and provide qualified rebuilt stores; no private input was available here.
Cut 56 assembly recheck waits for explicit digest approval; private G4, memory sampler/neutrality/overlap and M5 disposition remain separate. D/J PENDING rows cannot be fully discharged by these public synthetic commands; missing instrumentation and long-slot dispatch return to the maintainer.

## After the first check

Worked on merge cf57abe96 (dispatcher correction abe31b46f), above draft de6cd222d; no commit. This section supersedes the earlier clock, attribution, seam-remedy and script-size descriptions.
1. Candidate count: reproduced acceptance of the reviewer's 10-row grid/results labelled 100. Fixed count preflight before dispatch and again before checking/summarizing. Same case refuses `Grid count differs from planned cell`, including dispatch before any observation launch.
2. Work identity: reproduced acceptance of the reviewer's real extra-251-return-feature and 99-instrument sweeps. Fixed comparison against a public preparation plan: verified root, exact ordered grid/count, master seed, effective candidate feature identities and ordered executed instrument IDs; also verify declared instrument count. Both same real variants refuse `Executed work differs from frozen plan`, even with self-consistent copied work records.
Every summary now carries its checked work digest; the exact checked records are retained in `checked-work-plans` beside summary.csv. Fresh 10-candidate results at 1/2/4 workers share one work label and pass full parity.
3. Profiled clocks: reproduced the old profile's stored preparation/sweep values (1.48/109.99). Removed timers from preparation and the profiled branch; public product duration columns are removed before saving profiled results. The same old output and a planted elapsed field refuse `Profile contains elapsed clocks`. All observation/launcher clocks in these scripts use as.numeric(Sys.time()).
4. Phase attribution: reproduced 94.91 selected seconds against 71.67 sampled and zero strategy rows. Fixed assignment of each raw sample to its innermost matching phase or other, including ledgr_call_strategy_fn. The SAME raw profile now sums to 71.67 with 2,395 strategy samples; empty selection, substituted 99,999 total and changed raw samples refuse recomputation against the raw profile.
The representative one-worker profiles retain fixed per-candidate (preparation of candidates/results), per-pulse and per-returned-diagnostic normalization at Rprof resolution. Returned diagnostics are not an exhaustive generated-record count. The inclusive function table remains nonadditive; only the assigned phase table is additive. No saving or isolated elapsed cost is inferred.
5. Replay: reproduced acceptance of profile1 copied over profile2, and the empty-selection/99,999-total/wrong-mode case. Fixed unique PID/creation identities, expected mode and filename, launch association and exact recomputation of profile/cost tables from each raw file. Same corruptions refuse; even copying and relabelling the result, launch metadata AND raw file refuses `Profile process replayed`.
Startup remains the UNPROFILED end-to-end public workflow at 2/4 workers, using the same grid observation function; it does not isolate launch, replication, dispatch or first/later jobs. Exact timestamps for those phases, exhaustive stage timing and payload byte counts are proposed for deferral. No traced/instrumented observation pass is prepared; earlier instrumentation remedies are withdrawn from this preparation scope.
Fresh sizing only: 10-candidate launcher walls 13.90/9.59/8.58 seconds at 1/2/4; unprofiled 100/1 117.54; representative profile launch metadata 112.01/117.30 (not elapsed result clocks); startup 2/4 11.77/8.60. All exited 0; profile/startup exact parity and raw-backed checks passed. No 1,000-candidate work ran.
Evidence retained under `E:/ledgr-tmp/night-prep/27/`: first-check-repro.R and first-check-before.log; after-check-verify.R/.log, after-check-extra.R/.log; after-check-cells/, after-check-ten/, after-check-profile100/, after-check-startup2/4/ and planted copies/refusal.txt. Reviewer inputs were read, not edited.
Line bounds: grids.R is 268 lines, 8 above 260, to retain explicit work-plan validation, cell count guards, checked summary identities and the shared unprofiled clock boundary. No check was cut to fit. grid-phases.R is 138 lines, within 110-170. This appended section is under 30 lines. Parts 26/28, common.R, product code and night sheets remain untouched.
