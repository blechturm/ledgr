# Sweep boundary refusals

`refusals.csv` records the installed pin at `7f65733f`, using the inputs in
`dev/test_cut/pin_refusals/sweep-boundaries.R`. Each case constructs the
original boundary witness and calls the refusing API. Existing literal
assertions stay in the converted tests; these records complete the
class-only objective, grid, filter, panel and walk-forward witnesses.

Capture from outside the worktree, in a UTF-8 session:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla C:/Users/maxth/ledgr-wt/l98-n5/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=C:/Users/maxth/ledgr-wt/l98-n5 --topic=sweep-boundaries --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals
```

Extract with:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla tools/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --fifo=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=sweep-boundaries
```

The extractor loads no ledgr. It checks both the case file's normalized-text
SHA-256 and the recorded RDS SHA-256 against `sweep-boundaries.digest.csv`.
Rows contain the case ID, complete condition class chain, and literal
message, with the session temporary directory replaced by `<tmp>` by the
shared condition recorder. No message is copied from product source.

There are 78 recorded cases. `ltb_1874_failure` has a current-product
difference: both engines return
`ledgr_strategy_error/ledgr_test_run_failure/rlang_error/error/condition`,
but the pin's message names `wf_8d518713e9a6_fold_1_856b15cdfcfe` and the
current product names `wf_4a049718b94e_fold_1_856b15cdfcfe`. The timestamp,
instruments, feature list and original error text agree. The existing
class assertion stays; this record is not asserted as a current literal
until the maintainer dispositions that difference. Both complete texts
are in the bundle report and the pin record is unchanged.
