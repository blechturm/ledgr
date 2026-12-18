# Response: Price Precision And Quantity Steps (WS10)

**Stage:** 3, RFC response (Type 2). **Author:** Claude (Fable 5.2), clean context, independent of the seed author. **Version:** response v1, 2026-12-10.
**Subject:** [seed v1](inst/design/rfc/rfc_asset_precision_tradability_v0_2_3_seed.md) (uncommitted), base `cd056d51`. Links are relative to the repository root.
**Method:** static only. I read the seed, the WS10 direction, the cited contract groups, the rule-5 amendment, the crypto-readiness records, and the public source and tests named below. Nothing was executed, installed, written or committed. Every behavioural statement is a reading of source unless marked unmeasured.
**Brief:** drafted by the coordinating agent, so this response is provisional until the maintainer has reread brief and response together.

## Verdict: REVISE_SEED

The two gaps are real and the seed's limits are right. Three things need a seed v2 rather than absorption at synthesis:

1. Lossless import does not close D2. A second eight-decimal rounding sits on the fill price, so a micro-priced token becomes importable and markable but mis-filled or untradable (F1).
2. The recommended home for the step, typed snapshot data, has the weakest operational meaning and the highest format cost of the three candidates (F4, F5).
3. The seed delegated the floor arithmetic to this response. An exact rule exists, but it brings a domain bound that reaches the private proof (F6, F7).

## Accepted parts

- One price lane with no decimal convention, no magic scale and no core re-quoting. Rule 5 already identifies exact stored doubles, so the price lane needs no new hash rule or store schema (`contract-snapshot-identity-and-verification`; amendment section 2).
- Bounds checked on admitted values, not on rounded ones.
- The step is a sizing declaration, not venue validation. Preserved holdings are not re-rounded, raw targets stay literal, and an exit closes an off-lattice position exactly.
- The non-goals, including no minimum notional in the core (F9 explains why the proof does not need one).
- No backward-compatibility reader, no second fold, no adapter-specific provenance.

## Findings

