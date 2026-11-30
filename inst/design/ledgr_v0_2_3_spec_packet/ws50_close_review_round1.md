Verdict: CHANGES_REQUIRED
Mode: Type 1 close review, workstream 50, Cut 29, round 1
Reviewed: 126e4196..2e54778b, detached checkout at 2e54778b.

The accepted disposition and budgets remain the direction. The findings below concern incorrect measurements, incomplete qualification, unsafe tooling and missing hand-off information. They do not propose different maintainer choices. The inventory-commit exception and the supplemental-run exception in suite_disposition_29.md decision 9 are accepted exceptions, not findings reopened here.

Paths below are relative to C:/Users/maxth/ledgr-wt/cut29-review. Evidence paths starting evidence/ mean dev/test_cut/evidence/. Packet document names and tickets.yml mean inst/design/ledgr_v0_2_3_spec_packet/. Acceptance item numbers follow their order in tickets.yml.

1. Registered execution conditions and controls were reduced without a disposition.

Place: dev/test_cut/faults.R:36-44, 124-131, 145-149; evidence/ldg3294/faults.csv; tickets.yml:10617-10619.

The ticket requires "their recorded conditions and detector controls" and "run both modes where its registration requires both." cond() instead chooses debug 0 whenever it finds a debug-0 catch. There are 64 distinct selected O6 product/value faults whose originating records contain catches in both modes. For example, fill_price_ulp, drop_hold and hold_position have d0/b8 and d1/b8 registrations, but no d1/b8 run appears in either selection. Item 6 is read only from registered_faults_d0.csv although registered_faults_d1.csv exists and records different detector behavior. In particular, write_in_loop has a debug-off duplicate-key refusal and a debug-on sink/sequence refusal; the tool assigns the sequence signal to its debug-off run.

The wrong-store-path control also changes from its registered bound 8 and path-constrained detector to d0/b65536 and a connection-leak assertion. The README describes that substitution; it is not execution of the registered control. Decision 9 accepts the inventory chronology and tracer repair, not these changes.

Why it matters: run 2 cannot inherit this selection as a complete record of the registered conditions or claim that the registered controls qualified it.

Correction: enumerate the originating registry's required debug/bound/host/detector tuples, retaining condition-specific signals. Preserve both item-6 records and the control's path constraint. Include debug in generated files_*.txt names so supplemental selections for two modes cannot overwrite each other. Record the omitted or changed tuples as unqualified until measured or individually dispositioned by the maintainer; do not label the present run as meeting the registered-conditions acceptance.

2. Three clean references did not install their advertised publication bound, and the drivers do not enforce clean-before-mutation.

Place: dev/test_cut/fault_run.R:38-39, 71; plan_runs.R:53-68; run1_driver.sh:5; run1b_driver.sh:5; evidence/ldg3294/README.md, "Clean runs".

The bound edit is inside install(), but fault == "clean" skips install() altogether. Therefore clean_d0_b1, clean_d0_b8 and clean_d1_b1 actually retain bound 65536. Their metadata merely repeats the argument. They do not qualify the corresponding bounded mutant selection. Also, putting five clean jobs first in jobs.txt does not satisfy "The clean selected suite passes before mutation": xargs -P 8 starts mutant jobs while those clean jobs are still running and does not gate them on a clean pass.

Why it matters: a bound change or its interaction with test probes can cause failures independently of the selected fault. The reference does not isolate that variable.

Correction: install the condition, including recompilation for a non-default bound, for clean and mutant runs alike; apply only the fault edit conditionally. Execute and validate all clean selections in a first phase, then allow mutant jobs. Replace the README's qualification sentence with: "Five clean jobs reported no failing blocks; the three non-default-bound references did not install their requested bound and do not yet qualify those conditions." Retain the original records and append the corrected qualification or an explicit maintainer disposition.

3. Reach observations are lost both at file setup and inside a test-owned tracer.

Place: dev/test_cut/fault_run.R:77-89; trace.R:48-58; tests/testthat/helper-rng-isolation.R:479-487; test-rng-isolation.R:869; inventory_trace_corrected.csv, that block's row.

