# Cut 52 independent review, round 1 (revision 1)

Role: record, independent ticket-cut review for v0.3.0.
Status: accepted 2026-12-22
Authority: review record accepted with the Codex-drafted
[brief and response together](../rfc_cycle.md#briefs). [Cut 52](tickets.yml)
records the disposition and implementation authority.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-22.
Verdict: PASS_AFTER_PATCHES

## Brief supplied to the reviewer

Mode: Independent ticket-cut review, Type 1 then Type 2. Brief drafted by Codex at the maintainer's request for a fresh Claude CLI review and iteration.

Review ledgr v0.3.0 Cut 52 revision 1 on release/v0.3.0, 19c05266, with local design records. Read inst/design/ledgr_v0_2_3_spec_packet/tickets.yml SHA-256 a03f82d9330998d9c34489581a2b0778073898b45fc29267f2df5a3331552df5 at lines 10966-11167, 12603-12645 and 23663-end. The maintainer explicitly chose Claude CLI for this review, superseding the Codex reviewer named in the draft. Read AGENTS.md, inst/design/rfc_cycle.md (briefs, reviews), inst/design/rfc/rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md including U1-U3, the relevant maintainer decisions, final review, macro plan and contracts, benchmark methodology, code, tests, harness and spike evidence as needed. Verify independently against current sources.

Type 1 first. Are the inputs right and how do you know? Does every accepted requirement have an owner and detecting evidence? Respect the NEEDS_TYPE_2 stop rule for issues with the accepted design.
Type 2 next. Challenge the draft grouping, dependencies, review points and implementation choices per workstream, particularly S2-S6, S9-S10, S13-S16, Section 8, the proposed evidence, performance comparators and gating. The maintainer requires no speed regressions. Identify concrete problems, proportionate resolutions and any genuine maintainer decisions. No implementation.

Use only read-only file and search tools inside this repository. No shell, writes, delegation, commit or push. Return the Markdown review in your final response with one overall verdict, findings numbered by severity and mode, actionable corrections, file:line evidence, and verification limits. Keep it focused. Do not write a file.

## Independent review

# Cut 52 revision 1 review: Type 1, then Type 2

**Overall verdict: PASS_AFTER_PATCHES, with acceptance blocked on one maintainer decision (M1, the timing gate).**

- **Type 1.** Every accepted requirement has an owning ticket and a detector. That covers S1–S18, U1–U3, D1–D9 and the six final_review_v2 corrections. The inputs need bounded corrections (findings 3–8). I found one narrow design gap that goes to `NEEDS_TYPE_2` (finding 12).
- **Type 2.** The workstream grouping holds. As drafted, the timing gate would fail a candidate that is no slower than the base. That needs a maintainer decision before LDG-3373 freezes the protocol.

## Inputs verified

- **Format markers match the identity block:**
  - store 130, saved sweep 7, provenance v2 and reproduction key v2 (`R/experiment-store-schema.R:1-4`);
  - walk-forward session v1 (`R/walk-forward-folds.R:1`) and candidate v2 (`R/walk-forward-identity.R:1`);
  - promotion v3 (`R/promotion-context.R:1`);
  - seed marker v1 (`R/rng.R:129-130`, `R/walk-forward-inspection.R:240,304`);
  - the session row has no strategy digest or seed rule (`R/walk-forward.R:1078-1105`);
  - `DESCRIPTION:3` is 0.3.0.
- **Evidence paths exist:** the cited spike evidence, `dev/bench/v0_2_3_cut51_portability/{recovery,handoff}.R` and the shared harness files.
- **Retained classes exist:** `R/strategy-preflight.R:1052`, `R/backtest-runner.R:970`, `R/sweep.R:854`.
- **Signal enclosure:** the constructor binds `fn`, the three quantities and `validate_qty`, all forced (`R/signal-strategy.R:52-66`). A template check is feasible.
- **Restart order holds:** the identity check (`R/run-registration.R:83`) precedes the deletion (`R/backtest-runner.R:505-517`).
- **Historical bounds:**
  - `cut28-switch-1` bounds are a placeholder of 1000, so no cell was ever gated (its `protocol.md:151-154`).
  - The only neutral-change protocol, `cut17-helper-1`, used 1.02.
  - The 1.0 bounds in cuts 13–20 gated optimisations that were expected to win.

## Findings

### Type 2: timing and gating

**1. [High, Type 2, maintainer decision M1] A strict ≤ 1.000 bound on every cell cannot pass a candidate of equal speed.**
- **What the cut proposes** (`tickets.yml:11076-11112`):
  - about 22 independently gated cells;
  - each must satisfy median candidate / median base ≤ 1.000 unrounded;
  - no margin, no retry, and "a valid miss, even near noise, requires correction".
- **Why it fails:**
  - For a cell the change does not touch, the median ratio falls either side of 1 with roughly equal probability.
  - The manual measures about 1% A/A spread on cells of 3 s or more, and about 5% per pair below one second (`benchmark_methodology.qmd:311-318`).
  - With about 22 cells, an equal-speed candidate passes every cell with probability near 2⁻²² if the cells vary independently. Shared host noise raises that, but not to a usable level.
  - The required "correction" does not exist when there is no real regression.
- **Correction.** Before LDG-3373 freezes anything, the maintainer should define "no speed regression" in operational terms. I recommend:
  - a per-cell bound of 1 + m for cells of 3 s or more, with m taken from the recorded desktop noise; `cut17-helper-1`'s 1.02 is the precedent;
  - plus a structural proof that no work was added per pulse, per fill or per candidate (finding 11, seven-shapes walk).

  Alternatives:
  - keep 1.000 and pre-register what happens after a miss within noise;
  - change the harness to a paired statistical test. That needs an A/A run under rule 12.

  Either way, record the choice as the maintainer disposition the harness requires (`benchmark_methodology.qmd:341-351`).

**2. [High, Type 2, maintainer decision M1] Cells dominated by new mandated work are base-ratio gated.**
- **Affected cells** (`tickets.yml:11099-11103`):
  - **Preflight and construction:** S2 analyses both scopes recursively with binding-flag checks; S5 reparses and compares; S3 builds the provider map; S12 captures versions; S6 computes the digest.
  - **Trusted reconstruction:** S11 adds checks before parsing.
  - **Save and reopen/select:** S6 adds component hashes on every row.
- **Why it matters.** These cells can meet 1.000 only if unrelated code is optimised to offset the new work. The cut already treats new actions descriptively (`:11109-11112`), but these are existing actions doing new required work.
- **Correction.** The maintainer should decide whether these cells are gated (accepting compensating optimisation as scope) or report per-call costs against an absolute budget. I recommend:
  - gate the research-iteration cells: run, fold, sweeps, walk-forward and promotion. Their added O(1) work should be lost in noise.
  - report preflight, construction, trust, save and reopen as per-call seconds against a budget the maintainer sets.

**3. [Medium, Type 2] "Freeze one protocol before product edits" cannot cover the composed cells.**
- **The problem:**
  - The composed run, fold and sweep workloads (`:11107-11108`) call `helpers =` and check `composed_helpers` evidence that only exists after LDG-3382.
  - A protocol is never edited after its first record (`benchmark_methodology.qmd:268-270`).
  - Intermediate closes at 86–88 cannot run those cells.
  - A second attempt under one label needs a maintainer disposition (`:341-345`).
- **Correction:**
  - Freeze `cut52-core-1` in WS85.
  - Freeze `cut52-composed-1` at the start of WS89, before composition code is written. Its base arm is fixed at 19c05266.
  - Use a distinct label for each product close, and `--cells` for affected subsets (`dev/bench/timing/runner.R:17`).
  - Run both protocols in full at 90.

**4. [Medium, Type 2] The composed comparator is ambiguous.**
- **The problem:**
  - "Equivalent hand-inlined base code" could mean helper bodies pasted flat into the root.
  - S10 deliberately creates helper closures on every call (synthesis §5, line 454).
  - Against a flat comparator, the accepted design is slower by construction.
- **Correction:**
  - The base arm runs the byte-identical S10 composed text, supplied as an ordinary function. Per-pulse work is then equal.
  - Verify that base preflight admits that text during the LDG-3373 dry run.
  - Report closure cost against flat inlining descriptively under WS9 (LDG-3383).

**5. [Medium, Type 2] The resource gate adds an elapsed-time gate on n = 3 outside the shared harness.**
- **The problem:**
  - "Apply ≤ 1.000 separately to matched elapsed medians" (`tickets.yml:11121-11122`) is a coin flip on three runs.
  - It conflicts with `AGENTS.md:116`: before/after timing gates use the shared harness.
  - The contract requires only the memory ratios and parity (`contracts.md:3870-3892`).
- **Correction:** report H1 elapsed time descriptively. If full-history elapsed time must be gated, make it a harness cell.

### Type 1: coverage, inputs and evidence

**6. [Medium, Type 1] The baseline topics leave out tests that pin the formats the cut changes.**
- **What is missing:** the filter (`tickets.yml:11006`) omits these files:
  - `test-candidate-evidence.R`, which covers the seed marker and candidate v2 at `:114-162,260-302`;
  - `test-persistence-current-format.R`;
  - `test-execution-and-feature-identity.R`;
  - `test-verification-store-and-codebase-gates.R`;
  - `test-persistence-telemetry-and-recovery.R`;
  - `test-selection-status-and-eligibility.R`;
  - `test-scoring-and-feature-start.R`.

  Each references markers or hashes that the cut bumps (my Grep counts).
- **Correction:** under rule 11, record a full debug-suite run on the installed base, or extend the filter. Revise the 1,488 baseline accordingly.

**7. [Medium, Type 1] The scope of the U1 narrowing is ambiguous.**
- **The problem:**
  - LDG-3381 narrows `test-persistence-completion-evidence.R:143-168` "only where U1 applies". That test is an already-INCOMPLETE direct run, not FAILED or RUNNING.
  - S15 also requires "a repeat returns the same result" and narrows the refusal "for terminal runs" (synthesis:288).
  - A repeat after publication reaches the repair path on a terminal-status run, which currently refuses at `R/derived-state.R:48-51`.
- **Correction:** state that repair of a verified terminal run (DONE or INCOMPLETE) with an empty prefix also returns the U1 state. The expectation at `:166-167` then changes, citing U1. Keep the refusal when proof fails.

**8. [Medium, Type 1] Activation lands at 86, but its teaching remedies wait until 90.**
- **What breaks at 86:**
  - S4 refuses unqualified calls into attached packages. `vignettes/strategy-authoring-tools.qmd:78,1040` attaches dplyr and calls `setdiff`.
  - `vignettes/reproducibility.qmd:310-344` teaches captured values as Tier 2.
- **Why it matters.** Both are wrong or failing at the 86 close, against "keep all existing public flows coherent at each close" (`tickets.yml:11043-11045`) and rules 6–7.
- **Correction:** move the minimum vignette, example and test-assertion remedies into LDG-3377. LDG-3384 keeps the new-workflow teaching.

**9. [Low–Medium, Type 1] There is no path if helpers slip.**
- **The problem:** WS90 depends on WS89 (`tickets.yml:12642`). LDG-3384 and LDG-3385 assume helpers, yet the cut opening and S1 promise that the repairs ship even if helpers slip (`:10975-10977`).
- **Correction:** add a rule: if WS89 is dropped or reaches maintainer escalation, WS90 runs without the helper cells, helper teaching or composed protocol.

**10. [Low, Type 1] Smaller ownership and wording gaps:**
- **a. Walk-forward draw controls.** Today's draw key includes `feature_set_hash` and `alias_map_hash` (`R/walk-forward-identity.R:128-140`). U2 excludes them, but LDG-3378's fixed-draw controls omit them. Add them.
- **b. "Hosts".** LDG-3377 says "across hosts" and the WS86 reason says "every host", while the baseline says "no cross-host claim". Define a host here as an execution process: serial, worker or fresh session. A second machine belongs to WS13.
- **c. MASK-1 controls.** The S18 controls for attachment order and redefinition after admission (synthesis:328) have no owner for ordinary strategies; only LDG-3383 covers helpers. Add them to LDG-3374 or LDG-3377.
- **d. Overlap between WS86 and WS87:**
  - LDG-3377 lists S11–S13, which LDG-3379 and LDG-3380 also own.
  - State which v4 audit fields 86 writes.
  - State whether the shape check before evaluation moves into 86, since 86 already rebuilds signal recovery.
- **e. Dependency wording.** LDG-3377 switches the format "together with LDG-3378" but LDG-3378 depends on it. Say that both close together.
- **f. Condition classes (Section 8, item 1).** Map every new refusal to a class: mask, implicit data, source round trip, dynamic lookup, stale helper list and recovery shape. Document each in `R/condition-reference.R`.

**11. [Low, Type 2] Where the new admission work runs is not stated.**
- **The problem:**
  - The cut keeps analyses off the pulse path (`:11140-11142`) but does not say they stay off the per-candidate path.
  - Without that rule, digest and analysis work could grow with the number of candidates. The optimisation style forbids that.
- **Correction:**
  - In LDG-3377, require admission and digest once per experiment, and version and binding checks once per worker.
  - Per candidate, allow only a string comparison of digests.
  - Prove it with a dev probe that counts calls and has a positive control.

**12. [Low, NEEDS_TYPE_2, inference only] Locale is an unexamined input to the digest.**
- **What is safe.** The product's preflight sorts use radix (`R/strategy-preflight.R:248-381`).
- **What is not.** In my understanding (not run), `deparse()` escapes non-ASCII string literals depending on the session locale. The baseline already saw locale-dependent sorting in the probe output (`tickets.yml:10994-10996`).
- **The risk.** The text hash, and therefore the digest, could then differ between a UTF-8 Windows session and a Linux C-locale session for unchanged code. That breaks S9/S11's "re-admission must reproduce the digest". Synthesis §6 discloses only sensitivity to the R version.
- **Correction:** treat locale like the R version. Disclose it, and add a witness that an ASCII strategy gives identical digests under C and English locales. Record the behaviour for non-ASCII literals. This extends the accepted limits, so it needs a maintainer nod.

**13. [Low, Type 2] Guard the wrapper template (Section 8, item 5, default accepted).**
- Add a test that pins a hash of the constructor template to the signal-mapping version.
- An edit to `ledgr_signal_strategy` that does not bump the version should then fail. Otherwise wrapper recognition and recovery drift silently.

## Type 2 decisions per workstream

| WS | Disposition |
| --- | --- |
| 85 | Grouping accepted: unactivated components plus frozen oracles. Adopt finding 3 (split protocols) and finding 6. Write S2 binding checks with rlang's binding predicates, which add no dependency. |
| 86 | Accept one atomic format switch with S9 first. Apply findings 8, 10b–e, 11 and 13. Consider splitting LDG-3377 into activation and format tickets for reviewability only. |
| 87 | Accepted. Promotion runs B with no trust switch; full v4 equality except the timestamp; insert-only writes. |
| 88 | Accepted with finding 7. Optional reorder: 88 does not depend on 86. Running it before 86 means 86's version refusal can point to a publication path that already exists. As drafted, that guidance (LDG-3377 item 2) names an action that is missing until 88. |
| 89 | Accepted. The S10 shape is in radix order, the root runs in its own frame, and S2–S5 run again on the whole. |
| 90 | Apply findings 1, 2, 4, 5 and 9. |

Section 8 defaults stand, apart from items 1 and 5 (findings 10f and 13). Deterministic (unseeded) walk-forward is the right timing cell, because seeded economics change once under S16.

## Verification limits

- I worked read-only, with no shell. I could not compute the tickets.yml SHA-256 and did not run any oracle, test, probe, harness or checker. Every execution claim in the cut, including the 1,488 expectations, the CSV reproductions and the sizing numbers, is unverified by me.
- The probability in finding 1 is reasoning that assumes independent, symmetric noise.
- Finding 12 is an R-semantics inference that has not been run.
- I read only the relevant parts of contracts and code, not the full suite or the vignettes.
- Under `tickets.yml:11156`, a review with findings needs a findings file in the packet. Per the brief I did not write one.
