# Strategy reproducibility — maintainer decisions

Role: record, RFC stage 6 for WS11 in v0.3.0, retained v0.2.3 packet.
Status: accepted by the maintainer on 2026-12-22.
Authority: the maintainer accepted both recommendations in
[seed v2, Section 5](rfc_strategy_reproducibility_v0_2_3_seed_v2.md#5-two-remaining-product-choices).
These choices bind synthesis. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml)
remains paused at WS85. This record neither changes the public contract
nor authorizes implementation.

## R1. Refuse a visibly stale helper

When a listed helper visibly differs in definition from a live function
of the same name, refuse construction. Identify the helper and advise
rebuilding the list or renaming the intended version. Never silently
substitute the workspace function.

A warning alone is too easy to miss after editing and re-sourcing a
script. The maintainer accepts the extra naming step for intentional
version comparisons. This is a direct conflict check. It cannot establish
transitive freshness, as the [same-text wrapper example](../../../dev/spikes/strategy_reproducibility/response_evidence/helpers.csv)
shows. Do not expand it into a proof of workspace equivalence.

## R2. Refuse direct access to R options

Refuse direct use of `getOption()`, `options()` and `.Options` in strategy
logic. Name the offending reference and direct authors to `params` for
research settings. Disclosure alone would allow an avoidable hidden
input to change a trade under matching hashes.

Indirect dependencies on R options remain the author's responsibility.
Teach explicit settings where they matter. The [formatting and model
examples](../../../dev/spikes/strategy_reproducibility/response_review_findings.md#what-ran)
illustrate this limit. No process-wide option capture is required.
