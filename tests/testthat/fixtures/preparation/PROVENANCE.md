# Preparation refusal records

The old engine at pin `7f65733f` produced `refusals.csv` by execution,
never by copying a condition message from source. From a directory outside
the checkout, run `dev/test_cut/pin_refusals/capture.R` with `--repo` naming
the checkout, `--pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f`,
`--topic=preparation` and
`--out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals`.
The case file builds each input independently; its adjacent digest manifest
binds both the case source and captured RDS by SHA-256.

From the repository root, regenerate the verified selection with:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla tools/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --fifo=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=preparation
```

`tools/pin-reference/preparation.R` selects all seven recorded conditions
with `pin_refusals()`. The extractor verifies the capture and case digests;
it loads no ledgr. The file contains the full slash-joined class chain and
literal message for reserved alias shadowing, cross-entry alias collision,
strict-window/history contradiction, invalid history class, invalid required
fields, invalid tolerance, and nonzero tolerance without a series function.
Every case refused on the pin. The installed candidate matches all seven;
there are no accepted differences or class-only fallbacks. The negative
calls need no lookahead run.

The `surface_seeded` feature-value projection was already included in A's
exact full-intent comparison (LTB-0600). Its frozen tables, invariant and
lookahead belong solely to `fixtures/fold-pulse-seeds/` and
`test-fold-pulse-seeds.R`; B selects no second copy. No distinct feature-value
assertion remained in B's projection after reading that comparison.

The resolver-ownership witness builds two primitive contexts, binds the
second alias before forcing the first, and mutates a returned column. Its
oracle is isolation, not a new numerical reference. Broader old scopes
remain retained in `dev/test_cut/ws52/mapping/preparation.csv`.
