# Cut 29, LDG-3295: the suite disposition

Accepted by the maintainer on 2026-11-30 ("accepted"): decisions 1 to 9
below, as proposed.

The two suite reviews (`suite_review_29_claude.md`, `suite_review_29_codex.md`
in this packet; their per-block tables in
`dev/test_cut/evidence/ldg3295/claude/` and `codex/`) agree on 731 of 1,369
blocks. `dev/test_cut/dispose.R` settles the rest by stated rules, an
independent adjudication of the 113 real conflicts
(`dev/test_cut/evidence/ldg3295/adjudication/`), and one override
(`dev/test_cut/overrides.csv`). The accepted table is
`dev/test_cut/evidence/ldg3295/disposition.csv`: one row per block, with
its decision, merge target, reason, both reviewers' decisions and the basis.
The working view with times and detections is `disposition_draft.csv` beside
it.

The table checks mechanically against the combined run 1:

- every fault a block detects keeps a surviving detector;
- every merge ends at a surviving block.

The table is for reference; the decisions below are what needs your answer.

## 1. Accept the disposition table as a batch

| Proposed | Blocks | Lines | Fast-lane local s |
| --- | --- | --- | --- |
| keep | 530 | 34,246 | 118.5 |
| merge into a kept block | 537 | about 24,200 | 102.3 |
| move to the review lane | 64 | about 5,000 | 50.8 |
| delete | 238 | about 11,500 | 26.6 |

The rules, in order:

1. A block that is a fault's only detector stays.
2. If both reviewers agree, take their decision.
3. Lane only: keep or review is decided by the profile and a 1 s threshold.
4. Delete or keep against merge: merge, when the merge chain ends at a
   surviving block.
5. Keep against delete: the adjudicator, who sided with the Claude reviewer
   102 times and with Codex 10 times, checking the covering blocks in code.
6. Override: the suite-wide article lint stays, because an `eval: false`
   chunk never runs and so cannot fail.

Fold-core keeps are rebuilt in WS52, not kept as written.

Accepted.

## 2. Claims that lose every detector (`dev/test_cut/evidence/ldg3295/claims_disposition.csv`)

75 claims:

- 10 re-register to a named surviving block.
- 64 retire, by kind:
  - documentation text, 16;
  - performance or call-count shape, 16 (the timing harness owns these);
  - governance or build, 14 (owned by their tools);
  - tombstones, 7;
  - dead code, 3;
  - helper or sink shape, 3;
  - vignette example adapter, 3;
  - other, 2.
- 1, LCL-0014, is suspended until WS14 (inert selector).

Accepted.

## 3. Budgets for the rebuilt fold layer

At most 15,000 maintained lines, including its helpers and invariant checker,
and about 10 s of local fast-lane time. The old fold layer is 37,891 lines
and about 175 s.

With these budgets the estimate after the cut is about 50,000 to 57,000
maintained lines, against 66,661 in `R/`, and a fast lane of 60 to 75 s
locally (about 80 to 110 s hosted, against 112 s). The frozen baseline stays
as recorded. The budget is the binding limit, so whether the 74 blocks both
reviewers call misclassified leave the baseline no longer matters.

Accepted.

## 4. Fixtures and the review lane

- One shared, write-protected master per snapshot shape (decision 6); a block
  that builds its own states why.
- Pre-approved move to the review lane: any block that starts workers, reads
  real data, or runs several durable runs.

Accepted.

## 5. Test form from the first file

The seven rules routed to governance (macro plan WS14a, 2026-11-30) apply
from WS51's first file:

- topic files;
- a named rule per block;
- fixed oracle kinds;
- the not-tested list;
- shared fixtures;
- per-layer budgets;
- extend before adding.

Accepted.

## 6. First fold-core file

Fold accounting: Execution Contract > Cost Resolution And Accounting Events,
and > Fill And Lot Validity. It uses all three layers, its current carriers
are small, and it owns four missed faults:

- `cost_fees_presummed`;
- `cost_notional_reassociated`;
- `ordered_total_by_sum`;
- `ovf_earlier_rows_skipped`.

Accepted.

## 7. Missed faults go to the rebuild

The 31 missed and 3 unreached product faults are covered in WS52 at the
placements `suite_review_29_codex.md` names (section 4), from the pin workloads
O6 caught them on.

`commit_late` takes the pin's `witness_prefix_reads` case (Codex). The
alternative is the Claude reviewer's "reachable only through the defensive
stop" exception.

Accepted: follow Codex.

## 8. Product findings, routed (the product stays frozen in this cut)

- **Dead code: the product cleanup cut.**
  - the dead feature accessors (delete them with their tests, or the helper
    gate flags them);
  - `ledgr_pulse_context()` and its fixture-only helpers;
  - the compiled FIFO run, pack and unpack, which have no `R/` caller (with
    WS14).
- **Legacy fallbacks against the pre-CRAN rule: their owner.** These change
  behaviour, so they need their own small cut.
  - the metric-context fallback;
  - the "DONE" fill-in of a missing retained status;
  - the NA `risk_chain` arm;
  - older sweep stores refused without `ledgr_sweep_schema_incompatible`;
  - LTB-0202's unclassed error.

Accepted; route as listed.

## 9. Process exceptions

- **The inventory commit.** The inventory was written before run 1 but
  committed after it, unchanged (md5 sums and write times in the LDG-3294
  README).
- **The tracer fault.** It was found by the Claude reviewer and repaired by
  the supplemental run. Both are recorded there.

Accepted as recorded.

## Speed account and anchors (record, from both reviews)

### Where the fast-lane reduction toward 112 s comes from

Local seconds of the accepted table's fast-lane blocks, measured on the
installed release head; these are not hosted seconds.

| Source | Local s | Kind |
| --- | --- | --- |
| deleted blocks | 26.6 | eliminated |
| merged blocks | 102.3 | mostly eliminated; the assertion moves into a target that already builds the fixture |
| moved to the review lane | 50.8 | moved, not eliminated; reported in review time |
| kept fold-core blocks | replaced | rebuilt within the fold-layer budget of about 10 s (decision 3) |
| kept other blocks | about 51 | shared fixtures and the five heavy files remove an estimated 15 to 25 s |

Expected order of the reduction: the fold-layer rebuild, then merges and
deletes, then moving work to the review lane, then fixture sharing among the
remaining blocks. The estimate is 60 to 75 s local.

The hosted-to-local ratio was about 1.30 at the registered calibration and
about 1.50 on the current records. Decision 10's three hosted records
settle the result.

Per-block cost actions:
- the 45 fast blocks above 2 s: `suite_review_29_codex.md` section 6 and
  `dev/test_cut/evidence/ldg3295/codex/speed_account.csv`;
- the split by decision: `suite_review_29_claude.md` section 4.

### Anchors

- **The pin successor (7f65733f).**
  - No suite block compares with it today. The parity harness
    (`dev/lean_core/parity`, evidence ldg3282 and ldg3292) owns it until
    LDG-3296's frozen reference fixtures take over.
  - In the rebuild, the reference layer imports portable pin values, with
    their provenance and scoped transformations.
- **The v0.2.2 private real-data reference.** No suite block; the
  maintainer's private gate owns it, and this cut charters no run.
- **The dense oracle.** No suite block depends on it; its repair stays with
  WS3.
- **A0.** Its anchor role is retired. Its unrelated negative proofs, and its
  17 output corruptions, are each assigned a continuing owner in
  `suite_review_29_codex.md` section 5. The one block that read an A0 record
  (`test-ws4a-carrier.R:589`) is retired; its config-hash proof survives in
  `test-current-only-records.R:3` and the literal pins named in
  `suite_review_29_claude.md` section 5.

