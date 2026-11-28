PASS_AFTER_PATCHES

Mode: focused Type 2 re-review of the lean-core test-seam seed v2. Independent fresh session; I wrote neither seed nor its revision. Reviewed detached HEAD adbf6f561d77fb9e10ea5d32924d9fd64180bf19. This is a seed verdict, not implementation acceptance. R168's explicitly reserved R9 choice remains the maintainer's; this review does not choose A or B.

The original corrections are substantially present. The S1/S2 design remains workable without production test branches or another execution engine. V2 is not ready unchanged: its context seams contradict the decided package-function boundary, and Section 4.4 loses parts of the observations it replaces. All required corrections below have exact replacement text; none requires another product choice. The installed-candidate demonstrations remain consuming-ticket obligations.

Paths below are relative to C:/Users/maxth/ledgr-wt/seam-review unless stated otherwise. “Review” means inst/design/rfc/rfc_lean_core_test_seams_v0_2_3_review.md; “v2” means its neighboring seed_v2.md. “Final inventory” means dev/lean_core/parity/evidence/ldg3286/inventory.csv, not the earlier reconcile/reconcile.csv alone. New probes and their final outputs are beside this report.

| Finding | Resolved? | Evidence in v2 |
| --- | --- | --- |
| S1 | Yes | Section 6 distinguishes NULL from served invocations, keeps the unchanged book, and expressly permits exactly two declared M6-discarded anchors after mutation. |
| S2 | Yes | R040 and R087 b retain their original runs and add separately approved companion runs; R041 keeps its own five-field projection and volume 100000. |
| S3 | Yes, for R162 | R162 restores actual handler-buffer/ledger snapshots, the publication-first control and frozen boundary callbacks; it also includes indexed rj. R089 has a separate remaining witness gap, T6. |
| S4 | Yes, as a conditional seed | R168 observes first actual state changes, retains early writes with canonical assignments intact, rebuilds the comparator, and Section 7.3 keeps both authority alternatives pending. |
| S5 | Yes | Section 4.2 separates transformed probes from installed artifacts, keys the cache by source and complete specification, and requires no-action, dispatch and unwinding proofs. |
| S6 | Yes | Section 4.2 adds envelope scope, per-site runtime counts, branch populations and returned-seat fields; its obsolete context scope needs T1. |
| S7 | Yes | Item 5 requires reference-aware frozen observations and a nested-state mutation control; mget/as.list alone is no longer offered as a snapshot. |
| S8 | Yes | Section 4.1 permits justified absence observations; R113 keeps the hold fixture, both populations and an empty-actionable planner-call control. |
| S9 | Yes | R172 requires clean (2,2,2), processed mutant (2,2,4), a separate duplicate-row control and the rebuilt ownership check. Its “open” status is stale, T5. |
| S10 | Yes, for the original corrections | Section 4.3 includes both capacity statements, the entry offset and loop_publish(), distinguishes fcap from bound, and requires worker-local transformations. New CW-2/CW-3/CW-4 gaps are T2-T4. |
| S11 | Yes | Sections 8.2-8.3 distinguish parser class from wrapped load failure and check preloaded workers before any development reload. |
| S12 | Yes | R020 now observes both capture acceptance and actual terminal DISPOSITION delivery, correlates candidates and rejects the failed candidate's delivery. |

“Yes” means the seed specifies the correction; it does not mean the future helper or switched package has been demonstrated.

Section 4.4 introduces no production test branch, and its owners are named: LDG-3292 executes the installed/worker proofs; LDG-3291 supplies the helper and R090; LDG-3287 removes the hooks; LDG-3285 owns their dispositions. Point (a) is sound in outline: lower the fold fill-event limit and capture hmax together, preserve entry+k, and leave the real handler's init_buffers unchanged as in the lean arm. This is event capacity, not the retired equity-capacity refusal LR-30. Points (b), (c) and (d) need T2-T4. A correctly named owner does not restore a missing detector.

**T1. Required: use the decided package context builder, and close the settled context questions.**

Claim: this is more than a spelling error. S2 wrapping a nested context closure will fail to build after the accepted move. R009 and R140 should use S1 at ledgr_pulse_context_build, with an S2 P2 window where fold/pulse correlation is needed.

