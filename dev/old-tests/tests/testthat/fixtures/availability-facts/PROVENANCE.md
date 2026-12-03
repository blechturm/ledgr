# Availability fact, inspection and activation refusals

`refusals.csv` records twelve refusals from the installed pin `7f65733f`.
The inputs and calls are in `dev/test_cut/pin_refusals/availability-facts.R`:
two trading-status constructor refusals and three quarantine refusals
(test-availability-facts.R, LTB-1901 and LTB-1905), five inspection argument
refusals (test-availability-fact-inspection.R, LTB-1909) and two
declared-session construction refusals (test-availability-activation.R,
LTB-1915), each on the input those tests build. Each record contains the case
ID, the complete condition class chain joined by `/`, and the literal message.
No transformation or accepted semantic difference applies; every recorded
refusal equals the current product's.

Record from a directory outside the worktree:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla <repo>/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=<repo> --topic=availability-facts --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals
```

Extract with `tools/extract-pin-reference.R` and selection
`tools/pin-reference/availability-facts.R`:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla <repo>/tools/extract-pin-reference.R --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=availability-facts
```

The extractor verifies both the record digest and the normalized case-file
digest against `dev/test_cut/pin_refusals/availability-facts.digest.csv`.
Capture requires a UTF-8 session.
