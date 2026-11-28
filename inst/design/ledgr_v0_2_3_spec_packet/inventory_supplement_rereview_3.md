Verdict: **CHANGES_REQUIRED**.

Mode: **Type 1 focused re-review 3**, LDG-3285 placement table and successor checker, Cut 28 workstream 48. Fresh independent session; I wrote none of the reviewed material.

Reviewed `4a39d3b4`, including `93d31b6d..4a39d3b4` and decision (7)'s `e2d6d3ef`, on 2026-11-28. Decision (8) governs this review. The findings below enforce accepted placements and the promised checks; they propose no new execution semantics. P2's lexical hardening is not requested again.

| Previous finding | Result | Evidence |
| --- | --- | --- |
| P1 | not resolved | The eight previously named omissions now have rows or the stated lot-input exclusion, and the leg/provider plan changes are correct. Coverage still omits LR-29's compiled-selector call; the cost-shape assertion's successor owner is also unaccounted for correctly. Q1-Q2. |
| P2 | out of scope by decision (8) | Nested owners and negated/reassigned/shadowed flags remain deliberately unsupported. The replacement behaviour-witness item needs the correction in Q4. |
| P3 | resolved | Every one of the 35 rows has a positive exact count. Removing all matching sites from each row's synthetic owner was detected in all 35 controls. |
| P4 | not resolved | `.ledgr_debug` is recognized and the residual direct-refusal predicate is owner-scoped and requires existence. However, it uses a deleted owner for the cost assertion and entirely skips assertion existence for call-covered refusals. Q2-Q3. |
| P5 | resolved | Top-level containing definitions for all placement owners are compared with installed definitions. The single installed-owner tamper run reproduced the committed 180-problem control, including exactly the named definition mismatch. |
| P6 | resolved | Freeze and verification share `md5_lf()`. All 14 manifest entries match in this checkout; no baseline-change problem appears. |

The provider's census entry is correctly `change` / `debug_only`, and both `ledgr_fill_leg_block` and `ledgr_carrier_provider_view` are `change` in the authoritative list and its generator. The provider conversion, settlement installation/coercion/position-facts update, writer admission, execution-view dictionary refusal, reconciliation and imported-state checks have separate production rows. Decision (7)'s P1 append validator is now a mandatory debug row; the current lean source remaining unguarded is correctly reported as future switch work, not an accepted production exception.

The exclusions are reasonable: the envelope wrapper is dispatch rather than a validation site, and the FIFO head-sign/step counters and facts-post counters are witness bookkeeping. Their consuming checks have rows. The merged lot-input exclusion is justified because the original shape/type/distinct-position checks and retained economic checks share a refusal message; its promised behaviour proof must distinguish them. It is not permission to drop the original checks. Shared validators and external/import checks must remain usable in production.

**Q1 — Blocking: the second LR-29 placement is missing.**

`lean_core_rules_ledger.md:48` and LDG-3289's acceptance (`tickets.yml:10134`) require both `ledgr_fold_plan_event_kinds()` and, under `spot_fifo`, `ledgr_require_compiled_spot_fifo_event_kinds()` on the pulse plan in P3, in debug. The table checks only the first. The old harness makes both calls (`dev/lean_core/plan.R:354`); it retires. The second function's unchanged production census rows preserve its body and external admission use, not this P3 call's existence or branch.

`lr29_probe.R` establishes that the conforming fixture can omit the second call, or call it unguarded in P3, and still pass all 35 frozen rows. One additional row detects each variant. LDG-3292's current witness item also misses it because it enumerates this same incomplete table.

Add this row to `call_placements.csv` and its controls, then refresh the affected frozen digest and evidence:

```csv
"ledgr_fold_envelope_plain/p3_plan","ledgr_require_compiled_spot_fifo_event_kinds","","1","debug","","","LR-29 and LDG-3289: under spot_fifo, P3 checks the plan kinds in debug; the separate corporate-action-plan admission at E stays in production"
```

Keep the existing standalone production census dispositions. The behaviour fixture must select `spot_fifo` and reach this particular P3 call, rather than count its E caller.

**Q2 — Blocking: the cost assertion is required in an owner that must be deleted.**

The census correctly says `R/fold-carrier.R::ledgr_plan_resolve#1` survives in debug on the merged resolve. Deletion-readiness seed v2 Section 4.4 explicitly deletes `ledgr_plan_resolve()` and puts its output-shape assertion in `ledgr_cost_model_resolve()`. But `switch_check.R:126-135` maps only `merged_into` package functions to another owner. The plan marks `ledgr_plan_resolve` as `delete`, so the debug check at lines 164-170 still demands its assertion in `ledgr_plan_resolve`.

This is not wholly switch work, contrary to the README's explanation of the model. Keeping that function violates the deletion check; deleting it and moving the assertion correctly violates the debug census check. My source-only model probe does the latter: 53 problems remain, including "debug-only refusal missing from its owner's debug branch ... (owner ledgr_plan_resolve)". The model originally had 54.

Map this source refusal to its accepted successor. For example, before the package-plan lookup in `owner_of()`:

