# M1 reservations and WS11b handoff

The maintainer accepted [M1 integration](integration.md) at `346216d7`
on 2026-12-28 and reserved the following range for M1. These reservations
do not register work. Only [tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
sequences approved cuts. No schema number is reserved.

| Cut | Owner | Tickets | Dependency |
|---|---|---|---|
| 61 | WS122 | LDG-3443 | Safe retry first. Independent close before WS123. |
| 61 | WS123 | LDG-3444 | Verify incomplete reopening after WS122. |
| 62 | WS124 | LDG-3445–3446 | Q1 admission, parallel with WS122 after approvals. Independent of withholding and calendar repair. |
| 63 | WS125 | LDG-3447 | Q6 review extraction after WS124, separate review. |
| 64 | WS126 | LDG-3448–3449 | Q3/Q5 one coordinated format transition. Preserve Cut 58 scoring-error precedence. |
| 65 | WS127 | LDG-3450–3451 | Q4 export consistency after Q1. Coordinate retention readers with WS126. Separate review. |

## Coordination

WS11b can continue the [six public workflow checks](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws11b-public-workflows)
at Cut 58 `e062efe0`. Keep Cuts 61–65, WS122–127 and LDG-3443–3451 clear.
Keep WS11b findings and any separate reservations with that planner.
M1 will serialize its own register, decisions and pipeline edits on a single
planning base after approvals. Check both branch tips before writing.
Preserve the release planner's macro plan and WS12 handoff (local `4bbd890d`).
Coordinate contract, help and shared test edits before the parallel tracks
touch them. Neither proposal edits those surfaces.

## Reconcile on delivery, before product freeze

- Follow a held-out test through verified session and fold keys. Separate
  reopening from extraction. An open refusal must preserve the prior study.
  Until repaired never retry affected original studies. Use disposable copies.
- Cut 58 predates the [research repairs](research/direct_verification.md).
  Recheck ordered identities and row and direct diagnostic provenance on
  integrated evidence. Keep plotting columns separate from the complete
  ordered evidence needed for selection. Q1 narrows the admissible projection.
  Missing authority must never improve eligibility. Valid detached, filtered
  and reordered views remain usable.
- Until Q6 is delivered, use explicit extraction from the intact ranked
  table. Later verify `ledgr_candidate(review, which)` by position and unique
  ID. Preview size does not limit selection. An ordinal is no performance
  guarantee. Transferring an ID back to the original sweep can change the
  audited population and cause a protected conflict.
- Recheck incomplete rates, failed scoring and absent tests separately.
  Recheck mixed wide refusals, named stopped trades and owner status on
  returned trades. Teach investigative direct runs separately from promotion.
  No new reader or linked reproduction capability follows from this handoff.

Pass working examples and limitations to [WS12](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-public-workflows).
Keep WS13 downstream, WS3/WS9a [referrals](followup/referrals.md) intact and
the linked investigation design spike in v0.3.1.
