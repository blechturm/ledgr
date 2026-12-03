# Causal-identity refusal records

`refusals.csv` records the installed pin `7f65733f`'s complete condition class
chains and literal messages for an absent staged invariant, a precompute
prepared on a shorter causal axis, a changed captured indicator scale, and
missing knowledge times in trading-status, lifetime and membership facts.
All six cases refused on the pin. The tests retain their original inputs,
class assertions, callback counters and persistent-table atomicity checks.

The range case uses the existing eight-session history fixture. Its helper
source is bound by the normalized-text SHA-256 literal in the case file.
The captured-scale case expands the original one-ID bars (111 through 116)
and preserves the indicator, strategy, candidate name and changed scale.
Missing-knowledge cases retain the original two-ID facts and date axis.
The staged-invariant message is independent of the requested identity.
No message was copied from product source.

Capture from a directory outside the checkout in a UTF-8 session:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla C:/Users/maxth/ledgr-wt/l98-f3/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=C:/Users/maxth/ledgr-wt/l98-f3 --topic=preparation-identities --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals
```

Extract from the checkout:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla tools/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --fifo=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=preparation-identities
```

The extractor loads no ledgr and verifies the case-source and captured-RDS
SHA-256 values in the adjacent capture manifest. These are preparation
boundaries, so no reference-run lookahead comparison applies. There are no
newer-than-pin fallbacks. Current-product equality is checked by the final
installed-build test runs recorded in the bundle report.
