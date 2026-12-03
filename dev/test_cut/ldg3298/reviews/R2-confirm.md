PASS

- R2-N1 — fixed. `C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-finalisation.R:1872` and `:1902` restore LTB-0032/LCL-0027 and LTB-0159/LCL-0159 as separate fast blocks. The moved assertions and required setup survive; LTB-0158 stays review. Claims, index and F5/N2/integrator records agree on the restored detectors.
- R2-N2 — fixed. `C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/integrator.csv:7`–9 record all four claims as narrowed, name the lost post-DISPOSITION clauses and retain maintainer acceptance. LCL-0169 and LCL-0278 no longer promise those cases.
- R2-N3 — fixed. `C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/F5.csv:44` and the F5 report now credit LTB-1531/LCL-1531. Its literal `1L` assertion remains at `C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-persistence-current-format.R:747`; the accepted narrowing remains explicit.
- R2-9 — settled by D3. The unsupported collapse-settings coverage remains deferred to the product cleanup cut, which deletes the wrapper and test. D3 explicitly requires no test change here; this is disposition of the finding, not validation of its contract anchor.

New defects: none found in the R2 correction scope.

Verification: inspected `b4d4a680..063cc915`, the split blocks and their dependencies, claims and records; scoped `git diff --check` passes. Relied on the supplied 063cc915 suite results (fast 370/370 with debug off/on; review 385/385); no R run. Worktree unchanged.
