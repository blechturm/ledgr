# Seed: Price Precision And Quantity Steps (WS10)

Role: proposed design; stage 2, seed v1. Nothing here is binding.
Status: drafted 2026-12-10 by Codex from the maintainer's WS10 direction;
awaiting a separate Type 2 response under the [RFC cycle](../rfc_cycle.md).
Route: [v0.2.3 macro plan WS10](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws10-economics-c11-c12a-u2-x2-design-and-implementation).
Scope: one ordinary daily, unlevered, long-only spot research path. The
`crypto2` downloader, translator, data and real-data proof stay private.
No product changes, implementation ticket or public capability promise.

## 1. Why now

Can a researcher seal correctly quoted daily inputs, allocate a modest
account with the ordinary weighted target helpers, and get economically
consistent, reproducible fractional fills on the existing fold?

The [executed readiness spike](../../../dev/spikes/crypto-readiness/closeout.md)
already ran a continuous UTC calendar and fractional *raw* targets through
fills, lots, results and reopen. Its point-in-time top-100 exercise exposed
two separate limits: some micro-priced closes would round to zero (D2),
and the weighting helper floors a valid fractional allocation to zero
(D3). These are existing feedback items LFB-030 and LFB-031, not a new
adapter-specific issue. The prior fractional-dust correction is historical
evidence, not a replacement for a current sell-to-zero/replay witness.

The current release baseline is `cd056d51` (installed product `b9a257e8`).
Source inspection confirms the split:

- `R/snapshot_adapters.R`: the frame importer coerces OHLC to finite
  numeric values and rounds them to eight decimal places *before* checking
  OHLC bounds. This can change both prices and which malformed input passes.
- [Snapshot hash rule 5](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md)
  already binds exact stored binary64 bars. It hashes what reached storage,
  not what was rounded away at import. The existing instrument section is
  different: it still rounds its numerical fields, including `tick_size`.
- `R/strategy-helpers.R`: both weighted verbs use one sizing helper. It
  floors weighted target quantities and separately floors the increment
  for `add_value`. At 64,000 currency units per coin, 1,000 in equity at
  100% weight quotes 0.015625 coins before the floor, then targets zero.
  A standing `tick_size` field is not a quantity step.

The historical probe supplied the executed design input. A four-session
public-only reproduction for the current installed build is at
[`probe.R`](../../../dev/spikes/ws10-precision/probe.R); it was not run
successfully in this drafting pass, so no current-build execution results
are claimed. Run it on a quiet host before promoting its outcomes.

## 2. First choice: preserve admitted prices, not a decimal convention

**Proposal.** Keep the stored bar type and carry finite OHLC doubles into
the snapshot without an unconditional decimal round. Check OHLC bounds on
the actual admitted values; do not make a malformed row look valid by
rounding both sides first. Preserve the existing rules for missing,
nonfinite, off-session, duplicate and quarantined observations. Leave
volume normalization and price-basis semantics unchanged. Do not fetch
more history, re-quote tokens in the core, or make DuckDB change its
verification boundary. Align the public importing paths that share this
normalizer; separately check native seal of already stored typed bars so
the two routes do not invent different bar values for the same input.

This changes prices and roots of inputs that used to round; they are
intended value/identity differences, not permissions to update an oracle
blindly. Check sampled actual Sharadar histories and existing equity
fixtures before deciding whether a universal change is affordable. A
previously admitted OHLC violation hidden by rounding is another named
difference. If rule 5's encoded layout does not change, retaining more
precision in its existing bar fields does not itself require a new hash
rule. The quantity-step storage decision below may require one separately.

**Alternative for challenge.** Preserve eight-place import as the default
and require an explicit exact-price declaration. It confines changes to
opted-in inputs, but creates two ways to prepare the same economic prices
and another setting to record, teach and test. Prefer one representation
unless the unchanged-equity evidence makes that cost worthwhile. Reject
increasing the decimal count for everyone or using a magic price scale:
neither removes the size-dependent loss at its new boundary. An adjusted
historical bar must not be forced onto today's venue price tick; quotes,
split-adjusted units and executable order prices have different owners.

## 3. Second choice: one declared step for the existing sizing verbs

**Proposal.** Use a positive finite quantity step per instrument, in the
same economic units as its snapshot and current positions. One snapshot
has one declared simulation venue and a static sizing step per instrument
for this first scope; do not infer a step from asset class, symbol,
decimal digits, a price tick, volume or a vendor label. Undeclared means
the existing whole-unit *sizing default*, disclosed as such. Propose
native typed instrument data as the owner. Prepare the aligned numeric
step vector once and use it in the existing sizing resolver, not in
new per-pulse table reads or hashes.

For weighted targets, floor the desired nonnegative target to its step;
for `add_value`, floor the increment before adding it, as the whole-unit
verb does now. Preserve keep, explicit zero, exit, unavailable-close and
leaver semantics. Do not re-round preserved holdings or try to snap all
raw numeric targets at execution. The step governs what the helper sizes;
it is not a claim that every resulting delta or historical quote is
venue-admissible. A position opened off the lattice can still be closed
exactly by the existing exit path. Retain the existing distinction for a
positive request that rounds to zero, including liquidation versus no new
position; explicitly challenge whether that existing distinction is clear
enough rather than silently treating zero as a hold.

