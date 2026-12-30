# Preparation 26 closing report: short books

Part 26 only, branch `prep/ws3-short-books`; no commit, installation, registration or night-sheet edit. Balanced/affinity unchanged. One own R at a time; other sessions were allowed. No product files changed.
Delivered four draft protocol files plus `measure/short-book-audit.R`; workloads 160 lines, companion 151, protocol metadata 60 combined. Read the named sources, including the verbatim maintainer record; the decisions file's named settled-section heading is absent, so its C/Q7 rows were read directly.
Clock: `short_books -> short_series -> ws3_book -> ledgr_experiment, ledgr_run, ledgr_results(fills/equity), close`. Sum of 100 per-book clocks, including book 1; creation/seal/verified open and final snapshot close excluded. Reset overhead separately covers `ledgr_snapshot_close`, `ledgr_snapshot_from_df`, `ledgr_snapshot_open(verify=TRUE)` at 51.
The revision-3 economic helpers are sourced unchanged from the current integrated draft. Every trading book fills and has equal complete work; ordinary two-book probes agree across both pinned builds. Flat controls have zero fills and constant equity. Cash/aggregate position value are equity columns.

All walls below are rehearsal sizing, never measurement results. Raw outputs, replay scripts, manifests, refusals and logs: `E:/ledgr-tmp/night-prep/26/` (`sizing.csv`, `expected.csv`, `rehearsal/`, `negative/`).
| Observation | Whole-process wall seconds |
| --- | ---: |
| Integrated ordinary 100, `series-c2` | 111.035 |
| Integrated reset 100, `reset-c2` | 103.291 |
| Integrated reset count/storage 100, `audit-reset-c100` | 508.062, before logger buffer-growth correction |
| Baseline reset count/storage 51, `audit-reset-b51` | 64.004, corrected buffer |
| Integrated flat count/storage 2, `audit-flat-c2` | 7.564, corrected buffer |
| Profiles 10 ordinary, baseline / integrated | 8.942 / 14.513 |
| Profiles 10 flat, baseline / integrated | 8.483 / 11.741 |
| Earlier clock probes 2, baseline / integrated (tool walls) | 3.03 / 4.05 |
| Earlier count probes 2, baseline / integrated attempts | 4.757 / 7.317, 8.308 |
| Retained setup failures: parse / script edited while reading | 0.269 / 114.101; excluded from accepted manifest |

`SHORT CHECK PASS 9`: explicit manifest completeness/build/exit/input/work checks plus raw-call/count/commit reconciliation. Rehearsal series early/late medians: 1020.85/1151.13 ms/book, ranges 930.17-1532.44/1132.19-1213.41; full IQR/SD and reset distributions in `rehearsal/checked_summary.csv`. No paired inference.
69 planted copies refused: 23 clock, 26 audit, 8 raw-count/completeness/table, 5 flat and 7 main-check cases. These cover missing/reordered equity, nonfinite equity, empty trading fills, missing columns, lossless fill changes, unequal economics, input/dependency/build/thread/debug/RNG metadata, clocks, storage, missing commits/calls/results, duplicates, failed exits and cross-series work. Copies and actual refusals remain under `negative/`.
Actual boundary inventories are `audit-reset-c100_commits.csv` and `audit-reset-b51_commits.csv`: SQL, book, phase, connection, full owner, durable/temporary scope, and before/after interruption reachability for every occurrence. Nested DBI layers are counted once at SQL dispatch; memory-only connections and storage probes excluded.
Integrated boundaries: schema creation, ingest and seal commits; registration, restart/replacement, fold and finalisation transactions; schema/status/telemetry autocommits. Baseline: schema/ingest/seal, fold/finalisation transactions; registration/provenance, snapshot binding, feature/schema/status/telemetry autocommits. Temporary view/fill-table operations are explicitly separate. Reset repeats creation/seal boundaries on both builds.
No exact public stop exists on either side of each internal commit; whole-public-call stops or unsynchronised process termination cannot select them. Interruption controls remain owed; none injected. Minimal remedy: authorised before/after commit latches, then two stops per boundary occurrence plus persisted-state/reopen/retry/refusal checks; minutes unpriced, daytime/booked work (obligations 6/13, Q7).
Storage captured at 0/10/50/100 on integrated reset, 0/10/50 on baseline's 51-book rehearsal: physical rows by table/category, file/WAL bytes and used/free blocks, without forced checkpoints. Full baseline 100 remains a booked recipe. Both builds have two alternating, separate Rprof processes, ordinary and flat.
Still owed: exact exclusive phase and transaction/checkpoint costs, CPU-only version/diagnostic/feature-certification invocation counts (6/7/13/17). DBI owner counts and Rprof samples are available, not exclusive times or exact non-DBI counts. Smallest remedy: separately authorised counters/timestamps at `ledgr_run_registration`, `ledgr_diagnostic_initialize_run`/`ledgr_diagnostic_validate_run`, feature recording/certification, `utils::packageVersion`, DBI transaction/checkpoint entry/exit; at least one new untimed pass/build plus qualification, minutes unpriced.
Public-only observer discloses a separate connection's default 24 threads and requested debug-off startup; actual held-connection threads/private runtime debug flag remain inaccessible. Remedy is a read-only public disclosure, then one qualification/build; not implemented. Both pinned libraries and DuckDB 2.0.0 exist.
Shared gaps: the unchanged four-file harness freeze omits the sourced helper dependency; `WS3_HELPERS` alone does not freeze it. Resolve dependency capture/acceptance before reliance. `common.R` build/scratch/completeness helpers are reused; its R guard/supervisor conflicts with one-own-R, so rehearsals dispatch serially from PowerShell.

