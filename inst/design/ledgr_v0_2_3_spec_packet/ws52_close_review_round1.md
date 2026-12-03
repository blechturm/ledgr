Verdict: CHANGES_REQUIRED

Mode: Type 1 close review of workstream 52, narrowed by maintainer decision A of 2026-12-03.

Reviewed detached HEAD `0db32a57`, including `cdf04d56..HEAD`. This review covers only the five requested close checks. It does not reopen the converted files' per-case review, the accepted budget overrun, profile placement, withdrawal of test lanes, or removal of time gates. No tracked file was edited; no suite or fault run was repeated.

1. **Proof preceded integration, but did not precede deletion.**

   Place: [LDG-3298 README, Deletion](C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/evidence/ldg3298/README.md), and [tickets.yml](C:/Users/maxth/ledgr-wt/cut29-review/inst/design/ledgr_v0_2_3_spec_packet/tickets.yml), Cut 29 decision 8 and LDG-3298's deletion acceptance and evidence.

   Decision 8 requires the old fold-core blocks to be deleted only after run 2 and the claim proof. They were already deleted in the tree on which those proofs ran. For example, `8175ce11` deletes `test-ws4a-carrier.R`, including the retiring fold-core block at old line 2968, identified in `blocks.csv`. That file is absent from `063cc915`, the recorded run-2 input. The subsequent merge `0a711daa` brings the already-pruned tree into `cut29-tests`. The README describes that history accurately, but treats proof before that merge as satisfying proof before deletion. These are different orders. I found no recorded exception for this deviation.

   Why it matters: the stated deletion-order acceptance cannot be marked satisfied literally. The successful proof on the surviving selection and its later integration remain valid evidence.

   Correction: record an explicit maintainer disposition of this sequencing deviation before accepting this item. Until then, replace the README's deletion conclusion and the corresponding ticket evidence with:

   > Old fold-core blocks were deleted on l98-int before run 2 and the claim proof; for example, 8175ce11 deleted test-ws4a-carrier.R. Both proofs exercised the already-pruned tree at 063cc915. They preceded its integration into cut29-tests at 0a711daa, not the deletions. This deviates from Cut 29 decision 8's required order; maintainer disposition is pending.

   A new test run cannot change this historical order. Do not invent a retrospective approval.

2. **The closing budget CSVs are an intermediate count, not the final-tree count claimed.**

   Place: [LDG-3299 README, Budgets](C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/evidence/ldg3299/README.md), its `counts_close.csv`, `inventory_close.csv` and `helpers_close.csv`, and LDG-3299's budget evidence in tickets.yml.

   The committed totals reproduce from the committed CSVs: 72,334 maintained lines and 27,097 fold-layer lines. But `6c0d3dae` recorded them before `9fab435e`, `da9e9957` and `d9dab692`. The README incorrectly calls them output on the final tree. Applying the same counting rule to HEAD gives:

   | Measure | Recorded | Final |
   | --- | ---: | ---: |
   | Test R lines | 60,686 | 60,717 |
   | Maintained test source | 72,334 | 72,365 |
   | Physical total including generated index | 78,018 | 78,049 |
   | Overrun above R/'s 66,290 lines | 6,044 | 6,075 |
   | Fold-layer block lines | 19,404 | 19,405 |
   | Helpers used by fold layer | 3,528 | 3,549 |
   | Rebuilt fold layer, including checker share | 27,097 | 27,119 |
   | Executed expectations, complete suite, debug off | 20,545 | 20,544 |

   The final expectation count comes from the existing `verify_final/fast_d0_census.csv`, `review_d0_census.csv` and `heavy_d0_census.csv`; all 821 blocks pass. The PIT md5 removal accounts for the one fewer expectation. The fold-layer calculation is 19,405 + 3,549 + 4,165 = 27,119.

   Why it matters: these are presented as final acceptance measurements. This correction does not reopen the accepted overrun or change either baseline comparison.

   Correction: refresh the three budget CSVs from the final source and existing final debug-off censuses, and update the README and ticket numbers above. Keep the historical timing records intact. Replace the two budget conclusions with:

   > The complete maintained suite is smaller than its baseline (72,365 against 98,037). It is 6,075 lines above the R/ budget of 66,290; the overrun is accepted and the debloat is routed to the second test cut. The rebuilt fold layer is smaller than its scoped baseline (27,119 against 39,004).