FaultReporter captures setup reach in start_test(), then resets the marker. At the next start_test(), it overwrites setup_reach with FALSE. The assignment at end_test() does not preserve it. An isolated reporter probe with one setup hit and two blocks recorded setup_reached TRUE for the first block and FALSE for the second. Both blocks depend on the same setup. This can turn an attributable failure into unrelated or a reached fault into unreached.

The tracer repair restores missing tracers at later block/file starts, but not while a block replaces the tracer itself. A second trace() replaces the first tracer while leaving functionWithTrace true; an isolated closure probe confirmed that only the second callback runs. The RNG block at line 869 explicitly executes ledgr_run(), sweep, promotion and walk-forward inside ledgr_rng_with_tracer(), but its corrected envelope_calls is still zero. The README's 275 fold-core envelope entrants is a count of recorded hits, not a complete count of actual entrants.

Correction: retain file-setup reach separately for the whole file, resetting only at start_file(), and keep block reach separate from it. Make entry observation survive test-owned trace()/untrace(), or explicitly mark those blocks' observations incomplete and supplement them. Demonstrate setup reach in a second block and envelope reach in the RNG tracer block. Until then, describe 275/267 as observed-hit counts with the within-block tracing limitation, not a complete entry/non-entry partition.

4. Harness failures can still create credited detectors, and missing run portions do not fail closed.

Place: dev/test_cut/summary.R:35-64, 82-86; combine.R:10-18.

A synthetic run with status run_aborted, one reached assertion failure and a passing clean reference produced outcome harness AND a row for that fault in block_by_fault.csv. The per-run outcome checks metadata; the detector table does not. dispose.R can subsequently count that row as surviving protection. A second probe with status ok but one of two expected blocks absent produced outcome detected and only the note "1 expected blocks missing", although the script's header calls a missing block harness.

combine.R filters missing metadata files out of its input list. If a required supplemental run is absent, the original run alone can therefore yield status ok. summary.R also does not validate clean-run metadata. Together these paths can turn an incomplete or aborted measurement into accepted detector evidence. No committed outcome currently says harness or reports missing blocks; this is a demonstrated safety defect, not an assertion that the committed jobs aborted.

Correction: validate clean metadata, the required original/supplemental records and reconciled block censuses before attribution. An aborted, failed-install or incomplete measurement must contribute no credited detector rows. Treat unexplained missing expected blocks as harness failure, not a note attached to detected/missed/unreached. Check expected supplemental presence using selection_added.csv, rather than whichever metadata happens to exist. Exercise these small negative cases before reusing the tools for run 2.

5. The disposition safety checks report failure but still succeed; dangling claims can disappear from the claims report.

Place: dev/test_cut/dispose.R:79-90, 107-116; claims_disposition.R:9-10, 46-54.

An isolated two-block probe, using the documented override input to delete a fault's last detector, printed "faults losing every detector: 1 (fake)" and returned successfully after writing both output tables. A missing merge target became conflict; the tool then counted conflict as a survivor and again returned successfully. claims_disposition.R accepted a detecting block marked merge into missing.R:1, classified the claim as merged and emitted an empty lost-claims report without error.

Why it matters: a later step can treat successful generation and an absent claim in claims_disposition.csv as preservation proof. The current committed table passes independent structural checks, but the advertised checks do not enforce their safety conditions.

Correction: reject unresolved conflicts, lost last-detector sets and unresolved/cyclic/non-surviving merge targets before publishing final tables, with a nonzero process exit. Count only resolved keep/review destinations as survivors. Apply the same merge resolution and input validation in claims_disposition.R; a merge label alone cannot establish claim survival. Demonstrate rejection of last-detector deletion, dangling targets and cycles, alongside successful generation for the accepted table.

6. The scope inventory and selection do not meet the complete-scope acceptance.

Place: dev/test_cut/inventory.R:67, 80-87, 91-104; plan_runs.R:21-33; evidence/ldg3294/inventory.csv, helpers.csv and run1_combined/selection.csv.

