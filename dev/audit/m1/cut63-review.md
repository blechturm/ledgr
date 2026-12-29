# Cut 63 · independent proposal review

Role: record
Status: draft
Authority: Provisional pending maintainer acceptance of the agent-drafted
brief and responses together. [Proposal](cut63.md) first reviewed at
5fbfa701 on integration 65ac3a8d. No registration or production change.

Agent-drafted brief. Type 1 — Does the cut cover the accepted direction,
and are its inputs and evidence sufficient for the supported workflows?
Then Type 2 — Are the grouping, dependencies and independent review points
appropriate? Challenge the proposal independently and cite concrete
evidence. The appropriate next step is open.

## Independent response · cut63_verify

**Type 1 PASS for coverage with one fixture correction.** LDG-3447 owns
[Q6 and its Section 8 witnesses](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#3-choose-within-the-review-q6).
With tibble 3.3.1, as_tibble left strategy, snapshot and risk attributes
on the view despite NULL candidate sweep_meta. The reviewer reran the
[public witness](../../spikes/performance_admissibility/review.R) with a
fresh tibble built from the columns. Only names, row.names and class
remained. Both selectors gave identical candidates and equal repeat
audits. Retrying from the grid still raised ledgr_selection_conflict.

- A joined table with rows 1, 1, 2 sorted by -candidate_row, one displayed,
  and a warning on row 1 had three completed members. Both copies of row
  1 appeared in issues. Position 2 extracted and promoted, its ID refused
  as ambiguous. Preserve the [row-based issue mask](../../../R/sweep-review.R#L313-L326).
- [Ordinary resolution](../../../R/sweep.R#L1056-L1074) selected from a
  matrix containing 2. Passing 1e15 raised a coercion warning and
  simpleError. Guard review scalar shape and range before coercion.

**Type 2 PASS.** Keep one ticket and one independent Type 1 close before
downstream evidence freezes. WS124 is closed. Reuse its eligibility result
without a second pass. Keep the Cut 66/67 reconciliation and WS126/127
rechecks. Neither WS123 nor a format change is a prerequisite.

## Disposition

Accept the fixture correction and both verification clarifications.
Author reran the installed witness with both conversions, confirming
the attribute distinction and equal audits. Record the stronger control
in the proposal. No ordinary selector changes or new eligibility rules.
Independent workstream close and full qualification follow approved
implementation.
