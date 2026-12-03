# Rebuild cut probe (2026-12-03)

Planning rule 11 measurement for the Cut 30 draft. Question: does the
registered fault campaign (`dev/test_cut/fault_run.R`) run on a plain test
directory with no helpers, claims or profiles?

`test-probe.R` is one plain testthat file (no helpers): a two-instrument
snapshot, a strategy that buys 10 AAA, a fixed fee of 1, and hand-computed
fill price (next open, 11), fee (1) and final equity (889 + 10 x 13.5). It is
not a product test and is not copied into the new suite.

Run from the probe directory (debug off, default bound), against run 2's
installed library; R/, src/, DESCRIPTION and NAMESPACE are identical between
063cc915 and 42405c08:

    LEDGR_INTERNAL_DEBUG=0 Rscript dev/test_cut/fault_run.R \
      --lib=C:/Users/maxth/ledgr-wt/run2-lib --repo=<checkout> --commit=063cc915 \
      --tests=<this directory> --files=files.txt \
      --sites=dev/test_cut/evidence/ldg3294/sites.csv --fault=<id> --out=out/<id>.csv

Results (`out/`):

| Run | Outcome |
| --- | --- |
| clean | pass |
| `resolved_fees_ignored` | detected (assertion: fee 0, equity) |
| `swapped_fee_split` | detected (assertion: fee 0) |
| `fill_price_ulp` | detected (product refusal: FILL deltas do not reconcile) |
| `resolved_price_ignored` | missed: the fixed fee moves no price; a spread step would |

The runner identifies blocks by file and title and needs nothing from the old
suite.
