PASS

- R1-6 — fixed; settled by D1. LTB-0945 returns to fast at C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-pulse-seeds.R:586; LCL-0945 and the F1 records agree. Assertions unchanged.
- R1-N1 — fixed. LTB-1078 is fast at C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-accounting.R:245. The one-candidate sweep retains the same input, probe, all five projected-field assertions, crossed-mapping and per-field corruption controls, and one-row batch equality. LCL-1078 and F2 records agree; durable coverage remains in LTB-0572.
- R1-N2 — fixed. Independent fast LTB-2001/LCL-2001 at C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-pulse-seeds.R:1110 preserves the fabricated sweep and all four caller-state cases, outside LTB-0956's worker scenario and mirai skip. The remaining review assertions are preserved.

No new defect found in the touched R1 scope. Compared b4d4a680 with 063cc9151d01261defe282ce04f22ce00f61ea10 and checked relevant helpers, claims and records against FIX_ROUND_3.md and round3-response.md. Regression evidence: integrator-reported fast 370/370 with debug off and on, review 385/385 on 063cc915; no R rerun in this confirmation.
