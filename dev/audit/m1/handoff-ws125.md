# WS125 · Cut 63 handoff

Role: record
Status: draft
Authority: Technical evidence under the [accepted proposal and review](handoff-63.md).
Provisional pending maintainer acceptance of the agent-drafted brief
and independent response together. Only the lead integrates.

## LDG-3447 · direct review extraction

Registered at a4813f38 and brought through integrated Cut 67 at
dc0d9b4a. Review position addresses every completed member in ranked
order, including candidates outside the preview. Require an explicit
position or a unique exact ID, even for one member. No failed-diagnostic
shortcut through a review. All ranked evidence passes the ordinary
check once. Keep the existing independent promotion check.

R/sweep.R and R/sweep-review.R, generic and review help, S3 registration,
contracts and three topics. Preserve the Cut 66 print order and Cut 67
lookup. No change to calculation, economic execution, stored representation,
ranking, identity, RNG policy or comparison population. The preview
comparison uses only displayed rows. Counts, integer ranks and issue
overlap use the supplied columns, with ordering of warned keys to retain
repeated members. No whole-view copy for validation, extra SQL, strategy
calls or reranking. No benchmark claim.

## Independent Type 1

Agent-drafted brief. Does the implementation preserve the accepted
selection, eligibility and provenance guarantees? Are its inputs and
evidence sufficient and correct for supported workflows? Return
NEEDS_TYPE_2 for a design decision.

**REVISE**, review125 on 8751c4232. A plain base join retaining a warning
list via I() succeeded through explicit ranked extraction and promotion
but refused both direct selectors. A class test rejected a valid list.
The reviewer confirmed the three input forms, warned DONE outside the
preview, exact candidates and audits, original-grid conflict and one
ranking evaluation per review.

**Correction 1.** Reproduced the refused position and ID against the
installed initial build. Check list type, no dimensions and aligned
length while preserving warning membership checks. Add the joined
warning control and a malformed dimensional counterexample. Both
selectors on the joined input now agree with ranked extraction and
yield the same compact promotion audit.

**Provisional Type 1 PASS after correction** at ea8bb6e667160ad3052e58ed4b0484ef82765590.
review125 reran the original base join with actual warnings. Exact
position and ID candidates and promotion audits, preserved original-grid
conflict, repeated IDs selectable by position. Malformed warning columns,
mismatched issues, stale scores and hidden incomplete evidence refused.
No open technical finding. Independent qualification check pending.

## Reproduction

Windows R 4.6.1 x64. Installed candidate first on R_LIBS. Source
[common.R](common.R) and run verify() in fresh processes with
LEDGR_INTERNAL_DEBUG set before package load. Disposable resources in
E:/ledgr-tmp/M1-WS125. The original installed integration failed
both new direct extraction cases. Run testthat::test_file on the
candidate-evidence, fills-and-sweep-restoration and
selection-status-and-eligibility topics with debug on.

For production, debug off, repeat [review.R](../../spikes/performance_admissibility/review.R)
adding tibble::new_tibble(lapply(sw, identity), nrow = nrow(sw)) to the
source list. Compare explicit position 2 and its ID on each review
against extraction on its ranked table. Repeat the first promotion via
direct review ID. Assert exact candidate and audit equality, refusal of
a missing selector and of the top table, one key call per review, and
ledgr_selection_conflict on retry from the original grid. Passed on all
three sources. Explicit choice of the undefined cash benchmark remains
valid. Selection position is no assertion of a statistical winner.
Repeat after WS126/127 and preserve WS12 teaching.

The installed corrected build fixed-lib matched the source via verify().
Debug topics passed 541, 137 and 227 expectations respectively, 905 total
with zero failures, errors, warnings or skips. Local logs correction-red,
correction-topics-red, correction-green, correction-topics-green and
Q6-fixed, plus Q6.R. The earlier baseline failures were observed by
the implementer. The correction's failed witness is separately retained.
Lead owns full suite, debug comparison, both package checks and final
combined pin. No qualification or acceptance claim.
