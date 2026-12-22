# Workstream 85 close review, round 5

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent focused re-review for WS85 close. Codex drafted this brief at the maintainer's request under delegation. The framing is provisional.
Can WS85 close after the maintainer-authorised bounded third correction for C1? Verify the round 4 finding C1, the correction, its evidence, and any regressions introduced by this correction. Read AGENTS.md and tests/README.md. In inst/design/ledgr_v0_2_3_spec_packet read ws85_close_review_4.md, tickets.yml WS85 around 12831, LDG-3374 and 3375 near 24000, defaults around 11163 and slowdown_review around 11270. Use relevant accepted reproducibility SR3–SR6 and helper S2 rules, R/strategy-scope.R, R/strategy-definition.R, R/strategy-bindings.R, tests/testthat/test-strategy-reproducibility.R from 660 and dev/bench/v0_2_3_cut52_helpers/README.md and relevant evidence. Check against actual code at 745cc1d6 and the tracked evidence at 45531e70. Assess the correction against all seven shapes and rule 17 as amended. Assess the single slower warm formula pair and the offset evidence in the -c3 records under slowdown_review, distinguishing this pre-activation component comparison from the integrated gates. Do not redo unrelated checks or the previous independent full review. Separate activation obligations and out-of-contract observations from defects against the accepted rules.
Report a concise verdict PASS or CHANGES_REQUIRED with file:line evidence and concrete failure witnesses. A design objection is NEEDS_TYPE_2. Give verification limits. Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo.

## Independent response

# WS85 focused re-review after correction 3 (Type 1)

**Verdict: CHANGES_REQUIRED**, on one item (D1). No design objection, so no `NEEDS_TYPE_2`. The five C1 witnesses are closed and I found no regression from correction 3, but the C1 class is still open in two places. A further correction would be the fourth, which goes to the maintainer (`AGENTS.md:44`).

I ran nothing. Every witness below is a hand trace of the code in the checkout.

## C1 and the correction

| Item | Result | Evidence |
| --- | --- | --- |
| A, C (option reads) | Closed | The census now records replacement roots (`R/strategy-scope.R:146-151`) and reopens deferred `quote`, `bquote` and `base::` operands once their head can be shadowed (`:134-145`, `:163-175`). Both trace to "Direct workspace or option access: getOption". |
| B, D, E | Closed | `if`, `~` and `any` enter the census through the reopened operand, so `:248`, `:242` and `:332` drop base treatment. All three trace to "resolves to user data". |
| Tests | Trace as written | `tests/testthat/test-strategy-reproducibility.R:1024-1114`. 8×4 + 4×2 + 3×3 = 49 expectations, and 1019 + 49 = 1068. Defect-and-ticket lines are now at `:750`, `:974`, `:1024`, `:1084`. |
| Genuine quotation | Retained | The four cases at `:1073-1076` trace to Tier 1. Assignments inside the literal operand of a base `quote` or `bquote` are never evaluated, so no longer counting them as bindings is sound. |
| Regressions | None found | Replacement roots only add names to the census, which can only refuse more. The frozen inputs are all still `tier_1` (`admission-85-r4-c3.csv:43-49`). |
| Inventory | Matches | The correction3 reproducibility row equals the correction2 row plus 15 tiers, `333333331111313`, as `README.md:442-446` states. |

## Finding

**D1. [Low–Medium, blocks close] Two base privileges are still granted without asking whether the head is locally rebound.**

- **`function`.** The census skips every function literal unconditionally (`R/strategy-scope.R:133`), and `visit` always opens a child frame (`:211-214`). Neither consults `is_local("function")`, although the census does record the rebinding.
- **`$` and `@`.** The third operand is skipped as a member name (`:340-345`) even when the operator is a local closure that evaluates it.
- **Rule.** SR5 item 3 makes a call to a locally bound `bquote` an ordinary call, and SR6 covers "every argument that is not a literal operand" (`rfc_strategy_reproducibility_v0_2_3_synthesis.md:148-149`, `:166`). Both witnesses read a listed spelling, as A and C did.