The static internal-function list comes from functions observed in the trace, rather than all definitions in the declared scope files. Thus a function need not be directly called by a block, but it must have been called somewhere in the trace before the inventory can recognize its name. For example, test-strategy-sizing-evidence.R:460 names ledgr_fold_envelope_plain but is other; the function is a declared-scope internal definition absent from the trace-hit name list. test-workstream8-exact-parity.R:197 similarly names ledgr_feature_bundle_accessor and is other. These contradict the README's stated direct-reference classification rule.

Required helper allocation is also only one level deep. helpers.csv excludes the 59-line ledgr_test_probe_spec definition even though the included ledgr_test_fold_probe calls it at helper-fold-probe.R:607. Other required helper dependencies are likewise omitted. Consequently 2,176 is the count of helper definitions named directly by blocks, not their complete required helper share.

Finally, the union of the authoritative selection's files omits 34 frozen fold_core rows. Examples include the three diagnostic-writer blocks at test-availability-diagnostic-production.R:54/75/124 and test-fold-phase-contract.R:11. The planner selects only by fault hosts and never checks coverage of the inventoried fold-core population. The full traced run does not make those blocks part of the fault-run selection.

Correction: derive the static scope-name list from all declared scope definitions; inventory required helper dependencies transitively, allocating each once; and reconcile the planned selection against the frozen fold-core block population. Include the missing scope files or obtain a specific exception for their exclusion. Preserve the historical frozen records and accepted budgets; add a clearly identified census/classification correction and its effect on downstream scope instead of silently rewriting the denominator. This is new evidence about inventory construction, not reconsideration of the accepted 74-block/budget choice.

7. The claimed complete maintained-source baseline omits maintained suite tools.

Place: dev/test_cut/inventory.R:109-111; counts.csv, "test-runner tools" and "maintained test source (sum)"; README.md, Counts; Cut 29 decision 11.

The five-file runner allowlist omits tools/check-heavy-protocol.R (28 lines), which reconciles the heavy census and claims, and tools/check-coverage.R (97 lines), which runs package coverage and its test/environment gate and is invoked by R-CMD-check.yaml:283. These are maintained suite execution/checking code outside tests/. Decision 11 explicitly counts maintained suite-runner code "wherever located".

Why it matters: 97,912 reproduces the chosen allowlist, but is not the complete maintained suite under the accepted counting scope. Comparing an expanded after-population with this incomplete before-population would use different rules.

Correction: add those two files and audit the maintained runner/checker population for any further omissions. These two alone change runner lines from 493 to 618 and maintained source from 97,912 to 98,037. Keep the original frozen measurement identified as such and record the corrected comparison population before implementation; do not silently replace the historical baseline. R/'s 66,661 is unchanged. Separately report the current one-off tooling size: 1,355 physical lines across the 18 top-level dev/test_cut files at 2e54778b, excluding evidence.

8. The manual qualification of hold_in_loop misreads its sole assertion.

Place: evidence/ldg3294/README.md:234-239; run1_combined/failing_blocks.csv, hold_in_loop / WS4a D2; tests/testthat/test-ws4a-carrier.R:3558-3572, 3671-3679.

The README calls its detection the fault's own symptom, "an empty staging record." Its only detected assertion is actually length(ws4a_d2_runtime(got)) > 0 returning zero. ws4a_d2_runtime returns a list of invariant VIOLATIONS, not staging rows. The failing assertion is in the test's own additional duplicate/drop corruption controls, after its ordinary runtime checks. Zero means that this self-control did not expose a violation. It does not establish an empty record or observe expansion occurring inside P5.

Why it matters: this is a weak_only credit. The stated manual qualification is what promotes it from the known error-sensitive class to an attributable phase-ownership detection and brings it into run 2's required detector set.

Correction: retain the raw failure but mark this credit unqualified until the complete condition/control trace establishes the registered hold-expansion symptom, or obtain a specific disposition. Do not change the registered test to make it pass. Replace the README's hold-specific explanation with: "hold_in_loop fails the D2 test's injected-corruption control: its violation list has length zero. This does not establish an empty staging record; its phase-ownership detection remains unqualified." Separate its qualification from the two processed-count faults, whose actual 1-versus-0 assertions do state their own symptoms. Reconcile qualified totals after resolving it.

