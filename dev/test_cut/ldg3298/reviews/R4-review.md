# R4 review: bundle F3 (fold context, preparation), Type 1

Verdict: CHANGES_REQUIRED

Scope read: `work/F3.csv` and `ledger/F3.csv` (all 107 rows; old and new blocks compared token-wise for every converted, rewritten and moved row, and read in full for about 45 of them), `reports/F3.md`, `preview/F3.csv`, the eight F3 test files at `3f9082e1` (unchanged by integration since `8fdf1e3b`), the F3 section of `tests/claims.yml`, `claims_disposition.csv`, `ws52/mapping/{context,preparation}.csv` (no stale retains, every new_block_id resolves). No R was run.

Most rewrites are verbatim copies (token ratio 0.97 to 0.99 against the old block), so most oracles are unchanged. The defects are in the merges, the profile moves, the claim records and the anchors.

## Findings

**F3-1 (major).** `test-fold-context.R:493-743` (LTB-1128) and `:1124-1227` (LTB-0100).
- **What is wrong.** Fast blocks without durable runs were merged into blocks that then moved to review:
  - `test-flat-lazy-context.R:1`: fixture-built, 0.06 s, decision `keep`.
  - `test-pulse-context-accessors.R:1` and `:200`: fixture-built.
  - `test-availability-features.R:786`: no run.
  - LTB-0100 itself: one `ledgr_run`, 1.03 s.

  The pre-approved rule covers workers, real data or several durable runs. It does not cover these blocks. The report counts them among "9 ... moved under the pre-approved several-durable-runs rule".

  The old fast claims LCL-0535, LCL-0100, LCL-0089, LCL-0091, LCL-0119, LCL-0117 and LCL-0521 are ended as `absorbed` into new review-profile claims. LCL-1187's scope is word-for-word LCL-0117's. The "absorption" therefore hides a fast-to-review profile change.
- **Consequence.** The fast lane loses the only detectors of two rules in `contract-context-pulse-data`:
  - "Each requested column is built at most once; names() and str() enumerate without forcing columns" (the `build_counts` checks at :505-518).
  - Pulse-inspection/run feature parity.
- **Fix.** Keep the fixture-level assertions (:497-536, :690-742, and the strict-series local at :1163-1173) as their own fast blocks. Move only the run and sweep parts. Record every fast-to-review claim change as a profile narrowing for the maintainer, not as `absorbed`.

**F3-2 (major).** `test-fold-context.R:973-1005` (LTB-1163; work row `test-position-facts-context.R:405`).
- **What is wrong.** The disposition says "Add the feature-name-state counter from test-context-frame-retirement.R:75 and :273 here". This was not done; the block mocks only `schedule_query`, `feature_lookup_state` and `fill_axis`. The deviation is not in the report or the ledger.
- **Consequence.** LTB-0547 was retired on the basis that this block would take the counter. Its per-candidate check (`ledgr_projection_feature_name_state` == 2 for a two-candidate sweep) now has no detector. LTB-1128 counts only one run. The contract rule "once-prepared readable feature names ... per run or candidate" therefore loses its candidate half.
- **Fix.** Add the `ledgr_projection_feature_name_state` count to LTB-1163's mocks. Expect 1 for the run and 2 for the sweep.

**F3-3 (major).** `test-history-integrated-proof.R:1-12` (LTB-0411; ledger line 36).
- **What is wrong.** The row's decision is `fold_retire`/`delete`. F3 kept the block and gave this reason: "LCL-0401 has neither an accepted retirement nor a mapped replacement". The reason is false: `claims_disposition.csv:61` reads `LCL-0401 ... re-register: test-corporate-action-cash.R:259`.
- **Consequence.** A whole file survives against the accepted disposition. Its title, "a cash dividend is credited per split-adjusted share across a split", states a claim its fixture cannot witness: the report admits the fixture has no split fact. The header repeats the same wording.
- **Fix.** Delete the block as decided. End LCL-0401 at its re-registered detector (coordinate with F4 and the integrator). If the maintainer wants it kept, retitle it to what it asserts: cash = amount x held quantity.

