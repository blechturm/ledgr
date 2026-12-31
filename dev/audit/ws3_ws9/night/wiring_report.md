# Night sheet wiring

Both nights still require maintainer authorization. Night 1 is 302/604 and
night 2 is 334/668 provisional estimate/cap minutes, with 24 GiB per row.
The two additions outside the 334 are compatibility (12) and the realistic
second peak size (20). Pending splits share the existing allowances. The two start-up rows were removed on 2026-12-31 under budget decision 3 (reason in scope_table.md, row "J M4 startup totals"); findings 4 and 6 below describe the sheet before that removal.

## First correction round

| Finding | Disposition |
| --- | --- |
| 1 | Live preflight still refuses PENDING rows and absent registered folders. See the launch list. |
| 2 | Both V1 rows pass dev/bench/timing/protocols/ws9-verified-open-1 to the adapter and shared checker. The adapter forwards it to preflight and runner, and the pair checker resolves the same folder. Missing registration is intentional. |
| 3 | Cut 43 uses the required new base and needs the matching 2026-12-31 A/A record and observations. |
| 4 | The owner's exact four-command startup trial passed. worker_startup depends on the grid input, 10.csv and checked one-worker reference that synthetic_grids leaves in the same report folder. The row stays unchanged. |
| 5 | The retained-candidate requalification below is outstanding for the frozen reads-family pins and Cut 56 references. |
| 6 | Startup shares campaign D, so a later G4 or Cut 56 failure can skip startup even after G1 passed. |
| 7 | A shared-runner host failure can be reported as campaign invalidity, and a script row can skip the shared diagnostic checker after runner failure. |
| 8 | See scope_table.md. The reads row drops 14 daytime counts and 15 extra timed diagnostics (the five timed successive-point reads were put back after the confirmation; 108 commands). First written as: 14 daytime counts and 20 extra timed diagnostics. Reconstruction moves after F and E because campaign G retains the failure state across intervening rows (campaign_minimum.md:259, night.R:342,370). |
| 9 | An interrupted V1 attempt can leave the receipt beside the attempt and require the documented manual copy. |

## Evidence

Prior checks retained: V2 parent/check passed (14 main, four controls, two
traces), Schur economics passed on six observations, and short-book/grid/startup
checks passed on saved outputs after the inventory fix. Verified-opening pair,
v4 receipt and content tests passed. The older receipt test still uses the
superseded signature. The earlier Cut 56 provisioned-candidate check passed.
The owner's earlier synthetic trials completed 137 reads-chain commands in
6.3 minutes, eight reconstruction commands in 0.6 minutes and five combined
rolling/extraction/promotion commands in 1.3 minutes.
The public peak pair sizes exercise accepted Q11 scope. Realistic sizes and
their qualification remain owed. The five F commands combine workflows the
booking prices separately. V2 controls, traces and V1 fresh preflights still
need retained-build pricing. Rehearsal wall times are planning evidence.

The corrected shared-mode reads trial on 5bec69a3 passed all 103 commands in 4.9 minutes. The first trial exposed a quoting error in its last command. The corrected trial used a BOM-free copy of the exact sheet command.
The self-test passed all 16 cases. Both sheet dry-runs exited zero. Night 1 preflight reported the missing registered protocol as intended.
Evidence for this round is in E:/ledgr-tmp/night-prep/38/.

## Before a live run

