PASS_AFTER_PATCHES

Mode: focused Type 2 re-review of Cut 28's cut, round 1 corrections; independent session, tree b6da3255b999eabbecd801089c2e315d39216124, compared with 5d94c433.

The substantive corrections are correct. Two wording repairs remain, both specified below as exact text patches. Neither requires a new design decision or a probe-code change. This is a cut-design verdict, not acceptance of the future switch implementation.

Paths are relative to C:/Users/maxth/ledgr-wt/cut28-review unless stated otherwise. In this report, tickets.yml means inst/design/ledgr_v0_2_3_spec_packet/tickets.yml. Probe files and reproduced/ are under C:/Users/maxth/ledgr-wt/cut28-review-out/rereview1.

| Finding | Resolved? | Evidence |
| --- | --- | --- |
| R1 | Not fully; substantive repair correct | Whole-function dependencies and lean-node propagation reproduce the revised outputs (graph_checks.txt); tickets.yml:10053 and :10059 require controls and the installed-candidate successor, but :5195 still routes the old 47-function set (N1). |
| R2 | Yes | tickets.yml:10060 assigns the exhaustive refusal/assertion census, boundary and ordering classification, reconciliation and final-code verification; O5's verbatim-code proof remains distinct. |
| R3 | Yes | tickets.yml:10075 requires reconciliation of existing rows regardless of name/class; :10077 explicitly repairs R132 and R135; :10038 corrects the seam counts and includes R132's observation requirement. |
| R4 | Yes | tickets.yml:10061 and :10062 require individual case/fault dispositions, preserve the archive, define the surviving population before workstream 49 and assign execution to LDG-3292; :10181 separates retirements from value acceptances. |
| R5 | Yes | tickets.yml:10182 requires the complete ordered scoped diff, independently specified transformation, frozen acceptances and all four requested negative controls. |
| R6 | Not fully; proof ownership repaired | tickets.yml:10184 through :10188 assign mechanism, worker, preparation, boundary, private and resource proofs, but :10184's blanket record-loss prohibition conflicts with registered channel faults (N2). |
| R7 | Yes | tickets.yml:10040 assigns package debug initialization/selection to the seam design; :10097 requires install-time bytecode, both execution forms and the rehosted hashed-frame witness, with final proof owned by LDG-3292. |

The author's deviations are justified. Repairing and rerunning the provisional probe strengthens R1 without pretending that LDG-3285 is already complete. Replacing the review-local reference "R4's explicit disposition" with "LDG-3285's explicit disposition" gives the reader the operative owner; LDG-3292 executes the disposition. Decision 3's addition correctly protects final owners, including the public ledgr_cost_steps, and leaves detector applicability to LDG-3286. A rename cannot repair R132's old helper-call detector.

The sequencing otherwise remains coherent. LDG-3284/3285 settle the design and classifications, LDG-3286 reconciles the rows against them, and all are accepted before workstream 49. The final-code demonstrations remain in workstream 49; the cut does not claim that a planned census or successor checker has already passed. The successor requirement in LDG-3285 supplies the final-code meaning of LDG-3287's script rerun. The coverage-matrix dispositions qualify decision 11 and LDG-3288's cut18 comparison; they do not authorize dropping a semantic claim. Decision 12 now expressly preserves the deferred resource gates. The existing coverage matrix is evidence to be extended under LDG-3285, not an alternative ticket authority.

The revised probe numbers reproduce:

| Package classification | Functions | Code lines |
| --- | ---: | ---: |
| Kept | 1,935 | 51,543 |
| Old fold only | 42 | 2,005 |
| Debug only | 5 | 87 |
| Unreached today | 42 | 1,001 |

The full comparison has the same 2,024 unique function names in both inputs: 177 changed classes, comprising 163 unreached-to-kept, nine kept-to-old-fold-only and five kept-to-debug-only. There are no kept-to-unreached changes. All four generated CSVs equal their committed counterparts after sorting by function key, including the 90-row lean inventory and 177-row complete comparison. The 14-row change count remains correctly described as the deletion-related subset.

graph_checks.R and graph_checks.txt independently check invoked and nested default dependencies, all 99 registered S3 roots, a production-capable compound debug condition, actual debug-only reach of lean_debug_same, and production reach of the compiled envelope body's dependencies. The five previously misclassified schema/session/display helpers are now kept. The explicit edge to lean_fold_envelope_plain is appropriate: production evaluates its compiled body even though it does not call that function through the debug wrapper.

