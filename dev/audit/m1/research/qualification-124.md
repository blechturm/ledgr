# WS124 · Windows qualification

Role: record
Status: draft
Authority: Qualification only. Formal closure requires maintainer acceptance.

## Scope and reproducibility

Tested 61ce108a on Windows 11 build 26300, R 4.6.1 UCRT, DBI 1.3.0,
DuckDB 2.0.1, testthat 3.3.2 and ledgr 0.3.0. Use the [technical
record](admission-verification.md) for reproduction commands, prior red
cases and [correction review](https://github.com/blechturm/ledgr/blob/61ce108a/inst/design/ledgr_v0_2_3_spec_packet/ws124_close_review.md).
This record supersedes the earlier qualification hold. It leaves the
formal register update to the lead following the maintainer's decision.

- Both installed libraries passed [source comparison](../common.R).
  The check installation was first in the library path on the second
  comparison. Across 426 tracked R, native, namespace, help and test
  files compared to the unbundled package sources there were zero
  differences after normalizing line endings.
- tools/debug-comparison.R compared all 63 outputs across 12 workloads,
  debug off and on. Identical. All three installed production probes
  passed on the candidate with LEDGR_INTERNAL_DEBUG=0 before load.
  Both direct admission bypasses refused, as did relabelled review,
  filter and panel cases. Twelve valid research controls matched.
  Seed 8L and unseeded retries against separate closed copies of
  baseline schema 136 stores executed zero folds and retained exact
  original records, timestamps and bindings. Late evidence and changed
  note controls still refused without writing.
- R CMD build on the clean tracked tree included vignettes. Build-only
  SHA-256 for ledgr_0.3.0.tar.gz
  `92726956f182fa3d0a0473106bd0f73d6d4e3303f74093a66e3b8cf39eb75d4c`.
  R CMD check --no-manual --no-build-vignettes returned Status OK.
  Examples and vignette code passed. The full debug suite ran through
  tests/testthat.R in this check with LEDGR_INTERNAL_DEBUG=1 before
  package load. All 85 topics, including verification and snapshot gates,
  16,881 passes, zero failures, warnings or skips.
- Reconciled the lead's registrations via 317e1a38 at 4401beac after the
  tests. Kept LDG-3446 evidence directly before LDG-3452 at the one
  append conflict. Only dev and inst/design changed. Both are excluded
  from the build. Integration with WS122 still needs the shared controls
  in [the handoff](../ws11b-handoff.md). No performance, Windows CI,
  other platform or release certification claim.

## Independent qualification addendum

Agent-drafted Type 1 brief for review124. Do the completed qualification
and inputs support closing WS124 within scope? Challenge evidence
independently and return NEEDS_TYPE_2 for any design issue.

**Provisional Type 1 PASS, review124.** Independently matched 532
qualification-tree inputs and 178 packaged test files with the reviewed
commit after line-ending normalization. Checked both installation paths,
suite, debug comparison, schema 136 repeats, production controls, build
and package logs. No new design issue or H1 trigger. The reviewer
identified unprinted mode settings in the admission and direct logs and
the absence of a README cold-start record. Supplemental production runs
asserted the loaded debug flag was FALSE in both probes. On the extracted
61ce108a tree tools/check-readme-example.R installed into a temporary
library and executed the README successfully with debug off. No shared
installation or README change.

This is Windows workstream qualification. Coordinate the recommended
[Linux check](https://github.com/blechturm/ledgr/blob/61ce108a/inst/design/contracts.md#L4491) with the lead
under the [release playbook](https://github.com/blechturm/ledgr/blob/61ce108a/inst/design/release_ci_playbook.md#L127)
and current certification decision. No WSL, coverage, pkgdown or hosted
CI result is claimed here.
