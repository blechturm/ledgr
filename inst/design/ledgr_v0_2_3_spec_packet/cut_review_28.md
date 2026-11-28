CHANGES_REQUIRED

Mode: Type 2 cut review, independent session, tree 5d94c4335b958aad1c9937e6b8de709e8dd8958b.

Paths below are relative to C:/Users/maxth/ledgr-wt/cut28-review unless stated otherwise. Probe paths are relative to C:/Users/maxth/ledgr-wt/cut28-review-out. No tracked file was edited.

Evidence abbreviations: packet filenames (tickets.yml, macro_plan.md, lean_core_interface.md and the reviews) are under inst/design/ledgr_v0_2_3_spec_packet/. inventory.csv and census/inventory.csv mean dev/lean_core/parity/evidence/ldg3280/census/inventory.csv; cut28_design_item.md is beside that census directory. coverage_matrix.md is under dev/lean_core/parity/evidence/ldg3282/. Bare loop.R, fifo.R and load.R refer to dev/lean_core/; bare parity runner/checker filenames refer to dev/lean_core/parity/. "Pulse-plumbing synthesis" and "seed v2" mean inst/design/rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md and inst/design/rfc/rfc_lean_core_deletion_readiness_v0_2_3_seed_v2.md. reachability_v2.R and compare_v1.R are under dev/spikes/cut28_probe/. contracts.md is inst/design/contracts.md. These abbreviations identify files, not separate authorities.

The accepted direction is represented well. The two-workstream split is sound, the lot kernels belong in this switch, the compiled wrappers stay inert, and the identity break follows the accepted design. The cut needs corrections to its inputs, test mappings and proof requirements before implementation. None of the findings below requires a new maintainer policy choice.

R1. Required: repair the reachability model before making it the deletion authority.

Claim: the recorded totals reproduce, but the model incorrectly calls live functions unreached. Its comparison also reports only a filtered subset of class changes.

Evidence:

- dev/spikes/cut28_probe/reachability_v2.R:35 builds a new function with no formals, and :41 passes only body(f). Default-argument dependencies disappear. The earlier dev/spikes/switch_probe/reachability.R:27 analyzes the complete function instead.
- R/db-schema-current.R:414 has definition = ledgr_current_schema_definition(); R/store-gate.R:222 calls ledgr_current_schema_statements() with that default. Nevertheless, dev/spikes/cut28_probe/out/reachability_v2.csv:1989 calls the schema definition unreached today.
- review_probe.R and review_probe.txt:29 show the omitted default edges. Restoring those edges makes five supposedly unreached functions reachable: ledgr_current_schema_definition, ledgr_current_schema_catalogue, ledgr_schema_render_current, ledgr_session_open_rows and ledgr_print_ts_utc_mode. The actual installed schema helper returns 43 statements (review_probe.txt:40).
- compare_v1.R:12 filters before counting changed classes. Across the complete tables there are 180 changes: 162 unreached-to-kept, 14 kept-to-old-fold/debug-only, and four kept-to-unreached (review_probe.txt:17). Those four include the live schema/session helpers above. Thus "14 functions changed class" is not the complete comparison.
- reachability_v2.R:85 unions references from every lean function, rather than propagating production/debug reach through lean calls. Debug-only helpers are treated as production roots. Removing five such roots did not change these particular package totals (review_probe.txt:13), so I do not claim another numerical error from that limitation.
- The proposed final rerun still loads the pin namespace and sources the seven dev modules (:25, :45, :111). Those modules are deleted from that location by LDG-3287. It cannot verify the final installed namespace unchanged.

Consequence: the cut routes live code to later deletion work, understates the reconciliation population, and has no executable final deleted-set comparison unless the successor script is specified. A passing frozen suite does not make these graph edges unnecessary.

Exact replacement for LDG-3285's first and last acceptance items:

> The reachability script analyzes complete function definitions, including defaults and nested closures, with exports, registered S3 methods and load hooks as roots. It propagates production and debug reach through lean helpers, retaining production branches such as .lean_debug || x. Captured/rebound functions and string/dynamic calls are accounted for or explicitly marked unresolved; unresolved deletion candidates block the switch. Controls cover an invoked default, an S3 root, a debug-only helper and a condition that also runs in production. Commit the complete before/after class comparison before applying a deletion-related filter.
>
> Before workstream 49, freeze the baseline function inventory, classifications, name map and planned deletions. A successor checker compares that baseline with the final installed candidate and its R/ sources through the name map, without sourcing deleted dev modules or measuring the pin as the candidate. It verifies every retained/moved owner and every actual deletion; unexplained differences block acceptance.

Replace measured_input(b)'s conclusions with:

> The committed v2 probe reports 42 old-fold-only functions (2,005 lines), five debug-only functions (87 lines) and 47 unreached functions (1,446 lines). These are reproducible model outputs, not a validated deletion list: the cut review found omitted default dependencies. The 14 reported deltas are the deletion/debug-related subset of the comparison. LDG-3285 corrects the graph and records the complete comparison before LDG-3286 uses it. Decisions 4, out_of_scope and LDG-3285 route only the corrected, verified unreached set to later work.

Also replace measured_input(c)'s last sentence with:

> The older six-module switch probe estimated about 2,370 added production lines (dev/spikes/switch_probe/README.md:76); that is not a current census of those modules plus prepare.R. LDG-3285 records the current moved and deleted code by file.

R2. Required: give the outstanding refusal census an acceptance owner.

Claim: classifying every lean debug site and the named merge dependencies does not discharge the explicitly outstanding refusal inventory.

Evidence: pulse-plumbing synthesis:248 says a repository-wide exhaustive refusal inventory remains unverified and is a switch-cut gate. Its Section 4 separates external validation, economic refusals and internal assertions. LDG-3285 (tickets.yml:10030) inventories functions and .lean_debug sites; LDG-3291 (:10137) assigns module-property tests. Neither requires the outstanding refusal census. Seed v2:243 also forbids deleting a function still needed by a refusal or debug assertion. This matters especially when the new lot boundary serves import and replay as well as the fold (inst/design/contracts.md:306; inst/design/rfc/rfc_lean_core_deletion_readiness_v0_2_3_addendum.md:35).

Consequence: the proposed acceptance items can all pass while an uncensused refusal is lost or moved to debug because its function looks internal. The class names alone do not establish whether an input is external.

Exact additional LDG-3285 acceptance item:

> Discharge pulse-plumbing Section 4's outstanding refusal census across R/ and the lean code being promoted. For each refusal/assertion site record its owner and callers, external or internal input boundary, production/debug/retired disposition, authority, class and observable ordering, and existing witness or permitted verbatim-code proof. Reconcile this census with the deletion/merge list, LR-01 to LR-29 and the Section 4 module-property owners. Retired assertions require their accepted authority; retained external and economic refusals must remain reachable at the required boundary. An unclassified site or unsupported removal blocks the switch. Workstream 49 verifies these dispositions against the final code; the Type 1 close review checks O5's verbatim moves without requiring new witness families where seed v2 expressly uses a diff.

R3. Required: reconcile changed implementations as well as changed classes; R132 cannot stay unchanged.

Claim: the kernel merge preserves the numerical rule, but it does not preserve the registered detector. The supplement must cover all routed changes, including rows that already exist and functions whose names/classes stay the same.

Evidence:

- census/inventory.csv:133 says R132 is resolved by the merge and "The block is unchanged." The block at tests/testthat/test-ws4a-carrier.R:408 mocks ledgr_lot_add_realized, rejects two opening-step mutants, and requires one helper call on a fill (:445).
- fifo.R:266 and :422 perform the compensated updates inline. review_probe.txt:49 executes the real old and lean bodies on the unchanged D7 starting book: both opening and fill results are identical, but the old fill calls the helper once and the lean fill calls it zero times. Keeping an unused helper would not repair the detector.
- LDG-3286 (tickets.yml:10047) emphasizes changed reachability classes, and :10048 adds rows only where no row already covers the block. R132 already has a row and its package owner remains kept. R026's existing field-list promise also changes beyond its three approved retirements (inventory.csv:27; LDG-3290 at tickets.yml:10118). R150 still says ledgr_write_fill_events is unchanged (inventory.csv:151), although this cut deletes it.
- The supplement's enumerated list does not explicitly include A H9/B H4's rejection record, A H10's terminal indexes, B H12's stage-state tooling, or A H1's provenance changes. Any may affect an existing detector rather than create an unrowed block.
- LDG-3284 says 22 internal rows and eight top-level rows (tickets.yml:10015). The referenced current design item actually has 24 internal entries and seven top-level entries, with overlap (review_probe.txt:53; cut28_design_item.md:56 and :72).

Consequence: applying the approved rows literally cannot produce a passing, equally strong D7 witness. "Stops and returns to the maintainer" is a useful safeguard, but this is an already discoverable inconsistency that workstream 48 should settle before switch implementation.

Exact replacement for LDG-3286's first two acceptance items:

> Reconcile every existing LDG-3280 row against the final planned owners, signatures, bodies, validation placement and source anchors, as well as the complete reachability comparison and name map. An unchanged package name or reachability class is not evidence that the detector still applies. Correct or confirm each affected row with its reason; this includes R026, R043, R132, R135, R150 and all affected helpers, scan sets and registry fields. Preserve row IDs and approved semantic oracles.
>
> The census covers every Cut 28 change: seed v2, all addendum classifications, all holistic findings routed here (including provenance, rejection storage, terminal indexes and stage-state tooling), retirements, rename and the one lot kernel. Add R198 onward only for subjects not already rowed; reconcile existing rows otherwise. Every listed change has affected rows or an explicit source/caller-census result showing no test change is needed.
>
> R132 receives a representation remap for the merged kernel. Retain its starting book, exact realized-value/compensation assertions, both opening-step witnesses including the discarded-step witness, and the one-step fill claim. LDG-3284 settles any observation point needed to detect the merged kernel's inline steps; the unchanged block is not assumed applicable merely because the package operation names survive. Demonstrate the remapped block passing and rejecting each registered witness on the final kernel. Do not keep a compatibility helper solely to satisfy the old mock. R135 lists every final kernel function it actually scans, including simple/general implementations, through the name map.

Replace LDG-3284's numerical parentheticals with:

> Use the current design item's row lists, reconciled by LDG-3286; its current tables have seven top-level entries and 24 internal entries, with rows shared between tables. The accepted design lists every distinct row and every required observation, including R132's corrected detector.

R4. Required: settle retired proof cases before requiring every recorded case to compare.

Claim: the accepted-differences list is not closed over the machinery this cut retires, and the checker cannot express a retired case as currently written.

Evidence:

- LDG-3287 deletes the hook/backstop seams and class (b) comparators (tickets.yml:10065). LDG-3288 then requires cut18_pin.rds to match without unlisted differences (:10083); decision 11 and LDG-3292 enumerate identity/format, feature digest, reader fees and Q3 (:10151).
- coverage_matrix.md:81 explicitly says the backstop/checkpoint recordings remain evidence but leave O1 as listed differences. The committed oracle_tables.csv includes worker backstop workloads as well as witness_backstop*, witness_caught_backstop*, witness_caught_rethrow* and the checkpoint cases.
- cut18_witness.R:355 has six DBG cases whose subject is lean_debug_same itself, not a merged product rule. That comparator is among the retired second-implementation comparisons. They cannot simply be retargeted to merged functions.
- oracle_check.R:83 and :98 unconditionally fail missing tables/cases before consulting --accepted. A digest acceptance cannot authorize a retired case's absence. The source loader used by these runners also retires.

