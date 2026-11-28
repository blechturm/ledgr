Verdict: **NEEDS_TYPE_2** for R081 as written; other blocking corrections are also required.

Mode: **Type 1**. Independent review of LDG-3286, Cut 28 workstream 48. I wrote none of the reviewed material.

Reviewed tree: C:/Users/maxth/ledgr-wt/supp-review, detached at adbf6f561d77fb9e10ea5d32924d9fd64180bf19. Date: 2026-11-28. No tracked file was edited. The final git status was clean. Probes and their outputs are under C:/Users/maxth/ledgr-wt/supp-review-out.

The supplement is reproducible, but it is not ready for approval. The principal gaps are missing replacement witnesses assigned by the final plan, rows still addressing a context closure that the maintainer moved to a package function, and several unreconciled seam corrections. R180's proposed resolver demonstrably changes an existing oracle; an existing resolver option provides a small mechanical correction. R081 instead promotes the refusal census above an accepted semantic rule. That disposition needs Type 2 reconciliation if it is retained.

The seam seed v2 is a draft under its own review. Findings against its row outlines below are conditional reconciliation requirements, not a claim that the draft is already accepted. Several also follow independently from the approved fixtures and witnesses.

**F1 — Blocking: the final plan's CW-10 witnesses have no supplement rows.**

Rows: missing rows after R228; related R018, R198-R201, R222-R225.

LDG-3285/dispositions.csv explicitly assigns two replacements to an LDG-3286 supplement row:

- read_fast_path: direct calls of $.ledgr_pulse_context with NA, empty, length-two and non-character names, against independent expected outcomes;
- state_view_fast: class(ctx$state) on the shared-view path, retaining the list class.

Neither replacement appears in new_rows.csv, inventory.csv, new_rows_blocks.csv or census_dispositions.csv. R018's forbidden-source-string checks do not check these outcomes. Existing state-view tests check reads, refusals and immutability, not the exact shared-view class vector. Normal dollar syntax cannot supply the invalid-name population.

These registered faults lose their comparator detectors at the switch, and their gate tables do not detect them. A source/caller census over today's tests cannot discover a missing future replacement block.

Fix: add individually identified rows for both CW-10 replacements, with the independent expected outcomes, exact class vector, and the corresponding product mutations. Make their final demonstrations named Cut 28 gates. Reconcile the complete dispositions.csv replacement-witness column with inventory rows and the LDG-3292 proofs. This is a completeness correction, not permission to retire the faults.

**F2 — Blocking: the context-builder decision was not propagated to its other detectors.**

Rows: R009, R018, R036, R077, R140; also re-anchor the context mutations of R107/R108.

The final name map maps lean_fold_envelope_plain/lean_context to the top-level ledgr_pulse_context_build. amendment_ws48(2) requires the envelope and the rebuilt constructor to call that one function. Nevertheless:

- R009 and R140 specify S2 wraps of ledgr_fold_envelope_plain/context;
- R018 scans that closure;
- R036 and R077 still place their anchors in lean_context. R077's reconciliation even confirms the nonexistent /context destination.

The corrected direct-context rows R035/R107 and new R222-R225 use the maintainer's decision correctly. The other rows have not followed it. They cannot be applied through the final map as written. Keeping a second builder closure solely to satisfy them would defeat the decision.

Fix: retarget observation/injection to the actual package builder, using an S1 mock where appropriate. Re-express source anchors at the builder or its envelope call, according to which side owns the property. Preserve the valuation-stage fault, the isolation controls, the prepared-lookup counts and the indexed seed read. Update the seam seed's affected points too; its draft also predates this move.

**F3 — Blocking: R180's default package resolver changes a frozen fixture result.**

Rows: R180; dependent affordability blocks in test-availability-economics.R.

The row requires identical pin plans before admitting the resolver swap. That condition is false for the existing call at line 341: price 5e-9, quantity 1, cash 0. The original helper produces one fill and expected_final_cash -5e-9. The proposed ledgr_cost_resolver_from_model(ledgr_cost_zero()) produces no fill and expected_final_cash 0. The default eight-digit rounding changes the boundary being tested.

