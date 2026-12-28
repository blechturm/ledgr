# M1 reservations and WS11b handoff

The maintainer accepted [M1 integration](integration.md) at `346216d7`
on 2026-12-28. Cuts 61 and 62 are registered on the M1 planning branch.
Cuts 63–65 remain reserved. Only [tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
sequences approved cuts. No schema number is reserved.

| Cut | Owner | Tickets | Dependency |
|---|---|---|---|
| 61 | WS122 | LDG-3443 | Safe retry first. Independent close before WS123. |
| 61 | WS123 | LDG-3444 | Verify incomplete reopening after WS122. |
| 62 | WS124 | LDG-3445–3446 | Q1 admission, parallel with WS122 after approvals. Independent of withholding and calendar repair. |
| 63 | WS125 | LDG-3447 | Q6 review extraction after WS124, separate review. |
| 64 | WS126 | LDG-3448–3449 | Q3/Q5 one coordinated format transition. Preserve Cut 58 scoring-error precedence. |
| 65 | WS127 | LDG-3450–3451 | Q4 export consistency after Q1. Coordinate retention readers with WS126. Separate review. |

## Coordination after WS11b acceptance

The maintainer accepted the [WS11b proposal](https://github.com/blechturm/ledgr/blob/84b542eccd413b1928122599bfdfbd9a6de80276/dev/audit/ws11b/implementation_proposal.md).
M1 keeps the following proposed ranges clear. WS11b owns the final
collision check and registration. The 2026-12-28 check against fetched
refs and local worktrees found no competing entries in the packet's cut,
workstream or ticket sections. Release tip `4168ab82`, M1 register
`4d2089b1`. Recheck both planners' tips immediately before registration.
Preserve revision 66 and the WS12 handoff.

| Proposed cut | Owner | Tickets | Scope and dependency |
|---|---|---|---|
| 66 | WS128 | LDG-3452–3453 | P3 history frames and P2 sweep presentation. Coordinate P2 with Cut 62. |
| 67 | WS129 | LDG-3454 | P1 snapshot-scoped promotion reader after integrated Cut 62. |
| 68 | WS130 | LDG-3455 | P5 fold-aligned tests and stored sequence verification after integrated Cut 61, including WS123. |

P4 stays with WS12. Respect the accepted C10 core and companion boundary.
No new M1 interface, format decision or change to the freeze follows.

### Shared surfaces

- **P2.** WS11b owns print preference in R/display-text.R and print calls
  in R/sweep.R and R/sweep-review.R. Cut 62 owns admission and the full
  ranked population. Reconcile test-candidate-evidence.R and
  test-selection-status-and-eligibility.R by hunk. Keep the genuine terminal
  fields in display fixtures. At 80 and 120 columns verify preview-only
  variation, clipped ties and missing settings. Verify unchanged returned
  rows, order and audit. P3 has no M1 dependency.
- **P1.** WS11b owns the by-ID lookup in R/promotion-context.R. Cut 62
  owns the compact member encoding and promotion admission. Keep the
  unknown and foreign-snapshot refusal distinct from a known run with no
  audit. Repeat direct, promoted, failed audit write, damaged and orphaned
  cases in test-promotion-commit-and-audit.R. Check exact retry equality
  after Cut 63 with the same full ranked population, including conflicts
  when that population changes.
- **P5.** Reconcile R/walk-forward.R, R/walk-forward-inspection.R and
  test-walk-forward-fold-lifecycle.R with both M1 branches. Preserve the
  compact acquired-handle list for unwind. Align only the exposed list to
  the verified recorded fold prefix. Check named and positional access,
  skipped and failed folds, no tests, previous selection, scoring failure,
  live handles versus reopened IDs, copied stores and planted sequence gaps.
  Close owned handles only. Check the M1 retry, later-fold and schema 136
  scripts for assumptions about empty slots. Preserve original refusals,
  publication including native grid, rollback, binding and verified carry.

### Revalidation after Cuts 64 and 65

Repeat affected shared witnesses after each integration on disposable
current-format stores. After the format transition also prove old-store
refusal. Keep the schema 136 retry comparison within schema 136 and create
new same-format pairs for subsequent retry checks. Compare keys, timestamps,
compact bindings and zero repeated economic executions. Recheck scoring
errors before withholding, absent tests, ID and retained-status agreement,
mixed wide refusal, explicit eligible exports and qualified partial trades.
Follow the [WS11b inventory](https://github.com/blechturm/ledgr/blob/84b542eccd413b1928122599bfdfbd9a6de80276/dev/audit/ws11b/m1_revalidation.md)
for the six final workflow checks and export inventory before WS12 teaching.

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

## Historical proposal review follow-up · 2026-12-28

Local WS11b baseline `fa94c380` (`dev/audit/ws11b/baseline.md`)
acknowledges the reservation at release `4bbd890d`, the same Cut 58 product.
The cut reviews were subsequently accepted. Apply these checks when reconciling
integrated workflows. No change to WS11b's current baseline or scope.

- [Cut 61 review](https://github.com/blechturm/ledgr/blob/f9aa2f1e/dev/audit/m1/cut61-review.md)
  shows why a later refusal requires comparison of the entire study,
  including the grid and earlier scores, even when the right error reaches
  the caller.
- [Cut 62 review and witnesses](https://github.com/blechturm/ledgr/blob/fc668128/dev/audit/m1/cut62-review.md)
  cover equal walk-forward promotion retries and stable-region filtering.
  A selected test must carry error evidence while its verified compact audit
  remains unchanged. Check extraction from reopened studies and retry.
  In stable-region evaluation, excluding a failed or stopped middle level
  can currently make distant points appear adjacent. Expect an informative
  classed refusal for such gaps. Edge exclusions can leave a valid contiguous
  rectangle. Keep unrelated criteria usable. An eligibility flag grants
  neither selection nor promotion.
