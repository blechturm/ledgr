N3 round 2 response

The targeted speed review leaves both listed slow blocks unchanged; their
setup is already shared and neither contains durable work eligible to move.
No assertion, input, oracle, profile or claim changed.

| Block | Integrated before d0 s | Current d0 s | Decision |
| --- | ---: | ---: | --- |
| LTB-0270 | 4.08 | 3.23 | Unchanged: one complete cached source scan already serves LTB-0270/0271/0272. Every source file is needed to detect an added orphan or schema literal. No durable-run portion can move. Scanner implementation is outside N3 ownership. |
| LTB-1639 | 1.04 | 0.50 | Unchanged: one synthetic registry tree serves all cases. Successful execution, stale-index refusal, regenerated move and all-skipped refusal are distinct runner checks. Their collection checkpoints belong to the real runner; no case or cheap assertion can leave fast. |

Current fast seconds: 6.96 debug off / 7.13 debug on, against the 7 s
target (integrated before: 9.0 s). This meets the debug-off target locally;
no code savings are claimed. The integrator re-times the whole fast suite
on a quiet host. Per-file full and fast timings are in reports/N3.md;
raw serial verification outputs are C:/Users/maxth/ledgr-wt/l98-out/N3/fix2_*.

Round-1 items closed or retained:

- N3-1/2/4/5/6/7/8 remain fixed; the complete line-based schema oracle,
  original fixture and fast LTB-0485 detector remain intact.
- N3-3: the accepted four-article population passes; the contract-anchor
  repair remains stopped because contracts.md is outside N3 ownership.
- N3-7/9: the recorded profile transfers and both semantic narrowings are
  now marked "accepted by the maintainer, 2026-12-02" in ledger/N3.csv.
  The current debug-off timing is within the target.

All nine owned files pass with debug 0 and 1 against the installed build;
R commands ran serially from the external N3 directory. The claims generator
passes. The preview retains all 19 detections across 18 faults; no refresh
was required because no block's assertions or inputs changed. No shared
helper names were renamed. No commit was made.

## For the integrator

- Amend the generic documentation-lint contract text, then align LTB-0126
  and LCL-0126. N3 cannot edit contracts.md. The four excluded articles with
  disabled chunks remain product-cleanup work.
- Replace integrator.csv's obsolete LCL-0547 -> LCL-1604/1605 end with
  LCL-0252. N1's integrated ledger already agrees with N3's corrected end.
- Assess suite-wide write_in_loop coverage; deleted LTB-0016 has no N3
  replacement and LCL-0014 remains suspended.
- The source scanner's unused test_parsed construction is outside N3
  ownership; preserve the complete caller census in any follow-up.
- Regenerate tests/claims-index.md after integration.
