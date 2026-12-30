# Preparation 33: stopped at the size signal
Preparation only; partial delivery. No measurements registered or night sheets edited.
The 248-line diff reaches the brief's approximately 250-line stop signal; reads and walk-forward remain unfinished.
Descriptor built by `prepare-33.R`, with one grid preparation/execution path for synthetic and outside inputs:
- `db_path`: operator-held sealed DuckDB file; every grid preparation opens a fresh disposable copy with verification.
- `snapshot_id`: existing sealed snapshot; `root`: exact verified snapshot hash.
- `universe`: ordered instrument names, checked against the public experiment and feature payload.
- `axis`: strictly increasing numeric UTC pulses, checked against the prepared scoring axis before execution.
- `input_digest`: operator-supplied input identity retained in the raw record; not a substitute for seal verification.
- `experiment`: RDS path to a reusable `(snapshot, universe)` factory returning `ledgr_experiment()`.
- `grid`: CSV path, used by `run ... descriptor ...`; explicit CSV arguments/expected rows select other grids.
- `outside`: required logical scalar; TRUE captures parent output/conditions locally and prints fixed PASS/REFUSE labels.
- `folds`, `gap_folds`: RDS paths written for three rolling folds and the gap control; grid ignores these study fields.
Missing/unknown descriptor fields refuse by name in local logs; callbacks/environments in the descriptor refuse.
Changed lines (additions + deletions): common.R 69+2; grids.R 63+14; grid-phases.R 2+1; prepare-33.R 32; aggregate-33.R 24; this report 41.
Synthetic work SHA256 strings, identical before/after for 10/100/1,000 candidates respectively:
`20ef07ca7e92e3bf014283bcf5474363a2ec3970f8c17a90ada455d12985e842`
`d47561a5aaad64dd855d5735497a182d4dd081a4720721e4232c89d81b85f4e4`
`37cf65274ee364f4f1083726b39b1fcc2b153bae4933ab608b079efe68107bc3`
The complete 10-candidate synthetic projection and grid_validate result also match; other synthetic executions were not repeated.
Untimed stand-in: three different instruments, 24 different daily pulses, two-period returns, alternating quantities, cash 100,000, fixed fee 1, ten candidates, three folds.
Installed integrated build `5bec69a3e7e5846789bbb221d46d12dae865450d`; all scratch under `E:/ledgr-tmp/night-prep/33/`.
Grid outside run passed; source file digest stayed unchanged and the source retained zero runs. No outside ingest occurs in the driver.
Eight intended refusals passed: wrong root, changed universe name, one-short axis, missing root, builder callback, absent limits, expected/run mismatch, instrument-bearing child error.
Each refused console was checked for names/dates/paths; the child detail exists only in its log. Standard R locale startup warnings contain fixed labels only.
Unequal schedule check passed: ten candidates twice, two candidates once, fresh direct processes; full candidate parity grouped by work identity.
The original direct launch uses the tool's observed wall duration; later direct launches use as.numeric(Sys.time()). These are preparation bookkeeping, not timing evidence.
Guarded dispatch was not executed: its R supervisors would violate the one-own-R-process rule. Supplied limits are validated on direct run, enforced by guarded schedule dispatch.
Expected CSV columns: cell,repetition,file,input,grid,workers,n,minutes,gib; build LIB/DEPS/COMMIT come explicitly from arguments. No outside rectangular/default-budget plan.
Private E command: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/grids.R schedule <LIB> <DEPS> <COMMIT> <INPUT.rds> <EXPECTED.csv> <RECORD_DIRECTORY>`
E checker: replace `schedule` with `schedule-check` in that command; launch rows must match expected rows and the candidate counts/workers must match executed work.
Aggregate command, after the checker: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/aggregate-33.R <EXPECTED.csv> <RECORD_DIRECTORY> <AGGREGATE.csv>`
Private F and G commands: unavailable in this partial delivery; do not pass this descriptor to walk-forward.R or reads.R. Their pinned build and old input paths remain.
Private G4 is explicitly refused with a fixed label and local log until its outside limits/dispatch are integrated.
Operator checklist: seal/revalidate externally; write descriptor, factory, ordered candidate CSV(s), folds/gap RDS; book every expected row's limits/build; retain independent reader answers/selectors locally.
Factory checklist: accept the verified copy and universe; declare strategy, features, opening and costs; contain no ingestion/measurement logic. Operator factories are trusted executable input.
Grid assumptions retained: positive integer n, trades from every candidate, seed 420, full retained pulse coverage; fees need not be zero and the non-zero-fee grid passed.
Walk-forward reference still assumes zero-fee long FIFO lots and annualized-return argmax; reconstruction reference assumes flat opening/fill-only/zero fees. Neither was relaxed or qualified here.
Reads lifecycle checker still requires trading work; independent answer sidecars and durable reader selectors remain owed. No claim is made for non-zero-fee walk-forward references.
Publish only the reviewed aggregate CSV (numeric cell ordinals, medians, counts, pass/refuse); it passed for two cells with counts 2 and 1. Descriptor/factories/CSVs/IDs/paths/answers/logs/raw records are operator-local and unsafe to publish.
Remaining: reads/counts/lifecycle and walk-forward descriptor integration, explicit builds/budgets, outside quietness, both outside rehearsals, reference qualification, and guarded-dispatch rehearsal. No commit/push/install/product-source/test changes.

