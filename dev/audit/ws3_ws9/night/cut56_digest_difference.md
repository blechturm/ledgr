# Why the Cut 56 sweep digest differs on the integrated build

Role: decision paper for the maintainer (question Q6b of
`measurement_decisions.md`), 2026-12-30. Drafted by Codex under
`codex_task_prep_25.md`; reviewed by the WS3/WS9 agent, whose note follows.

**Reviewer's note.** I compared the two per-candidate files myself
(`cut56_fields/base-sweep.csv`, `integrated-sweep.csv`): position, candidate
row, strategy parameter, execution seed, final equity and trade count are
equal at 1,000 of 1,000 positions; the candidate id differs at all 1,000
(for example `strategy_0f2c4d9cb1eb` becomes `c1bbdb10`). The owner named
below for the label, LDG-3437, commit `67690c1ee`, changes exactly that. One
limit the paper does not state: on this fixture no candidate closes a trade
(trade count 0 for all 1,000) and final equity takes three values, 1000 to
1006. "Economics unchanged" is therefore true but thin here. The digest was
built to pin the assembly workload, not to test economics; the parity
comparisons carry that.

Only candidate_id differs in the sweep digest: all 1,000 labels change. Economics, execution seeds and candidate order are unchanged. No possible behavioural difference appeared.

Compared base ed259ed09d3a11afc1d09ec6399ad7e741a5df32 with integrated 5bec69a3e7e5846789bbb221d46d12dae865450d, each in fresh sessions. The maintainer installed the base; its source marker was verified. Both packages report version 0.3.0.

| Differing field | Count and kind | Owner and reason |
| --- | --- | --- |
| Sweep candidate_id | 1,000 labels; identity | Cut 58, WS117, LDG-3437. Commit 67690c1ee replaces role-prefixed, twelve-digit row hashes with c plus seven digits of the strategy/feature pair hash. R/param-grid.R:164,318,346 implements the change; R/sweep.R:1236 copies the label into candidate_id. |
| Walk scores candidate_label, train | 18,000 score rows for 1,000 settings in two folds; identity | The same LDG-3437 change recomputes crossed-grid labels from complete pairs. These labels are outside the walk digest. |
| Walk snapshot_hash | One root; identity | Cut 57, WS111, LDG-3421, commit e8287b3bd. Rule 6 replaces rule 5 with the native manifest and typed evidence projection, changing content-identity bytes even on this synthetic fixture. |
| Walk experiment_hash | One key; identity | The same Cut 57 root change propagates through config$data$snapshot_hash (R/backtest-config.R:302) into the experiment payload (R/walk-forward-identity.R:166). |
| Walk session_id | One key; identity | The same Cut 57 change propagates through snapshot_hash and experiment_hash, both explicit session-payload inputs (R/walk-forward-identity.R:192). Other recorded session inputs agree. |
| Walk scores candidate_label, test | 18 score rows, two run IDs; identity | The same Cut 57 change: R/walk-forward.R:1266 constructs test-run IDs from the session prefix, fold and unchanged candidate key. These labels are outside the digest. |
| Walk test_runs slot names | Two names; identity/association | Cut 68, WS130, LDG-3455, commit 6717b3ef2. Unnamed slots become names 1 and 2, aligned to recorded folds. Both slots still contain live backtest handles; no missing slot occurs here. Outside the digest. |

Ticket addresses in inst/design/ledgr_v0_2_3_spec_packet/tickets.yml at integrated 5bec69a3e: LDG-3421 line 28932; LDG-3437 line 29715; LDG-3455 line 30073. The checkout's earlier register already contains LDG-3421 and LDG-3437; the integrated register records the later Cut 68 acceptance.

The other three sweep fields agree at all 1,000 positions: execution_seed is identity/seed derivation; final_equity and n_trades are economic values. Seeds derive from parameter hashes, not labels (R/rng.R:34). Neither workload reads ctx$run_id.

Sweep position, candidate_row and strategy n all agree, so the label mapping preserves order. There are zero shared sweep candidate IDs. Replacing only the base label vector with the integrated labels makes the entire four-vector native fact list identical.

All five walk digest vectors agree: two selected keys and 18,018 candidate keys, metric names, metric values and execution seeds. This includes economic final_equity and n_trades scores. Fold selection sources and score order agree. All 18,018 rows also match by fold/window/candidate key/metric. No candidate labels agree across builds, including the test-run IDs, so a label-matched comparison has zero shared rows.

Both sweep tables have 1,000 rows and 46 columns. All 46 column names, positions, storage types and classes agree. The walk score schemas also agree. This checks schema, not every value in all 46 sweep columns.

Native digest vectors were compared with identical(..., num.eq = FALSE); numeric vectors also agree as doubles, without tolerance. CSV doubles use 17 significant digits. cut56_fields/comparison.csv records counts; per-arm checks CSVs retain observed and historical expected digests. Both base digests match history; only the integrated sweep digest fails it. All preceding historical assertions pass on both builds.

The 69-line measure/cut56-fields.R evaluates the three historical definitions by name and returns facts immediately before the digest assertion. Historical files remain untouched. Two initial walk exports failed because the exporter requested candidate_id instead of candidate_label; both corrected captures completed. Supplemental walk-identity CSVs come from read-only session-header queries on those completed scratch stores.

A replacement sweep expectation would change the oracle to include the new generated labels. It would not authorize economic, seed, order or schema changes, nor change the walk expectation. No replacement expectation was written. Observed digests are evidence only.

Q6b remains the maintainer's decision. A future approved port must validate an arm/build-specific expectation, retain its actual digest, and return the approved common useful-work string. This explanation changes neither that mapping nor the historical oracle or 1.000 bounds.

Steps 1-5 complete, with installation supplied by the maintainer under the revised instruction. Step 6 was unnecessary: no intermediate arms were used or installed. Own R sessions ran serially. No timings, power-plan changes, product edits, commits or pushes.
