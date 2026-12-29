# Independent check of the Cut 65 proposal (2026-12-29)

Role: record. Commissioned by the release lead from an independent Codex
session (read only) on M1's proposal `dev/audit/m1/cut65.md` and its
reviews at `plan/m1-cut65` `cb9d68e5`, against the accepted synthesis and
the current integration tip `c9ee62fb`. A source review; M1's recorded
probes were not rerun. Verbatim below.

**Release lead's reading.** Ready after corrections. The defect is real and
still present on integration: wide return and equity exports silently mix
completed results with stopped prefixes, and the default trade export
returns a stopped strategy's trades. The proposal covers the accepted
obligation and adds no function, argument, export or stored field.
Corrections for M1 before registration:
1. state the retained-history rule: both owner keys before rows are
   discarded, the recorded endpoints and the saved pulse sequence, with
   interior gaps allowed where the evidence cannot disprove them;
2. close the base-subset boundary, where subsetting filters children by ID
   and can erase a one-sided row match before export or save checks it;
3. settle the condition behaviour the maintainer decides (the exclusion
   warning, duplicate IDs, class precedence, the empty-view and
   all-failed messages);
4. list the four existing test expectations for the maintainer's
   disposition;
5. name the repeat on rebuilt format-137 stores after Cut 64;
6. give the plan for the extra row work on the read path, under the
   optimization coding style, with a measurement.
The maintainer may approve before Cut 64 integrates. Registration and
implementation follow the rebase onto integrated Cut 64.

---

## Part A — Release lead

**READY AFTER CORRECTIONS.** Specify the retained-history and subset checks, settle the public condition behavior, and obtain explicit test dispositions. Approval can come before Cut 64. Registration and implementation follow the rebase onto integrated Cut 64. This is a source review. The recorded probes were not rerun.

**1. Scope and public surface**

- Cut 65 owns Q4a–b, reusing Q1’s checks on status, completion and errors across the supplied view. Cut 63 owns selection from a review (Q6), Cut 64 owns rate withholding and durable meaning (Q3/Q5), and Q2’s walk-forward rules stay outside this cut. The proposal assigns every Q4 requirement, but leaves the evidence for a complete retained history underspecified. `rfc_performance_admissibility_v0_3_0_synthesis.md:61–106,206–232,323–349`
- `ledgr_sweep_returns(x, candidates)` keeps its six-column long tibble, including `status` and the first missing return. Missing status refuses, named failures refuse, and a proved empty stopped prefix returns typed zero rows. `ledgr_sweep_returns_wide(x, candidates, value)` keeps the timestamp-plus-candidates tibble for returns and equity, reversible names and ragged completed data. Mixed defaults, empty eligible populations and named ineligible IDs refuse with existing `ledgr_sweep_returns_candidate_not_completed`, ordered `excluded_candidate_ids` and guidance. `cut65.md:45–85`
- `ledgr_sweep_trades(x, candidates)` defaults to completed owners, permits named stopped owners, and appends character `status` to all results, including the empty tibble. The proposed `ledgr_sweep_trades_excluded` warning names exclusions in view order and explains named access for stopped owners. Repeated selectors would raise `ledgr_invalid_args`, with the reach beyond wide still unclear. Existing retention and selector classes are retained, but exact malformed/missing-evidence classes and precedence remain open. `cut65.md:45–77,96–127`
- `ledgr_sweep_save()` saves only the subset’s children and rejects bad evidence. `ledgr_sweep_open()` refuses corrupt saved associations and keeps original-row order. Panel, matrix, data-frame and `xts` projections share stricter evidence checks with their existing shapes and alignment rules. `ledgr_sweep_filter()` keeps completed-only objectives. No new function, formal argument, export, stored field or print-method change. Update `ledgr_sweep_returns` and its aliases, `ledgr_sweep_retention`, `ledgr_sweep_save`/`open`, and `ledgr_condition_classes`. Console changes are warning and error text. `cut65.md:80–100,104–130,167–175`

**2. Defect**

On a live or reopened sweep with retained evidence, `ledgr_sweep_returns_wide(sweep)` and its equity variant silently mix completed results with stopped prefixes, and `ledgr_sweep_trades(sweep)` can count the stopped strategy’s only win in the default pool even though naming that strategy currently fails. After the cut, wide exports refuse the mixed request and name the excluded candidates, while default trades warn and return completed owners only and a named stopped owner returns trades labelled `INCOMPLETE`.

The code confirms both paths. The `NULL` return resolver bypasses the completed check, and the default trade resolver checks missing trades for completed owners but returns all owners’ rows. Cuts 63, 68 and 70 and the explanation-print work (WS135) left both defects intact. `R/sweep-retention.R:270–312,1022–1049,1076–1099,1262–1345`; integration `fd4277247`, `394e309a2`, `005e65418`

**3. Rebase against `c9ee62fb`**

