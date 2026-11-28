Verdict: **CHANGES_REQUIRED**.

Mode: **Type 1 focused re-review 1**, LDG-3286, Cut 28 workstream 48. Independent session; I wrote none of the reviewed inventory or corrections.

Reviewed commit: `dcba50b90e3f7001680f087a5d352a75c41b3426`, 2026-11-28. Repository: `C:/Users/maxth/ledgr-wt/supp-review`. Outputs: `C:/Users/maxth/ledgr-wt/supp-review-out/rereview1`. No tracked file was edited. Git status remained clean.

The round-1 inventory corrections answer F1-F3 and F5-F12. F4 restores R081's accepted disposition, but its placement enforcement is still wrong and incomplete. N1 and N2 below block approval. They can be corrected under the existing LR-13/LR-17/LR-18 authorities; no new design decision is needed. Retaining the contrary production/debug placements would require Type 2 review.

I read the first review first, then the three requested README records, the correction rows, their merged results, the relevant source blocks, amendment_ws48 (1)-(6), accepted seam seed v3, and pulse-plumbing Section 4. I treated the merged inventory as operative. Earlier questions in input CSVs do not override the later maintainer decisions applied by supplement.R.

| Finding | Result | Evidence |
| --- | --- | --- |
| F1 | resolved | R229 records the expressly authorized harness-only retirement; R230 retains the exact shared-view class witness, including a run's ctx$state. The preparatory CW-10 probe passes and distinguishes both original faults. |
| F2 | resolved | R009/R018/R036/R077/R107-R109/R140 address the package builder or its P2 call, preserving the fault stage, projection isolation, preparation counts and indexed reads. Final signature/installed-code proofs remain gates. |
| F3 | resolved | R180 uses price_round_digits = 16L. My rerun gives five identical plans; the default-eight-digit control differs only on the 5e-9 case. |
| F4 | not resolved | R081 is restored correctly, but the settlement call is misclassified and two stated call placements are never checked; see N1/N2. |
| F5 | resolved | R132 distinguishes declining and result-returning invocations, retains both exact opening-value assertions and requires executed detection of both mutants, including two instrumented discarded-step anchors. |
| F6 | resolved | The seven requested rows carry the accepted seam corrections; R089 also carries the actual-buffer window. R040/R087 companions and R162's additional control have explicit amendment_ws48 (6) approval. |
| F7 | resolved | R199 names the guarded malformed-plan refusal, exact class and production return; the count is additional evidence. CW-11 has an explicit re-sited control. The preparatory guard probe passes. |
| F8 | resolved | R172 now has handling a,c, one operative disposition, exact (2,2,2)/(2,2,4) counts, the separate four-row control, and explicit maintainer approval for the ownership-check replacement. |
| F9 | resolved | R226 enumerates both checkpoint_every values at both entries, class/key assertions, zero fold entries, and the key-presence mutation. Final execution remains a Cut 28 gate. |
| F10 | resolved | R004-R006 use the supplied literal builder. All four identities and column-name comparisons pass; the storage-type control is rejected. R006 separately retains its release/drain gate. |
| F11 | resolved | R205 completes all seven fixtures and asserts positive equality, duplicate class and specific mutation results. Negative mode exits 1 with all seven baselines DIFFERENT. |
| F12 | resolved | R217 explicitly skips production mode, retains the debug refusal and accepting control, and corrects the accepting-control description. |

New findings

**N1 — Blocking: the settlement placement confuses an assertion with the state-installing call.**

Rows: R081's F4 correction and R232; related R133 and LDG-3285 call_placements.csv.

call_placements.csv marks `ledgr_fold_envelope_plain/settle -> ledgr_carrier_settlement_install` debug, with site ID `R/fold-engine.R::ledgr_carrier_settlement_install#1`. switch_check.R:123-126 converts that refusal-site ID into a callee and rejects every production call of the installer.

