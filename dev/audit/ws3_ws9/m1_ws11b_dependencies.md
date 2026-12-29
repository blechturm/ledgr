# M1 and WS11b dependencies for WS3, WS9 and C3

Read-only extraction, 2026-12-28. Base for comparison: `release/v0.3.0` at `4bbd890d`
(product identical to Cut 58 `e062efe0`, schema 136). Nothing was run. No M1 or WS11b
tree was edited. Citations are `<branch>:<path>#Lnn`. Statements marked **(inferred)**
are my reading, not text from their documents. Statements marked **(my reading of base)**
come from the base source at `4bbd890d`, not from M1.

**Update, 2026-12-29.** Since this extraction: Cuts 61 and 62 are accepted
and registered on `plan/m1-v0.3.0` at `4d2089b1` (WS122 and WS124 in
implementation), so section 2's "reservations, not registered" is out of
date for those two. WS11b's synthesis and implementation proposal are
accepted at `84b542ec`, with Cuts 66 to 68, WS128 to 130 and LDG-3452 to
3455 reserved (history-frame integrity and sweep presentation;
snapshot-scoped promotion-context reader; fold-aligned `wf$test_runs` and
stored sequence validation) and the C10 core and companion boundary decided.
The release branch is at `4168ab82` (revision 66, design text only). The
rest of this file is as extracted on 2026-12-28.

Both tracks are live. `plan/m1-v0.3.0` moved from `cd928386` to `de2be069` while this was
written. WS11b has one commit (`fa94c380`) and 51 untracked evidence files. Recheck tips
before relying on any row below.

## 0. Branch map

| Worktree | Branch and tip | Base | What it adds |
| --- | --- | --- | --- |
| `m1` | `audit/m1-v0.3.0` `a6da27b7` | `d22beb29` (pre Cut 58) | Stage D audit, lifecycle trace, ownership map, terminal publication spike, WS3/WS9a referral. Docs and scripts only. |
| `m1-research` | `fix/m1-research-evidence` `d0534fba` | `d22beb29` | Cut 59 (closed). Product change. |
| `m1-metadata` | `fix/m1-direct-source` `37ec38dd` | `d22beb29` | Cut 59 plus Cut 60 (closed). Product change. |
| `m1-reopen` | `fix/m1-incomplete-reopen` `52456ee4` | `d22beb29` | Accepted RFC and staged proposal for retry and reopening. Despite the `fix/` name it holds no product fix. |
| `m1-eligibility` | `rfc/m1-performance-eligibility` `70ff12a2` | `d22beb29` | Accepted performance admissibility RFC, ten probes. No product change beyond Cuts 59-60. |
| `m1-integration` | `integration/m1-v0.3.0` `346216d7` | `e062efe0` | All of the above merged onto Cut 58. Lifecycle recount on schema 136. Proposed allocation of Cuts 61-65. |
| `m1-plan` | `plan/m1-v0.3.0` `de2be069` | `e062efe0` | Integration plus the reservation and WS11b handoff note. |
| `m1-cut61` | `plan/m1-cut61` `f9aa2f1e` | `e062efe0` | Cut 61 proposal and provisional cut review. No code. |
| `m1-cut62` | `plan/m1-cut62` `fc668128` | `e062efe0` | Cut 62 proposal and provisional cut review. No code. |
| `ws11b` | `audit/ws11b-v0.3.0` `fa94c380` | `4bbd890d` | Baseline and environment committed. Evidence for inventory, workflows, navigation, analysis, surfaces, boundary untracked. No findings README yet. |

Product code on the M1 integration differs from the base in exactly two R files
(`R/business-objective.R` +33, `R/sweep-retention.R` +7), two topic test files, one help
file and eleven contract lines (`integration/m1-v0.3.0:dev/audit/m1/integration.md#L18-L22`,
confirmed by `git diff --stat 4bbd890d...346216d7 -- R`). Nothing from M1 is on
`release/v0.3.0` yet.

Naming trap: M1's "performance admissibility" is about strategy performance statistics
(annualized return, volatility, Sharpe on stopped runs). It is not about runtime
performance evidence.

## 1. M1 run-lifecycle findings relevant to cost

### 1.1 Sources

| Item | Source |
| --- | --- |
| Count table and commentary | `audit/m1-v0.3.0:dev/audit/m1/lifecycle.md#L1-L80` |
| Script | `audit/m1-v0.3.0:dev/audit/m1/lifecycle.R#L1-L54` |
| WS3/WS9a referral | `audit/m1-v0.3.0:dev/audit/m1/followup/referrals.md#L1-L28` |
| Findings D2, D3 | `audit/m1-v0.3.0:dev/audit/m1/README.md#L21-L22` |
| Recount on schema 136 | `integration/m1-v0.3.0:dev/audit/m1/integration.md#L113-L119` |

### 1.2 Exact numbers

Quoted from `lifecycle.md#L12-L24`:

| Calls | Fresh | Repeat DONE | Restart | Recover | One-candidate memory sweep |
| --- | ---: | ---: | ---: | ---: | ---: |
| store_open | 1 | 1 | 1 | 1 | 1 |
| store_assert_current | 18 | 4 | 18 | 19 | 20 |
| run_database / actual database lookup | 101/3 | 20/1 | 111/1 | 74/1 | 40/1 |
| schema signature / normalized catalogue | 1/2 | 1/0 | 1/0 | 1/0 | 0/0 |
| snapshot_ensure_verified / snapshot_hash | 2/0 | 1/0 | 2/0 | 3/1 | 2/0 |
| run_registration / run_config_read | 1/1 | 1/1 | 1/2 | 1/2 | 0/0 |
| run_completion_read | 0 | 0 | 1 | 2 | 0 |
| restart_nonterminal / clear_attempt | 1/0 | 0/0 | 1/1 | 0/0 | 0/0 |
| diagnostic_initialize_run / summary_write | 2/3 | 0/0 | 1/2 | 0/0 | 0/0 |
| validate_execution_spec / fold_envelope | 2/1 | 0/0 | 2/1 | 0/0 | 2/1 |
| recover_run / run_finalize | 0/1 | 0/0 | 0/1 | 1/0 | 0/0 |

So the maintainer's three observations are confirmed: 18 marker checks on a fresh
committed run, 20 on a sweep, two diagnostic initializations on a fresh run.

### 1.3 Build, fixture and counting method