**F3-4 (major).** Claim scopes promise what no block asserts, and some `absorbed` arguments cite assertions that do not exist.
- **LCL-0262** (`test-current-records.R:36-146`). Its scope was grown with LCL-0263's text: "Removed fill_model and as_tibble(type =) ... metrics require an explicit kernel, and the three compatibility conditions no longer exist". As the disposition directed, only the legacy-retention refusal was moved (:142-145). The ledger's absorbing assertion (line 43) cites `exists("ledgr_backtest")` and the `formals()` checks, none of which are in the block.
- **LCL-1183** (`test-fold-context.R:1503-1576`). The scope includes "requires explicit investor opening and costs ... refuses pre-attached schedules" and the identity-keyed compile/hash counts. None of these is asserted any more. The attached-schedule refusal was dropped although the disposition did not name it; its setup is left dead at :1535-1536.
- **LCL-0296** (`test-fold-preparation.R:1491-1537`). The scope still promises "called by no package code besides ledgr_pulse_snapshot() and by no documented strategy body". Those scans were dropped, as the disposition authorised. The ledger (line 61) claims they remain: "restricts ... source/documentation callers".
- **LCL-0262** again: its resume clause (missing rule, snapshot hash, history, non-integer) now has one rerun case.

The report states "Existing claims were not narrowed", which is false. F3 also applied the rule unevenly: for LCL-0322 it kept a pruned oracle because the claim still promised it, but here it pruned without touching the claim.
- **Consequence.** The claims index records detection that does not exist, and run 2 will credit absent coverage.
- **Fix.** Put each narrowing in the table below for the maintainer. Then either narrow the scopes on that decision, or keep the assertions. Correct the ledger `assertion` cells.

**F3-5 (major).** Wrong `rule` anchors. These blocks declare `contract-context-pulse-data` (Pulse Data And Axis-Aligned Accessors), but their rules live elsewhere:
- **Facts without a knowledge time** (LTB-0336, `test-fold-preparation.R:2505`). Belongs to `contract-availability-provider-and-timing`, whose text names `ledgr_fact_knowledge_missing`.
- **`contract-snapshot-point-in-time-facts`:**
  - civil dates (LTB-0284, :593)
  - effective and knowledge clocks (LTB-0288, :673)
  - correction graphs (LTB-0285, :694)
  - corporate-action clocks (LTB-0286, :742)
- **Fact compilers and membership counts** (LTB-0332, LTB-0334, LTB-0337, at :2054, :2105, :2570). Belong to the substrate and facts anchors, not pulse accessors.
- **carry_test_state chain** (LTB-0303, :418). Belongs to walk-forward.
- **Worker staging** (LTB-0294, LTB-0295, LTB-0296, at :1745, :1861, :1956).
- **Dividend credit** (LTB-0411, `test-history-integrated-proof.R:12`). Belongs to the corporate-action anchors.
- **Experiment construction and schedules** (LTB-0531, `test-fold-context.R:1504`; new claim LCL-1183 `source`). Belongs to `contract-config-construction` and the schedule rules.
- **Consequence.** The claims are filed under a rule they do not protect, and the file headers omit the anchors actually covered.
- **Fix.** Declare the owning anchor for each block, and list it in the file header as the brief requires for cross-family blocks.

**F3-6 (minor).** Stop reasons that do not hold.
- **Row `test-position-facts-context.R:186`** (ledger line 78). The report says the stopped target is ":49 ... a pure state transition witness". The disposition's target is :246 (row :246 says "Target for :186"), and :246 is itself a durable-restart comparison. The merge was feasible.
- **Rows LTB-0084, LTB-0091 and LTB-0104.** These stop on "different oracle". A merge carries the source's distinguishing oracle into its target, so this is not a reason. The real obstacle, moving into a review block, is not stated.
- **Consequence.** Extra durable runs in review, and the disposition is left unapplied with no valid reason.
- **Fix.** Apply the merges, or state the profile reason.

