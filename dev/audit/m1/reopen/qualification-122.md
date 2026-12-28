# WS122 · Windows qualification

Role: record
Status: draft
Authority: Qualification only. Formal closure requires maintainer acceptance.

See the [technical checks and reproduction commands](admission-verification.md).
WS123 remains blocked. This record updates the earlier qualification
hold. Send the proposed status update through the release lead only
after formal acceptance.

## Closing qualification · 8237bf58

On Windows 11 build 26300 with
R 4.6.1 UCRT, DBI 1.3.0, DuckDB 2.0.1 and testthat 3.3.2, the installed
candidate and the check installation both passed [source comparison](../common.R).
The subsequent reconciliation with 317e1a38, including registration
7e4f1d81, changed only dev and inst/design, excluded from the build.

- LEDGR_INTERNAL_DEBUG=1 before loading. The full installed testthat
  run covered 85 topics, 16,865 checks, no failures, warnings or skips.
  This includes the store, verification, terminal and snapshot gates.
- tools/debug-comparison.R with the installed library matched all 63
  outputs in 12 workloads. The two production commands in the technical record passed.
  DONE reuse republished equal research evidence. All four refused cases
  preserved publication without execution. Later refusal preserved 18
  test scores. Interrupted restart returned 36 scores and final append
  failure rolled back. Supplemental reruns printed and asserted the
  loaded debug flag was FALSE and confirmed the requested arguments.
- Built the clean tracked tree with R CMD build including vignettes.
  Windows tar extracted the Git archive after the Rtools tar misread a
  drive letter. SHA-256 of ledgr_0.3.0.tar.gz for this build only
  `890edfc023137588902bbfb60b5c74a094c6c7ec593f993b42390b25a36ec12f`.
  R CMD check --no-manual --no-build-vignettes returned Status OK.
  Examples, vignette code and packaged tests passed, 16,865 passes,
  zero failures, warnings or skips.

**Independent qualification addendum, provisional Type 1 PASS.**
Agent-drafted brief for review122. Do the completed qualification and
inputs support closing WS122 within scope? Challenge evidence independently
and return NEEDS_TYPE_2 for any design issue.

The reviewer inspected checked sources and logs without rerunning heavy
jobs. No material finding. Initial retry logs lacked a printed debug flag.
The explicit mode reruns above supplement those logs. Long-path Windows
qualification does not close [LDG-3464](windows-source.md) or bar PARTIAL
reopening (LDG-3444). Both remain with WS123 after formal WS122 approval.
Repeat joint reader, verified-open and resource checks at Cut 61 close.
No Linux, timing, memory or release certification claim.
