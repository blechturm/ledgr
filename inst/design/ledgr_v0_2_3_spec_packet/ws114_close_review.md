CHANGES_REQUIRED

# Cut 58 / WS114 independent Type 1 close review

Reviewed `29152b8c` on `cut58/track1` against `d22beb29`. Scope is LDG-3427 through LDG-3429 before WS117. The verdict is provisional until the maintainer rereads the review brief, as specified by `review_common.md`. The findings concern implementation, witnesses and records under the accepted direction.

## Findings

### F1 — High · The summary lead exceeds eight lines on a frozen run

LDG-3428, acceptance 6, Cut 58 opening, and `contracts.md#contract-result-read-surfaces` (3595–3604). `R/backtest-results.R:1043–1067` emits the expanded warning before the return, and `R/valuation-summary.R:421–468` emits a blank line after the warning. On a committed run holding one instrument with a frozen mark, the return is on line 8, cash refusals on line 9 and economic fidelity on line 10. The warning alone emits lines 142 and 103 columns wide at `options(width = 80)`. The ordinary stopped control also has a 97-column withheld line with no wrapping or shortening. The lead budget must hold with applicable warnings and disclosures present. `tests/testthat/test-completion-and-valuation-disclosure.R:176–197` measures through the first blank and exercises a run without this warning. The reviewer reproduction is in `r1/scratch/review_probes.R` and `review_probes.log`.

### F2 — High · Both prints repeat the contracted stop reason

Cut 58 decisions (tickets.yml:12188–12196), LDG-3428 acceptance 6–7, and `contracts.md#contract-result-read-surfaces` (3595–3604). In the stopped control both prints say `INCOMPLETE (valuation_horizon_exhausted)` in Status and then repeat the reason in the STOPPED valuation headline. The summary repeats it a third time in Completion Evidence. See `R/backtest-results.R:684,699–700,718–725,1046,1143,1152`, `R/valuation-summary.R:270–286` and `R/availability-results.R:290–294`. The stop pulse, affected holdings and exposure are distinct details and can still be shown. The existing test requires the reason in the lead and also expects one literal `Stop Reason:` label, so it allows the cross-section duplication (`test-completion-and-valuation-disclosure.R:190–208`). Both live width-80 captures in `r1/oracle-candidate/prints/` expose the failure.

### F3 — Medium · A named overview selector silently returns NULL

LDG-3428 acceptance 1–2 and `contracts.md#contract-result-read-surfaces` (3575–3594). `R/backtest-results.R:907–924,929–954` accepts a one-element named character vector by membership, then uses attribute-sensitive `identical()` to choose the overview. `summary(bt, what = c(selected = "overview"))` sends the accepted selector into the four-way focused switch and returns invisible `NULL` on a valid run. This also affects callers forwarding a selected element from a named choices vector. The installed-build probe in `r1/scratch/review_probes.R` reproduces it. The named and positional forwarding tests at `test-result-reads-and-explanations.R:425–455` use unadorned strings.

### F4 — Medium · Missing completion evidence hides a recorded DONE status

LDG-3428 acceptance 6–7 and `contracts.md#contract-result-completion-and-valuation` (3684–3700). `R/backtest-results.R:684,718–720,1046` gets status solely from the completion block. After deleting just `run_completion` from a reviewer-owned DONE fixture, `ledgr_run_open()` succeeds and `ledgr_run_info()` reports the persisted DONE. Both display routes say `Status: unknown (no completion evidence)`. The registered run status and the availability of completion evidence are distinct. Both routes correctly print one unavailable cash count with no hint in this case. The persisted status is already selected at `R/snapshot-source.R:138–142`. The installed-build repro is `r1/scratch/public_read_crosscheck.R`. The existing missing-evidence test at `test-persistence-completion-evidence.R:77–87` covers the focused value and its own print, leaving the two display routes and their unavailable-count branch unwitnessed in the suite.

### F5 — Medium · The summary selector condition is absent from the designated contract index