- **Build.** Original: private install of `d22beb29` (package tree equals `e2caaa78`,
  the Cut 57 close), Windows x64, R 4.6.1, DuckDB 2.0.1, debug off
  (`referrals.md#L3-L6`). Reproduced on the installed merge `e4bcaa6f` (Cut 58 plus
  Cuts 59-60, schema 136): "The [lifecycle trace](lifecycle.R) reproduced 18/4/18/19/20
  marker checks for fresh/repeat/restart/recover/sweep and two fresh initializations."
  (`integration.md#L113-L115`). The cited source files are byte-identical between
  `d22beb29` and `4bbd890d` except `R/walk-forward.R` and `R/run-store.R`
  (my check with `git diff --shortstat`), so M1's line numbers hold at the base.
- **Fixture.** "Four bars, one local store, no features, prepared experiment, debug off."
  One instrument A, closes 10,10,12,11, cash 1,000, constant target 2, zero costs. Four
  `ledgr_run()` calls in order on one snapshot, then a one-row named sweep with empty
  strategy parameters and default retention (`referrals.md#L6-L9`).
- **Method.** Base R `trace()` on 21 internal `ledgr_*` functions in the namespace, with
  a tracer that records `sys.calls()` (`lifecycle.R#L11-L20`). "trace counts include
  nested calls up to public return, exclude later result reads and close."
  (`lifecycle.md#L4-L5`). Restart follows an injected pre-fold error. Recover follows an
  injected finalization error. Both start from FAILED. "This models failure boundaries,
  not process death."
- **Elapsed time: not measured.** "These are call counts with warm-state effects. Do not
  time traced runs." (`referrals.md#L13`). "Counts alone do not admit an optimization."
  (`lifecycle.md#L80`). "No speedup estimate, cache, weakened check, new campaign or H110
  trigger." (`referrals.md#L28`).
- **Scale.** One tiny shape only. No count by pulses, instruments or store size.
- **Per-caller breakdown is not committed.** `lifecycle.R#L26` prints a table of the last
  three `ledgr_` frames for each marker, verification and database hit at run time. That
  output is not in any M1 file. Rerun the script to get it.

### 1.4 What performs each check, and what M1 says it protects