Witness F, by trace allowed at Tier 1:
```r
prepare <- ledgr:::ledgr_strategy_prepare_definition
f <- prepare(function(ctx, params) {
  `function` <- function(args, body, ...) body
  function() bquote <- identity
  bquote(getOption("ledgr.qty")) })
options(ledgr.qty = 2); f$fn(NULL, NULL)  # 2
options(ledgr.qty = 7); f$fn(NULL, NULL)  # 7
```
The local `function` forces its body promise in the strategy frame, so `bquote` becomes `identity` there. The analyser files that assignment in a child frame and treats the last line as base quotation.

Witness G, same result by trace:
```r
g <- prepare(function(ctx, params) {
  `$` <- function(a, b) b
  ctx$getOption("ledgr.qty") })
```
`getOption` never reaches `use()`, so the ambient check never sees it. The private-context walk does not catch it either (`R/strategy-preflight.R:534-543`).

- **Provenance.** Both predate correction 3 and are not regressions. F is the C1 class (a census skip that assumes base semantics). G is the round 3 R2 class.
- **Completeness.** I walked every base-semantics branch in `visit` and the census. These are the only two not gated on `is_local`.
- **Correction.**
  - Gate `function` at `:248` and at `:133`, deferring literals as the quotation heads are deferred.
  - Gate the skip at `:340` on the operator not being local.
  - Add F and G as tests.
- **Alternative.** The maintainer can instead rule locally rebound `function`, `$` and `@` outside the closed SR6 list (`:169`). That is a contract reading, not mine to make. With it recorded, nothing else here blocks close.
- No ordinary strategy has this shape, and no public entry point reaches this code.

## Slower formula pair under slowdown_review

**It does not block WS85 by itself.** It is a preserved observation with an unidentified cause.

- **Recomputed.** All sixteen medians in `README.md:456-458` match. Formula pair 1 is 0.143223 against 0.144370 s, ratio 1.008007 (`admission-85-r4-c3.csv:40`, `:47`). Pairs 2 and 3 are 0.3872 and 0.4215. No other pair is slower.
- **What the pair shows.** The internal batch took 1805 microseconds per call against 918 and 875 in its sibling processes. That is one batch at twice its usual cost, not a 0.8% effect. The same process was also 15–23% slow on plain, transition and schur.
- **Matched work.** Same input, 80 admissions, both Tier 1. Entry calls are 10 per input and process, with one each of scope, resolve, policy and build.
- **Samples.** Entry samples are 32 and 35 on base against 17 and 20 internal. Old analysis took 31 and 34. Scope took 6 and 3, resolve 2 and 1, policy 7 and 12, build 0 (`profiles-85-r4-c3.csv:97`, `:112`, `:114`, `:119`, `:121`).
- **Offset.** The three removed walks have samples on base and none internally (`:104`, `:106`, `:118`). The private check is retained (`:117`). I confirmed in code that the internal path calls only the private check (`R/strategy-definition.R:82`).
- **Reading.** Counts and both profile pairs show the removal exceeding the addition on this input. The warm record has one batch per input per process, so it cannot attribute the stall. No retry and no speed claim were made, as `tickets.yml:11282-11286` requires.
- **Not an integrated gate.** The arms are different duties: public preflight at 19c05266 against internal preparation that no public path calls. No M1 cell, limit or frozen clock is involved. The blocking clause applies in full at WS86 on the preflight and construction cells (`tickets.yml:24177-24180`).
- **If read strictly.** If the maintainer applies "insufficient resolution blocks close" to this component record, these profiles cannot clear it. Only repeated batches per process would.

## Seven shapes and rule 17

- **Shapes 1–4.** No rows, ID scans or JSON. `match.call` runs once per `bquote` node in the census (`:141`) and again in `visit` (`:232`).
- **Shape 5.** One census per frame, memoised (`:180`). An interpolation can be scanned twice.
- **Shape 6.** Three keys, each opened at most once per frame. The `found` and `pending` vectors grow by append (`:139`, `:150`), quadratic only in assignments or quotation calls per frame.
- **Shape 7.** Those appends have the shape by form, sized by source text and never by pulses.
- **Rule 17.** Nothing per pulse or per fill is reached (`macro_plan.md:304-306`). `ledgr_strategy_prepare_definition` has no caller in `R/`. `README.md:448-454` is accurate.

## Due at activation, not defects now