**F3-7 (minor).** Merges were pasted as verbatim `local({...})` copies, not consolidated. Discarding repeated setup and repeated assertions was the instruction.
- **LTB-0291 into LTB-0334** (`test-fold-preparation.R:2242-2448`). The disposition said "Move only the owner refusals, the mask check and a few literal answers". The whole block was copied, including the frozen-BASE count parity that was meant to go with LTB-0335. This deviation is silent.
- **LTB-0290 into LTB-0301** (:1456-1488). The strict and output-carry refusals repeat LTB-0301's own `carry2` refusal (:1416-1419).
- **LTB-0546 into LTB-1128.** Copied in full.
- **Consequence.** The size aim was missed. That miss is reported, but the rows are labelled `merged` as if consolidated.
- **Fix.** Reduce each merge to the assertions its target lacks.

**F3-8 (minor).** `test-pulse-context-accessors.R:232-237` (LTB-0094). The disposition says "The print-line assertions can go". They were kept, with no reason in the stop table. They assert copied print text, e.g. `"Cash:      100"`.
- **Fix.** Drop them, or name the deviation with a reason.

**F3-9 (minor).** Dead code and duplicates.
- **Dead code:**
  - `test-fold-context.R:535`: `duplicate_bars` is built and never used. Its refusal was dropped per the disposition, yet ledger line 10 still claims "rejects duplicate bar IDs".
  - `test-fold-context.R:1535-1536`: `attached` is never used.
  - `test-current-records.R:62`: `round_trip` is computed but its assertion was dropped.
  - `test-current-records.R:114`: a `for` loop over the single value `"old_identity_rule"`.
- **Verbatim duplicate helpers:**
  - `strategy_context_entrance_fixture` (`test-fold-context.R:314` and `test-strategy-context-entrances.R:13`).
  - `strategy_context_projection_run` and `strategy_context_run_capture_updates` (`test-fold-context.R:381` and `:473`).
  - `history_foundation_sessions` and `history_foundation_snapshot` (`test-current-records.R:8,29` and `test-fold-preparation.R:138,145`).
- **Stray blank lines:** three-blank-line runs at `test-pulse-context-accessors.R:9-11`, `test-history-continuity.R:6-8` and `test-history-integrated-proof.R:7-9`.
- **Fix.** Remove the dead lines, keep one copy of each helper, and remove the blank runs.

**F3-10 (minor).** The ledger `assertion` column describes checks that were removed:
- line 25: LTB-0123 "skips realignment", the mocked call count that was dropped;
- line 43: LTB-0265's existence and `formals()` checks;
- line 61: LTB-0302's source and documentation callers;
- line 104: LTB-0531's "cache compiled rules by identity".
- **Fix.** Describe what each block now asserts.

**F3-11 (minor).** Form issues.
- **Workstream words.** They remain in identifiers and run IDs in the rewritten blocks: `ws20_context_has_data_frame`, `ws41_`, `ws42_`, `ws43_`, `ws44_*`, `workstream37_*`, `run_id = "ws16-..."`, `"ws20-..."`. That is 177 hits in `test-fold-preparation.R` alone.
- **Formatting and comments.** The rewrite reformatted the code mechanically and stripped every explanatory comment. For example, the "independent oracle for a live-buffer leak" reason at old `test-context-frame-retirement.R:95-96` is gone. Literals are now broken mid-vector (`test-fold-context.R:498-501`).
- **Generic profile comments.** `# Original feature-preparation protocol workload.` (`test-fold-context.R:1059,1096`; `test-fold-preparation.R:3178`) states no reason. LTB-1168 prepares no features.
- **Fix.** Rename the identifiers, keep the reason comments, and state actual reasons on profile lines.

**F3-12 (minor).** Two more header and kind problems.
- **Dangling pointer.** The "Not tested here" line at `test-fold-preparation.R:10` points to `test-feature-adapters.R`. That file does not exist in the integrated tree: N4 converted it to `test-context-strict-features.R`.
- **Wrong `kind`.** LTB-0304 and LTB-0409 assert literal hand-oracle values (SMA 13.5, equity 1022; the session-3/4 literals) but declare `kind = "negative"`. LTB-0298 is a suffix invariant, also declared negative.
- **Fix.** Point to the existing file, and correct the kinds.

