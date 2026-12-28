# WS124 · Type 1 close review

Role: record
Status: draft
Authority: Provisional pending maintainer acceptance of the agent-drafted
brief and both responses. [Cut 62](tickets.yml), [accepted scope](cut_review_62.md),
[installed verification](../../../dev/audit/m1/research/admission-verification.md).

**Agent-drafted brief.** Does WS124 enforce the accepted admission and
population rules while preserving legitimate workflows, original lattice
semantics and promotion equality? Are the inputs and evidence sufficient
and correct? Report material findings with references and return
NEEDS_TYPE_2 for a design decision.

## Independent review124 · 4d2089b1..e20f75cf · REVISE

1. Under [return-panel evidence](../contracts.md#contract-result-return-panels),
   swapping the two IDs on the reopened mixed sweep in
   [admission.R](../../../dev/audit/m1/research/admission.R) admitted four
   INCOMPLETE returns, January 2–5, as a complete panel. The positive
   trajectory criterion passed. Missing status also defaulted to DONE.
   Checking only summary membership cannot establish the retained outcome.
2. Under [candidate evidence](../contracts.md#contract-promotion-candidate-evidence),
   changing both last-execution copies in a non-carry test to a year after
   its requested end still allowed repeat promotion. A singleton test and
   valid keys alone cannot prove a late fill.

Original controls passed in installed debug mode, including both schema 136
retries with no new execution. A shuffled nonflat 4 by 4 irregular numeric
and ordered grid trimmed to 3 by 3 had identical support and metadata to
the eligible rectangle, in both directions, with tolerance 63. Interior axis
loss, a hole, collapse, singleton and no survivors refused.

## Correction and focused review · e20f75cf..cadc53e8

**Agent-drafted Type 1 brief.** Do the corrections resolve the two findings
without breaking valid research workflows?

- `ef565b02` verifies any boundary fill against the linked test configuration.
  Only that verified time may exceed the close at admission. This is
  in-memory evidence outside the durable audit. No added read on promotion.
- `cadc53e8` checks retained status and available owner coordinates before
  projecting panel columns or removing the first row. Keep exploratory
  access to qualified partial returns.

**Independent review124 technical PASS.** Both findings resolved.
Twelve refusals (ID swap, missing status, first-row contradiction and
original-row swap through default panel, singleton and trajectory filter)
raised ledgr_invalid_sweep_panel_input. Reordered, subset and independent
panel hashes agreed. Genuine carried fills extracted, promoted, reopened
and repeated on both clocks with unchanged audit. Arbitrary late fills
refused on fresh and repeat IDs without creating a run. Both
[closed-copy retries](../../../dev/audit/m1/research/retry136.R) used zero
additional folds. No design decision raised. One correction round.
Full qualification remains on hold.