- `R/sweep-retention.R` is unchanged from the proposal base. `ledgr_sweep_returns_resolve()`, `ledgr_sweep_returns_public_columns()` and `ledgr_sweep_trades_resolve()` and its projection sit at 1022–1124. The panel entry is at 416 and `ledgr_sweep_panel_project()` runs through 514. `ledgr_sweep_filter_context()` still uses the completed IDs explicitly at `R/sweep-filter.R:166–185`.
- `ledgr_sweep_storage_return_rows()` and `ledgr_sweep_storage_trade_rows()` remain at `R/sweep-persistence-schema.R:170–219`. `ledgr_sweep_fetch_returns()` and `ledgr_sweep_fetch_trades()` still use inner joins at `R/sweep-persistence.R:434–488`; the returns reader drops `pulse_index` in projection. Rebase candidate validation at `R/sweep-persistence-schema.R:105–113` and `ledgr_sweep_reconstruct()` at `R/sweep-persistence.R:522–640`. The Q1 entry is now `ledgr_evaluation_eligible()` at `R/evaluation-completion.R:82`, not the proposal’s line 107. Cite `contract-result-return-panels` for wide encoding, not standard metrics. `contracts.md:4256–4296`
- Cut 64’s rate work (WS126) adds stale-rate checks to shared completion admission and sweep save/open, walk-forward readers and promotion reads. Its membership work (WS132) adds proof to reconstructing diagnostic statements, availability/explanation reads and recovery. That proof concerns what a strategy saw, so the retained-export ownership check is still needed. The proposal calls for revalidation, but should name the repeat on rebuilt format-137 stores, including live/reopened/copy/subset cases and the affected by-ID and diagnostic controls. `cut64.md:107–162,181–215`; `cut64_ws132.md:71–100`; `cut65.md:11–14,145–178`

**4. Decisions and missing rules**

- The warning is specified as a recommendation and awaits approval. Settle its exact class, payload and guidance, the class and precedence for missing or corrupt evidence, whether duplicate refusal reaches long, trades and panels, and whether wide keeps its current first-seen timestamp order. Specify what a wide error says for a truly empty view and what the trade warning says when every excluded owner failed. `cut65.md:45–100,111–127`
- Prove retained endpoints as well as bounds and saved pulse sequence. A dropped last row can still have contiguous indexes and lie within bounds. Preserve legitimate interior gaps and say which losses current evidence can establish. Base subsetting already filters children by ID, so it can erase a one-sided row match before export/save can check it. Address that boundary and distinguish a proved omitted parent pair from an unknown pair. `R/evaluation-completion.R:61–67`; `R/sweep-retention.R:1349–1399`; `cut65.md:55–70,86–100,128–133`

**5. Existing tests needing disposition**

- `test-return-panels-and-retained-evidence.R:85–87` changes the ragged fixture to use owner-bearing rows and keeps the alignment refusal; retain the old missing-owner input as a separate refusal. `:111–112` changes the exact trade columns to append `status`. Keep the missing-trades class asserted at `:124–126`.
- The Cut 64 witness (`a9e5856aa`, same file `:99–130`, absent from `c9ee62fb`) moves its two-trade assertion to explicit selection by both IDs and adds a completed-only default assertion. `test-fold-core.R:259–262` keeps both zero counts and adds the failed-only trade warning and typed-empty check. The native-input order, restoration, objective and diagnostic assertions can stand. `cut65.md:145–166`; `AGENTS.md:26–29`

**6–8. Cost, reviews and verdict**

- Rough estimate **200–350 production R lines** added or rewritten, excluding tests and help. No format, identity, hash, economics or fold-core change. Valid subset saves write fewer child rows. Reuse the two existing child queries and the admitted map, with grouped work over candidates and retained rows. Reuse ordering and avoid another full admission pass, extra SQL, or adding to the existing per-candidate scans. The proposal states the constraint but supplies no plan or measurement for the extra row work. `cut65.md:83–100,124–133,172–178`; `R/sweep-retention.R:305–310,483–485`; `optimization_coding_style.qmd:94–124`
- The Type 1 coverage check and Type 2 grouping challenge are sound on their recorded base. The patches address inherited rows, both keys, the full map and both orders, duplicates, failed guidance and admission reuse. The focused recheck was by the same reviewer. It missed the base-subset loss, the endpoint rule, the exact condition and test dispositions, and the post-format repeat plan. The recorded brief is provisional pending maintainer acceptance. **READY AFTER CORRECTIONS.** `cut65-review.md:4–14,19–51`

## Part B — Maintainer decision brief

A researcher can pool trades from completed strategies without accidentally counting a win from a strategy that stopped. On the example sweep, `ledgr_sweep_trades(sweep)` now returns the stopped strategy’s sole win. After the change, the same call warns and returns zero rows because the completed strategy made no trades. `ledgr_sweep_trades(sweep, "c34aec45")` then returns that win labelled `INCOMPLETE`.

- **What changes.** Wide returns and equity ask for completed IDs when the default would mix outcomes. Long histories show which paths stopped. Trades gain a status column. Saved subsets keep only their own observations, and reopening catches broken ownership.
- **What it costs.** About 200–350 lines of R plus help and tests. The main risks are rejecting a valid ragged or filtered result, overlooking missing observations, and slowing large reads. Approve the ragged test setup, the extra trade column, the explicit two-owner trade assertion and the failed-only warning check. The economic assertions stay intact.
- **How to disclose exclusions.** Approve one named warning with ordered IDs, even when no owner qualifies. Mention deliberate access only for stopped owners. The strongest alternative is result metadata. It avoids warnings in scripted use but is easier to miss when pooling trades.
- **Which requests and errors to change.** Reject duplicate IDs in wide exports, where a column currently collapses, and preserve the other selectors and timestamp ordering. A uniform duplicate refusal across exports is simpler to teach and changes more calls. Delegate the exact messages and class precedence, keeping existing error classes where they fit and giving missing promised evidence a distinct reason. New dedicated classes would make handling more precise and expand the public interface.
- **What to prove.** Require both owner keys before discarding rows and check the recorded endpoints and saved sequence. Allow interior gaps the evidence cannot disprove. Checking only bounds is cheaper and can miss a deleted final observation. Requiring a common grid would reject valid exploratory results.
- **What waits.** Approve the corrected proposal and test dispositions early if ready. Implement after Cut 64 integrates. Repeat on rebuilt stores at format 137, qualify alongside the run-display work where applicable, and reuse timing evidence only where its existing rules permit. `maintainer_decisions_2026-12-29.md:767–788,832–852`; `forecast_2026-12-29.md:210–227,251–264`