**F3-13 (minor).** `test-current-records.R:149-222` (LTB-0287, LTB-1106).
- **What is wrong.** The `ledgr_run` configs were replaced by `ledgr:::ledgr_walk_forward_base_config` through the new `context_config` helper. That is a different builder than the run path the identity claims cover. The disposition allowed "built without runs" but did not name this builder. LTB-0287 now has no runs yet stays in review.
- **Consequence.** The fault preview shows both blocks now detect none of the five faults they detected before (ledger lines 5 and 7, `faults_detected` empty). The report does not name this.
- **Fix.** Build the config with the run's own config builder (`ledgr_config`), and name the lost detections.

**F3-14 (minor).** Assertions sit outside the scope of the claim their block declares.
- **Row `test-availability-features.R:786`** (strict scalar series, fingerprint, gap parity) is merged into LTB-0100. Its declared claim is LCL-1172, "pulse inspection uses the run feature path".
- **LCL-1146 and LCL-1147** each carry the full LCL-0291 scope, sweep and walk-forward, although each block covers one half.
- **LCL-0285's precompute-identity clause.** LTB-0290 moved into LTB-0301, which declares LCL-0295. The block that declares LCL-0285 (LTB-0287) does not check that clause. Ledger line 52 records `LCL-0285:declared` regardless.
- **Fix.** Align each scope with its block, or declare the matching claim.

**F3-15 (note).** Some verbatim copies no longer detect `reused_lookup`, though their work rows listed it: LTB-0298, LTB-0299, LTB-0301, LTB-0322, LTB-0371 and LTB-1170. Nothing explains why, though the bundle still detects the fault through other blocks. Run 2 should confirm it.

**F3-16 (note).** The fast budget (10.18 s against 3.5 s) and the size aim (5,275 of 9,805 lines) are both missed. The report names both. The fast lane still runs several single-run blocks, which is inconsistent with the two-run blocks F3 moved: LTB-1163 (1.02 s, a run plus a sweep), LTB-0104 (0.98 s), LTB-1165 (0.97 s) and LTB-1153 (0.84 s).

## Narrowing table

| Claim | Clause lost | Block | Named in report |
| --- | --- | --- | --- |
| LCL-0535 (absorbed>LCL-1129) | fast profile; flat columns built once and names()/str() unforced lose their fast detector | LTB-1128 | partly (counted among "9 moved") |
| LCL-0100 (absorbed>LCL-1172) | fast profile for inspection/run feature parity | LTB-0100 | partly |
| LCL-0089 (absorbed>LCL-1175) | fast profile | LTB-0089 | partly |
| LCL-0091, LCL-0119 (absorbed>LCL-1176) | fast profile | LTB-0091 | partly |
| LCL-0117 (absorbed>LCL-1187) | fast profile | LTB-0117 | yes |
| LCL-0521 (absorbed>LCL-1183) | fast profile; explicit opening and cost refusals; pre-attached schedule refusal; identity-keyed revalidate/rehash counts | LTB-0531 | profile partly; clauses no |
| LCL-0263 (absorbed>LCL-0262) | fill_model/type formals, explicit metric kernel, three retired compatibility conditions (scope still lists them) | LTB-0264 | no |
| LCL-0262 | resume refusals for a missing or non-integer rule, a missing snapshot hash and missing history (one rerun case left) | LTB-0264 | no (authorised by the disposition) |
| LCL-0296 | no package caller besides ledgr_pulse_snapshot(); no documented strategy body calls it | LTB-0302 | no (authorised by the disposition) |
| LCL-0123 | realignment skipped for aligned signals (mocked count) | LTB-0123 | no (authorised by the disposition) |
| contract-context-pulse-data (LCL-0536 retired on cover by LTB-1163) | readable feature names prepared once per sweep candidate | LTB-1163 | no |
| unregistered (row `test-pulse-context-accessors.R:1`, `:200`, `test-availability-features.R:786`) | fast profile for fixture-level retired-name, accessor-ambiguity and strict-series witnesses | LTB-1128, LTB-0100 | no |
