CHANGES_REQUIRED

Type 1 close review of WS55, round 1, at `d3b431e44981516a934a7b3b03348199a55b08ac` (2026-12-04). The checkout and frozen installed product were read-only. The four maintainer dispositions are accepted without reopening them. No Type 2 design change is requested. Environment: Windows, R 4.6.1, frozen installed library `C:/Users/maxth/ledgr-wt/cut30-shared/lib`; no `load_all()` or installation was used.

1. **The prescribed whole suite is not green in the inherited C locale, and the failure is real data corruption.** `tests/testthat/test-snapshot-off-session-bars.R:109`; production boundary `R/availability-ingest.R:326` and persistence of `original_row_json`. Both prescribed runs finish with 497 tests / 6,365 result entries, one failed test, zero errors and exactly two disposition skips: debug 0 in 574.9 s, debug 1 in 589.9 s. The expected caf? becomes `cafC)`. This is not just console rendering or the unsupported `C.UTF-8` startup warning: a separate process explicitly set to the valid `C` locale, with no startup warnings, reproduces it. Input Latin-1 bytes are `63 61 66 E9`; the original-row producer emits correct UTF-8 `63 61 66 C3 A9` but returns an unmarked string; SQL `hex(original_row_json)` proves that the stored value is already `63 61 66 43 29`. Both yyjsonr and jsonlite decode the damaged stored value. The minimal existing test reproduces with `LC_ALL=LC_CTYPE=LANG=C` and `Rscript cut30-shared/run_tests.R cut30-rv3303 0 test-snapshot-off-session-bars.R` (using the absolute paths from the brief). A decoder-only change in scratch still fails the original expectation. **Fix:** retain the setup and caf? oracle; correct the UTF-8 serialization/storage boundary in authorized product work, or obtain a new explicit maintainer disposition for this defect. Selecting a UTF-8 locale makes the unchanged tests pass but does not dispose of C-locale data loss. LDG-3305's first review mentioned the C failure, but none of the four supplied dispositions accepts it. Authority: `contracts.md#contract-snapshot-off-session-bars`, the saved-row preservation mined in LDG-3305, and the suite-green close criterion.

2. **The named in-place state-replacement regression was lost between bundles.** `tests/testthat/test-context-planes-and-strategy-state.R:46`; routing at `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:11353`, with an inconsistent owner again at `:11458`. The current state test constructs fresh patches/replacements; it never changes an unclassed state list in place before returning that complete replacement. Archived LTB-0215 specifically protected stale payload reuse under `identical()`. A stale alias/payload optimization could therefore return while these fresh-list transitions pass. **Fix:** add that small regression to the state topic, without its archived cache/helper: declare double `x = 0`, unclass `ctx$state`, increment its first entry in place with `collapse::setv`, return it as raw `state_update`, and assert the successive values 1, 2, 3, 4, 5. This fresh standalone control passes on the frozen product. Correct the evidence to name LDG-3306, and close the LDG-3307 route there. Authority: `contract-availability-context-and-state` and Cut 30's seven-regression mining obligation. The Turtle/trailing-stop ports may be replaced by small state-transition tests as the receiving evidence explains; that is not a rejection of this distinct defect.

3. **The routed alias declaration-order behavior still has no detector.** `tests/testthat/test-execution-and-feature-identity.R:109` and `tickets.yml:11353`. Reversing `alias_map_order` on an already-built config only tests removal of that diagnostic field. It does not construct an alias map in a different declaration order, so an order-dependent `alias_map_hash` passes. Independent probe: wrap `ledgr_alias_map_storage()` so a nonmissing hash additionally hashes its returned `alias_map_order`. A two-alias control changes from equal hashes under reversed declarations to unequal hashes. Nevertheless all three relevant files pass: execution-and-feature-identity, strategy-feature-maps and json-feature-map-objects, 14 tests / 97 expectations, zero failures/errors. **Fix:** construct the same two alias declarations in opposite orders through the real authoring/config boundary; assert equal alias and config identities while the diagnostic order differs. Preserve the existing resolved-parameter checks. Authority: `contract-execution-identity`, routed LTB-1704 from both LDG-3305 and LDG-3307.

