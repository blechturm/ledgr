# Synthesis: Price Precision And Quantity Steps (WS10)

Role: decision synthesis, stage 7. Status: accepted by the maintainer,
2026-12-11, after the
[Type 1 final review](rfc_asset_precision_tradability_v0_2_3_final_review.md)
passed on focused confirmation. Awaiting a spec cut; not implemented.
Author: Claude CLI (clean-context Opus session, not the seed author);
Codex applied the Type 1 review corrections below.
The maintainer requested synthesis after accepting the final `add_value`
rule. The coordinating agent drafted the briefs.

Inputs: [seed v2](rfc_asset_precision_tradability_v0_2_3_seed_v2.md),
[Type 2 response](rfc_asset_precision_tradability_v0_2_3_response.md),
[maintainer decisions](rfc_asset_precision_tradability_v0_2_3_maintainer_decisions.md),
[Windows native probes](../../../dev/spikes/ws10-precision/probe_findings.md)
and [numeric spikes](../../../dev/spikes/ws10-precision/rounding_findings.md).
The post-spike decisions resolve the pre-spike openings in seed v2.
Source reviewed: release `cd056d51`, installed evidence from `b9a257e8`.
No product, contract, version or ticket changes are made here.

## 1. Exact prices on the existing paths (D1-D2)

