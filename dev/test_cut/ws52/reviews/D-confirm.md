VERDICT: PASS

Checked at `C:/Users/maxth/ledgr-wt/cut29-review`, commit d3efe161.

- **DR1: resolved.** `test-fold-availability.R:311-313` and `fixtures/availability/PROVENANCE.md:66-68` now state the all-cash lookahead limitation as settled, with no pointer to a pending disposition.
- **Dedupe keeps LTB-0756's assertions: yes.**
  - Ledger: the same 10 columns.
  - Equity: the same 4 columns.
  - Completion: every column except `workload` and `path`. That is the 12 columns round 1 compared, plus `run_id`.
  - The comparison is still `expect_identical` on canonical text.
  - The test file passes on the installed build: 8 blocks, 69 expectations, 0 failures. LTB-0756 makes 15 expectations, as before.
- **The owner rows are the same pin records: yes.** I compared the round-1 extraction (`availability/s3_stop_refuse-{ledger_events,equity_curve,run_completion}.csv` at 28bb8300) with finalisation's `run` rows for `s3_stop_refuse`. On the shared columns they are identical: ledger 2 = 2 rows, equity 13 = 13 rows, completion 1 = 1 row.
- **The economics:584 conversion is honest: yes.** The owner completion row records `complete_performance` = FALSE and `affected_exposure_basis` = `last_accepted_close_gross`, and LTB-0756 now compares both exactly. Those were the old block's two assertions that justified the retain. Its other assertions (stop reason, bounds, affected exposure, equity prefix, the stop row's quantity and price) were already carried.
- **Minor, still to fix:** `fixtures/availability/PROVENANCE.md:60-62` still says the owner projection "omits complete_performance and affected_exposure_basis, so economics:584 is retained". That contradicts line 25 of the same file and the mapping. Delete that sentence.
