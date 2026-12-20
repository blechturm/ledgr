# ledgr v0.2.3 Spec Packet

Role: living. Current packet for **v0.3.0** on `release/v0.3.0`. The packet
name, key and numbering stay with the original development cycle. The
latest published release is v0.2.2.
Authority: routing only. The roadmap owns scope, the macro plan owns uncut
order, and the tickets file owns accepted cuts and implementation sequence.
Status: working. Cuts 33 to 38 are closed: the first WS14 pass implemented
snapshot hash rule 5 and the shared checked snapshot-header read, the
second appends a durable run's ledger events once per row batch, the
third removes five pieces of repeated per-pulse work from P1 valuation,
and the fourth (Cut 36) removes unread and repeated work from feature
input preparation. Cut 37 repaired the feature-path oracle
(`dev/feature_parity`) on the current build. Cut 38 retained bounded
fact-plane writes after the paired Sharadar and dense run/sweep gates.
The diagnostic grid was measured separately; no product change followed.
Cut 39 retained held-only valuation on pulses that do not decide after the
paired gates and closed on 2026-12-11. Cut 40 retained four removals of
repeated and discarded per-pulse work after the paired gates and closed on
2026-12-11. Cut 41 (the plain removals of the fold-core reading pass,
the last WS14 pass) retained 31 of its 36 candidates after the paired
gates and closed on 2026-12-13; WS14 ends with it. Cut 42 (a temporary setting that keeps
a DuckDB 2.0.1 storage fault out of newly written stores, ordered before
Cut 41's timing) closed on 2026-12-12. Cut 43 (macro WS17: a run's stored
diagnostic trace as events, pulse headers and position anchors in place of
hold rows; diagnostic codec rule 2 and store schema 129, older stores
refuse) passed its gates and closed on 2026-12-17. Cut 44 (macro WS10:
exact prices, per-instrument quantity steps and a whole close that leaves
the lot book flat) closed on 2026-12-19. Cut 45 (macro WS10: the optional
sizing basis, `ledgr_adjust_basis()` and `ledgr_target_adjust(basis = )`)
closed on 2026-12-19. Cut 46 (LDG-3339: a carried opening's positions
equal the nets of its FIFO lots exactly, otherwise configuration refuses)
closed on 2026-12-20. Cut 47 aligned the v0.3.0 release identity and
closed on 2026-12-20. [Cut 48](tickets.yml) closed on 2026-12-20
after the maintainer accepted both independent reviews. It discloses
primary cash refusals on a single run and limits the run-list prefix
footer to lists containing an incomplete run. See the [cut review](cut_review_48.md),
[workstream 78 findings](ws78_close_review.md) and
[remaining order](macro_plan.md#remaining-order).

The maintainer accepted [Cut 49 revision 2](tickets.yml) after the
[first review](cut_review_49.md) and [focused re-review](cut_review_49_rereview_1.md).
Workstream 80 restored the WS13 terminal check on bdf950b9. Both fresh
builds passed after the 16 reviewed changes. The [close review](ws80_close_review.md)
requested a corrected evidence pointer and cash calculation. Both are now
recorded. Maintainer acceptance is pending. Rerun on the final candidate.

## Start here

- [Tickets](tickets.yml) for current status, decisions, reviews and evidence.
- [Macro plan](macro_plan.md) for the remaining release sequence.
- [Lean-core interface](lean_core_interface.md) and [rules ledger](lean_core_rules_ledger.md)
  for the lean-core implementation and switch.
- [Horizon classification](horizon_open_classification.md) for the active
  advisory governance report.
- [M4 install-floor closeout](../../../dev/bench/v0_2_3_install_floor/closeout.md)
  for the completed measurement. The [brief](m4_install_floor_brief.md)
  records the historical protocol, not current test commands.

Release scope lives in the [roadmap](../ledgr_roadmap.md#next-release).
See the [RFC pipeline](../rfc/README.md#rfc-pipeline),
[contracts](../contracts.md) and [decisions bridge](../decisions.md) for
design and behavior. The [v0.2.2 packet](../ledgr_v0_2_2_spec_packet/README.md)
records the previous release.

## Closed-cut records

This packet keeps review files for open cuts. The original closed-cut reviews
and superseded working documents remain available in the
[packet at the pre-cleanup commit](https://github.com/blechturm/ledgr/tree/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet).
The cut and ticket records point to individual files or to their evidence
owners. Local recovery uses `git show <commit>:<repo-relative-path>`.
See the [review record rule](../rfc_cycle.md#review-modes-workstreams-and-routes).
