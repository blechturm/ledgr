Verdict: **CHANGES_REQUIRED**

Mode: **Type 1 close review of workstream 48, Cut 28**. Independent fresh session; I wrote none of the reviewed work. Reviewed detached `d962d1010a7be87b77130fc5cc0d8b98ce1c90cf` on 2026-11-28.

The accepted seam direction and the deletion/merge classifications hold up. I found no design concern requiring NEEDS_TYPE_2. Three corrections remain: a source-control runner fails in this environment, R086's final inventory still contradicts the accepted seam text, and R214 lacks either the required negative demonstration or a named final gate. None requires changing a fixture, economic oracle or product decision. Maintainer acceptance of the final supplement remains outstanding separately.

Paths below are relative to `C:/Users/maxth/ledgr-wt/ws48-close` unless stated otherwise. All new files are under `C:/Users/maxth/ledgr-wt/ws48-close-out`.

**C1 — Blocking: the source controls do not reproduce when R emits startup locale warnings.**

At `dev/lean_core/parity/switch_list/switch_check_source_controls.R:18`, `run()` filters only vector-output lines beginning `[1]`. The subprocess's refusal-scanner summary is printed as `[6]` here because four locale warnings precede it. Changing a validator changes that summary's site/function counts. Consequently all three mutation controls fail their exact-difference comparison even though their expected refusal diagnostics are present. The original invocation exits 1, and its `source_controls.csv` differs from the committed file.

This matters to the promised reproducible Q2/Q3 evidence. It is a control-runner defect, not evidence that the owner-existence correction itself is missing. An initial scratch correction removing all numbered vector lines made the controls pass but left the startup header counted as a 56th model problem. Removing that header too reproduces the committed four-row CSV byte for byte, including its 55-problem model.

Exact patch to that filter:

```diff
-  o[!startsWith(o, "[1]") & !startsWith(o, "switch check:") & !grepl("^Warning|^In |setting|LC_", o)]
+  o[!grepl("^\\[[0-9]+\\]|^During startup - Warning messages:", o) & !startsWith(o, "switch check:") & !grepl("^Warning|^In |setting|LC_", o)]
```

I tested this only in `ws48-close-out/probes/switch_check_source_controls_fixed.R`. All four controls pass, and `source_controls_fixed_final.csv` is byte-identical to the committed `source_controls.csv`. Keep the original expected refusal differences; do not adjust them to admit the scanner summary.

**C2 — Blocking: R086 still requires a cost resolve on hold pulses.**

`dev/lean_core/parity/evidence/ldg3286/reconcile/reconcile.csv:87` supplies the unchanged operative wording in final `inventory.csv:87`: “Per pulse exactly one resolve precedes that pulse's P4 records”. It also says the seam seed should be corrected to that text.

Accepted seam seed v3, Section 7.2 R086, expressly qualifies this to pulses that plan fills: this fixture has one resolve total, before the first pulse's two fill records, and no resolve on later holds. The original block at `tests/testthat/test-risk-fold.R:114` buys AAA and BBB once and then holds. `dev/lean_core/loop.R:811` enters the planner only for nonempty actionable work. The seed's reconciliation paragraph also explicitly gives its fill-pulse qualification priority over this older reconciliation text. This was already identified by seam re-review T5.

The named S1 resolver seam and S2 P4 window are correct. The count instruction is not: LDG-3291 requires applying the final inventory as written, so the implementer should not have to repair it or change the fixture during the switch. The relevant semantic owner remains `contracts.md#contract-execution-cost-model`; no new cost semantics are proposed.

Exact fix: in R086's `target_or_authority` cell in `reconcile/reconcile.csv`, replace:

> Per pulse exactly one resolve precedes that pulse's P4 records (two on the first pulse);

with:

> Qualified to pulses that plan fills: this fixture has exactly one resolve in total, on the first pulse, preceding that pulse's two P4 fill records; no resolve is required on later holds;

Replace its final sentence, “The seed's R086 text should be corrected to this point.”, with:

> Accepted seam seed v3 Section 7.2 R086 governs this remap. The per-candidate-row witness must produce two resolve calls and fail the exact one-call predicate.

