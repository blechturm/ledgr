# N2 response to review round 1 (R2)

Findings addressed to N2 (R2-1 to R2-4 concern F5's blocks and the
integrator's records; R2-8's last two pointers are in F5's and another
bundle's files):

- R2-5: fixed as the review asks (retain the public witness). The public
  ledgr_state_reconstruct() block is back unchanged as LTB-0072 (review),
  declaring LCL-0072 restored unchanged from the base registry:
  tests/testthat/test-public-name-shapes.R, last block. NEEDS_TYPE_2 stands
  for the maintainer: the accepted re-registration to test-derived-state.R is
  not equivalent. Ledger row test-public-api.R:27 records it as not applied
  as written.
- R2-6: fixed for LCL-0034 (LCL-0202 is F5's). Ledger rows test-schema.R:123,
  :141 and :195: LCL-0034:absorbed>LCL-0258;LCL-0034:narrowed>LCL-1516.
  LCL-0258's scope now states the gate-against-validator boundary, the
  refusals without change and the unmarked runs table. The removed
  catalogue-count clause is in the narrowing table.
- R2-7: fixed. Every N2 declaration carries the faults its block was verified
  to detect: the round 1 rerun for the four changed files, the first preview
  for the others. Reported losses are excluded, and blocks without a detection
  declare none.
- R2-8: fixed for test-execution-identity.R: the pointer names
  test-json-durable-bytes.R (and test-execution-walk-forward-folds.R), and the
  bundle attribution is gone. Also checked and corrected the other N2 headers'
  pointers (test-public-name-shapes.R, test-persistence-current-format.R).
  test-risk-model.R, test-fold-risk.R and test-fold-finalisation.R are not
  N2's: see "For the integrator".
- R2-9: stopped. NEEDS_TYPE_2 for the maintainer. No contracts.md clause
  covers ledgr's scoped collapse settings, the wrapper has no production
  caller, and the accepted disposition keeps the block. Its anchor stays
  contract-strategy-reproducibility (the disposition reviewer's choice) until
  the maintainer names one or retires the block.

Also applied under the binding decisions:

- Decision 4: fast assertions that had merged into review targets are fast
  again. These are the new blocks LTB-1528 (rows 82, 90, 94, 104, 108, 115,
  117, 118), LTB-1529 (rows 93, 97, 98, 99, 100, 102), LTB-1530 (row 72) and
  LTB-1531 (row 114), the restored LTB-0134 with its unchanged LCL-0134
  (row 112), and rows 92, 101 and 103, which moved from LTB-0261 into the
  fast LTB-0260.
- Decision 5: LCL-0531 is recorded as narrowed>LCL-1531 (see the table), not
  absorbed. LCL-0257's scope no longer names the sizing binding. No merged row
  has an empty assertion.
- Decision 8: each review and heavy marker has its own one-line reason.
  test-persistence-current-format.R's LTB-0258 and LTB-0263 titles now state
  what those blocks still check.
- Checks: all 46 blocks pass with debug off and on, and
  tools/generate-claims-index.R runs clean. Ledger, preview summary and report
  are updated.

## For the integrator

- `dev/test_cut/ldg3298/ledger/integrator.csv`, LCL-0072: N2 now declares
  LCL-0072 (LTB-0072), so its end state is declared, not absorbed into
  LCL-1311. LCL-1311's scope grown by LCL-0072's clauses needs checking against
  what LTB-1311 asserts (R2-5).
- R2-8 pointers outside N2: test-risk-model.R:15 and test-fold-risk.R:13 name
  the deleted test-risk-config.R; it is now test-execution-identity.R. The
  budget narration at test-fold-finalisation.R:1546 is F5's.
- helper-history-fixtures.R: ws42_history_fixture(), ws42_capture_run() and
  ws42_iso() carry a workstream word (decision 8). LTB-0407 calls them.
- inst/design/release_ci_playbook.md names test-schema.R,
  test-schema-snapshots.R, test-schema-validator-side-effects.R and
  test-persistence-fresh-connection.R, which no longer exist.
- Fast budget: N2's fast lane is about 6.8 s scaled (5 s budget) after
  decision 4.

## Narrowing table

| Claim | Clause lost | Ledger rows | Why | What covers the rest |
| --- | --- | --- | --- | --- |
| LCL-0034 | Schema creation and validation prepare catalogue state once (per-call catalogue query bounds) | test-schema.R:123, :141, :195 | The accepted disposition drops the bounds as performance shape | LCL-0258 (gate/validator boundary), LCL-1516 (no writes), LCL-0130 (validation once per session) |
| LCL-0531 | Sizing and intent rows use typed columns and constant empty detail JSON without a strategy-intent JSON helper | test-strategy-sizing-evidence.R:460 | Source string checks the accepted disposition retires; the runtime replacement it asks for (a reason assertion for sizing_intent_dropped) belongs to the strategy-outputs owner | LCL-1531 (the binding value, fast) |
