Verdict: **CHANGES_REQUIRED**.

Independent Type 1 review of WS54 / LDG-3302, `e81c238d..1b55ef3a` (HEAD `1b55ef3a049b8a4e36a4b02fcd69e4dfcce00b19`), before the maintainer's read. I wrote none of the implementation. The checkout and installed library were left unchanged; only this report was written persistently. Archived tests were read, never executed. No packages were installed and nothing was pushed.

The inputs are not all right: the locale experiment reuses a cached result, the restart experiment fails before the fold starts, and the mined account of opening-name ordering contradicts the product. The frozen fixtures and accepted contracts remain suitable authorities. The findings below require corrections within the accepted direction; I found no design question requiring NEEDS_TYPE_2.

Verification on the supplied installed package, Windows / R 4.6.1: both fresh-process suite runs passed all 27 tests and 192 expectations, with no failures, errors or skips. Elapsed times were 14.88 s debug off and 12.75 s debug on. The unmodified debug-comparison script exited 0 and reported 3 workloads / 14 outputs identical. These are review measurements, not confirmation of the historical 12.9 s timings, for which the ticket contains no raw timing log. Additional probes below used only process-local bindings and temporary databases.

1. **The locale test can pass a locale-sensitive encoder.**

   `tests/testthat/test-json-durable-bytes.R:39-49`; mined claim at `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:11063`. Binding: `contract-json-durable-bytes`; synthesis Sections 2, 5 and 6; ticket-sourced LCL-0264.

   Each iteration passes the identical object to `canonical_json()`. That public internal entry caches by input, independently of locale. C runs first; all subsequent supported locales receive its cached JSON without running the encoder. I observed a cache miss under C and hits under all three available non-C locale spellings. Thus proving that ordinary `sort()` changes order does not make the JSON comparison a real locale test.

   Counterexample: with a process-local encoder using locale-sensitive `order(names(x$strategy_params))`, retaining the normal cache, all the test's locale/JSON predicates passed. There were three differing non-C locale observations but only one encoding. Direct encoding under the non-C locale produced `_key,a_key,B_key`, violating the literal expectation. The replacement also dropped the old locale comparison of `config_hash()` without recording that loss; a same-locale field-order test does not replace it.

   Fix: use fresh installed-package processes for C and a supported locale with a demonstrated differing ordinary order. Compare the literal canonical JSON and the config hashes across those processes. Exercise named atomic vectors as well as named lists, whose ordering branches are separate. Do not repair this with test-side manipulation of the product cache. Confirm that a locale-sensitive ordering fault fails, then rerun the clean JSON file on both platforms. This restores the useful old locale boundary without restoring its old framework or loading archived code.

2. **The restart test fails before any liquidation or fold progress.**

   `tests/testthat/test-fold-accounting.R:304-310`. Binding: `contract-persistence-fold-evidence`, particularly fresh nonterminal attempts and exactly-once opening publication; synthesis Section 6; old LTB-0023.

   The mock rejects every `ledger_events` append. The first such append is the opening-position posting in run preparation, not a fold fill. I reproduced the exact setup: the rejected batch had one row, `source = opening_position`, quantity 100, timestamp 2020-01-01. The failed attempt had zero ledger, equity and diagnostic rows. No partial liquidation happened and there is no previous opening posting for restart replacement to remove. A broken restart that duplicates an existing opening or mishandles an already-used opening basis can therefore escape this experiment.

   Fix: provoke the dependency failure only after reaching liquidation work, for example on a ledger append containing a FILL, and assert that this boundary was reached. Inspect the failed attempt's retained opening/status evidence so the rerun demonstrably replaces an existing attempt. Keep the final 40/60 fills and independent P&L expectations, and assert exactly one opening posting in the replacement attempt. The mock may continue to provoke the failure at DBI; it must not provide the asserted results.

   Also replace the header's `contract-persistence-run-lifecycle` reference at line 6 with `contract-persistence-fold-evidence`: the former group governs opening terminal handles and metadata, not this restart rule. Add `contract-execution-fold-carrier` for opening-book accounting.

