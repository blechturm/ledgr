# LDG-3286: reconciliation of the LDG-3280 rows

LDG-3286 acceptance item 1 (every existing row against the final plan) and
the R132/R135 item. Nothing in R/, tests/ or the inventory changes; another
step applies the corrections.

## Files

- `reconcile.csv`: one line per inventory row (197). Columns: `row_id`,
  `status`, `reason`, then the replacement values of `handling`,
  `target_or_authority` and `justification` for corrected rows (empty means
  unchanged), and `question` for rows that go to the maintainer. A
  `needs_maintainer` row also carries its proposed values.
- `demonstrate.csv`: the corrected rows with a b part. For each: whether
  `remap_demo.R` can demonstrate the new remap on scratch code now, the
  before and after in outline, the witness, or why it is a Cut 28 gate.
  Nothing in it was run.

## Counts

| Status | Rows |
| --- | ---: |
| confirmed | 142 |
| corrected | 50 |
| needs_maintainer | 5 |

Of the 50 corrected rows:
- 26 are a rows that take their seam point and witness from the seam seed
  (Section 7). They bind once LDG-3284 is accepted. Four of them change more
  than the seed says: R020, R086, R113 and R143.
- 24 are other corrections, R132 among them (Section 6 of the seed): the
  final list, the name map, the holistic findings or the refusal census
  changed what the row relied on.

## Rows for the maintainer

- **R035** [LTB-0139] and **R107** [LTB-0089], the direct-context halves.
  Both blocks call `ledgr_update_pulse_context_helpers()` directly;
  R107 also calls `ledgr_filter_pulse_context_features()`. R035's calls
  include the `ledgr_invalid_alias_map` refusal witness. Addendum 1 rule 4
  deletes both functions and keeps `ledgr_pulse_context()`'s signature,
  which takes no projection, `pulse_idx`, `feature_ids` or
  `active_alias_map`. These halves have no remap target. How should direct
  tests build a context with a feature projection after rule 4? The
  options:
  - new arguments on the rebuilt constructor;
  - a run or `ledgr_pulse_snapshot()`;
  - retiring the halves, which weakens them.

  The same gap hits unrowed blocks in test-pulse-context-accessors.R,
  test-flat-lazy-context.R, test-strategy-context-entrances.R and
  test-feature-map-read-surface.R (the supplement census).
- **R043** [LTB-0278]. The approved row kept a direct test of
  `ledgr_fold_stop_result()` and `ledgr_fold_diagnostic_rows()`.
  compare_v1.csv moves both from kept to old fold only, and the list
  deletes both. The refusal census retires the stop refusal (LR-17) and
  the equity capacity refusal (LR-30, not LR-17 as the row said). The
  proposal is to delete the whole block, with R172 as the stop-shape
  witness. Questions:
  - Do you approve retiring the stop-result half?
  - Should LCL-0276 retire, or point to R172 or to the rebuilt LTB-0279?
- **R168** [WS4a W1]. This is the row's open question, carried over by the
  seed. Lean P4 writes the leg columns before it advances `event_seq`; the
  pin's declared order advances the sequence first. Does the lean order
  meet pulse plumbing R9?
- **R172** [WS4a F4.49 O3.78]. There is no stop-application function after
  the switch. Proposed: two exact controls in place of the old doubling
  counter:
  - doubled `processed` gives the clean count plus one per stop;
  - a duplicated stopped row changes the writer count by one per stop.

  The caller-scan half retires (c). Do you approve this, rather than the
  seed's "the mutant's counter differs"?

## Findings for other steps

- **Seam seed (LDG-3284)**
  - R086's seam relies on a plain function resolver reaching the planner
    through `lean_cost_steps()`. Seed v2 4.4 deletes `lean_cost_steps`,
    `ledgr_plan_resolve` and the non-package-resolver branch. The
    reconciled row uses the base package resolver and an S1 mock of the
    merged `ledgr_cost_model_resolve`; the seed text should follow.
  - R020's proposed witness is caught only if the block keeps a
    handler-side "no DISPOSITION for the failed candidate" assertion.
  - R143: after A H8, E no longer calls `ledgr_risk_validate_compiled_plan`
    itself. The block must also assert one call outside P2, so the counter
    is shown to bind.
  - R113's finding (the fixture holds, so the planner half is vacuous) is
    settled with a mark after `actionable <- ...` in P3. No fixture change
    is needed.
