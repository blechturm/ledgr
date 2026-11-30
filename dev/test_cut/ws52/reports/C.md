# WS52 / LDG-3297, bundle C: carrier, publication, accounting replay, other

Author: Claude. Worktree `ws52-c`, nothing committed, product unchanged.

## Files, blocks and claims

| File | Lines | Blocks (fast / review) | Claims |
| --- | --- | --- | --- |
| `tests/testthat/test-fold-carrier.R` | 561 | 15 (8 / 7) | LCL-0700 to 0713, 0724 (LTB-0700 to 0713, 0724) |
| `tests/testthat/test-fold-publication.R` | 397 | 8 (4 / 4) | LCL-0714, 0715, 0716, 0718, 0719, 0725 (new); LCL-0138 on LTB-0717 and LCL-0551 on LTB-0720 (existing claims, scope and profile covered) |
| `tests/testthat/test-fold-accounting-replay.R` | 136 | 3 (3 / 0) | LCL-0721 to 0723 |

Review round 1 (`reviews/C-review-1.md`, response `reviews/C-response-1.md`)
added the lookahead blocks LTB-0724 and LTB-0725, inline invariant checks on
every completed run compared with the pin, and the pin's recorded refusals
(`dev/test_cut/pin_refusals/fold-*.R`, `fixtures/fold-*/refusals.csv`).

- The "other" topic has no file. Its four rows are:
  - three merges into other bundles' targets;
  - one retained census.
- Claim IDs LCL-0717 and LCL-0720 are unused.

Supporting files:

- `tests/claims.yml`: 24 new claims below "Converted claims", in the file's
  CRLF endings. `tools/generate-claims-index.R` accepts the view. The
  regenerated `tests/claims-index.md` was reverted for the integrator.
- `helper-shared-fixtures.R`, bundle-C section (62 lines):
  - one fixture, `tight_cash`;
  - one reference scenario, `tight_cash_run`;
  - `ledgr_test_store_run()`: a scenario run whose store rows are read,
    returning the tables the shared checker reads as well.
- `tools/pin-reference/fold-carrier.R` (144 lines), `fold-publication.R`
  (22) and `fold-accounting-replay.R` (28).
- `tests/testthat/fixtures/`, each directory with a `PROVENANCE.md`:
  - `fold-carrier/`: 18 CSV, 106 KB;
  - `fold-publication/`: 4 CSV, 50 KB;
  - `fold-accounting-replay/`: 1 CSV, 8 KB.
- No accepted difference touches a selected cell. The `runs` and
  `run_telemetry` transformations drop columns that are not selected.
- `dev/test_cut/ws52/mapping/*.csv` and `dev/test_cut/ws52/preview/*.csv`
  for the four topics. The scratch drivers are in `ws52-out/c`.

## Fast-lane time (local, standalone process, seconds)

| File | Fast d0 | Fast d1 | Review d0 | Review d1 |
| --- | --- | --- | --- | --- |
| carrier | 2.06 | 2.06 | 26.8 | 26.5 |
| publication | 1.25 | 1.25 | 6.1 | 6.1 |
| accounting replay | 0.75 | 0.78 | - | - |

After review round 1. The lookahead block LTB-0724 is about 20 s of
carrier's review time; publication's fast time grew by the added negative
witnesses.

- **Carrier's fast time** is 1.5 s of one durable run: the invariant
  block's cached `tight_cash_run` reference, with the fixture master build
  and the process's first-run warm-up. The seven module blocks take 0.4 s.
- **Over budget.** Carrier is over the 1 s aim. It meets it only if that
  first durable run's warm-up is shared with an earlier file, or if the
  invariant block moves to review. That is not decided here (see the open
  decisions).
- **Review blocks.** Every other durable run, sweep or probe-seat run is a
  review block with its reason in a comment.

## Fault preview

`dev/test_cut/fault_run.R` ran on each file alone, at each fault's
registered debug and bound. The clean case passes at every condition used:

- carrier: d0 b1, b8 and b65536; d1 b65536;
- publication and accounting replay: d0 b8 and b65536; d1 b65536.

After the comment-only profile fixes and the two LTB-0702 assertions, the
carrier's clean cases and the faults LTB-0702 declares were run again.
After review round 1 all three previews were rerun in full: no outcome
changed, except that publication now also detects `fill_price_ulp`,
`write_in_loop` and `zv_valued_prefix_reported` through the checks on
s3_many_gaps (LTB-0718, LTB-0725).