Commands below replace the C PENDING work only after accepted freezing/registration, qualified expected manifests, booked host admission and separate go-ahead. They are written, not run; the shared runner/checker are unchanged. No private input is needed. Full eight pairs, two resets/build and full-size counts/profiles await that slot; final logger's full-size integrated runtime needs sizing. No formal A/A record exists.
```powershell
$r='C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'; $p='dev/audit/ws3_ws9/night/measure/short-book-audit.R'; $d='dev/audit/ws3_ws9/protocol_draft/ws3-short-split-1'; $o='E:/ledgr-tmp/night-prep/26/booked'
$b='../ws3-ws9-env/lib-v0.2.2'; $c='../ws3-ws9-env/lib-5bec69a3'; $pin='../ws3-ws9-env/lib-duckdb-2.0.0'; $bc='7539be452ad15f5ee39e408d14c25f83aa58389b'; $cc='5bec69a3e7e5846789bbb221d46d12dae865450d'
New-Item -ItemType Directory -Force "$o/temp","$o/clocks","$o/audits","$o/profiles" | Out-Null
$env:TMPDIR="$o/temp"; $env:TMP=$env:TMPDIR; $env:TEMP=$env:TMPDIR; $env:R_LIBS=(Resolve-Path $pin).Path; $env:LEDGR_INTERNAL_DEBUG='0'; $env:WS3_SIDECAR="$o/clocks"
$env:OMP_NUM_THREADS='1'; $env:OPENBLAS_NUM_THREADS='1'; $env:MKL_NUM_THREADS='1'; $env:VECLIB_MAXIMUM_THREADS='1'; $env:BLIS_NUM_THREADS='1'
& $r --vanilla dev/bench/timing/runner.R "--protocol=$d" "--base=$bc" "--candidate=$cc" --label=short-split-26 "--out=$o/paired"
& $r --vanilla dev/bench/timing/check.R "--protocol=$d" "--record=$o/paired/attempt-1"
& $r --vanilla $p --mode=reset "--lib=$b" "--commit=$bc" "--pin=$pin" "--out=$o/clocks" --label=reset-base-1
& $r --vanilla $p --mode=reset "--lib=$b" "--commit=$bc" "--pin=$pin" "--out=$o/clocks" --label=reset-base-2
& $r --vanilla $p --mode=reset "--lib=$c" "--commit=$cc" "--pin=$pin" "--out=$o/clocks" --label=reset-candidate-1
& $r --vanilla $p --mode=reset "--lib=$c" "--commit=$cc" "--pin=$pin" "--out=$o/clocks" --label=reset-candidate-2
& $r --vanilla $p --mode=check "--out=$o/clocks" "--expected=$o/clock-expected.csv" --label=checked
foreach($reset in @('no','yes')) { & $r --vanilla $p --mode=counts "--lib=$b" "--commit=$bc" "--pin=$pin" "--out=$o/audits" "--reset=$reset" "--label=count-base-$reset"; & $r --vanilla $p --mode=counts "--lib=$c" "--commit=$cc" "--pin=$pin" "--out=$o/audits" "--reset=$reset" "--label=count-candidate-$reset" }
& $r --vanilla $p --mode=counts "--lib=$b" "--commit=$bc" "--pin=$pin" "--out=$o/audits" --prices=flat --label=count-base-flat
& $r --vanilla $p --mode=counts "--lib=$c" "--commit=$cc" "--pin=$pin" "--out=$o/audits" --prices=flat --label=count-candidate-flat
foreach($prices in @('ordinary','flat')) { & $r --vanilla $p --mode=profile "--lib=$b" "--commit=$bc" "--pin=$pin" "--out=$o/profiles" "--prices=$prices" "--label=profile-base-$prices"; & $r --vanilla $p --mode=profile "--lib=$c" "--commit=$cc" "--pin=$pin" "--out=$o/profiles" "--prices=$prices" "--label=profile-candidate-$prices" }
& $r --vanilla $p --mode=check "--out=$o/audits" "--expected=$o/audit-expected.csv" --label=checked
& $r --vanilla $p --mode=check "--out=$o/profiles" "--expected=$o/profile-expected.csv" --label=checked
```
Expected CSV schema: `cell,repetition,file,build,n,reset,flat,exit_status`; freeze planned cells/repetitions, bind 16 `slot_<pid>.rds` to the shared plan/raw rows and four named resets to shell exits. Missing/extra/nonzero observations refuse. Stop on every nonzero command; no retries. Restore caller environment after the slot. The commands do not change power/affinity and cannot bypass current host admission or the helper-freezing blocker.

