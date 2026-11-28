CHANGES_REQUIRED

Mode: Type 2 review of the LDG-3284 RFC seed; independent fresh session, detached worktree at 7269cc4e. No implementation acceptance is implied.

The S1/S2 division is workable and does not require production hooks or another engine. S2 executes transformed stage code from the plain body, not the installed production seat or its installed bytecode. That distinction is acceptable only with a checked connection between those artifacts and with runtime detectors that retain the approved claims. The seed does not yet supply that connection sufficiently. There are also reproducible failures in the proposed row mappings and one unresolved contract choice, R168. Consequently this is not PASS_AFTER_PATCHES.

Paths below are relative to C:/Users/maxth/ledgr-wt/seam-review. Probe scripts and their .txt outputs are in C:/Users/maxth/ledgr-wt/seam-review-out. References to seed mean inst/design/rfc/rfc_lean_core_test_seams_v0_2_3_seed.md; tickets means inst/design/ledgr_v0_2_3_spec_packet/tickets.yml. Patch quotations are proposed replacement seed text, not edits to accepted contracts or inventory rows.

S1. Required: R132's fill predicate rejects the unchanged starting book, and its discarded-step marker conflicts with the helper's build rule.

Claim: counting inline execution is the right detector, but counting one step in every invoked kernel is wrong. An attempted simple kernel is not necessarily a served kernel. The mutation order also needs an explicit, bounded exception to the marker multiplicity rule.

Evidence: test-ws4a-carrier.R:419-426 starts with capacities zero. fifo.R:224-228 declines the simple path on that book; :187-193 then invokes the general path. review_probe.R / review_probe.txt executes the exact opening and fill arguments: in both debug settings the fill records simple=NULL/0 marks, general=non-NULL/1 mark. The seed's every-invocation-one predicate is FALSE. Seed:374-378 incorrectly says this fill serves simple and invokes both scans in debug. Seed:372-373 permits two step anchors after the discarded-step mutation, whereas :237-238 and :260-262 require exactly one. kernel_mutants.R / kernel_mutants.txt executes clean, M6 and M6-discarded in both modes: respectively 0/2/2 marks; exact values stay unchanged for clean and discarded, and change for M6. The discarded body has exactly two anchors.

Consequence: a correct merged kernel fails D7, or an implementer changes the starting book to accommodate the detector. Strictly applying the helper's rule prevents the discarded witness from running at all. Neither is permitted by tickets:10079.

Exact replacement for Section 6's one-step-fill bullet:

> One step per fill: call `ledgr_lot_fill(start, 1L, 1L, 1, 10)` with the unchanged starting book. Record kernel entry, return kind and step count separately. Require at least one non-NULL kernel result, exactly one step in each kernel invocation that returns a result, and zero steps in each invocation that returns NULL for this fixture. Here the simple kernel declines before its scan and the general kernel takes one step in both debug settings. Do not alter the book's initial capacities. Keep both exact opening-value assertions and both opening-step witnesses.

Exact replacement for the sentences beginning "The mark is placed after the mutation":

> Validate the original general-kernel guard and its one step anchor before mutation. Apply each witness to that product body before adding observations. The clean and M6 bodies must contain one step anchor; M6-discarded must contain exactly two, one in each branch. Instrument both declared copies and attribute their executions to their invocation. Every other multiplicity is a helper error, not witness detection. Require the opening predicate itself to reject each witness after the kernels have actually run. No compatibility step helper remains.

S2. Required: R040 and R087 cannot reach the proposed captures on their approved fixtures.

Claim: both remaps assume a planner object is produced on hold pulses. The lean P3 intentionally produces none.

Evidence: loop.R:808-812 computes next_col only when actionable is nonempty, and :810 leaves batch NULL otherwise. R040's strategy at test-fill-model.R:144-148 targets BBB=1 and then holds; its oracle at :151 requires three projections. R087's entire strategy at test-risk-fold.R:189 is hold; its frozen batch names are checked at :236-241. The approved R087 gate (remaps/R087/gate.md:9-22) requires capture inside that running fold. fold_probe.R / fold_probe.txt runs those hold/one-trade shapes over the real envelope: hold has zero next_col marks; one trade has one, in both modes. The two-fill shape gives P5 counts 2,2,2. All six instrumented positive runs match the ordinary seat on status, processed/full_run, economic state, strategy state, next sequence, equity carrier and handler events.

