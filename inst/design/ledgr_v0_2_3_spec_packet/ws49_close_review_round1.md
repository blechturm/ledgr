Type 1 close review of workstream 49, round 1 (read-only).

Verdict: **CHANGES_REQUIRED**.

Reviewed commit: `8ad6641f6cc3d4b2344a967b3d95954d79684bf1`, detached worktree `C:/Users/maxth/ledgr-wt/ws49-close`. Base: `pre-lean-core^{commit}` = `0277f184bc87a0be07b8e10fb6cd395ea351aed0`. Standard: LDG-3293's workstream-49 close-review reason, with this round's explicit execution restrictions.

Two blocking discrepancies from accepted direction are below. C1 is present in the final source. C2 concerns the expressly requested per-revision history check. Neither requires a new design decision to implement the accepted direction. No NEEDS_TYPE_2 concern was established.

No R process was started. Execution conclusions below describe committed records, not independently reproduced results. Item 8 resource gates and item 9 timing records are in progress with the maintainer and are reserved for round 2; they are not findings or missing-evidence failures.

## Findings

### C1 ? Blocking: addendum rule 3's hold merge was not applied

**What is wrong.** `R/fold-loop.R:18` defines `ledgr_pulse_context_helpers()`, whose `hold` closure implements the aligned finite-position fast path itself (lines 22-25), falling back to `ledgr_pulse_context_current_targets()`. That owner, at `R/pulse-context.R:800`, has no fast path and is unchanged from the base. Meanwhile `ledgr_pulse_context_helper_bundle()` at `R/pulse-context.R:528` calls the fallback owner directly.

The accepted deletion-readiness addendum, rule 3, requires: "The aligned finite-positions fast path becomes the first branch of ledgr_pulse_context_current_targets(). The refusals move nowhere; every other input still reaches them." The frozen switch list identifies this function as `merge_owner`, with that authority. The name-map record also explicitly says `hold()` merges into it. None of amendment_ws49 through ws49g changes that instruction.

**Why it matters.** This leaves the accepted semantic-owner consolidation incomplete: two helper entrances implement the successful hold path separately. Existing value parity can pass without proving the merge. This is an LDG-3288 acceptance failure, not a claim of an observed differing target value. The final switch-check's 33 explained differences do not expose it: its presence/name checks are insufficient to establish this merge.

**Exact fix.** Move the existing fast path into the owner, leaving its refusal body intact, and make the fold helper call that owner. For example:

```diff
--- a/R/fold-loop.R
+++ b/R/fold-loop.R
@@
-# flat() reads the targets through ledgr_pulse_context_targets(); hold() returns the aligned finite positions directly.
+# The context helpers call their semantic owners.
 ledgr_pulse_context_helpers <- function(lookup) {
   force(lookup)
   list(
     flat = function(default = 0) ledgr_pulse_context_targets(lookup, default = default),
-    hold = function() {
-      p <- lookup$positions
-      if (is.double(p) && identical(attributes(p), list(names = lookup$universe)) && all(is.finite(p))) p
-      else ledgr_pulse_context_current_targets(lookup)
-    })
+    hold = function() ledgr_pulse_context_current_targets(lookup))
 }
--- a/R/pulse-context.R
+++ b/R/pulse-context.R
@@
 ledgr_pulse_context_current_targets <- function(lookup) {
+  positions <- lookup$positions
+  if (is.double(positions) &&
+      identical(attributes(positions), list(names = lookup$universe)) &&
+      all(is.finite(positions))) return(positions)
   universe <- lookup$universe
@@
-  positions <- lookup$positions
   if (is.null(positions) || length(positions) == 0L) {
```

Verify the existing hold/context refusal witnesses in both modes. Add a focused observation or mutation proof that an aligned `ctx$hold()` reaches the shared owner, through both helper constructors; equal values alone do not detect the current bypass. Record this as proof of the already accepted merge, preserving existing fixtures and oracles. Refresh the final source/install evidence after the patch.

### C2 ? Blocking under check 1: the initial move revision retains the harness fallback dispatch

**What is wrong.** The requested range has 29 commits touching `R/`. At its first revision, `2dd1cc4a`, `R/fold-loop.R:38` still defines `lean_loop_coverage()`, including the `execution$event_mode`/`db_live` branch at line 46. The package envelope at lines 133-142 still contains:

```r
hooks <- lean_hooks
pulse_cols <- tryCatch(lean_loop_coverage(execution, hooks$entry_refusal()),
                       ledgr_lean_not_covered = function(c) c)
if (inherits(pulse_cols, "condition")) {
  hooks$refused(pulse_cols$feature)
  return(lean_pin_envelope(execution, output_handler))
}
```

`R/fold-facts.R:62` also still reads `lean_hooks$capacity(max_events)`. `lean_hooks` and `lean_pin_envelope` are harness dependencies, not package definitions at this revision. The next R-changing commit, `0c5ba08c`, removes these references. They are absent at the reviewed head.

**Why it matters.** All 29 revisions contain only one actual fold-body definition; I did not find two complete package fold engines. Nevertheless the first revision fails the brief's stronger "no mode branch" and no-fallback requirement: it retains a route to the retired harness/pin engine and depends on harness bindings. An unbound fallback is not evidence that this revision has the required self-contained single execution path. No runtime/install failure is claimed without execution.

**Exact fix.** Present the initial move and its envelope/hook cleanup as one atomic revision before landing the series; at minimum coalesce `2dd1cc4a` and `0c5ba08c`, then rescan the resulting commit range. This is a history correction, so a new head-only patch cannot repair that revision. If the maintainer intends the requirement to apply only to the squash-merged release revision, explicitly record that scope decision instead of reporting the requested branch-history scan as passing. No history was changed in this review.

## What was checked and sampled

### History, deletion and lot ownership

- Scanned every R source at all 29 commits returned by `rev-list 0277f184..8ad6641f -- R`, including the envelope definitions and references to modes, harness fallbacks and dev loading. The plain and compiled seats represent one body, as accepted by interface 19.12. C2 is the historical exception. The final fold has no harness loader/fallback or availability-mode dispatch.
- Read LDG-3285's switch list, dispositions, call placements, check dispositions and refusal classifications, the final name map, and the final switch-check records. A Python CSV/text comparison confirmed exactly 33 log problems and 33 unique explanations with equal problem sets. The two planned deletions still present are `ledgr_plan_kind_text` and `ledgr_fold_fill_candidate`. Their retention, the two extra lot-helper deletions, and the new compile helper have dated approval in amendment_ws49e(1). The remaining explanations cite the accepted census, ticket or amendment. The extra LR-31 placement has ws49b(1) authority. This validates the explanation record, not a fresh R switch-check.
- Read the opening importer, replay block driver, terminal disposition caller, fold checked-fill boundary and operations in `R/lot-accounting.R`. They converge on `ledgr_lot_apply()` and its simple/general implementations. The inert compiled wrapper's oracle also uses the same R lot operations; it is not selected by the fold. Both leg-fee consumers call `ledgr_fill_leg_fees()`.
- Read O3's two passing FIFO-check logs and CSVs: 145,679 captured suite population entries; 18 generated streams/1,560 steps; 23 opening cases and 17 terminal streams; both modes. Eight product mutations fail parity. The unrelated-error control is explicitly not credited as reaching the simple-path comparator. The kernel arithmetic at the recorded 6ea0f21c build is unchanged at the final head: the later lot diff deletes only the two unused helpers and adjusts a comment. `R/` and `src/` have no diff from aeeb87d7 to the reviewed head.

### Merged refusals (more than eight)

Compared base-to-head source diffs and the final owners. The following sampled messages/classes and refusal order are retained. O4 witness outcomes refer to `ldg3292/o4_final/oracle_check_cut18.csv`; these were read, not rerun.

