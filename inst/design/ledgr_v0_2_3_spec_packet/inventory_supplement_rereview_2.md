Verdict: **CHANGES_REQUIRED**.

Mode: **Type 1 focused re-review 2**, LDG-3286 and LDG-3285, Cut 28 workstream 48. Independent session; I wrote none of the reviewed material.

Reviewed commit: `93d31b6d73dc057ad840f6ec9be7d73224028557`. Date: 2026-11-28. Worktree: `C:/Users/maxth/ledgr-wt/supp-review`. All probes and outputs are under `C:/Users/maxth/ledgr-wt/supp-review-out/rereview2`. No tracked file was edited; final Git status was clean.

The settlement correction follows LR-18. The placement driver now visits all 16 rows, and all supplied controls pass. But the table remains incomplete, and additional controls pass with an assertion in another function or a call in the wrong branch. F4 therefore is not closed. The blocking corrections below implement existing rules; they do not require a new design decision. Retaining contrary final production placements would require Type 2 review. This report makes no decision on the OPEN P1 row.

| Previous finding | Result | Explanation |
| --- | --- | --- |
| N1 | resolved | The installer call, coercion and position-facts update are production rows; the shape assertion has its own debug row. R232 explicitly keeps all three position sources. The stale placement_check.csv classifications were refreshed. |
| N2 | not resolved | All rows are visited and the specifically requested publication/applied/book rows were added, but other required placements remain absent and the checker can accept the wrong owner or branch. See P1-P4. |
| N3 | not resolved, optional | The README now states the scanner's limits and the handler's authority names LR-15. The requested propagation of shape/hash/scan flags and correction of the RC-only whitelist were not implemented. |

For N3, `census_round1.R:281-304` still propagates only the retired-control flag. Helper triage still omits shape/hash exclusions, and inherited subject use is still automatically plain use. Appending LR-15 to the handler authority does not exclude it from the prefix-based `rc_only` selection. The reported manual rereading is useful supplemental evidence, but is not the requested scanner correction. Keep this optional: I did not establish a wrong committed no_change decision. To finish the requested fix, propagate the disqualifiers through the helper/constant graph, apply them to helpers too, exclude functions with additional non-RC changes, and reread the affected decisions. The README's weaker triage claim is now appropriately qualified.

**P1 — Blocking: the placement table still misses accepted internal checks.**

Authority: LR-13, LR-16, LR-17 and pulse-plumbing Section 4, especially Packet/data/execution, Publication and append, Legs, and Diagnostics/equity/stop/state. The shipped contract rule group is `contracts.md#contract-execution-fold-carrier`; its pending-change notice links the accepted pulse-plumbing rules. The inventory or an automatic unchanged classification cannot override them.

These omissions are visible independently in the source and name map:

| Missing placement | Source and required branch |
| --- | --- |
| `ledgr_fill_leg_block -> ledgr_carrier_new`, group `leg` | R/output-handler.R:60; debug. Production must still construct and return the legs. |
| `ledgr_carrier_provider_view/plane -> rlang::abort`, decision-axis key assertion | R/fold-carrier.R:552; debug. `lean_marks_pulse` calls this adapter in production at marks.R:99. Keep the conversion and returned columns. |
| `ledgr_columnar_diagnostic_writer/append_block -> rlang::abort`, schema assertion | R/availability-diagnostic-writer.R:134; debug. |
| `ledgr_columnar_diagnostic_writer/append_implicit -> rlang::abort`, codec assertion | R/availability-diagnostic-writer.R:157; debug. Keep the constructor's separate chunk_rows admission check in production. |
| Merged `ledgr_carrier_execution_view -> rlang::abort`, key-order assertion; and `-> ledgr_carrier_new`, group `execution_view` | lean plan.R:39-42 and :60; debug. Its separate dictionary refusal stays in production. |
| `ledgr_plan_result -> ledgr_carrier_plan` | lean plan.R:146; debug. |
| `ledgr_fold_envelope_plain/p2_decide -> ledgr_validate_post_risk_quantities` | lean loop.R:775; debug under LR-16. Keep admissibility and short-exposure policy in production. |
| The original shape/type/distinct-position assertion inside merged `ledgr_lot_input` | lean fifo.R:76 and name_map.csv's merge rule; debug. Keep the lean economic input refusals in production. The old self-call is not a proposed final recursive call. |

The first two functions are still `unchanged` in switch_list.csv. The provider assertion is consequently still automatically `production_unchanged` in the refusal census. Thus the baseline actively forbids the conforming body correction. The writer's two debug dispositions exist, but have no placement rows. Classifying the lean debug sites in classify_debug_sites.csv does not enforce their placement on the candidate: switch_check.R hashes that classification but does not compare candidate call sites with it.

`placement_coverage_probe.R` adds the actual leg builder, provider adapter and writer definitions to the conforming fixture. All 16 current rows still pass. Four explicit additional rows detect the four production assertions. The probe also moves the omitted plan-result carrier call into production: all 16 current rows still pass, while its missing row rejects it.