| Operation | Where (base line numbers) | M1 on what it protects | M1 on reuse |
| --- | --- | --- | --- |
| Marker check `ledgr_store_assert_current` | Body `R/store-gate.R#L129-L201`. One `SELECT *, typeof(COLUMNS(*))` on `ledgr_schema_metadata` per call (**my reading of base**, L140-L143). | "R/store-gate.R:129-201 reads markers, not economic content." Classed refusal of old, new or foreign stores. | "Do not equate 18 with 17 redundant checks. Preserve checks after callbacks, on new public calls, attachments and independent reads." |
| Hold then register pair | `ledgr_run_experiment` holds at `R/backtest.R#L168`. `ledgr_snapshot_connection` asserts at `R/snapshot.R#L62` or `#L67`. `ledgr_store_register` asserts again at `R/snapshot.R#L113`. | "checks on connection and immediately again on register, even before a duplicate registration becomes a no-op. Five register checks on fresh, six on sweep. The adjacent pair has no intervening user code in ordinary usage." | The only named candidate. "Isolate adjacent same-connection hold/register pairs without intervening user code." |
| Other marker checks | "Other checks include axis, bars, header, borrowed run store and source binding." Static call sites at base (**my grep, not M1's breakdown**): `ledgr_store_open` `R/store-gate.R#L262`, `ledgr_run_fold_impl` `R/backtest-runner.R#L360`, `ledgr_run_store_open` `R/run-store.R#L20`, `ledgr_run_store_fetch` `R/run-store.R#L79`, `ledgr_validate_schema` `R/db-schema-validate.R#L18`, `ledgr_experiment_store_version` `R/experiment-store-schema.R#L7`, `ledgr_bind_source` `R/snapshot-source.R#L163,L194`, `ledgr_recover_run` `R/derived-state.R#L24,L26`. | "New public entry, callback, writable gap, attachment, changed catalog, source or connection requires independent admission. A marker is distinct from content proof." | None proposed. |
| Schema validation | `R/db-schema-validate.R#L27-L40,L382-L414` | "checks a catalogue signature on each durable invocation. First normalizations compare expected and actual schemas." | None. |
| Database qualification | `R/snapshot-source.R#L16-L50` | "caches qualified database metadata, so helper counts are mostly attribute reads." 101 helper calls, 3 real lookups on fresh. | Already cached. |
| Snapshot verification | `R/snapshot-verification.R#L100-L166` | "rechecks the envelope and can reuse a verified root. Forced recovery actually hashes. Do not cache proof across these boundaries." | None. |
| Registration | `R/run-registration.R#L53-L152` | "validates identity and source, including existing rows. It forces preparation for non-DONE before recovery routing." | "Investigate prepared history cost even on recovery, not strategy replay." |
| Recovery routing | `R/backtest-runner.R#L370-L410,L462-L497`, `R/derived-state.R#L22-L33` | "A routing read cannot authorize publication. A second config read may concern stored evidence at a different boundary. Retain until separately attributed." | None. |
| Diagnostic initialization 1 | `ledgr_run_registration` at `R/run-registration.R#L154-L183` (call at L179) | "Fresh CREATED must already be readable on interruption. Registration writes zero coverage and empty summary transactionally." | Keep. |
| Diagnostic initialization 2 | `ledgr_run_restart_nonterminal` at `R/run-resume.R#L23-L58` (call at L48) | "writes them again unconditionally after optional opening and feature rows, which do not themselves add logical diagnostics." | "Candidate saving is only the second fresh initialization. It is not a validator. Check interruption, concurrent access and callback windows between transactions before relying on registration." |
| Cost of one initialization | `R/diagnostic-codec.R#L8-L35` | "Each costs an upsert, summary construction and hash, delete and append." | See above. A third call site exists for preparation-failure cleanup at `R/backtest-runner.R#L493` (M1: "retry preparation-failure cleanup at backtest-runner.R:485-497"). |
| Summary writes (3 on fresh) | Two from the initializations, one final at `R/output-handler.R#L160` **(inferred from call sites)** | "Final summary reflects actual output." | Keep the final one. |
| Spec validation twice | `R/execution-spec.R#L136-L149`, `R/fold-loop.R#L51` | "Construction and independent fold admission can see different input, including a modified spec. No demonstrated material saving. Keep entry refusals." | None. |
| Memory-sweep diagnostics | `R/fold-loop.R#L971-L1106`, `R/output-handler.R#L15-L32,L317-L321` | "Even memory sweeps lay out and expand diagnostics before keep filtering ... They owe the retained reasons, order and sequence gaps, but pay for some discarded fields. Profile separately from durable publication." | Open question for WS3. |

### 1.5 Equity finalization: M1 has not traced it

Macro plan revision 64 (2026-12-28) extended the M1 lifecycle review "through equity
finalization" (`release/v0.3.0:inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L1802-L1808,L3961-L3967`).
I found no M1 document that answers it. The only M1 evidence is:

- The call count `recover_run / run_finalize` = `0/1` on fresh (`lifecycle.md#L24`).
- One ownership row: "E returns used prefix for finalization (1168-1181). No publisher
  equity reconstruction" (`audit/m1-v0.3.0:dev/audit/m1/ownership.md#L20`).

A search of every M1 worktree for `equity_curve`, `prefix_commit`, `prefix_merge`,
"revision 64", "small fill", "temporary table" and "feature cells" in `dev/audit/m1` and
both spike folders returns only fixture scripts. `audit/m1-v0.3.0` predates revision 64.
Treat the equity-finalization counts as **not delivered**. Ask M1, or count it in WS3.

Starting point, **my reading of base** `R/run-finalize.R`, for a fresh run whose fold
supplies the exact achieved prefix:

| Step | Lines | Runs on a fresh run? |
| --- | --- | --- |
| Build the equity data frame from fold records | L149-L178, called L379 | Yes |
| Validate completion | L382-L384 | Debug only |
| Normalize current rows (calendar `match`, monotone check, numeric coercion) | L199-L235, called L318-L323 | Yes |
| Read prior equity rows | L326 or L344 | No. Skipped when the current timestamps equal the expected prefix (L341-L345). |
| Merge: `rbind(prior, current)`, `order`, `duplicated`, exact-prefix compare | L259-L309 | Yes, with an empty prior |
| `DELETE FROM equity_curve WHERE run_id = ?` | L354-L358 | Yes, unconditional, deletes nothing |
| Append merged rows | L359-L361 | Yes |
| Status write in the same transaction | L362, L393-L396 | Yes |

How the caller establishes freshness: it does not. There is no fresh flag. The prior
read is skipped only because the supplied rows already equal the expected prefix. A
restart that reruns from pulse one takes the same path **(inferred)**.

### 1.6 Terminal publication measurements (the one place M1 measured time)

Source: `audit/m1-v0.3.0:dev/spikes/terminal_publication/closeout.md#L31-L50`,
`inventory.md#L22-L38`, `evidence/measure.csv`. Verdict: inconclusive, keep the current
publisher. Paired medians in milliseconds, A is the installed path:

| Workflow | A publication | A total | Publication share (my arithmetic) |
| --- | ---: | ---: | ---: |
| Run cold | 294.8 | 1995.6 | 15% |
| Run warm | 294.7 | 1219.8 | 24% |
| Sweep cold | 20.0 | 1262.6 | 2% |
| Sweep warm | 19.7 | 468.6 | 4% |

Limits stated by M1: "Four alternating pairs on 8 x 257." "Process peaks are cumulative,
jobs shared a host with Cut 58 tests, and one shape cannot bound native or wide-workload
costs." "These are diagnostic observations only. WS3 should separate terminal writes and
validation from earlier setup in its own clocks." Clock boundaries: cold includes
creating and sealing the snapshot; both include experiment setup, execution and
materializing fills and equity (run) or retained returns and closed trades (sweep);
process start and compilation are outside. Build `d22beb29`. Not an authoritative
baseline.

Two parity facts from the same spike that WS3 needs:

- "one product-generated sweep ID supplied to both arms because sweep.R:1202-1210
  includes wall time." Sweep IDs differ between otherwise equal runs.
- "A sweep always requests Inf (sweep.R:1722), so the finite memory prefix uses the same
  handler directly." Wide appends split at 65,278 + 514 rows for 65,792 fills.

### 1.7 Other M1 findings on repeated work, connections and transactions

| Finding | Source | Note for WS3/WS9a |
| --- | --- | --- |
| Connection retry: "The default 50 attempts each collect garbage and sleep 50 ms on failure, including the final one. Up to 2.5 seconds of requested sleep plus GC and driver time. No such sleep on first success. No lock contention or field frequency measured." | `audit/m1-v0.3.0:dev/audit/m1/residual.md#L61-L75`, code `R/store-gate.R#L230-L267`, `R/public-api.R#L10-L40,L64-L83` | "If WS9a sees material failed-open cost, isolate permanent driver errors and final sleep ... before changing policy." A failed open inside a timed region adds seconds. |
| Registration uses two transactions on purpose | `residual.md#L78-L79` | "Removing its second transaction risks orphan opening anchors." |
| One fold transaction; exception diagnostic is written after rollback | `ownership.md#L6,L26,L40-L43` | "Do not infer empty stores from FAILED." |
| Publication writes split at 65,536 rows, also for a single wide pulse | `ownership.md#L26` | Count appends, not only rows. |
| Fold copies: "Cut 27's explicit_state/README.md showed P5-only copying up to 1.40x ... Neither is a current-build benchmark." | `ownership.md#L49-L51` | Historical only. |
| H110 filter validation timing | `README.md#L41-L42`, macro plan `#L1926-L1931` | "No filter timing experiment performed." Reopens only if integrated WS3 or WS9 evidence shows material cost from repeated validation. That trigger is ours to fire or not. |
| Code-size counts (fold envelope 1,134 lines, 112 nonlocal assignments) | `audit/m1-v0.3.0:dev/audit/m1/followup/revision61.md#L50-L62` | "These are syntax counts, not execution frequencies." "No performance inference." |

What M1 asks of the receivers (`referrals.md#L17-L27`, `lifecycle.md#L72-L78`):

- WS3: "isolate the five hold pairs, empty summary rewrite, preparation and terminal
  phase in 12x90_N100. One sweep, one grid and 100 durable books retain different
  evidence."
- WS3: "attribute upsert, build, hash, delete and append in independent short runs."
  "Check interruption on both sides of each commit."
- WS9a: "owns driver setup, module allocation and verified opens." "separate DuckDB
  connection, marker SQL, driver and proof costs on local and split stores." "measure
  cold and repeated inspection on Cut 58 with proof counts, metadata retrieval, rows
  decoded versus used, elapsed and peak memory. Separate source verification from
  opening a connection."
- Both: "Recount after integration." "Use the shared timing protocol only if a receiving
  investigation is opened." Credit Cut 56 candidate assembly, the Cut 57 verified-open
  exception and WS113.

## 2. M1 cuts 59 to 65

The maintainer's summary is right on scope. Corrections:

1. Cuts 59-60 are **closed and implemented**, not planned, but only on M1 branches. They
   are not on `release/v0.3.0`. Cut 59 also validates ordered return-panel candidate IDs,
   not only diagnostics.
2. Cuts 61-65 are **reservations, not registered cuts**. "These reservations do not
   register work." "No schema number is reserved."
   (`plan/m1-v0.3.0:dev/audit/m1/ws11b-handoff.md#L3-L6`). The largest ticket in any M1
   register is LDG-3442.
3. Only Cuts 61 and 62 have proposals, both draft with provisional reviews awaiting
   maintainer acceptance. Cuts 63-65 exist only as rows in the allocation table.
4. Cut 61 holds two separately closed workstreams. Cut 64 is the only planned format
   transition.

| Cut | Scope | Status | Files and functions | Stored format or schema? | Reader or publication path? | Run, sweep or walk-forward lifecycle cost? | WS3/WS9 measurements that go stale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 59 (WS120, LDG-3440, 3441) | Ordered panel IDs must match matrix columns. Diagnostic summary rows must name one panel source. | Closed 2026-12-27. Implemented on `fix/m1-research-evidence`, merged in `integration/m1-v0.3.0`. Not on release. | `ledgr_return_panel_validate` (`R/sweep-retention.R`, +7). `ledgr_objective_diagnostic_snapshot` (`R/business-objective.R`). | No. "No change to valid panel, objective, candidate, promotion, sweep or run identities, stored records, format, API or economics." | Validation at panel and objective entry only. | No. One `identical()` and one vector compare per call. | None for run, sweep or walk-forward. Only a timing of diagnostics, objectives or `ledgr_sweep_filter()` would need the integrated build. |
| 60 (WS121, LDG-3442) | Diagnostic threshold must agree with the diagnostic's own panel hash. | Closed 2026-12-27 on `fix/m1-direct-source`. Merged in integration. Not on release. | Same function in `R/business-objective.R`, help file. | No. "No valid hash, record, schema, API, execution or selection change." | Objective construction only. | No. | Same as Cut 59. |
| 61a (WS122, LDG-3443) | Safe retry. A refused reuse of an existing test must not replace a published session. | Draft proposal `plan/m1-cut61:dev/audit/m1/cut61.md`. Provisional Type 1 and Type 2 PASS. Not registered. No code. | `R/walk-forward.R` fold evaluation `#L814-L843`, status lookup and admission `#L1276-L1308`, atomic writer `#L1242-L1264`. | No. "Preserve identities, economic outputs, panel semantics, format and schema." | Walk-forward session publication on retry. | Retry path only. "Keep one lookup, one execution route." "No extra preliminary read or second store writer." Fresh walk-forward should not move **(inferred)**. | Any timing of a repeated `ledgr_walk_forward()` on an existing session (warm repeat, restart, resume). Failure-path behaviour changes from "publish FAILED" to "refuse and keep". |
| 61b (WS123, LDG-3444) | Reopen committed INCOMPLETE runs on both clocks. | Same proposal. Starts only after WS122 closes. No code. | `ledgr_run_open` in `R/run-store.R#L1130-L1234`, calendar derivation `R/derived-state.R#L50-L68`. Keeps `R/run-finalize.R#L8-L146` checks. | No. "No schema, identity, hash, fold, diagnostic or research panel change." | Yes. `ledgr_run_open()` for INCOMPLETE runs, and walk-forward reuse of PARTIAL tests. | Yes for opening INCOMPLETE runs: source proof then calendar derivation. "Clock construction is required for valid incomplete reads." DONE opens keep "lightweight DONE admission". | Open and result-read latency on stopped runs (today they refuse on bars, so there is no valid baseline). Verified-open gate evidence: "Preserve verified-open and resource gates and record affected timing or memory evidence without extrapolation." |
| 62 (WS124, LDG-3445, 3446) | Q1 admission. Every member of a selection view must carry status, the 20 completion fields and error evidence, checked at extraction and again at promotion, then before review, filter and panel projection. Strict stable-region lattice. | Draft `plan/m1-cut62:dev/audit/m1/cut62.md`. First review NEEDS_TYPE_2 and REVISE, focused re-review PASS, all provisional. Not registered. No code. | `ledgr_candidate` extraction `R/sweep.R#L518-L597`, promotion `R/sweep.R#L827-L898`, `R/sweep-review.R#L53-L84`, `R/sweep-filter.R#L141-L170`, `R/sweep-retention.R#L413-L455`, `R/walk-forward-inspection.R#L286-L342`, `R/promotion-context.R#L226-L247`, `R/promotion-members.R`, stable region in `R/business-objective.R#L1222-L1336`. | Intended no. Risk named: adding the two test error fields changed a summary binding in a simulation. "If a durable difference is unavoidable, stop for Type 2 and coordinate with WS126. No early format change." | Yes. Candidate extraction, promotion, review, filter, panel entry. | Not the fold. Adds grouped validation over the whole selection view at several entries. Constraint on the implementer: "Fuse checks with existing validation and masks. No new full traversal, per-candidate loop, selection-view copy for checking, store dependency or hot-path work." | Candidate extraction and promotion timing, review, filter and panel timing on large grids (grid profiles, real-data sweeps, the 100-candidate grid). Any workload that promotes from a narrow projected table stops working. Stable-region results change for grids with an excluded interior level. |
| 63 (WS125, LDG-3447) | Q6. `ledgr_candidate(review, which)` by position or unique ID in the full ranking. | Allocation row only (`integration.md#L133`). After WS124 closes. | New S3 method, `R/sweep-review.R`. | No. "No new ranking engine, persistent representation, automatic optimization or additional execution path." | New public selection path. | No. "Ranking runs once at construction." Preview checks "scale with rows shown". | None existing. Workload scripts that pick a winner should use it once delivered. The API is not frozen until then. |
| 64 (WS126, LDG-3448, 3449) | Q3 and Q5. Withhold annualized return, volatility and Sharpe on every surface when performance is incomplete. One coordinated current-format transition. | Allocation row only (`integration.md#L134`). "after integrated reader and admission reconciliation". | Metric projections `R/backtest-results.R#L427-L447`, `R/sweep.R#L1812-L1855`; classifier `R/walk-forward-comparison.R#L90-L115`; D4 metric rows `R/walk-forward.R#L1028-L1057`; saved sweeps, evaluation scores, promotion members. | **Yes.** "Bump the integrated format and canonical fingerprint. Refuse old stores with `ledgr_store_rebuild_required` and recreate". "Choose the actual format at cut review." | Yes. Producer, persistence and reader together. Strict read rejects stale partial rates. | Fold: no. "No extra reads or fold work." Persistence and reads: yes. Identity: "Do not assume identity neutrality." | **Everything persisted.** Every prepared store, including the Sharadar lake, must be rebuilt. Stale: saved-sweep and walk-forward persistence time and bytes, rows by evidence category, reopen and by-ID read cost, parity baselines for sweep and training metrics on stopped candidates (volatility and Sharpe become `NA`), identity comparisons, and any evidence labelled "retained build". Marker-check counts should not move, but the expected marker values do **(inferred)**. |
| 65 (WS127, LDG-3450, 3451) | Q4. Wide returns and equity refuse a mixed default. Closed trades default to completed owners with disclosure. Ownership check on saved retained rows. | Allocation row only (`integration.md#L135`). After Q1. Readers aligned with Cut 64. | `R/sweep-retention.R#L994-L1123`, `R/sweep-persistence.R#L433-L487`. | No new storage named. "Keep minimal capture and storage, with no reconstruction from fills." | Yes. Retained return, equity and trade exports. Saved ownership checked "before a join can hide orphan rows". | Sweep execution: no. Export reads: yes, extra membership and ownership validation. | Retained return, equity and trade export timing and memory. Result-read cost on saved sweeps. A default wide export over a sweep with stopped candidates will refuse, so such a workload step breaks. |

Dependencies inside M1 (`ws11b-handoff.md#L8-L15`): WS122 then WS123. WS124 in parallel
with WS122. WS125 after WS124. WS126 after reader and admission reconciliation. WS127
after Q1, readers coordinated with WS126.

M1 proposes no change to marker checks, diagnostic initialization, registration, the
fold, the publisher or the fresh-run path. "No architecture or performance cut now."
(`audit/m1-v0.3.0:dev/audit/m1/README.md#L54-L60`). So the 18, 20 and 2 counts should
survive Cuts 61-65 **(inferred)**. M1 still says "Recount after integration."

## 3. The performance admissibility RFC

Files read: synthesis, maintainer decisions, probe findings
(`rfc/m1-performance-eligibility:inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md`,
`..._maintainer_decisions.md`, `dev/spikes/performance_admissibility/probe_findings.md`).
Status: accepted 2026-12-28, implementation pending. "Acceptance authorizes no cut or
implementation." Current contracts still govern shipped behaviour.

What it settles: what a researcher may claim from a stopped or failed evaluation. The
witness: candidate B gained 0.4% over five closes before a delisting refusal; four
returns gave Sharpe 19.44 against A's full 0.55. Intact rules excluded B, but a
five-column projection that dropped `status` let B be extracted and promoted.

| Q | Decision (Stage 6, maintainer) | Lands in |
| --- | --- | --- |
| Q1 | "Losing evidence must never increase eligibility." Typed completion block, status and error evidence required for members of the ordered view, checked at extraction and at promotion, including repeats. "Reuse validation without additional full traversals, unnecessary copying or new store dependencies." | Cut 62 |
| Q2 | Ordinary promotion only for completed evaluations. Investigation by inspection and independent direct runs, assembled by hand, no automatic lineage. A provenance-linked design spike is referred to v0.3.1. "No public operation, name or implementation is approved by that referral." | Teaching (WS12), v0.3.1 spike |
| Q3 | Withhold annualized return, annualized volatility and Sharpe "uniformly on explicitly false performance completeness for committed, sweep, training and held-out results". Keep final equity, total return, drawdown, trade counts, exposure, retained equity and returns. "No second public metric family or mandatory training path retention." | Cut 64 |
| Q4a | Wide returns and equity: "Refuse ambiguous mixed default requests, name excluded IDs". "No silent exclusions." | Cut 65 |
| Q4b | Closed trades: "Default to completed candidates with explicit exclusion disclosure. Allow explicit named investigative access to incomplete trades." | Cut 65 |
| Q5 | "Coordinate one current-format transition after Cut 58 integration." "No migration, retrospective masking, reinterpretation, backfill or inference from a target." "Do not assume identity neutrality." | Cut 64 |
| Q6 | `ledgr_candidate()` on a sweep review, explicit position or unique ID, "even for one row". "The preview limit n affects only display." "Never reevaluate ranking expressions". | Cut 63 |

Constraints that touch WS3 walk-forward and sweep workloads:

- **Selection inside walk-forward.** "Only eligible finite training criteria enter rule
  selection." Rules `fail`, `none` and `previous` stay. "An incomplete test retains its
  prefix, marks PARTIAL and ends carry." "No substitute test or evaluation during
  inspection." (synthesis section 7). A workload with stops will have folds without a
  test and PARTIAL sessions. Count them, do not treat them as failures of the harness.
- **Reproducing a candidate.** A direct rerun needs "a fresh run ID and trusted
  experiment with both parameter records from one unambiguous row and its actual
  execution seed". "A master seed cannot replace an execution seed." "Code sensitive to
  run ID can change the result." The probe's direct training rerun "matched the prefix
  but requested January 14 instead of January 7". So a WS3 parity check that reruns a
  selected candidate by hand must copy the seed, window and opening state exactly, or
  compare against the verified linked test run instead ("Prefer the verified linked
  test where available").
- **Retry equality.** A repeat promotion must match the whole compact audit except the
  timestamp. "Changing only a losing member's rates produced a conflict despite equal
  selected key and panel hash." Selecting the same ID from the original sweep rather
  than the reviewed table "changed position 2 to 1 ... and correctly caused
  `ledgr_selection_conflict`". Repeated-promotion measurements must reuse the exact same
  view, or they measure the conflict path.
- **Metric parity.** Today sweep and training rows keep volatility and Sharpe on stopped
  candidates, committed and test results withhold them. After Cut 64 all four withhold.
  A parity oracle that compares those columns across builds will differ by design on
  stopped candidates only. Cut 11 LDG-3202 parity is superseded "only where sweep and
  training retained partial volatility and Sharpe".
- **Counts to disclose.** "Disclose attempted, done, incomplete and failed counts
  alongside usable sample sizes." "Never fill an unobserved tail with cash, zero returns
  or an assumed liquidation." Applies to any workload summary that averages candidates.
- **Verification surface M1 will cover itself** (section 8): "seeded and unseeded, serial
  and parallel, saved, reopened, by-ID and verified closed-copy workflows and recovery
  interactions. No new gate." The parallel probe used two workers and matched serial
  fields, scores and selections. It is a correctness check, not a worker-budget
  measurement.
- **Cost rules written into the RFC.** Q1: "No extra full traversal, per-candidate loop,
  full-view copy for checking, parent lookup or execution on read." Q3: "No extra reads
  or fold work." Q6: "Preview checks scale with rows shown." These are promises the
  implementing cuts make. WS3 can check them on the 100-candidate grid after delivery.

Nothing in the RFC restricts how runtime evidence may be used.

## 4. Defects that make a retry or walk-forward measurement destructive or misleading

Rule from M1, repeated in four places: "Never run these retries on a study."
"Until repaired never retry affected original studies. Use disposable copies."
"No retry repair can infer scores already lost from the failed publication."
All reproductions below create their own temporary stores. None of the fixes exists as
code yet. All were reproduced on schema 136 (`integration.md#L79-L90`).

### 4.1 Destructive: a repeated `ledgr_walk_forward()` can replace a published session

Trigger: call `ledgr_walk_forward()` again with the same experiment, grid, folds and seed
on a store that already holds the session, when any selected test run cannot be
re-admitted. The session is rewritten as FAILED and held-out scores are deleted. The
replacement commits atomically, so the store looks healthy.

| Case | Observed | Reproduce | Fix |
| --- | --- | --- | --- |
| Same source, bar calendar, test run stopped (INCOMPLETE) | "PARTIAL becomes FAILED after ledgr_run_terminal_evidence_invalid, losing 9 of 9 test scores." DONE retry keeps all scores. | `integration/m1-v0.3.0:dev/audit/m1/reopen/retry.R#L71` (`case(TRUE)`) | Cut 61 WS122 preserves the session. WS123 makes the retry succeed. Proposal on `plan/m1-cut61`, design on `fix/m1-incomplete-reopen`. |
| Same bars sealed under a second snapshot ID in the same store | "DONE and PARTIAL both become FAILED after ledgr_run_not_found. Nine train scores remain, nine test scores disappear, the test run survives." | `retry.R#L68-L69` | Cut 61 WS122 |
| Any open refusal on a completed test | Injected open error on a DONE test loses all nine test scores. | `retry.R --inject` (`#L70`) | Cut 61 WS122 |
| Refusal on a later fold | "second-test refusal left only 9 of 18 test scores." Only the grid stayed identical. | `integration/m1-v0.3.0:dev/audit/m1/reopen/later.R#L40-L54` | Cut 61 WS122 |
| Status-lookup error on the second test, declared calendar | "PARTIAL became FAILED and 9 of 18 test scores were lost", even though the right error reached the caller and handles were closed. | `plan/m1-cut61:dev/audit/m1/cut61-review.md#L40-L46` | Cut 61 WS122 |

Consequences for WS3:

- A "warm repeat" of a walk-forward on the same store is the retry path. It reuses
  terminal tests. It is not a second fresh execution, and on an affected store it is
  destructive. Use a fresh disposable store per repetition, or a fresh copy.
- Never point a walk-forward workload at an original research store, including the
  private Sharadar stores, until Cut 61 is integrated.
- Sealing the same bars twice under different snapshot IDs in one store is a trigger.
  Harnesses that reseal into a shared store per arm must not then rerun a session.
- Controls that are safe today: interrupted first fold resumes to 36 scores with the
  original test ID; a failed last append rolls back and preserves all five tables
  (`later.R#L16-L38`).

### 4.2 Misleading, not destructive

| Defect | Observed | Reproduce | Fix | Risk to measurement |
| --- | --- | --- | --- | --- |
| Stopped bar-native runs cannot be reopened | `ledgr_run_open()` raises `ledgr_run_terminal_evidence_invalid` for a valid P3 or P1 stop on a bar calendar, live handle and same-ID repeat work. "It neither loses the stored prefix nor silently produces different economics." | `audit/m1-v0.3.0:dev/audit/m1/reopen.R --ordinary`; `integration/m1-v0.3.0:dev/audit/m1/reopen/probe.R` | Cut 61 WS123 | Result-read and reopen timings on stopped runs fail or cover only declared-session stores. |
| Projection bypass | A five-column projection of a stopped candidate "retains sweep class and admits B. Promoted INCOMPLETE with source status NULL and Sharpe 19.43737." Works from a detached saved projection too. | `rfc/m1-performance-eligibility:dev/spikes/performance_admissibility/probe.R`, `controls.R` | Cut 62 | It writes a real promotion with unknown source status into the store. Do not build promotion workloads from narrow `select()`ed tables. |
| Partial rates in sweep and training rows | "Committed and test withhold all three rates. Sweep and train keep volatility and Sharpe." | `probe.R` | Cut 64 | A harness that ranks raw sweep rows by Sharpe can pick a stopped candidate. Parity columns change at Cut 64. |
| Mixed default wide returns | "Default wide returns give 13 and 4 observations without status." | `probe.R`, `trades.R` | Cut 65 | Ragged export shapes in memory measurements. Refuses after Cut 65. |
| Stable region false support | Excluding a failed or stopped interior grid level makes distant points neighbours. | `plan/m1-cut62:dev/audit/m1/cut62-review.md#L76-L114` | Cut 62 LDG-3446 | Objective-filter outputs on grids with holes change, and some will refuse. |
| Diagnostic row and panel-ID checks | Edited diagnostic inputs could flip eligibility. Only edited inputs, "No native mixing observed." | `audit/m1-v0.3.0:dev/audit/m1/research.R` | Cuts 59-60, done, **not on the base** | The base `4bbd890d` lacks these two checks. Record which build each experiment used. |
| Scoring fault labelling | The RFC says the Cut 58 classifier lacks error input. M1 later corrected this: "Cut 58 already handles error precedence at `42c77b97`. The RFC's observation of missing error input describes an earlier tree." | `integration.md#L104-L110` | Cut 64 keeps it | None. Do not cite the RFC line as a current defect. |
| Proof limits | Two deliberate store edits pass inspection (invented stop reason, impossible fill time). | `reopen/probe.R`, synthesis section 3 of the reopen RFC | None planned | Not producer output. Ignore unless a harness edits stores. |

### 4.3 Handling rules M1 states that also bind us

- "Do not copy a database across formats." "Do not compare an older store to the new
  schema as a correctness control." (`integration.md#L52`, `followup/README.md#L39-L40`)
- "Do not time traced runs." (`referrals.md#L13`)
- "Do not transplant the private install or assume track parity."
  (`audit/m1-v0.3.0:dev/audit/m1/README.md#L93`)
- `ledgr_run_completion()` is gone at Cut 58. M1's older scripts need
  `summary(x, what = "completion")` in temporary copies (`integration.md#L73-L77`).
  `lifecycle.R` does not call it, so it runs unchanged on the base **(inferred from the
  script text)**.

## 5. WS11b

### 5.1 State

Committed: `baseline.md` and `environment.md` only (`audit/ws11b-v0.3.0:dev/audit/ws11b/`).
Baseline `4bbd890d`, ledgr 0.3.0 installed into a dedicated library, R 4.6.1, DuckDB
2.0.1. Untracked evidence exists for six areas. There is no findings table, no README
and no recommendation yet. Everything below is evidence, not a WS11b conclusion.

Scope, from the maintainer brief held in WS11b's scratch area
(`E:/ledgr-tmp/ws11b/briefs/maintainer_brief.md`, outside the repository): export
inventory (A), six research workflows replayed (B), six specific workflow questions
(C1 navigation, C2 resource ownership, C3 programmatic sweep analysis, C4 promotion
provenance, C5 decision explanations, C6 indicator discovery), H4 and H1 surface review
(D), and the core and companion boundary (E1-E6).

### 5.2 Evidence so far on the topics asked

| Topic | What the untracked evidence shows | Source |
| --- | --- | --- |
| By-ID versus opened-session reads | On the H1 overlap list: "By-ID folds and scores versus opening a session once". Inventory rows describe `ledgr_walk_forward_folds` and `ledgr_walk_forward_scores` as by-ID reads with the opened session as the alternative. No executed cost comparison exists yet. Live handle and `ledgr_run_open()` gave identical fills and equity in every fixture. | `ws11b:dev/audit/ws11b/inventory/families.R#L51-L52`, `navigation/evidence/nav_checks.csv` |
| Fold to test navigation | `wf$test_runs` is unnamed and positional. With a fold that has no test, position k is not fold k. Reopened sessions hold run ID strings, live sessions hold handles. A FAILED fold's run is not listed after reopen. | `nav_checks.csv` rows `live-position-*`, `reopened-shape`, `reopened-listed` |
| Promotion-context retrieval | `ledgr_promotion_context(bt)` and `ledgr_run_promotion_context(ex, run_id)` agree on a copied store ("experiment-bound reader equals the handle reader on the copy"). Opening the promotion's recorded source sweep ID failed in the handoff task (a recorded source ID does not guarantee a saved sweep). | `workflows/evidence/task6_read.txt#L75-L120,L186`, `families.R#L53-L54` |
| Result-reader overlap | H1 rows: retained returns (long, data frame, matrix, wide, panel, xts), `ledgr_pulse_features` versus `ledgr_pulse_wide`, promotion readers, `ledgr_run_fills()` versus `ledgr_results(x, "fills")`, by-ID walk-forward readers. For each proposed retirement the brief requires "resource and read costs where material". Only the caller census exists so far. | `surfaces/callers.csv`, `families.R#L35-L57` |
| Resource and connection ownership | Live test-run handles hold no open connection ("INTERNAL: does any live test-run handle hold an open connection?" FALSE, FALSE). The store file can be moved with unclosed handles after the snapshot is closed. No WAL left. A closed handle can still be read. `close(wf)` has no method. The taught idiom `lapply(wf$test_runs, close)` errors on a reopened session. No message at garbage collection. Opening a read-only store file fails with a DuckDB IO error. | `nav_checks.csv` rows `c2-*` |
| Programmatic result projections | A parameter-by-metric table builds from the sweep with ordinary R. `ledgr_candidate(review, 1)` errors today (pending M1 Q6). `ledgr_candidate(review$top, 1)` refuses for missing `params` and `provenance`. `ledgr_candidate(review$ranked, 1)` works. | `workflows/evidence/task5.txt#L78-L152` |
| Companion boundaries | Coupling map by responsibility with line spans. Zero provider-specific R lines in core for Sharadar and crypto. The shared canonical input, seal and fact-read seam is 5,483 lines. Cut 58 has 167 R files and 2,192 definitions. | `boundary/coupling.md#L28-L66` |
| Private adapter on the Cut 58 baseline | Preliminary, aggregates only, in scratch: the unchanged private Sharadar adapter's entry point errors on the Cut 58 baseline. A migrated scratch copy builds a SEALED snapshot in 70 seconds and reopens with verification in 4.2 seconds. Its hash does not equal the Cut 57 candidate build. | `E:/ledgr-tmp/ws11b/surfaces/sharadar-*/e3_build_notes.csv`, script `surfaces/e3_build.R` |

Two things in WS11b's evidence that WS3 can reuse without asking:

- Sweep rows already carry hidden timing columns `t_engine`, `t_results` and
  `t_fills_extract`. The run list carries `elapsed_sec` and `pulse_count`
  (`task5.txt#L41-L51`, `nav_checks.csv` row `runlist`). These are product telemetry.
- The handle-ownership facts above answer part of WS9a's "who holds a connection"
  question for walk-forward results, on small synthetic fixtures.

### 5.3 Cost questions WS11b leaves to others

WS11b names no WS3 or WS9 handoff yet, because it has no findings document. What can be
read from its brief and from M1 **(inferred)**:

- Read cost of overlapping readers (by-ID folds and scores versus one session open,
  fills readers, retained-return projections, the two promotion readers). WS11b must
  cite it "where material" before recommending a retirement. M1 routes the measurement
  to WS9a: "measure cold and repeated inspection on Cut 58 with proof counts, metadata
  retrieval, rows decoded versus used, elapsed and peak memory".
- M1 also asks: "WS11b should check whether overlapping inspection reads own duplicate
  rules when the integrated exports are available."
  (`audit/m1-v0.3.0:dev/audit/m1/followup/revision61.md#L68-L70`)
- Whether `close(wf)` or a fold-to-run lookup is added is undecided. The audit may not
  implement one. Either would be an unnumbered proposal that changes a reader.
- The real-data build time (70 s) is a by-product, not a measurement. The hash
  difference from Cut 57 is unexplained in the evidence. It may come from the migrated
  adapter or from schema 136.

## 6. Dependency table

| Their item | What WS3, WS9 or C3 needs from it | What they need from us | Timing |
| --- | --- | --- | --- |
| M1 lifecycle counts (D2, D3) | The 18, 20 and 2 counts and the script. The per-caller breakdown (rerun `lifecycle.R`). | Elapsed time and materiality for the second fresh initialization and the adjacent hold and register pair, on `12x90_N100`, with interruption checks on both sides of each commit. | Can proceed now on the base. Recount after M1 integration. |
| M1 equity-finalization trace (revision 64) | Operation counts for merge, sort, duplicate check and replace on a fresh run. Not delivered. | Nothing yet. If we count it ourselves, send the counts back to the M1 review. | Can proceed now (source is unchanged since Cut 57). Confirm ownership with the maintainer. |
| Terminal publication spike | Phase prior: publication is roughly 295 ms of a 1.2 to 2.0 s durable 8 x 257 run. The fixtures and the rule to hold the sweep ID constant. | "WS3 should separate terminal writes and validation from earlier setup in its own clocks." | Can proceed now. Diagnostic only. |
| Cuts 59-60 (closed, unmerged) | To know which build is "the retained product". Negligible cost effect. | Nothing. | Preparation now on the base. Authoritative runs after their integration into release. |
| Cut 61 (retry, reopening) | Safe repeated walk-forward on one store. Reopen of stopped bar-native runs. | Timing or memory evidence if the verified-open or resource gates are affected ("record affected timing or memory evidence without extrapolation"). | Fresh walk-forward: now, disposable stores only. Retry, resume and stopped-run reads: after their integration. |
| Cut 62 (admission) | Stable candidate extraction, promotion, review, filter and panel entry points. | A check on the 100-candidate grid that validation added no full traversal or copy. | After their integration. |
| Cut 63 (review selection) | The final selection call for workload scripts. | Nothing. | After their integration. Not needed for preparation. |
| Cut 64 (metrics and format transition) | The final stored format. Final metric columns for parity oracles. | Possibly persistence and read costs before and after, if M1 asks. Identity deltas are theirs. | Authoritative persistence, storage-size and parity evidence only after it lands. One rebuild of every prepared store, then freeze. |
| Cut 65 (exports) | Final behaviour of wide and trade exports for result-read workloads. | Nothing. | After their integration. |
| Performance RFC Q2 | Rules for hand-built reruns (seed, window, opening state). | Nothing. | Applies now. |
| H110 filter validation | Nothing. | The trigger: only material time or memory cost from repeated validation in integrated WS3 or WS9 evidence reopens it. | After M1 integration. |
| C3 placement RFC (ours) | M1's trust-boundary reading of each marker, schema and proof step. WS11b's handle-ownership facts. | M1 and WS11b need C3 not to move a check that guards a new public call, callback gap, attachment or recovery. | Seed can proceed now. Evidence refresh after Cut 64. |
| WS11b reader overlap (H1) | Which readers survive. A retirement or a new `close(wf)` or fold lookup changes what result-read workloads call. | Read cost per reader (cold, repeated, rows decoded versus used, peak memory) so that a retirement can cite it. | Reader cost preparation now on the base. Final numbers after WS11b dispositions and the product freeze. |
| WS11b private adapter audit (E3) | A working adapter path on schema 136 for real-data workloads. An explanation of the hash difference from Cut 57. | Nothing. | Real-data preparation waits for WS11b's finding. Production lake rebuild once, at freeze. |
| WS11b boundary decision (C10) | Whether any code leaves core. A move would change package load and dependency cost only. | Nothing. | After their decision. No effect on preparation. |
| Product freeze | "After the last product and identity change, freeze the API, economics, version, identities and stored formats. Rebuild the production Sharadar lake once. Record integrated results on that build." | Stage C results. | Authoritative WS3 and WS9 evidence and WS13 inputs only here. |

## 7. Identifiers

| Range | Holder | State |
| --- | --- | --- |
| Cut 58, WS114-119, LDG-3427-3439 | Cut 58 | Closed, on `release/v0.3.0`. LDG-3439 is the largest ticket in the base register. |
| Cuts 59-60, WS120-121, LDG-3440-3442 | M1 | Used and closed. Registered in `tickets.yml` on M1 branches only (`integration/m1-v0.3.0` and descendants). Absent from the base register. |
| Cuts 61-65, WS122-127, LDG-3443-3451 | M1 | Reserved by the maintainer 2026-12-28. Not registered. Mapping: 61 = WS122 (3443) and WS123 (3444); 62 = WS124 (3445-3446); 63 = WS125 (3447); 64 = WS126 (3448-3449); 65 = WS127 (3450-3451). |
| Schema number | Nobody | "No schema number is reserved." Current is 136. Cut 64 will take the next one at cut review. |
| WS11b | None | "WS11b proposals are unnumbered." It records the M1 range as Cuts 59-65, WS120-127, LDG-3440-3451. |
| Local labels, not identifiers | M1 audit, WS11b brief | M1 findings A1, A2, B, C, D1, D2, D3, E, F and RFC questions Q1-Q6. WS11b brief sections C1-C6 and E1-E6. WS11b's "C3. Programmatic sweep analysis" and M1's finding "C" are unrelated to our C3 placement RFC. |
| Other names seen | Horizon | H104, H110, H114, H126-H128, H007. Existing horizon items, not ours to renumber. |

WS3, WS9 and C3 must not take Cut 66 or later, WS128 or later, or LDG-3452 or later.
Return unnumbered proposals.

## 8. Documents read

In full:

- `audit/m1-v0.3.0:dev/audit/m1/` `README.md`, `lifecycle.md`, `lifecycle.R`,
  `ownership.md`, `residual.md`, `followup/README.md`, `followup/referrals.md`,
  `followup/reviews.md`, `followup/implementation.md`, `followup/revision61.md`
- `audit/m1-v0.3.0:dev/spikes/terminal_publication/` `closeout.md`, `inventory.md`
- `integration/m1-v0.3.0:dev/audit/m1/` `integration.md`, `reopen/README.md`,
  `reopen/implementation.md`, `reopen/implementation_review.md`, `reopen/retry.R`,
  `reopen/later.R`
- `integration/m1-v0.3.0:inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md`
- `integration/m1-v0.3.0:dev/spikes/performance_admissibility/probe_findings.md`
- `rfc/m1-performance-eligibility:inst/design/rfc/` `rfc_performance_admissibility_v0_3_0_synthesis.md`,
  `rfc_performance_admissibility_v0_3_0_maintainer_decisions.md`
- `plan/m1-v0.3.0:dev/audit/m1/ws11b-handoff.md` (at `cd928386`, plus the `de2be069` diff)
- `plan/m1-cut61:dev/audit/m1/` `cut61.md`, `cut61-review.md`
- `plan/m1-cut62:dev/audit/m1/` `cut62.md`, `cut62-review.md`
- `audit/ws11b-v0.3.0:dev/audit/ws11b/` `baseline.md`, `environment.md`,
  `boundary/coupling.md`, `navigation/evidence/nav_checks.csv`, `inventory/families.R`,
  `surfaces/e3_build.R`
- Base `R/run-finalize.R`; base `R/snapshot.R#L48-L168`, `R/store-gate.R#L125-L267`,
  `R/run-resume.R#L18-L58`, `R/diagnostic-codec.R#L1-L40`, `R/run-registration.R#L150-L187`
- Base macro plan passages at anchors `m1-run-lifecycle`, `fold-state-audit`,
  `terminal-publication-spike`, `research-validation`, `ws11b-public-workflows`,
  `outside-fold-costs`, `short-run-costs`, revisions 64 and 65, the stage table and WS9

In part or by diff and search only:

- The `tickets.yml` diff for Cuts 59-60 and the R diff of the integration branch
- The RFC pipeline and decisions rows added on the integration branch
- WS11b `workflows/evidence/task5.txt`, `task6_read.txt`, `surfaces/callers.csv`,
  `surfaces/e3_scan.R` (header), the scratch `maintainer_brief.md` (sections 7 to 9),
  `D_surfaces.md`, and the two scratch `e3_build_notes.csv` files

Not read: the performance RFC seeds, responses and final review; the diagnostic panel
source RFC; `evidence.md`, `research/*`, `execution.R`, `stages.R`, `defensive.R`; the
other eight performance probes; WS11b inventory CSVs, analysis outputs, tasks 1 to 4 and
the remaining scratch briefs. None was run.