3. **Stored net realized P&L was dropped while the mined list says it was kept.**

   `tests/testthat/test-fold-accounting.R:266-276,314-319`; `tests/testthat/helper-workloads.R:7-14`; `tickets.yml:11073-11074`. Binding: synthesis Section 5's keep-useful rule, `contract-execution-fold-carrier`'s book/equity values, and the accounting cases formerly in LTB-1075 and LTB-0023.

   The old fee case asserted stored final realized P&L 995 and unrealized P&L 0. The old restart case asserted realized P&L 1000, unrealized P&L 0 and reconstructed accounting state. The replacements inspect public equity cash/total value instead. That public projection contains neither P&L component. Correct cash and gross fill P&L do not prove that the fold booked net realized P&L correctly.

   Counterexample: I wrapped the DBI append boundary in memory to write zero into every `equity_curve$realized_pnl`, leaving the other values unchanged. It changed 138 temporary equity rows; the entire new suite still passed all 27 tests / 192 expectations. This is a surviving wrong economic answer, not a request for additional speculative coverage. The evidence routes the metrics check elsewhere but gives no reason for dropping these accounting assertions.

   Fix: read the stored realized/unrealized values from the temporary store, with protected connection cleanup, and restore the independent 995/0 and 1000/0 assertions and the useful restart reconstruction checks. Ensure the zero-realized-P&L counterexample fails. Do not change the pin fixtures or weaken the expected values.

4. **The lookahead replacement omits decisions at the cutoff.**

   `tests/testthat/test-fold-accounting.R:78-85`. Binding: `contract-execution-decision-and-fill-contexts`; synthesis Section 6; old LTB-0574.

   Inputs are changed strictly after the cutoff, but the diagnostic comparison uses `decision_ts_utc < cutoff`. All decision-time information at the unchanged cutoff should remain equal too. The comment correctly identifies future execution fields as incomparable, then drops the entire boundary observation instead. A leak affecting only the cutoff's target, risk transformation, reason or holding can pass; its execution is after the cutoff and is excluded from the economic-prefix comparisons as well. The old checker used an inclusive decision boundary with execution-only columns removed.

   Fix: compare decision-time rows/columns through `<= cutoff`, excluding only fields that legitimately describe later execution. Keep the existing stricter full-row comparison before the cutoff if useful. On the clean inputs I found five diagnostics at the cutoff, including three decision rows; between the original and halved runs only `price` and `detail_json` differed across those five rows. There is usable decision evidence here, not an unavoidable missing boundary.