- **Correction 3's own cost is not isolated.** Between the `-c2` and `-c3` sessions, internal medians moved from −4% to +39% (quotation 629 to 875) while base moved −16% to +17%. Scope on plain went 245 to 231. By trace the census adds a handful of operations on the quotation input, so I read this as noise, but it is uncalibrated.
- **Signal inner.** It rose from 1083 to 1304 microseconds (`components-85-r4-c2.csv:4`, `-c3.csv:4`) and the README does not mention it.
- **Stale figure.** `tickets.yml:12869-12871` still cites the scope cost as 170 to 245.
- **Untracked count.** The 10/10/10/10 against 0/0/0/10 trace (`README.md:470-473`) has no tracked record. Samples and code support it.
- **Standing items.** The round 4 items and the 48 classified refusals remain as recorded.

## Out-of-contract observations

- A replacement on a name that is not already local binds it, yet `write` is not called (`R/strategy-scope.R:278`). Only the census sees it. Both scopes run the same code, so I found no divergence.
- `` `<-`(, 1) `` raises an unclassed error at `:149` and at the older `:262`.
- `delayedAssign` and `do.call` on `<-` remain with round 2 finding 7.

## Verification limits

- **No execution.** F and G are traces. The 1068 expectations, the A–E reruns and the provider, locale, economics and boundary reruns are the author's claims.
- **R internals from memory.** A local closure named `function` intercepts function literals, the compiler does not inline a locally assigned `function` or `$`, and `match.call` drops empty arguments. If F fails when run, G stands alone.
- **No Git access.** I could not confirm the R files equal 745cc1d6 or that the frozen files are untouched.
- **Read in part.** `profiles-85-r4-c3.csv`: the header and the rows cited. The inventory total of 748 was not recounted.
- **Not rechecked.** The freeze, public paths, sentinel, plant and unrelated evidence, as the brief directs.

## Author verification and routing

**Confirmed D1. Paused for maintainer disposition before any fourth
correction.** No acceptance, activation or change to the SR6 list.

On Windows R 4.6.1, installed 745cc1d6, debug on, fresh Rscript
--vanilla, run F and G above. For H use G with both occurrences of
`$` changed to `@`. For the control remove the operator assignment
from G. Prepare once, then call the original and the same prepared
function with NULL arguments under withr::with_options(list(ledgr.qty = v),
...) for v = 2 and 7. Catch errors with conditionMessage.

| Case | Tier | Direct | Prepared |
| --- | --- | --- | --- |
| F, local function operator | 1 | 2 then 7 | 2 then 7 |
| G, local dollar operator | 1 | 2 then 7 | 2 then 7 |
| H, local slot operator | 1 | 2 then 7 | 2 then 7 |
| Ordinary dollar on NULL | 1 | attempt to apply non-function twice | same |

F changes the meaning of a literal function body. G and H turn field
names into executable lookups. Each reaches the listed getOption spelling.
Keep ordinary field names and genuine nested functions working. I
recommend refusing local rebinding of these syntax operators explicitly
instead of emulating how each user closure might evaluate its arguments.
This needs a maintainer decision. No exception to SR6 proposed.

Scope check on 745cc1d6 using the source selection and parsing in
dev/bench/v0_2_3_cut52_helpers/corpus.R. At the arity filter, inspect the
parsed definition recursively, including pairlists, without running it.
Check formals and the leftmost target of assignment, superassignment and
for against `function`, `$`, `@`, `$<-` and `@<-`. Zero hits in 748.
This cannot rule out indirect rebinding or establish user prevalence.

The other 13 installed topics passed 1787 expectations, giving 2855
across the 18 topics with zero failures, warnings or skips. Git diff
from 745cc1d6 to 45531e70 is empty for R, tests and dev/bench/timing.
Checked the 748 inventory count and the 197 profile rows against all
entry samples and controlled counts. The separate ten-call trace at
the end of the benchmark README yielded the following counts on the
same formula, in fresh installed processes with debug off.

| Function after ledgr_strategy_ | 19c05266 | 745cc1d6 |
| --- | ---: | ---: |
| qualified_calls | 10 | 0 |
| forbidden_do_call_targets | 10 | 0 |
| has_global_assignment | 10 | 0 |
| private_context_access | 10 | 10 |

The slower formula observation remains recorded. The review clears the
component evidence for this stage only. The integrated comparison is
still required. See tickets.yml before_activation for the additional
signal and scope observations.
