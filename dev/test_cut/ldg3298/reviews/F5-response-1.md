# F5 response to review round 1 (R2)

This answers the findings of `l98-out/review/R2-review.md` that are
addressed to F5, and applies the fix brief's decisions to F5's files. Timings
were taken on a shared, loaded host.

## Findings

- **R2-1, stopped (narrowing recorded).** test-fold-finalisation.R, LTB-0481.
  The accepted disposition step for LTB-0208 reads: "One layout (gapped)
  under flat_test_state is enough as the positive control; three layouts
  cost 6.5 s". Fix brief decision 6 makes that step part of the decision,
  so the overlapping and reverse layouts are not restored. The ledger now
  records `LCL-0208:narrowed>LCL-0471`, naming the lost clause; see the
  narrowing table below.
- **R2-2, fixed.** test-fold-finalisation.R, LTB-0173. LTB-0166's
  seven-session case is back inside its merge target:
  - BBB regains a close of 40 on day 7;
  - four valuation rows on days 3, 4, 5 and 7;
  - the literal equity curve ending at 1344;
  - an attempt interrupted on day 4 is FAILED, and its restart reproduces
    the events, equity and diagnostics.

  LCL-0173's scope grows to cover this. The ledger row's assertion names
  these checks.
- **R2-3, stopped (NEEDS_TYPE_2).** The accepted disposition deletes LTB-0171,
  and claims_disposition re-registers LCL-0171 to LTB-0137 (now LTB-0280). I
  did not restore a deleted block against that accepted decision. The ledger
  now records `LCL-0171:narrowed>LCL-0278` with the lost clause, for the
  maintainer.
- **R2-4, for the integrator.** These are the integrator's claim edits in
  `ledger/integrator.csv`; LTB-0169 and LTB-0280 are unchanged. The
  reviewer's rows are copied into the narrowing table below so the
  maintainer sees them once.
- **R2-5, fixed.** test-derived-state.R, LTB-1311. The empty-ledger run now
  also calls the public `ledgr_state_reconstruct()` and asserts:
  - the fields positions, cash, pnl and equity_curve;
  - one position row per universe instrument (2);
  - three equity-curve rows, and three persisted rows.

  LCL-1311's scope grows to cover this, so the integrator's
  `LCL-0072:absorbed>LCL-1311` now has a real assertion.
- **R2-6, fixed for F5's part.** In `ledger/F5.csv`, LTB-0202's row now ends
  `LCL-0202:absorbed>LCL-0809;LCL-0202:absorbed>LCL-0810`, with the
  assertion of each block. LCL-0034 belongs to N2.
- **R2-8, fixed for F5's part.**
  - test-risk-model.R:15 and test-fold-risk.R:13 now point to
    test-execution-identity.R. test-fold-risk.R's other vague pointer now
    names test-promotion-commit.R and test-fold-sweeps-and-walk-forward.R.
  - The budget narration above LTB-0173 is replaced by the block's real
    reason.
  - test-execution-identity.R belongs to N2.

## Fix brief decisions applied to F5's files

- **Decision 2.** LTB-0206 and LTB-0158 are in review, each with the
  prescribed comment. LCL-0206 and LCL-0158 are now promised `review`.
- **Decision 4.** Fast checks that had left the fast lane through a merge
  are fast again:
  - **LTB-0170** is its own fast block under its old claim LCL-0170
    (restored unchanged). It was moved out of LTB-0162 (review), its
    persisted-quantity assertion is restored, and LCL-0162 returns to its
    own scope.
  - **LTB-0215** is its own fast block under its old claim LCL-0215
    (restored unchanged), on the declared-state snapshot. It was moved out
    of LTB-0533 (review).
  - **LTB-1313** (new claim LCL-1313) holds the unresolved-`ledgr_param()`
    setup refusals from row 106 (old test-risk-config.R:145). They are split
    out of LTB-1309, which keeps only the two sweeps.
  - **The live state-view class check** (old row R230) moves from LTB-1366
    (review) into LTB-0532 (fast), with one hold run. LCL-0522's scope grows
    to cover it.
  - **Not changed:** LTB-0218 stays merged in LTB-0568 (review). Its rule
    needs a durable run and its rerun, which counts as several durable runs.
- **Decision 5.** Every `absorbed` end in `ledger/F5.csv` now names an
  assertion that exists in its target. The rows that lose a clause are
  recorded as `narrowed` (see the table).