Consequence: literal O1/O4 cannot pass after the specified deletions. An implementer must either resurrect retired machinery, fabricate unchanged outputs, or invent exclusions during the proof. None is an accepted switch plan.

Exact addition to LDG-3285, with execution owned by LDG-3292:

> Extend the existing LDG-3282 coverage matrix with an approved disposition for every recorded workload, case and registered fault whose harness subject or callable retires. Classify it as compare unchanged, compare under an enumerated semantic difference, retarget to a named production witness, or retire solely as a test of deleted harness machinery. Include worker backstops, caught/rethrow backstops, checkpoint-control cases and all six DBG cases. Preserve the original records and integrity manifest. DBG tests may exercise a comparator retained only in parity tooling; they must not force that comparator back into production.
>
> Before workstream 49 starts, specify the exact surviving comparison population and checker treatment of approved retirements. The checker validates the complete original record archive and the disposition table, then requires every surviving candidate output exactly once; an unlisted omission, extra retirement or unused disposition fails. It does not copy pin outputs to stand in for an unexecuted candidate. Surviving RNG, rollback, exception and prefix claims from retired harness workloads receive named replacement witnesses before merge.

Replace the closed list in decision 11 and LDG-3292 with:

> The allowed changes are the enumerated identity/format, feature-version, reader-fee and Q3 differences, plus the individually approved harness-case dispositions in the coverage matrix. Retirements are separate from value acceptances. Any further difference requires its own authority and review before the frozen final run; it is not admitted by adding an arbitrary digest during that run.

R5. Required: constrain accepted differences inside an accepted table.

Claim: a table digest freezes a candidate result but does not prove that only the authorized fields changed.

Evidence: oracle_check.R:57 accepts an entire table when its supplied digest matches and its authority string is nonempty. It does not inspect the changed fields or resolve the authority. The synthetic accepted_scope_probe.R changes a feature-version cell and an unrelated numeric cell in the same table. Running the actual checker gives ORACLE CHECK PASS; accepted_scope/check.csv:2 records ACCEPTED with authority "feature_engine_version only". This is a checker-scope demonstration, not a claim about a real recorded workload.

Consequence: LDG-3292 can accept an unintended economic change inside a table already changing for identity or fees. The unused-acceptance control does not close that hole. Independent invariants need not catch a self-consistent wrong value.

Exact additional LDG-3292 acceptance item:

> Before accepting a differing table or condition, verify its complete ordered diff against the named authority. Record the exact affected keys/fields and the independently specified transformation or expected condition; all other fields, values, types, order and populations remain identical. Identity changes must be consistent across dependent fields; fee changes must follow the one split rule. A whole-table digest is retained as an integrity check after this scoped comparison, not as authorization for arbitrary table contents. Freeze these acceptances before mutation runs and never regenerate them from mutated output. Controls must reject an unrelated changed cell in an otherwise legitimately accepted table, an unknown authority, a wrong digest and an unused acceptance.

R6. Required: preserve the non-table and boundary proofs when rehosting the gate.

Claim: O1's output comparison and O6's requirement that every variant make oracle_check.R fail omit existing checks that deliberately catch faults even when public tables match. Several surviving proof families have no final-candidate acceptance owner.

Evidence:

- interface Section 19.14, lean_core_interface.md:1667, explicitly requires a worker-origin check in the surviving harness. Pulse-plumbing R1 (:89) requires workers' debug mode to be set explicitly. Neither appears in the Cut 28 acceptance items.
- loop_parity.R:478 has worker-record faults; :513 explains worker-local signals that matter even with identical public tables. Its checks at :782 distinguish worker faults from table differences, and :724/:799 verify branch/frozen-path reach. tickets.yml:10152 instead requires each gate variant to make the table checker fail.
- LDG-3283 required and recorded batch-one/inert paths, preparation checks/edges/digests, planner parity and mutations, dispatch and hashed-frame proofs (tickets.yml:9983; evidence/ldg3283/README.md:20 and :60). Moving modules, merging owners and changing terminal indexing can invalidate those checks without changing a normal gate table. The Cut 28 tickets do not map these proofs onto the final installed code.
- The private H1 preparation check is explicitly still a switch blocker, with the maintainer, in evidence/ldg3283/README.md:123. LDG-3292 names the private Sharadar reference but not this preparation check.
- A H9 explicitly requires a rejection-heavy workload (holistic_review_codex.md:86). LDG-3290 merely requires existing gate workloads to remain identical.