Missed and extra faults assigned to bundle C, each detected by its declared
block, by assertion, with its site reached:

| Fault | Condition | Detected by |
| --- | --- | --- |
| `expand_whole`, `expand_extra` | d0 b1 | LTB-0707: each pulse expanded alone at bound 1 |
| `hold_in_loop` | d0 b8 | LTB-0707: no expansion during P5 |
| `nonfill_block_unsplit` | d0 b1 | LTB-0708: ledger appends hold at most 1 row |
| `valuation_stop_counts_pulse`, `terminal_stop_counts_pulse` | d0 b65536 | LTB-0709: pin telemetry and completion |
| `capture_validation_deferred` | d1 b65536 | LTB-0710: the pin's condition |
| `commit_late` | d0 b65536 | LTB-0712: the pin's prefix reads |
| `capacity_check_dropped`, `room_without_entry` | d0 b65536 | LTB-0719: the pin's sweep rows and prefix |
| `record_lost_at_growth` | d0 b65536 | LTB-0718, with the fault's registered signal (".") and reach (see below) |

Two missed faults are not detected here; test-fold-accounting.R owns them,
as stated in the assignment:

- `ovf_earlier_rows_skipped` (LTB-0576);
- `ordered_total_by_sum` (LTB-0575).

The faults the old blocks detected:

- **Carrier.** Detected by their declared blocks:
  - `kahan_step_on_openings`, `merged_repeated_openings`, `last_row_refusal`
    (LTB-0703);
  - `simple_admits_over`, `simple_close_sign` (LTB-0702);
  - `afford_generators_last` (LTB-0705);
  - `reason_levels_swapped` (LTB-0706; a value fault with no reach marker);
  - `ovf_check_too_early`, `ovf_delta_check_omitted` (LTB-0711).

  Detected, with no block declaring them, by the run blocks:
  - `batch_fault`, `cost_columns_short`, `drop_hold`, `fault_before_append`;
  - `fill_price_ulp`, `sizing_skip_recorded`, `targets_wrong_refusal`;
  - `worker_capacity_lowered`, `write_in_loop`, `leg_error_replaced`;
  - the two controls.

  Not detected:
  - `capacity_late` (old detector: the retained probe-helper block :201);
  - `live_positions` (retained :1409);
  - `risk_short_check_skipped` (retained :2409).
- **Publication.** `leg_error_replaced` and `leg_rollback_skipped` are
  detected by LTB-0720. The generic run faults are detected by LTB-0718,
  0719 and 0720. Not detected, each owned by a retained row:
  - `drop_hold` and `hold_position` (LTB-0554);
  - `clean_rule_ignores_marks`, `reused_lookup` (LTB-0556);
  - `affected_contribution_dropped`, `resolved_fees_ignored`,
    `stop_affected_unspecified`, `zv_valued_prefix_reported`,
    `fill_price_ulp` (LTB-0519; carrier's run blocks detect `drop_hold` and
    `fill_price_ulp`);
  - `write_in_loop` (detected by carrier).
- **Accounting replay.** LTB-0721 detects `simple_admits_over`,
  `swapped_fee_split` and `simple_close_sign`.
  - The generic run faults of the old :110 block are detected by carrier's
    run blocks, not by this file (it runs no fold).
  - `zv_metrics_not_withheld` belongs to the retained LTB-0107.

Every old fault with no detector in bundle C's files belongs to a row
mapped `retain`.

## Retain rows and why

Round 1 turned every row whose new block missed part of the old block's
assertions into a retain with its gap named in the mapping's `retain`
column: carrier :148, :205, :291, :705, :729, :761, :949, :1030, :1062,
:1112, :1155, :1611, :1839, :3004, :3054, :3204; publication
fills-streaming :46, LTB-0520, LTB-0521 (equity summary part); accounting
replay :110 and LTB-0019; other AT8, LTB-0392, LTB-0487. The list below
keeps the earlier retains.

**Carrier (17 earlier rows):**

- **LTB-0279.** The source-text phase checker of stage write sets and
  service owners, an architecture census in review. Its `hold_in_loop`
  placement moved to LTB-0707.
- **Probe-helper :43, :67, :96, :118, :172, :201, :228.** These test the
  fold-probe helper, not a contract rule; each row names its trust
  obligation (specification rejection, equivalence, hook reach, frozen
  observations, unwind, cache invalidation, function marks).