3. **The stated detector count for zv_valued_prefix_reported is wrong.**

   Place: [LDG-3299 README, Detections made only by the review profile](C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/evidence/ldg3299/README.md), the phrase `38 review detectors`.

   Filtering committed `ldg3298/run2/failing_blocks.csv` to this fault and `class == "detected"`, deduplicating by file and title, and joining to `ldg3299/inventory_close.csv` gives 39 detectors: 37 review and two heavy_protocol, with none fast. The heavy detectors are LTB-1168 and LTB-0980; LTB-0600 is now one of the 37 review detectors.

   Why it matters: the claimed number and profile breakdown do not reproduce. The accepted absence of a fast detector is correctly recorded and remains settled.

   Correction: replace the parenthesis with:

   > (39 detectors: 37 in review and two in heavy_protocol; its last fast detector moved with LTB-0600)

4. **The CI-fix record names the recount commit instead of the fix commit.**

   Place: [LDG-3299 README, Test changes made to get CI green](C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/evidence/ldg3299/README.md), its first three table rows, and LDG-3299's corresponding CI-green evidence in tickets.yml.

   The workflow changes, carrier encoding comparison and formatting changes are in `100b2601`. `6c0d3dae` changes only the three budget CSVs. Thus the record attributes all three test/harness changes to the wrong diff.

   Why it matters: the close review expressly depends on identifying and examining each change made to obtain CI green.

   Correction: replace `6c0d3dae` with `100b2601` in those three table rows and in the ticket's CI-green test-changes bullet. Keep `6c0d3dae` as the hosted timing input and intermediate recount commit; those references are correct.

Checked and found correct:

- The run-2 driver gates faults on the clean results. The five committed clean records have only the disclosed nondefault-bound exclusions; both default-bound records have no failures. The fault records reproduce 123 detected product cases, 85 kept and 38 gained against run 1, with none lost. The fourteen value-only fault identities and twenty moved fault cases reconcile. The four original review-only cases are as recorded.
- The 1,461 ledger rows reproduce 1,049 removals, including 511 fold-core rows. Their fates agree with the bundle work tables; reasons are available through the ledgers, accepted dispositions and LDG-3297 mappings. I checked the narrowing and integrator records, the restored LCL-0171 terminal-append witness, and all six final cross-review confirmations. No further disposition discrepancy was found.
- I examined `62aa8eb9`, `100b2601`, `6c0d3dae`, `9fab435e`, `da9e9957` and `d9dab692`. Parsing and normalizing the formatting changes leaves only the documented carrier encoding change. That comparison retains exact numeric equality. The covr changes adapt instrumentation and retain the normal-runtime checks. The PIT byte-check removal has a recorded maintainer decision and retains content identity. No unrecorded weakening was found. Product and frozen reference files are unchanged after LDG-3298.
- The hosted timing CSVs reproduce medians 135.41 s and 137.96 s, and the earlier 614.87 s. The local CSVs reproduce the 91.82 s fast median and 1,391.68 s complete-suite time against 278.75 s and 1,559.42 s. The accepted close decisions are stated consistently with Section 2 of the plain-test-suite RFC seed.
- I read the named local `C:/Users/maxth/ledgr-wt/close29/verify_final/` records: commit d9dab692, 368 fast, 387 review and 66 heavy blocks pass with debug off and on. Build/check exit successfully with the two disclosed missing-inst/doc warnings. The isolated-library preparation refusal and subsequent successful CRAN run are disclosed accurately. GitHub [run 46988652086](https://github.com/blechturm/ledgr/actions/runs/46988652086) confirms all recorded jobs green; the release job checks out d9dab692, reports R CMD check Status OK and coverage 89.15%.