Evidence: tickets.yml Cut 28 amendment_ws48 at line 5212 makes the builder an internal package function used by both the envelope and rebuilt ledgr_pulse_context(), with an optional projection and unchanged direct fixtures. The name-map row for lean_fold_envelope_plain/lean_context has plan=move and new_name=ledgr_pulse_context_build. Final inventory R035/R107/R222-R225 records that decision. V2 still lists context as a closure in Sections 1 and 4.2, wraps it in R009/R140, and calls R035/R107 and R043 open. The other named closures retain ledgr_fold_envelope_plain/<name>; the context builder is the exception.

Consequence: the seed's own missing-scope guard rejects two valid remaps, while the consuming instructions reopen a settled fixture-preserving decision.

Exact text patches:

1. In “Changes from v1”, replace the parenthetical examples `p3_plan, context, loop_publish` with `p3_plan, loop_publish`, preserving their code formatting. Append to that name-map bullet:

> The maintainer's amendment_ws48 moves the context builder to the internal package function `ledgr_pulse_context_build`; it is not an envelope closure and uses S1.

2. In Section 1's opening paragraph, replace the helper list beginning “with the helpers” through its final line citation with:

> with the helpers `grow` (:379), `run_loop` (:1034), `loop_expand` (:1202) and the terminal transfer `loop_publish` (:1109). The current `lean_context` (:419) moves to the internal package function `ledgr_pulse_context_build` under amendment_ws48; both the envelope and rebuilt `ledgr_pulse_context()` call it.

3. In Section 4.2 item 1 replace the parenthetical beginning “run_loop calls” with:

> (`run_loop` calls the stages by name, loop.R:1041-1049)

Replace the “Debug comparators” paragraph with:

> Debug comparators. The name map deletes `lean_loop_pin_ctx` and `lean_loop_debug_ctx`. After that deletion the fold calls `ledgr_pulse_context_build` once per decided pulse in both settings. R009 and R140 observe that package call through S1, correlated with the active fold and P2 invocation; constructor calls outside that fold window are not counted as fold context builds.

Replace the “Seam names” paragraph with:

> Seam names. S2 addresses retained closures by the name map's `ledgr_fold_envelope_plain/<name>` names: `p1_value`, `p2_decide`, `p3_plan`, `p4_apply`, `p5_commit`, `e_advance`, `grow`, `run_loop`, `loop_expand` and `loop_publish`. The context builder is the package function `ledgr_pulse_context_build`, addressed by S1. Anchors use the switched code's spelling. A missing or renamed scope fails probe construction.

4. Replace R009's seam and remap bullets with:

> - Seam: S1 wrapping mock of `ledgr_pulse_context_build`, correlated with an S2 `p2_decide` window. On the selected fold's builder entry raise the existing test-only context fault. Preserve the accounting half's S1 mock of `ledgr_strategy_state_apply_values` for the full-list update in P5.
> - Remap: the context fault still occurs before `live$cur_stage` becomes `strategy`, so its stored stage remains `valuation`; the state fault's stored stage remains `accounting`. Keep both test-only classes. Count builder calls in the active fold through the fault against reached decided pulses after comparator deletion. The deleted `ledgr_update_pulse_context_helpers` mock is replaced by this package mock, not a nested-closure probe.

Keep its stage-label witness.

5. In the combined R107-R109 entry replace the sentences beginning “R107's direct-context half” through “not settled here” with:

> R107's direct-context half calls `ledgr_pulse_context_build` with the same projection, pulse index, feature IDs, alias map and filtered context inputs, preserving the original fixtures and oracles. This is settled by amendment_ws48 and final inventory R035/R107/R222-R225. The alias-map refusal remains witnessed at builder entry.

Replace its witnesses bullet with:

> - Witnesses: R107 binds the feature accessor in `ledgr_pulse_context_build` to the next pulse's projection column; R108 drops one documented field from that builder's result; R109 stops following membership in the context's eligibility planes. Apply each mutation to its final product owner and retain the existing row-specific runtime predicates.

6. Replace R140's seam, remap and witness bullets with:

> - Seam: S1 wrapping mock of `ledgr_pulse_context_build`, correlated with an S2 `p2_decide` window and active fold/pulse. Freeze the declared context projection immediately under Section 4.2 item 5. In each leak control return the builder's real context with the original leak added before the strategy receives it. Read the next bar for the control from test-owned fixture planes in run-axis order; do not add next-bar inputs to the product builder. Keep the S1 planner capture of `next_open` and `exec_ts` where planning occurs.
> - Remap: `ws4a_p2_leaks()` checks the frozen context actually delivered to the strategy against that pulse's next bar. Keep the clean run, both leak controls and the static no-history controls. Count exactly one fold builder call per decided pulse in both settings, excluding constructor calls outside the fold window. Planner inputs carry no observation field, and a planner call is not required on a hold.
> - Witness: the package context builder supplies next-column bars instead of current-column bars.

7. Replace the final R107/R043 bullet in “Against the LDG-3286 reconciliation” with:

> - R035/R107 and R222-R225 follow amendment_ws48 and the final inventory: direct tests use `ledgr_pulse_context_build` and keep their fixtures. R043 and LCL-0276 retire whole. The earlier reconciliation's questions are historical, not current blockers. R009/R140 also use the package builder under S1.

Replace the corresponding “What it does not decide” bullet with:

> - The implementation of the already decided context-builder move and R043 retirement. Amendment_ws48, the name map and final inventory bind them; this seed preserves their direct fixtures and uses the decided package boundary.

In Section 9 replace “keeps R107's direct half open until the R035/R107 answer” with:

> applies the decided direct-context remaps for R035/R107/R222-R225 and records R009/R140 as S1 builder observations with S2 fold windows

LDG-3286 must propagate the same R009/R140 seam text and the R107/R108 witness owners into its final rows; a historical source citation may still name lean_context, but an operative post-switch seam may not name /context.

**T2. Required: retain the original prefix-read boundaries and output population.**

Claim: committed state can be equal at two sites without the sites having equal reach. The new reconciliation observation is too early, and its digest wording also obscures the existing count-only reconciliation rows.

Evidence: v2 Section 4.4(b) moves the reconciliation read to immediately after n_committed is assigned. loop.R:975-978 can refuse before the actual reconciliation call at :990. lw_prefix_reads at parity/loop_workloads.R:298-315 records strategy rows with a memory digest, but reconciliation rows with count and an empty digest. hook_probe.R/hook_probe.txt changes cash after commitment: both modes reach one new mark with count 2 and raise ledgr_affordability_reconciliation_failed without reaching the old reconciliation observation. Clean observations agree at counts 2,2,2 and the no-action seat comparison passes in both modes. This probe establishes a boundary difference; it is not a claim that a currently recorded positive workload already hits that guard.

Consequence: the replacement can add a prefix row where the old detector records none. Computing a digest for every memory reconciliation row would also change a compare_unchanged table without authority.

Exact replacement for Section 4.4(b)'s “how” cell:

> Delete the unused in-envelope reader with its hook and move its reader body to parity tooling. Keep the strategy observation as a mark after `pulse_notes$sizing_skipped <- character()` in `p2_decide`, just before the strategy call. Take the reconciliation observation after the complete `recon <- c(...)` assignment at loop.R:983-989, immediately before `ledgr_fold_reconciliation_check`; do not take it at the earlier `n_committed <<- nf` assignment. The callback reads the active fold's `pre_events`, `facts_state`, `fl`, `ids`, `run_id` and `n_committed` synchronously. Preserve the deleted reader's retaining/draining count rule and its scratch-memory materialization through `ledgr_facts_rows`, `ledgr_facts_emit` and `ledgr_facts_emit_ca`. Emit exactly lw_prefix_reads' existing rows: strategy timestamp plus count and, only for a memory strategy read, the event-table digest; reconciliation timestamp `reconciliation`, count and empty digest. Freeze only those results. Assert the required read populations per workload and compare their ordered records unchanged. A control that refuses between commitment and reconciliation must produce no reconciliation read.

Keep LDG-3292 as owner and its 29-workload population, including the 10 capacity workloads.

**T3. Required: make the pulse window independent of publication, and observe the hold branch.**

Claim: closing the window on any loop_publish entry lets the event being policed turn off its own detector. Wrapping all of loop_expand also observes a broader population than the retired hold hook.