| Refusal sampled | Final owner / evidence |
| --- | --- |
| Non-numeric targets; duplicate names; non-finite targets; missing/extra instruments | `strategy-contracts.R:55` onward; R3 `character_targets`, `duplicate_names`, `plain_nan`, `helper_missing_instrument`, `extra_instrument`: IDENTICAL in both modes. |
| Sizing shape, duplicate IDs, outside-axis ID, non-numeric column, invalid typed value | `sizing-evidence.R:59` onward; corresponding R4 cases: IDENTICAL. Stale evidence still returns NULL. |
| Risk equity; close shape; missing/non-positive price on a nonzero target | `risk-model.R:417` onward; same ordered messages/classes/payload. Four condition-call changes are confined to ws49b(2)'s accepted fields/cases. The close-shape refusal has no recorded witness; its retained code was checked by diff, as O5 requires. |
| Cost proposal type/length before context type/length | `cost-model.R:419-423`; both predicates and literal aborts are unchanged by diff (O5). The merged output-shape assertion is debug-only. |
| State update shape, undeclared field, declared-value type, NaN/infinity | `strategy-state.R:345` and `:252` onward; R5 patch/value negative cases: IDENTICAL. Field lookup refusal retained after the undeclared-update check. |
| Retired/unknown context field; non-numeric/non-finite/misaligned hold positions | `pulse-context.R:224`, `:237`, `:810` onward; literal refusal bodies retained. C1 concerns the incomplete merge around these bodies. |
| Execution-view key order and unknown reason dictionary token | `fold-carrier.R:614-626`; key check is debug-only, dictionary refusal production, as addendum rule 7 specifies; direct carrier tests retain these checks. |

### Contracts and registry (twelve sampled rule groups/placements)

| Rule | Source/evidence assessment |
| --- | --- |
| One typed lot implementation | Import, replay, fold and dispositions route as above; O3 records agree. |
| LR-12 terminal physical writes | Fold records during pulses; `loop_publish`/`ledgr_facts_emit` transfer afterward. Item 6 records include the in-pulse store/sink detectors and faults. |
| LR-13 execution view and legs | Key/group checks debug-only; dictionary refusal retained. Call-placement witnesses cover the leg builder and view. |
| LR-14 reconciliation | P5 calls `ledgr_fold_reconciliation_check()` in production; equality refusal precedes the finite reconciliation check. |
| LR-15 plus ws48(7) P1 placement | `fold-facts.R:88`: generic append validator only in debug; production carries sequence/time. LR-31 narrows this as below. |
| LR-16 post-risk validation | Quantity handoff assertion debug-only; external target validation and economic admissibility remain production. |
| LR-17 equity | Fold's own carrier check debug-only; imported state remains checked at entry. |
| LR-18 publication/settlement | Payload input/epoch and settlement shape checks debug-only; coercion and position-fact effects remain production. |
| LR-26 fill deltas | `lot-accounting.R:581`: check all successful rows, or only rows before the first failing lot row, before rethrowing that lot refusal. P4 invokes it before installing the book. |
| LR-31 P1 deltas | `fold-facts.R:93-97`: production finite cash/position-delta refusal has the accounting validator's class/message. Final O1 overflow outcomes agree in both modes. |
| LR-29 kind checks | P3 debug block retains both checks; the compiled-selector corporate-plan admission remains production at E. |
| Identity rule 6 / schema 126 / retired controls | Exact current identity integer, old engine-field refusals, name-based NULL-valued retired-key checks, version/fingerprint gate with classed rebuild refusal; no migration/default reader found. Live probes remain round 2. |

For R195, independently applied the 62 approved field rewrites from `ldg3286/registry_rewrites.csv` to the base claims text, including substring rewrites and detecting-block lists. Every resulting field matches the reviewed `tests/claims.yml`; LCL-0276 is retired. The only added claims are LCL-0550/0551, for the approved O8 tests. No extra change to an existing claim field was found.

### Inventory and supplement (twenty rows)

Read approved rows, application records, and the named final test/helper bodies for R040, R081, R087, R089, R132, R133, R134, R135, R148, R158, R162, R168, R172, R195, R198, R205, R214, R216, R230 and R233.

- R040/R087 keep the original fixtures and add the approved actionable companions. Their projection populations and frozen plan field lists remain explicit.
- R089/R162 capture actual handler buffers before unwind, including pending fills and reference-bearing contents via deep copies. R162 keeps publication-first and adds the approved compact-record control.
- R132 keeps the original compensation/book, both opening-step mutants including the discarded-step mutant, and the one-step fill predicate. R135 covers simple/general kernels and the justified depth/ordered/block loops. R214 retains independent arithmetic and the original dust bound expressed inline.
- R133 keeps lot-derived positions; R134 changes only the authorized identity boundary. R148 keeps the logical-NA fixture: the product now avoids resolving an empty fill set, rather than changing that fixture's type.
- R158's rejection growth issue was fixed in the product with one capacity calculation. R168 follows the accepted leg-write/sequence order and tests actual first changes. R172 retains stop populations and separate processed/duplicate-row controls.
- R198's helper checks anchor multiplicity, restoration, frozen observations and cache invalidation. R205 supplies hydrated fixture planes without a product long-frame fallback. R216 separates economic production refusals from debug shape assertions. R230 retains the literal state-view class vector. R233 keeps the writer/handler/sink in its scan, with the specific ws49(6) allowances.