Regenerate `inventory.csv` with `supplement.R`. Keep the package-resolver fixture representation, its zero costs, the terminal handler assertions, the existing witness and the named LDG-3288 gate. Record this correction in the row evidence.

**C3 — Blocking: R214's positive remap is being counted as a complete demonstration.**

R214 is a `b` row. `new/build_new.R:130-136`, `new/new_rows.csv:18` and generated `new_rows_blocks.csv:18` say “DEMONSTRATED (no witness run)” and “the original witness carries”. The committed `new/remaps/R214/result.csv` has empty witness fields; its `row.csv` deliberately requests no witness run. Neither the final inventory nor its block record names a Cut 28 gate for this row. Both README summaries put R214 among the demonstrated exceptions to the gate population.

Inlining the deleted dust helper's exact bound is reasonable. I found no changed numeric tolerance. But LDG-3286's acceptance requires a `b` remap to reject its witness, or to name a Cut 28 gate with its reason. A positive run against the old package lot kernel does not establish the remapped LTB-0019 detector on the final merged kernel. The row itself acknowledges that those kernel calls will run the merged body. This protects the independent FIFO/net-lot arithmetic claim, `tests/claims.yml` LCL-0016, under `contracts.md#contract-execution-fold-carrier`.

Exact fix: retain the positive result as preparatory evidence and append this to R214's `target_or_authority` in its generator:

> Cut 28 gate, LDG-3291 after LDG-3288: run the remapped LTB-0019 on the final merged kernel with debug off and on, retaining all opening, reversal, deep-book, fractional net/lot, realized-PnL and cost-basis assertions. Demonstrate rejection of its named product mutation on that kernel, recording mutation site, reach and the intended arithmetic detector. The current remap_demo result is positive preparatory evidence only; no negative demonstration has been run.

Replace R214's `demonstration` value with:

> PREPARATORY positive remap only (new/remaps/R214); CUT 28 GATE on the final merged kernel and its named arithmetic witness (LDG-3291 after LDG-3288).

Replace the vague `registered_witness` value with the actual arithmetic mutation's identity, final product site and intended LTB-0019 predicate before approving the row. Preserve the existing independent oracle; do not invent a passing expected value from the mutant. Regenerate the new-row and supplemented artifacts, and change both README summaries so R214 is included in the final gates. Alternatively supply the missing negative demonstration now on a suitable scratch candidate. This review does not claim that such a witness was executed.

**Re-review 3, Q1 to Q5**

I inspected `git diff 4a39d3b4 64b4dcd3`, including focused checker/control changes. The later `64b4dcd3..d962d101` changes only ticket evidence/status text.

| Fix | Result |
| --- | --- |
| Q1, compiled kind check | Applied. The P3 `ledgr_require_compiled_spot_fifo_event_kinds` debug row has exact count 1. Both omission and unguarded-call controls reject it. The separate production admission function remains unchanged. The actual spot_fifo path is explicitly in LDG-3292's runtime proof. |
| Q2, merged cost assertion | Applied. `owner_of()` maps the deleted `ledgr_plan_resolve` refusal to `ledgr_cost_model_resolve`; the latter has its explicit count-1 debug placement. Placement controls catch deletion/production placement, and the source control shows a conforming move removes exactly the two cost problems. |
| Q3, assertion existence | Applied substantively. Call coverage no longer exempts the final owner from retaining its refusal key. Mapped validator owners are included in installed/source correspondence. Both no-op controls add their precise missing-refusal diagnostic. C1 fixes reproduction of these controls here. |
| Q4, behaviour proof | Applied. LDG-3292 contains the requested per-owner/target/literal/individual-site wording, conditional violating fixtures, independently observed mode and reach, and runtime controls for the deliberately unsupported lexical cases. It is a future installed-candidate obligation, not completed WS48 evidence. |
| Q5, summaries | Applied. `placement_check.csv` reproduces byte for byte. The plan has 1,912 unchanged and 32 changed functions; the census has 20 debug-only sites. The README's refreshed figures agree. |