This proof does not need Cut 28. resolver_probe.R reproduced it on the installed pin. Do not let the final gate first discover a known failed precondition, or change the price/cash oracle to accommodate it.

Fix: use the existing package resolver with price_round_digits = 16L and record the identity proof. My probe compared all five availability_plan calls in this file under that option: all five plans were identical to the original helper's plans. Keep the final merged-resolver demonstration as a Cut 28 gate. No design change is needed for this demonstrated correction. If a different resolution changes the fixture or oracle, return it to the maintainer as the row requires.

**F4 — Blocking, NEEDS_TYPE_2 as written: R081 reverses LR-18 without accepted authority.**

Rows: R081; related refusal-census entries for ledgr_fill_event_payload and ledgr_fill_input_check, and R150's final census.

The supplemented row says that both payload/input refusals remain production checks and that "LR-18's debug placement is not taken by Cut 28." Its justification says the final refusal census decides placement.

LR-18 expressly places duplicate fill-payload input/epoch checks on ledgr-owned values in debug. Its cited source addresses include R/backtest-runner.R:98,114: the input check and prepared epoch check in this same function. The previously approved R081 uses that authority. Pulse-plumbing Section 4's Publication and append row gives the same direction. The final census instead labels these functions unchanged, and derives production_unchanged from that classification. It supplies no accepted override of LR-18. amendment_ws48 does not contain one.

The classification is evidence to verify, not authority to reverse an accepted semantic disposition. Reading the current body proves what the pin does; it does not settle the switched production/debug boundary.

Fix: reconcile this conflict explicitly. A conforming correction can restore LR-18, correct the switch/refusal lists and retain the approved debug witnesses, distinguishing any independently contracted economic guard. If the proposal is to retain these duplicate production checks instead, obtain a Type 2 disposition and maintainer acceptance, then update the ledger and row together. I do not choose that design in a Type 1 review.

**F5 — Blocking: R132's one-step-fill predicate rejects the clean kernel.**

Rows: R132; reconcile/demonstrate.csv.

The row requires exactly one mark in every kernel invocation, and says the general kernel also runs after a served simple block in debug. For the unchanged starting book, the simple kernel declines before its scan. kernel_probe.R confirmed simple = NULL and a general result in both debug modes. The simple invocation therefore has zero steps, correctly.

The draft seam seed v2 Section 6 corrects this explicitly, but the correction did not reach inventory.csv. The discarded-step witness also needs the seed's mutation-before-instrumentation rule and declared two-anchor handling; a probe-build refusal must not stand in for detecting the extra executed step.

Fix: retain the starting book and capacities. Record entry, return kind and marks separately; require at least one non-NULL result, one step in each result-returning invocation, and zero in each declining invocation for this fixture. Instrument both declared step copies in the discarded-step mutant. Keep both exact opening-value checks and require the opening predicate itself to reject both executed mutants. This is a representation correction, not an oracle relaxation.

**F6 — Blocking: other seam corrections are absent from the inventory that Cut 28 applies.**

Rows: R020, R025, R040, R087, R113, R162, R198.

The current row text still carries earlier outlines:

| Row | Missing requirement and consequence |
| --- | --- |
| R020 | Require two capture acceptances and exactly one terminal DISPOSITION delivery, belonging to the successful sibling, correlated by run ID. Merely requiring no delivery for the failed candidate also permits zero deliveries for everyone. |
| R025 | Keep the strategy/P2 phase flag and positive certification/expansion counts. The row's ordering/count outline omits the old flag assertion; certification before the strategy could satisfy it. |
| R040 | Its original strategy buys BBB once and then holds. P3 computes next_col only for actionable work. There is one reached projection, not three. Keep that run and add the separately identified increasing-target companion from seed v2, with its reason and approval. |
| R087 b | Its all-hold fixture never calls the planner. There is no last returned batch to inspect. Keep the order fixture and add the separately identified first-pulse-buy companion for the three batch/fill/rejection lists. |
| R113 | Carry the v2 population/reach assertions and the empty-actionable planner control, alongside the actionable-set mark. A zero planner count alone cannot prove the planner observation binds. |
| R162 | Retain ws4a_buffers' actual handler buffers and durable ledger population at entry/error, and the actual row-one handler-write control. The row lists lean records only. A premature handler write can leave those records unchanged. Add the fl/nf control beside the existing publication-first control, not in its place. |
| R198 | Carry the current helper interface, including named boundary observation callbacks needed for the R162 snapshots, rather than freezing the old seed outline. |

The fixture reach facts are visible in the existing tests and loop.R:808-825; R162's original buffer predicate is at test-ws4a-carrier.R:2588-2649. They do not depend on accepting a new semantic direction.

Fix: reconcile the rows with the final accepted seam design before approval, retaining the additions and their stated reasons. The companion setups need inventory coverage and maintainer approval as seed v2 expressly requires. Do not replace the original fixtures or reduce expected counts silently. Keep all final installed-code demonstrations as named Cut 28 gates.

**F7 — Blocking: R199 replaces assertion evidence with call evidence.**

Rows: R199; related CW-11 disposition.

supplement.R settles point 3 with a pass-through mock of ledgr_carrier_plan, called in debug and not in production. That observes whether a function was called. Deleting the assertions inside that function leaves the proposed observation passing.

Seed v2 Section 8.6 point 3 requires an input refused with the retained class in debug and accepted by the production branch. A direct call of an always-validating checker is not by itself that enclosing production/debug boundary either. CW-11 separately requires the unreachable-in-production negative control to survive relocation.

Fix: have LDG-3285 name the retained class-(a) site and the malformed input; record the enclosing call, exact refusal and normal production result in R199. Keep the pass-through count as additional evidence if useful. Explicitly map CW-11 to its re-sited fault/proof. This remains a Cut 28 gate on the installed debug mechanism.

**F8 — Blocking: R172 is marked settled, but its disposition and authority remain inconsistent.**

Rows: R172; supplement.R and README.

reconcile.csv proposes a,c and asks for approval of the caller-scan retirement. supplement.R copies the target, appends the exact S9 counts and a replacement stage-ownership check, clears the question, and calls the matter settled by the seam review. It never sets handling: the merged row remains a, despite its target still saying the caller-scan half retires (c).

The target now contains both retirement and replacement descriptions. Seed v2 explicitly says the control approval and caller-scan retirement remain with the maintainer through LDG-3286. amendment_ws48(3) assigns stop claims to R172 but does not record that separate disposition. A review recommendation is not acceptance of a semantic retirement.

Fix: write one final disposition, preserve the exact (2,2,2)/(2,2,4) counts and separate duplicate-row control, and state the ownership-check replacement precisely. Apply the agreed handling as well as the target. Keep any required semantic approval pending until the maintainer gives it; do not describe S9 alone as settling it. The general condition that seam rows await acceptance should also remain explicit here.

**F9 — Blocking: R226 does not explicitly preserve both CW-8 input populations.**

Rows: R226; LDG-3285/dispositions.csv witness_checkpoint_control and witness_checkpoint_null.

CW-8 requires ledgr_run and ledgr_sweep to refuse a present checkpoint_every key with value 10000 and with value NULL, with a classed condition before any fold. R226 specifies one case per key/entry and a silent-drop mutation, but no NULL-key case or positive proof that refusal precedes fold entry. The distinction matters: checking !is.null(control$checkpoint_every) can pass ordinary retired-key tests while silently accepting the NULL key.

Fix: enumerate both values at both public entries, assert the class and key, and prove the fold was not entered. Register the mutation that tests the value instead of key presence. Other retired keys and the stored-config/current-identity refusal remain separate cases. The selected subclass is an implementation detail consistent with the classed-refusal requirement; it is not evidence that these missing cases were exercised.