4. **Other routed behaviors are neither tested nor rejected by their receivers.** The table below lists each unresolved route and its receiving file. A sender's ownership sentence is not a receiving disposition. Add the consequential value/refusal case, or record a specific justified rejection in the receiving evidence; do not restore observers, source scans or an archived reference engine. The run-comparison gap is independently demonstrated: adding an `execution_mode = "dense"` column to `ledgr_run_compare()` leaves all four runtime files that call it green, 19 tests / 181 expectations, zero failures/errors.

| Sender and source in tickets.yml | Route that did not close; failure allowed | Receiving file |
| --- | --- | --- |
| LDG-3309, :11472 | Warmup summary: required/available bars, instrument-specific counts and inspection without writes. Existing result summaries use no such warmup input; `ledgr_passed_warmup()` tests are a different surface. | `test-result-reads-and-explanations.R` |
| LDG-3309, :11472 | No execution mode in run comparison or its print; the extra-column probe above passes. | `test-completion-and-valuation-disclosure.R` |
| LDG-3309, :11472 | LDG-2993 restart entitlement: prior-pulse rather than entitlement-open fills, first-pulse opening quantities, exclusion outside the processed run, and acquisition/spin-off composition. Generic opening-once and dividend/window tests do not test these interactions. | `test-provider-knowledge-and-timing.R`, with restart integration in `test-persistence-fold-evidence.R` |
| LDG-3307, :11332/:11353 | LTB-0946 walk-forward pulse-seed markers: copying into candidates/reproduction keys/reopened sessions and refusing missing/old/changed markers before promotion. The current marker assertions concern ordinary sweep candidates only. | `test-candidate-evidence.R` / `test-promotion-commit-and-audit.R` |
| LDG-3307, :11336/:11353 | LTB-1159 carried entry/exit anchors after durable restart. Existing restarts check cash, lots, RNG and intent, not these anchors/ages. | `test-persistence-fold-evidence.R` |
| LDG-3307, :11336 | LTB-1161 entry/exit anchors and ages across contiguous walk-forward test windows. The FIFO carry test never reads the context anchor fields. | `test-walk-forward-fold-lifecycle.R` |
| LDG-3307, :11336/:11353 | LTB-0663/0669/0670 non-fill position-history growth, acquisition/fill publication order, conservation and unchanged earlier output under later-price changes. The four moved `context/s4_*` files have no reader. A small non-fill entry reset and a lifetime disposition do not replace these mixed/growth cases. | `test-fold-accounting.R` / `test-fold-core.R` |
| LDG-3307, :11342/:11353 | LTB-1721 positive stored built-in reconstruction: stored declarations/fingerprint/width versus the builtin. `test-context-strict-features.R:207` has a success title but only three refusal calls. Ordinary feature runs carry indicator objects. A probe that returns no definitions only after a successful reconstruction lacking that attribute changes a standalone stored `sma_3` control from one definition to zero, yet the identity, strict-feature and indicator-computation files pass 29 tests / 186 expectations with zero failures/errors; none reaches the changed success branch. The receiving identity evidence does not reject this stored-only case. | `test-execution-and-feature-identity.R` (or explicitly retain the case in `test-context-strict-features.R`) |
| LDG-3303, :11134 | LCL-0513 invalid state in both sinks at the same pulse: nonfinite and nondeterministic replacements. The state topic tests other malformed types/coverage through runs only; no sweep state-refusal counterpart exists. | `test-strategy-outputs.R`, or explicitly transfer to `test-context-planes-and-strategy-state.R` |
| LDG-3303 ? LDG-3306 ? LDG-3309, :11134/:11281 | LCL-0280 context-build errors labelled valuation and state-application errors labelled accounting. Preparation/transfer failures and a direct exception-writer test do not assert these producer-stage labels. | `test-persistence-fold-evidence.R` |
| LDG-3303 ? LDG-3306 ? LDG-3309, :11134/:11281 | LCL-0171 failure after terminal resolution but before its append: preserve the error and commit no terminal lot/cash/disposition effects. The retries fail FILL or diagnostic transfer, not this terminal boundary. | `test-persistence-fold-evidence.R` |
| LDG-3305, :11217 | History rule-version mismatch refusal. Omitted/default/changed policies and the required history block are tested; axis/cutoff/treatment rule mismatches and `ledgr_history_identity_mismatch` are not. | `test-execution-and-feature-identity.R` |
| LDG-3305, :11223 | LTB-0564 split snapshot/run-store result reading and later damage to either store. `test-snapshot-open-and-trust.R:131` only checks the verification key, not a split-store result reader. Reject the old call counters, but preserve or explicitly reject the semantic corruption/read case. | `test-result-reads-and-explanations.R` |
| LDG-3305, :11220/:11245 | INCOMPLETE reopening with an unsupported snapshot marker, beside the allowed DONE reopening. The receiving test covers DONE and explicitly disclaims the INCOMPLETE/snapshot-dependent half without a rejection reason. | `test-result-reads-and-explanations.R` |