LR-18 moves the installer's *shape assertion* to debug. It does not move installation. R/fold-engine.R:229-251 also coerces positions, updates position facts, and installs cash, positions and the lot book. The candidate settle closure calls it in production at loop.R:543. R232 correctly describes that production call and even demonstrates the intended internal guard. Thus the new checker rejects the implementation R232 requires. Guarding the whole call instead would lose settlement effects with debug off.

My `placement_control.R` extracts the exact checker function without running the full gate. A function with an internal debug shape assertion and a production installation call is rejected. A separate execution of the installed pin's installer shows the consequence: a whole-call debug guard leaves cash/positions at 10/0; the production call installs 25/2 and the new lot state.

Fix the call row to distinguish the production call from the debug assertion. The replacement CSV row can be:

```csv
ledgr_fold_envelope_plain/settle (lean),ledgr_carrier_settlement_install,,production,"LR-18: settlement installation stays in production; only the shape assertion R/fold-engine.R::ledgr_carrier_settlement_install#1 runs in debug"
```

Keep that refusal-site's debug_only census disposition, and check its placement *inside its owner*. Keep the production assignments and coercion. Tighten R232's after-block instruction to: "Keep all three existing settlement position-source entries; wrap only the shape assertion in debug. Any additional representation change needs separate authority." Its existing probe already demonstrates this correction. An assertion moving into a debug branch is not a reason to delete a production coercion/source entry.

Regenerate placement evidence after reconciling the plan. The committed placement_check.csv still says unchanged for the payload and settlement functions at five cited addresses; a rerun against this commit says change at those five addresses. If this is intended as historical evidence, label it with its earlier input revision instead of presenting it as current plan output.

**N2 — Blocking: the call-placement driver omits two listed placements and the table does not cover every internal construction.**

Rows: R081, R150/R161, R171, R218 and R232; LDG-3285 call_placements.csv and switch_check.R:101-126.

The driver selects only debug rows with nonempty site_ids. Consequently it checks exactly two callees: ledgr_fill_input_check and ledgr_carrier_settlement_install. The prepared-epoch row and the fold-equity carrier row have blank site_ids, so neither is checked. The CSV's callee column is not used to select calls.

The isolated control produces these results for an unguarded call:

| Callee | Raw call predicate rejects | Actual driver selects and rejects |
| --- | --- | --- |
| ledgr_fill_input_check | yes | yes |
| ledgr_assert_whole_second_utc | yes | no |
| ledgr_carrier_new | yes | no |
| ledgr_carrier_settlement_install | yes | yes, incorrectly for the whole call (N1) |

For a call inside `if (.ledgr_debug)`, the raw predicate accepts all four. This proves the traversal can distinguish the small direct-call controls, but its driver does not enforce all four advertised rows. I did not run the full switch gate or claim an installed switched build was checked.

There is also a coverage gap beyond the blank IDs. The changed payload still constructs both empty and populated publication groups through ledgr_carrier_new (backtest-runner.R:108 and :137). That unchanged validator performs the internal group assertions; pulse-plumbing Section 4 explicitly makes internal publication assertions debug-only. Neither call appears in call_placements.csv. The table also omits the promoted lot kernel's debug-only calls to unchanged ledgr_lot_applied and ledgr_lot_book_validate (fifo.R:579-585). Those placements are represented in the candidate and R218, but the table/checker does not protect them. A source-address list is not a call-boundary classification: placement_check.csv covers the cited starting addresses, not all the checks reached from those constructors.

Fix: make each placement identify its exact caller/closure, callee or assertion, group where applicable, and whether it governs a call or an internal assertion. Iterate over *all* placement rows, independently of refusal-site IDs. Require the expected site to exist, enforce the specified branch at that site, and preserve the production result construction. Add the payload's two publication validations and the kernel's applied/book checks. Retain production validation at external/import boundaries and direct validator tests.

Do not simply scan every call to ledgr_assert_whole_second_utc or ledgr_carrier_new globally: these shared functions have legitimate production callers. Add controls for each specified owner, including an absent site, an unguarded site, and an unrelated debug assertion with the same class/message. The last control prevents the current global class/message matching from standing in for the named site's placement.