Consequence: R040 cannot return the seed's three projections; R087's S1 mock never fires and has no last batch. Merely weakening the expected counts or making a direct planner call would violate the approved mappings. R041's dependency on R040 is real, not just a table-placement issue.

Exact replacement for R040's remap bullet:

> Keep the original run and its first BBB trade. Its reached P3 next_col mark is checked against the next session, in run-axis order, and against the planner's actual next_open and exec_ts. Keep the five field predicates and the reversed-mapping and corrupted-field controls. Add a separately identified companion run on the same bars whose BBB target increases on every pulse, so the three pulses with a next bar all reach P3's projection; require exactly three such captures there. The stated reason for this added setup is that lean does not construct an execution projection on hold pulses. LDG-3286 must record and obtain approval for this addition before LDG-3291 applies it; it is not a silent fixture replacement.

Exact replacement for R087 b's remap description in the Section 7.1 table:

> Keep the original all-hold three-pulse fold and its stage-order assertions. Add a companion fold through the same execution constructor that buys AAA on the first pulse and then holds. Wrap the package planner inside that fold, require its capture to fire, and apply the three unchanged frozen name lists to its returned batch. The reason for the companion setup is that the all-hold lean fold returns batch=NULL without calling the planner. LDG-3286 explicitly reconciles the existing gate's fixture restriction for this addition; no direct planner call stands in for a running fold.

Exact replacement for R041's finding sentence:

> R041 also uses R040's S2 next_col observation on its own existing first-trade fixture. Capture all five projected fields there, keep the literal volume 100000, the seven exact fill/helper comparisons and every existing field/mapping control. List R041 under both shapes in the reconciliation, without counting it twice.

S3. Required: R162 drops the original handler-state guarantee and replaces its publication witness.

Claim: the proposed lean-owned snapshots are useful additions, but they do not replace the publication-buffer snapshots in the registered block.

Evidence: test-ws4a-carrier.R:2583-2605 explicitly snapshots handler event columns/count, pending fills, pending legs, inline fills and durable ledger population, using a deep copy. Its published mutant at :2658-2659 calls the handler before the candidate finishes. Seed:642-650 observes only lean-owned state and changes that mutant into writing fl/nf. A P4 mutation that writes a handler row and then reaches the real NaN refusal need not change any of the seed's listed fields. Pulse-plumbing's amended R9 at :549-565 still says failed candidate calculation changes no handler state.

Consequence: the remapped block can pass after a real partial publication. R090's separate transaction proof does not restore R162's observation of the state at the candidate-error boundary.

Exact replacement for R162's seam/remap/witness bullets:

> Inject NaN into row two of a multi-row call to the merged lot-fill owner, and require the injection to fire. At P4 entry and its error handler, freeze both the listed lean-owned fields and the actual output handler's publication buffers and durable ledger population, using the existing ws4a_buffers observation remapped only where its representation changes. The helper permits named observation callbacks evaluated at the boundary; it records only their frozen results. Require ledgr_invalid_lot_fill and identical before/error snapshots on durable and sequential memory paths; drop only db_live under LR-12. Keep the install-first control. Keep the original publication-first control as an actual row-one handler write before candidate calculation, and add the fl/nf premature-write control for the new records. Each must run to the intended lot refusal and fail the appropriate unchanged-state predicate. An unrelated error or probe-build refusal is not detection.

S4. Required, with one maintainer choice: R168 changes R9 before resolving it, and marker order alone misses early installation.

Claim: the seed cannot both declare the lean order accepted and leave its conflict with R9 for later confirmation. Independently, observing statement labels is weaker than the original observation of when state first becomes installed.

Evidence: amended pulse-plumbing R9 at :549-554 orders sequence advance before recording legs. loop.R:919-924 writes leg columns before advancing sequence. Seed:657-665 changes the oracle to that order while leaving the authority question open. The old predicate at test-ws4a-carrier.R:3018-3024 records the first observation of actual installed state. order_probe.R / order_probe.txt inserts an equivalent early positions write after book installation while leaving every named anchor unique. Both debug modes still produce the expected marker trace book,legs,sequence,positions,cash and DONE; positions are already installed at the legs point only in the mutant. The proposed marker-only trace misses it. Also, the old four-field swapped-pair comparator at :3098-3102 cannot literally remain unchanged for a five-field trace.