5. **The pilot's required hosted Windows evidence is absent.**

   `tickets.yml:11048,11079-11081`; `.github/workflows/R-CMD-check.yaml:230`. Binding: LDG-3302's record acceptance and the platform requirement explicitly assigned to it by Cut 30 re-review 1.

   Hosted run [47118616163](https://github.com/blechturm/ledgr/actions/runs/47118616163), at `d503e6dc`, succeeded but was a quick branch-push run: Linux ordinary/minimal jobs and lint, with no Windows job. The only recorded full-tier run, 47102867444 at `ff745182`, preceded these pilot files. At the final status read during this review, run 47123907867 at `1b55ef3a` was still in progress and also contained only the quick-tier jobs. Local Windows execution is useful additional evidence, but it does not supply the requested Windows CI record.

   Fix: obtain a full-tier CI run containing the corrected pilot and debug-comparison workload, then record the Linux and Windows outcomes, observed locale differences and debug-comparison results before the maintainer's continue decision. The new comparison step's location and installed-library argument are correct; the missing item is execution evidence, not another CI mechanism.

6. **Two direct database connections lack error cleanup.**

   `tests/testthat/test-config-construction.R:37-39,108-111`. Binding: synthesis Section 2 and `tests/README.md`'s requirement to close resources on errors too.

   The first read connection is disconnected only after its query, and the unsealed-snapshot connection only after schema/snapshot creation. An error in those operations exits the test with the connection still open, leaving cleanup to garbage collection and potentially retaining a DuckDB lock during later tests. The later read connection at lines 57-58 already has exit cleanup.

   Fix: protect each connection immediately upon acquisition, preferably in its own short local scope with `on.exit(DBI::dbDisconnect(...), add = TRUE)`. If retaining explicit normal-path disconnects, guard exit cleanup against an already-closed connection. Keep cleanup bound to the acquired handle when a later connection reuses a variable name.

7. **Remove a tautology and tighten the assertions that currently allow unclaimed slack.**

   These are small corrections under synthesis Section 2, not a request for a new testing abstraction.

   - `tests/testthat/test-json-durable-bytes.R:66` checks that the names of `rev(cfg$strategy_params)` equal the reversed original names, immediately after constructing precisely that value. It tests base R setup and cannot fail because of a ledgr regression. Delete it, or replace it with a useful non-vacuity check:

     ```r
     expect_false(identical(names(shuffled$strategy_params), names(cfg$strategy_params)))
     ```

   - `tests/testthat/test-fold-accounting.R:47-52` introduces four tolerances without the required reasons. Cash prefix aggregation can legitimately differ from the fold's ordered accumulation: I measured an absolute difference of `9.094947e-13`. Explain that accumulation difference and justify the selected tolerance beside line 47. Equity addition, fee totals and row cash-delta arithmetic were exact on this workload; use `tolerance = 0` there unless a specific different arithmetic order justifies a stated allowance. The hand-arithmetic assertions at lines 110-111 and 138-143 also silently use testthat's default numeric tolerance. In particular, that can accept an incorrectly rounded next-open price. Use exact numeric comparisons for those deterministic values or state a necessary arithmetic allowance beside the assertion.

   - `tests/testthat/test-fold-accounting.R:55-63` checks a final-pulse reason and missing event sequence, but not the contracted `outcome = no_fill`, missing execution timestamp or missing price. A row claiming a fill or a price can pass this block. Its last assertion only excludes fills after the equity horizon; it does not itself establish that the final decision executes nothing. Add the no-fill shape assertions from `contract-persistence-fold-evidence` LR-02. Preserve legitimate last-pulse fills originating from the preceding decision; do not ban all fills stamped at the last pulse. The separate exact pin comparison already protects the economic rows for this particular workload.

8. **Correct two factual statements in the maintainer's evidence.**

   `tickets.yml:11053` says the opening constructor sorts positions and cost basis and that its test supplies positions BBB/AAA. The test supplies AAA/BBB. More importantly, the constructor preserves supplied position order and aligns cost basis to it. A public-API probe with positions `c(BBB = 5, AAA = 10)` returns both positions and basis in BBB/AAA order. Replace that evidence bullet with:

   > Config construction, kept: ledgr_opening() normalises its date to ISO UTC, preserves the supplied position names/order and aligns cost basis to that order (input: date '2020-01-02', positions AAA/BBB, cost basis BBB/AAA; source LTB-1502; why: identity and replay read these fields).

   At `tickets.yml:11081`, replace `five production refusals` with `four production refusals`. The script contains the two overflow orders, short exposure and invalid lot fill: four. Its reported total of 14 compared outputs is correct: five tables/derived values for each successful run, plus four refusals.

   Do not turn the erroneous sorting description into a new product requirement. Update the locale, restart and P&L mined bullets after fixing findings 1-3 so that the maintainer reads the cases actually exercised.

I found no need for a framework or a size budget. The helpers contain a small explicit fixture parser, a bar constructor and fixed temporary scenario/resource wrappers, with no independent accounting engine, expected-value producer, cache/invalidation scheme, registry or fold instrumentation. Keep the missing accounting observations explicit rather than expanding `run_tables()` into a general observer. The exact pin comparisons make several arithmetic identities redundant on this one workload, but the material problem is lost assertions, not a case for another deduplication layer. The committed mined lists arrived with the evidence commit after the initial test commit; git history alone cannot verify the acceptance requirement that mining preceded writing.

Checked and found correct:

- The eight moved CSV fixtures have identical git contents; the two provenance files change only relocated extraction/selection paths and the explicit temporary output argument. Pin identity, digests, projections and accepted differences are preserved; numeric pin comparisons are exact.
- Config defaults, omitted-universe expansion, no run-row write and the listed construction refusals are exercised. Cost ordering, FIFO fee splits, fractional dust, both overflow orders and distinct instrument next opens with fees are present. Cost-identity, availability, reader-stress and metrics routing is sensible; rejecting closure-source pins and the unused internal JSON-validation test case is explained.
- All 29 fault-record/metadata pairs match the selected run-2 fault/debug/bound combinations: 28 product runs (27 distinct mutations) and one separately labelled control. Each mutation is recorded installed and reached, all runs have 27 blocks and no file-level reach, and all three clean baselines pass. The 24 assertion detections and four registered-signal detections are supported; the latter are fill_price_ulp twice, sizing_rows_after_decisions and worker_capacity_lowered. I audited these records, not replayed the campaign.
- Physical counts are accurate: new topics 158 + 320 + 86 = 564 lines, helpers 29 + 102 = 131, total 695; old topics 251 + 472 + 282 = 1,005, cited shared helpers 976/595/820; debug comparison 109. The three test counts are 8/15/4.
- The standard test entry sets debug before loading ledgr. The comparison uses two fresh installed-package processes, verifies observed modes, compares economic tables and refusal class/message pairs, and fails on process errors or differences. Its final positions are ledger-derived and add no independent state observation. New test files have definitions only outside test_that(), no product-source inspection, no skips and only a dependency-failure mock. Product R/, src/, DESCRIPTION and NAMESPACE are unchanged in the reviewed range.