**N3 — Optional: the mechanical census rule does not implement its advertised helper safeguards.**

Row IDs: none directly; the 451 Rule RC units in census_round1_dispositions.csv.

census_round1.R:281-304 propagates retired-control flags through helpers, but not shape/hash flags or subject-specific scan/mock use. The helper branch also omits the shape/hash exclusions entirely. An inherited subject is automatically treated as plain use. This does not establish the README's condition that the unit *with its helpers* makes no relevant shape/hash/scan assertion.

I ran the actual scanner on a two-unit parse-only control under `census_control_tree`: a helper constructs an experiment and asserts the exact number of printed lines; its block calls the helper. The scanner labels both rc_rule_plain_use[_helper], although removal of the Mode line affects that oracle. See census_control_output/census_round1.csv. No synthetic test or experiment was executed.

Fix: propagate the relevant disqualifying flags through the same helper/constant graph and apply them to helper triage too; route such units to read. Also derive the RC-only whitelist from the complete edit set: ledgr_output_handler has LR-15 append-validation changes as well as retired-control edits, so its current "changes only by removing retired controls" reason is too broad. Recheck the affected decisions and record their actual unchanged-oracle reasons.

I found no wrong committed no_change decision from this issue in the samples below. It is optional for this correction round, but the rule should not be described as a general completeness proof.

Census round 2 and the new rows

The added enumeration addresses all three first-review omissions: change-family subjects, symbol/value/string/binding spellings, and top-level constants. It separates direct and inherited hits and records 711 unique new-unit keys, with exactly one disposition each: 619 no_change, 86 covered, six new_row. The disposition keys exactly equal the scanner's new-unit keys. N3 limits the strength of its mechanical triage; enumeration alone also cannot discover a future replacement obligation such as the original F1.

I read all 21 hit-bearing scan constants in test-ws4a-carrier.R. Their decisions route their edits to the existing scan rows or R232/R233, rather than treating the presence of a related row as automatic correctness. I found no additional missing constant decision. The three specifically named blocks' reasons hold:

- LTB-0015 counts actual calls, exactly two for each function. Its kept wrappers remain on the stated run/sweep paths. The additional pin probe reports 2/2 and the off-path control 0. Installed post-switch counts remain a real gate.
- LTB-0021 compares chunked and whole replay reconstruction on the same 50,002-row fixture. Both use the changed fills constructor; the count/order and fetch-boundary oracle remain. Its zero fees do not witness the fee split; R227 supplies that distinct witness.
- LTB-0485 retains its exact single equity-stats occurrence and independent grouped-statistics comparisons. Retired-mode field removal need not change that call.

R231 preserves the five existing subjects and adds observation of the moved terminal transfer. R233 preserves the three kept members beside the lean retarget. Those are coverage-preserving corrections; Claude did not need to choose a semantic retirement on the maintainer's behalf. The merged R231 does **not** approve eight new exceptions: it leaves final-code classification and any new exception with the maintainer under R158's rule. That limitation must survive implementation. In particular, its explicit interleaved-event/run-splitting gate is necessary; the present probe only enumerates eight hits and rejects one added list builder. It does not prove every hit is bounded per batch.

R232's predicate and injection work, but its final placement dependency is blocked by N1. The probe preserves all three sources under an internal debug guard and detects loss of the coercion. It is not evidence for guarding the whole installer or dropping those sources.

Samples read as complete source blocks

Indices below are zero-based positions in new/census_round1_dispositions.csv, with source lines from this commit. These are fifteen distinct mechanical Rule RC blocks:

| Unit | File:line | Block |
| --- | --- | --- |
| 11 | test-active-alias-runtime.R:129 | feature factories reject separate feature grids |
| 16 | test-active-alias-runtime.R:38 | unmapped feature IDs remain available by registered ID |
| 21 | test-availability-economics.R:721 | a blocked exit executes only after a new zero target |
| 24 | test-availability-economics.R:353 | availability short guard runs after explicit long-only risk |
| 35 | test-availability-economics.R:208 | terminal availability decision has no execution opportunity |
| 56 | test-availability-parity.R:1024 | LTB-0069 incomplete status when prefix metrics fail |
| 67 | test-availability-production-retirement.R:23 | provider consumers bypass public inspection helpers |
| 120 | test-cost-model.R:180 | cost model required; removed fill_model unsupported |
| 134 | test-demo-strategies.R:57 | active demo and qty-zero flat baseline |
| 175 | test-experiment-run.R:476 | run_id validation |
| 200 | test-feature-map.R:306 | feature maps copied at construction |
| 223 | test-grid-helpers.R:144 | feature parameters reach feature resolution |
| 285 | test-ledger-writer.R:542 | event buffer growth and event surface |
| 636 | test-walk-forward-folds.R:187 | fold windows and coverage refusals |
| 638 | test-walk-forward-folds.R:270 | scoring-end final-bar no-fill semantics |

All fifteen no_change decisions hold for their stated subject pairs. Their relevant fixtures and oracles do not inspect a removed control, and they retain positive outcome/refusal/value assertions. Other rowed edits affecting a block still apply.

These are ten distinct individually read no_change blocks:

| Unit | File:line | Block |
| --- | --- | --- |
| 8 | test-accounting-core-consolidation.R:157 | LTB-0021 chunk boundary |
| 77 | test-availability-state.R:255 | retired valuation entry points |
| 91 | test-config-object.R:1 | config validation/class/print labels |
| 153 | test-execution-spec.R:936 | LTB-0015 construction/fold counts |
| 181 | test-experiment.R:202 | concise experiment print labels |
| 217 | test-fill-model.R:71 | primitive epochs and boundary POSIXct |
| 249 | test-history-policy-disclosure.R:3 | LTB-0406 named/relative disclosure lines |
| 279 | test-ledger-writer.R:306 | LTB-0188 staging source and capacity-allocation oracle |
| 479 | test-setwise-scale-repairs.R:107 | LTB-0485 grouped equity statistics |
| 608 | test-sweep.R:582 | curated sweep print labels |

All ten reasons hold, subject to the stated final-code gates. I read LTB-0188's allocation check but did not execute it. I additionally read helper-history-fixtures.R:137-149 (unit 2): its body(reader) splice concerns the strategy spy, not a changed experiment body.

Constants read: ws4a_kernel_names; ws4a_d1_allowed/loops/planners/pub_allowed/pub_loops; ws4a_d10_examined/storage; ws4a_d11_sources; ws4a_d2_examined; ws4a_d3_3165/3166/3166_fns/3167/census/region/whole; ws4a_d6_routed; ws4a_d8_regions; ws4a_pub_closures/fns.

Inventory rows read for the round-1 fixes: R004-R006, R009, R018, R020, R025, R036, R040, R077, R081, R087, R089, R107-R109, R113, R132, R140, R162, R172, R180, R198-R199, R205, R217 and R226; new R229-R233. I also checked the related R131/R133/R150/R158/R161/R171/R192/R196/R201/R216/R218 dispositions and relevant original block/helper definitions.

Reproduction, probes and vacuity

supplement.R reproduced inventory.csv and new_rows_blocks.csv byte for byte, including all 233 rows. registry_rewrites.R reproduced registry_rewrites.csv and claims_registry_affected.csv byte for byte: 62 rewrites in 18 entries, 78 fields kept, ten whole entries kept, one retirement, 71 affected entries. The copy also needed tests/claims.yml and the prior registry generator; the first registry invocation failed for the missing claims.yml, then succeeded after copying it. No product/test change was made to obtain these results.

