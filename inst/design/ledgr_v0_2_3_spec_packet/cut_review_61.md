# Cut 61 · independent cut review

Role: record
Status: accepted
Authority: Maintainer accepted on 2026-12-28, including the agent-drafted
brief and response together. Reviewed [proposal](../../../dev/audit/m1/cut61.md) at `31cbd972`
against [schema 136 integration](../../../dev/audit/m1/integration.md) and the accepted
[recovery design](../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md).

Agent-drafted brief. Type 1 — Does every accepted requirement have an
owner in Cut 61, and are the inputs and verification evidence right for the
affected workflows? Then Type 2 — Are the grouping, dependencies and review
points sensible? Challenge the proposal independently, citing concrete
evidence. The appropriate next step is open.

## Independent response · cut61_verify

**Type 1 PASS, provisional.** WS122 owns refusal preservation and WS123
verified reopening. The proposed staged controls cover both obligations.
Verify the *entire* grid. The [grid publisher and reader](../../../R/walk-forward-grid.R#L24-L105)
also use native parameter records that ordinary session reads can skip.

**Type 2 PASS, provisional.** Protect the publication first. Calendar repair
would obscure one failure while leaving status-lookup and alternate-ID
refusals exposed. Share clock derivation without sharing reconstruction's
transaction or publication authority. No dependency on Cut 62 or new
design decision. Independent Type 1 closes remain separate.

### Independent evidence

Windows R 4.6.1, installed `e4bcaa6f` debug off, disposable stores.
The [installation check](../../../dev/audit/m1/common.R) matched the proposal tree. Repeated
[retry](../../../dev/audit/m1/reopen/retry.R) with `--inject` and [later](../../../dev/audit/m1/reopen/later.R) with
`--require-preservation`. Confirmed losses and rollback. Using the
integrated completion reader, [P1](../../../dev/audit/m1/reopen/probe.R) with `--require-reopen`
and [P3](../../../dev/audit/m1/reopen.R) with `--ordinary --require-reopen` failed as expected.
Bar stops with zero and two valuations and the rotation refused. Declared
and recovery controls worked.

Additional control from [terminal_settlement_book](../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L708-L721),
one empty candidate, annualized return and seed 8L. Two same-source declared
PARTIAL evaluations matched both test IDs, selection and 36 scores. On
retry, injecting a simple error at the second test status lookup propagated
the original condition and closed the earlier handle. The borrowed connection
remained usable. Nevertheless PARTIAL became FAILED and 9 of 18 test scores
were lost. Those cleanup and condition assertions alone cannot prove safety.

## Proposal clarification for registration

For **every** refusal including later folds, require all five prior tables
unchanged and verify the full grid with `ledgr_walk_forward_grid()`.
Compare the session's `walk_grid` rows in `parameter_owners` and
`parameter_nodes` as part of storage equality, including last-append rollback.
Keep this in LDG-3443 alongside the no-publication witness, then rerun it in
LDG-3444. These are test observations only. No additional read in production.
The maintainer accepted this clarification with the proposal.