9. One accepted re-registration names no block.

Place: dev/test_cut/claims_disposition.R:15; evidence/ldg3295/claims_disposition.csv, LCL-0065; suite_disposition_29.md decision 2, "10 re-register to a named surviving block".

LCL-0065 instead says "re-register: the strategy-helper carrier named in its block's row". That is not a resolvable carrier. Its old detector LTB-0066 is deleted; its accepted row points through test-strategy-context-entrances.R:109, which itself merges into test-strategy-authoring-ws16.R:93 [LTB-0530].

Correction: replace that text in the generator and generated CSV with "re-register: test-strategy-authoring-ws16.R:93 [LTB-0530], via the assertions transferred from test-strategy-context-entrances.R:109 [LTB-0085]". LDG-3296/3297 must still provide the assertion-level preservation argument for LCL-0065's full scope. This resolves the already accepted choice; it does not choose a different disposition.

10. Several advertised pin examples are verdict strings, not source cases.

Place: suite_review_29_codex.md section 4, especially lines 67-68 and 77; suite_disposition_29.md decisions 6-7.

"Pin example: d0:CAUGHT d1:CAUGHT" and "Pin example: d0 fails_parity TRUE d1 fails_parity TRUE" identify no workload or expected-value source. Three of the first accounting file's four missed faults have this defect. The actual case identifiers are already committed in o6/o6_cut18_results.csv and o3/fifo_mutations_debug0.csv. The accepted placements can stand, but a later reference writer must not mistake these verdict strings for pin cases.

Correction: append a source-case correction to the hand-off, preserving the historical review. Replace the verdict-only example fields with "Recorded detecting case(s): <case>; source: <record>" using these exact mappings (paths below are under dev/lean_core/parity/evidence/ldg3292/):

| Fault | Case(s) | Record |
| --- | --- | --- |
| cost_fees_presummed | R2\|repeated_fixed_order_sensitive | o6/o6_cut18_results.csv |
| cost_notional_reassociated | R2\|notional; R2\|chain_slice2; R2\|notional_before_fixed | o6/o6_cut18_results.csv |
| ordered_total_by_sum | random_conflict_free_1 | o3/fifo_mutations_debug0.csv, example_stream |
| risk_cap_order | R1\|max_weight_bits | o6/o6_cut18_results.csv |
| risk_steps_reversed | R1\|order_long_only_first_bad_price; R1\|order_max_weight_first_bad_price | o6/o6_cut18_results.csv |
| sizing_classed_column_taken | R4\|atomic_numeric; R4\|atomic_character; R4\|atomic_logical; R4\|zero_length_numeric; R4\|column_subset_dispatch | o6/o6_cut18_results.csv |
| sizing_field_before_shape | R4\|atomic_numeric; R4\|atomic_character; R4\|atomic_logical; R4\|zero_length_numeric | o6/o6_cut18_results.csv |
| sizing_requested_unchecked | R4\|requested_nan | o6/o6_cut18_results.csv |
| sizing_unavailable_on_plain_path | R4\|reason_unknown; R4\|unavailable_row_with_quantities | o6/o6_cut18_results.csv |
| state_reset_skipped | R5\|patch_full_with_reset | o6/o6_cut18_results.csv |
| targets_empty_helper_taken | R3\|helper_empty_axis | o6/o6_cut18_results.csv |
| targets_helper_attributes_kept | R3\|helper_in_order | o6/o6_cut18_results.csv |
| targets_helper_reorder_accepted | R3\|helper_in_order; R3\|helper_reordered | o6/o6_cut18_results.csv |

These are detecting-case addresses, not substitutes for LDG-3296's required expected-value extraction, digest and transformation provenance.

11. The accepted disposition requires an undocumented corrected-inventory input.

Place: dev/test_cut/dispose.R invocation header; suite_disposition_29.md opening; evidence/ldg3295/disposition.csv and disposition_draft.csv.

