# Workstream 85 close review, round 1

Role: record, independent workstream review for v0.3.0.
Status: open, escalated to the maintainer on 2026-12-22.
Authority: [Cut 52](tickets.yml) delegates intermediate acceptance only
after a green independent review. This review does not grant acceptance.
Mode: Type 1
Reviewer: Claude CLI, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-22.
Verdict: CHANGES_REQUIRED with NEEDS_TYPE_2 on F3.

## Brief supplied to the reviewer

Mode Type 1 independent workstream close, Cut 52 revision 3, WS85 LDG-3373 through LDG-3375. Codex drafted this brief under the maintainer's explicit delegation of intermediate acceptance following fresh independent Claude reviews. Product pin 8677f34a, evidence at 67d3422e, baseline 19c05266, release/v0.3.0. Read-only inspection only, no edits, execution, network or delegation. Review repository material within ledgr only.

Read AGENTS.md, tests/README.md, inst/design/rfc_cycle.md review rules, inst/design/ledgr_v0_2_3_spec_packet/tickets.yml Cut 52 lines 10966-11323, WS85 at 12782 and LDG-3373..3375 at 23842-23998, the accepted inst/design/rfc/rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md S1-S5, S12, S18 and Section 8, and relevant contracts. Independently check whether the inputs and evidence are right. Inspect R/strategy-{scope,definition,bindings}.R, the shared private-context checker in R/strategy-preflight.R (only public path edit, line 599), new tests at ends of test-strategy-reproducibility.R and test-strategy-provenance.R, dev/bench/v0_2_3_cut52_helpers including README, dev/bench/timing/protocols/cut52-helpers-1 and corresponding calibration evidence. Check M1 freeze and negative controls, fallback proof (including forwarding, defaults and precedence), provider flags, exact source and locale, corpus and cost offsets. Walk the seven named shapes and rule 17 as amended. Distinguish preparation here from activation in 86 and later obligations. Public paths deliberately remain unchanged. No performance conclusion at 85. Evaluate all in-scope criteria without reopening accepted product choices.

Return PASS only for a clean close, otherwise CHANGES_REQUIRED with numbered actionable findings citing file:line and concrete failure witnesses. A design objection is NEEDS_TYPE_2. Identify unverified limits, separate nonblocking notes. Be concise and state verdict first. No file edits.

## Independent review

**Verdict: CHANGES_REQUIRED.** Item 3 is a design question and is marked NEEDS_TYPE_2.

I inspected only, and ran nothing. Every failure witness below comes from tracing the code by hand, not from execution.

## Findings

**1. Some calls to a local function are never seen as call sites, so a numeric argument can fall through to a different function after isolation (blocking, MASK-1).**
- The fallback proof only knows about calls that name the local function: `R/strategy-scope.R:106` and `:114` record those sites. The queue at `:209-228` then treats that list as complete.
- Two kinds of call bypass it:
  - `Recall`, which is not forbidden (`R/determinism.R:7`, `R/strategy-preflight.R:420-437`).
  - S3 dispatch. R looks for methods in the frame where the generic is called, so a local `format.lot` gets called by `format(x, ...)` without being named.
- Witness, which the internal preparation should admit as tier 1:
  ```r
  strat <- local({ min <- function(...) 99
    function(ctx, params) {
      g <- function(min, n) if (n == 0) min(2, 1) else Recall(0, n - 1)
      c(AAA = g(base::max, 1)) } })
  strat(NULL, NULL)                                          # AAA = 99 (enclosing min)
  ledgr:::ledgr_strategy_prepare_definition(strat)$fn(NULL, NULL)  # AAA = 1 (base::min)
  ```
  The only site recorded is `g(base::max, 1)`, so the obligation for `min` passes. `Recall(0, 0)` then passes 0, and `min(2, 1)` falls through to a different function in each scope. This is the same kind of failure as the Stage 8 private fallback.
