# Context helper refusal records

`refusals.csv` records the installed pin `7f65733f`'s complete condition class
chains and literal messages for sixteen malformed context payloads. Each
case builds a fresh two-ID primitive context: AAA is eligible, OLD is held
and ineligible, cash and equity are 100, and close prices are 10 and 20.
The inputs cover absent, conflicting, NULL, unknown-ID, duplicate, incomplete,
infinite, dimensioned and nonvector payloads, and a malformed context.

From a directory outside the checkout, capture with:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla C:/Users/maxth/ledgr-wt/l98-f3/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=C:/Users/maxth/ledgr-wt/l98-f3 --topic=context-helpers --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals
```

From the repository root, extract with:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla dev/pin_reference/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --fifo=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=context-helpers --out=<temporary directory>
```

Use a UTF-8 session. The extractor loads no ledgr. The adjacent case digest
manifest binds the case source and captured RDS by SHA-256. All sixteen
cases refuse on the pin and match the original candidate fixtures exactly;
there are no accepted differences or newer-than-pin fallbacks. These are
primitive boundary calls, so no lookahead run applies. Messages come from
execution, never from product source.