Running the committed generator with inventory.csv, both reviewer CSVs, the combined detector table, adjudication.csv and overrides.csv does not reproduce the accepted table. It produces 538 merges and 63 review moves. In particular test-sweep-parallel.R:303 becomes a merge into :135 instead of the accepted review move. Four additional reasons/bases differ. Overlaying the corrected scope_fns_entered, envelope_calls and worker_starts columns from inventory_trace_corrected.csv, keyed by file and line, reproduces both accepted CSVs exactly.

Why it matters: a later step can regenerate a different disposition while believing it followed the recorded rules. The accepted decisions themselves need no change.

Correction: add this exact input recipe to the disposition evidence: "For disposition generation, overlay inventory_trace_corrected.csv's scope_fns_entered, envelope_calls and worker_starts onto inventory.csv by (file, line), requiring unique and matching keys. Preserve every other column, including class, lines and seconds. Pass this derived inventory to dispose.R together with the combined run-1 detector table, both reviews, adjudication.csv and overrides.csv." Include an exact runnable command or small derivation step and require equality with the accepted outputs.

12. Two first-pass aggregation statements use the wrong unit.

Place: dev/test_cut/summary.R:91; evidence/ldg3294/README.md, first-pass Run 1 table and the following sole-detector sentence.

The first pass has 122 product runs, plus four controls and one value-binding run, for 127 total. The product table's parenthetical "127 runs" should identify 122 product runs. Also, block_by_fault.csv contains 23 faults with one unique detecting block: 22 product faults and control_wrong_store_path. summary.R prints 22 because it counts detection rows, not unique blocks across conditions; store_execute has the same sole block at two bounds and is excluded. The combined table's reported 21 unique single-block faults is correct.

Correction: count distinct (file, title) detector keys per fault across conditions. Replace the first-pass table label with "product, by run (122 product runs; 127 total fault runs)" and the following sentence with "523 blocks detect at least one fault. 23 faults (22 product and one control) are detected by exactly one unique block." Keep first-pass and combined results separately identified.

Acceptance reconciliation

| Ticket/item | Status | Evidence and qualification |
| --- | --- | --- |
| LDG-3294/1, registered fault set/sites/conditions | Not met | All 132 anchors reproduce on 126e4196; the set and aliases reproduce. "Recorded conditions and detector controls" is not met: finding 1. |
| LDG-3294/2, scope inventory/selection/conditions | Not met | "Before run 1, commit" is expressly excepted by accepted decision 9. "Include ... required helpers", "execute every inventoried block" and registered conditions have the separate defects in findings 1, 3 and 6. |
| LDG-3294/3, clean qualification/attribution/controls/isolation | Not met | "The clean selected suite passes before mutation" and "Mutation installation or harness failures never count" are not enforced; findings 1-5 and 8. Fresh-process, installed-build and neutral-directory execution are recorded and supported by the drivers. |
| LDG-3294/4, complete frozen baselines | Not met | The records are frozen before rewriting and their stated sums reproduce. "Complete maintained suite" and "supporting helpers" have omissions: findings 6-7. |
| LDG-3294/5, committed tables/times/census | Not met | All requested record types exist. Timing populations and snapshot sums reproduce. Scope/entry completeness and two first-pass aggregation claims need correction: findings 3, 6 and 12. |
| LDG-3294/6, one-off tools/size/no product or test change | Met | Tools are outside CI; no tests/, R/ or src/ changes in the reviewed diff. Current separate tool size recomputed as 1,355 lines. |
| LDG-3295/1, approved common Type 2 brief | Met | tickets.yml evidence records prior approval; the saved briefs and review records identify the common brief and c5472752 inputs. No contrary approval evidence found. |
| LDG-3295/2, two independent complete reviews | Met | Both tables cover the identical 1,369 inventory keys exactly once, with a permitted decision and reason; both findings files exist. Independence is attested in their records. |
| LDG-3295/3, rule/oracle/distinct behavior and governance dispositions | Met | Both tables populate protects, oracle and unique_behaviour for every keep/merge row; governance placements are explicit. I reconciled the records and checked targeted assertions, rather than replacing the accepted Type 2 judgments. Their accepted choices remain subject to the later assertion-level retirement proof. |
| LDG-3295/4, speed account/anchors/owners | Met | Accepted speed account distinguishes eliminated, shared and relocated work; pin successor, private reference, deferred dense repair and A0's continuing negative-proof owners are recorded. Finding 10 repairs the separate missed-fault source-case hand-off. |
| LDG-3295/5, accepted single disposition/disagreements/merge targets | Met | Maintainer accepted decisions 1-9 on 2026-11-30; all 1,369 blocks occur once, both reviewer choices are recorded, no unresolved conflict or dangling merge remains. Findings 9 and 11 repair downstream mapping/reproduction information. |
| LDG-3295/6, no tests/ or R/ change | Met | git diff 126e4196 2e54778b -- tests R src is empty. |