Fix: add the owner-specific rows above, with exact counts and original refusal-site IDs where applicable. Reconcile every retained assertion placement in the moving modules against the table, including the retained facts/settlement property-witness calls; record an explicit exclusion for classifications that govern bookkeeping or the debug execution wrapper rather than a validation site. Change the leg builder and provider adapter plans to `change`, with LR-13/Section 4 authority, and give the provider assertion a debug disposition. Update the generating scripts, dependent census outputs and manifest together. Preserve standalone shared validators and external/import validation.

For the leg builder the product pattern is exactly:

```r
legs <- list(...)  # the existing columns and calculations, unchanged
if (.ledgr_debug) ledgr_carrier_new(legs, "leg", NA_integer_) else legs
```

For the provider's plane helper, wrap only its existing names assertion in `.ledgr_debug`; leave `unname(x)` unconditional. These are placement corrections, not authority to change values or remove construction.

**P2 — Blocking: owner lookup and branch classification accept the wrong site.**

`placement_owner()` at placement_sites.R:29 recursively enters other function definitions. It accepts `other <- function() { settle <- function(...) installer(...) }` as the requested `ledgr_fold_envelope_plain/settle`, although that closure belongs to `other`. `placement_sites()` also enters arbitrary nested function bodies; a never-called `unused` helper can supply the required fill-input check. Top-level same-message isolation works, but lexical owner isolation does not.

Branch checking has independent holes. `placement_assigns_flag()` accepts any assignment anywhere, including in another nested function or before a later reassignment. Also, `is_debug()` recognizes only a positive flag or a left-leading conjunction. A production row accepts:

```r
p5_commit <- function(i) {
  if (!.ledgr_debug) NULL else ledgr_fold_reconciliation_check(1, 2, 3, 4, 5, 6)
}
```

All 16 rows accept that control. My narrow execution confirms no reconciliation call with debug FALSE and one with debug TRUE. Another accepted control assigns `debug <- .ledgr_debug` followed by `debug <- TRUE`; both lot validators execute with debug FALSE. Local shadowing of `.ledgr_debug` passes too.

Fix: resolve each slash component only in its immediate lexical owner, reject ambiguous definitions, and stop site traversal at nested function boundaries. Give intended nested sites their own owner rows, including `ledgr_output_handler/validate_append`. Validate aliases in that same scope: the assignment must precede the sites, dominate them, and have no conflicting formal, reassignment or nested write. Reject local shadowing of the canonical flag. Track the true and false branches of flag tests, including negation; fail closed on unsupported flag-dependent expressions instead of classifying them as production. Add the controls in placement_extra_controls.R to the registered controls. Reset branch context when entering a separately owned function; a definition's branch is not its body's execution branch.

**P3 — Blocking: max:1 makes two listed debug obligations optional.**

Rows for the payload epoch assertion and the output handler's append validator use `expected_sites=max:1`. At placement_sites.R:97-104, zero sites satisfy that count and both `any()` branch checks return FALSE. Removing either check entirely from the conforming fixture passes every row. The optional-append control keeps the wrapper method and removes only its validator call.

This is a direct answer to the vacuity question: the driver visits the row but checks no site. R1 requires debug restoration of removed assertions. Eliminating the epoch scan in production is authorized; silently eliminating its debug obligation is a different disposition.

Fix: change both counts to `1`; use `ledgr_output_handler/validate_append` for the handler row after P2. If a final implementation replaces a particular assertion, name and check that replacement explicitly under existing authority. Add zero-site controls for every mandatory row. Do not use an upper bound to stand for required coverage.

**P4 — Blocking: the remaining debug census check neither requires the assertion nor isolates its owner.**

switch_check.R:125 fails a debug-only census row only when its global class/message key exists in production and does not exist anywhere in debug. An assertion deleted completely passes. A production assertion beside an unrelated debug assertion with the same key passes. This remains relevant to the missing rows in P1; the new owner-specific driver covers only its own table.

There is also a concrete flag mismatch: refusal_sites.R:23-27 recognizes `.lean_debug` and `debug`, but not `.ledgr_debug`, the new placement checker's default. My parse-only scanner control marks an assertion guarded by `.ledgr_debug` as production. It marks the unrelated local-`debug` copy correctly as debug, allowing that copy to mask an unguarded owner under the present global predicate.

Fix: recognize the package debug flag in the refusal scanner. For debug census rows handled by call placement, require their complete owner-specific rows. For remaining direct assertions, require a debug match in the mapped owner and reject a production match there; absence must fail. Replace the global predicate with owner-scoped positive existence plus branch checks. Preserve the explicit retired disposition for assertions whose deletion is actually authorized. Add absent-owner-assertion, unrelated-copy and package-flag controls to the successor checker.

**P5 — Blocking for the installed-candidate claim: placement sources are not tied to the installed candidate.**

switch_check.R:44-78 reads installed function bodies but compares body contents only for `unchanged`/`keep_inert` functions. For changed and moved owners it checks names. Placements at :112 then read the independently supplied candidate-tree. A conforming source tree can therefore certify placements absent from the installed changed bodies. This is a separate route to passing without checking the candidate's listed placements.