- **Decision 8.**
  - Every review and heavy marker in F5's files now has a reason line true
    for its block: two heavy blocks in test-fold-strategy-outputs.R, four
    review blocks in test-strategy-schedule.R, and LTB-0533.
  - A version word in a test-fold-finalisation.R comment now names the
    fixture's path instead.
  - Every "Not tested here" pointer and every LTB cited in a comment exists.

## Verification

- Changed files: test-derived-state.R, test-risk-model.R, test-fold-risk.R,
  test-fold-strategy-outputs.R, test-fold-finalisation.R and
  test-strategy-schedule.R (comments only). Each was run with the installed
  build, debug off and on, one R process at a time.
  - **All 92 blocks of F5's files pass at both settings.** The first run
    found one error of my own: LTB-0532's new hold run used `<<-`, which
    strategy preflight refuses. It now records the class in an environment,
    and the rerun passes.
  - Fast seconds, debug off / on, on a shared, loaded host:
    - F5's own fast blocks: 6.85 / 6.75 s (was 4.37 / 4.02 s).
    - All F5 files: 11.10 / 11.29 s.
    - The added fast blocks are LTB-1313 (1.4 s), LTB-0170 (1.35 s),
      LTB-0215 (0.7 s) and the live check in LTB-0532.
- Fault preview for the blocks whose assertions changed (LTB-0170, LTB-0173,
  LTB-0215, LTB-0532, LTB-1311, LTB-1313), run on a copy of their files'
  code and those blocks only (`l98-out/F5/pv1/`):
  - Clean runs pass at d0 b65536, d1 b65536, d0 b8 and d1 b1.
  - **All 13 fault conditions of these blocks are detected.** They are
    appended to `preview/F5.csv` as part `review1`.
  - The new fast blocks assume no particular publication bound.
- `tools/generate-claims-index.R` runs clean.

## For the integrator

1. **R2-4:** your absorption of LCL-0043, 0051, 0044 and 0058 into LCL-0169
   and LCL-0278. The reviewer finds neither block proves failure or
   recovery after a DISPOSITION. The narrowing table lists them.
2. **LCL-0170 and LCL-0215 are declared again** (decision 4). Your rows
   `LCL-0215:absorbed>LCL-0523` (integrator.csv) and N2's `LCL-0215:kept`
   should become `declared` by LTB-0215.
3. **LCL-0072:** its absorbing assertion now exists in LTB-1311 (R2-5).
4. **Decision 8, helper names:** F5's files call the `ws42_*` helpers of
   helper-history-fixtures.R; so do other bundles' files. The workstream
   word is in the helper's names, which F5 may not edit.
5. **Default publication bound:** LTB-1305, LTB-0136 and LTB-0280 still
   assume it (round 0 report).

## Narrowing table

| Claim | Clause lost | Old block -> target | Authority |
| --- | --- | --- | --- |
| LCL-0208 | flat_test_state also completes overlapping and reverse-ordered fold lists | LTB-0208 -> LTB-0481 | disposition step ("one layout ... is enough as the positive control") |
| LCL-0171 | an error swallowed in terminal-mark preparation, or cash and lots changed before the DISPOSITION append, is detected | LTB-0171 -> LTB-0280 | disposition delete; claims_disposition re-registration (NEEDS_TYPE_2) |
| LCL-0482 | availability explanations perform no JSON parse | LTB-0491 -> LTB-0490 | disposition drops the parser call count |
| LCL-0531 | sizing and intent rows use typed columns with constant empty detail JSON; no strategy-intent JSON helper (LCL-0257 carries only the store-format binding; LTB-0540 still asserts the typed rows in review) | LTB-0541 -> LTB-0259 (N2) | disposition merge; the helper-absence source scan is retired |
| LCL-0043, LCL-0051 | durable recovery and reopen after a disposition already occurred, exactly once (reviewer, R2-4) | LTB-0054 -> LTB-0169 | integrator re-registration (NEEDS_TYPE_2) |
| LCL-0044 | a memory failure after a disposition discards its artifacts and spares a disposition-bearing sibling (reviewer, R2-4) | LTB-0055 -> LTB-0280 | integrator re-registration (NEEDS_TYPE_2) |
| LCL-0058 | both post-disposition recovery and containment halves (reviewer, R2-4) | LTB-0054/0055 -> LTB-0169/0280 | integrator re-registration (NEEDS_TYPE_2) |