**F10 — Blocking: the corrected R004/R005 fixture remap has not been demonstrated or named as a gate.**

Rows: R004, R005; shared fixture of R006.

The reconciliation correctly notices that the old remap calls the now-deleted ledgr_fold_diagnostic_rows. Its replacement is a literal typed block, required to be identical to the pin on four fixture calls. demonstrate.csv says this is demonstrable now and that nothing was run. The committed old demonstration proves the earlier builder, not this correction. R004/R005's new targets contain no individually named Cut 28 gate. R006's new gate concerns post-release drain behavior, not the fixture identity proof.

Fix: supply the literal builder and rerun the four-call identity comparison on the pin now, then record it against all three users. Keep R006's separate release/drain gate. The necessary constructor and fixtures already exist; no switched API is needed for this identity check.

**F11 — Optional: make R205's identity probe fail when its comparison fails.**

Rows: R205.

The positive rerun reproduces both committed CSVs byte for byte: seven substrates equal apart from environment identity, matching duplicate-refusal classes, five transposition-sensitive fixtures, and loss of the duplicate refusal under the second mutation. These observations support the remap.

However, identity_probe.R prints/writes outcomes without asserting them. My negative-control copy set observed = FALSE on present cells: all seven comparisons became DIFFERENT, yet the script exited zero. Both witness-difference counts then became seven, so those counts alone would also look reassuring on an already-broken baseline. The named risk_fold fixture also catches and reports a missing-strategy error after its constructor call; its substrate is captured, but the fixture invocation itself does not complete.

Fix: assert the expected capture count, successful intended setup, every positive equality, duplicate-class equality, and each mutation's specific expected rejection. Supply the risk fixture's required strategy. Treat DIFFERENT as failure even though the current recorded positive evidence is correct.

**F12 — Optional: report R217's production mode as a skip, not an empty success.**

Rows: R217.

The proposed whole-block if (.ledgr_debug) executes no expectations with debug off. That is an intentional debug-only witness under its c authority, but a successful empty block is misleading. R218 already uses an explicit skip with a reason.

Fix: use an explicit production-mode skip and retain the unchanged debug refusal and accepting-control expectations. The existing accepting control calls ledgr_lot_apply on hand-built duplicate input and expects acceptance; it is not a second refusal oracle, as R217's asserts field currently suggests. My small kernel probe confirmed that control returns in both modes.

Checks that passed and their limits

- supplement.R reproduced inventory.csv and new_rows_blocks.csv byte for byte. It preserves the 197 IDs and appends R198-R228. This proves deterministic application of its instructions, not the correctness of those instructions; F8 is an example.
- registry_rewrites.R reproduced both registry CSVs byte for byte: 62 rewrites in 18 entries, 78 fields kept, 10 entries kept whole, one retirement, 71 affected entries. No currently classified c entry lacked a disposition.
- I applied the exact registry rewrites to a scratch claims.yml, retired LCL-0276, and removed the planned registered blocks LTB-0278 and LTB-0516 from static preflight. The actual ledgr_test_claims_read implementation accepted all 426 remaining claims: resolved detecting blocks and matching profiles. LCL-0054 stays fast with LTB-0026 only; LCL-0506 drops LTB-0516. New companion setups must preserve those profiles. I did not claim future execution-status checks had run.
- build_new.R reproduced new_rows.csv and census_dispositions.csv byte for byte.
- census3286.R reproduced census.csv byte for byte: 1,989 parsed units, 419 hits, 184 rowed, 131 not rowed, 104 covered through a helper. Its four helper-propagation passes already reached a fixed point on this tree; an additional convergence pass changed zero units.
- gap_census.R reproduced gap_census.csv byte for byte: 112 hits, including 31 direct private-runner blocks, seven direct frame-substrate units, three lot-applied units and 17 direct spec-field units. It closes the four stated lexical gaps, not the final-plan replacement obligations in F1.
- Parsing test blocks and helper bodies, preserving direct versus inherited hits, and reading no-change decisions is a sound starting method. It is not a completeness proof: it omits plan=change as a general subject family, recognizes some functions only in call spelling, and ignores non-function top-level scan constants. My independent broader parse found, for example, the unlisted direct detector LTB-0015, which captures ledgr_execution_spec in original and calls the alias; LTB-0021, which compares the changed fills reader across its chunk boundary; and LTB-0485's source occurrence check on changed ledgr_run_store_fetch. These appear to need explicit no-change decisions, not weakened tests. The known shared scan constants are addressed by R131/R135/R150/R215, but must be checked separately from the helper census. F1 is the demonstrated substantive completeness failure.
- R214 reran as DEMONSTRATED (no witness run). Its candidate block passed; the smoke guard reported one envelope entry and 120 ledger rows, 91 equity rows and 120 fills identical to the pin. The inlined tolerance is the deleted helper's formula; I do not describe this run as a mutation rejection.
- amendment_ws48's context-builder and whole-R043 retirement decisions are accurately recorded in their direct decision rows. R043/LCL-0276 retirement matches the amendment. R168 is correctly left open, and remains a switch blocker pending the maintainer's R9 choice. I did not resolve that design question.