The `applied_g*.csv` files preserve intermediate BLOCKED rows; I did not interpret them as final passes. Their sampled causes are resolved in the later source and amendments just described. Final suite execution is still required. No unauthorized fixture/oracle change was established in these samples. The strict cash-vignette/LTB-0037 correction has its separate ws49c(A) reason; it was not treated as an unexplained test change.

### Oracle and obligations

- **O1/O4:** counted the committed final check CSVs: each O1 mode has 3,064 IDENTICAL, 489 ACCEPTED, two RETIRED, no FAIL (cut18 separately skipped). O4 has 264 IDENTICAL, eight ACCEPTED, 18 RETIRED, no FAIL. Scoped transformations preserve other ordered cells/types/populations and then check frozen digests. Authority registry and control records cover unrelated table and key/value changes, unknown/mismatched authority, wrong digest/transformation, unused rows/items and inconsistent identities. The eight O4 acceptances change only the authorized condition-call field.
- **O2:** interface 19.16 records the maintainer's private reference (193 identical/14 accepted/zero differing) and H1 paired check, including the provider-version host-drift explanation. Private data and repositories were not accessed; final applicability remains for the maintainer to confirm in round 2.
- **O3/O5:** FIFO records and moved refusal diffs assessed above; C1 is the uncovered merge-application discrepancy.
- **O6:** final fault summary accounts for all 139 rows: 111 CAUGHT, 13 RETIRED, 12 item-6 routes, three controls. Read final sites/reanchors and ws49d decisions. Debug-on re-registration of the three accounting faults, R230's reached red/green result, room_without_entry's inapplicable capacity rows, and nonfill_commit_late's retirement follow ws49d(1)-(4). capture_validation_deferred's oracle-based detection follows the later ws49e(2) clarification.
- **O7:** committed conservation results cover 226 runs/candidates per mode; lookahead and corruption controls are recorded as detected. No fresh execution was performed.
- **O8:** read the new tests and red/green CSVs. Both modes record reached failures for the two empty-valued-prefix faults, error replacement and rollback omission; the visibility fault exposes a leg before commitment. The empty-prefix substitution is explicitly approved by ws49e(2). Recorder retirement and asynchronous-interrupt residual are explicit ws49d decisions, with six deterministic interrupt tests recorded.
- **Items 5/6/10 and 19.12:** worker-origin/debug/entry/store controls, preparation/edge/digest proofs, batch-one/bound-8/normal paths, rejection growth/order, terminal first/middle/final faults and hashed-frame proofs have committed results. Item 10 records 38/38 rows, 42/42 sites and 7/7 family cases in each observed mode, plus discriminating controls. The three state-fixture-only assertions are disclosed, not claimed reachable from external input.
- **Items 8/9:** in progress with the maintainer; no judgment in round 1.

## Needs execution in round 2

These checks were not independently completed because R is prohibited in round 1:

1. Final `switch_check.R`, against the final installed package and final source tree, compared with the approved 33-difference record and any effects of C1/history correction. No rerun was made here.
2. Install the final reviewed code once into the review output library, then full suite with debug **off and on** against that install, with actual selected mode and source/install identity recorded. This includes the remapped gate/control tests and the hold-owner proof for C1. No install or suite was run here.
3. Final `R CMD check`; assess the maintainer's final log. No final WS49 check pass was found in the reviewed records, and none is claimed; interface 19.16 explicitly leaves it pending. Earlier feature-cut check logs are not a substitute.
4. `oracle_check.R` on the committed O1 outcomes in both modes with frozen acceptances/dispositions, plus the final O4 scoped check. The read-only review of their records is not a rerun. If C1 changes the candidate build, confirm final-build parity applicability as well.
5. Installed retired-control probes: all five keys, including NULL, at the documented argument/control entrances; old/missing/non-current identity rules and stale engine fields, with the specified classed refusals and no fallback.
6. Installed store-version/fingerprint probes: schema 125 and other non-current/missing/mismatched markers must refuse with `ledgr_store_rebuild_required` / `ledgr_invalid_store`, without migration or modification of the old store.
7. Reassess execution-backed FIFO, merge-witness and placement proofs if final patches alter their owners; existing committed records were inspected, not reexecuted. In particular, demonstrate C1's common-owner path and preserve its refusal witnesses.

