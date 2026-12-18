# Portfolio construction: one optional sizing basis — Type 2 response (WS10 / U2)

Status: Response, written by Claude on 2026-12-05 against
[seed v1](rfc_portfolio_construction_v0_2_3_seed.md) (Codex, 2026-12-05).
Mode: Type 2, from a brief drafted by Codex at the maintainer's request; this
response stays provisional until the maintainer accepts the brief's framing.
Read-only: no file, probe or ticket change was made. The probe was not rerun
(this session has no execution tool); its claims were checked by reading its
assertions and the production sources they exercise, cited by line below.

Verdict: **ACCEPT_WITH_CHANGES.** One optional, decision-local basis for
selective adjustment, consumed bound, is supported by the evidence and keeps
the strategy / sizing / execution boundary. The seed's framing is right and
properly narrow. Before v2: two input-surface narrowings (F2, F3, F5), one
mechanism commitment (F4), one refusal-surface clarification (F6), and two
decisions only the maintainer can take (F1, and the bare-verb zero-base
question F1 exposes). Nothing here reopens the scope set 2026-12-05.

## 1. What was verified

- The sizing resolver is where the seed says it is and does what the seed
  says it does. Adjust's preserve classification, marked-reservation sum and
  base choice are `R/strategy-helpers.R:576-584` and `:592-622`; exits
  reserve nothing (`:566-573`); existing quantities in addition IDs reserve
  while requested additions enter `A` once (`:577-585`); the unpriced-member
  guard reserves skipped held exposure inside the weighted budget
  (`:656-676`), matching the [target contract](../contracts.md#contract-availability-targets)
  and [synthesis D3](rfc_strategy_authoring_api_v0_2_3_synthesis.md#d3-two-ctx-first-target-verbs-with-visible-book-policy).
- The probe's headline numbers are internally bound by its own `stopifnot`
  oracles, not narrative: budget 72,000 / 67,500 / 7,020 / 6,120
  (`dev/spikes/portfolio-sizing-basis/probe.R:297,301,308,328`); the DROP
  admission case keeps 50 shares and 67,500 (`:300-302`); the stale-preview
  17-vs-20-share drift and the two bound refusals (`:311-325`); the
  missing-bar and insufficient-cash separations (`:332-350`); the
  renormalization counterexample (`:357-365`).
- The trial-sizing shim is correctly disqualified as an implementation: a
  discarded trial target still writes `notes$sizing_skipped`
  (`R/strategy-helpers.R:736-738`) into the run-long notes environment
  (`R/fold-loop.R:104`), and sizes twice. The seed says this plainly
  (Section 2); D3's shared-resolver requirement is the right cure.
- Cited authorities check out, including the vignette's keep-and-remaining-
  equity teaching (`vignettes/strategy-authoring-tools.qmd:322-352`), the UX
  brief's deferral of `ledgr_current_weights` to this cycle
  (`research_strategy_ux_brief.md:216-228`), and the WS10 maintainer
  direction (`macro_plan.md:656-678`).

## 2. Does one optional basis earn its place?

**The optionality claim holds, and is stronger than the seed states.** The
three controls need nothing new, and so do all four of the maintainer's
2026-11-27 transition scenarios (full, partial, band, state-dependent
reference): probe cases 4 and 5 express them entirely with `ctx` reads and
the bare verb. Only two situations need the basis: an estimator consuming
current weights on the sizing denominator, and a dollar cap on entrants under
a remaining-equity budget. The v2 seed should say this outright — it is the
best defense of the small surface.

**The duplication being removed is classification, not arithmetic.** The
probe's native strategies restate D3's reservation rules in two lines each
(`probe.R:25-26`, `:51-52`), and the strongest evidence is case 2b: history
admission silently shrinks the estimate set, and the kept-reservation set
must be recomputed from the *admitted* IDs, or the budget is 72,000 instead
of 67,500 — a silent ~7% overstatement with no error anywhere. The native
probe author got this right by hand; the helper gets it right by
construction, because it takes the admitted set and applies the resolver's
own classification. That, not line count, is the case for D1.

**Binding earns its place over a plain read.** The read-only alternative
restates `exit`, `capital_base` and `invest_fraction` at submission, and the
restatement site is exactly where the 17-vs-20-share drift lives
(`probe.R:311-313`): the stale 7,020 budget prices a cap that the changed
submission sizes against 6,120, with no error. The bound form does not merely
detect the drift; it makes it inexpressible, since competing inputs refuse.
That is a boundary-preserving property: the strategy cannot act on a budget
different from the one sizing will use.

**The execution boundary survives.** Cases 3b and 3c show the basis is an
intention-stage read: the target still sizes on 7,020 when the funding sale
has no bar, and execution still refuses `execution_bar_missing` and
`insufficient_cash` separately (`probe.R:332-350`). Affordability and
cash-shortfall allocation stay with the execution-policy row. The seed's "a
budget is not a fill" framing is correct and must survive into teaching.

**Are the two uses the same problem?** Yes in the sense that matters: both
consume one resolution of (admitted set, exits, base, fraction) →
(reservation, budget), and differ only in which field they read. One
preparation helper with two plain readable fields is the right shape; a
second reader export is not needed, as the seed itself warns (Section 5).

## 3. Consequential findings

**F1. Zero/nonpositive budget: refusal at preparation is the wrong seam, and
the bare verb has the same hazard unaddressed.** The native base is
`max(0, E - P - A)` (`R/strategy-helpers.R:618-622`); zero is reachable (full
investment, unheld entrants, remaining-equity base). Natively, a zero base
with positive weights floors every request to zero (`:656-682`) — which
*liquidates a held resize member* with reason `sizing_rounded`, no refusal.
The WS10 direction binds "an intentional hold must not become an accidental
liquidation" (`macro_plan.md:672`); a resize silently becoming a full exit is
the same failure one step over. The seed's classed refusal at preparation
protects basis users but (a) makes the common, legitimate hold-on-no-budget
policy (which the probe's own native strategies use, `probe.R:27,53`) require
`tryCatch` inside a strategy callback, and (b) leaves the bare verb
divergent. Recommend instead: preparation succeeds with a readable
`budget` of 0 and no `current_weights` (absent, not an invented zero vector);
*consuming* the basis with any positive weight refuses classed. The author
writes `if (basis$budget <= 0) return(ctx$hold())` — ordinary R, matching the
probe. Whether the bare verb's zero-base positive-weight liquidation also
gains a guard is a shipped-behavior change outside the seed's declared scope
but inside WS10's mandate; route to the maintainer (Section 5, M1).

**F2. `add_value` must be named in the competing-inputs refusal.** A
requested addition enters `A` and changes the remaining-equity base
(`:585,618-619`), so `ledgr_target_adjust(ctx, weights, basis = b,
add_value = ...)` falsifies the previewed budget exactly like a changed exit.
The seed says the basis "does not carry `add_value`" but leaves open whether
it may ride alongside; it must refuse, at least whenever the basis's base is
`remaining_equity`. Simplest rule: `basis` and `add_value` are exclusive.

**F3. The basis helper should require `capital_base` explicitly.** The shim
defaults to `"remaining_equity"` (`probe.R:90`) while the verb's disclosed
default is `"total_equity"` (synthesis D3; `R/strategy-helpers.R:596-608`).
Shipping either default invites one of two traps: diverging silently from the
verb, or defaulting to a base (`total_equity`) whose budget is a trivial
`ctx$equity * invest_fraction` the author never needed a helper for. The
preparation exists to answer the non-trivial base; make the author name it.
This mirrors rebalance's require-when-they-differ logic without new policy.

**F4. The same-decision witness has a concrete, already-cheap candidate;
commit to its semantics.** The fold builds a fresh `.pulse_lookup`
environment per pulse (`R/fold-loop.R:243-255`, `list2env(...,
parent = emptyenv())` inside `pulse_context()`; carried into the ctx at
`R/pulse-context.R:31`). Environment `identical()` is reference comparison:
O(1), no hash, no sealing, no recomputation — exactly the "existing cheap
context/decision witness" D2 hopes for. Two cautions: `.notes` is *not*
usable (one run-long environment, `R/fold-loop.R:104,262`); and reference
identity binds "same prepared context object", which is stricter than the
shim's value comparison — two `ledgr_pulse_snapshot()` calls at the same
timestamp refuse each other's bases. That strictness is acceptable and should
be documented as the semantics, not apologized for. Evidence item 2's
stale/cross-context refusals should be restated against this mechanism.

**F5. Narrow the `instruments` input.** "A native history matrix" is
enforceable — `ledgr_history_matrix` is classed, with `Ops`/`Math`/
`as.matrix` methods (`R/history-frame.R:1479,1588-1604`) — so if matrix
acceptance stays, gate it on that class and refuse plain matrices, honoring
"no recovery of IDs from arbitrary matrix labels." But consider dropping
matrix acceptance entirely and teaching `instruments = colnames(returns)`:
one input type, no class dependency in the sizing path, and the admitted-set
property is preserved identically. Either resolution is fine; an untyped
matrix is not.

**F6. The preparation's refusal surface is deliberately broader than native
sizing's; say so.** Native sizing requires a resize-set member's mark only
when its close is unavailable (the `U` guard, `:656-671`); preparation needs
every resize member's mark to state `current_weights`. A held resize ID with
a valid close but no finite mark would prepare-refuse where the bare verb
would size. On the risk-mark plane this combination may be unreachable (a
fresh accepted close is a mark), but the v2 seed should either cite why it is
unreachable or name the broadening as intended, and evidence item 3 should
test it. Otherwise the basis quietly becomes a second refusal authority — the
exact thing D3 forbids.

**F7. Existing short quantities.** Contracts keep held short quantities
algebraically holdable. A short resize member would give a negative
`current_weights` entry feeding solvers that assume long-only, and a negative
contribution via `abs()` asymmetry in reservations. Refuse preparation over a
short resize member until the shorting/leverage RFC, and say so; do not
define short semantics here.

**F8. Adjust-only scope is evidence-led but should not be foreclosed by
naming.** Rebalance-with-`keep` on remaining equity has the same pre-weight
budget question (the vignette already teaches the known-weights half,
`strategy-authoring-tools.qmd:322-352`). No rebalance basis is justified by
this probe; record it as a speculative deferral, and keep the public spelling
verb-neutral enough (or explicitly verb-scoped) that a later extension is an
addition, not a rename. U2's "separate capital" element likewise remains with
its existing records; the synthesis should restate that handoff explicitly.

## 4. Alternatives weighed

- **Current API plus teaching.** Correct for five of seven exercised
  behaviors, including all four maintainer transition scenarios. Rejected as
  the complete answer by case 2b's silent budget error and the drift
  evidence: teaching cannot bind, and the UX brief already concluded the
  contract "cannot be specified from syntax alone"
  (`research_strategy_ux_brief.md:224-228`).
- **Document the existing `sizing` attribute as a supported preview** (trial
  target, read `capital_base_value`, discard). Rejected: the discarded trial
  writes diagnostics (`R/strategy-helpers.R:736-738`), sizes twice, and still
  restates policy at submission — all three disqualifiers the seed found.
- **Read-only reader without binding.** Rejected on the drift evidence
  (Section 2); it reproduces the restatement seam the basis exists to close.
- **Single-call closure form** (`weights_fn = function(basis) ...` inside one
  verb call): eliminates the witness, staleness and set-change machinery
  entirely, because the basis never escapes the call. Not recommended: WS10
  retains ordinary sequential R composition (`macro_plan.md:667-668`), and a
  mandatory closure is a worse authoring shape for debugging and for the
  solver-call idiom the probe shows. Record as considered-and-rejected so the
  synthesis preserves the reason, not just the outcome.
- **Generic plan object / transition engine.** Agree with the seed: nothing
  in the evidence needs it, and D2's locality rules are the right fence.

## 5. Maintainer choices (actual decisions, not design)

- **M1 — zero-base behavior of the bare verb.** With a zero remaining base
  and positive weights, `ledgr_target_adjust()` today floors a held resize
  member to zero and sells it, visible only as `sizing_rounded`. Options:
  (a) leave native behavior, guard only the basis path (the seed's implicit
  position), documenting the asymmetry; (b) extend the WS10 cut to make the
  bare verb refuse or skip positive-weight sizing on a zero base, a shipped-
  behavior change this cycle would have to own explicitly. The macro plan's
  accidental-liquidation sentence (`macro_plan.md:672`) suggests (b), but it
  touches the verb outside the seed's declared scope; only the maintainer can
  widen that.
- **M2 — basis zero-budget seam.** Refusal at preparation (seed) versus
  readable zero budget with refusal at positive-weight consumption (this
  response, F1). This decides whether hold-on-no-budget needs `tryCatch`.
- **M3 — `instruments` input form.** Classed history matrix accepted, or
  character IDs only (F5).

These are binary, product-level, and cheap to decide now; everything else in
this response is design-level and belongs to v2.

## 6. Evidence plan (seed Section 6)

The four items are the right shape and notably include the negative-space
checks (unused-basis paths unchanged, no preparation writes, seven-shape
review). Add: (a) the zero-budget fixtures under whichever M1/M2 outcome is
chosen, including a held resize member on a zero base; (b) an
`add_value`-alongside-basis refusal case (F2); (c) a same-timestamp
cross-snapshot refusal naming the witness semantics (F4); (d) the F6 mark
case or a cited unreachability argument. Item 1's cold-read criterion is
good; apply it to the basis's documentation of `budget` ("not cash available
to buy") as well as to the examples.

## 7. Boundary answer to the brief

What the strategy decides (candidates, exits, the choice to consult a
budget), what sizing resolves (reservation, base, quantities, rounding,
refusals), and what execution can afford (bars, cash, ordered rejections)
remain three distinct owners under this proposal. The basis moves a *read* of
sizing's resolution ahead of the weight choice and binds the submission to
the inputs that produced it; it moves no authority. With the changes above,
the response finds the proposal earns its place: narrowly, optionally, and on
the strength of case 2b and the drift refusals rather than on convenience.

No product decision is settled here. The seed author or maintainer reviews
these findings before seed v2.