Consequence: accepting this seed would authorize an oracle change without its governing decision, and would not preserve W1's early-installation witness strength.

Exact replacement for R168's seam bullet, required under either choice:

> At the boundaries around book installation, compact-row and leg writes, sequence advance, positions and cash installation, freeze the relevant actual state and record when each required change is first observed. Use the registered fixture's nonzero state changes. Mark labels identify observation sites; labels alone are not the order predicate. Keep the original early sequence and early positions controls, including an early positions assignment that leaves the later canonical assignment intact. Add moved-statement controls. Rebuild the comparator for the final field set and reject every swapped pair; explicitly reconcile the old handler-specific leg/no-leg branches. Build observations after the product mutation; do not move an observation with a mutant as evidence of a runtime state change.

Maintainer question: which meaning of R9 should bind the switch?

- A: preserve its literal sequence-before-legs order and reorder P4. This keeps the existing ordering authority and requires a product change plus parity evidence.
- B: authorize compact leg columns before sequence advance, while preserving P5 commitment and leg visibility. This retains current P4 code but requires an explicit amendment to pending R9 and reconciliation of R168 before workstream 49.

Exact replacement for the unresolved R168 remap/finding text if A is selected:

> R168 retains R9's sequence-before-legs order. LDG-3287 reorders the compact leg-column installation accordingly, preserving every economic value and publication boundary. The remapped runtime predicate checks book/compact rows, sequence, legs, positions, cash. This is a product correction, not an oracle adjustment.

If B is selected, the maintainer's amendment must replace R9's first ordering sentences with exactly:

> Failed candidate calculation changes no handler state. P4 installs the successful book, reserves/writes compact owned rows including their leg columns, advances accepted sequence/time metadata and event sequence, then installs lot-derived positions and ordered cash, in that order.

Keep the remainder of R9, including P5 commitment and leg visibility, unchanged. Replace the seed's unresolved finding with:

> The maintainer's explicit pending-R9 amendment permits compact leg columns before sequence advance. R168 checks book/rows with legs, sequence, positions, cash through actual state observations. LDG-3286 records this authority and the comparator remap before workstream 49.

S5. Required: connect the probed body to installed production code and make cache invalidation include the source.

Claim: same source text is a defensible stage-test convention; the seed overstates equivalence without specifying the checks that connect plain source, installed bytecode and the cached probe.

Evidence: loop.R:1461-1469 compiles the plain body once into a distinct object. The production debug-off seat does not read the plain function again. Seed:246-247 caches by probe specification alone. Changing the plain body or a product mutant while reusing the specification can therefore leave either production or the cached probe stale. Seed:274-277 dismisses the extra frame based on direct caller inspection only, while interface:1439-1453 and the coding style's hashed-frame caveat also cover indirect inspection and retained environments. The existing hashed-frame witness separately checks dispatch/frame/bytecode and return/on.exit/error behavior; its header at parity/hashed_frame_witness.R:1-32 does not establish arbitrary probe transformations transparent.

Consequence: a freshly rebuilt probe can pass while stale installed bytecode fails; a stale cached probe can ignore a new product fault. Conversely, wrapper-induced caller/promise/condition differences can fail a correct seat. Fired/silent checks do not distinguish these cases.

Exact replacement for Section 4.2's "What it does not prove" paragraph:

> S2 tests a transformed copy of the current namespace plain body. It does not execute or prove the installed seat or installed bytecode. LDG-3287/3292 must establish that the installed bytecode was built from that exact plain body, and separately prove production dispatch, hashed frame and unwinding. Cache a probe only under the current body, formals, namespace environment and complete probe specification, including its recorder callbacks; any source or mutation change invalidates it. Mutation demonstrations change the product body before building the probe, and keep any compiled product artifact coherent with that mutation when claiming installed-path coverage. A mutant must reach its declared semantic detector; an anchor/build error is not detection. No-action probes are compared with the unmocked seat on the row's fixture, including its result/effects or condition class/message and cleanup, in both modes. Probe wrappers preserve the original closure's lexical environment, force the captured closure before rebinding its name, forward arguments and return values, and let the same error condition propagate through calling handlers. Audit indirect caller inspection and retained environments as well as direct calls; differences beyond the existing call/frame exclusions need their own disposition. Neither this helper nor its compiler belongs in R/.

