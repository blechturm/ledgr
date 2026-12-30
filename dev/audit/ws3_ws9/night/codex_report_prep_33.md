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
