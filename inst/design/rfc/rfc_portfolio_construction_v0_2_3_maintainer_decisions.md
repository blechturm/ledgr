# Maintainer decisions: optional sizing basis (WS10 / U2)

Status: M1-M3 accepted by the maintainer on 2026-12-06, in response to
the recommendations in the
[stage 4 response review](rfc_portfolio_construction_v0_2_3_response_review.md):
"okay, I accept all three recommendations." The maintainer directed that
seed v2 stay scoped to the optional sizing basis, with no product changes.

These are decisions for the RFC, not implementation authorization. They
resolve the choices raised in the
[Type 2 response](rfc_portfolio_construction_v0_2_3_response.md#5-maintainer-choices-actual-decisions-not-design)
as corrected by the response review. They do not accept public spellings,
a synthesis or a cut.

| Choice | Accepted direction | Rejected alternative and reason |
|---|---|---|
| **M1. Existing direct adjust on zero capital** | Leave the existing `ledgr_target_adjust()` path without a basis unchanged. This includes zero remaining equity combined with `add_value`, valid zero investment fractions, and explicit exits or zero targets. | Do not give the bare verb a new refusal or implicit hold. The probe sold a held name and used those proceeds for an explicitly requested addition; a general guard would also change legitimate transfers or cash-out behavior. Route a distinct demonstrated native defect separately. |
| **M2. Zero effective budget on the new basis** | After applying the investment fraction, a valid zero budget is readable as `budget = 0` and `current_weights = NULL`. Consuming that basis with any positive weight refuses the whole sizing request before it produces targets or sizing records. Explicit zero weights and declared exits retain their existing meaning. | Do not refuse valid zero at preparation, invent zero current weights, silently hold, silently sell, or partially apply a mixed positive/zero request. Missing or invalid valuation is not a known zero. |
| **M3. Instrument input** | Accept explicit character IDs and intact native ledgr history matrices. Read the latter's admitted IDs through ledgr's existing history consistency checks, then validate them on the current context. Refuse plain or inconsistent matrices. | Do not require manual extraction of the history columns in the normal estimator path, nor trust an arbitrary matrix or class label. Relabeling can preserve the class while breaking recorded identity. No numeric history scan, copy or refetch to obtain names. |

[Seed v2](rfc_portfolio_construction_v0_2_3_seed_v2.md) incorporates these
decisions and the stage 4 dispositions. The existing target verbs, execution
policy, scheduling, sleeves and learned-policy routes are not reopened.