The six requested probes all pass their asserted positive and mutation/control checks. R205's separate negative invocation exits 1, as required. R004 reports four positive identities and detects its wrong-storage-type control; R199 refuses only with debug on; CW-10 preserves the expected pin/candidate outcomes and distinguishes the class-vector fault. census_controls verifies the named spellings/constants against the committed census. ws4a_rows_probe rejects its position/list injections and the coercion-loss control. These are preparatory/source proofs, not completed Cut 28 installed-code gates.

The revised seam rows require reached observations, positive branch populations and the intended failing predicate; R020/R025/R040/R087/R113/R132/R162/R172 now close the identified empty-observation weaknesses. R199 can no longer pass merely because a validator was called. R217/R218 production skips are explicit. R229 emits no block by an express retirement decision, so it must not be counted as a passing test. Helpers/entry setup are checked through their consumers and named helper controls. Static zero-hit scans still need their named subjects and mutations; a successful source parse alone is not execution evidence. I found no additional unconditional empty success in the corrected/new block outlines. N2 does leave the *placement checker* passing without inspecting required sites.

Commands run

All R invocations used `C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe`, one literal script per call. R processes ran sequentially, using the installed pin library; no source tree was loaded with pkgload. No timing, full gate, full suite or package check ran. The two custom controls only execute the narrow checks described above.

Read-only inspection used absolute-path Get-Content, rg/rg --files, and `inspect.py read`, `slice`, `csv`, `samples` and `blocks`. `inspect.py copy` made the evidence copy, `prep` copied claims.yml and the R004 literal builder, and `compare` checked the four regenerated files. Python CSV checks verified the 711 keys/counts and compared placement_check.csv with its rerun. Git commands were:

```powershell
git -C C:/Users/maxth/ledgr-wt/supp-review log --oneline adbf6f56..dcba50b9
git -C C:/Users/maxth/ledgr-wt/supp-review diff adbf6f56 dcba50b9 --stat
git -C C:/Users/maxth/ledgr-wt/supp-review rev-parse HEAD
git -C C:/Users/maxth/ledgr-wt/supp-review status --short
```

R commands (PowerShell invocation syntax):

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/copy/dev/lean_core/parity/evidence/ldg3286/supplement.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/copy/dev/lean_core/parity/evidence/ldg3286/registry_rewrites.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/reconcile/probes/R229_R230/cw10_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review' 'C:/Users/maxth/ledgr-wt/pin-lib-7f65733f' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/probes/R229_R230'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/reconcile/probes/R199/guard_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review' 'C:/Users/maxth/ledgr-wt/pin-lib-7f65733f' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/probes/R199'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/reconcile/probes/R004/identity_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review' 'C:/Users/maxth/ledgr-wt/pin-lib-7f65733f' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/probes/R004'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/new/remaps/R205/identity_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review' 'C:/Users/maxth/ledgr-wt/pin-lib-7f65733f' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/probes/R205'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/new/remaps/R205/identity_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review' 'C:/Users/maxth/ledgr-wt/pin-lib-7f65733f' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/probes/R205_negative' 'negative'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/new/probes_round2/census_controls.R' 'C:/Users/maxth/ledgr-wt/supp-review'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/new/probes_round2/ws4a_rows_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/reconcile/probes/R180/identity_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review' 'C:/Users/maxth/ledgr-wt/pin-lib-7f65733f' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/probes/R180'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/new/probes_round2/ltb0015_probe.R' 'C:/Users/maxth/ledgr-wt/supp-review'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/placement_control.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/switch_list/placement_check.R' '--tree=C:/Users/maxth/ledgr-wt/supp-review' '--evidence=C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3285' '--out=C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/placement_check.csv'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3286/new/census_round1.R' '--tree=C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/census_control_tree' '--evidence=C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence' '--out=C:/Users/maxth/ledgr-wt/supp-review-out/rereview1/census_control_output'
```

The first placement-control attempt failed to parse the annotated callee label `ledgr_carrier_new (group equity)` as executable code. I corrected the scratch harness to strip that annotation and reran it; the reported control results are from the successful run. R startup emitted locale-setting warnings; they did not change the asserted outcomes.
