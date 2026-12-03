# Bundle D: response to review round 1

- D1: fixed — removed LTB/LCL-0751 and the duplicate affordability selection/CSV; economics:686 now targets C's all-ten-case W4 comparison, LTB-0705, after reading its accepted/insufficient/final-cash assertions (dev/test_cut/ws52/mapping/availability.csv:19). C's existing preview records afford_generators_last as an assertion detection; D makes no D-only detection claim for it.
- D2: fixed — removed the ineffective context_lost_at_growth, cost_columns_short and sizing_skip_recorded declarations from LTB-0750; decision_on_run_axis and reused_lookup from LTB-0755; implicit_row_old_rule and zv_valued_prefix_reported from LTB-0756; LTB-0758 is removed (tests/testthat/test-fold-availability.R:173, tests/testthat/test-fold-availability.R:219, tests/testthat/test-fold-availability.R:233). The complete updated preview uses only declared, reached assertion/registered-signal failures.
- D3: fixed — removed LTB/LCL-0758 and 0759, all four tight_cash CSVs and their selection. Removed D's LTB/LCL-0760 copy under binding decision 5; C owns the tight_cash reference, invariant and lookahead blocks. No remaining D block reads tight_cash (tests/testthat/test-fold-availability.R:36; tools/pin-reference/availability.R:13).
- D4: fixed — added the accepted combined restricted hold B=4 and nonmember hold A=10 (tests/testthat/test-fold-availability.R:186); exit/reduction and all refusal assertions remain.
- D5: fixed — economics:330 retains only the uncovered ordered trading_halted|insufficient_cash reason arm (dev/test_cut/ws52/mapping/availability.csv:8). The false tolerance and generators-first retain reasons are gone.
- D6: fixed — LCL/LTB-0757 now anchors wrapping at contract-context-inspection; the test comment distinguishes pin-recorded cleanup order and contracted rollback. LCL-0760 was removed under the integrator's ownership decision; D's new lookahead claim uses contract-execution-decision-and-fill-contexts (tests/testthat/test-fold-availability.R:248, tests/testthat/test-fold-availability.R:313).
- D7: fixed — removed D's s3_stop_refuse equity/completion selections and CSVs; availability_expect_record reads fold-carrier's single owner tables (tests/testthat/test-fold-availability.R:25; tools/pin-reference/availability.R:15). Economics:584 is retained for the narrower owner's missing fields, as described below.

Binding decisions 1–3 and 6: all three negative blocks already have verified
pin-recorded literal messages and complete class chains; the extractor rerun
passes, so no additional refusal capture or source-copied message is needed
(tools/pin-reference/availability.R:20–26 and
tests/testthat/fixtures/availability/PROVENANCE.md). The invariant block
LTB-0761 applies every shared rule once to each of the seven owned scenarios.
LTB-0762 runs the shared lookahead checker once for each of the six scenarios
with exposure, with unchanged facts and an early cutoff before either stop.
Both blocks are review-profile because they execute further durable runs.
The uncached scenario definitions carry their own bars, facts, snapshot ID
and arguments; no new fixture or common-helper change is needed.

Fast-profile time for `test-fold-availability.R`: debug 0 **0.120 s**;
debug 1 **0.130 s** (two blocks, both pass).
Review-profile time: debug 0 51.050 s; debug 1 51.620 s
(six blocks, all pass). Each measurement uses a fresh installed cut29-lib
process and the selected-source executor on this file only. Clean full-file
fault-harness runs also pass at debug 0 and 1, eight blocks each.

`Rscript --vanilla tools/generate-claims-index.R` passes. The pin extractor
verifies and writes 37 remaining CSVs. The fault preview reran all 41
registered fault/debug/bound conditions, clean first: 25 credited
conditions across 24 fault IDs. Both owned missed faults remain
assertion detections (early_wrap/LTB-0757 and
empty_domain_row_dropped/LTB-0750). No incidental or undeclared error is
credited. Every missed old detector still has an old retained carrier;
W4 is assigned to C. Updated mapping: five proposed replacements, 49
retained rows. Scratch, probe, timing and fault evidence is under
`C:/Users/maxth/ledgr-wt/ws52-out/d/fix1`; the preview links each raw result.

## Decisions

1. **All-cash lookahead reach.** s4_state_context has no fills and equity is
   10,000 at every pulse. The unmodified shared lookahead checker rejects
   identical perturbed equity as lookahead_reach
   (tests/testthat/helper-shared-fixtures.R:386). The actual checker call
   with cutoff 2020-01-02 16:00 UTC returns only that guard; see
   `C:/Users/maxth/ledgr-wt/ws52-out/d/fix1/probe.log` and the pin's
   s4_state_context fills/equity fixtures. Halving bars cannot change an
   all-cash equity path at any cutoff. Reference and all shared invariants
   stay, with no claimed lookahead proof for this scenario; both old
   causality rows remain retained. An exemption for this reach guard or a
   common-checker change needs maintainer disposition. No checker rule or
   pin input was weakened to force a pass.
2. **Completion projection gap: retained.** Economics:584 asserts
   complete_performance and affected_exposure_basis, absent from C's owner
   completion projection. The row is now retain, naming both missing
   assertions (dev/test_cut/ws52/mapping/availability.csv:16). LTB-0756 still
   checks its shared bounds/exposure, equity prefix, fills, ledger and stop
   diagnostics. Keep the old block until C's single owner projection is
   broadened or an explicit disposition settles the gap; a second D
   extraction is disallowed. No cheap fix preserves both assertions within
   D's file ownership and the single-extraction rule.

No pin/product class or literal-message discrepancy was observed. No product
or old test was edited. No commit was made; LDG-3297 remains open.