- **Final list (LDG-3285)**
  - LDG-3290 (B H5) makes the writer's `release()` drop its buffers.
    switch_list.csv lists `ledgr_columnar_diagnostic_writer` and
    `ledgr_fold_diagnostic_writer` as unchanged, so the successor checker
    would flag that change. R006's post-release drain is gated on it.
  - Class (b) deletions break three exact name-keyed censuses. The P3
    execution-view comparison (`lean_p3_plan#1`) is an approved allowance
    in R131, R144 and R150, so each row drops it.
- **Refusal census vs LR-18 (R081)**
  - The census keeps both of the payload builder's refusals in production,
    unchanged.
  - The row's "debug witness" relabelling is therefore withdrawn. The
    block needs no change (now d).
- **Kernel scan sets**
  - `ws4a_kernel_names` is shared by R135, by [WS4a D17 F4.35] (unrowed)
    and by `ws4a_d3_whole` (R131).
  - If Cut 28 adds `ledgr_lot_simple` and `ledgr_lot_general` to the shared
    vector, D17 needs a supplement row.
  - R135 lists its own full kernel set either way.
- **Holistic A H6 (R026, R182, R186)**
  - The spec loses more fields than the three retired controls:
    - `id_to_idx` and `start_idx`;
    - the constant `strategy_is_functional` branch;
    - B H6's dead fields, `spec_version` among them.
  - R026's frozen list and its `spec_version`/`id_to_idx` assertions
    follow these removals.
  - The exact field set is the one LDG-3290 lands.
  - Unrowed callers that pass `start_idx` (test-corporate-action-cash.R,
    test-run-continuity.R) belong to the supplement.

## How the rows were checked

1. `names.R` cross-referenced every `lean_*` and `ledgr_*` name cited in a
   row against switch_list.csv and name_map.csv; 143 rows cite a name
   whose plan is not "unchanged" or "move". The scratchpad scripts are
   `names.R` and `blocks.R`.
2. `blocks.R` located each row's test block by parse data and scanned its
   source for callees whose plan changed: the deleted context helpers, the
   rebuilt constructor, the merged kernel and resolver, and the deleted
   diagnostic and stop functions. This found the R035, R107 and R025 calls
   the rows did not cite.
3. The 14 class changes in compare_v1.csv were checked against every row
   that called a function "kept": R004-R006, R025, R043, R167 and R169 for
   `ledgr_fold_diagnostic_rows`, `ledgr_fold_diagnostic_segment` and
   `ledgr_fold_stop_result`; R028 for `ledgr_fold_plan_event_kinds`; R095
   and R142 for `ledgr_validate_post_risk_quantities`; R146 and R154 for
   `ledgr_carrier_execution_view`.
4. Rows whose claim rests on a census, a debug site or a refusal were read
   against classify_debug_sites.csv and refusal_census.csv:
   - R131, R144, R150 (censuses);
   - R081, R095, R142, R164 (refusals);
   - R043 (LR-30).
5. Then I read the blocks and the code they depend on:
   - test-ws4a-carrier.R D7, D25, D3, D3 3166 and O3.28;
   - test-fold-phase-contract.R LTB-0278;
   - test-execution-spec.R's spec block and helpers;
   - test-availability-diagnostic-production.R;
   - test-feature-accessor-scaling.R and test-strategy-context-projection.R;
   - test-context-frame-retirement.R LTB-0547;
   - test-risk-fold.R's resolver block;
   - fifo.R, plan.R and the loop.R stages and terminal transfer.

   I used the seam seed, the addendum, seed v2 4.4 and the holistic
   findings A H4-H10 and B H4, H5, H6 and H12.

A row is confirmed when none of its subjects changed plan, or when the
change is the one the row already states, and its anchors still exist. No
block was run. Line numbers are on the working tree at 7269cc4e (lean files
unchanged since a9ee8297).
