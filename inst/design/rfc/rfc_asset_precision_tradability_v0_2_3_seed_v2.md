# Seed v2: Price Precision And Quantity Steps (WS10)

Role: proposed design; stage 5 revision. Status: drafted 2026-12-11 by
Codex (seed v1 author) following the maintainer's [D1-D4 decisions and
response disposition](rfc_asset_precision_tradability_v0_2_3_maintainer_decisions.md).
Inputs: [seed v1](rfc_asset_precision_tradability_v0_2_3_seed.md),
[independent Type 2 response](rfc_asset_precision_tradability_v0_2_3_response.md),
and the [crypto readiness closeout](../../../dev/spikes/crypto-readiness/closeout.md).
Route: [v0.2.3 macro plan WS10](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws10-economics-c11-c12a-u2-x2-design-and-implementation).
Source reviewed: release `cd056d51` (installed product `b9a257e8`). Recheck
the retained build after Cut 39 for the native witnesses. No product code,
contracts, identity rules or tickets are changed by this seed.

## 1. One problem, two independent numerical boundaries

The intended path is daily, unlevered, long-only spot research with an
ordinary sealed snapshot and the existing weighted strategy helpers. A
small account should be able to allocate a fraction of a high-priced asset,
and a cheap asset should neither become a zero price nor be mispriced at
execution. These are LFB-030 and LFB-031, not a new adapter mechanism.

The executed v0.2.2 spike proved that fractional raw targets, a 7-day UTC
calendar, lifetime events and durable reopening can work. It re-quoted tiny
prices and prepared raw fractional targets itself; it did not demonstrate
native weighted fractional sizing or tiny unmodified fills on the current
core. The fractional FIFO correction (v0.2.2 Cut 20, LDG-3106) remains the
owner of dust and terminal accounting; that correction is not a substitute
for a current small-delta, sell-to-zero and replay witness.

Current source distinguishes three routes:

- The [fact-free importer](../../../R/snapshot_adapters.R#L123) rounds
  OHLC to eight decimal places, then checks bounds. The
  [fact-bearing importer](../../../R/availability-ingest.R#L141) checks
  bounds on the raw input, tests positivity on rounded prices and later
  rounds the stored prices. The [native seal](../../../R/snapshots-seal.R#L366)
  already validates typed stored bars without rounding them.
- The [cost resolver](../../../R/cost-model.R#L416) independently rounds
  its transformed fill price to eight decimals. A positive next open
  of `4e-9` would become zero and fail the
  [planner's price check](../../../R/fold-plan.R#L139). At zero cost a
  `1.4e-8` open would book at `1e-8`, not at the stored open. These are
  source predictions, not new execution results.
- The [shared sizing helper](../../../R/strategy-helpers.R#L682) floors
  weighted target quantities to whole units and does the same to the
  *increment* from `add_value`. For example, 1,000 in equity divided by a
  64,000 close gives a 0.015625 target before rounding and zero after it.

## 2. Price through import, identity and execution (D1-D2)

**D1: remove the fixed round from the native execution-price path.** A
zero-cost resolution hands on the stored next open. With costs, use the
final price after the existing transforms; each fee step keeps its existing
basis and order. The resolved price is the price checked for affordability
and used for fills and ledger cash. Preserve price validity checks and
condition routing, cash allocation, event ordering, risk and lot ownership.
Do not substitute a tick round or round cash to paper over the difference.
The [Cost-Model Identity And Arithmetic contract](../contracts.md#contract-execution-cost-model)
must change with implementation; it cannot still promise eight decimals.

**D2: prefer one exact OHLC import rule, pending the equity evidence.**
Remove the fixed-place OHLC conversion on both public importer lanes,
including the fact-bearing rounded-positivity test. Validate the admitted
doubles under their actual values. A high just below a close cannot be
made valid by rounding both to the same value; a small positive low cannot
be declared nonpositive after rounding. Keep fact-free refusal versus
fact-bearing quarantine policy, price-basis meaning, chronology, duplicate,
nonfinite and off-session rules as they are except where numerical
admission deliberately changes. Compare OHLC with direct seal on equivalent
admitted fixtures. Leave volume normalization alone; this is intentionally
not a claim of byte parity across *all* bar fields and import paths.

The [Rule 5 encoding](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md) already
covers exact stored price doubles. More precise admitted values may give a
different root and downstream identities when rebuilt; same stored bits
are still identified the same way. D2 alone needs no new hash rule if the
byte domains and layout stay unchanged. Account for signed-zero and import
parser differences with correct boundary witnesses, not new arbitrary
normalization. Do not edit the existing rounded instrument field encoding.

Before synthesis, quantify the real equity impact from import and fill
changes separately. An exact rebuild may intentionally expose different
values or admissions; a hash difference is not proof of changed economics
and an unchanged adjusted-share convention is not proof of identical
results. If the affected trades, cash or admissions make a single exact
import rule unattractive, bring that evidence back to the maintainer. Do
not select an opt-in format or change volumes under this decision.

## 3. Sizing policy lives on the experiment (D3)

The same sealed data can be used to compare whole-unit and fractional
simulation assumptions. The declaration is made once on the experiment,
with per-instrument values in the quantity units used by the snapshot and
positions. It is not a timestamp-free vendor fact, a price tick, an asset
class default or a helper-local setting. No new snapshot column or invented
venue is required. Do not claim that a simulated step is an actual exchange
lot rule, especially on split-adjusted units or an aggregated feed.

Proposed implementation boundary: validate declarations against the stable
instrument IDs on the experiment before execution, prepare once, and let
both `ledgr_target_rebalance()` and `ledgr_target_adjust()` consume the
same aligned policy through the native sizing hand-off. Do not add a public
strategy field merely to transport it internally or install another
lookup of vendor facts. The accepted optional portfolio sizing basis is a
separate cut; its final sizing must use the same policy as the bare verb,
not recompute a preview against a different step. The quote remains neither
settled cash nor a promise of future fills.

An undeclared experiment uses today's whole-unit sizing path. On identical
prices, marks and inputs, prove it produces the same targets, diagnostics
and economics; attribute independent D1/D2 changes separately. Do not
reround kept holdings, use the step to alter raw quantity vectors, or
replace a requested exact zero or explicit exit with a hold. For a weighted
resize, the step applies to the target quantity; `add_value` applies it to
the increment. Distinguish an add that rounds to zero on a held name from
a rounded-to-zero target that would sell it. Exercise both cases, preserved
holdings, sold leavers and an unavailable close. Keep existing step-1
diagnostic behavior unless a separately named change is accepted.

Bind the admitted declaration through the native config and appropriate
run, candidate, promotion, walk-forward and worker paths. A different
effective step must not reuse identity for the same source and data. A
reopened or recovered experiment/rerun must use the recorded effect, not
the caller's current default. Disclose it (or the whole-unit default) in
the plan and reopened evidence without adding a per-row diagnostic field.
Open for synthesis/cut: normalized argument shape, default/explicit-one
canonicalization, exact config carriage/codec and identity versions, and
the internal hand-off. Do not assume omitting a default proves identity
compatibility. Missing required markers still refuse; the legitimate
optional default on a current experiment is not a legacy fallback.

## 4. Decimal steps only; formula and valid domain are open (D4)

The first scope is whole units and fractions of the form `10^-d` with
instrument-specific precision. It does not enforce venue multiples such as
`0.25`: two decimal places would also admit `0.26`. No formula, maximum
`d`, quotient/count cutoff or exact refusal boundary is accepted yet.

The proof must distinguish these failure shapes:

- Dividing `0.3` by `0.1` can fall just below 3. The Type 2 alternative
  (multiply, floor, divide, correct only downward) also fails: `0.29 * 100`
  can be `28.999999999999996`, and it selects `0.28` even though `0.29`
  is the representable lattice value that fits. Do not bless either rule
  or add an arbitrary epsilon. Compare against an independent oracle of
  the agreed decimal-grid semantics and the existing decision-price cap,
  including adjacent representable inputs, zero and large quantities.
- In [P3](../../../R/fold-loop.R#L508), a target difference must exceed
  `sqrt(.Machine$double.eps)` (about `1.49e-8` quantity units) to become
  actionable. A `1e-8` one-step move can therefore disappear. That is
  evidence of a current limit, not a decision to cap `d` at 7 or to change
  this threshold. Test a smallest-step buy, sell and exit through the
  native fold, and distinguish an already sub-threshold raw or opening
  position from a position the new sizing rule can create. Do not promise
  exact exits for residues the fold actually ignores.
- At very small prices the implied quantity and scaled step count can be
  huge, so adjacent steps may cease to be distinguishable in a double.
  Prove the admissible range on real workload magnitudes as well as tiny
  fixtures. Outside it, prefer a classed refusal over silent zero, a
  nonfinite quantity or arbitrary clamping; its precise domain is open.

Choose the rounding rule and finest step **only after these witnesses**.
If the private workflow cannot be expressed inside a measured safe domain
without changing action or lot tolerances, return that trade-off to the
maintainer. Do not hide it as a numeric helper correction.

## 5. Evidence before synthesis; no implementation authorized

Keep the evidence bounded and run R only outside Cut 39's timing window.
The stage-1 [`probe.R`](../../../dev/spikes/ws10-precision/probe.R) is
unverified on the retained build and does not exercise tiny fills. Extend
or replace it in scratch rather than citing it as a detecting test.

1. **Current-build public baseline.** On disposable stores, exercise
   fact-free and fact-bearing import, direct seal of equivalent OHLC, a
   raw bounds violation hidden by rounding, and a raw target against
   positive opens `4e-9` and `1.4e-8` already admitted by direct seal.
   Record admitted price bits, fill/refusal reason, cash and coverage.
   A fresh Windows/Ubuntu check distinguishes input conversion from
   portable encoding and arithmetic. Use synthetic data only in the
   public reproducer; retain the unrelated volume/validation witnesses.
2. **Equity attribution.** On equity fixtures and a disposable private
   Sharadar input, compare import-only and fill-only changes separately
   from the step proposal. Record changed/admitted/refused bars and roots,
   counts of quantity/fill differences, cash and equity impact (including
   spread and fee cases), clocks where affected and exact untouched
   output. Avoid rerecording pins to paper over an unexplained difference.
   This is subordinate to the D2 single-rule decision and any later
   accepted cut; no edit to the private lake.
3. **Numeric and native action proof.** Compare candidate rounding to
   independently derived expected quantities at decimal boundaries and
   large values on both platforms. Then prove the same values reach
   rebalance/adjust, sized fills, ledger cash, canonical FIFO, fractional
   partial sales/exits and terminal outcomes. Exercise a preserved/off-grid
   holding and the zero, one-step and refusal cases. Check direct run,
   sweep/promotion, walk-forward and durable reproduction on the chosen
   step, and confirm the unchanged whole-unit sizing path in isolation.
   Use one native identity path; no helper-level provenance registry.
4. **Private workflow proof.** Use the existing `crypto2` work against
   the eventual final core, with one modest declared account, causal
   membership, native weighted sizing, an explicit calendar and cost
   context, and a disclosed cash cushion. Record completion, coverage,
   rounded-to-zero counts and affordability refusals. Do not re-quote data
   or reimplement target arithmetic to hide either blocker. Keep the
   adapter, downloader, paths and source rows private; only aggregate
   outcomes may inform public design evidence. Coverage with missing
   ranked assets is not survivorship-bias-free.

Before synthesis, evidence may use throwaway probes only; the precise
implementation acceptance and final-core run belong to a later cut.
Resolve the exact contract, identity/version and package evidence before
the final format/data freeze. The one final Sharadar production rebuild
still follows that freeze. WS3 receives affected cells, not a new public
sweep or venue performance claim. Preserve current-only format refusal
where a version must move; no migration or old-format readers.

## 6. Scope and next decision point

Daily long-only spot capability is an internal release goal, not a headline
or a public `ledgr.crypto2` adapter. Affordability policy, venue ticks,
minimum order quantity/notional, partial fills, time-varying venue rules,
crypto accounting events, leverage, shorting, funding, FX and OMS remain
separate. No changes to WS9, scheduling or the one-fold architecture.

Next: bounded evidence and the remaining arithmetic/domain choices; then
an independent-author synthesis and Type 1 final review. D1-D4 are the
recorded direction, not authority to implement this seed or an outcome
for evidence not yet run.
