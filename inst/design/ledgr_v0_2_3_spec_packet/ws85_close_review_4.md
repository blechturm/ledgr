# Workstream 85 close review, round 4

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent focused re-review for WS85 close. Codex drafted this brief at the maintainer's request under delegation. The framing is provisional.
Can WS85 close after correction 2? Verify the round 3 findings, the correction, its evidence, and any regressions introduced by this correction. Read AGENTS.md and tests/README.md. In inst/design/ledgr_v0_2_3_spec_packet read ws85_close_review_3.md, tickets.yml WS85 around 12831, LDG-3374 and 3375 near 24000, defaults around 11163 and slowdown_review around 11270. Use relevant accepted reproducibility SR3–SR6 and helper S2 rules, R/strategy-scope.R, R/strategy-definition.R, R/strategy-bindings.R, tests/testthat/test-strategy-reproducibility.R from 660 and dev/bench/v0_2_3_cut52_helpers/README.md and relevant evidence. Check against actual code at 717ddeed and the tracked evidence at d289a36d. Assess the correction against all seven shapes and rule 17 as amended. Do not redo unrelated checks or the previous independent full review. Separate activation obligations and out-of-contract observations from defects against the accepted rules.
Report a concise verdict PASS or CHANGES_REQUIRED with file:line evidence and concrete failure witnesses. A design objection is NEEDS_TYPE_2. Give verification limits. Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo.

## Independent response

# WS85 focused re-review after correction 2 (Type 1)

**Verdict: CHANGES_REQUIRED**, on one narrow item (C1). There is no design objection, so no `NEEDS_TYPE_2`. R1 and R3 are closed. R2 is closed for its witness and for every visible rebinding, but not for its class.

I ran nothing. Every witness is a hand trace of the code in the checkout.

## Round 3 dispositions

| # | Result | Evidence |
| --- | --- | --- |
| R1 eager arguments | Closed | Strictness comes from the actual base `builtin` type plus `inherits` (`R/strategy-scope.R:286-295`), the first operand of `&&` and `||` (`:293`, `:304`), and `if`, `for` and `while` conditions (`:246`, `:256`, `:266`). The remedy now works (`R/strategy-definition.R:95-96`). Both witnesses and six controls are at `tests/testthat/test-strategy-reproducibility.R:978-985`. |
| R2 shadowed control syntax | **Partly closed, see C1** | Rebound `if`, `while`, `for`, `repeat`, `{`, `<-` and `=` lose base semantics (`:206-208`), and strictness is guarded by `is_local` (`:290`). The ten refusals at `:994-1001` and `:1013-1014` trace as written. |
| R3 seven-shape walk | Closed | One census per frame, memoised in `f$potential` (`:139-146`). The walk is updated (`README.md:334-336`, `:404-419`) and the maintainer pointer is in `tickets.yml:12859-12867`. |

## Finding

**C1. [Low–Medium, blocks close] The binding census misses two lexical ways to bind a name, so a hidden shadow still gets base treatment.**

- `potential_bindings` is the only basis of `is_local`. It skips the operand of every unqualified `quote`, shadowed or not (`:126-127`), and it records only symbol targets, not replacement targets (`:128-129`).
- The quotation branch (`:186`), the formula branch (`:200`), the control guard (`:206`) and strictness (`:290`) consult the census alone. They ignore the frame's own `uncertain` set, where `write` has already recorded the binding (`:79`).
- SR5 item 3 says a non-base `quote` has ordinary arguments, and names "an uncertain binding" as one that removes the literal exemption. SR6 covers every argument that is not a literal operand.

Witness A is an option read on the built closure, the Stage 8 class. It traces to allowed, Tier 1:
```r
prepare <- ledgr:::ledgr_strategy_prepare_definition
a <- prepare(function(ctx, params) {
  quote <- function(e) e
  quote(bquote <- function(e) e)
  bquote(getOption("ledgr.qty")) })
options(ledgr.qty = 2); a$fn(NULL, NULL)  # 2
options(ledgr.qty = 7); a$fn(NULL, NULL)  # 7
```

Witness B is R2 again, also Tier 1 by trace:
```r
s <- local({ x <- 9; function(ctx, params) {
  quote <- function(e) e
  quote(`if` <- function(...) 0)
  if (x <- 1) 2; x } })
s(NULL, NULL)              # 9
prepare(s)$fn(NULL, NULL)  # error: object 'x' not found
```

Witness C uses a replacement target and reads the option the same way as A:
```r
prepare(function(ctx, params) {
  `names<-` <- function(x, value) value
  names(quote) <- function(e) e
  quote(getOption("ledgr.qty")) })$preflight$tier  # tier_1 by trace
```

- The same route hides a rebound `~` (the round 2 finding 3 outcome: 9 directly, base `pi` built) and a rebound `any` (9 directly, error built).
- No ordinary strategy has this shape. I rate it as round 3 rated R2, raised because A and C breach SR6 on a listed spelling rather than only differing from a console call.
- Correction: make the census a superset.
  - Scan the operand of unqualified `quote`, keeping the skip only for `base::quote`.
  - Record the innermost symbol of a replacement target.
  - Optionally let `is_local` also honour `locals` and `uncertain` along the frame chain.
  - Add the three witnesses as tests.
