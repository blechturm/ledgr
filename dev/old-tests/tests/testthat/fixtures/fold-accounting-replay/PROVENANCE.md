# Fold-accounting-replay reference values

Frozen recorded outcomes of the pin, the old engine at `7f65733f`, for
`test-fold-accounting-replay.R`. They are never regenerated from the code
under test. To regenerate them:

```sh
Rscript --vanilla tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --topic=fold-accounting-replay
```

The extractor (this topic's selection is
`tools/pin-reference/fold-accounting-replay.R`) loads no ledgr and checks the
FIFO capture against the digest in
`dev/lean_core/parity/evidence/ldg3292/README_o34.md` before writing.

Canonical form as in `fixtures/fold-accounting/PROVENANCE.md`: every cell
text, doubles `%.17g`, missing cells `NA`. No tolerance.

| File | Source record (sha256 of the file) | Selection and projection |
| --- | --- | --- |
| `reader-streams.csv` | `fifo_pin_live.rds` (`0ed2253b...cf4b`), `$streams` | Every step of the three streams of `dev/lean_core/parity/fifo_streams.R` that start from an empty book and hold only fills and openings (reversal_fee_split, dust_snaps, long_opening_negative_basis): per row the resolved arguments, the applied position after, closed and opened quantities and realized close, and, for fills, the recorded leg fees (`fifo_pin_capture.R`; openings carry no legs). |

The block writes each stream as a stored ledger (one run per stream,
instrument `I<pos>`, one event per row in step order, openings as opening
`CASHFLOW` rows at their basis) and reads it back through the stored fills
reader. Its expected legs are the recorded rows projected by the contract's
leg rule (contracts.md, Fills And Sweep Restoration and the Typed Fold
Carrier's leg group): a CLOSE leg for a positive closed quantity with the
recorded close fee and realized close, then an OPEN leg for a positive
opened quantity with the recorded open fee and no realized P&L. That
projection selects and relabels recorded values; it computes none.

**Accepted differences.** `dev/lean_core/parity/evidence/ldg3292/o3/fifo_streams_debug0.csv`
and `_debug1.csv` record the three streams identical at every step. No
transformation is applied.

**Recorded refusals.** `refusals.csv` holds, per case, the class chain and
message the installed pin engine (7f65733f, `pin-lib-7f65733f`) raised for
the cases of `dev/test_cut/pin_refusals/fold-accounting-replay.R`: one row
of an opening of 10 AAA and a sale of 15 at 120 (fee 5), made malformed in
one field, given to the accounting preparer. `dev/test_cut/pin_refusals/capture.R`
recorded them to `pin-outcomes-7f65733f-refusals/fold-accounting-replay.rds`;
the extractor checks the record and the case file against
`dev/test_cut/pin_refusals/fold-accounting-replay.digest.csv` and copies
them unchanged. LTB-0722 makes the same calls on the current product and
compares exactly. No accepted difference applies.