The named state regression in finding 2 and alias order in finding 3 are additional unresolved routes, not extra rows hidden by this table. The first restart-entitlement row includes all clauses of that single routed LDG-2993 item.

5. **Resource ownership is not closed in two places.** The activation loop leaks three owned DuckDB connections even on success. `tests/testthat/test-activation-and-session-calendar.R:42-49`. Each iteration registers `on.exit(ledgr_snapshot_close(no_clock))` against the same variable, and never closes that iteration before rebinding it. Cleanup therefore closes the last snapshot repeatedly. A scratch wrapper retained only the real acquired connections; after the unchanged six-test file completed, acquisitions 3, 4 and 5 of 10 remained `DBI::dbIsValid() == TRUE`. **Fix:** give every loop iteration a local function scope and register cleanup immediately there. The first test also acquires `bare` and `active` before registering either cleanup (`:5-8`); register after each acquisition so failure of the second cannot leak the first. Apply that acquisition rule when consolidating the shared constructors. Also `test-result-reads-and-explanations.R:138-143` calls `plot(bt)` on the default graphics device: the prescribed suite creates the ignored persistent `tests/testthat/Rplots.pdf` and leaves that device for process exit. The file was created during this review and removed after all test processes finished. Open a temporary graphics device with automatic cleanup before the plot assertion. Authority: tests/README.md, temporary writes and resource cleanup on error.

6. **The passing debug comparator omits distinct pin-fixture executions now used by the merged tests.** `tools/debug-comparison.R:60-72`; `test-snapshot-point-in-time-facts.R:332-352`; `test-fold-accounting.R:548-553`. The script passes unchanged (`DEBUG_COMPARISON_IDENTICAL: 9 workloads, 42 compared outputs`), and contains all named base run families. But the entitlement comparison calls only the full default run; the tests now pin refusals in window `(3,7)` and carried folds `(3,4),(5,7)`, plus the spin-off window `(3,7)`. Those exact ranges/entry paths are absent. The three `refused_run(..., sweep = TRUE)` pin comparisons are also absent: the script executes only their durable-run counterparts. A mode-dependent window/chain or memory-sink refusal can escape the comparator. **Fix:** use the same helper calls and arguments as the pin tests, comparing those refusals in both modes; include the preceding successful windows/chains as useful timing controls. No new harness or copied setup is needed. Authority: LDG-3303 acceptance item on every added pin-fixture run and tests/README.md's debug-comparison rule. Two green suites do not replace this direct comparison.

Accepted as-is and consolidation notes:

- There are 82 contract groups and 77 topic files. `contract-public-internal-names` is explicitly a review obligation in LDG-3308, and `contract-verification-release-gates` is explicitly release evidence owned by LDG-3311. Accept those no-test reasons and the accepted retirement of source/namespace scans and test-governance checks. File headers alone do not close the consequential gaps above.
- All seven isolated cross-reviews have their stated fix/re-review evidence. LDG-3304 re-review P1/P2 and LDG-3309 re-review P1 are present in the merged files. Their local acceptance does not settle the routes above.
- Routes that did land: LDG-3308's assumed corporate-action knowledge disclosure is at `test-activation-and-session-calendar.R:98-123`; LDG-3306's P3/P5 gaps are at `test-fold-core.R:373-409`; LDG-3308's LTB-0557/0558/0560 are in persistence run-discovery/fold-evidence; the allowed DONE marker-99 read is in result-reads. The pilot's cost identity and reversal/avg-trade routes are covered. Store fingerprint, snapshot hash, declared-state ports and the minimum-variance article have their respective tests/reductions. Recorded closure/config/union hashes rejected as incidental identity pins do not need restoration.
- LTB-0021, the routed fills-fetch boundary, is already covered across a different bundle boundary: `test-event-staging-and-parallel-sweeps.R:68-80` reads and asserts all 65,792 fill sequence numbers, legs and fees. Record that receiving location instead of adding another large fills run. This makes the batch workload's cost useful.
- Shared helpers are 304 + 352 physical lines. They build data/scenarios, read fixtures and manage resources. `run_tables()` is ordinary output collection, not an independent engine; refusal helpers merely read/format the frozen class/message representation. No reference engine, cache/invalidation scheme, custom governance format, general fold observer or renamed control plane was found.
- Consequential duplication: `test-verification-terminal-and-snapshot-gates.R:6-158` repeats settlement precedence, default/label/haircut/write-off policies, unlabelled/missing-mark stops, freeze/resume and fallback economics from `test-valuation-and-terminal-outcomes.R:4-170` and reservation helpers in strategy/target topics. Its mixed-status case at `:206` also repeats the stronger diagnostic-input gate. Merge duplicate economic assertions into those owning tests, carrying over the unique one-shot non-queueing assertion. Keep the genuinely additional memory/reopen/restart interaction at `:160`. Do not add a registry or share a live run at file level. The verification file's entire elapsed cost is not all waste; the parity case buys distinct evidence.
- Constructor duplication is consequential mainly for meaning and maintenance: `availability_snapshot`, `print_session_snapshot`, `result_session_snapshot` and `persistence_session_snapshot` all build the same 16:00 daily shape but quietly differ in venue, knowledge timestamp and optional arguments (`helper-data.R:40,198,214,276`). Consolidate the three renamed constructors through the existing availability constructor with explicit session facts where the distinction matters. Retain the distinct 21:00 membership/calendar `session_snapshot()` at `:165`. Also merge identical terminal-fact constructors at `:63` and `:290`. Small repeated hold/zero-cost setup and distinct clocks/sinks exercising the same economic contract are acceptable; no runtime or size gate is proposed.
- Definition-only top levels were inspected across all 79 R files (77 topics and two helpers). No file-level execution workload, product-source/body scan, asserted-result mock, unexplained skip or unexplained nonzero numeric tolerance was found. Public export-name checks and the contracted one-formal fills API are public-interface checks; authored Rd/article parsing checks documentation, not product R source. Existing failure-only mocks/tripwires do not supply expected economics. Contracted text/JSON/root pins stay. Small incidental spacing/message pins previously accepted are not promoted to new requirements.
- Exactly two skips occurred, both prescribed dispositions. TTR article roles and the Yahoo download gap stay as disposed. Hosted Linux/Windows checks, package check, coverage and the registered fault campaign remain WS56 evidence; they were not run in this read-only review. The on-demand fold-phase check passes: `LEDGR_FOLD_PHASE_CONTRACT_OK`.

Fixtures and output noise:

- All 71 current CSV data files match `pre-test-rebuild` values, normalizing CRLF/LF only. Thirteen moved PROVENANCE notes change paths and temporary-output arguments only; no input, seed, projection, digest or accepted-difference change was found. The new schema and UTC notes are separately identified as new notes and match their cited evidence. One path typo remains at `tests/testthat/fixtures/risk/PROVENANCE.md:11`: replace the path `dev/pin_reference/risk.R` with `dev/pin_reference/pin-reference/risk.R` (no value change).
- Unread moved data: `context/duplicate-axis-refusal.csv`, `context/retained-{equity,fills,reads}.csv`, `context/s4_{acq_fills,moves_growth}-{diagnostics,ledger}.csv`; `fold-carrier/{prefix-reads,tight-cash-implicit}.csv`; `fold-entry/zero-pulses-{aligned,reordered}.csv`; `fold-pulse-seeds/restart-status.csv` and all ten `surface-{seeded,unseeded}-{config,equity,fills,intents,rng-after}.csv`; `risk/{refusals,retaining-at-room}.csv`. Accept moving needed folders together and replacing reference values with stated hand arithmetic where justified; unread files confer no coverage. The non-fill route above still needs a disposition/detector. No fixture regeneration is requested.
- `test-snapshot-bar-validation.R:305-306` and `:385-387` leak expected parser output into the summary log: `NA ^`, `.0001 ^`, and `not-json ^`. Capture stdout around those expected-error calls (for example `invisible(capture.output(expect_error(...)))`), keeping every class/message assertion. Do not pin the caret text or suppress unexpected errors. This is avoidable test noise; it is separate from the C-locale corruption failure.

Execution and timing:

The initial runs used the supplied `run_tests.R`, frozen `cut30-shared/lib`, and debug 0 then 1; inherited unsupported `C.UTF-8` settings leave `LC_CTYPE=C`. Both actual test runs completed with the failure described in finding 1. My first timing-export wrapper then failed because testthat's result frame contains a list column; that was a review-script error after the test verdict, not another suite failure. The following complete repeat pair selects the supported `English_United States.utf8` LC_CTYPE before sourcing the same runner, saves the result object and exports only scalar timing columns. No test, product or oracle changes. Per-file seconds below sum testthat's `real` elapsed column, including skipped test overhead; machine load and overlapping review probes make them descriptive. There is no time gate.

Supported UTF-8 repeat runs: debug 0 **535.8 s**, debug 1 **544.7 s**; each has **497 tests, 6,365 result entries, zero failed tests, zero errors, zero test warnings and the two prescribed skips**. The C-locale pair remains red as recorded above. The exported count includes the two skip entries.

