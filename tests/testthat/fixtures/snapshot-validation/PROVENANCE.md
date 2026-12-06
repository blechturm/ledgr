# Snapshot refusal reference

`refusals.csv` records fourteen refusals from the installed pin `7f65733f`.
The inputs and calls are in `dev/test_cut/pin_refusals/snapshot-validation.R`:
seven direct seal refusals, two subsecond adapter/normalizer inputs and
four invalid stored hash-rule markers, plus a non-POSIXct hashing timestamp. Each record contains the case ID,
the complete condition class chain joined by `/`, and the literal message.
No transformation or accepted semantic difference applies.

Record from a directory outside the worktree:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla <repo>/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=<repo> --topic=snapshot-validation --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals
```

Extract with `dev/pin_reference/extract-pin-reference.R` and selection
`dev/pin_reference/pin-reference/snapshot-validation.R`:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla <repo>/dev/pin_reference/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --fifo=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=snapshot-validation --out=<temporary directory>
```

The extractor verifies both the record digest and the normalized case-file
digest against `dev/test_cut/pin_refusals/snapshot-validation.digest.csv`.
Capture requires a UTF-8 session; on this Windows host the supported locale
is `English_United States.utf8`.

The low-above-high case mutates BBB, and the referential case appends a ZZZ
bar beside the existing AAA and BBB rows. These restore the original test
inputs; their messages were recorded again on the pin before extraction.

The hashing timestamp case supplies a recorded literal message for the
negative declaration in LTB-1423; its original class assertion remains.
