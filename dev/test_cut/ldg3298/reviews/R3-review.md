CHANGES_REQUIRED

R3-1 (major) — C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/N4.csv:48. The concrete-ID shadowing refusal was removed without being merged anywhere. The destination at tests/testthat/test-fold-preparation.R:29 checks an alias named `close`, not an indicator whose concrete ID is `close` under alias `px`. Accepting that latter map now escapes this witness. N4 reports the missing owner, but the integrated tree still lacks the assertion. Restore the original `ledgr_feature_map(px = close_feature)` refusal at its destination.

R3-2 (major) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-strategy-reproducibility.R:104 and C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-context-strict-features.R:250. Without optional TTR, the sole fast detectors of LCL-1929 and LCL-1720 are skipped. The earlier yyjsonr assertions do not rescue LCL-1929: tests/test-control-plane.R:486 marks the whole block skipped, and :664 rejects claims guarded only by skipped blocks. This prevents isolated-CRAN claim acceptance. Preserve the required certification skip, separate unconditional preflight coverage from the optional skip, and obtain an explicit disposition for the optional certification claim's execution obligation.

R3-3 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/N6.csv:67 and C:/Users/maxth/ledgr-wt/l98-rev/tests/claims.yml:5693. Two absorption scopes are incomplete. LCL-0065 is absorbed into LCL-0520, whose scope and cited assertion cover sizing but omit the signal side of the aligned-vector contract. LCL-0474 is absorbed into LCL-1726, whose scope omits duplicate requests, positional fallback, empty input and the three scales, although its assertions retain them. These end states overstate scope preservation. Name fitting surviving detectors for the signal clause and restore the omitted grouping clauses to the absorbing scope.

R3-4 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-strategy-supported-surface.R:16. LTB-1919 moves the retained fast signal-wrapper checks to review because its merged case has one durable run. One run meets none of the pre-approved criteria; N6 reports the move without identifying it as needing a decision. Restore fast placement or obtain the maintainer's explicit profile decision.

R3-5 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-strategy-feature-maps.R:308 and C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-strategy-supported-surface.R:122. Converted negative blocks still assert only refusal classes, with no recorded message or pin-`none` evidence. A changed refusal message passes. N4 treats recording these messages as outside the brief, but its Refusals section requires class plus literal message. Capture the pin outcomes and add the literal checks, documenting any newer-than-pin exceptions.

R3-6 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-availability-facts.R:16 and C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-context-feature-path.R:20. The “Not tested here” pointers name deleted files: test-snapshot-hash-rule4.R, test-fact-pipeline-followups.R and test-feature-start.R. Other stale pointers include test-pit-consistency.R, test-store-gate-contracts.R and test-sweep-parallel.R in N6 headers. Readers cannot locate the promised neighbouring coverage. Replace them with the integrated destination files and verify the referenced assertions.

R3-7 (note) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-strategy-reproducibility.R:31. The prescribed fresh-process installed-package invocation reproduces one failure: preflight adds the `tools` namespace (138 assertions pass). N6 reports this pre-existing product defect, but the required per-file clean result remains unavailable. Obtain a maintainer disposition or a separately authorized product correction; retain the namespace oracle.

| Claim | Clause lost | Block | Named in report |
| --- | --- | --- | --- |
| LCL-0112 | Concrete-map validation occurs exactly once | LTB-0112 | Yes |
| LCL-0538 | Read each requested vector once; reuse prepared cutoff; avoid long-helper/generic-pivot construction | LTB-0549 | Yes |
| LCL-0096 | Explicit warning/allowance policy for short selections; already absent from the base assertions | LTB-0096 → LTB-0529 | Yes |
| LCL-0426 | Optimizer errors are not swallowed; invalid weights explicitly stop | LTB-0436 → LTB-0435 | Yes |
| LCL-0065 | Signal side of the aligned-vector contract absent from the named absorber | LTB-0066 → LTB-0530 | No |
| LCL-0474 | Absorbing scope omits duplicate requests, positional fallback, empty input and three scales; assertions remain | LTB-0484 → LTB-1726 | No |