Consequence: a wrong worker build, missing worker assertions, an unexercised path, or a broken small-batch terminal boundary can pass the proposed table-only proof. Broadly promising to rehost the variants does not specify how to preserve their independent signals.

Exact replacement for LDG-3292's O6 wording and additional acceptance items:

> Rehost every surviving registered gate, cut18, FIFO and planner fault on the installed candidate. The coverage matrix names each fault's final mutation site, reach predicate and intended detector. Output-changing faults must fail oracle comparison using the same frozen acceptances as the positive run. Mechanism/worker faults must fail their independent detector even when tables remain identical. Unreached mutations, missing/duplicate worker records and unrelated errors do not count as detection; retired harness-only faults require R4's explicit disposition.
>
> The positive runner verifies candidate origin and actual fold entry in parent and workers, explicit debug mode in every worker, and the required workload/path predicates. A retained debug-only assertion is shown firing in an actual worker. Missing/wrong-build/wrong-debug observations fail closed. No worker performs persistent writes.
>
> Map and rerun the surviving preparation boundary/refusal, hydration-chunk, edge and digest proofs; planner and dispatch witnesses; and the boundary-specific batch-one/normal-bound proofs on the final installed package. Preserve durable and memory failure-prefix coverage, oversized pulses, committed-prefix reads, first/middle/final terminal faults and their existing controls. Retarget an obsolete mechanism only through an approved disposition; retain its semantic witness. Add or identify a rejection-heavy growth witness for the new record and verify its used prefix and ordering. O8's four remaining D3 rows stay separately witnessed or explicitly dispositioned.
>
> O2 includes both the private Sharadar reference and the outstanding private H1 preparation check, run by the maintainer on the pin and final candidate, with the result recorded before merge. The listed resource gates retain their original pass criteria or explicit maintainer disposition. Decision 12 means no new timing or memory budget; it does not waive these deferred resource gates. Cheap checks run per change and the complete final proof set runs once after the code and approved mappings settle.

R7. Required: ticket the install-time hashed body and the package debug mechanism.

Claim: citing interface 19.12 is not an acceptance item for its outstanding installation obligation. Deleting load.R also deletes the only current owner of .lean_debug.

Evidence: macro_plan.md:1348 assigns compilation at package installation to the switch; lean_core_interface.md:1466 requires install-time compilation, removal of the topLevelEnvironment workaround and a step-through plain debug path. loop.R:1461 still compiles the body using that workaround; :1468 selects the plain path through .lean_debug. load.R:51 supplies that flag today and LDG-3287 deletes the loader. hashed_frame_witness.R:1 describes the distinct frame, dispatch, compiled-with-assertions and unwinding proofs. LDG-3287 currently only says to move modules; the final-proof ticket names none of these obligations.

Consequence: a literal move could retain the development compiler workaround, leave the debug flag undefined, or make both requested debug runs use the same path. Successful ordinary parity would not establish the accepted production execution mechanism.

Exact additions to LDG-3284 and LDG-3287, respectively:

> The seed also specifies how the installed package's internal debug mode is initialized and selected in parent and worker processes after load.R retires. It preserves assertions-only behavior, the plain step-through path and the production hashed path. It introduces no persisted user control or second execution engine. The proof observes the selected mode; requesting debug on is not itself evidence that assertions ran.
>
> Discharge interface 19.12: the installed package contains the compiled envelope body produced at installation, removes the development topLevelEnvironment workaround, uses the hashed frame in production and retains the plain function for debugging. A fresh-process installed-package proof verifies the bytecode, frame type and dispatch in both modes, with no compilation at namespace load or fold entry. Rehost the hashed-frame witness, including the compiled body with retained assertions enabled, its discriminating faults and the return/on.exit/error-unwinding checks. Its approved expected differences remain limited to the existing call/frame-inspection exclusions. LDG-3292 owns this final proof.