| Order | Change or check | Confirmed code affected | Who | How long |
| --- | --- | --- | --- | --- |
| 1 | Approve the retained full commit and independent reuse/invalidation dispositions. Set candidate and install candidate-library with a matching SOURCE_COMMIT.txt. Approve cold inventory and price, reserve fit, Schur clock and B noise/reinstatement rules. | Settings and review | | |
| 2 | Done for night 1: ws9-schur-1, ws9-verified-open-1 and ws3-integrated-1 registered 2026-12-31, text unchanged (15538bc42; the copied protocol.md headers still say draft). Before every launch compare each registered folder with its draft under dev/audit/ws3_ws9/protocol_draft (diff -r, no difference allowed): schur.R, grids.R, reads.R and the verified-opening input builder and self-tests read the draft copies, so both copies must stay in place and equal. The shape cell aa-shape-cell=run_10x7200 is approved (campaign revision 4, Q13). Still to register: the two night-2 protocols. Original text of this step: Register dev/bench/timing/protocols/ws9-verified-open-1 for night1.csv:5-6 and dev/bench/timing/protocols/ws3-integrated-1 for :8-9. Set aa-shape-cell=run_10x7200 after approval. Verify the existing registered Cut 43 folder for :2. Independently qualify the Schur, short-book and Cut 56 draft protocols as named in their rows and bind their reviewed sources. | Registration and qualification. No driver edits in this round | | |
| 3 | For night2.csv reads, walk_forward and reconstruction_peak set reads-library to the retained install after requalifying the hard-coded build identities in measure/reads.R:8,79,124,152,187, read-counts.R:48, reconstruction-peak.R:19 and walk-forward.R:41,128. Regenerate qualified manifest digests, references and independent answers. | Yes, frozen drivers and evidence. Separate authorized work | | |
| 4 | Requalify the Cut 56 replacement-build pin and expected fingerprints/digests in protocol_draft/ws3-assembly-1/workloads.R:23,54 and its protocol reference material. Preserve accepted fields, economics and bounds. Set cut56-base-library and cut56-candidate-library to the pinned provisioned installs, cut56-dependency-library and R_LIBS to the declaration's dependency library. The row creates the one-row registry from the reviewed base-sweep reference and checks both archives and installs. | Yes, confirmed protocol expectations and evidence. Separate authorized work | | |
| 5 | Set cut43-inputs (CUT43_INPUTS) to the qualified rebuilt registry and check paired work labels. Set cut43-aa-record to E:/ledgr-tmp/ws3-ws9-cut64-base/aa/attempt-1 and cut43-aa-observations to E:/ledgr-tmp/ws3-ws9-cut64-base/aa-observations from the valid 2026-12-31 A/A on 1c07054f87229dcc99bc8fdce5f94f2b55b6da3a. Independently confirm the binding, digests and validity remain applicable. night1.csv:2 passes them as arguments 3 and 4 to gates.R:255-256. | Settings and evidence | | |
| 6 | Set cut33-inputs to the qualified V1 registry and freeze verified stores. Use fresh preflight on every authorized calibration/comparison attempt. Comparison needs accepted calibration. Set v2-duckdb to the qualified V2 version, short-base-library to the v0.2.2 install, duckdb-2.0.0-lib to the dependency pin with TTR 0.24.4 for reads and short books. For short books set LEDGR_INTERNAL_DEBUG=0 and OMP_NUM_THREADS, OPENBLAS_NUM_THREADS, MKL_NUM_THREADS, VECLIB_MAXIMUM_THREADS and BLIS_NUM_THREADS to 1. | Settings and evidence | | |
| 7 | Resolve h1_record (observer controls and approved attempt), sampler_neutrality (observer and unsampled range), synthetic_grids_remaining (qualified private profiles and sampler disposition), worker_startup_remaining (dedicated phases disposition and retained materiality evidence), sharadar_grids, reads_private and walk_forward_private (qualify and supply the operator descriptors in Private rows). Account for accepted additions and deferred work in scope_table.md and supply an authorized executable sheet with every placeholder resolved. | Pending rows need qualified commands or recorded scope disposition | | |
| 8 | Book no inner limit of a guarded launch above 35 minutes anywhere (the large private slots stand at 30 until the private rehearsal prices them; see the owner's notes on the private rows). Obtain the specific night go-ahead. Supply --plan and fresh E: --report, verify mains, Balanced at entry, min-free-gib (default 8) and min-disk-gib (default 20), no foreign R, and disabled sleep/updates. Finish the untimed two-arm label comparisons against calibration before the window. | Operator settings and qualification | | |
| 9 | In the morning, inspect steps.csv and not_reached.csv even when exit status is zero. Inspect restore status, failed steps and per-command/attempt records. Replay shared checkers and obtain disposition before any retry. For every published observation from reads, reconstruction_peak and walk_forward, run its reads.R, reconstruction-peak.R or walk-forward.R with arguments check LIB OUTPUT unused FRESH_SCRATCH CHECK_REPORT. Require each replay's digest verification and workload checks to pass before accepting those three rows. | Existing check modes and reports | | |

## Trial starts for the owner

Use a fresh E: report path with night_row_trial.R. The launcher leaves the
host unchanged. Harness stages still require their own host admission.

| Row | Settings or blocker |
| --- | --- |
| schur_fold | candidate=5bec69a3e7e5846789bbb221d46d12dae865450d candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3. For the plain trial set WS9_SCHUR_OBSERVATIONS to the trial's report/schur_fold/observations directory path. The launcher creates it. |
| verified_open_v2 | candidate=5bec69a3e7e5846789bbb221d46d12dae865450d candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3 v2-duckdb=2.0.1. |
| short_book_split | candidate=5bec69a3e7e5846789bbb221d46d12dae865450d candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3 short-base-library=<home>/ledgr-wt/ws3-ws9-env/lib-v0.2.2 duckdb-2.0.0-lib=<home>/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0. Use the thread/debug settings above. |
| synthetic_grids | The whole row needs the qualified provisioned Cut 56 build pair. |
| b_aa | The registered ws3-integrated-1 protocol is absent. |
| b_compare | The registered ws3-integrated-1 protocol is absent. |
| cut43_gate | The row needs the operator-held qualified Cut 43 input registry. |
| verified_open_calibration | The registered ws9-verified-open-1 protocol is absent. |
| verified_open_comparison | The registered ws9-verified-open-1 protocol is absent. |

## Private rows

All three rows use the frozen private drivers. Set `<candidate>` to the
commit recorded by `SOURCE_COMMIT.txt` in `<candidate-library>` and
`<duckdb-2.0.0-lib>` to the pinned dependency library, including TTR
0.24.4. Use a fresh private E: report directory. The inventory helper
writes the drivers' expected CSV before measurements start. The existing
sheet estimates and outer limits still apply.

| Row | Commands by driver and mode | Operator descriptors |
| --- | --- | --- |
| sharadar_grids | 1 inventory, 1 grids schedule, 1 grids schedule-check, 1 aggregate-33. The 24 guarded runs are 10 candidates x 1/2/4 workers x five on the regular window, five at 10/four on the five-year window, three single 100-candidate runs at 1/2/4, and one 1,000/four on the five-year window. | `<grid-descriptor>` and `<grid-descriptor-5y>` each name an RDS list with `input` (the frozen sealed-store descriptor, including the independent run ID) and `grids` (a named character vector of qualified CSV paths). Use names `10` and `100` for the regular window, `10` and `1000` for the five-year window. The helper materializes the driver's descriptor and inventory in the private tree. |
| reads_private | 1 descriptor inventory, 1 reads schedule, 1 reads schedule-check. Five guarded lifecycle runs and five fresh runs for each of the R1 surfaces (overview, completion, valuation, actions and sizing). Each R1 run includes its repeat. | `<reads-descriptor>` names the sealed lifecycle descriptor with a one-row parameter grid. `<reads-largest-descriptor>` names the descriptor for the largest durable run with its independent answers and reader selectors. Section 4, G (campaign_minimum.md:89) specifies R1 and its repetitions. The task 40 owner disposition assigns this run and the five surfaces listed in codex_report_prep_28.md:32 to this row. |
| walk_forward_private | 1 inventory, 1 walk-forward schedule, 1 walk-forward schedule-check, 1 aggregate-33. Two guarded runs. | `<walk-descriptor>` names the sealed study descriptor with the full grid, 26 qualified folds, gap control, and study seed and selection rule. |

Each guarded launch is booked at 24 GiB. The inventory gives grid workers up to 10
minutes for ten candidates and 30 for the larger slots, reads workers up
to 10 minutes, and walk-forward workers up to 15 minutes. The night runner
enforces each row's overall limit. Grid uses the frozen driver's booked
file names, work evidence and parity checks. Grid and walk-forward expose
only the aggregate CSV and fixed console labels to agents. Reads exposes
only each run's clock CSV and fixed console labels. Result files and all
other files in the reads output tree are private.

The stand-ins came from prepare_private.R and its synthetic variants, using
three instruments and 24 bars per instrument. The reads fixture used one
parameter row for lifecycle and synthetic durable-run oracles for R1. The
walk-forward fixture used one candidate, three folds, zero fees and a gap
control. The grid fixture used the same short synthetic seal for both
window slots.

| Synthetic row trial | Outcome |
| --- | --- |
| reads_private | Exit 0 in 95.5 s. All three commands exited 0, covering five lifecycle and 25 R1 observations. |
| walk_forward_private | Exit 0 in 46.0 s. All four commands exited 0, and the aggregate reports both observations passed. |
| sharadar_grids | Exit 0 in 147.9 s. All four commands exited 0. The aggregate passed all eight cells and all 24 observations, including the 1,000-candidate slot. |

The initial grid launcher exited 1 before any command under the C locale.
Under Windows UTF-8 the first grid chain then exited 2 in 72.1 s at
schedule (driver exit 1), after the 20 ten-candidate observations. The
60-minute inner guard caused a Windows polling timeout overflow. The full
trial above used the corrected 30-minute guard and a fresh report folder.

night_selftest.R --dry-run exited 0 in 185.3 s. The night2.csv dry-run
exited 0 in 31.6 s with simulated host admission and all three private
steps at dry_run_pass. All runs were serial and together took under 15
minutes. Trial evidence is under E:/ledgr-tmp/night-prep/40. No grid slot
was omitted. The actual private windows, durable run and 26-fold study
were outside this synthetic rehearsal.

Owner's notes on the private rows (2026-12-31). (1) The inner time limit of a guarded private launch cannot exceed 35 minutes: common.R passes its backstop timeout to processx::run in milliseconds where that function takes seconds, so the backstop is a thousand times too long and overflows on Windows above 35 minutes (the session met this at 60 and wired 30). The same line is in the public set, where limits stay at two minutes and nothing overflows. Consequences: the backstop never fires in either set and the time limit rests on tools/guarded_run.R and on the night runner's row limit; a private slot that needs more than 30 minutes would be stopped. Not changed: the private set is frozen at 2ff9c5a20. The private rehearsal has to show whether the 100-candidate and 1,000-candidate slots fit; if not, a one-token correction goes to the maintainer. (2) reads carries 25 and reads_private 15 of the 40 G minutes; the five minutes for the 25 reads on the operator-held largest run are the owner's provisional share of R1. (3) The private counts driver writes a statements table; it is not an aggregate and stays unopened. (4) Morning step for reads_private: read only the per-run clock files, and only through night/read_private_clocks.R <report>/reads_private, which prints a file only when its columns are exactly the expected timing columns; the result files, logs and launch files stay unopened; on a failure only the fixed label and exit status are read.