## After the first check

Completed on merge `63dd64be7` over `88f596bc2`, without committing. Evidence/replay scripts: `E:/ledgr-tmp/night-prep/26/check1/` (original reproductions) and `check3/` (merged-helper qualification). This section supersedes earlier scope/readiness statements.
1. Reproduced: changed extra-book helper evaluated. Fixed: frozen SHA-256 pin, one raw-byte read, digest validation, parse/evaluate that same byte buffer. Refused: reviewer's changed helper before evaluation; a byte-identical copy at a different path passes.
2. Reproduced: four runs/360 equity rows accepted for two returned books. Fixed: outside-clock before/after run IDs, exactly one intended run, persisted runs/equity_curve/ledger_events counts matching public output, canonical counts in the work string. Refused: live extra-book helper at clock 1; changed persisted row count also refuses. Both real builds agree at 1/90/109 per book.
3. Completed: book 2 missing cash/positions_value with interior Inf now refuses through shared `ws3_work()` for missing columns; interior Inf alone refuses for a nonfinite pulse. Finite interior equity/cash/position changes also refuse via unequal full-series digests. Shared helper untouched; flat controls now also use shared `ws3_equity_digest()`, without duplicating its validator.
4. Reproduced: timed=false plus Inf clock accepted; profile with both artifacts absent accepted. Fixed: explicit manifest `mode` (clock/reset/counts/profile), mode/timed agreement, finite timed clocks, NA-only untimed clocks, required regular nonempty count/profile files and profile parsing. Refused: identical mode toggle, relabelled payload against expected clock mode, and missing profile artifacts.
5. Reproduced: original store reused at 51 accepted on replay. Fixed: retained intended/actual paths, absence before creation and zero-run state before books 1/51, distinct reset identity. Refused: same live false-open helper at 51 (intended reset file absent); duplicated retained store identity also refuses. Real 51-book reset passes.
6. Reproduced: nonexistent append table accepted with unchanged total. Fixed: shared grouped-count recomputation used by collector and checker; every group compared to raw calls. Refused: identical nonexistent-table reassignment on fresh counts output.
Positive requalification: companion checker passes nine observations: two-book and 100-book clocks on both builds, both flat controls, counts/profile and a 51-book reset. Every book's full-series digest is carried in its work; complete strings match across arms at both sizes (series digest `5ba25712ef97a92300496d32420993aa35290ec591478eeef936c82268bb7712`). All clocks remain `as.numeric(Sys.time())`.
Final line counts: workload 236 (76 over 160; retained byte/run/store/mode/group checks), companion 146, protocol 65, matrix 2, thresholds 2, report 68. Protocol metadata totals 69 (4 over 65). No checks cut.
Interruption and exclusive phase/transaction/checkpoint experiments remain proposed for deferral; no new observation type prepared. Finding 3 is cleared; formal registration, scheduling and night approval remain separate. No commit.
Renewed byte pin: `1dd65cb67385cb5ab498eee5fbf080b2fbe21de1fde7c438e91f3834169a2362`; frozen old pin refuses the merged helper (`old-pin-refusal.txt`). Original 69 planted cases, 23 mirrored baseline clock cases, six series defects and the first-check refusals rerun; copies/logs retained in `check3/`.
Sizing only: two-book baseline/integrated 3.381/4.465 s; 100-book 74.465/112.391 s; reset 51 baseline 39.417 s; counts/profile 2 integrated 9.809/4.588 s; flat 2 baseline/integrated 3.413/4.631 s. `work-strings.csv`, `expected.csv`, `finding3-refusals.csv` and replay scripts retain evidence; no timing verdict.

