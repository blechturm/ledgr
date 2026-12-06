# Strategy helper, surface, provenance and preflight refusals

`refusals.csv` records sixteen refusals from the installed pin `7f65733f`.
The inputs and calls are in `dev/test_cut/pin_refusals/strategy-surface.R`:
five helper value-type refusals (test-strategy-outputs.R, LTB-1918), two
signal-wrapper refusals and two construction refusals
(test-strategy-supported-surface.R, LTB-1920 and LTB-1921), two stored-source
refusals of `ledgr_run_strategy()` (test-strategy-provenance.R, LTB-1927) and
five Tier 3 run refusals (test-strategy-reproducibility.R, LTB-1933), each on
the input those tests build. The construction and run cases build the
experiment as `ledgr_test_run()` does (a snapshot of `fixtures/test_bars.R`).
Each record contains the case ID, the complete condition class chain joined
by `/`, and the literal message. No transformation or accepted semantic
difference applies; every recorded refusal equals the current product's,
including the signature message's wording.

Record from a directory outside the worktree:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla <repo>/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=<repo> --topic=strategy-surface --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals
```

Extract with `dev/pin_reference/extract-pin-reference.R` and selection
`dev/pin_reference/pin-reference/strategy-surface.R`:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla <repo>/dev/pin_reference/extract-pin-reference.R --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=strategy-surface --out=<temporary directory>
```

The extractor verifies both the record digest and the normalized case-file
digest against `dev/test_cut/pin_refusals/strategy-surface.digest.csv`.
Capture requires a UTF-8 session.