New-row audit

I read all 31 new rows, their five block/detector/witness fields, the merged overrides, both supplied remaps, and relevant source/authorities. The final-code gates have real dependencies, with the defects above:

| Rows | Review result |
| --- | --- |
| R198 | Valid need for probe infrastructure; current interface must follow the accepted seed, F6. |
| R199 | Debug observation is required, but the selected proof is weaker than the stated assertion claim, F7. |
| R200 | Default before library(ledgr) agrees with seed 8.5; installed flag/check-entry proof remains gated. |
| R201 | Reading unique function definitions from R/ is a mechanical successor of the scratch helper; final source layout is gated. |
| R202 | Test-side preparation through the one production preparation function can preserve configs. Its final helper must avoid introducing a second product preparation route. |
| R203-R204 | Runner call remaps preserve configs conditionally; raw-bar, tamper and coverage refusal classes must be verified on the switched preparer. They are not authority to change those classes. |
| R205 | Fixture representation supported by the rerun; probe robustness issue F11. |
| R206-R210, R212 | Adding the same config's prepared substrate is mechanical if restart/opening/seed oracles stay. Their final caller/preparer contract is a real gate. |
| R211 | Same conditional remap. LTB-0564 actually counts ledgr_diagnostic_decision_order_bad during later reader calls, after runner setup; the row's speculation about counting preparation validations is inaccurate. Preserve that reader oracle. |
| R213 | Authorized packet retirement under decision 9/A H5; missing close and observed cells retained on the same plane/fixture; registry follows it. |
| R214 | Mechanical formula inline; demonstrated as reported, without a witness run. |
| R215 | Necessary extension of the shared kernel set and arithmetic injection target; final merged names are a real gate. |
| R216 | Correct six production and three debug-only cases against fifo.R and addendum rule 8. |
| R217 | Debug-only duplicate refusal has authority; empty production success and inaccurate claim wording, F12. |
| R218 | Applied-row internal check's debug placement is supported by pulse-plumbing Section 4; explicit skip is appropriate. |
| R219 | Authorized digest change only; preserve all other pins. Explaining the different old TTR digest is still an explicit gate, not a license to replace unexplained drift. |
| R220 | Adding the promoted preparation helpers to the dependency-replacement list follows A H1; final fingerprint membership is gated. |
| R221 | Removing the retired mode column preserves the malformed-status fixture's purpose and exact status refusal. |
| R222-R225 | Direct builder remaps follow amendment_ws48(2), preserve availability/projection/alias/empty-axis inputs; final implementation is gated. F2 covers other callers missed by that decision's propagation. |
| R226 | Authorized new refusal family; explicit CW-8 populations missing, F9. |
| R227 | Authorized exact fold-versus-reader leg-fee witness; final reader change and a discriminating fee fixture remain gated. |
| R228 | Authorized Q3 setup refusal and mixed-invalid-input precedence witness; final compilation change remains gated. |

