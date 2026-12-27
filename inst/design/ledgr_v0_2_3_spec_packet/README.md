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

[Cut 49](tickets.yml) closed on 2026-12-21 after the [cut review](cut_review_49.md),
[focused re-review](cut_review_49_rereview_1.md) and accepted
[workstream 80 close review](ws80_close_review.md). Both clean builds of
bdf950b9 passed the restored WS13 terminal check. Repeat on the final
candidate.

[Cut 50](tickets.yml) closed on 2026-12-21. The [H10 settlement review](macro_plan.md#ws10-economics-c11-c12a-u2-x2-design-and-implementation)
found that a sale at the handover open preserves the unpaid dividend.
Multiple credits on one pulse could make live cash differ from replay,
even for on-time dividends in a standalone run, and change a later trade.
After the [first review](cut_review_50.md) and [focused review](cut_review_50_rereview_1.md),
workstream 81 retained the handover and identity rule 7 and changed live
settlement to book each credit in ledger order. The maintainer accepted
the [independent close review](ws81_close_review.md) and N1 field comparison.

[Cut 51](tickets.yml) covers [portable experiments](../rfc/rfc_snapshot_portability_v0_2_3_synthesis.md).
It covers source binding, inspection and explicit recovery, followed by
the moved-file exercise. Revision 3 addresses the [first review](cut_review_51.md)
and [focused review](cut_review_51_rereview_1.md). The final focused
confirmation passed without findings. The maintainer accepted the briefs, reviews
and revision 3 on 2026-12-21. Workstream 82 implements the common
source binding and admission checks. Its [close review](ws82_close_review.md)
and [focused re-review](ws82_close_review_rereview_1.md) were accepted
with both briefs on 2026-12-21. Workstream 83 covers discovery and
reader dependencies. Its [close review](ws83_close_review.md) found a
split-run sizing currency error. A fresh focused review passed the
correction. The maintainer accepted both briefs and reviews on 2026-12-21.
Workstream 84 covers explicit recovery and the closed-file handoff.
Its [close review](ws84_close_review.md) found a missing bar-native
continuation and an interrupt that did not propagate after rollback.
The [focused review](ws84_close_review_rereview_1.md) verified the fixes
and requested two evidence corrections. Independent confirmation passed.
The maintainer accepted the briefs and reviews, including the independent
lock fixture check, and closed workstream 84 and Cut 51 on 2026-12-21.
Windows and Ubuntu WSL passed on one host. [WS11](macro_plan.md#ws11-portability)
repeats with helpers. [WS13](macro_plan.md#ws13-portability) verifies the
handoff on a second machine.

The [helper bundles RFC](../rfc/README.md#strategy-helper-bundles) closed
on 2026-12-22. [Cut 52](tickets.yml) revision 3 includes the four accepted
patches from the [final review](cut_review_52_rereview_2.md). The maintainer
accepted the cut on 2026-12-22 and delegated intermediate workstream
acceptance. The maintainer paused the cut after [WS85 round 1](ws85_close_review.md)
on 2026-12-22. The maintainer accepted the [reproducibility decision](../rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md)
the same day. The maintainer accepted the [revision 4 review](cut_review_52_rereview_3.md)
framing, F1–F5 and patched revision 4 at `016f03b9` on 2026-12-22.
The maintainer closed WS85 on 2026-12-22 after the third correction.
[Round 5](ws85_close_review_5.md) stands as CHANGES_REQUIRED. The
[authoring amendment](../rfc/rfc_strategy_reproducibility_v0_2_3_synthesis.md#16-supported-r-evaluation)
places D1 outside supported use. WS86 closed after the
[initial review](ws86_close_review_1.md) and a [focused pass](ws86_close_review_2.md).
WS87 closed after the [initial review](ws87_close_review_1.md) and a
[focused pass](ws87_close_review_2.md). WS88 closed after the
[initial review](ws88_close_review_1.md) and focused passes at 8f0055a0 and
[d89ef2a2](ws88_close_review_3.md). The second pass covered the restored
Cut 51 admission rule.
WS89 closed after the [initial review](ws89_close_review_1.md) and
[focused pass](ws89_close_review_2.md). WS90 remained open after the
[initial review](ws90_close_review_1.md), [second review](ws90_close_review_2.md)
and [evidence pass](ws90_close_review_3.md). The [admission correction](ws90_admission_review.md)
addressed the direct-call regression. The corrected build passed the
[revision 3 memory check](../../../dev/bench/v0_2_3_cut52_helpers/README.md#h1-revision-3-attempt-1).
The [Schur fold exception](../../../dev/bench/v0_2_3_cut52_helpers/README.md#schur-fold-exception)
preserves the calibrated failure. WS9b owns the Schur and worker transport
follow-ups. WS9a owns first signal setup and repeated promotion costs. The maintainer moved the
three-article cold read to WS12. Cut 52 retains technical documentation
checks. The [final close review](ws90_close_review_4.md) returned REVISE.
The [maintainer accepted R1–R4](ws90_close_review_4.md#maintainer-disposition).
WS90 and Cut 52 closed after the NEWS correction, first-use decision,
installed helper comparison and evidence accounting. All 13 tickets
are complete. See [LDG-3385](tickets.yml) for the retained results.

The [external indicator RFC](../rfc/README.md#external-indicator-contract)
and [Cut 53](tickets.yml) closed on 2026-12-22. All seven tickets under
[revision 55](macro_plan.md#revision-55) are complete. See the accepted
[WS95 review](ws95_close_review.md) and [integrated evidence](../../../dev/feature_parity/evidence/ldg3390/README.md).
WS11 retains public inspection of the recorded calculations. Filing
upstream is a separate choice.

[Cut 54 revision 2](tickets.yml) closed the first native boundary. The
[unchanged baseline](cut54_baseline.md) links the storage and snapshot
measurements. [PARAM-1](macro_plan.md#param-1) closed on
accepted proof. The maintainer accepted the framing and
all four [independent findings](cut_review_54.md), the focused re-review
and revision 2. [WS96](ws96_close_review.md) closed after qualifying
the constructor and identity writer. [WS97](ws97_close_review.md) closed
after qualifying isolated storage. [WS98](ws98_close_review.md) closed
after the live run switch. [WS99](ws99_close_review.md) closed after
verification of grid admission, both draw scopes and saved sweep
membership. [WS100](ws100_close_review.md) closed after verification of
walk-forward selection, fallback and promotion. [WS101 evidence](../../../dev/identity/qualification.md)
covers the first boundary. The maintainer accepted the [review](ws101_close_review.md)
and one two-worker memory exception. WS9b owns follow-up.

[Cut 55 revision 2](tickets.yml) closed the second native boundary.
[Inspection D3](../rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation)
and the [cost investigation](../../../dev/spikes/inspection_cost/README.md)
inform the cut. It addresses [three independent findings](cut_review_55.md)
and applies the [maintainer tie decision](../rfc/rfc_native_representation_v0_2_3_synthesis.md#14-exact-ties-across-candidate-key-versions).
Independent focused review passed. The maintainer accepted the review
framing, responses and revision 2 on 2026-12-22. The maintainer
accepted WS102 after [independent review](ws102_close_review.md) and
delegated intermediate acceptance through the remainder of this cut.
The maintainer accepted Cut 55 after the [WS108 review](ws108_close_review.md).
[Qualification](../../../dev/identity/native-boundary.md) covers the typed
experiment records, selective reads and portable grids. All five H1 limits
passed. WS9a took the training sweep memory investigation and WS9b owns
worker transport. At Cut 55 close, sealed snapshots still awaited Cut 57.

The maintainer accepted WS109 and closed [Cut 56 revision 2](tickets.yml)
after the [cut review](cut_review_56.md), [focused verification](cut_review_56_rereview_1.md)
and [close review](ws109_close_review.md). [Installed results](../../../dev/bench/cut56/README.md#installed-result)
show lower elapsed time and peak memory on both short grids. [WS9a](macro_plan.md#sweep-assembly)
retains the separate fold observation and WS9b retains worker transport.

[Cut 57 revision 2](tickets.yml) closed the last
[representation boundary](macro_plan.md#representation-order).
[Eight reproduced evidence files](../../../dev/spikes/sealed_inputs/README.md)
cover the remaining 16 columns, companion inputs, duplication, hash costs
and ordering. The maintainer accepted [economic ordering](../rfc/rfc_native_representation_v0_2_3_synthesis.md#15-corporate-action-ordering).
[Membership evidence](../rfc/rfc_native_representation_v0_2_3_synthesis.md#16-membership-evidence) is also settled.
The maintainer accepted [F1–F4](cut_review_57.md). [Concrete proposals](cut57_design.md)
passed [focused review](cut_review_57_rereview_1.md). [Base qualification](../../../dev/bench/cut57/README.md) passed.
The [manifest](../../../dev/bench/cut57/manifest.md) passed Type 2 review. The maintainer accepted [WS110](ws110_close_review.md).
[WS111](ws111_close_review.md) switched the package to schema 135,
snapshot hash rule 6 and fact schema 2. Rebuild previous stores and
reconstruct saved families from their inputs. [WS112](ws112_close_review.md)
removed the codec and qualified synthetic companion handoffs.
[WS113](ws113_optimization.md#cut-disposition) closed by maintainer
exception on verified-open timing. Growth exponents and H1 passed on the original
candidate, though every one-thread growth point was slower. The
corrected build has a [tiny diagnostic](../../../dev/spikes/tiny_open/README.md)
and no full comparison. [WS3 and WS9a](macro_plan.md#verified-open-follow-up)
retain that question. Next is [WS11a](macro_plan.md#ws11-inspection-reporting),
including [revision 60](macro_plan.md#revision-60).

## Start here

- [Tickets](tickets.yml) for current status, decisions, reviews and evidence.
- [Macro plan](macro_plan.md) for the remaining release sequence.
- [WS11 research exercise](ws11_research_exercise.md) for the draft assignments
  and handoff supporting the [public surface audit](ws11_surface_audit.md).
- [Revision 56](macro_plan.md#revision-56) for the resolved [PARAM-1 blocker](macro_plan.md#param-1),
  [Spike 1](../../../dev/spikes/parameter_identity/README.md),
  [Spike 2](../../../dev/spikes/native_persistence/README.md),
  [Spike 3](../../../dev/spikes/canonical_bytes/README.md),
  [reuse follow-up](../../../dev/spikes/native_reuse/README.md) and
  the [accepted representation synthesis](../rfc/rfc_native_representation_v0_2_3_synthesis.md).
- [WS11a gallery](../../../dev/audit/ws11a/README.md), [Round 2 findings](../../../dev/audit/ws11a/round2.md)
  and [JSON audit](../../../dev/audit/ws11a/json/README.md) inform the
  [accepted inspection synthesis](../rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md).
  [Revision 57](macro_plan.md#revision-57) routes its open obligations.
  The [walk-forward grid decision](../rfc/rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d2-retain-the-effective-walk-forward-grid)
  binds with [native amendment 1](../rfc/rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids).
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
