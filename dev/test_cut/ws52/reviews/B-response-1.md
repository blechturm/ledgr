Bundle B response to review round 1.

B1: fixed: the fold form supplies the real axis predicate and names attribute, tests/testthat/test-fold-context.R:40; the exact predicate-acceptance probe fails two assertions (fix1/predicate-probe.csv).
B2: fixed: LCL-0664 and its declaration use contract-strategy-outputs, tests/claims.yml:5713 and tests/testthat/test-fold-context.R:33; the header explains its placement.
B3: fixed: fold-core retains now name inspection's P1/P2-only/no-write gap (mapping/preparation.csv:23) and LR-06 price-independent buyability plus the remaining helper scope (mapping/context.csv:22).
B4: fixed: all 58 former no-pin-record reasons were rescanned: 28 identify convertible negative witnesses deferred to in-place conversion, and 30 identify wider reference/refusal scopes. The three cited witnesses remain at mapping/context.csv:5 (build_counts), :10 (hold owner), and :19 (1/1/1 and 2/2/2 preparation counts); no pin record is required for those counts.
B5: fixed: first$trend is first forced after second's alias binding and returned-column edit, tests/testthat/test-fold-preparation.R:23; its premature force is removed.
B6: fixed: caller bars and positions change before the first hold/close read, tests/testthat/test-fold-context.R:54; returned-value mutation is still checked separately.
B7: fixed: removed 0650-0652, their claims, three B frozen selections and the redundant selector code. A's full-intent exact comparison already includes the entire feature projection (tests/testthat/test-fold-pulse-seeds.R:68-82), so no unique projection assertion remained under integrator decision 5. B no longer places that TTR reference.
B8: fixed: every shared accounting rule now has its own non-fill invariant block, tests/testthat/test-fold-context.R:224; both facts-bearing scenarios use the shared lookahead checker at :234. tests/testthat/fixtures/context/PROVENANCE.md:50, tests/claims.yml:5708 and reports/B.md describe opening/disposition lot coverage correctly. Closure-built scenarios run uncached.
B9: fixed: both fixture PROVENANCE files use repository-relative tools/extract-pin-reference.R commands, tests/testthat/fixtures/preparation/PROVENANCE.md:15 and tests/testthat/fixtures/context/PROVENANCE.md:8.
B10: fixed: LCL-0651 and its duplicate invariant block are removed under B7 and integrator decision 5.
B11: fixed: pin execution now supplies ten literal refusal records: dev/test_cut/pin_refusals/preparation.R:1 and context.R:1, with digest manifests and verified extraction. New blocks tests/testthat/test-fold-preparation.R:28, :36 and tests/testthat/test-fold-context.R:77 assert full class chains and literal messages. All ten pin cases refuse and match the candidate.

New fast-profile times (fresh, serial installed-build processes):

| Topic | Debug 0 | Debug 1 |
| --- | ---: | ---: |
| preparation | 0.16 s | 0.17 s |
| context | 0.39 s | 0.36 s |

All 15 topic blocks pass without skips in both debug modes, and all five
clean preview combinations pass. The final 39-condition fault preview,
including both controls, and both assigned missed-fault detections are
recorded in preview/preparation.csv and preview/context.csv. No generic
error/control receives detection credit. The claims-index generator passes.

Decisions

No pin/product message or class difference needs acceptance. The 97 retained
old scopes remain for LDG-3298; their per-row gaps are explicit in both mapping
files (28 convertible negative witnesses, 30 broader reference/refusal scopes,
two fold-core gaps and 37 scopes with non-fold owners). No old test or product
file changed, and no commit was made. Scratch evidence is under
C:/Users/maxth/ledgr-wt/ws52-out/b/fix1; pin refusal records are under the
separately designated refusal directory.
