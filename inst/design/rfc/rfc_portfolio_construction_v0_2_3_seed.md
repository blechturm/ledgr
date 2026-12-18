# Portfolio construction: reuse one sizing basis (WS10 / U2)

Status: Seed v1, drafted by Codex on 2026-12-05 from the maintainer's
portfolio-exercise brief. Proposed, not accepted. Next: independent Type 2
response. No contract, ticket, or implementation change follows from this seed.

Question: When a strategy needs its adjustment budget or current weights
before it can compute the desired weights, how can the final target use the
same economic decision without the strategy recreating ledgr's sizing rules?

## 1. Scope and prior authority

The [strategy API synthesis, D1 and D3](rfc_strategy_authoring_api_v0_2_3_synthesis.md#d3-two-ctx-first-target-verbs-with-visible-book-policy)
gives strategies marked holdings and two target verbs. Rebalance replaces an
eligible allocation; adjust changes specified positions and keeps the others.
The [target contract](../contracts.md#contract-availability-targets) binds
capital bases, reservations, unpriced members, and rounding. The
[authoring guide](../../../vignettes/strategy-authoring-tools.qmd#keep-a-position-while-rebalancing-the-rest)
already teaches keeping a holding and sizing from remaining equity when the
weights are already known.

The [research UX brief](../ledgr_v0_2_2_spec_packet/research_strategy_ux_brief.md)
foreshadows a current-weights reader, but leaves marked exposure, omitted
holdings and denominators to this RFC. The
[earlier portfolio exercise](../ledgr_v0_2_2_spec_packet/portfolio_method_ux_exercises.md#application-case-momento-cross-sectional-momentum)
found the Momento selective-transition case; the later strategy API handled
much of it. [WS10/U2](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws10-economics-c11-c12a-u2-x2-design-and-implementation)
retains ordinary R, identified weights and existing target and risk ownership.

Only the optional basis for **selective adjustment** is in scope. No new
rebalance defaults, optimizer or solver catalogue, constraint language,
decision clock, execution policy, liquidity model, quantity precision,
independent sleeve accounting, model lifecycle, or learned-policy interface.
Portfolio transitions remain ordinary R; learned transitions and incremental
sessions stay [parked](../horizon.md#2026-11-27-research-learned-portfolio-transitions).
No new dependency: NMOF and quadprog are experiment inputs, not ledgr imports.
Call this the first implementation of the sizing basis, not a ledgr version.

## 2. Stage 1 input: the five strategy exercises

The [reproducer](../../../dev/spikes/portfolio-sizing-basis/probe.R) uses
sealed synthetic bars and declared sessions, real inspection contexts and
ordinary monthly runs. It makes no writes to any real research store. Run
`Rscript --vanilla dev/spikes/portfolio-sizing-basis/probe.R` with an
installed development build, NMOF and quadprog on the R library path. The
local record used R 4.6.1 and the installed Cut 30 frozen library; inspect
source at `42405c08`, the release head used to draft this seed. The build's
DESCRIPTION version is still 0.2.2. The runner must end in
`WS10_EXERCISES_OK`. No timing or whole-engine claim follows.

| Case | What the actual native runs did | Implication |
|---|---|---|
| Plain monthly minimum variance | NMOF weights on a $90,000 budget; 449 and 450 shares after flooring | Control: no new API in this strategy |
| Turnover-aware minimum variance | A $100,000 book retains $20,000 of CORE; 90% of the remainder gives $72,000. On the paired book, a $5,000 held name excluded by history admission keeps 50 shares; the budget is $67,500 | Estimate inputs need the same basis as sizing, for admitted rather than requested names |
| Capped Momento-style rotation | Keep AAA, resize BBB/CCC, open DDD, sell EEE: $7,020; keep EEE instead: $6,120. Capped DDD buys 20 shares at $100 when exit and sizing agree | Dollars and exit choices matter before calculating the entrant's weight |
| Fixed mix with a no-trade band | Keeps AAA and EEE, sells 3 BBB, buys 3 CCC. Re-normalizing the two chosen weights on remaining equity instead raises BBB | Comparing current allocations to a whole-book reference is not choosing a remaining-equity budget |
| Partial move toward a reference | Zero returns exact current quantities and makes no fills. Half and full moves submit different targets at the one scheduled decision | No persistent transition or follow-up work between decisions |

Two negative checks distinguish the designs:

- The read-only preview is correct in isolation, but a stale preview can
  survive a change of exit policy. With the $7,020 preview for selling EEE,
  then submitting an adjustment that keeps EEE, the entrant falls from 20
  to 17 shares with no error. The bound shim reproduces the intended targets
  and refuses a changed instrument set or a later pulse.
- With no next-open bar to sell EEE, the decision still sizes on $7,020.
  The intended sale is refused; with the uncapped entrant, DDD's target of
  23 shares is also refused for insufficient cash. A budget is not a fill,
  and a current weight uses the decision book, not the book we expect to own.

The runner uses two scratch shims on the actual decision context, not a
production basis. Both obtain the native basis from a trial target and
compare quantities against the native callback. The trial is an evidence
device, not a legal implementation: it sizes twice and existing sizing
can publish diagnostics even for a discarded target. The exercises do not
prove API locality/identity, missing-mark behavior for the new helper,
sweep or walk-forward parity, or a hot-path cost bound. See Section 6.

## 3. Proposal

### D1. Optional preparation, after the strategy chooses what may change

Illustrative spelling, not a public signature decision:
`ledgr_adjust_basis(ctx, instruments, exit = NULL, capital_base = NULL,
invest_fraction = 1)`. The helper resolves one proposed selective
adjustment at the current decision. It does not choose the candidates or
modify, round, submit or execute a target. The ordinary `adjust()` call
continues to work exactly as today. The proposal does not add a `ctx`
field or compute anything on a pulse that does not request it.

- `instruments` is a nonempty explicit set of IDs or a native history
  matrix supplying its **admitted** IDs. No matching by position, no
  recovery of IDs from arbitrary matrix labels, and no new history read.
  Keep the history adapter's identity/missingness contract.
- A named CORE exclusion is a strategy choice upstream. On `adjust`,
  held instruments neither resized nor explicitly exited keep their
  quantity. Exits reserve no exposure; held exclusions from the estimate
  do reserve exposure if we are not exiting them. An ID cannot be both
  sized and exited. A basis does not infer a sale from a statistical omission.
- Use existing adjust defaults and the existing permitted marked exposure
  calculation. The readable `budget` is the chosen capital base after
  applying `invest_fraction`; do not present it as cash available to buy.
  `current_weights` are the actual marked values for the resize set divided
  by that budget, named by instrument. They need not sum to one; do not
  normalize, add an implicit cash instrument, or project them onto the
  solver's constraints. Held but unmarked is not zero; propose the existing
  sizing refusal if a required mark is missing. A nonpositive budget cannot
  supply these weights; propose a classed refusal rather than an invented
  zero vector. Callers can still use the ordinary hold or explicit exit path.

### D2. Use that decision to size the answer

`ledgr_target_adjust(ctx, weights = weights, basis = basis)` consumes the
bound inputs instead of asking the author to restate them. The basis binds
the decision context, resized IDs, exits, capital choice and fraction.
Accept the same exact named set in any order, including explicit zero
weights; a removed ID would change which holdings reserve exposure and
cannot silently become a keep. Supplying competing exit or capital inputs
alongside the basis refuses, even if they look equivalent. This proposal
does not carry `add_value`; the normal verb still accepts it.

The basis is local to the same decision context, not a reusable instruction
for the next pulse, copied into strategy memory or transferred to another
run or candidate. Reuse an existing cheap context/decision witness if it
suffices; do not hash the book, seal an object, read a store, or recalculate
market facts to authenticate it. The scratch shim's value comparison does
not settle the production binding mechanism. A small context-local
capability is a candidate; if that requires general lifecycle machinery,
return to the simpler candidate rather than inventing a trust system.

### D3. Share code, not financial semantics

Extract or reuse a single private resolver from `R/strategy-helpers.R`:
adjust's keep/exit classification, marked reservations and chosen base
belong there. Basis preparation is a read of causal decision inputs with
no sizing diagnostics or writes. Final adjust keeps its existing positive
weight/unavailable-price guard, ordinary weight validation, rounding,
target disclosures and output, then the existing risk and execution path.
In particular, an ID with a permitted mark but no current sizing close can
still have a current weight. It gets the existing unpriced-member handling
only when the final weights ask to size it. Do not promise that the
previewed budget survives every later price or execution constraint.

No persisted representation or format change is proposed. Strategy source
and dependency identity remain ordinary; an edited strategy need not keep
the old source identity. An unused basis adds no fold preparation,
materialization, diagnostics or clocks. Selected-ID work when requested
should be bounded by the current axis and not touch history or storage.

## 4. Two authoring witnesses

Same helpers and spelling are illustrative. In the first example, the
strategy keeps CORE by excluding it from the candidate selection and
returning a selective adjustment. The optimizer is a strategy-local helper
or a declared package function, not an export added to ledgr:

```r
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
weights <- myresearch::turnover_minvar_weights(
  returns, current = basis$current_weights, penalty = params$penalty
)
ledgr_target_adjust(ctx, weights = weights, basis = basis)
```

In the rotation, ranking and the no-trade band have already chosen
`resize` and `exit`. The chosen whole-book reference used for the band is
not silently rebased. The dollar budget matters only for capping entrants:

```r
basis <- ledgr_adjust_basis(
  ctx, instruments = resize, exit = exit,
  capital_base = "remaining_equity", invest_fraction = params$invested
)
weights <- ledgr_weight_equal(resize)
entrants <- !ctx$held[resize]
weights[entrants] <- pmin(weights[entrants], params$entrant_cap / basis$budget)
ledgr_target_adjust(ctx, weights = weights, basis = basis)
```

## 5. Alternatives and review questions

- **Current API plus teaching.** Correct and preferred in the three
  controls. The adverse evidence is the author's duplication of omitted
  exposure/mark rules in both budget-dependent cases.
- **Read-only current weights or dollars.** Smaller external surface,
  but restates the sizing policy on submission and admits the 17-share
  mismatch. Consider if another minimal caller pattern closes that gap
  without adding a public plan object. Do not require a separate exported
  reader merely because this seed mentions it.
- **Generic plan or separate transition engine.** Not justified. Neither
  the two effective uses nor the controls need a new strategy grammar.

Challenge whether the two uses are genuinely the same allocation problem,
whether the pre-weight stage can reuse the sizing rules without a second
authority, and whether such reuse earns its surface over teaching or a
smaller reader. Open decisions for review include zero/nonfinite budget
and unvalued selected holdings, exact cheap same-decision binding on live
and inspection contexts, and whether the two reads can stay as plain
values. Do not select concrete public spellings by assuming this draft's
examples are accepted.

## 6. Evidence to require before a cut can claim this is solved

1. Keep the three controls unchanged. Cold-read the two stronger examples:
   can a reader predict what stays, what sells and which dollars weights
   divide without reconstructing the book or knowing solver internals?
2. Compare the native and candidate targets and resulting fills on the
   two strong fixtures; test held estimate exclusions, explicit exits,
   named zero weights, changed set/override refusal, and stale/cross-context
   refusal. In the failed-sale case, preserve exactly the separate
   intention, unavailable execution and cash-refusal outcomes.
3. Distinguish stale permitted marks, held unmarked observations and an
   empty or zero budget from a known zero holding. Show that preparation
   writes no sizing records, even if a selected ID lacks a sizing close;
   final conversion still produces its normal records once.
4. Exercise a public scheduled run and its matched sweep/promotion, with
   walk-forward addressed at the common boundary. Compare named target
   and financial outputs at matched inputs; source identity may differ.
   Show unused-basis paths unchanged and run the seven-shape review on
   any touched hot path. No new timing gate or private-data prerequisite.

No ticket, routing change outside the pipeline, or product change is
authorized. After the Type 2 response, the seed author or maintainer reviews
the challenge before revising this seed or seeking maintainer decisions.