- The S3 version: define `format.lot <- function(x, min, ...) min(2, 1)`, call it once as `format.lot(1, base::max)`, then call `format(structure(1, class = "lot"), 0)`.
- Fix: treat a frame that contains `Recall`, and any local function reachable by dispatch, as escaped (or refuse them) when it has called formals. Add both cases to `tests/testthat/test-strategy-reproducibility.R:671-697`, with a positive control.

**2. The frozen "unwanted evaluation" check in `dev/bench/v0_2_3_cut52_helpers/economics.R:83-87` can never fail for the package.**
- `inert()` only watches `reads`, and only `trap` increments it. The stored strategy `plain` never touches the counter.
- So if inspection started calling the strategy, `inert(ledgr_run_strategy(s, "plain"))` would still pass. The negative control only shows that `inert(trap)` fails.
- `risks.R:39-50` is a real sentinel (it creates a temp file), but it only runs against the base package (`:13` requires schema 130). Nothing covers the candidate.
- This means LDG-3373's claim that "unwanted evaluation … detected" is not supported. Fix: add a separate probe that runs on both arms, where the stored strategy or source text itself is the sentinel. Leave the frozen economic hashes unchanged.

**3. NEEDS_TYPE_2: formula and `quote()` operands are treated as variables to resolve.**
- `R/strategy-scope.R:96-101` and `:196-200` visit the operands of `~`, `quote` and `bquote` as ordinary values. `R/strategy-bindings.R:152-158` then refuses any that don't resolve.
- Witness: `function(ctx, params) { d <- data.frame(y = c(1, 2, 4), x = 1:3); stats::lm(y ~ x, data = d); ctx$hold() }`. The current public preflight should give tier 1, because codetools does not collect formula operands. The new preparation should refuse it with "x resolves to unresolved".
- The accepted cost in synthesis §5 (line 446) covers only "NSE column names that collide with bindings". S2.1 says to use value lookup for value positions, and formula operands are not evaluated where they are written. But a formula does capture its environment, so a hidden lookup is possible later.
- The corpus has no formula cases, so this refusal class was never classified. It needs a Type 2 decision before activation in 86: refuse only operands that resolve to something, or refuse all of them.

## What checks out
- **M1 freeze:**
  - Windows and k were frozen at 7d44897b and limits at 7e89a737, both before the first product commit (0e07ad5a).
  - The calibration record has 624 slots on the High performance plan with affinity 0xFFFF. All 75 limits are monotone in k and capped at 1.02.
  - `exchange.R` handles the swap statistic, ties, the quantile, hash binding and refusal of unregistered subsets correctly. `faults.R` catches wrong, missing and same-on-both-arms work, swapped arm paths, and a ratio of bound + 1 ULP.
  - Composed cells pick the base comparator from `timing_arm.txt`, and any other build must use the helpers path with no fallback.
- **Fallback proof:** forwarding, defaults, argument-versus-default precedence, partial matching, and the declaration-order case are handled. Sites passing `...` fail safe through a `match.call` error.
- **Provider flags:** active and lazy bindings are refused without reading them, and namespace lazy loading works. Recorded providers survive both nnet/mgcv attach orders.
- **Exact source and locale:** controls in both directions, including escapes, names, formals, defaults, lookalikes and a side-effect control.
- **Corpus:** 588 inputs, with exactly 41 new refusals, as classified.
- **Cost offsets:** every listed path names an offset.
- **Public paths:** the only edit (`R/strategy-preflight.R:600`, `length(qualified$name)`) is equivalent for the existing data-frame input. The new functions are reachable only from tests and dev probes.
- **Preparation versus activation:** correctly kept apart. Matched counts, per-call offsets, integrated M1 gates, trusted-read locale checks, S12 rechecks and condition-reference updates all stay with 86–89. No performance conclusion is drawn at 85.
- **Seven shapes and rule 17 (amended):** I agree with the README walk (`:165-180`). All work scales with code size, not market size, and nothing touches the fold or per-pulse paths.

