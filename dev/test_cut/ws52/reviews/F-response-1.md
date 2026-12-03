# Bundle F response, review round 1

Mapping, preview and report paths below are relative to dev/test_cut/ws52; bare topic filenames are under tests/testthat.

- F1: retained - mapping/risk.csv:16 keeps test-risk-fold.R:824 for the unrecorded binding-negative cap (-50 to -10); tests/claims.yml:5770 narrows LCL-0850 to negative targets within the cap passing unchanged.
- F2: retained - mapping/strategy-outputs.csv:5 keeps test-strategy-contracts.R:139 for its combined missing-B/extra-C message and plain, named, axis-ordered Inf refusal; neither is in the selected records.
- F3: fixed - tests/testthat/test-fold-risk.R:69 and test-fold-strategy-outputs.R:170 put both fold references in fast. LTB-0867 is the fast invariant, with the second-run lookahead split into review LTB-0868 at :190. Accounting's existing lookahead is review at test-fold-accounting.R:117, following integrator decision 2; its claim promise is updated. reports/F.md:35 discloses the measured budget impact.
- F4: fixed - tools/pin-reference/strategy-outputs.R:10 selects all 24 recorded R5 field values and the requested broadcast/reordered/subset/unknown-field patches; test-fold-strategy-outputs.R:84 builds their matching inputs. Mapping rows :22-23 retain only remaining declaration/axis lifecycle/view and live callback-sequence gaps. Fast LTB-0864 now detects state_broadcast_accepted (preview/strategy-outputs.csv:29).
- F5: fixed - test-fold-risk.R:3 names event-staging; LTB-0853 at :77 now asserts an actual capacity refusal and unchanged entry prefix, using recorded s4_life_capacity_p1 entry population and s4_wrap_plan_p1 refusal. Private field-value assertions are removed. Selection and provenance are tools/pin-reference/risk.R:22 and fixtures/risk/PROVENANCE.md:20. Both owned handler faults fail assertions in preview/risk.csv:11-12.
- F6: fixed - test-fold-risk.R:1-3 cites both target-risk and availability-targets, plus event-staging, covering the short-refusal part of the mixed negative block as the review permits.
- F7: fixed - duplicate LTB-0854/LCL-0854 is removed; costed_run has only accounting's LTB-0573 invariant and LTB-0574 lookahead. tests/claims.yml:5785 corrects LCL-0852's oracle to pin decision columns.
- F8: fixed - test-fold-risk.R:50 catches value-case conditions, so risk_steps_reversed now fails LTB-0850's exact-value assertion (preview/risk.csv:15). test-fold-strategy-outputs.R:172 drops sizing_rows_after_decisions from LTB-0866's declarations; its generic diagnostic-corrupt error receives no assertion credit there.
- F9: retained - mapping/accounting.csv:19 assigns test-fifo-torture.R:2 to fold-core accounting replay (test-fold-accounting-replay.R), retaining its stored-fill/fee/realized-P&L reconciliation gap beyond isolated kernel comparisons.

Integrator decisions also applied: accounting's unrecorded overflow literal now comes from the installed pin capture in dev/test_cut/pin_refusals/fold-accounting.R, its digest, and fixtures/fold-accounting/refusals.csv; LTB-0576 asserts the full recorded class chain and message. The other refusal literals already have contract or pin-record authority. Each reference scenario has one invariant and one lookahead owner. There are no added durable scenarios or duplicate frozen tables.

Fresh serial standalone fast-profile times, seconds, installed cut29-lib; package/helper setup excluded:

| Topic file | Debug 0 | Debug 1 |
| --- | ---: | ---: |
| test-fold-risk.R | 1.64 | 1.75 |
| test-fold-strategy-outputs.R | 2.10 | 2.08 |
| test-fold-accounting.R | 3.67 | 3.77 |

In one process with accounting first, risk reuses costed_run and takes 0.17 / 0.17 s; strategy outputs takes 1.53 / 1.50 s. Full details and all 74 retained-row reasons are in reports/F.md.

Validation: claims-index generation passes; all 20 fast and two review blocks pass debug 0 and 1. Clean runs pass all 22 blocks at d0/b65536, d1/b65536, d0/b8 and d1/b1. All 59 registered fault conditions were rerun after clean runs: 41 of 57 product conditions detected, 16 uncredited, two controls reported separately. All 16 owned missed faults remain detected; fast LTB-0866 catches sizing_intent_dropped. All 85 mapping rows reconcile: 11 replacements and 74 retains. Scratch/raw fault outputs are only in ws52-out/f/fix1; the new pin refusal record is only in pin-outcomes-7f65733f-refusals. No commit.

## Decisions

- Budget: the fold references remain fast despite exceeding the 1 s standalone aim for risk and strategy outputs. The maintainer owns the whole-layer budget decision; no rule was moved to review to conceal this cost.
- Retirement: F1/F2's exact gaps and F4/F9's remaining integration scopes stay retained. They require their recorded witnesses or a separate retirement decision before removal.
- No product-versus-pin class/message difference or disputed finding was found.
