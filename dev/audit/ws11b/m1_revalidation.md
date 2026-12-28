# M1 revalidation inventory

Agent-drafted by Claude. WS11b observed the Cut 58 baseline (`4bbd890d`,
product `e062efe0`). M1's accepted and planned work (handoff
`plan/m1-v0.3.0` `de2be069`, `dev/audit/m1/ws11b-handoff.md`; Cut 61
review `f9aa2f1e`; Cut 62 review `fc668128`; performance RFC `70ff12a2`)
changes behaviour that some WS11b observations rest on. Repeat these checks
on the integrated tree. Demonstrated current behaviour stays recorded in the
area READMEs; nothing here changes the WS11b baseline.

| Check to repeat | Baseline observation (WS11b) | Accepted forthcoming behaviour (M1) | WS11b evidence to rerun |
| --- | --- | --- | --- |
| Held-out test navigation | `wf$folds$test_run_id` then `ledgr_run_open()` works live and reopened; the INCOMPLETE test run of a PARTIAL fold refuses `ledgr_run_open()` on the bar clock (`ledgr_run_terminal_evidence_invalid`) | Cut 61 (WS123): verified reopening of incomplete runs; reopening separate from extraction | [navigation/recipes.R](navigation/recipes.R), [navigation/nav_probe.R](navigation/nav_probe.R) |
| Retry and refusal on an existing study | Not exercised beyond baseline refusals | Cut 61 (WS122): a refused retry preserves the entire prior study (grid and earlier scores), not just the error | navigation probes; never retry original studies, use disposable copies |
| Scoring failure, absent test, incomplete rate | Cut 58 comparison classes a recorded scoring error as `failed`, absent tests as `no_test` | Cut 64 (WS126): format transition must preserve Cut 58 scoring-error precedence | [navigation](navigation/README.md) C1-4/C1-5, Cut 58 `dev/audit/cut58/ws119/score_states.R` |
| Q6 extraction | `ledgr_candidate(review, 1)` fails with an unclassed tibble error; working route `ledgr_candidate(review$ranked, 1)` records the view as the population | Cut 63 (WS125): `ledgr_candidate(review, which)` by position and unique ID; preview size does not bound selection; an ordinal is no performance guarantee; moving an ID back to the original sweep can change the audited population and raise a protected conflict | [workflows/task5.R](workflows/task5.R), [surfaces/h4_sharadar.R](surfaces/h4_sharadar.R) (aggregates), [inventory/dispatch.csv](inventory/dispatch.csv) |
| Candidate admission and objectives | Objective filter refuses `ledgr_candidate()`; route is eligible IDs → filtered sweep → review → candidate; promotion records the filtered population but not the objective hash or ranking expression | Cut 62 (WS124): stricter admission; missing authority never improves eligibility; detached/filtered/reordered views remain usable | [surfaces](surfaces/README.md) H4 areas 2–3 |
| Stable-region eligibility | Not probed for interior gaps | Cut 62 under revision 66: interior failed levels refuse with a classed condition; edge exclusions may leave a valid contiguous rectangle | none in WS11b; WS12 example (revision 66) |
| Promotion audit equality | Three readers return identical records; promoted from review population or fold | Cut 62: equal walk-forward promotion retries keep the verified compact audit unchanged while the selected test carries error evidence | [navigation/promo_probe.R](navigation/promo_probe.R), [promotion_context/probe.R](promotion_context/probe.R) |
| Promotion-context reader (WS11b P1) | By-ID reader returns `NULL` for unknown runs and another snapshot's audit | WS11b proposal; overlaps `R/promotion-context.R` with Cut 62 | [promotion_context/probe.R](promotion_context/probe.R): all five cases |
| Partial-run metrics | Incomplete sweep and training candidates keep finite prefix Sharpe and volatility; excluded from selection | Performance RFC Q3/Q5 (Cut 64): admissibility classification and format | Cut 58 `dev/audit/cut58/closeout/repro_partial_sharpe.R`; [analysis/sweep.R](analysis/sweep.R) |
| Retained returns, equity, trades | Return projections reshape the panel or long table; `as.matrix(panel)` is not a method | Cut 65 (WS127): export consistency after Q1; mixed wide refusals, named stopped trades, owner status on returned trades | [surfaces](surfaces/README.md) H1 returns row; [analysis/sweep.R](analysis/sweep.R) |
| Direct diagnostic provenance and ordered identities | Cut 58 predates the M1 research repairs | Cuts 59–60 delivered on M1 branches; integrated evidence must show ordered identities and row/direct diagnostic provenance | [boundary/coupling.R](boundary/coupling.R) (ownership counts), Cut 58 WS119 harnesses |
| DSR and k-ratio usability | Default `ledgr_dsr(sweep)` refuses on correlated real candidates with a message naming an argument the user never supplied; `ledgr_k_ratio()` requires `periods_per_year` despite the sweep's metric context | Performance admissibility may change inputs | [surfaces](surfaces/README.md) H4 area 1 |

## Added after the independent challenge (registered M1 cuts at `4d2089b1`)

| M1 work | Repeat on integrated evidence |
| --- | --- |
| Cut 61 WS122 (LDG-3443) safe retry and publication preservation | Refused late retries on disposable copies; compare the entire prior study (grid, fold records, earlier scores); acquired-handle cleanup; keep publication rollback and zero-record interruption controls ([challenge/folds.R](challenge/folds.R)). Then build P5 on the integrated retry path. |
| Cut 61 WS123 (LDG-3444) verified incomplete reopen | Linked held-out reads on both clocks and a verified copy; PARTIAL, wrong-linkage and corruption controls. A P5 slot confirms the requested fold; `ledgr_run_open()` still verifies the run. |
| Cut 62 WS124 (LDG-3445/3446) admission and strict contiguous subgrid | Complete, detached, reordered and filtered populations; failed or stopped members; failed interior level, missing interior combination, valid edge subset, untried setting (revision 66). P2 print witnesses after the review and filter changes. |
| Cut 62 promotion equality and Cut 63 review extraction | Explicit position and unique ID from the full ranked view, independent of preview length; same population and compact audit across equal retries and all three promotion readers; a conflicting population still refuses. Rerun P1 [probe.R](promotion_context/probe.R) and the challenger's [scope control](challenge/promotion-scope.R). |
| Cut 64 performance admissibility and format | Fresh stores; DONE, PARTIAL, failed scoring with DONE and INCOMPLETE, unavailable tests, both clocks, ordered identities, row and direct diagnostic source; old formats refuse; copy and compact audit under the new format; P5 slots and `NULL` meaning on every fold state. |
| Cut 65 export consistency | Return, equity and trade access by explicit IDs, mixed wide refusal, named stopped trades with owner status, zero trades, unretained output; then reassess C9 projection consolidation per consumer. |
| P3 (no M1 overlap) | Replay [history_print/prototype.R](history_print/prototype.R) and [challenge/presentation.R](challenge/presentation.R) after implementation; no M1 dependency. |

After M1 integration, also rerun the six task scripts
([workflows/task1.R](workflows/task1.R) to `task6.R`) once, since every
task reads evidence that the coordinated format transition rewrites, and
regenerate [inventory/exports.csv](inventory/exports.csv) to pick up the Q6
method and any export changes.