## Unverified limits
- I executed none of the witnesses; findings 1 and 3 should be confirmed by running them.
- The new admission has not been checked against the frozen composed comparators (`cut52_reference`). By my trace they would pass; this is due at 89.
- Worker-body call counts are not measured (disclosed). The calibration shows one day's noise only. No cross-host or Linux claim is made.

## Nonblocking notes
- `.GlobalEnv$x`, `globalenv()[["x"]]`, `pos.to.env(1)` and `getOption()` are still admitted as hidden inputs, while `as.environment` is refused. This is the existing best-effort limit; consider disclosing it at activation.
- In `plant.R` the call count is incremented by the planted function itself, and `review()` is a stub. Only the Rprof detection is independent, and it relies on the planted function having a distinct name.
- On the trusted-recovery path, the text and digest reproduction required by `locale_check` is listed "separately" in the README (`:157-159`). Make it explicit as on-path cost at 87.
- Once activated, preparation calls `loadNamespace` for direct packages, so namespace hooks would run during preflight. Confirm the preflight contract allows that. Separately, an unresolved name already makes the existing lookup load every recommended package; this is not new.
- Non-ASCII text hidden in constant attributes is refused as a source mismatch rather than with `ledgr_strategy_encoding_unsupported`.
- S18 asks for maintainer disposition of the 41 classified refusals, and none is recorded yet. Rewriting the 38 test closures at 86 needs an authority record for each changed expectation under `tests/README.md`.

## Author verification and routing

I ran the two F1 examples, the F3 example and the quoted-name controls
below on the installed 8677f34a, Windows R 4.6.1, debug on, using
Rscript --vanilla, with ledgr attached. Use the review's first function
as `recall` and the following remaining inputs.

```r
dispatch <- local({
  min <- function(...) 99
  function(ctx, params) {
    format.lot <- function(x, min, ...) min(2, 1)
    format.lot(1, base::max)
    c(AAA = format(structure(1, class = "lot"), 0))
  }
})
model <- function(ctx, params) {
  d <- data.frame(y = c(1, 2, 4), x = 1:3)
  stats::lm(y ~ x, data = d)
  ctx$hold()
}
literal <- function(ctx, params) { quote(missing_column); ctx$hold() }
quasi <- function(ctx, params) { bquote(missing_column); ctx$hold() }
ctx0 <- list(hold = function() c(AAA = 0))
for (f in list(recall, dispatch, model, literal, quasi)) {
  a <- ledgr:::ledgr_strategy_prepare_definition(f)
  print(list(old = ledgr_strategy_preflight(f)$tier, pending = a$preflight$tier,
             before = f(ctx0, NULL), rebuilt = if (is.function(a$fn)) a$fn(ctx0, NULL)
               else a$preflight$reason))
}
```

- F1 confirmed. Both Tier 1 cases returned 99 originally and 1 in
  isolation. Require refusal of unproved callable targets with recursion
  or implicit method invocation. Keep a proved direct-call control.
- F2 confirmed by inspection. Retain the base risks.R sentinel and add
  a cross-arm executable sentinel on the stored path. The trap in
  economics.R tests only its own counter. Preserve the frozen hashes.
- F3 confirmed. The three examples returned zero in the original scope.
  Public preflight admitted all three as Tier 1. Preparation refused the
  formula's y and x and both quoted names as unresolved. The 588 inputs
  did not expose this boundary. Synthesis Section 5 mentions conflicting
  column names, without defining what happens to unbound data names.
  Obtain a focused Type 2 decision before implementation continues.
- The four ambient-input examples were all Tier 1 in the prepared check.
  Include them in the boundary decision. Both frozen cut52_reference
  functions passed internal preparation. No composed execution claim.
- The other notes remain for disposition on resumption. No correction
  round has run. The public switch and WS86 remain on hold.