### Type-check helper pin renewal
On merge `9e4aad784` (helper change `87721f63b`), renewed the exact-byte pin to `373ec20e510cdf14a7c51287c39b59f6f3ec0241457cad416008892a593a9010`; the previous pin refused before renewal.
Ran one untimed two-book counts rehearsal per arm, serially: both complete work strings and each book's work are unchanged from `check3/` and equal across arms; companion checker passes both observations with NA-only clocks.
All 92 retained planted cases, 28 invalid-type cases, six economic-series cases and six first-check cases refuse again. Raw grouped-count and manifest checks were replayed; no performance verdict.
Evidence: `E:/ledgr-tmp/night-prep/26/check4/` (scripts, work strings, manifests, refusals). Only this report and the pin changed; shared helper untouched, path restrictions observed, no commit. Final lines: workload 236, companion 146, protocol 65, matrix 2, thresholds 2, report 74.

## Second correction round
On `e063fcce6`, reproduced all three reported passes before editing; retained scripts, copies and `before.csv`/`after.csv` in `E:/ledgr-tmp/night-prep/26/round2/`.
4. Missing seconds with integer-zero total now refuses. Require exactly one plain numeric seconds entry per book and scalar numeric series/reset clocks. Ten cases refuse: original plus short/long, character/logical/factor/list/matrix vectors and duplicate/partial field names; complete integer-zero vectors still pass.
5. Deleted reset run list now refuses. Require one exact `runs` field identical to `character()`. Six cases refuse: missing, empty numeric/list, populated character, duplicate field and partial field name; clean explicit empty character lists pass.
6. Exported CSV table-name change now refuses. Compare the entire CSV schema and grouped rows against recomputation from raw calls. Seven cases refuse: original plus missing/duplicate rows, changed count/phase, missing/extra columns; clean exports pass.
Fresh two-book timed rehearsals pass on both builds with identical per-book and complete work strings, unchanged from `check3/`; companion manifest check passes both. Retained clean counts, profile and 51-book reset controls also pass. All 23 targeted mutations refuse.
Changed only these validations and this report; path restrictions observed, one own R process at a time, no commit. Final lines: workload 246 (86 above 160, checks retained), companion 146, protocol 65, matrix 2, thresholds 2, report 82.

## Third correction round
On `f4d5b0544`, reproduced the full-zero/zero-total, one-zero/positive-total and zero-reset passes, plus `seconds_unused`. A stalled tool-clock fixture also made the old writer accept zero durations. Timed books now require one finite strictly positive numeric duration each; timed resets require a finite strictly positive reset duration.
All three zero cases and negative/NA/Inf neighbours refuse. Validator/helper/manifest reads now extract fields by exact names; renamed seconds and six neighbouring renamed-field cases refuse. Nineteen targeted record mutations refuse in total; no new observation machinery or unrelated hardening.
Fresh two-book rehearsals and the manifest checker pass on both builds with unchanged complete/per-book work strings. Retained clean counts/profile records (NA-only clocks) and the positive-duration reset pass. Deliberate rewrites beyond this bounded scope remain a limitation.
Evidence/replay scripts: `E:/ledgr-tmp/night-prep/26/round3/` (`before.csv`, `after.csv`, stalled-writer result, positive controls and work strings). Only requested validation/extraction changes and this report; path restrictions observed, one own top-level command at a time, no commit. Lines: workload 247 (87 over 160; checks retained), companion 146, report 88.