Evidence: v2 Section 4.4(d) closes on loop_publish enter. The old window remains open until the pulse loop has actually ended (loop.R:1036-1051). hook_probe inserts an actual loop_publish call after pulse one's P5. In both modes, seven handler calls occur while the original live$in_pulses is TRUE but v2's proposed window is FALSE. The later duplicate publication raises ledgr_invalid_accounting_event; that unrelated error is not credited as the no-sink detector. Separately, loop_expand starts at :1202 and builds explicit rows before its can_encode hold branch; the retired hook is specifically inside that branch after hc <- which(hold), :1288-1289. A whole-closure entry is not the same observation.

Consequence: an in-pulse terminal transfer can evade the store/sink/hold window; explicit-only expansion can be mislabeled hold expansion. Neither issue needs a production flag or hook to repair.

Exact replacement for Section 4.4(d)'s “shape” cell:

> S2 run-loop boundary and hold-branch observations, with runner-side detectors

Exact replacement for its “how” cell:

> Open the runner-owned window at `run_loop` entry. Close it on normal execution at a mark immediately after the complete `for (i in seq_len(n_pulse))` pulse-loop statement, before timing and terminal transfer. On an escaping error, close it when the original run_loop invocation has unwound, using test-side wrapper cleanup; a calling error handler records the condition but does not close the window before original cleanup. An error caught inside run_loop does not close it. Neither `loop_publish` entry nor a strategy boundary closes the window. Keep runner-side wrappers of the same DuckDB bridges, `ledgr_store_append` and output-handler methods as the retired detectors. Observe holds with an S2 mark after `hc <- which(hold)` inside `loop_expand`'s can_encode branch, recording invocation and length(hc), including zero, exactly where the old hold hook ran. Whole-closure expansion counts are separate observations for CW-4. Add a reached early-publication control: its sink/store/hold activity must be classified with the pulse window still open and rejected by the intended detector before any later duplicate-publication error is considered. Keep success, stop and escaping-error cleanup controls, and assert detector reach independently. All state and cleanup are test-side. `live$in_pulses` need not survive for these tests.

Keep LDG-3292 (O6, CW-3) as owner. LDG-3285's disposition of hold_in_loop must identify this actual hold-branch observation rather than treating every expansion as a hold.

**T4. Required: preserve expansion-width and actual append-size detectors for CW-4.**

Claim: observing the requested/effective bound and counting terminal batches cannot detect extra whole-run expansion that is discarded before writing. Diagnostic-writer counts also cannot establish event append sizes.

Evidence: Section 4.4(c) lists the effective bound and terminal batch counts only. The registered expand_extra fault (parity/loop_parity.R:163-164) creates an unused whole-run temporary alongside the normal bounded transfer. The old unbounded predicate at :789 separately checks max_append_rows and, at bound 1, max_range_pulses. hook_probe's three-pulse batch-one run has widths 1,1,1; the exact registered extra-expansion shape gives 3,1,1,1. Both modes still return DONE with two write_fill_events calls and two event rows. The registered nonfill_block_unsplit fault (:313-314) instead violates a captured-event append boundary, which a diagnostic-only wrapper cannot measure.

Consequence: both the clean run and a surviving registered mechanism fault can satisfy the new specified batch observations. Table equality is not its detector; O6 explicitly requires the independent detector even when tables agree.

Exact replacement for Section 4.4(c)'s “how” cell:

> Replace `bound <- 65536L` in `loop_publish` with the proof's bound, 1 for batch-one, and mark its effective value; the normal-bound arm makes no replacement and must observe 65536. Separately wrap every actual `loop_expand(a, b, ...)` invocation, including discarded extra expansions, and record its pulse interval and width `b - a + 1L`. Retain the batch-one maximum-range predicate of at most one pulse. Observe every completed nonempty durable `ledgr_store_append` through the runner-side backend wrapper, recording table and row count; require the existing maximum-append-row predicate against the effective bound. Observe memory event deliveries and both diagnostic append methods separately, with their actual delivered sizes. Do not substitute diagnostic counts for event deliveries, or requested bounds for actual sizes. Preserve the existing oversized-single-pulse, normal-bound, batch-one and failure-prefix populations. Rehost expand_whole, expand_extra and nonfill_block_unsplit at their product owners, prove each reached, and require its own range or append-size predicate to fail even when output tables remain identical. Parent and participating workers install and restore these observations locally; LDG-3292 records actual fold entry and effective bound in each.