LDG-3429 scope (tickets.yml:28829–28836) and Cut 58 sequencing (tickets.yml:12218–12222). The accepted proposal `dev/audit/ws11a/round3/cut_proposal.md:256` designates the gate under `contracts.md#contract-verification-store-and-codebase-gates` as the condition index. `R/condition-reference.R:885–888,1232` and `man/ledgr_condition_classes.Rd:281,1214–1217` supply the reference prose and alias, and `contracts.md:3591` names the condition under result reads. The index gate at `contracts.md:4424–4427` has no entry for the class. A reader auditing the index sees only the general rule. LDG-3432 owns the separate preparation class.

### F6 — Low · Checked-in examples show the old first screens

LDG-3429 caller migration and the review brief's documentation agreement check. `vignettes/metric-contexts-and-conventions.md:301–307,367–369` says the reusable value prints as shown, then shows the old header immediately followed by Performance Metrics. `vignettes/strategy-development.md:422–429` has the same mismatch. `README.md:139–159` shows the old Quickstart layout without the new status or cash-refusal disclosure. The executable calls and both former invisible-handle passages have been migrated. Readers following the checked-in captures still see the prior screen. Compare the fresh Quickstart captures in `r1/oracle-candidate/prints/`.

### F7 — Low · Consolidated contract clauses retain unqualified pending markers

LDG-3428/3429 contract ownership and the authority rule at `inst/design/contracts.md:11–16`. `contracts.md:3683–3700,3754–3762` still marks the amended completion and action clauses as pending inspection work. The accepted map at `rfc_inspection_reporting_api_v0_2_3_synthesis.md:312,319` attributes those changes to the now-implemented focused routes. The marker leaves readers with an unresolved implementation notice on clauses that already document the new routes. Scope pending links to the obligations that still need delivery.

## Acceptance and witnesses

Test paths below are under `tests/testthat/`. Oracle and developer evidence paths are under `dev/audit/cut58/ws114/` unless prefixed with `r1/`.

