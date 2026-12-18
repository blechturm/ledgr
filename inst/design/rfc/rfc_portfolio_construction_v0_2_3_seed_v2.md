# Portfolio construction: reuse one optional sizing basis (WS10 / U2)

Status: Seed v2, proposed, not accepted. Next: decision synthesis by an
author other than the seed author, then Type 1 final review.
Author: Codex. Date: 2026-12-06. Product source baseline: `42405c08`.
Supersedes [seed v1](rfc_portfolio_construction_v0_2_3_seed.md) for this
cycle. Incorporates the [Claude Fable 5 response](rfc_portfolio_construction_v0_2_3_response.md),
[response review](rfc_portfolio_construction_v0_2_3_response_review.md), and
the [maintainer's accepted M1-M3](rfc_portfolio_construction_v0_2_3_maintainer_decisions.md).
The decisions govern this design; neither the seed nor the decision record
authorizes a ticket cut or product change.

## 1. Question and boundary

How should a strategy that needs its **adjustment budget or its current
weights before solving** use the same basis when it later sizes its answer?
Give that strategy one optional, decision-local basis for selective
`ledgr_target_adjust()`. Plain strategies still call `adjust()` or
`rebalance()` as before. No new context field or default work.

[Strategy API D3](rfc_strategy_authoring_api_v0_2_3_synthesis.md#d3-two-ctx-first-target-verbs-with-visible-book-policy)
and the [target contract](../contracts.md#contract-availability-targets) own
which positions are preserved, how they reserve capital, and how weights
become quantities. The [research UX brief](../ledgr_v0_2_2_spec_packet/research_strategy_ux_brief.md)
recognized that current weights need a declared denominator, and
[WS10/U2](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws10-economics-c11-c12a-u2-x2-design-and-implementation)
retains ordinary R, identified weights and existing target and risk
ownership. The basis exposes sizing's inputs sooner; it owns neither the
optimizer nor execution.

No new transition layer, scheduler, solver catalogue, constraint language,
precision or liquidity rules, affordability changes, independent sleeves,
model lifecycle, or learned-policy interface. This is the first
implementation of the optional sizing basis, not a ledgr version milestone.

## 2. Evidence and its limits

The [five exercises](../../../dev/spikes/portfolio-sizing-basis/probe.R)
use a real context and installed ledgr on sealed synthetic books. The
run command and environment are in seed v1 Section 2; recorded assertions
end in `WS10_EXERCISES_OK`. The two shims test the requested quantities,
not product lifetime, run/sweep parity or the cost of a new API.

| Exercise | Result and what it earns |
|---|---|
| Plain monthly minimum variance | Sizes against $90,000; no basis needed. |
| Turnover-aware minimum variance | $100,000 equity minus $20,000 kept CORE, times 90%, gives $72,000. When a held $5,000 name drops out of the estimate, it stays held and the budget falls to $67,500. An optimizer needs the actually admitted IDs and the same denominator as sizing. |
| Capped Momento-style rotation | Keep AAA, resize BBB/CCC, open DDD, sell EEE: $7,020; keep EEE instead: $6,120. Correctly bound, the cap sizes DDD to 20 shares. The read-only preview can silently produce 17 if the exit changes after the preview. |
| Fixed mix with a no-trade band | Leaves inside-band quantities untouched. Renormalizing selected whole-account weights against the remaining budget can turn a trim into an increase. A basis must not be mandatory or decide what reference to compare. |
| Partial move toward a reference | Zero keeps exact shares, halfway and full moves submit different targets at the scheduled decision, and no new trades are requested between decisions. No special transition surface. |

If EEE's sale has no next-open bar, intended sizing still uses $7,020.
The uncapped DDD buy can then fail for insufficient cash; a basis is not
an availability or affordability guarantee. This exercise did not fit a
state-dependent policy; use ordinary composition as the design argument.

The [stage 4 spot checks](../../../dev/spikes/portfolio-sizing-basis/response_review_probe.R)
end in `WS10_RESPONSE_PROBE_OK`: a native zero-base transfer with
`add_value` sold 30 BBB shares to fund an addition to DDD; two inspection
contexts at one timestamp had distinct lookup environments; relabeling
history columns retained the class but failed the existing alignment check.
The draft shim recovered the native base from a trial target. Do not copy
that mechanism: it sizes twice and can write sizing notes even when the
trial target is discarded (`R/strategy-helpers.R:736-738`).

## 3. Revised proposal

Public spellings are illustrative; neither helper nor new argument exists.
Show the two operations as
`ledgr_adjust_basis(ctx, instruments, capital_base, invest_fraction = 1,
exit = NULL)` and
`ledgr_target_adjust(ctx, weights = weights, basis = basis)`.

### D1. Resolve the adjustment once, before choosing desired weights

- Require an explicit `capital_base` (`"total_equity"` or
  `"remaining_equity"`); do not change the default of ordinary adjust.
  Bind the declared investment fraction and explicit exit mask.
- Require a nonempty resize set. Accept character IDs or an intact native
  ledgr history matrix (M3). Use the existing history metadata consistency
  boundary (`R/history-frame.R:1418-1437`, also used by
  `ledgr_align_weights()`) to obtain **admitted**, not requested, IDs.
  Refuse plain matrices and relabeled or otherwise inconsistent native
  results. Check the resulting IDs on the current context as for explicit
  IDs. No inference from position, new history fetch, numeric scan or
  copy of the value matrix.
- The strategy chooses which names to resize and which to exit. They may
  not overlap. Any other held name stays put; it reserves its permitted
  marked exposure once, using existing adjust rules. Exits reserve no
  exposure. Dropping a holding from the estimate is not a request to
  liquidate it. Restrict the proposed resize set to long-only; a kept
  position still follows the existing absolute-reservation rule.
- Use the same private resolution as normal sizing, not a second capital
  calculation. The readable `budget` is the chosen decision-time capital
  base multiplied by the declared fraction. `current_weights` at a
  positive budget are actual marked values for the resize set divided
  by that budget, named by ID. They need not sum to one. No normalization
  or implied cash instrument.
- A known zero budget is a valid result (M2): `budget = 0` and
  `current_weights = NULL`, including a valid zero investment fraction.
  It is distinct from invalid inputs or missing/nonfinite required marked
  exposure, which refuse. Preparing weights needs finite marked exposure
  for held resize names; the direct verb need not always read that mark.
  Name this as failure to quote a basis, not a change to price admission.
  A permissible stale mark can value a holding whose sizing close is absent.

### D2. Bind the budget to the final sizing call

- The consuming call takes the same exact named resize set, in any
  order, with explicit zeros allowed. Missing or extra IDs refuse;
  omission would silently change which holdings reserve exposure.
  Refuse a supplied `add_value`, `exit`, `capital_base` or
  `invest_fraction` alongside a basis, even if the override looks equal.
  Ordinary adjust remains available for additions and exit-only calls.
- A valid zero-budget basis refuses a request containing any positive
  weight before producing a target or sizing records (M2). It does not
  partly apply mixed positive/zero instructions or implicitly hold or
  sell. Explicit zero weights and bound exits keep their existing meanings
  when the call otherwise qualifies. The existing direct path, including
  its zero-base or zero-fraction sizing, stays unchanged (M1).
- Use the native prepared context as a same-decision witness; prefer
  reference identity of the already fresh private `.pulse_lookup`
  environment (`R/fold-loop.R:239-262`). Same timestamp is not the same
  context: two independent `ledgr_pulse_snapshot()` contexts do not share
  a basis. Do not use the run-long notes environment, timestamp/run ID
  alone, or deep equality of market data. A basis is not for serialization,
  strategy memory, another decision, run or worker. No hashing, sealing,
  store access or new context-wide preparation. This is contextual
  admission, not a tamper-proof API for fabricated contexts.

### D3. Leave sizing and execution behavior with their existing owners

Preparation applies only the read-only classification and reservation
resolution. It makes no trial target, sets no sizing notes, and does not
round anything. Final adjust keeps existing weight validation, price rules,
whole-share rounding, full quantities, and output disclosures. A selected
held name can have a permitted mark and no current sizing close; only
final positive-weight sizing applies the existing unavailable-price guard.
That later guard and next-open execution can still change realized trades.
Do not promise that the sizing budget is settled cash or sale proceeds.

The basis is transient, not part of any stored schema, identity rule,
model artifact or new dependency. Strategy source/dependency identity
continues normally. Existing calls stay unchanged, including their
validation and diagnostics; when unused, the basis costs nothing. Shared
resolver work when requested is bounded by the current axis, not lookback
values or persisted rows.

## 4. Authoring witnesses

In the first callback, `params$keep = "CORE"` excludes CORE from the
estimate. Because the final verb is adjust, CORE and other held omissions
remain in the book. The optimizer is ordinary strategy-local R or a
declared package helper; neither NMOF nor a turnover optimizer becomes
a ledgr dependency or export.

```r
turnover_minvar <- function(ctx, params) {
  active <- setdiff(ctx$universe[ctx$buyable], params$keep)
  returns <- ledgr_history_matrix(
    ctx, feature = "return_1", instruments = active,
    lookback = params$lookback, min_instruments = 2L
  )
  if (!ledgr_passed_warmup(returns)) return(ctx$hold())

  basis <- ledgr_adjust_basis(
    ctx, instruments = returns, capital_base = "remaining_equity",
    invest_fraction = params$invested
  )
  if (basis$budget == 0) return(ctx$hold())
  weights <- myresearch::turnover_minvar_weights(
    returns, current = basis$current_weights, penalty = params$penalty
  )
  ledgr_target_adjust(ctx, weights = weights, basis = basis)
}
```

In the rotation, ranking and the band already decided `resize` and
`exit`. The band uses its own whole-equity reference. Only the capped
entrant's weight needs the adjustment budget. If no names need resize,
the ordinary verb suffices; holding on a valid zero budget below is
the author's choice, not what the basis does automatically.

```r
if (!length(resize)) return(ledgr_target_adjust(ctx, exit = exit))
basis <- ledgr_adjust_basis(
  ctx, instruments = resize, exit = exit, capital_base = "remaining_equity",
  invest_fraction = params$invested
)
if (basis$budget == 0) return(ctx$hold())
weights <- ledgr_weight_equal(resize)
entrant <- !ctx$held[resize]
weights[entrant] <- pmin(weights[entrant], params$entrant_cap / basis$budget)
ledgr_target_adjust(ctx, weights = weights, basis = basis)
```

## 5. Rejected designs and future routes

- **Current API plus teaching only:** the three controls should still use
  it. It does not bind the denominator used by the two budget-dependent
  cases; neither should reconstruct native preserved exposure by hand.
- **Read-only current weights or dollars:** removes arithmetic but leaves
  the restated inputs that produced the silent 17-share drift. Do not
  add a second export merely to preserve this alternative.
- **Trial target as preview:** sizes twice and can publish sizing notes.
  Do not expose a target attribute as a preview API.
- **One-call solver closure:** eliminates lifetime concerns by nesting
  the optimizer in the target helper, but hides ordinary sequential R
  composition and makes the solve step harder to inspect. Prefer explicit
  preparation followed by sizing bound to that preparation.
- **Generic plan, rebalance basis, sleeves, or controller:** no evidence
  warrants these here. A later rebalance basis is speculative. Non-fungible
  sleeves and learned policies stay with their existing Horizon and
  portfolio-construction records. No extra RFC is made a release gate.

## 6. Evidence to bind in synthesis

1. Keep plain minimum variance, fixed-mix band and the ordinary partial
   move unchanged. Cold-read the two stronger examples: a reader can
   predict keeps, exits and the budget without recreating reservation
   rules. Keep the distinction between reference weights and a sizing base.
2. Compare candidate quantities and fills with the native versions on
   the two fixtures, including held history exclusion, capped entry, and
   a failed sale followed by a cash refusal. Accept reordered matching
   weights, reject changed, duplicate or unrecognized IDs and competing
   overrides including `add_value`. Test same native context allowed and
   later-pulse and independent same-time contexts rejected. Exercise
   intact history, explicit IDs, plain matrix and relabeled history.
3. Use a zero remaining base and a zero investment fraction to show that
   preparation can disclose zero without fabricating weights. Verify whole
   refusal for mixed positive/zero sizing but preserve explicit zeros and
   exits. Pin the native direct mixed-addition witness unchanged. Distinguish
   an unheld zero, a permitted stale mark and a missing required mark.
   Test preparation has no sizing side effects (including with a missing
   sizing close), and final sizing emits its ordinary records once.
4. Verify a public scheduled run and a matched sweep/promotion, with
   walk-forward addressed at the common boundary. Compare named quantities,
   financial outcomes and diagnostics at matched inputs, not strategy-source
   hashes of different programs. Walk the seven optimization shapes on
   touched paths and verify the unused path does not acquire preparation.
   No timing gate, private-data prerequisite, or separate engine.

The synthesis should settle the final public spellings and which refusal
conditions belong in the implementation cut, without reopening M1-M3.
No change to the roadmap, tickets, contracts, or product is made by this
seed.
