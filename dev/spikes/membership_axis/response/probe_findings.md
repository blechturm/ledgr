# Membership correspondence response probe

Run on 2026-12-28 with the installed integration build `a6fe82d0`
(ledgr 0.3.0, DuckDB 2.0.1, Windows R 4.6.1), internal debug on.
The fixture uses seed 7 of `ledgr_sim_pit_inputs()`, three synthetic IDs,
14 decision pulses, and disposable stores. The snapshot root, codec test
vectors, read results and work counts are in [observations.csv](observations.csv).

Run from the repository root with the approved install, scratch directory
and Rscript executable supplied as arguments.

```text
python dev/spikes/membership_axis/response/check.py --library <installed-library> --scratch <scratch> --rscript <Rscript.exe>
python dev/spikes/membership_axis/response/check.py --library <installed-library> --scratch <scratch> --rscript <Rscript.exe> --gut
```

The checker launches one R process and diffs its evidence CSV. The runner
uses the installed package's public fold and read surfaces, its internal
axis and hold CTEs, and a stand-in transaction and table for the candidate
commitment. The installed recovery control finalized a committed DONE
fold from a RUNNING status with zero strategy calls and identical
diagnostics.

- Changing R collation reproduced an equal-width silent mismatch at run
  publication and a separate diagnostics/availability disagreement on an
  existing C run. On the copy, both DuckDB setting changes caused the
  proof to refuse on full, selective and point reads.
- The candidate transaction rolled back four epoch rows on a mismatch.
  Removing the check left all four rows committed, emitted `BBB+AAA`
  after a decode-only ordinal reversal and let the selective point go
  empty under `nocase`. The diff preserves these failures.
- Reordering only held nonmembers passed the member hash. An independent
  byte-order check over the actual suffix refused. The commitment also
  refused a replaced digest, a deleted middle boundary and a displaced
  final boundary.
- Full and selective work counts were 14 headers, five dictionary IDs,
  four dictionary hashes and four stored/SQL epoch pairs. At the point
  each count was one. The prototype uses a full successor window over
  the four stored epochs. The counts measure logical proof work and leave
  table access costs for the cut.

The probe demotes width-only validation, commit-only checking and a
member hash as evidence of suffix order. Production transaction wiring,
the R availability check, full recovery integration, release-scale
timing and memory, and DuckDB 2.0.0 remain to be verified in the cut.
[RFC response](../../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_response.md)
