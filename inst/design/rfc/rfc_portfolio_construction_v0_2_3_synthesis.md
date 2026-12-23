# Synthesis: Optional Portfolio Sizing Basis (WS10 / U2)

Role: record; RFC-cycle decision synthesis.
Status: accepted by the maintainer on 2026-12-06 after the independent
[Type 1 final review](rfc_portfolio_construction_v0_2_3_final_review.md)
(Claude Fable 5, PASS; link patch applied). Not cut or implemented.
Authority: Sections 2-7 and the accepted
[maintainer decisions M1-M3](rfc_portfolio_construction_v0_2_3_maintainer_decisions.md).
The maintainer amended [Section 7's downstream workflow](#factor-allocation)
on 2026-12-22. The implementation status above and in Section 8 is
historical. [Cut 45](../decisions.md#portfolio-construction) delivered the
basis on 2026-12-19.

**Mode:** Decision synthesis (stage 7). **Date:** 2026-12-06.
**Author:** Codex, a separate instance from the seed v2 author.
**Revision note (2026-12-06):** final review P1 uses the explicit Horizon
anchor for learned policies. No decision or scope changed.
**Source baseline:** `42405c08`. The coordinating agent drafted the brief at
the maintainer's request. The accepted sequence used a separate Codex
synthesis author and an independent Claude CLI final reviewer.
**Inputs:** [seed v2](rfc_portfolio_construction_v0_2_3_seed_v2.md),
[Type 2 response](rfc_portfolio_construction_v0_2_3_response.md),
[response review](rfc_portfolio_construction_v0_2_3_response_review.md), and
accepted M1-M3. The next stage is the owning WS10/U2 ticket cut.

## 1. Decision and evidence

Bind one optional, decision-local basis for selective
`ledgr_target_adjust()`. A strategy that needs its sizing budget or current
weights before solving prepares once, chooses desired weights in ordinary R,
and sizes against those same inputs. Other strategies use the existing verbs.
This is the first implementation of the optional basis, not a ledgr version
milestone.

The [five exercises](../../../dev/spikes/portfolio-sizing-basis/probe.R)
used sealed synthetic books and real inspection contexts and scheduled native
runs. [Seed v1 Section 2](rfc_portfolio_construction_v0_2_3_seed.md#2-stage-1-input-the-five-strategy-exercises)
records the reproduction command and R 4.6.1 / installed Cut 30 library.

| Exercise | Evidence and consequence |
| --- | --- |
| Plain monthly minimum variance | Sizes against $90,000 with the existing rebalance verb. A basis is unnecessary when nothing reads it before sizing. |
| Turnover-aware minimum variance | After keeping $20,000 of CORE on a $100,000 book, 90% of the remainder is $72,000. When history excludes held DROP, its 50 shares stay, reserve another $5,000, and reduce the budget to $67,500. Requested IDs are not admitted IDs; the strategy should not repeat the reservation classification. |
| Capped Momento-style rotation | Keep AAA, resize BBB/CCC, open DDD, and exit EEE: $7,020. Keeping EEE instead leaves $6,120. An entrant cap of $2,000 at a $100 close sizes 20 shares on the agreed basis; quoting $7,020 but sizing with the changed exit gives `floor(2000 / 7020 * 6120 / 100) = 17` without an error. Binding removes this seam. |
| Fixed mix with a no-trade band | Keeps inside-band quantities unchanged. Renormalizing the selected whole-account weights against the remaining budget turns a BBB trim into an increase. A band reference need not be the sizing denominator. |
| Partial move toward a reference | Zero holds exact quantities; half and full moves submit different targets at the one scheduled decision. No controller or follow-up calls are needed. A causal state rule can choose the same scalar in ordinary R; no fitted policy was tested. |

With EEE's next-open bar missing, the intended budget is still $7,020. EEE's
exit fails with `execution_bar_missing`; the uncapped 23-share DDD target can
then fail with `insufficient_cash`. See `probe.R:292-370` for the quantities,
budgets, and negative controls. The shims checked the authoring shape and
target quantities; their trial target and value-equality lifetime check do
not establish implementation, diagnostic silence, engine parity, or cost.
The recorded runs ended `WS10_EXERCISES_OK` and, for the
[stage 4 spot checks](../../../dev/spikes/portfolio-sizing-basis/response_review_probe.R),
`WS10_RESPONSE_PROBE_OK`. This synthesis checks the recorded evidence and
source; it does not report a new run.

## 2. Bound design

### D1. Prepare one selective adjustment before computing desired weights

```r
ledgr_adjust_basis(ctx, instruments, capital_base, invest_fraction = 1,
                   exit = NULL)
```

- Require a native prepared decision context and a nonempty set of unique,
  nonmissing eligible resize IDs. Accept character IDs or an intact native
  `ledgr_history_matrix` (M3). Use admitted IDs from the existing result and
  axis consistency checks used by `ledgr_align_weights()`
  (`R/history-frame.R:1402-1437,1766-1768`). Validate either input on the
  current decision axis, including eligibility even for intended zero
  weights. Refuse plain matrices, class-preserving relabels, invalid IDs,
  or selected short positions. No implicit positional matching, new history
  fetch, scan of numeric history cells, or copy of the value matrix.
  Character IDs remain useful for direct selections; the native matrix path
  avoids extracting and restating admitted names in estimator callbacks.
- Require `capital_base = "total_equity"` or `"remaining_equity"` and the
  existing `invest_fraction` range. Bind the existing full-axis logical
  `exit` mask semantics (named masks align by ID); a resize ID cannot also
  exit. The strategy chooses both sets. All other held names, including
  held history exclusions and unmentioned held nonmembers, keep their exact
  quantities. Reserve their absolute permissible marked exposure once, even
  for kept shorts. Explicit exits reserve nothing. No new leaver default
  (`R/strategy-helpers.R:453-470,551-622,800-824`).
- The readable `budget` is `invest_fraction` times the chosen decision base:
  equity for total equity, or `max(0, equity - preserved_exposure)` for
  remaining equity. No separate additions ride along. With a positive
  budget, `current_weights` are the actual marked position values divided
  by that budget, named and ordered by the explicit or admitted IDs. An
  unheld member has zero value; a held member needs finite permissible
  marked exposure. Do not normalize these readings, force them to sum to
  one, add a cash ID, or assume a kept exposure is absent from total equity.
- Valid zero after applying the fraction gives `budget = 0` and
  `current_weights = NULL` (M2). Invalid inputs and missing/nonfinite
  required marks fail to quote; they do not become zero. The quote requires
  finite exposure for held resize IDs as well as native preserved IDs; the
  direct verb need not always consult the former. A permitted stale mark
  can value a holding without a sizing close (`R/pulse-context.R:152-171`;
  [Valuation And Terminal Outcomes](../contracts.md#contract-availability-valuation)).
  This does not admit a restricted or frozen ID for resize or change what
  can be kept or explicitly exited under native rules.

### D2. Consume the same resolution, not restated inputs

Append `basis = NULL` after the existing arguments to
`ledgr_target_adjust()`. Omitted or `NULL` basis leaves the direct path
unchanged (M1). For `ledgr_target_adjust(ctx, weights = weights, basis = b)`:

- Require the exact resize set in an ordinary valid named weight vector,
  in any order. Do not infer a keep from an omitted ID or a zero from an
  absent weight. Refuse supplying `add_value`, `exit`, `invest_fraction`, or
  `capital_base` alongside a basis, even explicit defaults, `NULL`, or equal
  values. Additions and exit-only calls still use the bare verb.
- Bind consumption to reference identity of the native context's existing
  private `.pulse_lookup` environment (`R/fold-loop.R:239-262`,
  `R/pulse-context.R:26-35,452-457`). Refuse a non-basis input or a basis from
  another prepared context, including two independent `ledgr_pulse_snapshot()`
  calls for the same timestamp. The Stage 4 spot check established that those
  inspection contexts have distinct environments. Timestamp, run ID and the
  run-long `.notes` environment (`R/fold-loop.R:104,262`) are not witnesses.
  Same-context eligibility is not authentication against fabricated objects.
  The readable fields are observations, not setters; a basis is not a
  portable plan or state to serialize, store, or transfer across workers.
- Refuse any positive weight on a valid zero budget before creating a target
  or publishing any sizing notes (M2). A mixed positive/zero request with
  bound exits fails as a whole; there is no implicit hold, sale, or partial
  action. An exact-set, all-zero submission and its bound exits still mean
  explicit zero targets and exits when otherwise valid. The author can
  choose `ctx$hold()` for the zero-budget case. Without a basis, preserve
  zero-fraction sizing, zero-base mixed additions, and explicit zeros/exits.
  The stage 4 transfer witness shows why a general zero-base guard would
  also stop a deliberately requested sale and addition.

### D3. Share the resolver; do not move sizing or execution authority

Use one private classification/reservation/base resolver for native sizing
and preparation. Carry its resolved inputs to final sizing rather than
recalculating a separate preview. Preparation must not construct a trial
target, round quantities, or publish sizing notes. Native lazy context reads
remain allowed. Discarding a trial target can already leave a skip note
(`R/strategy-helpers.R:736-738`). Final sizing uses the existing arithmetic,
price admission, unavailable-positive-weight guard, rounding, full quantities,
and ordinary disclosures once (`R/strategy-helpers.R:624-766`). Held skipped
exposure is handled by that guard within the weighted allocation; it is not
an extra deduction from the prepared budget. A budget is neither settled cash
nor anticipated proceeds from an exit. Risk and execution still own the next
steps and may refuse trades.

## 3. Authoring witnesses and scope

For turnover-aware minimum variance, the author explicitly excludes CORE
before history admission. The retained DROP in the example is an omission,
not an exit. An estimator returns ordinary weights on the admitted columns:

```r
active <- setdiff(ctx$universe[ctx$buyable], params$keep)
returns <- ledgr_history_matrix(ctx, feature = "return_1", instruments = active,
                                lookback = params$lookback, min_instruments = 2L)
if (!ledgr_passed_warmup(returns)) return(ctx$hold())
b <- ledgr_adjust_basis(ctx, returns, capital_base = "remaining_equity",
                        invest_fraction = params$invested)
if (b$budget == 0) return(ctx$hold())
w <- myresearch::turnover_minvar_weights(returns, current = b$current_weights,
                                        penalty = params$penalty)
ledgr_target_adjust(ctx, weights = ledgr_align_weights(w, returns), basis = b)
```

For a capped rotation, ranking and comparison on whole-account weights have
already chosen `resize` and the logical `exit` mask. An empty resize set uses
the direct exit-only verb. The author's zero-budget hold below is explicit:

```r
if (!length(resize)) return(ledgr_target_adjust(ctx, exit = exit))
b <- ledgr_adjust_basis(ctx, resize, capital_base = "remaining_equity",
                        invest_fraction = params$invested, exit = exit)
if (b$budget == 0) return(ctx$hold())
w <- ledgr_weight_equal(resize)
entrant <- !ctx$held[resize]
w[entrant] <- pmin(w[entrant], params$entrant_cap / b$budget)
ledgr_target_adjust(ctx, weights = w, basis = b)
```

The direct partial-move callback in `probe.R:73-78` already accepts `alpha`.
Choosing it from causal state, e.g. `if (ctx$equity < params$equity_floor)
params$slow_alpha else params$fast_alpha`, is ordinary R. The zero branch
keeps exact shares; otherwise use the same named whole-equity current and
reference weights and let the existing schedule decide when to call it.
This is a composition example, not evidence for a fitted policy.

[D3 of the strategy API](rfc_strategy_authoring_api_v0_2_3_synthesis.md#d3-two-ctx-first-target-verbs-with-visible-book-policy)
and [Execution And Target Semantics](../contracts.md#contract-availability-targets)
remain authority for shipped targets; [Affordability And Reason Codes](../contracts.md#contract-availability-affordability)
and [Target And Risk](../contracts.md#contract-execution-target-risk) retain
their existing owners. Bare verb behavior is unchanged. No new context
field, execution path, precision, scheduling, model lifecycle, accounting,
or dependency. No stored basis, identity or format change; strategy source
and dependency identity continue normally. Doing nothing new in the
callback must cost no new context preparation, materialization or diagnostic
work. On request, book work is bounded by the current decision axis, apart
from checking existing history identity metadata. No hash, snapshot/store
access, or new per-pulse witness allocation.

## 4. Detecting evidence required by the ticket cut

1. Keep the three direct controls. Cold-read the two basis witnesses for
   exact keeps, exits, admitted IDs, denominator, cash treatment, and zero
   behavior. Teach full, partial, band and ordinary state-dependent
   composition without making the basis mandatory; execution evidence need
   not include a fitted policy.
2. Compare native and production-basis named quantities, fills, and
   diagnostics for the two budget-dependent fixtures, including excluded
   held DROP, the cap, and the missing EEE bar / DDD cash refusal. Verify
   both base choices, same-set reorder, nonempty valid sets and aligned
   history, and classed refusals for malformed history, resize/exit overlap,
   ineligible or duplicate IDs, missing/extra weights and all four competing
   inputs. Exercise same native context, later live pulse and independent
   same-time inspection; test that a selected short refuses but preserved
   exposure still uses the native rule.
3. Use a valid zero remaining base and a valid zero fraction, with held
   resize exposure in the latter. Assert `NULL` current weights and whole
   refusal for mixed positive/zero with a bound exit, then compare an
   explicit all-zero/exit submission to the native counterpart. Preserve
   the direct mixed addition witness: equity $10,000, preserved $4,400,
   addition $5,600, BBB target zero and DDD target 56. Distinguish unheld
   zero, permissible stale marks, and missing required marks. Use a focused
   boundary fixture for any quote-refusal condition not reachable in a valid
   live book; do not manufacture a live reachability claim. Verify no sizing
   notes on preparation or refusal, and ordinary sizing evidence once after
   consumption, including the no-sizing-close guard.
4. Exercise a public scheduled `ledgr_run()` and matched `ledgr_sweep()` /
   `ledgr_promote()` on sealed synthetic inputs. Compare named quantities,
   financial outcomes and diagnostics at comparable boundaries and account
   for walk-forward through the [shared fold routes](../contracts.md#contract-execution-walk-forward-folds).
   Do not compare source hashes of different programs as a parity oracle.
   Review the [seven optimization shapes](../manual/optimization_coding_style.qmd#the-seven-shapes-and-their-replacements)
   on touched paths and verify the unused path does not prepare a basis.
   No separate timing gate or private-data prerequisite.

## 5. Rejected alternatives

- **Teaching only:** right for the three controls. It cannot bind an
  admitted-set reservation and exit policy for the two stronger cases;
  restating them is precisely what can mis-size an otherwise valid target.
- **Stand-alone current weights or dollar read:** gets the quote right in
  isolation but leaves the 20-to-17-share drift possible on submission. No
  second reader export. **Trial target attribute:** same restatement problem,
  plus duplicate sizing and sizing notes from a discarded target.
- **One-call solver callback:** would avoid the lifetime check, but hides
  the ordinary prepare/solve/size sequence inside a target helper. This
  evidence warrants a bound resolution, not ownership of the estimator.
- **Generic plan, mandatory basis, or transition engine:** the controls and
  state-dependent composition need none. The adjust-scoped name leaves a
  later rebalance helper possible without promising one or changing defaults.

## 6. Open questions promoted to spec-cut

Resolve private resolver placement and payload representation, concrete
condition subclasses/messages for the bound refusals (reuse existing classes
where they fit), and the smallest fixture locations and parity trace for
Section 4. The cut does not decide the API spellings, marks, zero handling,
context identity, or competing inputs again. [WS10](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws10-economics-c11-c12a-u2-x2-design-and-implementation)
owns order and the existing WS16 switch rule; the owning cut registers the
evidence and teaching updates. No present contract edits; consolidate only
the optional path with its implementation.

## 7. Future obligations and routing

> [Amendment, 2026-12-22](#factor-allocation) adds a factor allocation
> example for the downstream design. The sizing decision stands.

No new future RFC is a prerequisite. Preserve the existing
[strategy API handoff](rfc_strategy_authoring_api_v0_2_3_synthesis.md#7-future-obligations-and-downstream-consumers):
before separate-capital sleeves are promised, portfolio construction must
settle capital/state ownership. The [non-fungible sleeve record](../horizon.md#2026-10-05-ux-non-fungible-portfolio-sleeves-and-mandate-attribution)
retains its second-real-workflow or accounting-claim trigger; this basis does
not distinguish ownership within a position. Precision and cash-shortfall
allocation remain with [asset precision](README.md#asset-precision-tradability)
and [execution policy](README.md#execution-policy). Short resize semantics
require the [shorting/leverage contract](README.md#shorting-leverage-contract).
A distinct demonstrated direct-verb defect gets a separate owning route,
without undoing M1 here.

Rebalance-with-keep is speculative; reopen on evidence of a budget-dependent
workflow that needs it. Allocation diagnostics, [learned policies](../horizon.md#2026-11-27-research-learned-portfolio-transitions),
and [incremental sessions](../horizon.md#2026-11-27-execution-incremental-simulation-sessions)
stay with their existing records, not this cut. No extra roadmap promise.

## 8. Sequence

Stages 1-8 have records; no stage was skipped. Independent Type 1 final
review verified the inputs, source claims, worked examples and M1-M3.
Maintainer acceptance is recorded in the
[RFC pipeline](README.md#portfolio-construction) and
[decisions bridge](../decisions.md#portfolio-construction) under the
[RFC cycle](../rfc_cycle.md). The owning `tickets.yml` cut and product
implementation follow separately; neither has started.

<a id="factor-allocation"></a>

## Amendment · Constrained factor allocation, 2026-12-22

The maintainer adopted a long-only, sector-constrained allocation as the
[v0.3.3 reference workflow](../ledgr_roadmap.md#factor-research). Use the
[factor panel](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#factor-panels)
at the decision close. Keep the optimiser in ordinary R strategy code.
It proposes weights. Native ledgr code retains sizing, risk, order planning,
fills and accounting. Cut 45 stays closed.

### Review one rebalance

1. Select the resize set and explicit exits. Obtain the budget and current
   weights once with `ledgr_adjust_basis()`. Include retained positions in
   whole-account constraints. State the denominator for every limit.
2. Maximise a composite score subject to sector, name and turnover limits.
   Report the starting exposure, bounds, solver status, tolerance and
   requested weights. Demonstrate an infeasible case with an explicit
   failure outcome. Never silently weaken a bound.
3. For a feasible solution, pass the named weights and the same basis
   to `ledgr_target_adjust()`.
   Compare the starting book, intended weights, sized and post-risk
   targets and realised holdings. Use the same factor vintage and
   classification for the comparison. Separate changes in quantities
   from price moves and later changes in factor inputs. Explain a gap
   from rounding or a rejected purchase using recorded evidence.
4. Reopen the example and reconcile the reported sector and factor
   exposures to the holdings. Report uncovered exposure separately.
   Repeat with an imported score in [v0.3.4](../ledgr_roadmap.md#external-predictions)
   under the same constraints and cutoff rules.

For example, with equity of 100 and a retained index leaver worth 12 in
a sector capped at 20% of equity, only 8 of additional sector exposure
fits if no other holding uses the cap. With a remaining-equity budget
of 88 the optimiser may allocate at most 8/88 of that budget to the
sector. Applying 20% to the remaining budget would put 29.6 in the
sector (12 + 0.20 × 88). Recheck the realised exposure after execution.

[Constraint relaxation](../horizon.md#h042) and [liquidity](../horizon.md#h058)
remain later questions. A strategy may constrain intended trades using
historical volume. Actual participation and partial fills belong to
[execution policy](README.md#execution-policy). [Internal crossing](../horizon.md#h011)
requires explicit ownership and financing rules. Independent sweep
candidates cannot share capital, positions or fills.

| Target | Addressed passage | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| This synthesis | [Section 7](#7-future-obligations-and-routing), later allocation diagnostics | Amended | Section 7 with [this reference workflow](#factor-allocation) |
| This synthesis | Sizing basis, target verbs and proof | Unchanged | Sections 2–4 and [Cut 45](README.md#portfolio-construction) |
| This synthesis | Ownership, shorting, cash allocation and other deferrals | Unchanged | [Section 7](#7-future-obligations-and-routing) |

The [decision bridge](../decisions.md#portfolio-construction) records the
handoff. No solver dependency, execution change or v0.3.0 ticket follows.
