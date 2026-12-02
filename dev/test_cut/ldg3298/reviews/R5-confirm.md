# R5 round-3 confirmation: F4 and N5

Verdict: PASS

I read `git -C C:/Users/maxth/ledgr-wt/l98-rev diff b4d4a680 063cc915` for the touched F4 and N5
test files, the frozen-witness helper, `tests/claims.yml` and the F4 and N5 ledgers, together with
`FIX_ROUND_3.md` and `reviews/round3-response.md`. I did not run R. All the changes are deletions
or renames, and the integrator reports the whole suite green on `063cc915`.

- F4-N1: fixed. `test-fold-corporate-actions.R:1749-1763` (LTB-0034) no longer has the `exists()`
  check or the source-file grep. The four headline literals and the MODELED live and reopened
  checks (`:1792-1800`) are unchanged.
- F4-N2: fixed. LTB-0499 now uses `default-calendar`, `explicit-calendar`,
  `default-calendar-sweep` and `default-calendar-promotion` (`:2007,2015,2037-2041`). Only the IDs
  changed; every assertion is the same.
- F4-N3: fixed. Six F4 ledger rows carry "accepted by the maintainer, 2026-12-02", and no
  `narrowed` row is without it.
- F4-N4: fixed.
  - The option keys are now `ledgr.witness.*`, the same in `helper-availability-frozen-witnesses.R`,
    `test-fold-availability.R:429-438` and `test-fold-carrier.R:652`. Nothing in `R/` or `tests/`
    reads `ledgr.v201.*` any more.
  - The frozen `identity.csv` still records the old strategy source. That is harmless: LTB-1233
    nulls `strategy_source`, `strategy_source_hash`, `strategy_key` and `config_hash` before it
    compares, so no frozen fixture was edited.
  - The fixture's run ID `availability-v201-*` keeps its name, as the round-3 response records.
- N5-N1: fixed. LTB-1807 and LTB-1808 lost their review markers
  (`test-execution-event-staging.R:50,81`). LCL-1807 and LCL-1808 now promise `fast`, and N5 ledger
  rows 9 and 10 record the reason.

D1-D3 do not touch F4 or N5.

New defects: none.