| Ticket line | Implementation and failure-sensitive witness or gap |
| --- | --- |
| 3427.1 · Values, attributes and text on base | `fixtures.R:39–166` and `controls.R:49–141` record eight fixtures including one, several and secondary-only refusals, stopped, not applicable, Quickstart and an evidence-rich case. All have live and reopened values and both text widths. Fresh base values and 64/64 captures match the pin. |
| 3427.2 · Five damaged producer boundaries | `fixtures.R:168–186`, `controls.R:149–182` and `base/damage.csv` give five nonempty edits and seven outcome/class rows per edit. Fresh damaged outcomes match the pin. `oracle_check.R:76–97` checks the owner, intact read and overview. |
| 3427.3 · Reads and live hooks | `controls.R:184–225` exercises cold/warm print, overview, producers and all eight result tables. Both fresh `hooks.csv` files show one hit for each instrumented entry. The shared decoder's row hook also observes nonzero rows, with a maximum of 15,340 in each build. |
| 3427.4 · Frozen caller and print-site inventory | The controls commit `d3435580` contains `callers.md:1–128` before the product change. Counting retired-call removals independently gives 70 lines across 18 files, with the supplied-connection site and disclosure assertions listed before migration. |
| 3428.1 · Exact parity and focused equality | Fresh oracle `525 checks, 0 failed` covers the old fields, four focus routes, schedule/warm-up/timing/quantity-step/off-session evidence, both metric overrides, attributes and typed defaults. `test-result-reads-and-explanations.R:370–423` checks the public value shape, independent values and equality. F3 exposes a selector path the oracle does not exercise. |
| 3428.2 · Pre-I/O argument refusals and forwards | `R/backtest-results.R:898–954` dispatches before the hold. `test-result-reads-and-explanations.R:425–455` renames the backing store and checks the refusal classes, both ways to pass metrics, both focused overrides and named/positional defaults. F3 covers the validated named-selector path. |
| 3428.3 · Published damage boundaries | Fresh oracle passes all five damaged cells. The topic test at `test-result-reads-and-explanations.R:474–519` has independent sizing, diagnostics and metric damages. The oracle additionally checks valuation and action faults against the installed base. |
| 3428.4 · Visibility and offline printing | `test-result-reads-and-explanations.R:388–389,414–416,458–472` checks silent assignment, visible values, invisible print returns and unchanged print text after rename, including a serialized copy. All 16 instrumented candidate saved-print rows have zero read counters. |
| 3428.5 · First refusal and sizing | `R/availability-results.R:173–209` selects time then sequence from the single existing decode. The same-time and multi-time refusal fixture in `test-completion-and-valuation-disclosure.R:239–256,284–305` checks the selected fields, zero and secondary-only. The reviewer missing-row probe verifies both typed missing fields. `test-result-reads-and-explanations.R:396` and the oracle detect a missing sizing class. The reviewer cross-check asserts that focused sizing prints the same 17-line section and returns its value invisibly. |
| 3428.6 · Lead and print status/order | `test-completion-and-valuation-disclosure.R:176–217` checks a stopped lead and DONE status, with the event headline before sizing/calendar. Source puts the assumption warning before metrics and the event headline before schedule too. F1, F2 and F4 expose lead length, repeated disclosure and missing-evidence status gaps. |
| 3428.7 · Cash count exactly once and executable hint | `test-completion-and-valuation-disclosure.R:220–305` counts lines and evaluates the printed call on the live and reopened fixtures. Scratch omission and duplication both turn the witness red. The absent-row count is witnessed by the reviewer probe, with the in-tree gap in F4 and the separate stop-disclosure duplication in F2. |
| 3429.1 · Internal producers and pointer | `R/backtest-results.R:663–666,975–980` calls internal producers and `R/corporate-action-results.R:713–720` prints the actions selector. Export test at `test-export-and-family-name-shapes.R:6–14` plus focus and damage tests exercise the new routes. The live and reopened overview captures with no actions give the new pointer. |
| 3429.2 · All 70 test lines and output contracts | The test diff removes retired calls at all 70 lines in 18 files. Explicitly marked print assertions remain in `test-completion-and-valuation-disclosure.R:258–283` and `test-plan-and-result-disclosure.R:58–59,136–137`. Non-disclosure assertions use values per the acceptance line. `test-result-reads-and-explanations.R:637–639` retains the internal supplied-connection refusal and asserts the public refusal. |
| 3429.3 · Retirement, docs and dev callers | No executable retired call remains in the enumerated public paths. `NAMESPACE` removes three exports and retains the existing completion and valuation S3 registrations. The actions class continues to use the default list printer. The three value-class topics remain linked from `man/summary.ledgr_backtest.Rd:59–62`; `_pkgdown.yml:158–168` indexes those topics. Both invisible-handle passages are corrected. The shared timing protocol and Round 3 capture use valid readers, and retained old callers in historical probes are identified at `callers.md:71–81` or their script headers. F5–F7 cover the remaining index and documentation gaps. |

## Seven shapes

The names below are verbatim from `inst/design/manual/optimization_coding_style.qmd:94–147`. The record covers the changed result-reader paths, including completion, sizing and overview reads.

1. **One-row frame per element, bound at the end.** Absent. The overview constructs one fixed-size list and completion adds two scalars to an existing value. No new per-event frame allocation (`R/backtest-results.R:994–1010`, `R/availability-results.R:194–209`).
2. **Full-table subset inside a loop over ids.** Absent. Completion issues one existing filtered decode. The overview delegates once per evidence kind (`R/availability-results.R:194–197`, `R/backtest-results.R:969–993`).
3. **Per-element parsing or formatting where a vectorised call exists.** Absent on the read path. Selection converts the decision-time column once and indexes the winner. The lead formats a fixed set of scalar instants. The existing warning formats its timestamp column once (`R/availability-results.R:200–223`, `R/backtest-results.R:1016–1035`, `R/valuation-summary.R:448–455`).
4. **Per-row JSON on repetitive strings.** Absent. The new view takes the typed values from the existing readers. Storage and decoding of persisted records are outside the diff.
5. **Work computed and discarded, or recomputed on every call.** The retry-free focused routes and scoped overview preserve the producer boundaries. Completion uses the existing decoded vector and orders it once to select its first index. It issues no second read. Fresh paired counters match on 240/240 matched inspection rows, excluding the new offline print, and admit one open per measured overview. The stored value prints with zero I/O. See `R/backtest-results.R:943–980` and `r1/scratch/control_crosscheck.R`.
6. **Quadratic validators.** Absent. No new pairwise validator. The existing decoders and guards own the malformed-evidence refusals.
7. **Scalar writes into an environment-held vector.** Absent. The changed readers build local scalar and list values. The existing held connection manages operation lifetime.