The arithmetic should be conservative: formulate the floor as an integer
step count, pin the exact-boundary and just-below-boundary behavior on
Windows and Ubuntu, and never permit the helper to spend above the same
decision-price sizing cap using an arbitrary epsilon. Bound representable
step counts and define a classed refusal for unsupported precision instead
of quietly producing zero, infinite quantities or a cross-platform drift.
The existing step-1 path remains the exact oracle for unmodified equities.
The response must choose the boundary arithmetic and name its admissible
domain; an apparently equivalent `floor(q / step) * step` is not a complete
specification for decimal grids such as 0.1.

**Identity decision.** A change that affects sizing must change its bound
identity. If the step belongs to the snapshot, bind its full meaningful
precision in the sealed identity, not in the existing rounded numeric
instrument field path or in undocumented metadata. Show that different
admitted steps cannot verify as the same economic input and that run,
candidate/promotion and walk-forward provenance inherit the distinction.
A typed stored field changes store format; if the instrument section's
identity encoding changes, version the hash rule as well. State the exact
version effects at cut; no migration, legacy reader or missing-marker
fallback. If an experiment-owned setting wins instead, prove stable
normalized config identity, durable reopen and same step on workers. A
helper-local argument that can differ between `rebalance` and `adjust` and
is not first-class evidence is not the recommended default.

**Alternative for challenge.** Put a native, identity-bearing step policy
on the experiment rather than on the snapshot. That better models several
simulation venues over shared bars and may avoid a new snapshot field, but
must align, validate, disclose and persist the choice across surfaces.
Choose it if the static snapshot declaration misrepresents the intended
research workflow. Do not implement both homes. The accepted optional
portfolio sizing basis remains a separate cut: its final adjustment and
the bare verbs must share the same rounding owner, not quote different
step policies. A sizing budget is still neither cash nor a promise to fill.

## 4. Explicit non-goals and disclosure

No minimum-notional or partial-fill rule, venue order validation, dynamic
tick schedule, shorting, leverage, stake, borrow, funding, FX conversion,
token event vocabulary, OMS or public adapter. Existing policy still
owns realized affordability at execution prices and existing cost models
still own fees. If minimum quantity/notional turns out necessary for the
private witness, return that fact to the maintainer as a separate policy
decision rather than embedding venue rules in the sizing helper. The
ordinary daily example declares the session calendar and metric context;
it does not infer a 365-day year or change gap and lifetime semantics.

Report which price basis and quantity step were used, any whole-unit
default and a positive allocation rounded to zero using existing evidence
where adequate. Choose the smallest public inspection surface a user can
find before running and confirm after reopening. Do not add a parallel
result store. Source gaps and membership/terminal interpretation belong to
the private adapter. No vendor rows, tokens or download endpoints are
needed as public evidence; no survivorship-bias-free claim.

## 5. Evidence before implementation acceptance

The synthesis should turn the following into bounded, failure-sensitive
witnesses, reusing current oracles where no behavior changes:

1. Import two distinct positive micro-prices into a sealed snapshot. Read
   them back as distinct observations, observe the same values through
   causal reads and execution, and verify exact identity on Windows and
   Ubuntu; cover a raw OHLC violation that rounding could hide. Preserve
   unrelated refusals and volume behavior.
2. One tiny long-only schedule uses ordinary weighted rebalance and
   selective adjust, with a price above the allocation budget for a whole
   unit. Predict the fractional targets, fills, fees, balances and
   kept/zero/exit outcomes before inspecting the result, including one
   decimal step at and just below a boundary and a tiny quantity that
   cannot be represented under the chosen rule.
3. Default whole-unit equity parity plus both relevant clocks; classed
   invalid-step refusal; changed admitted step changes the chosen native
   identity; verified reopen and exactly reproduced fills and ledger through
   run, sweep/promotion and the shared walk-forward execution path. A
   fractional partial sell, full exit and the existing terminal path must
   agree with the canonical lot book, not a second dust tolerance.
4. Private final-core top-100 smoke using ordinary public seams, explicit
   calendar and cost assumptions, no manual target floor or price rescale
   used to hide the original two gaps. Only aggregate outcome and coverage
   leave the private workspace. Report completion and coverage limits;
   price/quantity parity on synthetic cases remains the public oracle.

Do not preregister clocks, select new schema numbers, or write a cut from
this draft. This work should not add scale-growing pulse preparation or
weaken verification. Attribute any material changed Sharadar or dense
behavior before the final lake rebuild and WS3 record.

## 6. What the Type 2 response should attack

Challenge where the step belongs, whether exact import can stay one rule,
and whether the chosen arithmetic is simple enough to be unambiguous. Find
an input with off-grid carry, adjusted share units, a decimal step boundary,
an extreme quotient or a hidden OHLC violation where the proposal would
silently change a trade. Ask if the private proof can stay on the native
snapshot/strategy path without inventing tradability facts. Reject either
mechanism if it widens the work past the two observed capability gaps.

Next: maintainer-approved Type 2 brief and a separate author's response.
No amendment to shipped contracts or acceptance implied.