S6. Required: the helper does not currently express R010, and closure-level fired checks do not prove inner-point reach.

Claim: the stated API handles named closure bodies, not envelope-level initializations; it also verifies closure events but not all configured mark/replace sites or relevant branches.

Evidence: seed:235-240 and :260-262 require a closure name. R010 replaces fcap<-1024L at loop.R:314, which is at the envelope top level (review_probe.txt finds one such top-level statement). Seed:263-266 permits a wrapped P3 to fire without its conditional next_col mark ever firing, as the hold case in fold_probe.txt demonstrates. Seed:281-284 says extra comparator context calls are exposed, but the specified fired check is only >0, not an exact count. R147 and R172 also need positive evidence of skip/stop branches, beyond P5/P3 entries.

Consequence: the promised R010 seam has no legal scope, and a wrong fixture or an unexecuted replacement can look like a tested claim.

Exact addition to Section 4.2 after its helper interface:

> An explicit envelope scope addresses top-level statements outside nested function definitions; R010 uses it for fcap initialization. Named closure scopes and top-level package-function scopes remain distinct. The helper validates anchor multiplicity before execution, then each block separately asserts the runtime count of every configured observation and injection site, with expected zero allowed only for a declared negative observation whose enclosing window actually ran and whose positive control reaches the detector. Branch predicates identify the required skip, stop, fill or decision population and require it to be nonempty. Context-call counts use decided pulses after comparator retirement, not merely fired>0. Record copied declared seat-result fields as well, so R171/R191 can inspect the actual returned equity carrier. The helper's own checks cover unknown scopes, missing/duplicate anchors, missing marks, forced closure capture, error recording and restoration after errors.

S7. Required: mget/as.list is not the promised frozen snapshot.

Claim: the prescribed copy is shallow and can retain live nested environments, including environments inside a list-valued context.

Evidence: seed:251-256 equates mget/as.list with N4. loop.R:423-449 constructs contexts containing .pulse_lookup, its cache and pulse_notes environments. review_probe.txt records a nested environment with as.list, mutates the source, and reads 2 from the supposed before snapshot after it originally held 1. Pulse-plumbing R13 at :222 requires freezing captured values; the existing C13b helper at test-ws4a-carrier.R:2602-2605 deliberately uses a deep copy.

Consequence: before/error records can change together and conceal a by-reference write; retained R140 observations can observe a later state instead of the captured boundary.

Exact replacement for Section 4.2 item 5's copying sentences:

> Resolve every declared name in its stated scope with inherits=FALSE and fail if it is absent. Freeze the observation immediately, preserving the types and attributes the row compares. Bare atomic vectors and lists without reference-valued descendants may use R value semantics; recursively snapshot declared environment contents or use a row-specific projection/deep-copy adapter for reference-bearing values. Do not retain live environments, function environments or external pointers as historical observations. A value unsupported by the declared snapshot adapter fails the helper. Boundary callbacks may inspect live values synchronously for injection or projection; only their frozen observation results enter the record. A helper control mutates nested source state after capture and proves the earlier observation unchanged.

S8. Required: choose a concrete R113 remap and allow justified silent S1 counters.

Claim: flagging the vacuous planner half is correct, but leaving two alternatives does not settle the accepted mapping. The global S1 rule also forbids its intentional zero-call observation.

Evidence: seed:553-568 leaves fixture modification or an actionable mark to LDG-3286. The existing strategy at test-strategy-schedule.R:829-834 holds on every decision. The block's exact stage/history counts are at :847-852. S1's rule at seed:185-187 requires every mock to run. An actionable mark alone does not reject a planner unnecessarily called with an empty actionable set on a skip pulse.

Consequence: implementation either relaxes S1 ad hoc, changes the fixture without a settled reason, or replaces the bypass claim with a weaker empty-target claim.

Exact replacement for R113's open finding:

> Keep the existing hold fixture. Mark P3 after actionable is computed, recording i and actionable for every pulse, and correlate it with P2's copied skip result. Assert P1/P4/P5 counts equal pulse_count; strategy, non-skip P2 exits and history-view counts equal decision_pulse_count; skip exits equal scheduled_skip_count. Require both decision and skip populations. Observe the planner with an explicitly silent S1 counter on the clean hold run, and require zero planner calls on every skip pulse. Keep both named skip mutations, and add a control that invokes the planner on a skip with an empty actionable set: it must fail the zero-call predicate even though actionable stays empty. The changed-target witness must reach its planner call, and removing the skip branch must fail the strategy/decision counts. No fixture replacement is needed.

Exact replacement for the S1 assertion rule:

> A positive S1 observation must fire, with an exact count where contracted. A declared absence observation may have zero calls only when its enclosing window and required population were independently observed and a registered positive control makes that counter fire and fails the intended predicate. Unexpected silence fails. Wrapping mocks return the original value unless the row explicitly injects a change.

S9. Required: R172's mutant must have an exact mapped oracle, not merely differ from clean.

Claim: absence of a stop-application function does not prevent an exact counter for the specified mutation.

Evidence: test-ws4a-carrier.R:3522-3536 requires clean (2,2,2) and mutant (2,4,4), separately measuring stop applications, stopped rows and counted pulses. Seed:689-695 weakens the mutant to any difference. Its proposed edit changes only P3's processed increment at loop.R:841. For the two stopped folds, that yields (2,2,4): the stop exits and diagnostic rows are unchanged. An arbitrary different counter could instead indicate missed reach or broken instrumentation. P1's valuation stop deliberately does not increment processed (loop.R:590-596); it must not be treated as a counted P3 stop.

Consequence: the proposed predicate can credit the wrong failure and drops the old control for duplicate stopped rows without explaining the replacement.

Exact replacement for R172's remap bullet:

> Keep the clean P3-stop fixture and its exact applications=2L, stopped_rows=2L, counted=2L oracle, with both run and sweep returning the intended incomplete result. The processed-increment mutation must yield exactly applications=2L, stopped_rows=2L, counted=4L; its reason is that lean records the stop row once independently of the scalar increment. Retain a separate duplicate-row control: duplicate the stopped rows at the terminal writer boundary, count them before forwarding, and require the stopped-row predicate to reject exactly four handed stopped rows while applications and counted remain two. Do not credit an unrelated writer/sequence failure. A full run has zero stop exits. Distinguish P1 uncounted valuation stops from P2/P3 counted stops. The deleted caller scan is replaced by the rebuilt stage ownership/write-set check, not a claim about a nonexistent function.

S10. Required: Section 4.3 misses the capture's capacity statement and uses the wrong publish spelling.

Claim: the chosen defaults preserve the inert production behavior, but these are not the only product-bearing hook removals. Boundary proofs must keep their independent capacities and worker reach.

Evidence: loop.R:49-55 defines identity capacity, bound 65536L and publish(fn)=fn(). The actual call at :1054 is hooks$publish(lean_loop_publish), so its replacement is lean_loop_publish(), not an unbound fn(). facts.R:62 separately reads lean_hooks$capacity to set hmax=entry+capacity; facts.R:106-108 uses that total for retaining handlers. Seed:296-302 omits this statement and says R010 lowers bound, whereas its chosen remap lowers fcap. tickets:10188 requires boundary-specific normal/batch-one, prefix, oversized-pulse and terminal-fault proofs; local_mocked_bindings does not propagate to workers.

Consequence: a literal move can retain a retired hook in facts.R or lose the entry-event capacity offset. A single batch-bound injection does not prove the capture's capacity refusal or actual worker batching.

Exact replacement for Section 4.3:

> Hook retirement preserves the inert defaults: in the envelope use `capacity <- as.integer(max_events)`; in the facts-state owner use `facts_state$hmax <- facts_state$entry + as.integer(max_events)`; in loop_publish use `bound <- 65536L`; in run_loop call `loop_publish()` under its name-map name. There is no fn binding at that call site. Other hooks retire under LDG-3285's explicit dispositions. R010 lowers the envelope's fcap initialization; R090 lowers the terminal bound. No production test control remains. LDG-3292 retargets each surviving boundary proof to its actual owner: terminal bound through S2, capture hmax through the top-level function probe, and fill capacity through the envelope scope. Preserve each original boundary's population and refusal, including entry rows in retaining handlers. For worker proofs the runner explicitly installs and restores its test-side transformation in each participating worker and observes the effective bound and actual fold entry there; a parent mock or requested bound is not evidence. Approved dispositions may replace obsolete mechanisms, not silently retire the batch-one or capacity claims.