The probe is still incomplete as a deletion analysis. Its README says that initializers and unresolved dynamic calls are outside the graph. A conservative scan adding references from top-level initializers reaches lean_hooks_inert, lean_name_set and lean_pinned in addition to the modeled lean functions, but adds no package function and changes none of the package totals. Thus the initializer limitation does not invalidate these reported package counts. It does prevent treating every lean "not reached" label as a deletion instruction. The graph also does not implement the final owner merges. LDG-3285's source census, classifications, name map and final installed-candidate checker remain necessary. I found no new package-classification error caused by the correction; I have not proved every remaining unreached function dead.

The inputs are now appropriate for writing the cut, subject to N1 and N2. In particular, the refusal census, reconciliation of already-rowed detectors, case dispositions and independent mechanism signals address different gaps; successful table comparison cannot substitute for them. Their completion remains an explicit prerequisite to switch acceptance.

N1. Required: remove the stale unreached-set routing.

Claim: out_of_scope still names the original 47-function population after measured_input(b), decision 4 and LDG-3285 have moved to the corrected, verified set.

Evidence: tickets.yml:5195 says "the 47 functions unreached today"; :4986 reports 42, while :5048 and :10056 bind routing to the verified set. graph_checks.txt confirms that five members of the old population are live and kept.

Consequence: the cut's scope clause contradicts its corrected routing and can send those five live helpers to later subtraction work. Updating only the number would still hard-code a provisional population before LDG-3285 verifies it.

Exact replacement in Cut 28's out_of_scope, replacing "the 47 functions unreached today," with:

> the corrected, verified unreached set from LDG-3285,

Keep the following "unless deleted here for a stated reason" clause.

N2. Required: distinguish a broken worker observation from the intended channel-fault detector.

Claim: the new O6 text excludes the very signal that some surviving registered worker faults are designed to produce. This wording was copied from the original review; it is not an unexplained author deviation, but it still needs correction.

Evidence: tickets.yml:10184 requires rehosting every surviving fault and independent mechanism detection, then says "missing/duplicate worker records ... do not count as detection". dev/lean_core/parity/loop_parity.R:481 and :491 register worker_record_dropped and worker_record_duplicated with detector "worker" and identical-table requirements. :488 registers worker_prefold_unrecorded. dev/lean_core/loop_workers.R:191 and :192 emit the missing/duplicate channel faults; loop_parity.R:783 uses the worker signal independently of tables, and :829 permits CAUGHT only with the intended signal, reach and the other controls satisfied. These faults test the surviving worker-observation claim; they are not merely tests of retired backstop machinery.

Consequence: literal acceptance either forbids valid detection of record-loss/duplication faults or encourages an implementer to retire those controls. Conversely, an accidentally missing record must not count as proof that an unrelated product mutation was detected.

Exact replacement for the final sentence of LDG-3292's O6 acceptance item (beginning "Unreached mutations" and ending "explicit disposition."):

> Unreached mutations and unrelated errors do not count as detection. Missing or duplicate worker records invalidate a positive run and cannot establish detection of another fault. For a registered fault whose declared effect is a missing or duplicate worker record or a missing entry outcome, the expected channel failure is its intended detector; prove mutation reach independently of the damaged observation and require the fault-specific failure reason. Retired harness-only faults require LDG-3285's explicit disposition.

What I checked and what I did not

I read the original R1-R7 review first, the 5d94c433..b6da3255 diff, the complete Cut 28 entry, workstreams 48/49 and LDG-3284 through LDG-3293. I checked correction-dependent sources: the probe scripts and outputs, lean entry/alias/initializer and debug code, the seam design-item tables, pulse-plumbing Section 4 and its debug/boundary rules, interface 19.12, the coverage matrix, the outstanding private H1 record, the hashed-frame witness description, and worker fault definitions/detectors. I reran reachability_v2.R and compare_v1.R against the designated installed pin, then ran graph_checks.R. R emitted startup locale warnings; all calls completed successfully. All probe writes stayed in this output directory.

I did not implement the switch, complete the future censuses or run the future successor checker. I did not run timing, the full gate, the full suite, resource/private-data checks, builds or R CMD check. I did not access E:, ledgr-research or vendor data, edit tracked files or make a commit.