## Scope and verification

The three commits land controls, the value/print change, and caller retirement in ticket order. No dependency, store format, schema version, identity computation, execution code, new cache, public alias or migration enters the diff. No preparation condition was added. The result-reader diff preserves read-only inspection and the existing scoped proof reuse. Formal integrated identity and economics qualification remains with LDG-3439. NEWS at 55–67 and the method help describe the visible reusable value, focused routes, and retirement. Product and documentation paths pass `git diff --check`. The generated audit value text has `dput()` trailing whitespace.

The installed candidate completed successfully at `E:/ledgr-tmp/c58/r1/lib/install-20261227-175347.log`. The candidate and base controls were run in separate processes with reviewer-owned stores. The checker reported `525 checks, 0 failed` in `E:/ledgr-tmp/c58/r1/reviewer-oracle.csv`. The fresh base matches the committed pin for structured values, damage outcomes and 64/64 prints. On paired reads the candidate ran zero strategy calls and used the same counters as the base on 240/240 matched rows. The bar-native valuation focused route opened zero connections. The 16 saved-value print observations all had zero opens, binds, proofs, validations and decoder entries.

The clean source was archived from `29152b8c`. Both filtered runs and the whole run used `run_suite_utf8.R` from that source copy with `r1` and debug on. The first combined filter could not create a Windows log filename because the filter expanded the filename, so it was split. Results below report the suite counts emitted inside the wrapper.

| Run | Summary | Log under `E:/ledgr-tmp/c58/r1/logs/` |
| --- | --- | --- |
| Summary, completion, valuation, actions, disclosure and exports | `SUITE files=6 tests=1314 failed=0 errors=0 skipped=0 warnings=0` | `suite-20261227-175536-completion_and_valuation_disclosure_result_reads_and_explanations_corporate_actions_and_valuation_export_and_family_name_shapes_plan_and_result_disclosure_valuation_and_terminal_outcomes.log` |
| Remaining migration topics | `SUITE files=14 tests=2544 failed=0 errors=0 skipped=0 warnings=0` | `suite-20261227-180010-activation_execution_and_target_fold_core_persistence_completion_durability_fold_run_state_reconstruction_strategy_outputs_units_price_verification_gates_walk_forward_fold_lifecycle.log` |
| Whole suite | `SUITE files=85 tests=15658 failed=0 errors=0 skipped=1 warnings=0` | `suite-20261227-175705.log` |
| Scratch omission of the overview cash-disclosure call | `SUITE files=1 tests=493 failed=75 errors=0 skipped=0 warnings=0` | `suite-20261227-180041-completion_and_valuation_disclosure.log` |
| Scratch duplication of the same call | `SUITE files=1 tests=493 failed=22 errors=0 skipped=0 warnings=0` | `suite-20261227-180216-completion_and_valuation_disclosure.log` |

The whole-suite skip at `test-event-staging-and-parallel-sweeps.R:188` is the installed-parent regression reserved for `R CMD check`. This wrapper uses `load_all()`.

`r1/scratch/review_probes.R` and `public_read_crosscheck.R` are the independent display and selector reproductions. All source mutations were applied to a separate copy under `r1/scratch`. The reviewed worktree was clean before and after the checks.
