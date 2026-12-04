# Snapshot evidence refusals

`refusals.csv` holds eight conditions recorded on installed pin `7f65733f`
by `dev/test_cut/pin_refusals/snapshot-evidence.R`. Five cases corrupt the
twelve-session verification input's stored root, close, status or timestamp
and enter its ensure, validate or explicit-open boundary. Three cases omit
entitlement from the eight-session acquisition, dividend and spin-off
inputs. Every record contains the case ID, complete condition class chain
joined by `/`, and literal message. No transformation applies.

The entitlement witnesses also compare the carried-chain and dense-path
conditions with these records: the entitlement requirement has the same
class chain and literal message across those entry points. Their subtype,
fact ID, effective and knowledge clock, and no-post oracles stay independent
in the test. The pin's corruption cases clear the process proof before the
content boundary, matching the test's cold or invalidated proof state.

Record from outside the worktree in a UTF-8 session:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla <repo>/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=<repo> --topic=snapshot-evidence --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals
```

Extract with `dev/pin_reference/pin-reference/snapshot-evidence.R`:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla <repo>/dev/pin_reference/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --fifo=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=snapshot-evidence --out=<temporary directory>
```

The extractor checks the record and normalized case-file digests against
`dev/test_cut/pin_refusals/snapshot-evidence.digest.csv` before writing.
