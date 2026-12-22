# Cut 52 independent review, round 4 (revision 4)

Role: record, independent ticket-cut review for v0.3.0.
Status: accepted 2026-12-22.
Authority: The maintainer accepted the [brief and response together](../rfc_cycle.md#briefs)
and all five findings. [Cut 52](tickets.yml) revision 4 incorporates the
patches and was accepted at `016f03b9` on 2026-12-22. WS85 subsequently resumed.
Mode: Type 1
Scope: Coverage and inputs, followed by the Type 2 challenge.
Reviewer: Claude CLI 2.1.346, Fable 5.2 (`claude-fable-5-2`), high effort,
fresh read-only session.
Verdict: PASS_AFTER_PATCHES

The reviewed tree is `28d8053d` plus the working records. Codex verified
these SHA-256 values before adding the review result to the ticket file.

- [Tickets](tickets.yml) `ed7306eec7e2d48f5ae92750f9d11d75e91bfd8c0044f204cab5ef359933ea2d`
- [Reproducibility synthesis](../rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md) `2e3207f0ba8dcd3b9bd27a3d54941fa192d108a7913990e2602ae1019e5894c4`

## Brief supplied to the reviewer

Mode: Independent ticket-cut review, Type 1 then Type 2. Codex drafted this brief at the maintainer's request. The framing is provisional.

Is Cut 52 revision 4 ready to submit for acceptance before resuming WS85? Review the working tree of release/v0.3.0 at 28d8053d, including untracked RFC records. Read AGENTS.md, inst/design/rfc_cycle.md and inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (SHA-256 ed7306ee, lines 10966-11359, 12812-12862 and 23881-end).

Read the accepted strategy reproducibility synthesis and helper bundles synthesis v2 under inst/design/rfc, the WS85 close review, prior cut review dispositions, relevant macro plan, contracts, tests/README.md, source, tests and evidence. Focus on the RFC-driven revision and interactions with the unchanged cut.

Type 1 first. Independently establish whether the inputs are right and every binding requirement has an achievable owner and adequate evidence plan. Return NEEDS_TYPE_2 and stop if a design problem arises here.

Then Type 2. Challenge the grouping, review points and any choices this draft still makes, including test controls and timing comparators. Respect the maintainer's accepted decisions and no-regression rule. Distinguish draft blockers from evidence due at implementation.

Use only read-only file and search tools inside this repository. No shell, external lookup, delegation, edits or implementation. Return concise Markdown with one overall verdict, findings numbered by severity and mode with file:line evidence and consequences, and verification limits. No file output.

## Independent review

**Verdict: PASS_AFTER_PATCHES.** Revision 4 is ready to submit once five small text patches are applied (findings 1–5). Type 1 found no design problem, so there is no `NEEDS_TYPE_2`. This is not acceptance and authorises no implementation. Patching is a further correction round on the cut, so the patches go to the maintainer for disposition, as P1 and L1–L3 did.

### Type 1: inputs, owners and evidence

**Section 7 reconciliation is complete.** Every row of the synthesis table (`rfc_strategy_reproducibility_v0_2_3_synthesis.md:312-331`) has an owner in the cut:
- WS85 F1, F3 and notes `:79`, `:82`: LDG-3374 and LDG-3375 (`tickets.yml:23965-24001`, `24046-24055`).
- WS85 F2: LDG-3373, rechecked at LDG-3379 (`:23900-23908`, `:24291`).
- SR1, SR2, SR9–SR11: LDG-3377 (`:24176-24187`).
- SR7 and R1: LDG-3382 and LDG-3383 (`:24372-24381`, `:24410-24416`).
- Teaching and consolidation: LDG-3384 and LDG-3385 (`:24465-24473`, `:24488-24491`).
- All six Section 11 defaults are adopted (`:11146-11155`).
- Section 8 evidence items each map to an acceptance item.

**The SR6 control inventory is right.** I searched `tests/testthat` independently and found nine `getOption` uses:
- Eight are the strategies the cut lists (`:24208-24221`).
- The ninth, `test-persistence-fold-evidence.R:182`, sits in an indicator `fn` and is outside SR6.
- No vignette, README or research-exercise strategy reads an option or the workspace.
- All eight run serially through `ledgr_run`, so a restart marker in the calling process can reach them.
- `findRestart` and `signalCondition` are on neither existing refusal list (`R/determinism.R:7`, `R/strategy-preflight.R:420-437`).
- `seeded_restart_run()` is also consumed by `tools/debug-comparison.R:75`. The trigger lives inside the helper, so that consumer is covered.

**The frozen timing workloads and comparators should still be admitted.** This is by reading only. In `dev/bench/timing/protocols/cut52-helpers-1/workloads.R:16-119`:
- No definition uses a formula, quotation, option or workspace read, called formal, or unqualified call outside ledgr, `stats` and base.
- The four helper names collide with nothing in base or `stats`.
- Radix order of the helpers matches both reference texts.

**Citations hold.** The four Tier 3 quotation controls and the `.GlobalEnv` control are where the cut says (`test-strategy-reproducibility.R:121,189,237,259`; `test-strategy-preflight.R:43-44`). The fixed provider list, package walk, `where` refusal and carrier scan are at the cited lines of `R/strategy-preflight.R`. Pipeline, decision bridge and H113 routing exist.

### Findings

**1. [Medium, Type 2, review point] The next WS85 review is scoped as "focused" but the code under review is largely new.**
- `close_review` asks for a focused review of F1–F3, affected controls and costs (`:12824-12826`).
- SR4 withdraws the call-site proof and queue that round 1 verified (`ws85_close_review.md:64`; `R/strategy-scope.R:42-52,205-228`). SR3, SR5 and SR6 have never run as an analyser (synthesis `:86`).
- Consequence: the fallback behaviour round 1 passed no longer exists, and a focused review could accept WS85 with the replacement unchecked.
- Patch: make round 2 a full Type 1 close of the revised LDG-3374 and LDG-3375 plus F2. Carry forward only the freeze, calibration, exact-source and locale results, and only where a diff shows their code untouched.

**2. [Medium, Type 2, timing comparators] No gated cell can see the cost of the rules this revision changes.**
- `preflight_plain` and `construct_plain` use `cut52_plain`, which has no free names (`workloads.R:113-117,225-226`).
- Every other experiment is constructed before the clock starts (`workloads.R:175`).
- The descriptive cost probe measures the same trivial function, the signal inner and one `median` case (`components.R:6-11`).
- Consequence: SR3–SR7 analysis cost on realistic code sits in untimed setup, which M1 says must not hide cost (`:11217-11218`). The frozen protocol cannot be edited.
- Patch: in LDG-3375 item 4 (`:24063-24075`), name the remeasure subjects on both installed arms:
  - both `cut52_reference` shapes and `r_floor_transition`;
  - a formula case and a quotation case;
  - an SR4 agreeing-fallback case;
  - an eight-entry helper list with unused entries, at 89.

**3. [Medium, Type 2, sequencing] The test-control conversion lands in the same step as the product switch.**
- LDG-3377 converts seven restart fixtures and one reasons fixture (`:24207-24224`). The 38 observer closures are also rewritten at activation (`dev/bench/v0_2_3_cut52_helpers/README.md:112-117`).
- The replacement triggers pass today's public path. The feasibility check ran with public routes unchanged (`:24225-24234`).
- Consequence: a lost assertion and a product regression would arrive in one diff, at the largest close of the cut.
- Patch: convert the fixtures in a test-only commit first and run the affected topics and `tools/debug-comparison.R` on the unactivated package. This gives the intact-fixture record `verification` requires (`:11344-11346`) before any behaviour changes.

**4. [Low–Medium, Type 1, evidence] SR6 witnesses cover call heads only.**
- LDG-3374 item 4 exercises bodies, defaults, nested functions, formulas, interpolations and the rebound `quote` (`:23997-24001`).
- Nothing covers a function-value reference such as `sapply("ledgr.qty", getOption)` or `f <- getOption`.
- Under default 5 a name in a function slot follows SR4, where `getOption` resolves to base and is admitted.
- Consequence: the implementer would decide the boundary silently. A call-head-only rule leaves an R2 bypass at Tier 1.
- Patch: state that the six names refuse in call and value position, matching the existing lists (`R/strategy-definition.R:61,74`). Add the function-slot witness.

**5. [Low, Type 1, wording and records]**
- **a. Base-named helper.** LDG-3382 item 3 says "exercise … base names" with no expectation (`:24393-24394`). The safe lookup reaches base (`R/strategy-bindings.R:7-37`), so SR7 item 2 refuses any listed name with a different visible function. The supersession map leaves the S18 base-named witness unaddressed (synthesis `:276`). State that it refuses.
- **b. Package walk at 85.** "Remove the remaining package walk" (`:24049`) could be read as editing the shared public rule (`R/strategy-preflight.R:777-790`) while public routes are meant to stay unchanged. Say that 85 removes it from internal resolution only (`R/strategy-bindings.R:58,61`) and 86 removes the public rule.
- **c. Unattached providers.** SR3 makes the fixed list "independent of what the session has attached" (synthesis `:116`). The WS85 code refuses an unattached provider (`R/strategy-bindings.R:152`). No witness covers it. Add one with `stats` detached.
- **d. WS85 notes `:80` and `:83`.** Neither has a disposition, though the review left them "for disposition on resumption" (`ws85_close_review.md:133`). Note `:80` matters: in `plant.R` the planted function counts itself and `review()` is a stub (`plant.R:13-15,60-65`), yet LDG-3373's blocked-cost evidence rests on it (`:23944-23950`).
- **e. Revision pin.** Revision 4 is pinned to `28d8053d` "plus accepted RFC records" (`:10976`). The spike that `control_check` and Section 8 cite is untracked. Commit the records and the spike so acceptance pins one commit, as revision 3 did.
- **f. Stale wording.** "Proven callable" (`:23977`) and "collisions that alter meaning" (`:24387-24388`) are from the withdrawn rules. Reword to agreeing or absent fallback and SR7 conflict.

### Type 2 challenges that hold

- **Restart markers as the SR6 replacement trigger.**
  - Acceptable, and consistent with the synthesis leaving the choice to the cut.
  - Any trigger must be ambient, because text, params and ID stay fixed between attempts.
  - It is test-only, with no product hook.
  - The cut's own feasibility check is an observed case of `findRestart` changing output under one config hash (`:24231-24233`). Accepting revision 4 therefore knowingly leaves restart inspection off SR6's closed list.
  - If that list later grows, these eight controls break. For the seven failure fixtures, a signalled condition with a test-side handler that raises the stop or interrupt is the fallback. The reasons fixture has none: it needs a value back, so it would return to the maintainer.
- **Grouping and order 85–90.** Unchanged, and still one claim per workstream. WS86 is the heaviest close. Finding 3 is the cheap mitigation; I would not split it further.
- **Timing comparators, windows and limits.** Unaffected by the RFC. Calibration was base against base and the protocol needs no edit.
- **Admission of frozen workloads.** The cut confirms each "as its kind becomes available" (`:23906-23908`). I recommend running every ordinary definition and the signal inner through the revised internal analyser at the WS85 close, so a refusal surfaces before activation work. Include the private H1 strategy, which I could not read.

**Decisions this review resolves per workstream:**

| WS | Disposition |
| --- | --- |
| 85 | SR3–SR6 as bound. Full Type 1 close (finding 1). Cost subjects named (finding 2). SR6 position stated (finding 4). |
| 86 | Restart-marker and condition-handler controls accepted as test-only. Convert first (finding 3). |
| 87, 88 | No change from revision 3. |
| 89 | SR7 on every listed name. Base-named helper refuses (finding 5a). |
| 90 | No change. Section 12 groups join consolidation. |

### Evidence due at implementation, not blocking

- A run of the revised analyser on the frozen workloads, the corpus and every Section 8 witness.
- The implicit-versus-explicit fills comparison for collation and missing data (`:24194-24196`). The implicit contrast may need a dev probe on the registered host, because hosted CI may already run under C collation.
- Proof that the converted fixtures fire at the intended pulse and that ledgr does not intercept the signalled condition with debug on.
- The F2 stored-path sentinel on both arms, and the remeasured component costs.

### Verification limits

- Read-only, no shell. I did not compute SHA-256 `ed7306ee` and ran no test, probe, checker or analyser.
- Admission of the frozen workloads under SR3–SR7 is my reading of the rules against the text, not an execution.
- I did not read the private H1 strategy, the worker code or `R/sweep.R`.
- I read the two earliest RFC records (seed, response) only through the synthesis, and `cut_review_52_rereview_1.md` only through round 3's table.
- Executed facts in the cut and RFC records are their authors' claims.

## Author checks after review

Codex, 2026-12-22. These checks are separate from Claude's review.

- **F2.** The frozen clock starts after construction for the larger shapes.
  Only the plain shape has dedicated preflight and construction cells
  (`dev/bench/timing/protocols/cut52-helpers-1/workloads.R:175,223-226`,
  `matrix.csv:2-3`). Extra measurements can use the existing component
  study. For 89 the old arm lacks the helper-list API. Distinguish the
  comparable ordinary work from the incremental cost of new behaviour
  under the cut's timing rules. No timing was run here.
- **F4 and F5c.** Windows R 4.6.1, installed WS85 at `28d8053d`, debug on,
  fresh `Rscript --vanilla -` processes with ledgr attached. To repeat,
  prepare each `function(ctx, params)` below with
  `ledgr:::ledgr_strategy_prepare_definition()`. Inspect `$preflight`.
  For each admitted function call the same `$fn(NULL, NULL)` first with
  `options(ledgr.qty = 2L)`, then with `options(ledgr.qty = 7L)`.
  - `sapply("ledgr.qty", getOption)` and
    `base::sapply("ledgr.qty", base::getOption)` both gave Tier 1 and
    returned 2 then 7. Both results held with stats detached as well.
  - `{ f <- getOption; f("ledgr.qty") }` already refused as Tier 3 for
    uncertain local binding of `f`. That reason depends on the rule SR4
    replaces. The witness should distinguish a direct SR6 refusal.
  - After `detach("package:stats")`, `median(1:3)` refused as Tier 3
    with an unresolved provider. This checks an ordinary free call.
  - These are isolated preparation checks on the earlier analyser.
    No revised admission, economic comparison or timing verdict follows.
- **F5a.** LDG-3383 already expects the specific `min` conflict to refuse
  (`tickets.yml:24410-24411` in the reviewed draft). Link that witness
  when clarifying LDG-3382. A local definition and a listed helper are
  different cases.