The placement rerun gives 22 passing records: conforming candidate, 20 individual mistakes and today's-code model. Its CSV is byte-identical to the committed one. The model's 15 unmet placements are pending switch work, not a positive switched build. The source-only model has 55 problems; the scratch C1 correction reproduces its committed controls exactly.

**LDG-3284: seam coverage and cost**

All 29 distinct design-item seam rows have named S1/S2 points in seed v3 Section 7; R132 additionally has the top-level-function probe in Section 6. R028 is expressly excluded from the original seam population, not omitted accidentally. The supplement's additional infrastructure rows R198-R200 are covered by Sections 4.2 and 8.5-8.6. Sections 4 and 5 state no production code for either seam shape. Production test hooks are not restored. Reached-site checks, independently observed negative populations, frozen reference-bearing observations and mutation-before-probe construction are explicit.

I compared these 16 final inventory rows with the accepted seed:

| Rows | Point and retained detector sampled |
| --- | --- |
| R009, R140 | S1 package context builder within the S2 P2 window; stage label and frozen next-bar leak controls |
| R010 | Envelope fcap replacement and grow wrapper; five fills, at least two growths |
| R025 | S1 certification and terminal writer ordering, with positive counts |
| R040 | P3 next_col mark plus planner capture; original first trade and approved three-capture companion |
| R046 | P1/P2 reached, P3/P4/P5 silent, continuation fault reaches P3 |
| R086 | S1 merged resolver and S2 P4 nf; seam exists, count wording needs C2 |
| R089, R162 | S1 lot failure and S2 P4 entry/error snapshots of actual handler buffers before discard |
| R113 | Stage/skip windows, actionable mark and silent planner counter with its positive control |
| R132 | Simple/general entry, return-kind and inline-step marks; unchanged book and both opening mutants |
| R168, R172 | Actual state-change order under decided R9; exact stop counts and separate duplicate-row control |
| R198-R200 | Probe construction/reach/cache/snapshot checks, observed assertion mode, suite entry default |

The seed's independent Type 2 review, re-review T1-T6 and amendment_ws48 (4)-(6) establish its accepted direction. R086 is a propagation defect, not a request to reopen that design. S2's transformed-body proofs remain explicitly separate from LDG-3287/3292's installed bytecode, dispatch, hashed-frame and worker proofs.

**LDG-3285: list, debug census and successor checks**

The generator explicitly joins seed v2 Section 4 and all eight addendum classifications. I sampled 26 plan rows: the target validator/unwrap; sizing validator; risk apply/step and short-exposure validator; cost resolve and deleted plan resolve; state apply/field; context dollar method, state view, current targets, rebuilt context and deleted feature filter; gross, affordability and execution-view owners; lot apply/input; moved kind checker; deleted live fill writer; and all four inert compiled wrappers. Owners/classes agree with the accepted merges, retained refusals, context-builder amendment and Cut 27 decision 10. The public `ledgr_cost_steps` is not overwritten. The compiled wrappers remain inert, and `spot_fifo.cpp` is outside deletion. The unreached set is routed to later cleanup, except the explicitly authorized live writer deletion.

Rerunning `debug_sites.R` reproduces `debug/debug_sites.csv` byte for byte: 34 sites, all classified exactly once, 20 class (a) and 14 class (b). I read the classifications against their checks/comparators and the placement/exclusion map. LR-29's old-seat comparison retires there and both required kind checks are specified for lean P3.

I sampled these 12 refusal dispositions against the cited owner code and accepted authority:

| Census sites | Disposition checked |
| --- | --- |
| compiled kind checker #1 and #2 | Production standalone admission refusals retained; P3 call placement is separate |
| cost resolver #1 and #2 | Verbatim production proposal-before-context refusals; O5 diff remains required |
| provider adapter #1 | Internal key assertion debug-only; conversion stays in production |
| deleted plan resolve #1 | Output-shape assertion in debug on merged cost owner |
| equity append #1 | LR-30 retirement expressly approved in amendment (1) |
| fill input checker #1 | LR-18 debug-only validator; existence now checked despite caller coverage |
| lot input #1 | Debug shape/type/distinct-position checks, with the explicit behaviour exception distinguishing retained economics |
| risk context prices #1 | Verbatim production close-shape refusal in merged risk owner; O5 diff |
| lean fill-deltas-finite #1 | Retained economic LR-26 refusal |
| lean facts debug-settled #1 | Retained class (a) assertion; no-op control detects its deletion |