Fix: run placement checks on function definitions obtained from the installed namespace, or require source/installed formals and bodies to agree for every placement owner and its containing function before accepting the source check. Handle generated wrappers explicitly. Add a control with a conforming tree and an installed changed owner with one misplaced site. The present pin/tamper controls do not establish that correspondence. I did not manufacture or claim a full switched installed build for this probe.

**P6 — Optional: the frozen manifest mixes line-ending representations.**

The literal digest check matches 10 of 12 files in this clean checkout. classify_debug_sites.csv and call_placements.csv match the manifest only after CRLF-to-LF normalization. Conversely, switch_list.csv's recorded digest matches its CRLF worktree bytes and differs from its LF Git blob. `.gitattributes` currently uses `* text=auto`.

Evidence: manifest_check.csv and inspect_evidence.py. This is byte representation, not evidence of a semantic edit. The full checker would report two baseline changes here before considering a candidate.

Fix: choose one reproducible byte representation for these frozen text inputs, enforce it at checkout/generation, and regenerate every digest from that representation. For example, give the evidence CSV subtree `text eol=lf` and freeze from an LF checkout. Keep the freeze and verification rules identical. Do not update only the two locally failing hashes, which would perpetuate the mixed policy.

The OPEN P1 placement

The description is accurate. `lean_facts_accept` at facts.R:80-84 calls `ledgr_validate_accounting_append` without a debug guard, uses the result to advance event-sequence/time boundaries, then checks capacity and retains the rows. The capture serves corporate-action and disposition producers. R4 explicitly includes P1 among trusted producers that append without the generic validator; the later overflow amendment restores only the specified fill-delta refusal and does not settle this P1 call.

Keeping today's validation in the gated dev code while the maintainer decides is a reasonable interim placement. Removing it mechanically would also require preserving its boundary metadata and refusal ordering. The OPEN row must remain an unresolved discrepancy, not an accepted exception to R4 or proof that the final switch conforms. I have not chosen its final placement. If a final exception to R4 is proposed, it needs the maintainer's design disposition.

Sampling and execution

I read the four requested records in order, the dcba50b9..93d31b6d diff, LR-13-LR-18 and relevant amendments, pulse-plumbing R1-R4 and Section 4, the typed-carrier contract, name_map.csv, all seven moving modules (loop, plan, fifo, marks, facts, checks, prepare), the placement/checker/control scripts, relevant switch-plan and refusal-census rows, and the package builder/adapter/writer bodies above. Inventory cross-checks included R081, R133, R138, R150, R161, R171, R218 and R232. For N3 I inspected the scanner implementation and sampled handler rule consumers, including the decoder's stored-corruption refusals and the sweep summary's unsorted-event refusal; neither is a generic handler-write refusal.

The supplied run produced ten successful control results: conforming, eight mistakes, and today's-code model. The model reported exactly its seven expected problems. My eight extra variants all returned zero placement problems; the two runtime branch probes established the contrary behavior described in P2. The coverage probe established the omitted-site cases. These are small source/checker proofs, not installed switch acceptance or a full test run.

R commands, with literal absolute paths:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/switch_list/placement_sites_controls.R' --repo=C:/Users/maxth/ledgr-wt/supp-review --scratch=C:/Users/maxth/ledgr-wt/supp-review-out/rereview2/placement_controls_scratch --out=C:/Users/maxth/ledgr-wt/supp-review-out/rereview2/placement_controls.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview2/placement_extra_controls.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview2/placement_coverage_probe.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview2/refusal_scanner_probe.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3285/refusal_sites.R' --tree=C:/Users/maxth/ledgr-wt/supp-review-out/rereview2/refusal_scanner_tree --out=C:/Users/maxth/ledgr-wt/supp-review-out/rereview2/refusal_scanner_sites.csv
```

The extra-control script ran twice: the first completed its controls and then stopped on the manifest assertion; the second records the mismatches instead. The coverage script ran twice: its first mutation did not match deparse's line breaks; I corrected my probe to replace the AST branch and reran successfully. No reviewed test or checker was changed. R emitted startup locale warnings.

Other commands were absolute-path Get-Content, Select-String, Import-Csv and rg reads; `python C:/Users/maxth/ledgr-wt/supp-review-out/rereview2/inspect_evidence.py` (twice, the second broadened the handler-unit extraction); and `git -C C:/Users/maxth/ledgr-wt/supp-review` with `status --short`, `rev-parse HEAD`, `diff dcba50b9 93d31b6d --stat`, the focused file diff, and `ls-files --eol`. The Python probe also used `git -C` to read the three named blobs at 93d31b6d. One rg command using shell brace expansion failed in PowerShell and was rerun with literal paths. No ownership override was needed; Git warned that a user-level ignore file was unreadable.

No source tree was loaded with pkgload. No timing, full switch gate, full suite, package build or R CMD check ran. The committed check_control_*.txt files were read as prior evidence. Any further correction round should receive the maintainer disposition required by rfc_cycle.md's review-escalation rule.
