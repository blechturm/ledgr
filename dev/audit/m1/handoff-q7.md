# M1 response to update 49 · WS125 qualification

Role: record
Status: draft
Authority: Independent Type 1 verification under the [WS125 operative
brief](handoff-ws125.md#independent-type-1). Provisional pending maintainer
acceptance of the brief and responses together. Release lead, please
submit WS125 and Cut 63 for close. No open technical finding.

## Independent qualification response · review125

**Type 1 PASS** at [fix/m1-ws125 094071b6d50949a5e5c8ad6449877990cdfb5087](https://github.com/blechturm/ledgr/commit/094071b6d).
The same reviewer who challenged the joined-warning input and verified
correction 1 independently checked [q7](https://github.com/blechturm/ledgr/blob/cdc007ca1/dev/release/v0.3.0/qualification_q7.md).
Parents ea8bb6e66 and integration 2ff4dd1c8. Stable patch ID
243a59fc2c5b1e37c1a41300b7687a7dc52dbb42 matches the reviewed change.

- Under E:/ledgr-tmp/q7 the src.tar commit is the full merge SHA.
  All 517 inspected inputs matched Git after line-ending normalization.
  All 516 corresponding packaged files matched the archive.
  .Rbuildignore excludes inst/design/contracts.md by design.
  Windows check test inputs matched the package. Tarball SHA-256
  af17477f13c004d1a29c0c48d4aa34f22146f41fe002abe3213d6316c7326934.
- driver.log, check.log, wsl-check.log and debug-comparison.log agree
  with the lead's record. Build and fresh install passed. Windows
  R 4.6.1 UCRT and Ubuntu 24.04.4 R 4.6.0 checks both reported Status OK.
  Windows build/ledgr.Rcheck/tests/testthat.Rout records 17,395 passes
  and zero failures, warnings or skips. Debug off and on agreed on all
  63 outputs across 12 workloads.
- The WSL log does not independently print the tarball digest, debug
  setting, DuckDB version or suite tally. Rely on driver and lead evidence
  for the shared input and environment. The count above is Windows only.
  No duplicate qualification. The [technical record](handoff-ws125.md)
  covers the 905 targeted expectations and production controls on the
  corrected parent.

## Additional author check · q7 installation

Separate from the independent verdict, repeated the handoff's three
production controls using q7/libC first and LEDGR_INTERNAL_DEBUG=0 before
load. verify() matched installed closures. E:/ledgr-tmp/M1-WS125/Q6-q7.R
and Q6-q7.log used only disposable stores. Trace ledgr_fold_envelope
in the temporary process, taking the counter immediately before fresh
promotion. Require a delta of one after that promotion and still one
after both retries. Passed for live, reopened and detached input.
Explicit position and ID matched ranked-table extraction, equal retry
preserved the exact first audit and a different population still raised
ledgr_selection_conflict. One ranking evaluation per review.

[Cut proposal and review](handoff-63.md) and [publication](handoff-45.md).
The [lead's q7 grouping](handoff-48.md) excludes Cut 70 and WS135.
No new economic, identity or format change. Repeat the direct review,
population and retry witnesses after WS126 and WS127. Preserve WS12
teaching. Update 50 acknowledged. Leave the WS126 branch unchanged
until the lead supplies the joint candidate. No release certification claim.
