CHANGES_REQUIRED
Mode: Type 2 focused re-review of Cut 29, re-review 1; independent fresh session, neither cut author nor round-1 reviewer.

Reviewed e94ae980af12a7bb4ff76a2dff690bfc1b03e393 against the round-1 reviewed tree 32d10a68 and cut_review_29.md. R1-R8's requested substance is applied. Three older safeguards disappeared when whole passages were replaced; N1-N3 restore them without changing the accepted direction. N4 is an advisory clarification to contain process cost. No new maintainer preference decision is needed for these patches.

All line references below are to e94ae980 unless a different revision is named. T means inst/design/ledgr_v0_2_3_spec_packet/tickets.yml. Quotations are excerpts; the cited passages were read in full.

R1: resolved as requested.

- Decision 2, T:5317: "Before run 1, commit a block inventory of the fold-core contract scope"; T:5321: "the traced envelope-entry list as a cross-check, including worker entries; it does not define the scope"; T:5325: "Preserve each fault's registered debug setting, host, publication bound and detector"; T:5327: an unanchorable current fault "stops its retirement proof until the maintainer accepts a specific disposition". The passage includes direct module/pre-entry tests, mixed-file separation and separate worker-channel detectors.
- LDG-3294, T:10612-10613, repeats the fault disposition and full inventory/conditions requirement: "Layout changes alone do not retire a fault."
- Workstream 50 close, T:5995: "The fold-core contract inventory is complete against decision 2's scope and is not defined by envelope entry" and each fault is re-anchored or stopped, then run under its registered conditions.
- Sequencing, T:5505, places "the scope inventory" before run 1 and before rewriting. Decision 11 and LDG-3294's baseline acceptance use that scope, rather than whole mixed files. N2 concerns an additional old isolation clause lost during replacement, not R1's requested scope correction.

R2: resolved as requested.

- LDG-3294, T:10614: "The clean selected suite passes before mutation"; run 1 distinguishes "attributable detections, unrelated failures and unreached faults; only attributable detections count". It excludes mutation/harness failures, reuses the two controls and preserves originating IDs/aliases.
- Decision 8, T:5419-5432: LDG-3297 prepares replacements without deletion; LDG-3298 finishes the remainder; run 2 excludes "every block scheduled for retirement" and can stop at "the first attributable detection", recording block, signal and reach. Deletion waits for both fault and claim proofs; a credited-detector/selection change invalidates its affected proof.
- LDG-3297, T:10665: "No old fold-core block is deleted in this ticket." LDG-3298, T:10681-10682, owns the final-selection run 2 and subsequent deletion. This is a coherent relocation from LDG-3297; LDG-3299 depends on LDG-3298 and validates the final tree at T:10696.
- Workstream 50 close, T:5995, requires qualification and the attribution controls. Workstream 52 close, T:6009: "Run 2 ran on the final surviving selection and every old fold-core block was deleted only after it and the claim proof".
- Sequencing, T:5512-5514: "pruning the rest, then run 2 on the final surviving selection, then the deletion". N3 identifies a separate pre-existing reference-pass condition dropped while making this correction.

R3: resolved as requested.

- Decision 2, T:5311-5316, and LDG-3294, T:10612: "O6 CAUGHT product faults, item 6's registered product faults, and the four registered O8 faults"; "no generated batch or newly invented fault is required"; controls remain separate. Workstream 50 close, T:5995, checks every selected fault and registered conditions.
- Decision 5, T:5377-5381: "Negative witnesses cover registered claims, including violated positive invariants and ownership/order/atomicity rules; they are not limited to refusals." Refusals retain class and literal message assertions.
- Decision 8, T:5433-5441, and LDG-3297, T:10664, identify the assertion, input and independent oracle for each original claim's scope: "An ID resolving and a block executing are necessary but are not detection proof." Unsupported preservation retains the smallest existing detector; narrowing/retirement needs an accepted reason.
- LDG-3296, T:10647: "Validate the shared conservation and lookahead checkers once with the existing O7 corruption and peeking controls"; "do not add a recurring fault exercise." This is a sensible earlier owner for the shared-checker validation.
- Workstream 51 close, T:6002, checks the first file's three layers. Workstream 52 close, T:6009, checks the claim proof before deletion. Sequencing puts checker construction before extension and the claim mapping before retirement.

R4: resolved as requested.

