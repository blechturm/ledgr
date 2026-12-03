# Diagnostic refusals

`refusals.csv` records the full condition class vector and literal message
from the installed pin engine `7f65733f`. Each case in
`dev/test_cut/pin_refusals/result-validation-diagnostics.R` builds the same
literal return panel and invalid argument or evidence mutation as the
corresponding contract test. The case ID names its block and refusal ordinal.
No expected value comes from current product source.

All 38 cases refuse on the pin. There are no accepted differences and no
message transformations beyond the shared temporary-directory normalization.
The original class assertions become exact class-chain and message comparisons;
the inputs and invalid calls are unchanged.

Regenerate from a directory outside the worktree, in a UTF-8 R session
(`LC_ALL=English_United States.utf8` on this Windows host):

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla C:/Users/maxth/ledgr-wt/l98-n3/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=C:/Users/maxth/ledgr-wt/l98-n3 --topic=result-validation-diagnostics --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla C:/Users/maxth/ledgr-wt/l98-n3/tools/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --fifo=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=result-validation-diagnostics
```

The capture writes the record under the external refusal output directory and
the case and record hashes to the committed `.digest.csv`. The extractor checks
both hashes before selecting the complete recorded condition table through
`tools/pin-reference/result-validation-diagnostics.R`.