S11. Required: specify the debug-load failure boundary accurately and reject preloaded worker mismatches before a development reload.

Claim: the environment variable, locked namespace scalar and load-once selection are suitable. They add no ledgr-persisted user control and no second engine. The load-order reasoning is correct, but the class promise and the preloaded development-worker case need repair.

Evidence: review_probe.txt executes R 4.6.1's own loadNamespace runHook implementation. .onLoad occurs before sealNamespace; assignment to an existing namespace binding needs no unlock. However runHook catches a custom ledgr error and raises simpleError,error,condition with a textual load failure, discarding the custom class. Seed:734-741 promises a classed load error without that distinction. R/parallel-workers.R:306 currently calls pkgload::load_all; unlike library on an already-loaded namespace, development reload can rerun .onLoad. A check only after reload cannot establish that a worker originally loaded with another mode was refused, as seed:756-757 promises.

Consequence: an installed invalid-setting test can demand an impossible outer class, and source workers can silently change a mode described as fixed for the process.

Exact replacement for Section 8.2's invalid-value and lifetime wording:

> Parse LEDGR_INTERNAL_DEBUG once per namespace load: unset or "0" is FALSE, "1" is TRUE, and every other value raises ledgr_invalid_internal_debug inside the parser/.onLoad, before any other .onLoad side effects. Direct parser tests assert that class. A fresh installed load must fail with the diagnostic naming the invalid setting; base loadNamespace wraps hook failures, so its outer error is not promised to retain the ledgr class. Assign the scalar to the existing namespace binding before sealing. Its value is fixed for that loaded namespace; later Sys.setenv calls do not change it. Explicit development unload/reload creates a new namespace lifetime. There is no runtime setter and no ledgr storage of this setting.

Exact replacement for Section 8.3's worker-setting paragraph:

> Substitute the parent's observed namespace scalar as a logical constant, never the current environment-variable request. Before library() or pkgload::load_all(), inspect any already-loaded ledgr namespace. Refuse a different observed mode with ledgr_internal_debug_mismatch; reuse a matching namespace after the separate origin check. For an unloaded worker, set the variable to "1" or "0", load the package, then compare its observed scalar to the parent constant and refuse any mismatch. Keep the after-load check in all cases. The installed proof includes clean workers, a preloaded mismatch and a parent whose environment-variable request has changed since load, plus the existing worker-fold assertion and dispatch proofs. Do not reset a daemon's mode by a development reload.

The existing three observations in 8.6 are appropriate when combined with the separate positive fold-entry/frame/bytecode proof. Keep them. No additional maintainer question about the selection channel is needed: any environment variable can be put in a user's startup files, but ledgr is not persisting a configuration control. The proposed internal name is reasonable.

S12. Required: R020's proposed witness is outside its proposed detector.

Claim: facts_accept is the right observation of P1's in-memory acceptance, but it cannot detect a later erroneous terminal transfer by itself.

Evidence: facts.R:80-96 accepts into the capture; terminal emission is a later reader. The original block at test-corporate-action-recovery.R:194 requires two disposition observations and :195-199 checks sibling-only retained returns. The inventory row at census/inventory.csv:21 deliberately moves those two observations from handler append to capture acceptance. Seed:408 instead proposes an extra terminal publication after failure as its witness. That mutation need not change either capture call, the FAILED summary or the retained-return filtering.

Consequence: the block can pass that proposed witness. This is a detector mismatch, not a reason to restore handler publication during P1.

Exact replacement for R020's observation and witness cells:

> Keep the two capture-acceptance observations, the failed-candidate refusal, sibling-only retained returns and the no-rollback assertion. Add an S1 wrapping mock of output_handler's append_event_rows that counts actual terminal DISPOSITION deliveries. On the original two-candidate fixture require two in-memory acceptances and exactly one terminal disposition delivery, belonging to the successful sibling; correlate run IDs from the capture and delivered rows. Proposed witness: run the failed candidate's terminal transfer after the strategy error while still propagating that error. Require its failed-candidate terminal delivery to be observed and rejected by the new terminal counter. The capture mock alone is not claimed to catch this witness.