- Provenance: I cannot tell whether the `quote` skip predates correction 2. That correction rewrote the function, and its R2 fix depends on it.

This would be the third correction round, which goes to the maintainer (`AGENTS.md:44`).

## Checks that hold

- **Tests.** The new block adds 16 + 24 + 4 = 44 expectations, and 975 + 44 = 1019. All 18 cases trace to the stated values and reasons.
- **Cost evidence.** Recomputed from `admission-85-r4-c2.csv`:
  - all sixteen medians in `README.md:422-423` match;
  - the maximum warm ratio is 0.6255 (floor, pair 2);
  - the sample rate is 62.2 to 68.0 per second;
  - calls are 10 per input and process, so 140 per arm.
- **Components.** `components-85-r4-c2.csv:13-14` gives 1038 and 1410 microseconds, as stated.
- **Inventory.** The correction2 row adds 18 positions at `:978-985`, `:994-1001` and `:1013-1014`, with eight Tier 1 then ten Tier 3. Earlier tiers are unchanged by eye.
- **slowdown_review.** No pair is slower against base, so it is not triggered. No speed claim is made.
- **Seven shapes.** No frames, ID scans, JSON or per-row parsing. Shape 5 holds through the per-frame memo, and the remaining work scales with source size and lexical depth.
- **Rule 17.** Scope, resolve, policy and build are reached only from `R/strategy-definition.R:113-137`. Preparation has no caller elsewhere in `R/`.

## Due at activation, not defects now

- **Unattributed scope cost.** The scope component rose from 170 to 245 microseconds per call (`components-85-r4-c1.csv:5` against `-c2.csv:5`). Internal warm medians rose on floor (2268 to 2971) and transition (1856 to 2111) while the base arm did not. `README.md:421-428` does not mention it. The sessions differ and the noise is unmeasured. Charge and offset it on the preflight and construction cells.
- **Documented limit.** Non-builtin heads such as `switch(k <- ...)`, `suppressWarnings(v <- ...)` and `nrow(d <- ...)` still refuse, with a remedy that works. This needs the maintainer disposition already pointed to in `tickets.yml:12861-12862`.
- **R version dependence.** Admission now depends on the running R's primitive table (`:292`). A type change between R versions could refuse stored text at re-admission.
- **Standing items.** The 48 classified refusals, matched call counts and the M1 windows remain as recorded.

## Out-of-contract observations

- `delayedAssign` or `do.call` on `<-` can bind a control name without syntax the census sees. `assign`, `eval` and `get` are already forbidden (`R/determinism.R:7`). These join round 2 finding 7 for maintainer disposition.
- An uncertain read still appends "resolves to unresolved ... or rename it" (`R/strategy-bindings.R:161-162`) after the working remedy.
- The test blocks at `:750` and `:973` lack the defect-and-ticket line that `tests/README.md:37-38` asks for.

## Verification limits

- **No execution.** The 1019 expectations and the provider, locale, economics and boundary reruns are the author's claims. Witnesses A to C are traces, not runs.
- **No Git access.** I could not confirm that the R files equal 717ddeed, what the correction changed, or that the frozen files are untouched.
- **R internals from memory.** I did not check that `any`, `is.null`, `seq_along`, `sum` and `(` are type `builtin` in R 4.6.1, the body of `inherits`, or complex-assignment evaluation.
- **Not counted.** The 733 literals; I checked only the reproducibility row.
- **Read in part.** `profiles-85-r4-c2.csv`: the header and the scope, census and product rows.
- **Not rechecked.** The freeze, public paths, sentinel, plant and unrelated evidence, as the brief directs.

## Author verification and routing

**Confirmed. WS85 is paused for maintainer disposition before a third
correction.** No acceptance, public activation or third correction.

On Windows R 4.6.1, installed 717ddeed, debug on, run A–C above in a
fresh Rscript --vanilla process. Wrap each direct and built call in
withr::with_options(list(ledgr.qty = v), ...) for v = 2 and 7. Catch
errors by conditionMessage. Every case was admitted as Tier 1.

| Case | Direct at 2 | Built at 2 | Same build at 7 |
| --- | --- | --- | --- |
| A, shadowed quote installs bquote | 2 | 2 | 7 |
| B, shadowed quote installs if | 9 | object 'x' not found | object 'x' not found |
| C, replacement installs quote | 2 | 2 | 7 |
| D, shadowed quote installs ~ | 9 | base pi | base pi |
| E, shadowed quote installs any | 9 | object 'x' not found | object 'x' not found |

For D use B with pi bound to 9, the assignment inside quote changed
to a binary tilde function returning its second argument and the final
expression 0 ~ pi. For E install any as the function returning zero,
then evaluate any(x <- 1) and x. Verified the five cited builtins and
the inherits wrapper in the same R version.

A and C breach SR6 directly. I recommend a bounded correction to the
lexical binding scan under SR5 and SR6. Include replacement roots,
distinguish genuine literal text from an uncertain quote, and test the
five observed cases alongside ordinary quotation. Preserve the limit
on computed names. Do not attempt general proof of R evaluation.
Record the test defect and ticket headers when editing those cases.
Before activation retain the call-cost attribution, uncertain
evaluation and indirect lookup items in tickets.yml. This finding
does not change any current public entry point.