Checks found correct

- The committed classification totals are 542 fold_core, 414 fold_reaching and 413 other. They sum to 1,369; the completeness limitations are above. The recorded block lines are 35,715 and the directly named helper share is 2,176, summing to the frozen 37,891.
- Tracked test R source is 92,357 lines, test YAML is 5,062, and R/ is 66,661. The existing five-runner subtotal is 493. The fixture-byte record is 400,307; it is separate from source lines.
- The local timing records reconcile: fast 278.75 s, 647 blocks, 275.38 inside-block seconds; full 1,559.42 s, 1,369 blocks, 24,699 expectations. The 45 fast blocks above 2 s sum to 142.38 s. File totals and rankings agree. These are local measurements, not hosted acceptance times.
- Snapshot census sums are 564 mentions, 535 parsed call sites, 452 from_df sites, 27 seal sites, 952 observed from_df calls and 964 observed seals. The different builder populations and double-counting in inventory.snapshot_builds are disclosed.
- Re-anchoring reproduces faults.csv and sites.csv exactly. Corrected trace keys add 649 pairs and lose none. Replanning from the corrected trace reproduces selection.csv and --minus selection_added.csv exactly: 59 supplemental fault jobs, each adding 49 files. The selected file sets reconcile to the original plus added sets.
- Combined clean row counts 1,335/1,385/970/970/1,376 reproduce their file unions with the concatenated overlap. They are block rows, not unique suite-block counts: three conditions contain repeated clean rows from 49 overlapping files. This is consistent with the README's wording.
- Combined raw outcome arithmetic is 83/31/3 product faults detected/missed/unreached; by product run, 87/32/3. There are 542 detecting blocks, 61 error-sensitive, 3,377 detected failure rows, 1,439 wrong-signal rows and 31 unrelated rows. These statements describe the supplied classification; the qualification findings above prevent treating the arithmetic as complete retirement proof.
- The accepted table has 530 keep, 537 merge, 64 review and 238 delete. Their block lines are 34,246/24,235/5,041/11,519 and fast local seconds 118.54/102.33/50.78/26.62. Reviewers agree on 731 decisions. Every merge directly resolves to keep/review, and every currently credited product/value fault has a structurally surviving detector, counting transferred merge assertions. This is set reconciliation, not run-2 proof.
- Claims reconcile as 242 with a keep/review detector, 112 with merged detectors and 75 losing all registered detectors. The 75-row list reproduces: ten re-registrations, 64 retirements and one suspension. Finding 9 concerns one unresolved address, not these totals. Every combined missed/unreached product fault has a placement in the accepted section-4 map; finding 10 repairs source-case identification without changing placement.

No suite or fault run was rerun, no ledgr source tree was loaded as a package, and no tracked file was edited. R work consisted of CSV reconciliation, static anchor generation and small synthetic tool/reporter probes. One static re-anchoring invocation used the repository script directly rather than an output-folder wrapper; it wrote only to this review's output folder. All other R invocations used scripts there. The findings concern implementation and evidence under the accepted brief; no new design decision requiring NEEDS_TYPE_2 was identified.