All 14 LF-normalized baseline digests match. The checker uses installed pin/candidate namespaces in separate processes, checks planned deletions and retained/moved names, compares unchanged bodies, binds placement owners/validators to candidate sources, and checks owner refusal keys and mandatory call counts. It does not load deleted dev modules as candidate execution. I ran its installed-pin negative control once: exit 1, the same 186 problems as the committed control after removing startup/status formatting. It correctly refuses the pin as candidate. This is not positive acceptance of a switched package.

I also checked the harness disposition/population rules: original archive retained, surviving outputs required exactly once, retired outputs absent, unlisted omissions/extra retirements/unused dispositions fail, and CW-1 through CW-13 have consuming owners. Runtime proof is required precisely because the source checker deliberately does not handle the lexical tricks covered by amendment (8); that choice is not reopened here.

**LDG-3286: reproduction, coverage and approval**

The copied evidence layout included ldg3286, ldg3280/census/inventory.csv, the prior registry generator and tests/claims.yml. Both requested generators completed. `inventory.csv`, `new_rows_blocks.csv`, `registry_rewrites.csv` and `claims_registry_affected.csv` reproduce byte for byte. The 197 original IDs are preserved and R198-R233 add 36 rows. Registry results are 62 rewrites in 18 entries, 78 fields kept with reasons, ten whole entries kept and LCL-0276 retired; 71 entries are affected.

I checked all 36 new rows' block/detector/witness/status fields, and sampled reconciled and new substance in R004, R077, R081, R135, R180, R198-R200, R202, R205, R213-R219, R222/R225-R233, in addition to the seam sample above. The source/caller census covers plan changes, value/string references and shared scan constants; its acknowledged lexical limits are triage limits, not a completeness theorem. The corrected context ownership, rounding fixture, settlement coercion, CW-8 NULL-key population, R229 retirement and R230 class witness have explicit rows. C2 and C3 are the remaining discrepancies found in this review. R214 is the only new row whose demonstration says no witness run without also naming a final gate.

The maintainer still has to approve the final new and reconciled supplement rows as a whole, including these corrections. LDG-3286's evidence explicitly says this approval is awaiting. Its script's “awaiting the maintainer: none” means no unresolved row questions; it does not record that approval. Before WS49 starts, record acceptance of LDG-3285's final list, LDG-3286's final rows and the WS48 close review as Cut 28 sequencing requires. Seed v3 and the particular decisions (1)-(9) already have recorded acceptance; I found no need to ask those questions again.

**Scope and execution record**

`git diff --stat 196b2ae0 d962d101 -- R tests src` is empty. The additional name-only check including vignettes, DESCRIPTION and NAMESPACE is also empty. No tracked file was edited and no commit was made. No timing, full gate, full suite, package build or R CMD check ran. No source tree was loaded through pkgload; no E:, research tree or vendor data was accessed.

Git commands used the absolute worktree throughout:

```powershell
git -C C:/Users/maxth/ledgr-wt/ws48-close status --short
git -C C:/Users/maxth/ledgr-wt/ws48-close rev-parse HEAD
git -C C:/Users/maxth/ledgr-wt/ws48-close diff 4a39d3b4 64b4dcd3
git -C C:/Users/maxth/ledgr-wt/ws48-close diff --stat 4a39d3b4 64b4dcd3
git -C C:/Users/maxth/ledgr-wt/ws48-close diff 4a39d3b4 64b4dcd3 -- dev/lean_core/parity/switch_list/switch_check.R dev/lean_core/parity/switch_list/placement_sites_controls.R dev/lean_core/parity/switch_list/switch_check_source_controls.R
git -C C:/Users/maxth/ledgr-wt/ws48-close diff --stat 64b4dcd3 d962d101
git -C C:/Users/maxth/ledgr-wt/ws48-close diff --stat 196b2ae0 d962d101 -- R tests src
git -C C:/Users/maxth/ledgr-wt/ws48-close diff --name-only 196b2ae0 d962d101 -- R tests src vignettes DESCRIPTION NAMESPACE
```

