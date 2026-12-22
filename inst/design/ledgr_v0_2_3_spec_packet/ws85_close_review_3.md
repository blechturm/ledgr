# Workstream 85 close review, round 3

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent focused re-review for WS85 close. Codex drafted this brief at the maintainer's request under delegation. The framing is provisional.
Can WS85 close after correction 1? Independently check the seven findings and their disposition, the changed code, adverse and positive controls and affected evidence, including regressions introduced by the corrections. Use current release/v0.3.0 at 09d77b48, implementation 2e8e2df5. Read AGENTS.md, tests/README.md, inst/design/rfc_cycle.md review rules, inst/design/ledgr_v0_2_3_spec_packet/ws85_close_review_2.md and tickets.yml (WS85 around 12831, LDG-3373–3375 at 23904–24180, Cut 52 defaults and slowdown_review), inst/design/rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md SR3–6, Sections 8 and 11 and relevant retained helper decisions. Read R/strategy-scope.R, R/strategy-{definition,bindings}.R, tests/testthat/test-strategy-reproducibility.R from 660, dev/bench/v0_2_3_cut52_helpers/{README.md,admission.R} and relevant evidence. Check against actual code. The full independent round reviewed the freeze, public paths, unrelated evidence and plant separately. Do not redo unchanged checks. Check correction impacts on seven shapes and rule 17 as amended. Distinguish obligations due at activation, including maintainer disposition, from preparation due now.
Report a concise verdict PASS or CHANGES_REQUIRED with file:line evidence and concrete failure witnesses. A design objection is NEEDS_TYPE_2. Give verification limits. Read-only files and searches inside this repository only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo.

## Independent response

# WS85 focused re-review after correction 1 (Type 1)

**Verdict: CHANGES_REQUIRED**, on one narrow item (R1). No design objection, so no `NEEDS_TYPE_2`. Six of the seven round-2 findings are closed as dispositioned; finding 2 is closed for its two witnesses but not for its class. I found no unsafe admission among the ordinary shapes I traced; the one unsound corner is R2 (Low).

I ran nothing. Every witness is a hand trace of the code as it sits in the checkout.

## Disposition of the seven findings

| # | Result | Evidence |
| --- | --- | --- |
| 1 Function slots | Closed | Only a symbol, `pkg::name` or a literal string is special (`R/strategy-scope.R:262-271`). Omitted and call-valued slots take the ordinary walk. Visible non-function locals still refuse (`:75`, `:47`), per the cut default (`tickets.yml:11169-11172`). Witnesses at `tests/testthat/test-strategy-reproducibility.R:755-758`, numeric control at `:718`. |
| 2 Sequential assignments | **Partly closed, see R1** | Both witnesses now admit (`:198-203`, `:235`, `:274-275`; tests `:759-768`). The three negative controls at `:775-777` are real hazards and refuse by trace. |
| 3 Shadowed `~` | Closed | `R/strategy-scope.R:193-194`; test `:854-856` refuses with "pi resolves to user data". The genuine-formula control at `:851-853` is kept. |
| 4 Profile resolution | Closed for now | `admission.R:37-46,50-67` keeps per-function samples, the achieved rate and untimed counters. `plant.R` is unchanged, and its limits stay on record (`README.md:347-349`). |
| 5 Corpus lower bound | Closed for now | `inventory-85-r4.csv` holds paired tiers for all four inventories. The four new refusals (`:718`, `:775-777`) appear as 1 to 3 in the correction1 row. |
| 6 Recursion test | Closed | The infinite fixture is checked for admission only (`:688-693`). The other five error fixtures are finite by trace, and the alias control at `:706-708` terminates with 1. |
| 7 Residual reads | Open for the maintainer | Not a defect against SR6 as bound. See the activation list. |

## Findings

**R1. [Low–Medium, blocks close] Finding 2 is fixed for its witnesses, not for its class.**
- Certainty passes only through nine heads: `(`, `length`, `!` and the six comparisons (`R/strategy-scope.R:274-275`). A `while` condition is never certain (`:255`).
- Other base builtins that always evaluate their arguments, and the first operand of `&&`, still make the assignment uncertain. A later read then refuses at `:25`.
- Witnesses, both Tier 3 by trace:
  ```r
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  prepare(function(ctx, params) {
    w <- ctx$hold(); if (any(bad <- !is.finite(w))) w[bad] <- 0; w })$preflight$reason
  prepare(function(ctx, params) {
    if (!is.null(v <- params$v) && v > 0) c(AAA = v) else c(AAA = 0) })$preflight$reason
  ```
- The first is the round-2 witness with `any` in place of `length(...) > 0`. `if (inherits(fit <- try(...), "try-error"))` refuses the same way.
- The reason reads "Uncertain local binding. Rename or qualify bad", followed by "bad resolves to unresolved … or rename it" (`R/strategy-definition.R:95`, `R/strategy-bindings.R:161`). Neither remedy can work here.
- Round 2 offered two routes: fix the class, or record a documented limit with a correct remedy for maintainer disposition. Neither is complete:
  - The author was right not to treat every condition as certain; control `:777` shows that would be unsound.
  - The limit is recorded only as "unknown evaluation" in `ws85_close_review_2.md:145-146`, which does not describe `any` or `is.null`.
  - The remedy text is unchanged, and `tickets.yml:12853-12854` says the correction "addresses" sequential assignments.
