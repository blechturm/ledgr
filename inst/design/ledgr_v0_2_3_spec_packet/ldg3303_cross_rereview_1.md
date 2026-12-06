PASS

Type 1 re-review 1, LDG-3303. Scope: round 1 findings 1-4 and the complete diff 6b41de60..713543e2. All four fixes accepted as-is; no new finding or patch required.

- `tests/testthat/test-fold-core.R:373` and `:390`: the public 1e16-cash cases check the P3 INCOMPLETE stop, detail, processed prefix and absence of fills, and P5's refusal class, parent, message, rollback and precedence over non-finite reconciliation. The expectations use independent rounding arithmetic.
- `tests/testthat/test-fold-accounting.R:491`: direct stored-event preparation/replay checks the correct realization witness, wrong witness, quantity disagreement and earliest-event refusal in both orders and across days.
- `tests/testthat/test-fold-core.R:483`: the added month cases check positive starts and ends, exclude the unproved January start and partial March end, and resolve parameters to both month rules. Expected dates are hand specified.
- `tests/testthat/helper-data.R:12`: `encoding = "UTF-8"` fixes the C-locale fixture read without changing fixture bytes or column/missing-value parsing.

Reran the exact three round 1 overrides, one per fresh process, against temporary copies of the fixed tests. Each run executed all six bundle files against the frozen installed library. All three now fail a test through assertions, with zero test errors or skips:

| Fault probe | Debug | Detection |
| --- | ---: | --- |
| P3 replaces mismatched scan cash with recorded cash | 0 | P3 stop test, 5 failed assertions |
| Stored replay discards disposition realization witnesses | 1 | Stored-disposition test, 4 failed assertions |
| Both month rules always return FALSE | 0 | Schedule compiler test, 2 failed assertions |

Both unmutated runs passed **66 tests / 1,138 expectations**, with zero failures, errors or skips. Each fresh process set and verified `LC_ALL=C` before loading ledgr from `C:/Users/maxth/ledgr-wt/cut30-shared/lib`, then sourced the prescribed shared runner. Total elapsed: 62.7 s debug off, 85.6 s debug on. Per-file seconds below sum testthat's recorded test elapsed times; concurrent processes affect timing.

| File | Debug 0 | Debug 1 |
| --- | ---: | ---: |
| test-compiled-accounting.R | 4.44 | 4.96 |
| test-execution-entry-points.R | 3.48 | 5.27 |
| test-fold-accounting.R | 35.58 | 46.98 |
| test-fold-carrier.R | 3.26 | 6.25 |
| test-fold-core.R | 14.37 | 19.68 |
| test-snapshot-trust-boundary.R | 1.05 | 1.64 |

The diff changes only the two test files, the fixture reader argument and LDG-3303's evidence. No production code, fixture bytes or unrelated ticket changed. The revised bundle counts and line counts match; the unreachable-boundary claims are corrected. No new wrong-answer gap or test-rule issue found in the fixes. Worktree HEAD remains 713543e2 and its status is clean; neither worktree nor frozen product was edited. Scratch files stayed in a temporary directory named `ldg3303-rereview-*`.

Checked:

- Round 1 findings 1-4 against the review brief, test rules and relevant contract clauses.
- All three original fault probes and all six bundle files in C locale, debug off/on as prescribed.
- Complete fix diff, new assertions/helpers, revised evidence and unchanged worktree/product.