Also assess the already-running item 8 resource gates and item 9 descriptive timing records when the maintainer supplies them. Do not start another timing/resource run for this review. The final suite/check and those records remain close requirements, not round-1 failures.

## Matters remaining with the maintainer

C1 needs implementation and final-code proof. C2 needs an atomic landing history or an explicit decision narrowing the per-revision criterion. The round-2 logs and in-progress resource/timing records still need assessment before a close verdict can pass.

The routed findings file was read and incorporated: the private supplied-substrate range gap, DuckDB error masking, and switch-added risk/price work are already routed to cleanup; the strict vignette issue is fixed; the state-fixture assertions and historical timing scripts are disclosed; qlcal host drift is recorded. Their accepted routing is not reopened here. The finalizer-source question remains subject to item 8's resource results. Preserve these routes in the close record.

## Commands and read-only method

All git commands used `git -C C:/Users/maxth/ledgr-wt/ws49-close`. Initial ownership refusal was resolved with the expressly permitted `C:/Users/maxth/ledgr-wt/ws49-close-out/review_gitconfig` and `GIT_CONFIG_GLOBAL`; no repository/global user configuration was changed.

Commands included:

```powershell
$env:GIT_CONFIG_GLOBAL='C:/Users/maxth/ledgr-wt/ws49-close-out/review_gitconfig'
git -C C:/Users/maxth/ledgr-wt/ws49-close status --short
git -C C:/Users/maxth/ledgr-wt/ws49-close rev-parse HEAD
git -C C:/Users/maxth/ledgr-wt/ws49-close rev-parse 'pre-lean-core^{commit}'
git -C C:/Users/maxth/ledgr-wt/ws49-close rev-list --reverse 0277f184..8ad6641f -- R
git -C C:/Users/maxth/ledgr-wt/ws49-close log --oneline 0277f184..8ad6641f -- R
git -C C:/Users/maxth/ledgr-wt/ws49-close ls-tree -r --name-only <revision> R
git -C C:/Users/maxth/ledgr-wt/ws49-close show <revision>:<R-file>
git -C C:/Users/maxth/ledgr-wt/ws49-close grep -n 'lean_pin_envelope\|lean_hooks\|lean_loop_coverage' 2dd1cc4a -- R
git -C C:/Users/maxth/ledgr-wt/ws49-close grep -n 'lean_pin_envelope\|lean_hooks\|lean_loop_coverage' 0c5ba08c -- R
git -C C:/Users/maxth/ledgr-wt/ws49-close diff 0277f184 8ad6641f -- <sampled R/test files>
git -C C:/Users/maxth/ledgr-wt/ws49-close diff 6ea0f21c aeeb87d7 -- R/lot-accounting.R
git -C C:/Users/maxth/ledgr-wt/ws49-close diff --quiet aeeb87d7 8ad6641f -- R src
```

Also used `diff --stat`, `--numstat`, `--name-only`, and `--check`; whitespace-only output from the last was not reported as a finding. File discovery/reads used `rg --files`, `rg -n`, `Get-Content`, `Select-Object`, `Select-String`, and inline Python (`pathlib`, `csv`, `re`, `json`, `collections`, read-only git subprocesses). Python enumerated the 29 source revisions, compared merge-owner text, matched the 33 switch explanations, counted outcome CSVs, and applied the registry's approved text substitutions to the base for comparison. An unavailable PyYAML import was replaced by parsing the registry's single-line JSON-compatible fields; no dependency was installed.

Tracked files were not edited; the worktree remained clean. No R, install, suite, timing, memory measurement, E: access, private-data access, commit or push occurred. The only output files created are this requested report and the explicitly permitted ownership configuration.