Row audit, including the requested spot checks:

| Row | Assessment of seam, oracle and witness |
| --- | --- |
| R009 | Context enter is at the right failure boundary: P1 sets valuation at loop.R:567 and strategy is set only at :689, after context creation at :686. The full-list state-update mock remains accounting at :968/:1013. Keep both stored labels and test-only fault classes. Its stage-label witness is relevant; exact context population depends on comparator deletion, not just fired>0. |
| R010 | Fill-record growth is an approved equivalent observation. Capacity two and five fills exercise 2->4->8; removing the grow branch should fail >=2 even if R extends vectors implicitly. It requires the envelope scope in S6, not terminal-bound substitution. Other status/mark/LR-01 assertions stay. |
| R020 | Capture-acceptance S1 preserves the twice-produced disposition claim; alone it misses the proposed terminal witness. S12 adds its missing terminal observation. |
| R024 | S1 at marks_clean can force explicit cells and fills without changing the decoder oracle; P4 combines that result into both classifications at loop.R:866/:878. Keep the compressed-vs-physical comparison, later corruption controls and approved file-census remap. |
| R025 | Direct exact/missing controls map to marks_clean. S1 certification before writer append is adequate for the order half after writer-probe retirement; require positive certification and expansion counts, not only an ordering comparison on empty traces. |
| R040 | Conditional next_col is the correct actual projection point, but the three-capture fixture promise is wrong; S2 repairs the coverage explicitly. |
| R041 | Planner return preserves the seven exact fill comparisons, instrument mapping and cost inputs. It also needs S2 on its own first trade for all five bar fields and volume; first-table placement alone is incomplete. |
| R042 | Planner arguments/return are sufficient. Current-open mutation changes 101 to 100 on the existing fixture and is rejected; retain side, quantity, ledger instrument and position assertions as well as the seed's abbreviated comparisons. |
| R046 | P1/P2 fired and P3/P4/P5 silent is the right negative window. The capture signal must propagate out of P2. Require actual seat entry, unchanged store-row counts, and the continuation mutant reaching P3. |
| R086 | Resolver plus P4 record observation preserves the ordering only when qualified to pulses that plan fills. This fixture has one resolver call total, two fills and one terminal block (test-risk-fold.R:114-158); do not require a resolver call on the later holds. The per-candidate-row resolver mutant violates the exact one-call assertion. |
| R087 | Stage-order wrap is sound; its all-hold planner capture is unreachable. See S2. The frozen name lists stay literal in the companion fold. |
| R088 | P5-exit n_committed is correct. The small real-envelope probe reproduces 2,2,2 in both modes; removing that P5 assignment makes the predicate fail. Keep one terminal flush and the max_pulses final-fill half independently. |
| R089 | Whole-batch lot-fill S1 reaches the multi-row failure; prefix bisection preserves the intended class. Require the injection and the failed/sibling assertions, not just any error. Handler-state publication controls must remain observable, as in S3. |
| R090 | Terminal bound one makes first/later row batches reachable; the factories fault the real methods at facts.R:334/:337. Existing durable rollback and failed-memory-candidate assertions remain relevant on both snapshots. Require fail_at=2 to occur after a successful batch. A transaction-placement mutant is relevant primarily to the durable zero-ledger predicate; memory has no promised private rollback. |
| R107 | P2 exit's result$state_update carries the strategy's recorded current-feature values. Keep original expected vectors and direct-context checks; the next-column projection mutant changes those values. |
| R108 | Same exit point retains the Rd surface oracle and held/empty-axis fixtures. Dropping a required field is an appropriate proposed witness, pending demonstration after the context-builder merge. |
| R109 | Same point retains membership/buyable/masked-target literals and the direct pulse inspection half. A membership-to-buyable mutation is appropriate. |
| R113 | Existing vacuity finding is correct; S8 chooses a complete mapping and preserves the bypass claim, including unnecessary empty planning. |
| R140 | Context exit is before the strategy and can inject both leaks. Observe frozen context values and compare next-bar inputs by pulse, since planner calls need not exist on holds. Keep the static no-history controls; S7 prevents live-context observations changing later. |
| R141 | P2 window plus merged validator counter is right after class-(b) comparator deletion. Exact once-per-decided-pulse counts and the second-call control stay. |
| R143 | Positive P2 window plus zero in-window validator calls is right, including after validation moves into the spec owner. Its direct opening-short refusal remains. |
| R147 | P5's reconciliation expected-cash assignment is a runtime seam, not a text-only replacement. Require at least one positively identified skip, batch=NULL and exact fold-cash equality; +1 must fail that predicate or the named reconciliation refusal, not an unrelated error. The separately rowed empty-plan half remains. |
| R151 | P3 window/counter and terminal recomputation control are appropriate. The stated inline P4 arithmetic witness is caught by the retained static arithmetic scan (test-ws4a-carrier.R:1922-1937), not by the helper-call counter; keep and demonstrate both halves. |
| R152 | S1 capture of nonempty planner fills preserves both bit-exact formulas, a positive sell population and the 1e-9 control. Keep the original nonempty capture-count assertion, not only all(vapply(...)). |
| R162 | NaN injection and P4 calling error handler are correct points; the snapshot/witness reductions are not. See S3. |
| R168 | Correct region, unresolved authority and insufficient marker-only observation. The real early-write probe exposes the gap. See S4. |
| R171 | P1 n_eq delta and actual returned equity prefix are suitable, with valued/stop populations explicit. Removing the whole write block is a better missing-write control than causing [[0]]; keep frozen prefix contents/counts and the static ownership controls. |
| R172 | Stage stop exits are a valid replacement for the deleted application function; preserve separate exact counts for scalar and stopped-row effects. See S9. |
| R191 | Rebuilds the correct P1, stop and terminal boundaries. It also needs actual returned equity carrier capture, active-fold/pulse correlation for stop_at, positive stop injection reach and the consumers' row-handing predicates; S6 and S9 supply these. |
| R132 | Inline markers retain the starting book and both exact opening assertions without a compatibility helper. The seed's invocation predicate and marker multiplicity need S1's corrections. |