## Correction: detecting cases for the missed-fault placements (WS50 close review round 1, finding 10)

`suite_review_29_codex.md` section 4 gives, for several faults, a verdict
string ("d0:CAUGHT d1:CAUGHT", "d0 fails_parity TRUE ...") where a pin case
belongs. The placements stand; the detecting cases are these (paths under
`dev/lean_core/parity/evidence/ldg3292/`). They are case addresses, not a
substitute for LDG-3296's expected-value extraction, digest and
transformation provenance.

| Fault | Recorded detecting case(s) | Source |
| --- | --- | --- |
| cost_fees_presummed | R2\|repeated_fixed_order_sensitive | o6/o6_cut18_results.csv |
| cost_notional_reassociated | R2\|notional; R2\|chain_slice2; R2\|notional_before_fixed | o6/o6_cut18_results.csv |
| ordered_total_by_sum | random_conflict_free_1 | o3/fifo_mutations_debug0.csv, example_stream |
| risk_cap_order | R1\|max_weight_bits | o6/o6_cut18_results.csv |
| risk_steps_reversed | R1\|order_long_only_first_bad_price; R1\|order_max_weight_first_bad_price | o6/o6_cut18_results.csv |
| sizing_classed_column_taken | R4\|atomic_numeric; R4\|atomic_character; R4\|atomic_logical; R4\|zero_length_numeric; R4\|column_subset_dispatch | o6/o6_cut18_results.csv |
| sizing_field_before_shape | R4\|atomic_numeric; R4\|atomic_character; R4\|atomic_logical; R4\|zero_length_numeric | o6/o6_cut18_results.csv |
| sizing_requested_unchecked | R4\|requested_nan | o6/o6_cut18_results.csv |
| sizing_unavailable_on_plain_path | R4\|reason_unknown; R4\|unavailable_row_with_quantities | o6/o6_cut18_results.csv |
| state_reset_skipped | R5\|patch_full_with_reset | o6/o6_cut18_results.csv |
| targets_empty_helper_taken | R3\|helper_empty_axis | o6/o6_cut18_results.csv |
| targets_helper_attributes_kept | R3\|helper_in_order | o6/o6_cut18_results.csv |
| targets_helper_reorder_accepted | R3\|helper_in_order; R3\|helper_reordered | o6/o6_cut18_results.csv |

LCL-0065 re-registers to `test-strategy-authoring-ws16.R:93 [LTB-0530]`, via
the assertions transferred from `test-strategy-context-entrances.R:109
[LTB-0085]` (finding 9); LDG-3296 and LDG-3297 still owe the assertion-level
preservation argument for its full scope.

## Correction: the corrected run 1 (WS50 close review round 1, finding 2)

With their publication bound actually installed, the bound-1 and bound-8
clean references fail five blocks that assume the default bound
(`dev/test_cut/clean_exclusions.csv`). In the corrected run 1
(`dev/test_cut/evidence/ldg3294/run1_corrected/`):

- Three faults become missed: `expand_extra`, `expand_whole` (d0 b1) and
  `hold_in_loop` (d0 b8). Their only detections were by those blocks.
- Placements in the rebuild:
  - `hold_in_loop` keeps the placement of `suite_review_29_codex.md`
    section 4.
  - `expand_whole` and `expand_extra` go to the reference layer: a run at
    publication bound 1 compared exactly with the pin's whole-run expansion
    (item 6's batch-one proofs, `dev/lean_core/parity/evidence/ldg3292/i6/`),
    beside `nonfill_block_unsplit`'s bound-1 case.
- The accepted table passes `dispose.R`'s checks against the corrected run:
  no fault loses its last detector.
- `test-ws4a-carrier.R:3648` (the D2 staging block) was kept by the sole
  rule as `hold_in_loop`'s only detector. That basis is gone, and both
  reviewers would delete it. It stays kept as accepted unless the
  maintainer deletes it.