- Correction, either of:
  - treat arguments of any head verified as a base builtin as strict, plus the first operand of `&&` and `||`;
  - keep the nine heads, give uncertain value reads a remedy that works ("assign before the condition"), and record the limit in `tickets.yml` for maintainer disposition.
- Either way, add both witnesses to the tests.

**R2. [Low, introduced by correction 1] A locally rebound `if` now makes its condition's assignment certain.**
- The correction guards the nine strict heads with `is_local` (`:275`) but not the `if` condition (`:235`).
- Witness, Tier 1 by trace; before the correction the read of `x` refused as uncertain:
  ```r
  s <- local({ x <- 9; function(ctx, params) { `if` <- function(...) 0; if (x <- 1) 2; x } })
  s(NULL, NULL)              # 9
  prepare(s)$fn(NULL, NULL)  # error: object 'x' not found
  ```
- The built closure stays closed. This is the same kind as finding 3, and the both-arms rule at `:240` already had it.
- Correction: apply the `is_local` check to `if`, or refuse local rebinding of control syntax.

**R3. [Info] The seven-shape walk is stale for the correction.**
- `README.md:335-336` says local-binding scans run "only for bare quotation". They now also run for every `~` and every strict head in a certain context (`:194`, `:275`), each rescanning the enclosing bodies through `binds` (`:120-140`) with no memo.
- This is shape 5 in form, bounded by source size. `binds` and `is_local` appear in 1 and 3 of 68 and 71 schur samples (`profiles-85-r4-c1.csv` rows 32 and 87).
- Not blocking. Update the walk.

## Checks that hold

- **Tests.** The count reconciles: 956 + 19 = 975 from the changed lines. All new positive and negative cases trace as written.
- **Cost evidence.** Recomputed from `admission-85-r4-c1.csv`:
  - all sixteen medians in `README.md:383-385` match;
  - the maximum warm ratio is 0.638 (quotation, pair 2);
  - the sample rate is 61.6 to 66.8 per second, mean about 64.5 on each arm;
  - call counts are 140 per arm, with 320 package searches on base.
- **slowdown_review.** No pair is slower, so it is not triggered. The two arms are different operations, and no speed claim is made.
- **Rule 17.** `ledgr_strategy_prepare_definition` has no caller in `R/`. Scope, resolve, policy and build are reached only from it (`R/strategy-definition.R:112-136`). Nothing reaches a fold, pulse or fill path.
- **Other shapes.** No frames, ID scans, JSON or per-row parsing were added. Frame vectors grow with source only.

## Due now and due at activation

| Due at this close | Due at activation (WS86 onwards) |
| --- | --- |
| R1, with its two witnesses | Maintainer disposition of the 48 classified refusals before the LDG-3377 conversion. None is recorded |
| R2 | Maintainer disposition of the limit classes: numeric slot (`:718`), uncertain bindings, and the `baseenv()$getOption` and `baseenv()[[".Options"]]` reads. These now have an observed case (`ws85_close_review_2.md:161`) but no pointer in `tickets.yml` |
| R3 and a `tickets.yml` pointer to the maintainer items | Matched call counts and per-call offsets on every path, M1 windows, and slowdown_review with per-function retention. At about 64.5 samples per second, a sub-1% cost needs counters |
| | Re-admission cost on trusted recovery: 1311 against 1143 microseconds (`components-85-r4-c1.csv:13-14`) |

A further correction after this one would be the third round and goes to the maintainer.

## Verification limits

- **No execution.** The 975 expectations, the reruns of providers, locale, boundaries and expressions, and the installed results are the author's claims.
- **No Git access.** I could not confirm:
  - that the checkout is 09d77b48;
  - what 2e8e2df5 changed;
  - that `R/strategy-preflight.R` and the frozen files are untouched.
- **Not rechecked.** The freeze, public paths, sentinel, plant and unrelated evidence, as the brief directs.
- **Not counted.** The 715 literals; I checked the reproducibility row's new positions only.
- **Not read.** Raw `.samples` and `.calls` files are not committed. I read the joined table in part: rows 1–120 and the analyser rows.

## Author verification and routing

Correction 2. Reproduced on 2e8e2df5 using installed, debug-on Windows
R 4.6.1. This is the second correction after the original escalation.

1. Both witnesses refused and so did the corresponding ||, while and
   inherits cases. After correction the finite-weights case returned 1/0
   and the other four returned 3 directly and built. Use the actual base
   builtin type, not a list of example operators. Check the first operand
   of base && and ||, loop conditions and sequences, and the known
   strict base inherits wrapper. Keep the existing provider and mask
   verification. Arbitrary closures may ignore their promises. The
   revised remedy says to assign before the condition or call.
2. Confirmed the shadowed if returned 9 directly then errored in the
   build. Reproduced the same leak with local assignment operators.
   Shadowed control syntax no longer confers definite writes. Retain
   live captured-value controls for the branch join, loops, lazy calls,
   short circuits and shadowed operators.
3. Replaced repeated enclosing-body scans with one set of possible
   bindings per inspected frame. See the updated seven-shape walk,
   evidence and activation dispositions in the README and tickets.