What I checked and what I did not

I traced Cut 28 and its workstream reviews/tickets against Cut 27's method and amendments, the macro switch obligations and planning rules, fold synthesis Sections 5-6, pulse-plumbing Sections 4-7 and amendments, seed v2/addendum 1, the rules ledger, interface Sections 19.10/19.12/19.14/19.15, both holistic reviews, the inventory review and both re-reviews, the inventory/registry/design-item files, and O1-O8. I read the seven lean modules and relevant old fold/carrier/phase, lot, execution-spec, runner, preparation, schema, identity and reader code against the contract rule groups. I used source/caller checks and small executions to challenge the inputs rather than relying on earlier PASS verdicts.

The main routing is correct. O3's recorded FIFO corpus, simple cases, population check and required opening/disposition extension are the right kernel proof; R3 concerns the registered D7 detector, not a numerical mismatch found in the kernel. O4/O5 preserve the seed's proof distinction. O7 is explicitly owned here, which closes its previous optional routing. The two holistic reviews have maintainer dispositions: the switch findings are here and the remaining package cleanup is owned by the later cut. The store-write levers, compiled FIFO implementation, test rebuild and later product cleanup remain outside this cut.

The package prefix and one name map are reasonable. The map must resolve final owners rather than blindly prefix every identifier: the probe lists collisions with existing package names, including the public ledgr_cost_steps (R/cost-model.R:120), while the lean extractor itself retires at the cost merge. The accepted merge/retirement classification resolves that case; it does not authorize replacing the public constructor. The map cannot establish that an old test detector still applies, as R132 demonstrates.

Decision 7 correctly calls for identity rule 6, the then-current store successor, dependent identity fixtures, old-artifact refusals and no compatibility fallback. It also carries checkpoint, telemetry and staging retirements and the reader fee split. No additional public retirement is proposed by this review. The open work is the exact source census and corresponding witnesses, not another compatibility decision.

Workstream 48 can settle the designs, classifications, before/after mappings and named final-code gates without changing R/ or tests/. Scratch demonstrations are compatible with that boundary. It must not claim implementation-dependent gates already passed. Workstream 49 can use intermediate branch revisions and tiered checks, then merge once after the final proof and review. An intermediate ticket close must not authorize a partial release-branch merge.

Measured_input(a)'s 3,585 tables, 1,366 tests and 39 failing blocks are traceable to tickets.yml:9992, :9927 and the committed LDG-3280/3283 records. The 197-row inventory is present. The v2 totals and filtered 14/9 deltas reproduce, subject to R1. The 304/about-100/about-320/about-135 estimates are traceable to holistic review B's H1-H3; the approximately 2,370 figure is traceable to switch_probe/README.md:76, but its attribution to the current seven-module move is unsupported. The seam counts are corrected in R3. I did not treat any of these source-size estimates as a performance result.

Executions: reachability_v2.R and compare_v1.R against the designated installed pin; review_probe.R for complete-vs-body dependency edges, full class changes, D7 behavior and seam/name census; accepted_scope_probe.R followed by the real oracle checker on its explicitly synthetic records. The v2 CSV has the same records as the committed CSV after sorting by function, with a local row-order difference; lean_functions.csv reproduces exactly. R emitted locale/codetools warnings; the probes completed successfully. Their scripts and outputs remain only in the output directory.

I did not implement the switch, edit tracked files, run timing windows, the full gate, the full suite, package builds or R CMD check. I did not run resource gates, private H1/Sharadar checks or access vendor data, E: or ledgr-research. This is a cut-design verdict, not switch acceptance or resource certification. No commit was made.
