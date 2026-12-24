# WS95 independent close review

Role: record, independent workstream review for Cut 53
Status: accepted 2026-12-22
Authority: the maintainer accepted the framing, F1 resolution and PASS under [Briefs](../rfc_cycle.md#briefs)
Reviewer: fresh Codex session `ws95_independent_close`
Mode: Type 1
Verdict: PASS

Codex drafted the brief to check LDG-3390 against the accepted card,
challenge its inputs and test whether the integrated evidence detects a
representative regression. The reviewer examined the uncommitted Cut 53
candidate over 24299fa7 on release/v0.3.0. See the [evidence and commands](../../../dev/feature_parity/evidence/ldg3390/README.md).

## F1. Distinguish the two version records

The article described resolution and refusal but omitted the installed
version at run registration. The [teaching contract](../contracts.md#contract-documentation-indicators)
requires both. During the review the author corrected the
[article](../../../vignettes/ttr-indicators.qmd) and its
[Markdown counterpart](../../../vignettes/ttr-indicators.md). The reviewer
verified the separate labels and the limit on custom claims. The revised
article also rendered against the installed package.

## Independent checks

The reviewer reconciled the 319 changed observations, four count changes
and 17 emitted identities, verified the bounded comparisons, cache groups,
aliases and reported costs, and reproduced both reuse refusals, matching
reuse, old-store refusal and eight sealed WMA and RSI cases across both
clocks. Restoring the previous SMA RSI history class in scratch failed the
restart check. The three changed package R files since WS94 had identical
parse trees. None of the seven production optimization shapes changed.

The verdict covers this review. The installed suite and governance
reconciliation were still running when it was issued. Their results are
recorded separately in [LDG-3390](tickets.yml).

The installed suite passed after review and the governance rerun cleared
all ticket evidence findings. The maintainer closed WS95 and Cut 53.