**F1. The fill price is still rounded to eight decimals. (Blocking for D2.)**
[R/cost-model.R:438](R/cost-model.R#L438) rounds every resolved price, and both run and sweep build the resolver with the default ([R/backtest-runner.R:513](R/backtest-runner.R#L513), [R/sweep.R:1688](R/sweep.R#L1688)). `contract-execution-cost-model` binds this. The seed's "keep the existing fold" therefore keeps the defect.
- Case A: next open `4e-9`. The open passes the positive check at [R/fold-plan.R:139](R/fold-plan.R#L139), the resolver returns `0`, and `bad_price` at line 148 routes the order to rejection code 2, which is `execution_bar_missing` ([R/fold-carrier.R:196](R/fold-carrier.R#L196)). The token is valued at `4e-9` but can be neither bought nor sold, and the reason names a bar that exists.
- Case B: next open `1.4e-8` under zero cost fills at `1e-8`, a 29% discount, while the close marks it near `1.4e-8`. The relative error is up to `5e-9 / price`, so about 0.5% per fill at `1e-6`. This is the same population as the spike's 16,000 imprecise closes.
- Proposed change: decide fill-price precision in this RFC (decision D1). My recommendation is to remove the rounding so the fill price is the exact transformed double.

**F2. The seed's importer description fits one of two routes.**
The fact-free route rounds and then checks bounds ([R/snapshot_adapters.R:123-133](R/snapshot_adapters.R#L123)). The fact-bearing route already checks bounds on raw values, but tests positivity on rounded ones, then rounds ([R/availability-ingest.R:141-145](R/availability-ingest.R#L141), [176-180](R/availability-ingest.R#L176)). Direct seal already stores values as given and validates them unrounded in SQL ([R/snapshots-seal.R:366-380](R/snapshots-seal.R#L366), LR-09).
- Case: `high = 1.000000001`, `close = 1.000000002`. Today the fact-free route admits it as `(1, 1)`, the fact-bearing route refuses it as `ohlc_invalid`, and direct seal refuses it. Under the proposal all three refuse.
- Case: `low = 4e-9` is pinned as refused on both adapter routes ([tests/testthat/test-snapshot-bar-validation.R:81-90](tests/testthat/test-snapshot-bar-validation.R#L81)). The proposal flips it to admitted.
- Proposed change: name three edit sites (both rounding blocks and the rounded positivity test) and the `contract-snapshot-bar-validation` text "positive (after rounding to 8 digits)". Convergence with direct seal then follows from source and needs no separate probe.

**F3. What universal exact import changes for existing equities.**
The following follow from source:
- Every imported value with more than eight decimals changes its stored bits. Its root changes, so `data.snapshot_hash`, `config_hash`, run, session and candidate identities change (`contract-execution-identity`).
- `ledgr_sim_bars()` emits unrounded lognormal prices ([R/sim-bars.R:64-69](R/sim-bars.R#L64)), so nearly every simulated fixture, pin and rendered example moves.
- The importer stops absorbing input noise below `1e-8`. This is pinned today as a property ([test lines 179-188](tests/testthat/test-snapshot-bar-validation.R#L179)). Two pulls of the same vendor series that differ in the last bits will seal to different roots.
- Unless F1 changes, zero-cost fills stop equalling the stored open.
- Volume: the seed leaves `round(volume, 8)` in place, so the adapter and direct-seal routes keep storing different volumes for the same input ([test line 193](tests/testthat/test-snapshot-bar-validation.R#L193)). That contradicts the seed's own "two routes do not invent different bar values". I propose one rule: the importer stores the finite doubles it admitted, volume included.

No separate price declaration is needed. Opt-in exactness would create two roots for one economic input and would not fix F1.

**F4. A snapshot-owned step asserts a fact the private data does not contain.**
- The crypto2 series is a cross-venue aggregate ([closeout](dev/spikes/crypto-readiness/closeout.md), data findings). It has no venue and no lot step, so "one declared simulation venue" would be invented by the adapter. The seed's section 6 asks that this not happen.
- A static step from a present-day venue listing applied to 2020 is an undated fact. Every other execution-affecting fact carries a knowledge time (`contract-snapshot-point-in-time-facts`). `tick_size` and `multiplier` are undated too, but nothing in R consumes them outside the adapters, schema and hash.
- Under `contract-availability-units`, quantities are split-adjusted units. A one-share venue lot is not one adjusted unit before a split, so a snapshot step is not a fact for equities either.
- Cost: a typed column changes the catalogue, so the store schema moves and every store rebuilds. The instrument section rounds numbers to eight decimals ([R/snapshots-hash.R:82](R/snapshots-hash.R#L82)), so binding full precision changes section bytes for every snapshot and needs a new hash rule. Testing a second step means resealing the bars.

**F5. Smaller native mechanisms the seed passed over.**
- Raw targets already carry fractional quantities end to end; the spike proved this. They lose reserve, keep and leaver handling and report `sizing_intent_unavailable`.
- A helper argument fed from `params` is already identity-bearing, durable and worker-stable through strategy source and parameter identity (`contract-strategy-provenance`; `candidate_key` includes strategy inputs). It needs no persistence change and can be swept. Its real hazard is specific: one call with a step and one without. A weighted `adjust` at the whole-unit default on a held `0.015625` floors to zero and sells the whole position ([R/strategy-helpers.R:682-696](R/strategy-helpers.R#L682)), with only a diagnostic row to show it.
- `price_basis` is a precedent for a declared datum that binds through config identity without entering the root ([R/experiment.R:379-381](R/experiment.R#L379)).
- Proposed change: one experiment-owned declaration that the fold places on the context and both verbs read, with no helper argument. Undeclared uses today's `floor()` branch verbatim and is omitted from the config payload, following the omitted-default precedent in `contract-execution-identity`, so existing identities and stores do not move. Identity consumers when declared are `config_hash`, then run, sweep candidate, and walk-forward `experiment_hash` and `session_id`. Refusals: an invalid or unknown-instrument declaration refuses at `ledgr_experiment()`, and a malformed context value refuses in the helper as `ledgr_invalid_strategy_helper`.
- Not traced: where the config is persisted, and the pulse-context builder. A new context field is a Context Contract change and touches the lean core.

**F6. `floor(q / step) * step` fails both ways; here is an exact rule.**
- Counterexample: equity 300, weight 1, close 1000, step 0.1. `q = 0.3`. `0.3 / 0.1` evaluates to `2.9999999999999996`, so the floor is 2 and the target is 0.2, a one-third shortfall at an exactly affordable boundary. Nudging the quotient up gives `3 * 0.1 = 0.30000000000000004`, which exceeds `q` and the cap.
- Proposed rule: declare `d`, an integer count of quantity decimal places, with `n = 10^d`.
  1. `d = 0` runs the current `floor(q)` code unchanged.
  2. Otherwise `k = floor(q * n)`, `t = k / n`, and if `t > q` then `t = (k - 1) / n`.
- Why it is exact: `n` and `k` are exact integers, so each step is one IEEE binary64 operation with no libm call. `k / n` is the nearest double to the decimal `k / 10^d`. One correction always suffices, because a rounded product of at least `k` implies `q > (k - 1) / n`.
- Properties to pin: `t <= q` always; a lattice double maps to itself (`0.3` stays `0.3`); its predecessor maps one step down.
- `add_value` applies the rule to the increment and then adds the held quantity, as now.
- Remaining slack: `q * price` can exceed the budget by one ulp. That is a property of today's unfloored quotient, not of the step.

**F7. The rule's domain is bounded on both sides by existing code.**
- Lower bound: the fold acts only on `abs(target - position) > sqrt(.Machine$double.eps)`, about `1.49e-8` units, absolute ([R/fold-loop.R:199](R/fold-loop.R#L199), [508](R/fold-loop.R#L508)). A one-step change at `d = 8` is planned by the helper, recorded in sizing evidence and never traded. So `d <= 7` unless that tolerance changes. The same line means a held residue at or below the tolerance cannot be sold by a zero target. Helper sizing with `d <= 7` cannot create one; raw targets and openings can.
- Upper bound: `k` must stay below `2^53`. A 1,000 allocation at `1e-9` is `1e12` tokens, and with `d = 7` the product is `1e19`. Above the bound the lattice is not representable, so I propose a classed refusal rather than a silent zero or an unfloored value.
- Consequence: one scalar `d` cannot serve both a `1e-9` token and a 64,000 coin in a small account. `d = 2` makes the smallest coin position worth 640. The proof needs per-instrument `d`, or a larger account, or unfloored sizing (decision D4).

**F8. Zero, held and added positions.**
- Exact zero weight, exit and sold leavers set target 0 and close exactly, off-lattice or not. This is sound.
- A positive weighted request that floors to zero on a held position liquidates it. That follows from "target is the desired total" and I would keep it. The hazard is the undeclared default meeting a fractional book, which F5's single declaration removes for helper-built books. It remains for fractional openings or raw-target positions run through an undeclared experiment.
- Existing seam: for `add_value` on a held position, an increment that floors to zero is recorded as plain `sizing_rounded`, because the test compares the total target to zero ([R/strategy-helpers.R:713](R/strategy-helpers.R#L713)). Fractional books will hit this routinely. Proposed change: test the floored increment and report `sizing_rounded_to_zero_addition`. This changes existing equity diagnostic rows and the rounded-to-zero count.

**F9. Minimum quantity, minimum notional and tick enforcement are not needed by the proof.**
- The equal-weight arm ran without a dust rule. The minimum-variance arm needed `min_notional = 1` because the solver emits near-zero weights ([survivorship findings](dev/spikes/crypto-readiness/survivorship_findings.md), lines 100-107). The strategy can zero those weights in ordinary R before the helper.
- A fine step does not replace that for micro-priced tokens. A weight of `1e-12` on 100,000 at price `1e-6` is 0.1 token, which survives any `d >= 1`.
- Nothing in R consumes `tick_size` for execution, and the proof has no order prices to validate.
- Affordability interaction, not a policy takeover: whole-unit floors leave about half a unit of cash per name, and fine steps leave almost none. At `invest_fraction = 1`, an adverse open plus fees makes the last cash-consuming fills in stable-ID order reject whole as `insufficient_cash` (`contract-availability-affordability`). The proof should state its cushion (the spike used 0.95) and report the rejection count.

**F10. Timing, identity and disclosure the seed understates.**
- D1 changes cost-resolver arithmetic and F5 adds a context field. Both are execution-sensitive, so the macro-plan rule applies: wait for the WS16 switch, or rebase and reprove the lean core ([macro plan, WS10](inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws10-economics-c11-c12a-u2-x2-design-and-implementation)).
- The importer change should land before the final lake rebuild so there is one rebuild. The seed mentions attribution but not ordering.
- No no-lookahead violation arises from a step declared before the run. F4's undated snapshot step is the only timing concern.
- Disclosure: put the step in the experiment plan, print and reopened run. A per-row step column in sizing evidence would change the diagnostic codec that the store fingerprint binds, and is not needed.

## Evidence: proportion and status

**Executed historically (v0.2.2 at `c6374bb2`):** fractional raw targets through fills, lots, results and reopen; a seven-day calendar; D1 to D3 observed. That run used re-quoted prices, inline unfloored arithmetic and a strategy dust rule. It did not run micro-prices through the fold, fractional output from the weighted verbs, or the current core.

**Established statically here:** F1's two cases, F2's route asymmetry, F3's list, the missing execution consumer for `tick_size`, F6's arithmetic, and F7's two bounds.

**Not run:** [probe.R](dev/spikes/ws10-precision/probe.R). As written it would not detect F1, and its `64000.003` does not exercise more than eight decimals.

Smallest detecting tests:
1. Import: invert the existing test at [line 168](tests/testthat/test-snapshot-bar-validation.R#L168). Adapter and direct seal store identical bits and the same root for one input, volume included; `4e-9` is admitted; F2's hidden violation refuses on all three routes.
2. Fill: a zero-cost fill at open `1.4e-8` has exactly that price, and cash moves by exactly quantity times open.
3. Arithmetic: a pure table test of F6 on both CI platforms covering `L_k`, its predecessor and successor, a correction-triggering input, the `2^53` refusal, and `d = 0` equal to `floor()` on random inputs.
4. Identity: undeclared reproduces a pinned baseline `config_hash`; a changed `d` changes it; reopen, sweep promotion and walk-forward carry it.
5. One-step actionability at the smallest admitted step, plus a fractional partial sell, full exit and terminal path that agree with the lot book.

The seed's item 4 (private smoke, aggregates only) is proportionate. Add counts of `insufficient_cash` rejections and rounded-to-zero instructions to it.

Pre-acceptance probes, both possible on the current build with no product change:
- Direct-seal a bar-native snapshot with opens of `4e-9` and `1.4e-8` and run one raw target. This observes F1.
- From the private workspace, export counts only: bars where rounding changes the value, rows that violate bounds raw but pass rounded, and pairs where `q * 10^d` reaches `2^53` for candidate `d`.

## Maintainer decisions

**D1. Fill-price precision.**
- Options: (a) keep eight decimals; (b) remove the rounding; (c) keep it and declare sub-`1e-4` prices out of scope.
- Recommendation: (b).
- What changes: (a) leaves D2 open at execution. (b) amends `contract-execution-cost-model`, moves every spread-adjusted fill in its last bits, and is execution-sensitive under the WS16 rule. (c) means the private proof keeps re-quoting and the exact import buys little.

**D2. Universal exact import, or opt-in.**
- Options: (a) one rule for every import; (b) eight decimals by default with an exact-price declaration.
- Recommendation: (a), subject to the equity counts above.
- What changes: (a) re-roots every import with more than eight decimals, including simulated fixtures, and gives up sub-`1e-8` noise absorption. (b) confines the change but keeps two roots for one input and a setting to teach.

**D3. Where the step lives.**
- Options: (a) typed snapshot column; (b) experiment-owned declaration read from the context; (c) helper argument.
- Recommendation: (b).
- What changes: (a) needs a store schema move, a new hash rule and a lake rebuild, and asserts an undated fact. (b) adds a config identity input and a context field, with no stored-format change if omitted by default (to confirm at cut). (c) needs no persistence and can be swept, but allows split declarations and has no first-class disclosure.

**D4. Shape of the step.**
- Options: (a) integer decimal places `0..7`, scalar or named per instrument, with F6's rule and the `2^53` refusal; (b) any positive double step; (c) whole units or unfloored only.
- Recommendation: (a).
- What changes: (a) excludes lots such as 0.25 and can fail a run on an extreme quotient. (b) has no exact, platform-independent rule that I can state. (c) is the smallest and is what the spike ran, but passes ulp-level noise into every fill and gives the sizing-basis cut no step to share.

## Mechanical seed patches

- Section 1: describe both importer routes (F2); note that direct seal is already exact.
- Section 2: add the fill-price site and the rounded positivity test; state the volume rule; name the tests whose expectations invert.
- Section 3: replace "sizing resolver" with the actual seam, a public helper that reads only the context; state the `add_value` diagnostic seam (F8).
- Section 5: add the two current-build probes; repair `probe.R` to cover F1 and more than eight decimals.

## Unmeasured questions

- Whether R's `round(-0, 8)` normalizes signed zero today. Rule 5 distinguishes `-0` volume once rounding is removed, so I suggest the importer canonicalize volume zero.
- Whether CSV and frame imports of the same long decimal store identical bits on Windows and Ubuntu, since the last bit becomes identity.
- Whether the private lake builds through the frame importer or direct seal, which sets how much of F3 reaches it.
- How many whole-unit share counts flip on real equity histories.
- The smallest `d` assignment and account size for which the private run has no `2^53` refusal and acceptable coverage.
- Whether identity rule 6 can admit an omitted-default field without a rule bump.

## Next step

Stage 4: the maintainer rereads the brief with this response and disposes D1 to D4. If F1 and F5 stand, the seed author writes seed v2. The two current-build probes can run once Cut 39 releases the host and should precede synthesis. This response binds nothing and marks no decision accepted.