## Part 2
Preparation only, on committed Part 1; stopped at 217 changed lines including this 28-line extension. No commit or registration.
Walk-forward, reads/lifecycle and counts now load the shared descriptor; synthetic preparation emits that same shape and execution consumes paths only.
Synthetic walk-forward input digest, candidate grid and independent held-out trade reference match the pre-change baseline; synthetic reads input digest and ws3_work string also match.
The original Part 1 synthetic work strings above remain unchanged; grid execution semantics were not edited in Part 2.
Build selection is explicit for outside inputs: trailing COMMIT MINUTES GIB; verified library marker and dependency checks remain. Guarded dispatch enforces booked limits.
Private F: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/walk-forward.R dispatch-run <LIB> <INPUT.rds> <CANDIDATES> <SCRATCH> <OUTPUT.rds> <COMMIT> <MINUTES> <GIB>`
Private G reader: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/reads.R dispatch-read <LIB> <INPUT.rds> <SURFACE> <SCRATCH> <OUTPUT.rds> <COMMIT> <MINUTES> <GIB>`
G lifecycle: replace `dispatch-read` with `dispatch-lifecycle` and SURFACE with `unused`; its grid must contain exactly one parameter row.
G counts: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/read-counts.R dispatch-run <LIB> <INPUT.rds> <SURFACE> <SCRATCH> <OUTPUT.rds> <COMMIT> <MINUTES> <GIB>`
Private G4: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/grid-phases.R profile <LIB> <DEPS> <COMMIT> <INPUT.rds> <GRID.csv> <OUT_DIRECTORY> 1 unused <MINUTES> <GIB>`
Phase checker: replace `profile` with `check`, and `unused` with the validated one-worker grid reference RDS; keep the two limits.
Operator additions: write folds/gap paths, optional integer seed (default 42), optional rule exactly list(metric="annualized_return", direction="max"); preserve the qualified population and window.
Reader additions: supply durable run_id, kind, answers path, instrument/point/points as the surface needs; session_id/promotion_run_id for session/promotion counts. Factories remain paths, including counts manifests.
Prepare independent full public answers locally; lifecycle uses a one-row CSV. No measured child builds or ingests the outside seal; all writes use fresh disposable copies.
Guarded rehearsal passed: Part 1 grid schedule, synthetic walk-forward, non-zero-fee outside reads, counts, lifecycle, two outside phase profiles and the independent phase checker.
The non-zero-fee stand-in walk-forward was rehearsed and correctly refused with `reference_zero_fees_required`; it is not qualified study evidence.
Outside errors, messages and warnings stay in local logs; known reference reasons propagate through guarded children as fixed console labels, with other failures labelled driver_error.
Both drivers refused wrong root, changed universe, short axis, missing root, builder callback, absent limits and instrument-bearing child error. Console disclosure checks passed.
Additional controls refused a walk-forward candidate-count mismatch, a reader full-answer mismatch and a non-argmax rule. New drivers do not accept expected-table rows; their argument/result association remains a later unit.
Named assumptions: `reference_zero_fees_required`, `reference_long_only_required`, `reference_complete_lots_required`, `reference_argmax_required` for the walk-forward independent reference.
Reconstruction's existing restrictions now have fixed labels `reference_fill_only_required` and `reference_flat_opening_required`; their conditions and reference arithmetic are unchanged.
Fee, complete-lot, argmax, fill-only and flat-opening refusal witnesses passed. Fill/flat controls use planted answer sidecars; they do not qualify real economics.
The long-only guard passed a direct negative-position witness. The real short-study control refused earlier because a test handle was unavailable; reaching the long-only guard through a complete short study remains unverified.
No zero-fee/long-only/flat-opening restriction was added to ordinary readers: they compare full independently prepared answers and the non-zero-fee rehearsal passed.
Part 2 code diff (added/deleted): common 5/4, reads 64/23, walk-forward 43/31, counts 5/4, phases 3/3, reconstruction 2/2; extension 28 lines.
Scratch preparation and refusal runners are operator-local under E:/ledgr-tmp/night-prep/33/part2/. Publish only reviewed aggregates; descriptors, factories, selectors, sidecars, logs and raw records remain unsafe to publish.