- **[R199], :266.** The debug-reach witness for the debug-only plan-carrier
  check.
- **LTB-0550.** Only partly carried, by LTB-0721 and 0722. Not carried: the
  replay of corporate cash and lifetime write-off, and the schema-catalogue
  and documentation-text checks.
- **D5 D21, :1409.** The context carries no next-bar value; this is owed to
  the context topic. The shared lookahead check covers decisions, not
  context fields.
- **Planner refusals, :2409.** No recorded condition and no contract
  literal for the per-fill messages and order.
- **V-publication V-leg, :2821.** The refusal controls of the debug-only
  publication and leg validators.
- **Compiled overflow, :3238.** The spot_fifo sweep path is not exercised.
- **Staging construction, :3295.** It follows :2821.
- **D2, :3648.** A source-text census and its runtime exactly-once
  publication controls, kept as accepted unless the maintainer deletes it.
- **Expected-cash domain, :3864.** The controls exercise the plan carrier
  validator, an internal hand-off production runs only in debug (LR-13): no
  contract literal or pin record, and a fast block could not reach it with
  debug off.

**Publication (5 earlier rows):**

- **LTB-0554.** The decoder, a result reader; review.
- **LTB-0556.** Not a result reader: fold-core production behaviour
  (LR-23), `ledgr_marks_clean()` certification (exact, missing-safe) and its
  order after P2 and before expansion. Its mark controls are retained, not
  converted.
- **LTB-0515.** Handler-level publication deltas with independent
  arithmetic; no pin record exists at handler level. The durable deltas are
  pinned by LTB-0572 and LTB-0707.
- **LTB-0521.** The memory summary's equity prefix. Its 70-chunk
  diagnostic growth witness moved into LTB-0714.
- **LTB-0519.** Worker sink transport, review lane.

**Accounting replay (3 rows):**

- **LTB-0021.** The heavy-protocol fetch boundary.
- **LTB-0107 and LTB-0108.** Result print and summary.

**Other (1 row):**

- **LTB-0331.** The execution-mode branch census.

**Merges into other owners' targets.** These have no new block here; each
target's rebuild must carry the assertion:

- carrier :205 and :761 go to bundle F's `test-lot-accounting.R:3`;
- carrier :1611 goes to bundle F's `test-strategy-contracts.R:139`;
- publication LTB-0520 goes to `test-sweep-parity.R:203`, outside the WS52
  topics;
- other AT8 goes to bundle E's LTB-0202;
- other LTB-0392 goes to bundle B's LTB-0292;
- other LTB-0487 goes to bundle E's LTB-0052.

## Decisions not made within this brief

1. **Messages.** Settled in round 1 by recording the pin's refusals
   (LTB-0701, LTB-0714, LTB-0716, LTB-0722); every record equals the
   current product. The replay's "malformed metadata" case and the planner's
   per-fill refusals stay retained. LTB-0716's two duckdb constraint
   messages are recorded as a test renders them (`cli.unicode` FALSE).
2. **Misclassed blocks.** Decoder, print, summary and fills-streaming are
   result readers. They were retained or moved to the accounting-replay
   file, not rebuilt as fold core. Whether they leave the fold layer is the
   maintainer's call.
3. **Debug-only validator module tests.** The contract says the carrier
   group invariants are "covered by module tests". The old module controls
   for the publication, leg and plan validators are retained, not rebuilt.
4. **Carrier's fast time.** Over 1 s standalone because of the one
   reference run. The alternatives are to keep it fast or to move LTB-0713
   to review.
5. **`record_lost_at_growth`.** It is detected through the run's error: the
   product refuses the corrupted record at the store, a duplicate key
   masked as a transaction abort. The fault's registered signal is "." and
   the site is reached. The row comparison never runs, so this is not an
   assertion-level detection.
6. **LTB-0707 combines two kinds.** It compares the pin's tables at bound 1
   (reference) and checks the expansion order through the probe (an
   ownership witness). It is declared `reference` and kept as one block, to
   avoid a second probe run.
7. **The bound-one blocks set the bound themselves.** They read the
   installed `loop_publish` bound and replace it with 1 through the existing
   fold probe. Under the harness at bound 8 they therefore still run at
   bound 1.

## Not finished

- No run 2. No claim-preservation review beyond the mapping's assertion
  column.
- The cross-bundle merge targets were not checked for the merged
  assertions.