R commands, each with one literal script:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/switch_list/placement_sites_controls.R' --repo=C:/Users/maxth/ledgr-wt/ws48-close --scratch=C:/Users/maxth/ledgr-wt/ws48-close-out/placement_scratch --out=C:/Users/maxth/ledgr-wt/ws48-close-out/placement_controls.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/switch_list/switch_check_source_controls.R' --repo=C:/Users/maxth/ledgr-wt/ws48-close --model-tree=C:/Users/maxth/ledgr-wt/ws48-close-out/placement_scratch/model_tree --scratch=C:/Users/maxth/ledgr-wt/ws48-close-out/source_scratch --out=C:/Users/maxth/ledgr-wt/ws48-close-out/source_controls.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/probes/prepare.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/copy/dev/lean_core/parity/evidence/ldg3286/supplement.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/copy/dev/lean_core/parity/evidence/ldg3286/registry_rewrites.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/probes/check_artifacts.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/probes/run_pin_check.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/probes/switch_check_source_controls_fixed.R' --repo=C:/Users/maxth/ledgr-wt/ws48-close --model-tree=C:/Users/maxth/ledgr-wt/ws48-close-out/placement_scratch/model_tree --scratch=C:/Users/maxth/ledgr-wt/ws48-close-out/source_fixed_scratch --out=C:/Users/maxth/ledgr-wt/ws48-close-out/source_controls_fixed.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/probes/sample.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/switch_list/debug_sites.R' --tree=C:/Users/maxth/ledgr-wt/ws48-close --out=C:/Users/maxth/ledgr-wt/ws48-close-out/debug --classes=C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/evidence/ldg3285/classify_debug_sites.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/switch_list/placement_check.R' --tree=C:/Users/maxth/ledgr-wt/ws48-close --evidence=C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/evidence/ldg3285 --out=C:/Users/maxth/ledgr-wt/ws48-close-out/placement_check.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/probes/switch_check_source_controls_fixed.R' --repo=C:/Users/maxth/ledgr-wt/ws48-close --model-tree=C:/Users/maxth/ledgr-wt/ws48-close-out/placement_scratch/model_tree --scratch=C:/Users/maxth/ledgr-wt/ws48-close-out/source_fixed_final_scratch --out=C:/Users/maxth/ledgr-wt/ws48-close-out/source_controls_fixed_final.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/probes/final_audit.R'
```

`run_pin_check.R` invokes switch_check.R exactly once with `--baseline=C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/evidence/ldg3285`, `--pin=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f`, `--candidate=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f` and `--candidate-tree=C:/Users/maxth/ledgr-wt/ws48-close`; stdout/stderr are `pin_check.txt` and `pin_check_stderr.txt`. Source controls invoke only the small source-only checker variants, not additional installed-pin checks.

Other inspection used absolute-path Get-Content/Select-Object, rg/rg --files, Import-Csv/Where-Object/Format-List/Format-Table and Get-ChildItem. I read the requested tickets, seed/review pair, README and supplement review sequence, plus deletion seed v2/addendum, the plan/census/checker/generators, relevant contract/governance text and the sampled source blocks. A first table inspection requested nonexistent descriptive columns; I corrected it to the actual `demonstration` field. Git required no ownership override; it warned about an unreadable user ignore file. R locale warnings exposed C1 rather than being treated as product failures.

Retained comparison records: `manifest_check.csv`, `supplement_reproduction.csv`, `extra_reproduction.csv`; raw and corrected source-control CSVs; placement/debug/placement-summary reruns; and seam, plan, refusal and supplement sample extracts. `final_audit.R` verifies the final byte comparisons and pin-diagnostic equality. Only C1's proposed patch was executed in a scratch copy; C2/C3 remain requested corrections, not claimed completed work.