## Part 3
93 changed lines including this 18-line extension; no commit. Installed-build registry probe confirms eligible metrics: annualized_return, volatility, sharpe_ratio, win_rate, avg_trade; max direction only.
Owner's closing decision: accept annualized_return and sharpe_ratio with equal selection-only checks. Other eligible metrics still refuse reference_metric_unverified; malformed, min and ineligible rules still refuse reference_argmax_required.
Every walk-forward result and launch record, and the aggregate CSV, carries the same fixed selection_reference statement for both metrics: `Score values are computed by the package; only selection is recomputed.` Checkers require this disclosure; independent fill/lot checks remain unchanged.
Withholding/selection authority: installed ledgr_selection_rule_select, mirrored in [walk-forward-selection.R](../../../../R/walk-forward-selection.R), admits only finite DONE scores, excludes NA/NaN/Inf, and breaks exact ties by lowest radix candidate key. [Public no_selection documentation](../../../../man/ledgr_walk_forward.Rd) specifies previous parameters when all scores are ineligible, or no test before any prior selection.
Closing witness: outside three-fold Sharpe study passed with a qty=0 candidate's Sharpe withheld; every second-fold training Sharpe was withheld and previous parameters were reused. The reference now resolves that pair to the current fold's key, correcting its old cross-fold-key fallback defect. Neither metric's numerical values are independently recomputed.
Booked schema adds mode,selector,reference to cell,repetition,file,input,grid,workers,n,minutes,gib; workers=1. Use selector for reads/counts, unused otherwise; reference is the validated grid record for profiles, unused otherwise. Phase rows must be profile1.rds/profile2.rds for one input/grid group.
F: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/walk-forward.R schedule <LIB> <DEPS> <COMMIT> <INPUT.rds> <EXPECTED.csv> <OUT>` (mode=run, n=qualified population).
G reads: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/reads.R schedule <LIB> <DEPS> <COMMIT> <INPUT.rds> <EXPECTED.csv> <OUT>` (mode=read or lifecycle; lifecycle uses one grid row).
G counts: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/read-counts.R schedule <LIB> <DEPS> <COMMIT> <INPUT.rds> <EXPECTED.csv> <OUT>` (mode=run).
G4: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/grid-phases.R schedule <LIB> <DEPS> <COMMIT> <INPUT.rds> <EXPECTED.csv> <OUT>` (mode=profile, two rows, independent reference).
E remains `Rscript --vanilla dev/audit/ws3_ws9/night/measure/grids.R schedule <LIB> <DEPS> <COMMIT> <INPUT.rds> <EXPECTED.csv> <OUT>`; its table retains its original schema.
For every command replace schedule with schedule-check for the independent check invocation. Launch rows bind all booked fields; existing full reference checkers run, and known walk-forward answer/input/count sidecars are included in completeness.
Outside schedules/checks and booked-row controls remain as rehearsed. Closing controls reject a withheld candidate as winner, reverse-radix tie choice, wrong current-fold fallback pair and missing disclosure; min/malformed/other-metric rules refuse. Annualized default digest/grid/ordered trade work stayed unchanged, and both aggregates carry identical disclosure.
Short witness: installed availability-aware execution rejects opening/enlarging shorts (`ledgr_short_exposure_unsupported`), so all training candidates fail and no test handle exists; two stand-in populations produce fixed console `REFUSE reference_test_handle_unavailable`, with detail only in local logs, rather than reaching the long-only guard.
Short-study qualification remains blocked as stated; owner-authorized Sharpe selection is now enabled with disclosed package score values. Closing runners/evidence are under E:/ledgr-tmp/night-prep/33/closing/ and closing-v2/; publish only reviewed aggregates. No commit or open confirmation finding changes.
Closing diff: 42 changed lines (common 3/1, walk-forward 8/7, aggregate 7/2, report seven replaced lines); no package-source/test changes. Final private schedule/check commands above remain unchanged; aggregate command remains aggregate-33.R EXPECTED.csv RECORD_DIRECTORY OUTPUT.csv.