Keep LDG-3292 as CW-4 owner and LDG-3291 as R090 owner. No product change is requested.

**T5. Required: distinguish the final supplemented decisions from its older component files, and finish the debug observation consistently.**

Claim: v2's reconciliation summary is not current. It also overstates agreement for R086, R162 and R168. The final inventory settles R172 and chooses a pass-through carrier-plan observation for R199, while v2 still routes those choices as open. R199's call observation is useful but does not replace v2's refusal proof.

Evidence: ldg3286/README.md “Decisions” and final inventory R172/R199 record the settlements. By contrast reconcile/README.md, new/README.md and their earlier CSVs preserve old questions. R086's reconciliation still says one resolve “per pulse” despite later holds. R162's row lacks the restored actual handler snapshot. R168's target text already selects the lean order and marks only labels, even while its status is OPEN. For debug, plan.R:146 guards the call to ledgr_carrier_plan inside lean_plan_result; ledgr_carrier_plan itself is unconditional (R/fold-carrier.R:501-519). debug_site_probe.R/.txt confirms that a malformed plan passed through lean_plan_result returns with debug off and refuses with ledgr_invalid_pulse_plan on; calling carrier_plan directly refuses in both settings. The name map moves the guarded producer as ledgr_plan_result, and classify_debug_sites.csv marks plan.R::lean_plan_result#1 class (a).

Consequence: an implementer can reopen a closed question, use the wrong scope, preselect R9, or mistake evidence that a check was called for evidence that it still rejects its bad input.

Exact replacement for the introductory reconciliation paragraph in “Changes from v1”:

> Reconciliation uses the final supplemented inventory and its README Decisions, read with tickets.yml amendment_ws48 and the current name map. The earlier reconcile/ and new/ component files remain evidence of the questions they raised; their superseded questions are not current decisions. Where target text still carries an earlier proposal, the recorded decision and the accepted seam text govern its correction. LDG-3286 updates the row generators, regenerates the final inventory and registry artifacts, and records each consequential correction before LDG-3291 consumes them.

Replace the R086 summary bullet's opening “the reconciliation wins” with “the reconciliation's package-resolver choice wins; v2's restriction to pulses that plan fills wins over the reconciliation's unqualified per-pulse count”. Replace the R162 summary bullet's opening “both apply” with “the reconciliation's indexed rj addition and the review's handler-state observation both apply; the review wins over the reconciliation's lean-only snapshot”. Replace the R168 summary bullet with:

> - R168 remains conditional on the maintainer's R9 choice. The seed wins on actual first-change state observations and a rebuilt comparator. The supplement's proposed lean order and marker-only predicate are not operative authority and must not select B in advance.

Replace the R172 summary bullet with:

> - R172 follows the final inventory's settlement of review S9: clean (2,2,2), processed mutant (2,2,4), a separate duplicate-row control and the rebuilt stage ownership check. The caller scan is replaced, not left as an open retirement question. The earlier product-side duplication may be an additional control only if it reaches the intended counter without an unrelated refusal.

In Section 7.2 R172 replace the sentence beginning “its approval and the caller-scan retirement” with:

> Its optional addition does not reopen the final inventory's settlement of the exact controls and replacement stage ownership check.

Replace Section 8.6 point 3 with:

> 3. **Assertions ran and still refuse**: use the class (a) guard in `ledgr_plan_result` (current plan.R:146). Call `ledgr_plan_result(list(fill = list(), rejection = list()), character(), 0, 1L, integer(), 1L)`: require `ledgr_invalid_pulse_plan` with debug on and a returned plan with debug off. Do not call `ledgr_carrier_plan` directly as the mode-discriminating input, since that validator refuses in both modes. Also retain final inventory R199's pass-through S1 mock of `ledgr_carrier_plan` during a valid trading fold: require its in-fold call with debug on and zero such calls off, with the P3 planning population and fold entry independently proved. The invalid-input check proves the assertion's behavior; the pass-through counter proves that the fold reaches its guarded call. LDG-3292 retains the separate actual-worker fold assertion proof.

