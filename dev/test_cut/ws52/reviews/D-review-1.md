VERDICT: CHANGES_REQUIRED

Reviewed at `C:/Users/maxth/ledgr-wt/cut29-review`, commit 28bb8300.

## Real defects

D1. `tests/testthat/test-fold-availability.R:79-95` (LTB-0751, LCL-0751) and `tools/pin-reference/availability.R:28-45`.
What is wrong: the block replays 7 of the 10 recorded W4 affordability cases. None of the 7 can tell "generators first" from "generators last": in every one, the consumer is accepted or refused the same way under both orders. The one recorded case that does tell them apart, `W4|large_axis_few_candidates` (cash 6; the +7 generator must be credited before the -5 and -2 purchases), was not selected. Bundle C's `test-fold-carrier.R:192` (LTB-0705) already replays all 10 W4 records from a second frozen copy (`fixtures/fold-carrier/affordability.csv`), and it detects `afford_generators_last`.
Consequence: the claim scope of LCL-0751 ("credits accepted generators before stable ID ordered purchases") is not carried. Under `afford_generators_last` the block reaches its site and passes (`ws52-out/d/afford_generators_last_d0_b65536.csv`, row 2). The suite also holds two frozen copies of the same pin records under two claims.
Smallest fix: delete LTB-0751 and `fixtures/availability/affordability.csv`, and point LCL-0751 at LTB-0705, or fold its scope into LCL-0705. If the block stays, select all 10 W4 cases.