```r
if (identical(file, "R/fold-carrier.R") && identical(fn, "ledgr_plan_resolve"))
  return("ledgr_cost_model_resolve")  # deletion-readiness seed v2, Section 4.4
```

Also give the internal placement an explicit row, which ties this merged owner's source to its installed definition:

```csv
"ledgr_cost_model_resolve","rlang::abort","The cost resolver must return one price and one fee per fill.","1","debug","","R/fold-carrier.R::ledgr_plan_resolve#1","deletion-readiness seed v2 Section 4.4: delete ledgr_plan_resolve; keep its output-shape assertion in debug on the merged resolve"
```

Add controls for the conforming move, the assertion deleted, and the assertion left in production. Refresh the baseline and the model explanation. Do not keep the deleted function to satisfy the checker.

**Q3 — Blocking: a guarded call exempts the callee's refusal even if its body is gone.**

At `switch_check.R:143-164`, membership in `via_call` bypasses the entire debug-refusal check. A placement row checks that the caller contains a guarded call; it does not establish that the called validator still asserts anything.

In separate model copies I replaced the whole body of `ledgr_fill_input_check()` with `invisible(TRUE)`, and then separately did the same to `ledgr_facts_debug_settled()`. Each source check returned the identical ordered 54 problems as the original model. Neither deletion added a problem. These functions are respectively `change` and a moved name, so the installed-function pass does not require their original bodies either. They are not the explicitly behaviour-witnessed lot-input exception.

Consequently, after independent switch work resolves the model's other problems, these no-op bodies can escape the successor checker. This is an assertion-existence gap, separate from the deliberately unimplemented lexical analysis. I did not build or claim a passing fully switched installed package.

Fix the exemption so `via_call` changes only how branch placement is established, never whether the refusal must exist. For every non-behaviour-exempt debug census row, resolve its final owner and require its original class/message key in that owner's sites. If the row is call-covered, permit the assertion itself to be locally unguarded inside its debug-called validator; otherwise retain the new debug-existence and production-exclusion tests. The core predicate is:

```r
if (disp == "debug_only" && !cen$site_id[k] %in% behaviour_witnessed) {
  o <- owner_of(cen$file[k], cen$fn[k])
  ok <- paste(o, kk, sep = " :: ")
  if (is.na(o) || !ok %in% union(own_keys, own_debug_keys))
    fail("debug-only refusal missing from its owner: ", cen$site_id[k])
  if (!cen$site_id[k] %in% via_call) {
    # Retain the current owner-scoped debug-existence and
    # production-exclusion checks here.
  }
}
```

Include those mapped validator owners in installed/source definition correspondence unless their installed bodies are already required to equal the pin. Register both no-op controls. This keeps the source checker simple and preserves the explicit lot-input behaviour exception.

**Q4 — Blocking: the behaviour-witness acceptance needs per-site, conditional evidence.**

The new item (`tickets.yml:10197`) has the right purpose, but its literal requirements cannot be satisfied reliably. It counts "every callee" over a trading run. `rlang::abort` occurs in both debug and production rows, so a debug-off run is simultaneously asked to record zero and a positive call count for that callee. Valid trading also should not raise the production `chunk_rows` or dictionary refusals. Shared validators have legitimate production callers. Aggregated counts cannot separate the two publication sites or the two disposition calls, nor establish a particular assertion's reach. A valid run's zero assertion failures proves no retained refusal behaviour.

The phrase "each shown to reach its site" points in the right direction, but does not resolve those conflicting count requirements or define separate conditional fixtures. In particular, the direct `chunk_rows` assertion must refuse in both modes on invalid admission; it must not be forced to run during an otherwise valid trading run.

Replace the acceptance item with this text:

> Behaviour witnesses for the placements (amendment_ws48 (8)): on the final installed candidate, record coverage by owner, target, literal and individual required site for every call_placements.csv row, including every site in rows with count greater than one, and every assertion family in behaviour_witnessed.csv. Use small deterministic fixtures as needed to reach each path, with the selected debug mode independently observed. For ordinary debug-only validator calls, use S1 pass-through mocks with calls attributed to the listed owner and site: zero there with debug off and a positive count there with debug on. Calls from another owner or site do not count. For direct assertions, also use an input violating that assertion while satisfying retained economic/admission rules: the original class/message refuses with debug on and that assertion does not refuse with debug off. A countable validator call must also retain its refusal behaviour, shown by its existing negative witness or a named violating fixture. For production work, prove its listed site executes with debug off; for conditional production refusals, use a violating fixture and require the original refusal in both modes. Prove each site's reach independently of a zero count or refusal. Include the empty and nonempty publication paths, both disposition paths, P1 posts, risk, explicit and implicit diagnostics, and LR-29's spot_fifo path. The merged lot-input witnesses distinguish shape/type/distinct-position assertions from retained economic refusals despite their shared message. Missing site coverage, unrelated errors and calls elsewhere fail. Demonstrate these behaviour witnesses rejecting the runtime consequences of re-review 2 P2's nested/unused-owner, negated-branch, reassigned-alias and locally shadowed-flag controls on mutations of the installed bindings. This does not require lexical hardening of the source checker.