- Decision 5, T:5370-5374, names pin 7f65733f and routes accepted differences to LDG-3296.
- LDG-3296, T:10648: "Commit only the small selected reference values needed by the named fixtures", with pin, workload, projection, digest, canonicalization/exclusions and exact extraction/regeneration command. Inputs/scenario must match the record; the command cannot use the guarded implementation. Each changed output names authority and exact transformation; "A whole changed table is not exempt. Demonstrate that changing an unaccepted cell fails." No whole-corpus import or local retrieval dependency is required.
- LDG-3297, T:10663: "LDG-3296's reference-fixture rule applies to every reference value."
- LDG-3295, T:10632, owns the external-anchor part: retained coverage and owners of the pin successor, private v0.2.2 reference and dense oracle; dense repair stays with WS3; A0's anchor role retires while unrelated negative proofs remain accounted for. Putting this in the disposition ticket is consistent with the requested disposition-table requirement. The out-of-scope entry, T:5521-5523, agrees.
- Workstream 51 close, T:6002: "frozen pin records with their provenance and scoped transformations, never from the code under test, and an unaccepted cell change fails". Workstream 52 inherits the rule through LDG-3297 and checks the accepted form and disposition table at T:6009. Sequencing retains the first-file acceptance before copying.

R5: resolved as requested.

- Decision 6, T:5386-5389, retains "Every test gets its own copy through the helper". T:5393-5411 adds closed-master publication, process-local temp ownership, never-reused absolute paths, checked copy success, immediate cleanup, permission restoration, fresh tamper paths, resource closure on success/failure, scenario-specific cached frames, and worker ownership/value transport. T:5405: "changed inputs, strategy/configuration, fault or debug mode execute afresh".
- LDG-3296, T:10645, applies decision 6 "in full" and requires the fresh-path tamper, used-path counterexample, failure cleanup, tiny Windows two-worker demonstration and existing isolated-CRAN mode.
- Workstream 51 close, T:6002, explicitly checks never-reused paths and failure cleanup. Sequencing, T:5508-5511, retains the early full-suite check for the new helper before extension. N4 only limits an ambiguous extra interpretation of the close-review wording; it does not remove these demonstrations.

R6: resolved as requested.

- Decision 4, T:5359-5367: declarations maintain converted links, claims.yml unconverted links; the existing control plane consumes "one normalized claims view, with exactly one logical record per immutable claim ID", including mixed claims. The index is derived, and existing LTB IDs remain resolvable after moves/renames. Scope, owner and promised profile must resolve in that view.
- LDG-3296, T:10646, requires the real profile runner before acceptance, all named synthetic rejection cases, a valid mixed claim and reporter reconciliation after a move. T:10649 includes the claims view and generator in the independent Codex review and maintainer line review.
- Workstream 51 close, T:6002: "the one normalized claims view runs in the real profile runner with its rejection cases demonstrated".
- Decision 7, sequencing and LDG-3297, T:5412-5418, T:5508-5511 and T:10663, put this transition before copying. LDG-3298, T:10679, routes later conversions through the same view. No second claims authority is introduced.

R7: resolved as requested.

- Decision 11, T:5472-5490, freezes the counting rule first, counts maintained test logic/metadata wherever located, includes the generated index in physical totals, reports data bytes and one-off tools separately, allocates shared code once and excludes unrelated mixed-file blocks from the fold baseline. It requires both aggregate shrinkage and tests below R/, plus scoped fold shrinkage; measured exceptions need a named maintainer decision.
- LDG-3294, T:10615, freezes these baselines before rewriting; LDG-3299, T:10694, checks both final inequalities and the complete before/after counts. Moving the final fold-budget check here from LDG-3297 is coherent with the later retirement.
- LDG-3295, T:10631: each kept/merged block identifies its rule/defect, independent oracle and uniquely detected behavior; "Separate registrations of the same behavior do not establish uniqueness." Governance checks get an explicit disposition.
- Workstream 50 close, T:5995, checks every keep/merge's unique behavior. Workstream 52 close, T:6009, requires reading every converted topic file, understanding each case and its detection, and removing/merging unexplained cases unless explicitly excepted. It also checks the final budgets. Sequencing freezes scope/counts before any rewrite and assesses the final tree at close.

R8: resolved as requested.