File (`test-` prefix and `.R` suffix omitted) | Debug 0 (s) | Debug 1 (s)
--- | ---: | ---:
activation-and-session-calendar | 7.46 | 7.28
affordability-and-reason-codes | 1.30 | 1.27
business-objectives | 0.92 | 0.87
candidate-evidence | 3.82 | 3.59
compiled-accounting | 4.09 | 4.01
completion-and-valuation-disclosure | 6.46 | 6.50
config-construction | 2.71 | 2.95
config-policies | 17.78 | 20.54
context-feature-path | 9.75 | 9.84
context-feature-resolution | 2.81 | 2.75
context-indicator-computation | 14.21 | 14.16
context-inspection | 5.85 | 6.04
context-planes-and-strategy-state | 6.08 | 6.33
context-prepared-views | 2.38 | 2.48
context-pulse-data | 11.39 | 11.23
context-strict-features | 13.72 | 13.42
context-ttr-adapter | 14.52 | 14.29
corporate-actions-and-valuation | 12.73 | 12.97
cost-model-identity-and-arithmetic | 1.96 | 1.98
diagnostic-input-gates | 0.98 | 1.00
documentation-discovery | 0.11 | 0.09
documentation-example-style | 1.01 | 0.98
documentation-indicators | 1.02 | 1.01
documentation-strategy-context | 8.65 | 8.65
documentation-terminal-disclosure | 0.04 | 0.02
event-staging-and-parallel-sweeps | 10.79 | 11.63
execution-and-feature-identity | 11.02 | 11.10
execution-and-target-semantics | 2.24 | 2.48
execution-entry-points | 3.16 | 3.36
export-and-family-name-shapes | 0.06 | 0.08
fact-inspection-and-calendar-adapters | 3.11 | 3.11
fills-and-sweep-restoration | 3.59 | 3.72
fold-accounting | 20.17 | 21.09
fold-carrier | 2.99 | 2.86
fold-core | 12.72 | 12.45
json-durable-bytes | 2.04 | 2.02
json-feature-map-objects | 1.98 | 1.82
json-session-local-keys | 0.29 | 0.27
persistence-completion-evidence | 5.26 | 5.08
persistence-connections | 12.36 | 12.78
persistence-current-format | 2.15 | 2.47
persistence-durability | 2.04 | 2.35
persistence-fold-evidence | 6.88 | 7.50
persistence-run-discovery | 4.90 | 5.78
persistence-run-lifecycle | 3.01 | 3.55
persistence-snapshot-workflows | 1.37 | 1.53
persistence-telemetry-and-recovery | 4.60 | 4.78
plan-and-result-disclosure | 5.53 | 5.24
promotion-commit-and-audit | 4.91 | 5.14
provider-knowledge-and-timing | 11.61 | 11.70
result-reads-and-explanations | 8.15 | 8.21
return-panels-and-retained-evidence | 2.34 | 2.14
scoring-and-feature-start | 8.60 | 8.70
selection-status-and-eligibility | 1.61 | 1.61
snapshot-bar-validation | 13.41 | 13.75
snapshot-identity-and-verification | 22.41 | 22.22
snapshot-off-session-bars | 3.38 | 3.47
snapshot-open-and-trust | 3.26 | 3.23
snapshot-point-in-time-facts | 32.39 | 33.01
snapshot-trust-boundary | 0.92 | 0.95
standard-metrics | 6.53 | 6.70
state-reconstruction | 4.49 | 5.09
strategy-decision-axis | 8.83 | 8.85
strategy-feature-maps | 2.66 | 2.64
strategy-outputs | 15.02 | 14.94
strategy-preflight | 4.51 | 3.22
strategy-provenance | 10.11 | 10.16
strategy-reproducibility | 24.87 | 24.82
strategy-supported-surface | 2.75 | 2.86
target-risk-transformation | 4.95 | 4.96
trade-statistics | 4.51 | 4.40
units-price-basis-and-universe | 2.77 | 2.77
validation-diagnostics | 0.51 | 0.50
valuation-and-terminal-outcomes | 13.54 | 13.56
verification-store-and-codebase-gates | 1.10 | 1.17
verification-terminal-and-snapshot-gates | 16.93 | 17.81
walk-forward-fold-lifecycle | 21.68 | 22.17
**Sum of per-test elapsed times** | **532.76** | **542.05**

Costliest files across the pair: `test-snapshot-point-in-time-facts.R` (32.39/33.01 s), `test-strategy-reproducibility.R` (24.87/24.82 s), `test-snapshot-identity-and-verification.R` (22.41/22.22 s), `test-walk-forward-fold-lifecycle.R` (21.68/22.17 s), `test-fold-accounting.R` (20.17/21.09 s). These costs cover causal-fact/refusal windows, RNG/worker behavior, root/trust conformance, walk-forward lifecycle and accounting witnesses; there is no absolute-time objection. A concrete avoidable cost is recreating the verification file's settlement, policy, unlabelled/missing-mark, fallback and mixed-status families already covered by their owners: 11.48 s in debug 0, before preserving their unique assertions in the owning inputs. Its distinct memory/reopen/restart test costs 3.34 s and should stay. The 65,792-fill batch also earns its cost by protecting both publication and eager fetch across a chunk boundary.

Checked: WS55/LDG-3303 acceptance and Cut 30 decisions; tests/README and synthesis Sections 2/5/6; contract groups against bundle evidence and cross-boundary behavior; all seven mined/result/route records and fourteen cross-review reports; shared helpers, top levels, mocks, skips, tolerances, output and cleanup; fixture values/provenance/unread files; exact debug workloads; both complete debug runs, locale controls, direct SQL byte evidence, alias/comparison fault probes and the fold-phase check. Product diff against pre-test-rebuild is empty. Scratch scripts/copies/logs are under `%TEMP%/ws55-close-5d273cd8d6c84644a21b9527a297b37b`; only this report is persistent.
