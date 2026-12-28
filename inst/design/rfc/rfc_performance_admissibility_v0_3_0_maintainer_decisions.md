# Performance admissibility and candidate eligibility · maintainer decisions

Role: record
Status: accepted
Authority: Maintainer, Stage 6, 2026-12-28. Product decisions for synthesis
against [8aa6075c](https://github.com/blechturm/ledgr/tree/8aa6075c58bce4eb17fe3d959626d285231506fe).
The maintainer accepted the [Stage 4 dispositions](rfc_performance_admissibility_v0_3_0_response_review.md)
and [revised seed](rfc_performance_admissibility_v0_3_0_seed_v2.md) as the
basis for independent synthesis. Q1–Q6 are decided following the
additional [Q6 challenge](rfc_performance_admissibility_v0_3_0_q6_response.md). No shipped change, implementation or allocation.

## Q1 · Preserve admission evidence

Losing evidence must never increase eligibility. Require the existing typed
completion block, evaluation status and applicable error evidence for members
of the ordered selection view. Check independently at extraction and promotion,
including repeats. Refuse missing required, ambiguous, malformed or contradictory
evidence before registration, economic execution or audit mutation. Preserve
parameter, identity, provenance and draw-coordinate protections. Neither a
score, label, class nor successful target execution establishes eligibility.
Keep explicit failed-candidate diagnosis and sufficient detached, filtered
and reordered views. Reuse validation without additional full traversals,
unnecessary copying or new store dependencies. Provide an ergonomic selection
workflow, as specified in Q6.

## Q2 · Investigative execution

Restrict ordinary promotion to completed evaluations for v0.3.0. Preserve
inspection and independent direct attempts for stops, pre-stop exposure,
unsupported terminal events, changed policies, strategy failures and
walk-forward evaluations where supported by actual evidence. Explain manual
reconstruction, absent automatic lineage, execution and scoring windows,
opening state, historical features, effective assumptions, execution seed and
strategy dependencies. Do not promise exact replay without those inputs.

Refer a bounded provenance-linked design spike to v0.3.1 at routing. Distinguish
exact reproduction, diagnostic re-execution and deliberately changed assumptions.
No public operation, name or implementation is approved by that referral.

## Q3 · Performance admissibility

Supersede [Cut 11, LDG-3202](../ledgr_v0_2_3_spec_packet/tickets.yml#L16397-L16427)
parity only where it retained partial annualized volatility and Sharpe.
Extend the [committed rule, LDG-3003](../ledgr_v0_2_2_spec_packet/tickets.yml#L1780-L1789).
Withhold annualized return, annualized volatility and
Sharpe uniformly on explicitly false performance completeness for committed,
sweep, training and held-out results. Preserve registered metric rows, existing
formulas and actual achieved facts where defined, including final equity, total
return, maximum drawdown, closed trades, win rate, average trade, exposure with
its denominator, retained equity and returns. Share the projection policy.
Consider scoring error before suppression. Distinguish zero, undefined,
withheld, failed scoring, unknown and absent evaluation. No second public
metric family or mandatory training path retention. Explain information loss
before retention choices in WS12.

## Q4a · Wide returns and equity

Refuse ambiguous mixed default requests, name excluded IDs and explain how
to request an eligible population or use qualified long histories. Keep
completed-panel safeguards, legitimate ragged completed series and distinctions
between missing observations and unavailable retention. No silent exclusions.

## Q4b · Closed trades

Default to completed candidates with explicit exclusion disclosure. Allow
explicit named investigative access to incomplete trades. Validate ownership
and qualify every trade by status. Distinguish zero trades and unavailable
retention. Reject the response's mixed default because pooled analyses might
ignore an added status column.

## Q5 · Durable meaning

Coordinate one current-format transition after Cut 58 integration. Decide
the concrete version against the integrated representation and readers.
Apply the [pre-CRAN policy](../rfc_cycle.md#pre-cran-compatibility-policy).
No migration, retrospective masking, reinterpretation, backfill or inference
from a target. Preserve compact promotion audits and retry conflicts.
Verify snapshot roots, configurations, economic results, candidate and session
identities, metric contexts, parameter fingerprints and draws, return-panel
hashes, membership, order and promotion equality. Cover seeded and unseeded
execution, saved, reopened and copied stores. Do not assume identity neutrality.

## Q6 · Explicit candidate extraction from a sweep review

The maintainer accepted the [focused response disposition](rfc_performance_admissibility_v0_3_0_q6_response_review.md)
at 969de7cb for v0.3.0. Make this separately verifiable after Q1. Preserving
the researcher's comparison population and selection provenance through an
ordinary public workflow justifies inclusion under the scope freeze. Protect
the [demonstrated retry conflict](../../../dev/spikes/performance_admissibility/review.R).

Use the existing ledgr_candidate() S3 generic. Require an explicit position
in the full ranked population or a unique candidate ID, even for one row.
The preview limit n affects only display. A completed eligible benchmark may
be selected explicitly with an undefined metric. Refuse missing selectors,
empty populations, invalid or ambiguous choices, contradictory evidence and
inconsistent preview fields. Apply Q1 in full. Preserve exact candidate and
promotion-audit equivalence to explicit extraction from the ranked table.
Never reevaluate ranking expressions or derive authority from display fields.
Keep ordinary table and diagnostic extraction, business-objective filtering
and walk-forward semantics. No new ranking engine, persistent representation,
automatic optimization or additional execution path.

WS12 must teach the direct workflow, displayed versus selectable populations
and review position versus statistical eligibility. No implementation is
authorized by this decision.

## Scope and dependencies

Keep admission independently repairable. Separate performance, persistence and
inspection from exports. Verify review extraction separately after Q1. Preserve Cut 58 parity and the separate safe-retry then reopening
sequence. Reconcile integrated inspection and research evidence before any cut.

WS12 must teach review and selection, rank versus a valid winner, retaining
evidence under filtering and arrangement, narrow projections alongside the
source, withheld versus undefined statistics, investigation and its limits,
partial histories and trades, retention before execution and promotion versus
independent investigation. Apply [R2](rfc_documentation_roles_v0_2_3_synthesis.md)
and [inspection decisions](rfc_inspection_reporting_api_v0_2_3_synthesis.md).
Keep integrated verification separate. No WS12 edits or Stage 9 routing here.
