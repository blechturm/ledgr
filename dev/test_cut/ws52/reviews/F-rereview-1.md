VERDICT: PASS

Re-review of bundle F at `C:/Users/maxth/ledgr-wt/cut29-review`, commit `1a1d756c`. Paths are relative to that worktree.

## Round-1 findings

- F1: resolved. `mapping/risk.csv` keeps `test-risk-fold.R:824` as `retain` and names the unrecorded binding-negative cap (-50 to -10). LCL-0850 is narrowed to "negative targets within the cap pass unchanged".
- F2: resolved. The `test-strategy-contracts.R:139` row is `retain` and names both gaps: the combined missing+extra message, and plain, named, axis-ordered `Inf`.
- F3: resolved. LTB-0852 and LTB-0866 are now fast. The second-run lookahead is split out into review LTB-0868, with a reason. Accounting's LTB-0574 lookahead is also review, with a reason. `reports/F.md` and the response disclose the budget overrun.
- F4: resolved. The R5 selection now has the 24 `value_*` cases plus the broadcast, reordered, subset and unknown-field patches. The inputs in `strategy_boundary_inputs()` match `cut18_witness.R:139-201`. The preview credits LTB-0864 with detecting `state_broadcast_accepted`. The ws17:22 and ws17:192 retain reasons now name only what is still unrecorded.
- F5: resolved. The header names event-staging, and LTB-0853 is now a real refusal. Its class and message come from `s4_wrap_plan_p1`, and its entry population from `s4_life_capacity_p1`. The private-field asserts are gone. The input matches that workload's room: one opening, three pulses, four incoming rows. Both owned handler faults fail by assertion in the preview. (See FR1 for the boundary.)
- F6: resolved. The header now cites `contract-availability-targets` for the short refusal.
- F7: resolved. LTB-0854 and LCL-0854 are removed. LCL-0852's `oracle_class` now names only the pin decision columns.
- F8: resolved. LTB-0850 wraps its value cases in `tryCatch`, and the preview credits `risk_steps_reversed` to LTB-0850 and LTB-0851. LTB-0866 no longer declares `sizing_rows_after_decisions`.
- F9: resolved. The `test-fifo-torture.R:2` retain now names the accounting-replay topic (`test-fold-accounting-replay.R`) and its gap.

## New findings

FR1 (minor). `tests/testthat/test-fold-risk.R:77-96` (LTB-0853) and LCL-0853's scope ("beyond its entry-relative room").
- Defect: the block checks only the over-room side (incoming 4). It never checks that the room is entry-relative.
- Failure scenario: change `R/fold-facts.R:62` to `hmax <- as.integer(max_events)`, dropping `entry`. LTB-0853 still passes, because required 5 > 3 refuses just as 5 > 4 does. Yet the faulted product would refuse the pin's `s4_wrap_plan_p1_eq` case (n = 3, which the pin accepts), since 1 + 3 > 3.
- Smallest fix: add the recorded at-room control. `ledgr_facts_capacity(state, 0L, 3L)` must return without error, which `s4_wrap_plan_p1_eq` records. Or narrow the scope to "refuses four rows over the room".

FR2 (minor). `tests/claims.yml`, LCL-0868: the anchor is `contract-strategy-outputs`.
- Defect: no-lookahead is the decision-and-fill-contexts rule, which is where accounting's LCL-0556 cites it.
- Consequence: a reader tracing that contract rule to its witnesses misses this claim.
- Smallest fix: set `source` to `contracts.md#contract-execution-decision-and-fill-contexts`.

## Checked

- New refusal case `dev/test_cut/pin_refusals/fold-accounting.R`: it builds the same input as `overflow_run()` (prices, positions, sessions, opening, strategy). `ledgr_test_expect_refusal()` compares the full class chain and the message exactly. The recorded chain in `fixtures/fold-accounting/refusals.csv` is at least as strict as the old two-class assertion.
- Every pin-anchored run the bundle owns now has exactly one invariant block (fast) and one lookahead block (review, with a reason): `costed_run` has LTB-0573 and LTB-0574; `sizing_notice` has LTB-0867 and LTB-0868.
- The preview CSVs credit each changed block consistently with its assertions.
- No regression. All 21 blocks pass with debug off (standalone `test_file`, installed cut29-lib). The 11 replacement rows and the remaining blocks are unchanged or stronger.
- Fast-profile time measured standalone, debug off:
  - risk: 1.79 s (LTB-0852 builds `costed_run` when the file runs alone);
  - strategy outputs: 1.78 s;
  - accounting: 3.15 s.