This implements the maintainer's chosen replacement for P2. It does not restore P2 as a blocking request to rewrite `placement_sites.R`.

**Q5 — Optional: refresh the derived placement summary and README counts.**

The committed `placement_check.csv` still calls `ledgr_fill_leg_block` unchanged. Rerunning its existing generator into this review directory gives `change` and seven distinct cited unchanged functions rather than the committed summary's ten. The README's plan table also says 1,919 unchanged / 25 changed, while `list/switch_list.csv` has 1,912 / 32. Its debug-only census count is 14 while the current census has 20. These summaries make the corrected authoritative evidence harder to read, but are not checker inputs.

Regenerate `placement_check.csv` using its existing generator and refresh the README's derived counts from the current plan/census. Label historical counts explicitly if retained. No production or test change is needed.

The vacuous-pass answer is therefore mixed. All 35 listed mandatory rows are now visited and reject zero sites. The known lexical false positives remain deliberately possible and require the corrected runtime witnesses. Independently, the missing LR-29 row and call-covered no-op validators are untested obligations in the successor checker. The lot-input refusal is also deliberately outside its source checks and needs the named behaviour proof. A `SWITCH CHECK PASS` alone cannot certify those behaviours. The `--sources-only=1` option is a model control, not installed-candidate acceptance.

Sampling and execution:

I read the requested prior review, scope decisions and README sections in order; the focused commit diffs; LR-13-LR-18 and LR-22/LR-26/LR-28-LR-30; pulse-plumbing R1-R4 and Section 4; the shipped fold-core/carrier/accounting contract rule groups; the deletion-readiness cost/risk merge rules; the seam seed's S1 and mode-proof text; the placement, debug-site and behaviour tables; the checker, scanner, digest and control implementations; and affected plan/census/generator rows. Source sampling covered all seven moving modules' validation/debug calls and the payload, leg builder, provider adapter, diagnostic writer, settlement/import, lot-input and standalone validator bodies. No `R/`, `src/` or `tests/` changes occur in the reviewed range.

The supplied controls produced 18 successful records: conforming, 16 mistakes and today's-code model. The required model check returned exactly the committed ordered 54 problems: 13 placement problems, 36 retired refusals, two cost-owner problems and three outstanding risk-merge refusals. The cost-owner problem is not discharged by making the accepted switch. My additional controls are recorded in `probe_summary.csv`, `all_zero_site_controls.csv`, `manifest_check.csv` and `lr29_controls.csv` beside this report. The installed-owner run matched the committed 180-problem tamper control after startup-output formatting was excluded.

R commands run (each invocation used one literal script):

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/switch_list/placement_sites_controls.R' --repo=C:/Users/maxth/ledgr-wt/supp-review --scratch=C:/Users/maxth/ledgr-wt/supp-review-out/rereview3/placement_controls_scratch --out=C:/Users/maxth/ledgr-wt/supp-review-out/rereview3/placement_controls.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/switch_list/switch_check.R' --baseline=C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3285 --candidate-tree=C:/Users/maxth/ledgr-wt/supp-review-out/rereview3/placement_controls_scratch/model_tree --sources-only=1
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/switch_list/switch_check.R' --baseline=C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3285 --pin=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --candidate=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --candidate-tree=C:/Users/maxth/ledgr-wt/supp-review --tamper=ledgr_fill_event_payload > 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview3/check_control_installed_owner.txt' 2>&1
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview3/review_probes.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review-out/rereview3/lr29_probe.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/switch_list/placement_check.R' --tree=C:/Users/maxth/ledgr-wt/supp-review --evidence=C:/Users/maxth/ledgr-wt/supp-review/dev/lean_core/parity/evidence/ldg3285 --out=C:/Users/maxth/ledgr-wt/supp-review-out/rereview3/placement_check.csv
```

`review_probes.R` invokes the source-only checker on the unchanged model and four copied model variants, with full arguments and log destinations in the script. Its first invocation stopped in my zero-site AST mutation because assigning R NULL removed a call element; I corrected the probe to preserve the element and ran it successfully. No reviewed code or test was changed. R emitted startup locale warnings; PowerShell added formatting around stderr in the redirected installed-control log.

Other commands were absolute-path `Get-Content`, `rg`/`rg --files`, `Import-Csv`, `Group-Object`, `Get-ChildItem` and `Compare-Object` reads, and `git -C C:/Users/maxth/ledgr-wt/supp-review` with `status --short`, `rev-parse HEAD`, `diff 93d31b6d 4a39d3b4` (stat and focused paths), `diff --numstat 93d31b6d 4a39d3b4 -- R tests src`, and `show e2d6d3ef` (stat and focused paths). One source search included a nonexistent `R/fold-state.R`; the actual state/import definitions were then read from `R/fold-engine.R`. Git needed no ownership override and only warned that a user ignore file was unreadable.

The installed pin checker ran once. No source tree was loaded with pkgload; no timing, full gate, full suite, build or R CMD check ran. Probes and retained outputs are under this review directory. No tracked file was edited, and final Git status was clean. No commit was made.