There are indeed 29 new rows other than R205/R214. Their required proofs on the installed package depend on Cut 28's moved/merged bodies, debug mechanism, preparation contract, removals, schema or fingerprint. That does not mean every preparatory probe is impossible today. In particular, it does not excuse the available identity proofs of F3/F10 or replace the missing CW-10 rows with a general future gate.

Sample record

Confirmed reconciliation rows sampled against source and plan: R001, R019, R028, R029, R052, R060, R066, R072, R077, R091 (10). I additionally read the R073 source and its preparer mapping. R077 needs F2's update despite being confirmed.

Corrected/decision rows sampled: R004, R020, R025, R026, R040, R041, R043, R081, R087, R113, R131, R132, R135, R143, R150, R162, R180 (17), plus the R035/R107 decisions and R172 override. This includes every specifically requested row. R026's retained ordered field oracle, R043's authorized retirement, R131's extended indexing scan, R135's whole-kernel loop scan and R150's deleted-writer/comparator allowances are properly directed, subject to final demonstrations. R162 and R180 do not currently preserve their approved oracle as written.

No-change units read as blocks/helpers, identified by the zero-based index printed by inspect.py sample and by their stable names (18):

| Unit | File / block or helper |
| --- | --- |
| 0 | helper-availability-v0-2-0-1-witnesses.R / availability_v201_run_case |
| 1 | helper-rng-isolation.R / ledgr_rng_tracer_sites |
| 5 | test-accounting-core-consolidation.R / LTB-0022 depth-scaling detector (read only; not timed) |
| 11 | test-availability-schema.R / current schema retains normalized availability tables |
| 12 | test-config.R / canonicalization is stable across key ordering |
| 22 | test-durable-run-preparation-memory.R / LTB-0155 |
| 24 | test-execution-spec.R / execution specs validate before fold entry |
| 28 | test-feature-adapters.R / engine version binds the adapters |
| 30 | test-feature-engine-census.R / reader-only change leaves version and precompute valid |
| 33 | test-feature-inspection.R / LTB-0549 |
| 41 | test-history-integrated-proof.R / LTB-0412 |
| 60 | test-one-execution-path.R / LTB-0528 |
| 78 | test-schema.R / LTB-0040 |
| 102 | test-strategy-contracts.R / basic PulseContext validation |
| 116 | test-ws4a-carrier.R / V-book |
| 120 | test-ws4a-carrier.R / D15 |
| 238 | test-corporate-action-cash.R / LTB-0035, plan-owned start_idx |
| 288 | test-strategy-schedule.R / LTB-0502, compiler/persisted counts |

Their stated no-change reasons hold at the stated boundaries. In particular, direct validator refusals stay direct; schema-symbol reads follow the new constant; D15's prefix scan includes the moved lot kernels; compiler counts and the corporate-action plan's start_idx are not removed fold-spec fields. Source-dependent no-change decisions still fail if the switched product violates those retained contracts; they do not authorize test edits. I also inspected the unmarked schema fixture, format-binding count, context entrance helper uses, new-row call sites, and ws4a_buffers.

Vacuity assessment: F1 loses maintained detectors entirely; F6 identifies missing reached/positive populations and a lost actual-buffer oracle; F7 can pass after assertion deletion; F12 permits an intentional empty production success. The current suite's checkout-only early returns remain conditional source checks, not evidence from an installed-package run. The final gate must show each required witness failing on its intended predicate, rather than on a missing binding, probe-build refusal or unrelated error.

Commands and probes

Every R command used C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe, one literal script per invocation. Pin-loading processes ran sequentially. No timing run, full suite, full gate or R CMD check was run.

