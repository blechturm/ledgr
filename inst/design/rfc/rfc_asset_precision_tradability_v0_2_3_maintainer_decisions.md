# Maintainer Decisions: Price Precision And Quantity Steps (WS10)

Role: decision record, with the seed author's response disposition.
Status: D1-D4 accepted on 2026-12-11. The
[post-spike resolutions](#post-spike-resolutions-2026-12-11) below
resolve D4's numeric choices for synthesis. No synthesis, cut,
implementation or shipped contract change is accepted by this record.
Inputs: [seed v1](rfc_asset_precision_tradability_v0_2_3_seed.md),
[independent Type 2 response](rfc_asset_precision_tradability_v0_2_3_response.md)
(Claude Fable 5.2, `REVISE_SEED`), and the follow-up walkthrough.
Acceptance: "I accept all four recommendations. please record the decisions
and write seed v2. keep the rounding formula and finest step open until we
have the evidence. no product changes yet."

## Accepted direction

1. **D1 - Remove the fixed eight-decimal fill-price round.** Use the
   resolved execution price after the existing cost transform. Keep the
   ordering and inputs of spread and fee steps, affordability policy and
   accounting ownership. This is not a venue-tick rule. Check the effect
   on equity fill prices, cash and outcomes as well as tiny spot prices.
2. **D2 - Prefer one exact OHLC import rule, subject to the equity
   evidence.** Keep admitted OHLC values in the existing stored-double
   representation without fixed decimal rounding; assess the changed
   values and admissions on equity fixtures and private Sharadar before
   binding it for implementation. Retain the current volume treatment:
   changing it is not part of this acceptance. No parallel opt-in path by
   default; bring back any evidence that would justify one. Keeping the
   exact OHLC now stored under rule 5 is not itself a new hash format.
3. **D3 - One experiment-owned sizing declaration.** A quantity step is
   a simulation assumption, not a fact inferred from an aggregate feed.
   Different experiments can choose different steps against one verified
   snapshot. A declaration enters native execution identity and is shared
   by both weighted sizing helpers. No snapshot column or helper-local
   override. Use the existing whole-unit behavior when undeclared; prove
   the unchanged path and resolve exact encoding/version effects before
   implementation, rather than assuming old stores remain supported.
4. **D4 - Bound the first scope to per-instrument decimal steps.** Whole
   units and powers-of-ten fractions are the intended grid, not arbitrary
   venue lot multiples. Accept neither the formula offered in the Type 2
   response nor a maximum decimal count. Select the rounding procedure,
   supported finest step and safe magnitude/domain only after the numeric
   and native execution evidence. A step that can be recorded but does not
   produce an actionable trade is not supported merely by declaration.

## Response disposition (seed author, stage 4)

| Finding | Disposition in seed v2 |
| --- | --- |
| F1: second price round | Accept; D1 closes the design gap, with detecting execution and equity comparisons due. |
| F2: import paths differ | Accept; trace both adapter lanes and direct seal, and require OHLC-only parity or a named reason for a remaining admission difference. |
| F3: equity identity and volume | Accept the equity/identity concern. Keep volume treatment unchanged under D2; don't claim all bar columns converge. |
| F4-F5: step ownership | Accept experiment ownership under D3. A helper argument in declared params can already be durable, but does not enforce one shared rule. Exact persistence, identity and internal hand-off are not yet decided. |
| F6-F7: arithmetic and limits | Accept the problem, not the prescription. `0.29 * 100` can be `28.999999999999996`; the proposed formula can incorrectly return `0.28`. The current absolute action threshold and large step counts both need evidence. |
| F8: zero and increment diagnostics | Accept the seam as a witness. Do not authorize a blanket change to existing whole-unit diagnostic rows, skip behavior or zero-target semantics. Off-grid exits and sub-threshold residues are separate cases. |
| F9: other venue rules | Accept the deferral. Prove ordinary daily sizing and count affordability refusals; no minimum order policy or venue validation is added here. |
| F10: timing, identity, disclosure | Accept. Require one prepared value source, visible native policy on plan and reopen, separate attribution of intended economic changes, and a final-core identity/rebuild disposition. |

## Post-spike resolutions (2026-12-11)

The maintainer accepted the recommendation after the
[rounding and cash-cap spikes](../../../dev/spikes/ws10-precision/rounding_findings.md).
These decisions close the open choices in [seed v2 Section 4](rfc_asset_precision_tradability_v0_2_3_seed_v2.md#4-decimal-steps-only-formula-and-valid-domain-are-open-d4);
that seed is preserved as the pre-spike proposal.

- Use per-instrument decimal steps through `1e-7`, not a uniform
  fractional default. Refuse out-of-range fractional requests rather than
  clamping; the tested bound is `(2^52 - 2) / 10^d` for the decision
  notional divided by the decision price. Leave the existing whole-unit
  branch untouched, including when a declared step is one unit. Do not
  change the fold's action threshold.
- For fractional weighted sizing, take the largest safe grid quantity
  whose computed decision-price notional fits its allocation. A quotient
  comparison alone does not establish that bound; don't use an epsilon.
- The final maintainer acceptance specifically resolves `add_value`: use
  the represented new target minus the current position to calculate the
  decision-price notional. If necessary use a smaller grid increment. A
  nominal one-step fit may reduce to no add; do not sell or reround a kept
  holding because of that. This is a per-allocation check, not a new
  execution affordability or fee policy.

Next: independent-author synthesis and Type 1 final review. The private
final-core replay remains an implementation acceptance witness; its
adapter and data stay private.