In Section 9 replace “picks the assertion site of 8.6 point 3” with “records the selected class (a) ledgr_plan_result guard of 8.6 point 3”. Add this sentence to LDG-3286's paragraph:

> R199 records both the guarded refusal proof and its in-fold pass-through counter; R198 records the full Section 4.2 helper checks, including source-sensitive cache invalidation, frozen reference-bearing observations, per-site reach and the explicit R132 multiplicity exception. R172's settled exact controls and replacement ownership scan are propagated without an open maintainer question.

These are text corrections to the seed and consuming inventory instructions, not permission to treat an unaccepted row as shipped behavior.

**T6. Required: give R089's publication-first witness an observation before rollback or candidate discard.**

Claim: R089 still proposes the actual early handler write from R162 as its own registered witness, but retains only post-failure status, ledger and sibling-result assertions. Those do not observe a staged handler write before the failed candidate is discarded.

Evidence: v2 Section 7.1 R089 specifies the second-row lot fault and final FAILED/zero-ledger/sibling assertions, then names publication-first as the witness. The registered block at test-risk-fold.R:312-406 has no handler-buffer error-boundary observation. Durable rollback can erase the row; the failed memory candidate's private handler is discarded. r089_probe.R/.txt injects that row-one write before the batch calculation on the same small execution-constructor shape: in both modes the clean and mutant raise the same ledgr_test_fill_failure, but pending_fills has respectively zero and one rows at the error boundary. A pending_event_count-only prototype observed zero in both: write_fill_events stages pending_fills before flush. The final probe reads that actual staged block. This is the same kind of publication state restored for R162 by S3, now missing from R089's own detector.

Consequence: the seed cannot promise that R089 rejects its named witness merely because R162 rejects it separately. An unrelated error or later rollback is not witness detection.

Exact replacement for R089's “S1 mock and remap” cell:

> Keep the second-row S1 lot-fill injection, its required reach and ledgr_test_fill_failure, FAILED with zero ledger rows, and all original failed/sibling sweep comparisons. Add an S2 p4_apply window that freezes the actual handler's publication buffers at entry and in its calling error handler, before unwind, rollback or candidate discard, using R162's reference-aware buffer adapter. Compare pending_fills, event columns/count and pending leg/inline state, not pending_event_count alone. Require unchanged publication buffers for the intended second-row fault on durable and sequential memory paths. This added observation is needed because the original final-result assertions cannot see a staged row discarded on failure; it changes no fixture or existing oracle. List R089 under both S1 and S2 without counting it twice.

Exact replacement for R089's “witness” cell:

> Before candidate calculation, write row one through the actual output handler and then reach the intended second-row lot refusal. Require the new entry/error buffer comparison to reject that staged publication, including pending_fills; retain the final failure and sibling predicates. Demonstrate this detector on the switched package. Rollback, discard, an unrelated error or another row's detector is not credited as R089's witness detection.

LDG-3286 records the added observation and reason in R089; LDG-3291 demonstrates it. This does not ask the product to restore installed private state after a successful candidate followed by a handler error; the boundary here is failed candidate calculation under pending pulse-plumbing R9.

For the requested seed/supplement comparison, the operative result is:

| Rows or subject | Which text should govern |
| --- | --- |
| R009, R140, direct R107; R035/R222-R225 | Maintainer amendment and current name map win; final inventory's direct-context decision is right, but its R009/R140 closure targets and the seed's closure targets are stale (T1). |
| R010, R024, R025, R042, R046, R088, R090 | Substantive remaps agree; keep v2's explicit reach, nonempty and failure-prefix qualifications. R025's input-builder deletion is correctly taken from the supplement. |
| R020 | V2's correlated exact terminal-delivery counter includes the supplement's failed-candidate absence requirement and is the clearer complete detector. |
| R040, R087 b | V2's companion runs win; the old hold-only capture promise is unreachable. Approval of the added setups remains LDG-3286's ordinary row gate. |
| R041 | Both observations apply: planner result and its own next-column mark, including volume 100000. |
| R086 | Supplement wins on package resolver; v2 wins on counting only reached fill-planning pulses. “Exactly one on every pulse” is wrong on holds. |
| R089 | Neither current detector description is sufficient for its proposed witness; apply T6. |
| R108/R109 | Keep P2 result capture and literal surface/eligibility oracles; refer to the package context builder as the mutation owner where applicable. |
| R113 | V2 wins: an actionable-set mark alone does not catch an unnecessary empty planner call; retain the silent counter and positive control. |
| R132 | V2 wins on served versus declined kernels and the bounded two-anchor discarded witness. Final inventory's served-simple statement is wrong for this book. |
| R141, R143, R147, R151, R152, R171, R191 | Compatible in substance; keep v2's branch populations, frozen values, actual result carrier, static/runtime distinction and fold/pulse correlation. R143 correctly adds the spec-validator call outside P2. |
| R162 | Supplement adds indexed rj; v2 restores the indispensable handler snapshots and real publication-first witness. Both additions are required. |
| R168 | V2's conditional alternatives and actual-state predicate win. The supplement must not make its proposed B order operative before the maintainer chooses. |
| R172 | Final inventory and v2's exact counters agree; the final inventory correctly settles the question that v2 still calls open. Keep the write-set replacement rather than a silent scan retirement. |
| R198-R200 | Carry v2's stronger helper and refusal requirements into the supplement, with T5's concrete guarded site. A request or pass-through call count alone is insufficient. |
| R043 and LR-30 | The maintainer's retirements bind. Do not reopen R043 or restore equity capacity; surviving event/capture capacity in Section 4.4(a) is a different claim. |

The inputs are mostly the right inputs, but their precedence must be explicit. Use shipped contracts for current rules, accepted pending pulse-plumbing amendments and Cut 28 for switch obligations, the maintainer's amendment_ws48 for the decided refinements, the current name map for callable boundaries, and the final supplemented inventory for row dispositions. Earlier reconciliation files and a9ee8297 line citations are useful evidence, not a substitute for those later decisions. The installed pin plus lean overlay is appropriate for bounded probes of today's body; it cannot establish that the future installed renamed package, its compiled artifact or its workers satisfy the design. R9 remains a real unresolved input for implementation, intentionally represented by both alternatives. I found no reason here to reopen the one-core direction, inert-hook retirement or internal environment-variable selection channel.

What I checked: the original S1-S12 review before v2; all of v2; the final name map, Cut 28 amendment_ws48 and relevant LDG-3284 to LDG-3292 acceptance clauses; the dispositions' Q1/Q2 and population CW-1 to CW-4; all 30 original seamed/detector rows against the final inventory, the reconciliation and relevant new infrastructure/context rows; the supplement README's Decisions against the older component READMEs; relevant loop, facts, planner, handler and detector code and registered fault definitions; targeted registered blocks including R089/R162; governance/authority routing, accounting-events contract rules, pending pulse-plumbing R9/R13 and hashed-frame guidance. I read the round-one probes/results and executed three small new scripts using R 4.6.1 and only the specified installed pin with lean_core_load over it: hook_probe.R (both modes, clean and four bounded variants), debug_site_probe.R (both modes) and r089_probe.R (both modes, clean/early publication). Final calls completed successfully; R emitted startup locale warnings. Clean hook-probe results and events match the ordinary seat in both modes. An initial R089 probe incorrectly used only pending_event_count; the corrected final probe observes pending_fills and exposes the staged write. No registered test was edited.

What I did not check: no switched installed candidate or seam-helper implementation exists here to validate. I did not run the 19 capacity or 29 prefix workload sets, demonstrate all row witnesses, certify every supplement row, execute actual workers, implement or reload a new .onLoad, rebuild the installed bytecode, or rerun the full hashed-frame witness/refusal census. The R089 probe uses the real small envelope execution constructor and memory handler, not a complete new snapshot-backed run/sweep or a durable rollback experiment. The early-publication probe's later accounting error is not counted as detector success. I ran no timing, full gate, full suite, build or R CMD check; loaded no package source tree; and accessed no E:, ledgr-research or vendor data. I edited no tracked file and made no commit. New probe scripts, outputs and this report are confined to C:/Users/maxth/ledgr-wt/seam-review-out/rereview1.