Read-only inspection used git -C C:/Users/maxth/ledgr-wt/supp-review status --short and rev-parse HEAD; rg/rg --files; and Get-Content with Select-Object over the files cited above. inspect.py, written under the output directory, printed selected CSV fields and original source blocks and copied the evidence inputs to the output tree. Its setup, new, rec, inv, units, sample, rowblocks, blocks, extra, compare and negative operations were used. Broader grep candidates were read before becoming findings; lexical hit counts were not treated as affected-test counts.

Reproduction commands (the ampersand is PowerShell invocation syntax):

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/copy/dev/lean_core/parity/evidence/ldg3286/supplement.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/copy/dev/lean_core/parity/evidence/ldg3286/registry_rewrites.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/copy/dev/lean_core/parity/evidence/ldg3286/new/build_new.R' 'C:/Users/maxth/ledgr-wt/supp-review-out/copy/dev/lean_core/parity/evidence/ldg3286'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/census3286.R' '--tree=C:/Users/maxth/ledgr-wt/supp-review' '--evidence=C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence' '--out=C:/Users/maxth/ledgr-wt/supp-review-out/copy/dev/lean_core/parity/evidence/ldg3286'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/new/gap_census.R' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/census3286.R' 'C:/Users/maxth/ledgr-wt/supp-review' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence' 'C:/Users/maxth/ledgr-wt/supp-review-out/gap'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rows/R205/identity_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review' 'C:/Users/maxth/ledgr-wt/pin-src-7f65733f' 'C:/Users/maxth/ledgr-wt/supp-review-out/rows/R205'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/remap_demo.R' '--pin=C:/Users/maxth/ledgr-wt/pin-src-7f65733f' '--row=C:/Users/maxth/ledgr-wt/supp-review-out/rows/R214' '--out=C:/Users/maxth/ledgr-wt/supp-review-out/demo' '--lean=C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core'
```

The R214 row was copied first, with helper-candidate.R beside the row directories. R205 ran before R214; the later negative control ran after R214 completed.

Additional small scripts, each invoked by that same absolute Rscript path:

- C:/Users/maxth/ledgr-wt/supp-review-out/registry_probe.R: apply registry fragments, remove planned registered blocks from static preflight, call the real claims reader; writes rewritten_claims.yml and registry_probe.csv.
- C:/Users/maxth/ledgr-wt/supp-review-out/kernel_probe.R: R132's unchanged book against simple/general kernels in both modes; R217 accepting control. An initial namespace-lookup setup error was corrected before the reported run.
- C:/Users/maxth/ledgr-wt/supp-review-out/resolver_probe.R: installed pin library C:/Users/maxth/ledgr-wt/pin-lib-7f65733f; the failed default resolver comparison and five-call 16L alternative; writes resolver_probe.rds and resolver_alternative.csv. An exploratory Inf precision option failed with coercion warnings and was rejected; it is not the proposed fix.
- C:/Users/maxth/ledgr-wt/supp-review-out/extra_census.R: independent top-level parsed-source scan over all non-unchanged plan functions and mapped lean names; writes extra_census.csv. This is an overinclusive cross-check, not another claimed completeness proof.
- C:/Users/maxth/ledgr-wt/supp-review-out/closure_probe.R: rerun the census and continue helper propagation to convergence; writes closure/all_units.csv.
- C:/Users/maxth/ledgr-wt/supp-review-out/rows/R205_negative/identity_probe.R, with arguments C:/Users/maxth/ledgr-wt/supp-review, C:/Users/maxth/ledgr-wt/pin-src-7f65733f, C:/Users/maxth/ledgr-wt/supp-review-out/rows/R205_negative: deliberate observed-plane corruption, seven failed equalities and exit zero.

The first gap-census attempt failed because its scratch output directory did not yet exist; it was created under the output root and the rerun above succeeded. Final Python byte comparisons confirmed all eight regenerated supplement/new/census/registry CSVs and the separately rerun gap CSV match, and both positive R205 identity CSVs match.