**Import.** Use one exact OHLC rule on both public importer lanes. The
equity probes found no reason to introduce a parallel opt-in path. At
[R/snapshot_adapters.R:123](../../../R/snapshot_adapters.R#L123) remove only
the OHLC rounds. At
[R/availability-ingest.R:141](../../../R/availability-ingest.R#L141) and
[176](../../../R/availability-ingest.R#L176), test positivity and store OHLC
on admitted double values; do not make a raw bounds violation valid by
rounding. Direct seal already validates stored doubles. Keep volume
normalization, duplicate, chronology, off-session, price-basis and
nonfinite rules, and each lane's current refusal versus quarantine policy.
For equivalent admitted values, demand OHLC parity with direct seal, not
volume parity. CSV parsing is a separate boundary; prove comparison on the
same input doubles, and pin the supported parser result for boundary text.

**Execution.** Remove the final fixed round in the resolver
([R/cost-model.R:416-438](../../../R/cost-model.R#L416)): the stored next
open at zero cost, or the final transformed price otherwise, is what the
planner checks and books. Preserve the order and bases of spreads and
fees, price validity and reasons, risk, affordability, event ordering and
lot ownership. No tick or cash rounding replaces it.

**Identity.** This does not change the Rule 5 encoded domain or the
instrument-field rule. If actual stored bits or admissions change on a
rebuild, the snapshot and dependent identities change; unchanged content
keeps the same root. Separately, the cut must explicitly version or
otherwise disambiguate exact-price execution from the earlier execution
rule even for the same stored snapshot, cost plan and whole-unit sizing.
Use existing current-only machinery; old formats refuse, no migration.

## 2. One experiment-owned declaration (D3)

An instrument's step is a simulation assumption in the existing quantity
units, not a venue or vendor fact. Validate against stable instrument IDs
before execution and prepare the aligned policy once. No new snapshot
column, helper argument, uniform fractional default or public context
field. Both ctx-first verbs share the native sizing hand-off. The separate
optional portfolio sizing basis uses that same policy, regardless of which
cut lands first.

Omission or a declared step of one uses today's whole-unit path, including
its diagnostics; no new budget check on that branch. Keep raw target
vectors literal, preserve named kept holdings, and keep zero-weight/exit,
leaver and unavailable-price behavior. Positive weighted amounts that
round to zero request target zero; a collapsed add requests no increase,
not liquidation. Explicit exits still request zero; the fold is not
promising a fill for an already sub-threshold position.

Carry effective steps in native config and run, sweep/candidate,
promotion, walk-forward and worker paths. A different effective step
must not reuse identity for the same source and data. Reopen/recovery
uses the recorded policy. Disclose it (or the default) in the experiment
plan and reopened evidence, not as a new per-row field.

## 3. Fractional arithmetic (D4 and post-spike decisions)

For `d = 1..7`, set `n = 10^d`, `K = 2^52 - 2` and
`g(k) = fl(k/n)` for integer `0 <= k <= K`. Here `fl` is the
represented binary64 result, round-to-nearest/ties-to-even. Each division,
addition, subtraction and multiplication below has its own rounding.

- `P` is the positive finite decision price. `A` is the existing
  per-instrument decision budget: `fl(requested_value * scale)` for a
  weighted target, or the recorded `add_value[id]` for an increment
  ([R/strategy-helpers.R:656-708](../../../R/strategy-helpers.R#L656)).
  Keep existing validation and unavailable-price handling. The numeric
  rule takes a finite nonnegative budget; nonfinite or above-bound
  fractional sizing fails closed. For `A > 0`, refuse the fractional
  request when `fl(A/P) > fl(K/n)` (including overflow). Do not clamp an
  out-of-range request. The bound is on the nominal quotient and the
  grid search; it does not reround a pre-existing holding.
- For `A == 0`, a weighted target is zero and `add_value` returns the
  original position unchanged. Do not let underflow make positive size
  appear free.
- **Weighted rebalance/adjust:** choose the largest integer `k` in
  `[0,K]` with `fl(g(k)*P) <= A` and return `g(k)` as the target.
  The cap applies to the target, not its difference from the holding.
- **`add_value`:** with current position `H`, define
  `T(k) = fl(H + g(k))` and `D(k) = fl(T(k) - H)`. Choose the largest
  integer `k` in `[0,K]` with `fl(D(k)*P) <= A`, and return `T(k)`.
  If `T(k)` equals `H`, return the original holding with no add.
  The nominal grid increment can differ from the represented delta. For
  example, at `H=1`, `P=1`, `A=0.1`, step `0.1`, a nominal one-step
  add would produce delta `0.10000000000000009` and must become no add.
- Both computed costs are nondecreasing. Exact checks can start at a
  quotient-based guess and fall back to bounded search. Conformance is
  the maximum affordable grid member, not the single-neighbor shortcut,
  an arbitrary epsilon, or a portfolio-level cash guarantee.

This is the strategy helper's decision-price quote before risk; it neither
changes risk transforms nor guarantees fees, cash or the next execution
price. The native planner subtracts the starting position from the actual
post-risk target
([R/fold-loop.R:449-519](../../../R/fold-loop.R#L449),
[R/fold-plan.R:119-146](../../../R/fold-plan.R#L119)).
The existing action test is still `abs(delta) > sqrt(.Machine$double.eps)`.
The `1e-7` grid is the finest supported; not every change at every held
position will be actionable.

## 4. What evidence exists

- **Price, Windows native probes with scratch substitutions.** Both
  shipped import lanes reject positive `4e-9` that direct seal accepts;
  exact import admits it and preserves the `1.4e-8` witness. The formerly
  masked bounds violation is rejected or quarantined according to policy.
  At `4e-9` the shipped execution round produces missing-price reasons
  and no fill; exact execution fills at the stored open. At `1.4e-8` the
  shipped fill is `1e-8`; the scratch fill uses the stored open.
- **Equity attribution.** On the synthetic equity fixture, all 8,000
  OHLC rows and the root change in the import arm; maximum equity delta
  across arms is about `8.09e-5`. On the tested short Sharadar projection,
  no OHLC rows or root change; 92 of 261 spread-adjusted fills change
  their final bits, no fees change, and the maximum equity delta is
  about `9.31e-10`. Fill keys and quantities agree on these controls,
  not by guarantee on all data.
- **Grid and budget.** 39,022 grid and 20,980 budget cases matched their
  independent oracles byte for byte on Windows and Ubuntu WSL. The
  quantity-only mutation over-allocates in 632 cases and under-allocates
  in 654; 82 cases need more than the local neighbor check. The legacy
  branch matched 35 inputs; both Windows native verbs return 35 units
  for budget 0.35 at price 0.01.
- **Native action, not the new helpers.** On both clocks in Windows
  raw-target probes, `1e-7` produced a single-step buy and sale and
  the partial reduction/exit witness; `1e-8` single-step moves did not.
  The unmodified arithmetic example detects the held-add problem, but
  the standalone budget prototype did not implement or test held adds.

## 5. Detecting gates for the cut

1. **Price import and execution.** Independent baseline, import-only,
   fill-only and combined arms. Both importer lanes versus direct seal:
   pin `4e-9`, `1.4e-8`, valid long decimals, real invalid bounds,
   positive-price zero volume, and current volume behavior; distinguish
   refuse and quarantine. Check Windows and Ubuntu, including CSV
   parsing separately. Record changed and refused data, roots, fill
   keys, quantity, fees, cash and equity; attribute differences to the
   intended changes rather than resetting a divergent pin. With fixed
   quantities, prove fee bases and order through a spread/fee witness.
2. **Sizing and native parity.** Independent oracle for both fractional
   rules, range/bad step, adjacent inputs, zero budget/underflow and
   held-delta versus nominal cap. On the *same* exact-price snapshot,
   omitted and step-one declarations retain identical whole-unit
   targets, diagnostics, fills, cash and equity. Exercise both verbs,
   compiled admission only where already supported, both clocks as
   applicable, and reserved/kept holdings, index leavers, unavailable
   prices and scaled budgets. Cover an off-grid held add that becomes
   a hold versus a weighted zero that requests a sale, and actionable
   buys, partial exits, FIFO, terminal outcomes and durable rereads.
   Attribute downstream effects through cash and sizing, not literal
   cross-arm equality on legs affected indirectly by changed economics.
3. **Identity and lifecycle.** A changed effective step changes native
   run/config/candidate/session identity as applicable; recorded steps
   survive sweep save/open/promotion, walk-forward, workers and valid
   same-format recovery. Pin exact-price-only version/identity
   disposition. Keep current-only format refusals.
4. **Private release evidence.** Replay on the actual final core with the
   private adapter, causal membership, an explicit calendar and cost
   context, one modest declared account, and a disclosed cash cushion.
   Keep the adapter, data, paths and detailed records private. No
   re-quoting or external replacement for native target arithmetic.
   Check completion, coverage, zero targets/no adds, domain and
   affordability refusals. Missing ranked inputs do not establish
   survivorship-bias-free coverage. Return material domain or
   interoperability failures to the maintainer, not a loosened rule.

## 6. Ticket-cut questions and routing

The cut owns API naming/shape, explicit-one identity normalization,
native config/codec and version markers, private hand-off, classed range
refusal, fractional diagnostics, bounded search implementation, and
disclosure wording. It must not choose a different step set, price rule,
cash cap or public context surface. Required contract groups:
[bar validation](../contracts.md#contract-snapshot-bar-validation),
[execution cost](../contracts.md#contract-execution-cost-model),
[execution identity](../contracts.md#contract-execution-identity) and
[target sizing](../contracts.md#contract-availability-targets).
Refresh affected pricing tests such as
[snapshot bars](../../../tests/testthat/test-snapshot-bar-validation.R#L79)
and [fold accounting](../../../tests/testthat/test-fold-accounting.R#L199).
Audit the private
[`price_round_digits` seam](../../../R/cost-model.R#L368) and the
[affordability fixtures](../../../tests/testthat/test-affordability-and-reason-codes.R#L10)
that supply it; do not leave a second rounding path.

The accepted synthesis routes to WS10 and the precision cut on the
switched core. The cut installs contract changes,
with price changes before format/data freeze and the final Sharadar
rebuild after the freeze. WS3 receives affected cells, not a new speed
claim. Any separate affordability policy, arbitrary venue rules, other
asset accounting and public adapter promotion remain with their current
owners. This synthesis authorizes none of them.

### Revision history

2026-12-11: Claude draft; final-review corrections made in place to bind
the tested search domain and zero budget, distinguish guard from fill
behavior, make price attribution and identity gates detecting, and name
affected source, contract and test seams. Independent focused confirmation:
PASS.

2026-12-11: maintainer accepted the reviewed synthesis. The decisions
bridge and RFC pipeline now point to the WS10 precision cut.