There is no missing handling-a row: the 29 distinct IDs are present, with R025 and R087 shared between the design item's tables. R132 is the additional row. The additional omissions are observation capabilities and witness reach, not another unlisted closure row. The current name map correctly keeps the stage closures nested, drops their lean_ prefixes, and deletes the pin/debug context comparators. Apply that map to anchors as well as closure identifiers; do not preserve illustrative lean spellings in switched tests. LDG-3286 must reconcile these findings, infrastructure subjects and exact companion setups before LDG-3291 applies them. LDG-3287 owns the capacity/publish/debug implementation; LDG-3292 owns the installed artifact and actual worker proofs. None is discharged by this review's small development-core probes.

What I checked: the entire seed; Cut 28 and LDG-3284/3285/3286/3287/3291/3292 and their sequencing; cut_review_28 R3/R7 and the first rereview; the design item and all 30 relevant inventory rows; closure name-map rows; pulse-plumbing R1-R4, R9/R13 and Section 4; interface 19.12/19.14; AGENTS.md, design index/governance references, relevant shipped contract rule groups (especially contract-execution-accounting-events and fold evidence), hashed-frame coding guidance and explicit-state spike results; the envelope/kernel/load/harness code and the relevant row blocks and shared detectors. Executed four bounded scripts against the designated installed pin with lean modules overlaid, sequentially: review_probe.R, fold_probe.R, kernel_mutants.R and order_probe.R. Their final outputs are the neighboring .txt files. R emitted startup locale warnings; all four final calls completed successfully. An initial prototype exposed lazy closure capture recursion; the final wrapper forces its captured function before rebinding, and all positive comparisons pass.

What I did not check: no switch exists here to validate as an installed candidate. I did not implement the helper library, demonstrate all registered witnesses, run actual workers or a new installed .onLoad implementation, establish the complete refusal census, or rerun the existing full hashed-frame witness. The R040/087 probes exercise the same hold/actionability shapes through the real envelope, not the full snapshot-backed registered blocks. I did not run timing windows, the full gate, the full suite, package builds or R CMD check, or access E:, ledgr-research or vendor data. I edited no tracked file and made no commit. Only the requested output directory contains new files.
