# F2 response to review round 1 (R1)

- R1-1, the F2 part (LCL-0540 -> LCL-0722): fixed.
  - The reader-boundary detector is restored as LTB-0551 in
    `tests/testthat/test-fold-accounting-replay.R`. It is a fast census of
    the reader sources:
    - terminal recovery calls the replay once and the forward projection,
      and never `ledgr_state_asof`;
    - the headline count and the three corporate-action readers use the one
      preparer;
    - the sweep candidate keeps `output_handler$inline_summary`.
  - LCL-0540 is back in `tests/claims.yml` (fast, declared by LTB-0551). The
    ladder stays in LTB-0722.
  - Ledger row `test-accounting-reader-convergence.R:3` now reads `LCL-0540:declared`.
  - Its mapping row in `dev/test_cut/ws52/mapping/accounting-replay.csv` names
    LTB-0551 and LTB-0722.
- R1-3: fixed. In `test-fold-accounting-replay.R` (LTB-1042), the fills and
  ledger surfaces now assert `tbl_df` before their column checks.
- R1-5, the F2 part: fixed in the report.
  - `reports/F2.md` reports the whole-file fast totals of everything F2 owns:
    14.8 s with debug off and 18.9 s with debug on, on a loaded host, against
    the 2.5 s budget.
  - The overrun is routed as a measured exception for the maintainer
    (decision 2 of the report).
- R1-7: not addressed to F2's files. F2's own "Not tested here" pointers are
  fixed anyway (decision 8): vague or deleted targets now name existing
  files, in `test-fold-publication.R`, `test-fold-accounting-replay.R`,
  `test-fold-accounting.R`, `test-fold-carrier.R` and `test-availability-marks.R`.
- Table row LCL-0107 (tbl_df lost): fixed with R1-3. Decision 4 also applies:
  - LTB-0107 is fast again, as one block with its print run, its intraday
    label and its headline trade count. LCL-0107 is fast with its original
    print scope.
  - The summary and S3 assertions merged from `test-backtest-s3.R:2` are now
    LTB-1042 under the new claim LCL-1042 (review; heavy protocol before).
- Table row LCL-0543: recorded as `LCL-0543:narrowed>LCL-0543` in the ledger
  (row `test-diagnostic-decoder.R:2`) and listed in the narrowing table below.
  - The disposition drops the census and the mocks, so the assertions are not
    restored.

## Other changes under the fix brief's decisions

- Decision 4: fast checks merged into review blocks.
  - `test-fold-probe-helper.R:118` and `:201`: their run-free parts are now
    also asserted in the fast block LTB-1000:
    - the frozen environment copy;
    - the probe cache's miss then hit.
  - The parts that need a reference run and a probed run (two or more
    durable runs) stay in LTB-1001.
  - `test-fill-model.R:456`: its target LTB-1011 is cheap and run-free, so it
    is fast now (LCL-1011 fast).
- Decision 8: review and heavy markers.
  - Six carrier blocks had no true review reason. They are cheap and
    run-free, so they are now fast: LTB-1003, 1004, 1006, 1007, 1010, 1011.
  - LTB-1077 and LTB-1072 had no true heavy reason, so they are fast too.
  - Every remaining review or heavy marker in F2's files has a one-line reason.
- Decision 8: forbidden words. In `test-fold-carrier.R`, the helper
  `carrier_v201_run` is now `carrier_witness_run`, its run ID and path prefix
  are now "availability-witness", and its local `v201` is renamed. The
  `availability_v201_*` helpers and the `ledgr.v201.*` options belong to
  another helper file and are unchanged.
- Decision 5: every absorbed row's ledger `assertion` names an assertion in
  the target. The `LCL-0005` assertion was empty and is now filled.
- Verification:
  - Each changed file passes with debug 0 and 1.
  - The claims index generator runs clean.
  - Fault preview reruns for the changed blocks are in `preview/F2.csv`
    (review round 1 rows): zv_metrics_not_withheld, fill_price_ulp and
    capacity_late at bound 1 are still detected.

## For the integrator

- `test-availability-marks.R` sits in N6's anchor family
  (contract-availability-valuation); place it as you see fit.
- R1-7's dead pointers in `test-runner-snapshots.R`, `test-fold-pulse-seeds.R`
  and `test-fold-sweeps-and-walk-forward.R` are other bundles' files.

## Narrowing table

| Claim | Clause lost | Block | Cause |
| --- | --- | --- | --- |
| LCL-0543 | Hashed store-wide summaries neither decode nor revalidate the full trace; no production consumer reads run_diagnostics outside the decoder | LTB-0554 | The disposition drops LTB-0554's R-file census and summary mocks. LTB-0557 (another bundle's) is not shown to detect them. Scope left unchanged. |