- Measured input (b), T:5273-5280: builds 0.19 s, reopen 0.05 s, copy below displayed precision; "The suite-wide count of executed builds and their cost has not been measured" and no saving is inferred from static-site multiplication. Input (a) distinguishes the review-only slow file and R 4.6.2 hosted clock from the R 4.6.1 calibration.
- Decision 10, T:5448-5471, identifies the fast population separately, distinguishes eliminated/shared/moved cost, requires three fresh-process hosted records even after a below-bound first run, compares the median to 112 before reset and requires disposition of a miss. T:5461: "this measured median plus 8.871 fixed seconds"; README records the exception. The separate CRAN gate remains; comparable local fast/full times and review work are reported.
- LDG-3294, T:10616, owns fast-population costs and the exact static census; LDG-3295, T:10632, owns the reduction account; LDG-3299, T:10695, owns all final clocks, ordinary reset and CRAN evaluation.
- Workstream 50 close, T:5995, requires reproducible counts/times; workstream 52 close, T:6009, checks decisions 10/11 or recorded disposition. Sequencing reserves final timing records for the final code. N1 restores a routing sentence accidentally removed from the same decision.

N1. Required: restore decision 10's review-profile routing rule.

Claim: The timing replacement removed an operative profile rule while leaving a ticket dependent on it.

Evidence: At 32d10a68, decision 10 said: "Blocks that need real data, parallel workers or long durable runs move to the review profile with a stated reason." At e94ae980, T:5448-5471 discusses measuring moved work but never says which blocks move. LDG-3296, T:10650, still requires the first file to be fast "unless decision 10 moves them". Decision 3 permits the reviewers to propose moves but does not retain the removed rule.

Consequence: The exception now points to a decision that cannot supply its criterion. A parallel/long-run block can be required to remain fast, or moved on an unstated basis. This also changes part of the maintainer's recorded speed choice without a decision.

Exact replacement: In decision 10, replace its opening sentence through "full-suite ranking" with:

> (10) Speed (maintainer, 2026-11-29: option a). Blocks that need real data, parallel workers or long durable runs move to the review profile with a stated reason. LDG-3294 identifies the current fast population and its largest measured costs, separately from the full-suite ranking.

Leave the remaining timing text intact. LDG-3296's existing reference then resolves; no new routing tool or gate is needed.

N2. Required: restore fresh-process isolation for each fault execution.

Claim: Replacing LDG-3294's run-record acceptance removed "one fresh process per fault". Neither the new acceptance nor decision 2 replaces it.

Evidence: The deleted third acceptance at 32d10a68 explicitly required that isolation. T:10614 now specifies the installed head and neutral working directory but no process boundary. The existing mutation machinery changes live namespace bindings and the compiled envelope body (dev/lean_core/parity/o6_mutate.R:31-41); reason_levels_swapped changes a live value binding at :48-52. The existing driver launches a child R process per candidate invocation (o6_driver.R:70-77). Snapshot verification entries are also process-local (contracts.md, contract-snapshot-identity-and-verification). Preserving debug settings alone does not clear those bindings or caches.

Consequence: A new runner may accumulate faults or cached state, or need an unnecessary restore/reset subsystem. A later failure or refusal may reflect an earlier fault. This weakens attributable detection and comparable run-1/run-2 conditions.

Exact replacement: In LDG-3294's acceptance at T:10614, replace the final sentence with:

> Run 1 runs from a neutral working directory against the installed release head, with one fresh R process per fault and registered execution condition, and is reproducible from its committed driver. Run 2 uses the same process isolation on the candidate build.

The existing decision 8 and LDG-3298 requirement to preserve run 1's execution conditions then carries this forward. This restores the old boundary within the same two passes; it adds no third pass or reset framework.

N3. Required: retain a passing reference layer before retirement.

Claim: The decision 8 replacement dropped its old requirement that "the reference layer matches" before deleting old blocks. Only the first converted file has an explicit clean suite gate before the final retirement step.

Evidence: Compare decision 8 at 32d10a68 with T:5419-5442. LDG-3294's clean pass at T:10614 is on the old selection, and LDG-3296's clean pass at T:10650 precedes the remaining rebuild. LDG-3297 specifies reference provenance and claim mappings but no clean execution of the later files. LDG-3298 allows deletion immediately after run 2 and the claim proof (T:10682); the explicit final clean suite is later in LDG-3299 (T:10696). Workstream 52 repeats that order. A declared assertion/oracle and a fault-attributable failure do not establish that the clean replacement reference comparisons pass.

Consequence: The cut may retire the old detectors before demonstrating that the replacement reference layer works. The later full suite still prevents close on a red tree, so that acceptance has not become vacuous; the lost condition is specifically the pre-retirement proof.

Exact replacement: In decision 8, replace "Run 2 then executes the final proposed surviving selection," with:

> Before run 2, the unmutated final proposed surviving selection passes, including its exact reference comparisons. Record that clean result with run 2. Run 2 then executes that selection,

In LDG-3298's run-2 acceptance, replace its first sentence with:

> Before applying faults, the final proposed surviving selection passes clean, including its exact reference comparisons. Run 2 then executes that selection, explicitly excluding every block scheduled for retirement, against each selected fault under run 1's execution conditions.

In sequencing, replace "then run 2 on the final surviving selection" with "then its clean reference check and run 2 on the final surviving selection". In the workstream 52 close reason, replace "Run 2 ran on the final surviving selection" with "The final surviving selection passed clean, including its exact reference comparisons, before run 2 ran on it".

Use the existing runner for this selected clean check. Keep the final-tree suite/CI check. No new reference corpus, fault pass or proof document is needed.

N4. Advisory: bound the fixture close review to the named demonstrations.

Claim: One new close-review phrase can be read as demanding deliberate faults for every lifecycle rule, beyond R5's four concrete demonstrations.

Evidence: Workstream 51, T:6002, adds "its lifecycle demonstrations fail when the rule is broken". Decision 6 now has rules for copying, permissions, paths, cleanup, cache keys, resource closure and workers. LDG-3296, T:10645, instead names four demonstrations and the isolated-CRAN run. In particular, the used-path counterexample demonstrates the current product hazard by running despite tampering; it is not itself a demonstration that always fails.

Consequence: Interpreting the close sentence as an all-rules fault matrix would add test-only switches or a second fault harness without improving this bounded helper enough to justify its cost. This is avoidable ambiguity, not evidence that such tooling is already required or implemented.

Exact replacement: In workstream 51's close reason, replace "and its lifecycle demonstrations fail when the rule is broken" with:

> and LDG-3296's named lifecycle demonstrations and isolated-CRAN run have the expected outcomes

Keep the four demonstrations and the decision 6 rules. They address demonstrated hazards; a new lifecycle mutation framework does not.

Maintainer decisions and proportionality

The patch preserves no generated mutant batch (decision 2 and LDG-3294); a one-off fault exercise with two passes and no routine gate (decisions 2/8 and out_of_scope); two suite reviewers, one Claude and one Codex (decision 3 and LDG-3295); Claude's first-file draft, independent Codex review and maintainer line acceptance before copying (decision 7 and LDG-3296); reset from the measured median with the corrected fixed headroom (decision 10 and LDG-3299); and a separate copy per test (decision 6). N1 is the lost profile-routing part of the speed decision. None of R1-R8 otherwise reverses those choices.

The corrected cut still serves the stated goal. It ties retained cases to behavior, counts maintained logic rather than merely test-file lines, and makes every converted file subject to a readability check. The claims view and index were already part of the accepted form; connecting them to the existing runner is necessary work, not authority for another control plane. The fault/claim mapping and fixture provenance can be columns or concise pointers in the already required records. Repeating their criteria in a decision, acceptance and close gate does not require three separately maintained reports. The named synthetic checks, O7 controls and fixture demonstrations have concrete failure modes and bounded scope; I do not reopen them. N4 is the additional wording whose broad reading would impose disproportionate cost, with smaller text above. N1-N3 use existing rules and runners rather than adding tooling.

What I checked

Read the complete 32d10a68..e94ae980 diff, the complete round-1 review, Cut 29's entry/decisions/sequencing/exclusions, all six tickets and all three workstream close gates. Traced each requested replacement to its current owner, including the O7 validation in LDG-3296, external-anchor dispositions in LDG-3295, and run 2/deletion in LDG-3298. Compared the removed clauses with their replacements for lost preconditions and dangling references. Read WS14a's suite/rebuild/form/retirement/order provisions, the RFC review/record rules, tests/README.md, tests/test-gates.yml, the Cut 29 probe README and the O6/O7/O8 evidence README. Inspected the existing live-binding mutation and child-process invocation code and the snapshot verification contract for N2.

The diff changes only tickets.yml and adds the round-1 review file. git diff --check found no whitespace errors. HEAD is the requested detached e94ae980; the working tree was clean before this report. No R, suite, fault pass, timing run, package check, private-data run or CI job was executed. This is a specification re-review, not implementation validation or a forecast that 112 seconds is achievable. No tracked file was edited; no commit or push was made. Git initially refused ownership; the supplied output-side review_gitconfig was used for the safe.directory exception. The only review deliverable is this file.