D2. `test-fold-availability.R:45-48, 135-139, 205-209, 300-301`. The `faults =` lists name faults the block does not catch. In the preview the block passes, or fails only by an unregistered error:
- LTB-0750: `context_lost_at_growth` and `cost_columns_short` (site never reached, block passes); `sizing_skip_recorded` (fails only with "subscript out of bounds", not the registered signal).
- LTB-0755: `decision_on_run_axis` and `reused_lookup` (site reached, block passes).
- LTB-0756: `implicit_row_old_rule` (site reached, block passes); `zv_valued_prefix_reported` (only the product's own `ledgr_run_terminal_evidence_invalid` guard fires; the fault has no registered signal, so the preview does not credit it).
- LTB-0758: `afford_generators_last` (site reached, block passes).
Consequence: `test-control-plane.R:205` defines `faults` as the faults a block is expected to catch. The claims view would list these blocks as detectors. At run 2 retirement, the real sole carriers (mapping rows 7, 11, 25-27) could look redundant and be retired.
Smallest fix: drop those names from the four declarations, keeping only the conditions the preview credits.

D3. `test-fold-availability.R:296-310` (LTB-0758 and LTB-0759; LCL-0758 and LCL-0759).
What is wrong:
- The LCL-0758 scope and the LTB-0758 title say cash-generating reductions fund purchases. In tight_cash, no purchase depends on a generator's credit: on 2021-01-07 the C buy (about 90) fails at cash 30.08 and at 60.37 alike, and the other pulses have no generator.
- LTB-0758 compares the same pin tight_cash ledger, equity and diagnostics that bundle C's LTB-0707 (`test-fold-carrier.R:314`) already compares, from a second frozen copy.
- LTB-0759 is the same check as LTB-0713 (`test-fold-carrier.R:226`): the shared invariant checker on `ledgr_test_reference("tight_cash_run")`.
Consequence: the affordability ordering rule is claimed twice and carried by neither block. Two review blocks and five CSVs (`tight_cash-*.csv`) duplicate carrier coverage.
Smallest fix: delete LTB-0759. Either delete LTB-0758 and its CSVs, or keep it with a scope that is only "the cash-constrained run matches the pin's accepted fills, diagnostics, ledger and equity", and remove `afford_generators_last` (see D2).

## Minor

D4 (minor). `test-fold-availability.R:97-113` (LTB-0752); `tests/claims.yml` LCL-0752. The scope says "Restricted targets can only hold or exit", but the accepted case tests only the restricted exit (B = 0). A restricted hold (B = 4) and a nonmember hold (A = 10) are never accepted in the test, so a validator that refuses holds passes. Fix: add `c(MEMBER = 2, A = 10, B = 4)` to the `expect_invisible` cases.

D5 (minor). `dev/test_cut/ws52/mapping/availability.csv` row 7 (`test-availability-economics.R:330`). Two of the three retain reasons are false in the merged state. The planner tolerance is carried by W4 `tolerance_edge` (LTB-0751 and LTB-0705), and `afford_generators_last` is detected by LTB-0705. The retain itself stands, but only on the ordered `trading_halted|insufficient_cash` reason arm. Fix: restate the note as that arm only.

D6 (minor). `tests/claims.yml`, LCL-0757 and LCL-0760 anchors.
- LCL-0757 is anchored at `contract-persistence-fold-evidence`. That section binds the FAILED rollback, but the wrapping rule ("wrapped with pulse context while preserving the original condition as the parent") is at contracts.md:2712 under `contract-context-inspection`. The "after cleanup" ordering is pin-recorded behaviour, not a contract rule.
- LCL-0760 is a no-lookahead check on a fact-free bar-native run. The accepted pattern (LCL-0556) anchors no-lookahead at `contract-execution-decision-and-fill-contexts`; this claim uses `contract-availability-provider-and-timing`.
Fix: re-anchor both, or narrow LCL-0757's scope to the rollback.

D7 (minor). `tools/pin-reference/availability.R:13-18`. Besides tight_cash (D3), the `s3_stop_refuse` completion and equity are also frozen in `fixtures/fold-carrier/` (`s3-stop-refuse-*.csv`). That makes two extractions of the same pin tables. Fix: after D1 and D3, read the shared tables from one directory, or record the overlap in PROVENANCE.

## Checked and sound

- Fast-profile time I measured (installed cut29-lib, selected-source executor, this file only): fast, 3 blocks, 0.09-0.11 s with debug off and 0.11 s with debug on; review, 7 blocks, 11.6 s with debug off and 11.8 s with debug on. All 10 blocks pass. The author reported 0.13 s and 19.2 s.
- Reference layer: 10 blocks read. No expected value is computed with ledgr. Every run table is compared exactly, as canonical text, to the frozen pin projection, and the invariant checker runs on every reference run. The selection is at most 20 sessions per workload. PROVENANCE names each source, projection and accepted difference (none affects a selected cell). The inputs reproduce the pin: all reference comparisons pass, and the W4 inputs match `cut18_witness.R:270-279`.
- Negative layer: LTB-0752, 0754 and 0757 assert the full class vector and the literal message from the pin's recorded condition (`s4_nonmember_increase`, `s4_restricted_target`, `R1|short_refused_after_risk`, `witness_error_cleanup`). None are class-only and none are copied from product source. The post-risk refusal has no recorded literal in R1 (checked `oracle_tables.csv`), so its retain is correct.
- Replaced rows: all 6 read against their old blocks. Each new assertion fails on the old claim's smallest violation:
  - economics:395: s3_risk_mark_never stop, no C fill.
  - economics:584: s3_stop_refuse completion bounds, affected exposure, stop row.
  - economics:686: W4 blocked_generator; the fold's `blocked` wiring is exercised by s4_halt's B no_fill.
  - economics:798: s4_membership row 14 is filled with `membership_changed_before_execution`.
  - state:2 and state:137: s4_state_context intents `n=2;B=2`, `n=3;`, `n=5;A=0,C=0`.
- Retain rows: 22 sampled (causality:2 and :74; economics:61, 166, 208, 234, 330, 352, 384, 424, 508, 657, 720, 754, 893, 937; fold-witnesses:27 and :84; parity:207 and :562; state:48 and :151). All reasons are specific to their block and true, except row 7 (D5). No row is marked `not fold core`.
- Fault preview: 41 conditions checked against the result CSVs. The clean runs pass at all four debug/bound settings. Every fault an old replaced block detected and the file misses (`reason_levels_swapped` from row 18) still has a retained old carrier (rows 7, 20, 27). Both owned missed faults are detected by assertion: `early_wrap` (LTB-0757) and `empty_domain_row_dropped` (LTB-0750). Control-fault failures are injected errors and are not credited.
- Claims: 10 checked. Promised profiles match the block profiles. Anchors are correct apart from D6, and scopes match apart from D1, D3 and D4.
- Form: titles state their claims as sentences, the header names anchors, layers and exclusions, there are no ticket, cut or bundle IDs and no verbatim old blocks, and both local helpers are used. Every review block states its reason.
