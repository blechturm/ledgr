# ledgr RFC Pipeline

Role: living; current RFC work and accepted-obligation routing index.
Status: working
Authority: routing index only. Accepted syntheses, maintainer decisions,
contracts and versioned packets remain authoritative.

This index covers active, due, paused and parked cycles and the obligations
still owed under accepted decisions. Closed rows preserve links to decisions
and handoffs. Historical seeds, responses, reviews and syntheses remain at
their existing paths.

The allowed states are:

- **Active:** an RFC cycle has started and its next stage is named.
- **Due:** a recorded trigger has fired, but the cycle has not started.
- **Paused:** a started cycle is deliberately stopped at a named resume point.
- **Parked:** the trigger has not fired; this is non-binding routing, not a
  roadmap promise.
- **Obligations open:** an accepted synthesis binds later work that no ticket
  cut owns yet. The row names the exact source, trigger and intended route.
- **Closed:** the cycle is complete and stays only while a redirect is useful.

`horizon.md` is non-binding parking, never authority for an accepted
obligation. An `Obligations open` row leaves only when a ticket cut owns it or
the maintainer explicitly drops it with a recorded reason.

<a id="snapshot-verification-policy"></a>**Snapshot-verification redirect:**
Cut 13 completed WS5-A and Cut 15 LDG-3056 completed the remaining WS5-B
identity obligation. Current behavior is consolidated in the
[Snapshot Contract](../contracts.md#contract-snapshot-identity-and-verification);
historical authority remains in the
[accepted synthesis, amended 2026-10-13](rfc_snapshot_verification_policy_v0_2_2_synthesis.md).
The [focused hash-rule-5 amendment](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md)
was **Accepted** for WS14 on 2026-12-07, after
[focused confirmation](rfc_snapshot_hash_rule_5_v0_2_3_amendment_confirmation.md)
and P1-P4. [Cut 33 / LDG-3328](../ledgr_v0_2_3_spec_packet/tickets.yml)
implemented rule 5 and closed on 2026-12-08. The
[decisions bridge](../decisions.md#snapshot-hash-rule-5) links the current
contract groups. Rule 5 is current on `release/v0.3.0`. The
engine-dependency reassessment stays with WS13 before the first CRAN release.
[Cut 51](#snapshot-portability) strengthens
verification for recovery writes. Rule-5 bytes remain unchanged.

<a id="terminal-outcome-policy"></a>**Terminal-outcome redirect:** the cycle is
closed; current authority is
[Valuation And Terminal Outcomes](../contracts.md#valuation-and-terminal-outcomes),
and the durable reasons remain in the
[accepted synthesis](rfc_terminal_outcomes_v0_2_2_synthesis.md).

<a id="feature-map-read-surface"></a>**Feature-map read-surface redirect:** the
cycle is closed; current authority is
[Feature Maps](../contracts.md#feature-maps), and the durable reasons remain in
the [accepted synthesis](rfc_feature_map_read_surface_v0_2_x_synthesis.md).

<a id="history-wave"></a><a id="point-in-time-historical-projection"></a>
**Historical-projection redirect:** v12 is accepted and implementation is
complete through packet Cuts 16 and 19. The accepted
[ordinary-history manifestation amendment](rfc_point_in_time_historical_projection_v0_2_x_manifestation_amendment.md)
is consolidated in the current contracts. Durable design history is the
[accepted v12 synthesis](rfc_point_in_time_historical_projection_v0_2_x_synthesis_v12.md)
as amended; no ticket-owned obligation remains in this pipeline.

<a id="recursive-indicator-semantics"></a>**Recursive-indicator redirect:**
the source, trigger and Cut 16 owner are consolidated by historical-projection
v12 and LDG-3065 through LDG-3067.

<a id="instrument-specific-session-axis"></a>**Expected-session-axis
redirect:** the source, trigger and Cut 16 owner are consolidated by
historical-projection v12 and LDG-3059.

<a id="strategy-scheduler"></a>**Strategy-scheduler redirect:** the accepted
[decision synthesis](rfc_strategy_schedule_decorator_v0_1_9_x_synthesis.md)
is implemented by packet Cut 21, Workstreams 60 through 63 and LDG-3109
through LDG-3114. The accepted
[focused common-calendar amendment](rfc_strategy_schedule_common_calendar_amendment.md)
received its [Type 2 review](rfc_strategy_schedule_common_calendar_amendment_review.md)
on 2026-10-26 (`ACCEPT_AFTER_PATCHES`) and focused confirmation `PASS`; the
maintainer accepted it the same day. Cut 22 Workstream 64 and LDG-3115
implemented and closed its two common-calendar helpers on 2026-10-26. LFB-035
remains a separate defect owner.

<a id="governance-lifecycle"></a>**Governance-lifecycle redirect:** the
v0.2.2 closeout kept M1 report-only after recording the complete packet count
in the [release-gate closeout](../ledgr_v0_2_2_spec_packet/release_gate_closeout.md#final-m1-accounting-and-reassessment).
Current governance authority remains the
[accepted synthesis](rfc_governance_lifecycle_v0_2_2_synthesis.md).
The [2026-12-27 follow-up](#governance-consolidation) concerns reference
review and report calibration only.

## RFC Pipeline

**Documentation roles, 2026-12-26.** The maintainer accepted the [R2 synthesis](rfc_documentation_roles_v0_2_3_synthesis.md)
with [M1–M7](rfc_documentation_roles_v0_2_3_maintainer_decisions.md) after the [Stage 8 review](rfc_documentation_roles_v0_2_3_final_review.md)
and its patches. [Macro revision 59](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-59)
records the superseded directions. The WS12 cut owns the implementation and contract amendments.

**Complexity containment, 2026-12-27.** Apply the
[review evidence](#complexity-containment) through the existing follow-ups.
[Revision 61](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-61) keeps
v0.3.0 scope frozen. Automation starts in [v0.3.1](../ledgr_roadmap.md#complexity-checks).
No closed design cycle reopens.

**PIT evidence, 2026-12-23.** The maintainer added [Amendment 4](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-revision-evidence)
and the [comparative PIT spike](#pit-provider-spike) to the
v0.3.1 data review. The lean-core cycle stays closed.

**Financial calendars, 2026-12-23.** The maintainer assigned
[event timing evidence](rfc_lean_core_observable_data_v0_2_3_synthesis.md#event-time-evidence)
to the PIT design review, [session features](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#session-features)
to factor panels and export, and [scoring parity](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#calendar-inference)
to the ML follow-up. Core resolves financial time. R packages handle
conventional encodings. The existing routes and v0.3.0 scope stand.

**ML package boundary, 2026-12-26.** The maintainer assigned
[private incubation](../ledgr_roadmap.md#ml-companion) to `ledgr-research`
from v0.3.4 onwards. Coordinate [public training inputs](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#ml-panel-boundary),
[learner and artifact responsibilities](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#ml-package-boundary)
and [fit dispatch](rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#ml-dispatch-boundary)
through the existing follow-ups. No new active RFC or v0.3.0 work follows.

**Recurrent policy, 2026-12-26.** The maintainer added a
[second reference workflow](../ledgr_roadmap.md#recurrent-policy) to the
existing follow-ups. [Panel reconstruction](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#policy-panels)
feeds the [walk-forward fitting plan](rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#fit-plan).
The [ML review](#ml-architecture) covers both independent and batched fits.
No new active RFC or v0.3.0 work follows.

**ML direction, 2026-12-23.** The maintainer assigned [panel interchange](#feature-data-projection-follow-ups)
and [fitting and inference](#ml-architecture) to the existing follow-ups.
Both remain open. The [prior-art review](#ml-prior-art) starts with
v0.3.3 panel design. No v0.3.0 work or active RFC follows.

**Research sequence, 2026-12-22.** The maintainer's [roadmap](../ledgr_roadmap.md#later-direction)
sets the order after v0.3.0. The [data scheduling amendment](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-scheduling)
removes the CRAN dependency. The specific follow-ups below are due for
their named workflows. Their parent obligations remain open until cut.
No future cycle is active by virtue of the schedule alone.

**Routing check, 2026-12-22.** The [strategy reproducibility cycle](#strategy-reproducibility)
closed after [WS85 round 1](../ledgr_v0_2_3_spec_packet/ws85_close_review.md).
Its [supersession map](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)
amends the closed helper decision. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml)
revision 4 incorporates the [accepted review findings](../ledgr_v0_2_3_spec_packet/cut_review_52_rereview_3.md).
The maintainer accepted the patched plan at `016f03b9` and closed WS85
after [round 5](../ledgr_v0_2_3_spec_packet/ws85_close_review_5.md).
The [Section 16 amendment](rfc_strategy_reproducibility_v0_2_3_synthesis.md#16-supported-r-evaluation)
defines supported R evaluation for the remaining work.

**Routing check, 2026-12-21.** The maintainer accepted the
[snapshot portability synthesis](rfc_snapshot_portability_v0_2_3_synthesis.md).
The design cycle and [Cut 51](../ledgr_v0_2_3_spec_packet/tickets.yml) are closed. The
[WS11 repair](#snapshot-portability) passed local checks. [Run-evidence authenticity](#run-evidence-authenticity) and
[public external sources](#public-external-sources) are open conditional
obligations outside v0.3.0.
The [documentation review](#documentation-roles-pin-reset) was active then. The maintainer accepted R2 on 2026-12-26.
The [helper bundles RFC](#strategy-helper-bundles) has accepted decisions
[D1–D6](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md) and
[D7–D9](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions_v2.md).
[Independent verification](rfc_strategy_helper_bundles_v0_2_3_final_review_v2.md) of
[synthesis revision 2](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md)
returned **PASS_AFTER_PATCHES**. The maintainer accepted the framing, corrected revision 2 and
[U1–U3](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md#helper-decisions-u1-u3)
on 2026-12-22. The cycle is closed. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml)
was accepted for v0.3.0 on 2026-12-22. No later RFC is required by this decision.
[MASK-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1)
and [SOURCE-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-source-1) were verified in WS86 and WS89. [Cut 52 closed](../ledgr_v0_2_3_spec_packet/ws90_close_review_4.md#maintainer-disposition).
[Placement](#persisted-data-execution-placement) remains due.
The [inspection and reporting UX audit](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)
has produced [Round 2 findings](../../../dev/audit/ws11a/round2.md)
and a [representation audit](../../../dev/audit/ws11a/json/README.md).
The maintainer accepted [native representation revision 4](rfc_native_representation_v0_2_3_synthesis.md)
and the [focused verification framing](rfc_native_representation_v0_2_3_final_review_v3.md#focused-confirmation)
on 2026-12-22. The cycle closed through Stage 9 with
[obligations open](#native-representation).
[PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1) closed in Cut 54
with accepted [first-boundary verification](../../../dev/identity/qualification.md).
[Cut 55](../../../dev/identity/native-boundary.md) delivered native
experiment records and the full session grid. Sealed inputs and
dependency removal remain open.
The [inspection and reporting RFC](#inspection-reporting-api) closed on 2026-12-22.
The maintainer accepted the [F1-only verification](rfc_inspection_reporting_api_v0_2_3_final_review_v3.md)
and [revision 3](rfc_inspection_reporting_api_v0_2_3_synthesis.md). [Stage 9](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#stage-9-acceptance)
settles the native public field names. [D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation)
settles the separate result and grid access. Broader inspection remains open
under [revision 58](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-58).
[Revision 36](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-36)
separates the WS11 portability and helper cycles. Resolve the
[certification conflict](#release-candidate-ci-evidence) before WS13.
[Execution policy](#execution-policy) retains its separate default-change
or first-CRAN trigger. The [horizon audit](../ledgr_v0_2_3_spec_packet/horizon_open_classification.md)
does not advance any of these cycles. The [earlier index](https://github.com/blechturm/ledgr/blob/f99b4d0063bf427df25afe73ea55c624084a9e60/inst/design/rfc/README.md#rfc-pipeline)
preserves the prior routes and review chains.

| Cycle or obligation | State | Latest operative artifact | Next action or trigger |
| --- | --- | --- | --- |
| <a id="governance-consolidation"></a>Reference review and document governance | **Obligations open** | [Governance amendment](rfc_governance_lifecycle_v0_2_2_synthesis.md#reference-review) and [WS13 amendment](rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#portability-notices), accepted 2026-12-27 | **Trigger:** Remaining v0.3.0 reviews and v0.3.1 development tooling. **Route:** [Revision 62](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-62) assigns the sample to Cut 58 integration, WS11a, WS12 and WS13. [Revision 63](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-63) assigns the wider design pass to WS12 and WS13. [Governance consolidation](../ledgr_roadmap.md#governance-consolidation) owns the v0.3.1 process review and reporting calibration. No enforcement decision. |
| <a id="complexity-containment"></a>Complexity containment across extensions | **Obligations open** | Maintainer amendments of 2026-12-27 on [module ownership](rfc_core_extension_architecture_v0_2_3_synthesis.md#extension-review), [data source](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-extension-check), [indicator catalogue](rfc_feature_engine_stages_v0_2_3_synthesis.md#adapter-extension-check), [settlement ownership](rfc_equity_settlement_post_v0_2_0_2_synthesis.md#settlement-extension-check), [research panel](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#panel-extension-check), [companion boundary](rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#companion-extension-check) | **Trigger:** Each capability review from v0.3.1. **Route:** Apply the owner review to data and catalogue changes in v0.3.1, settlement in v0.3.2, panels in v0.3.3 and private companion use from v0.3.4. Test managed dispatch only when fitting enters scope. [Roadmap](../ledgr_roadmap.md#complexity-containment). |
| <a id="external-indicator-contract"></a>External indicator contract | **Closed** | [Focused Stage 8 recheck](rfc_external_indicator_contract_v0_2_3_final_review_v3.md#focused-stage-8-recheck--2026-12-22) (accepted, Codex), [Stage 8 verification of revision 3](rfc_external_indicator_contract_v0_2_3_final_review_v3.md) (framing accepted 2026-12-22, Codex), [Patched synthesis revision 3](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md) (accepted, Claude Fable 5.2 with Codex corrections), [D5–D6 decisions](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v4.md), [Focused WMA(1) Type 2 response](rfc_external_indicator_contract_v0_2_3_response_v3.md) (framing accepted 2026-12-22, Codex), [Stage 8 verification of revision 2](rfc_external_indicator_contract_v0_2_3_final_review_v2.md) (framing accepted 2026-12-22, Codex), [P1–P3 confirmed](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v3.md), [Synthesis revision 2](rfc_external_indicator_contract_v0_2_3_synthesis_v2.md) (historical, Claude Fable 5.2), [additional decisions D3–D4](rfc_external_indicator_contract_v0_2_3_maintainer_decisions_v2.md), [focused Type 2 response](rfc_external_indicator_contract_v0_2_3_response_v2.md), [Stage 8 final review](rfc_external_indicator_contract_v0_2_3_final_review.md) (framing accepted 2026-12-22, Codex), [historical synthesis](rfc_external_indicator_contract_v0_2_3_synthesis.md), [Stage 6 decisions](rfc_external_indicator_contract_v0_2_3_maintainer_decisions.md), [seed v2](rfc_external_indicator_contract_v0_2_3_seed_v2.md), [Stage 4 response review](rfc_external_indicator_contract_v0_2_3_response_review.md), [probes](../../../dev/spikes/external_indicator_contract/probe_findings.md), [Type 2 response](rfc_external_indicator_contract_v0_2_3_response.md) and [seed v1](rfc_external_indicator_contract_v0_2_3_seed.md) | **Closed 2026-12-22.** The maintainer accepted the focused framing and patched revision 3 after PASS on F1–F4. [N1–N2](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#14-confirmed-interpretations) stand. [Cut 53](../ledgr_v0_2_3_spec_packet/tickets.yml) closed under [macro revision 55](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-55) with the accepted [WS95 review](../ledgr_v0_2_3_spec_packet/ws95_close_review.md). WS11 retains public inspection. |
| <a id="external-indicator-obligations"></a>Indicator evidence, inspection and catalogue follow-up | **Obligations open** | [Sections 12](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#12-authority-changes) and [16](rfc_external_indicator_contract_v0_2_3_synthesis_v3.md#16-later-obligations-and-handoffs), accepted 2026-12-22 | **Trigger:** WS11 inspection audit, WS12 teaching, WS13 or first CRAN preparation, and the v0.3.1 catalogue cut. **Route:** The [WS11 audit](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting) covers discovery and a stored reader. Route new public semantics through [inspection review](#inspection-reporting-api). WS12 teaches the record and limits. WS13 or first CRAN preparation requires a second runtime and real data before a cross-platform claim. At the v0.3.1 catalogue cut retain the WMA split, default new adapters to provider series unless justified and checked at ordinary and minimum periods, and apply the amended property and debug rules. Keep extra production comparisons off pending measurement. |
| <a id="strategy-reproducibility"></a>Strategy reproducibility and helper admission | **Closed** | [Stage 8 verification](rfc_strategy_reproducibility_v0_2_3_final_review.md), [Accepted synthesis](rfc_strategy_reproducibility_v0_2_3_synthesis.md), [Stage 6 decisions](rfc_strategy_reproducibility_v0_2_3_maintainer_decisions.md), [Seed v2](rfc_strategy_reproducibility_v0_2_3_seed_v2.md), [Stage 4 review](rfc_strategy_reproducibility_v0_2_3_response_review.md), [extended probe](../../../dev/spikes/strategy_reproducibility/response_review_findings.md), [Type 2 response](rfc_strategy_reproducibility_v0_2_3_response.md), [Seed v1](rfc_strategy_reproducibility_v0_2_3_seed.md), [original probe](../../../dev/spikes/strategy_reproducibility/probe_findings.md), [WS85 findings](../ledgr_v0_2_3_spec_packet/ws85_close_review.md), [accepted helper decisions](#strategy-helper-bundles) | The maintainer accepted the response framing, both Stage 6 choices and the initial Stage 8 framing on 2026-12-22. [Focused confirmation](rfc_strategy_reproducibility_v0_2_3_final_review.md#confirmation) returned **PASS** after corrections. The maintainer accepted the focused framing and corrected synthesis on 2026-12-22. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml) owns all obligations. The maintainer accepted patched revision 4 at `016f03b9`. No future RFC is required. [H125](../horizon.md#h125) is speculative. |
| <a id="test-suite-plain"></a>A plain test suite | **Obligations open** | [Accepted synthesis](rfc_test_suite_plain_v0_2_x_synthesis.md) (2026-12-03), with its [2026-12-04 campaign amendment](rfc_test_suite_plain_v0_2_x_synthesis.md#amendment-maintainer-2026-12-04-one-full-fault-campaign) | **Opened 2026-12-03** at Cut 29's close: about 23,700 lines of test machinery, and every close-time CI failure came from it. **Decided (maintainer):** no time gates; ledgr is the product, not the test suite; brittle patterns (source layout, file bytes, printed numbers, code hashes) go; the test-lanes synthesis is withdrawn. [Type 2 response](rfc_test_suite_plain_v0_2_x_response.md) (Codex, 2026-12-03): prune with selective rewrites; drop claims; no fold observer; keep contracted byte formats, debug parity and platform checks. **Decided (maintainer, 2026-12-03), after the response:** start from scratch. The old suite moves out of `tests/` (a git tag plus `dev/old-tests/`, outside the package and CI) as a read-only reference, never edited or copied; `tests/testthat/` starts empty under rules written first; each topic is written from its contract plus a short list mined deliberately from the old suite (named defects, ticket-sourced cases, defaults and shapes); the pin fixtures move over as data; a pilot of config construction, fold accounting and canonical JSON is read by the maintainer before the rest; the old suite is deleted when the new one detects the fault set. Reason: agents copy what is in the repo, so old tests left in place stay templates. [Synthesis](rfc_test_suite_plain_v0_2_x_synthesis.md) (Codex, with its [brief](rfc_test_suite_plain_v0_2_x_synthesis_brief.md); [Type 1 final review](rfc_test_suite_plain_v0_2_x_final_review.md) PASS_WITH_PATCHES, clean-context Claude, patches applied). **Accepted 2026-12-03 by the maintainer,** with macro plan revision 21. **Section 8 decisions:** coverage keeps the 80 % target as a review item, reported and not enforced; automated source scans retire, rules stay in review; the fold stage-ownership checker moves to `dev/` and runs on demand. **Implemented:** Cut 30 (WS53-WS56, LDG-3300 to LDG-3311) rebuilt the suite and CI, consolidated the verification wording, and removed the archive and campaign tool after the one full campaign. The history and evidence remain; later reviewers may plant targeted faults in scratch copies. Cut 32 (LDG-3326 and LDG-3327) consolidates the agent and RFC evidence instructions and corrects active pointers. [Cut 30 and Cut 32 records](../ledgr_v0_2_3_spec_packet/tickets.yml); **Trigger:** release closeout. **Route:** at release closeout, retire the [bridge row](../decisions.md#plain-test-suite); keep the cut evidence. |
| <a id="test-lanes"></a>Test lanes that do not grow with features | **Closed** | [Synthesis](rfc_test_lanes_v0_2_x_synthesis.md) (Codex, final-review patches applied; [Type 1 final review](rfc_test_lanes_v0_2_x_final_review.md) PASS_WITH_PATCHES, Claude; [drafted brief](rfc_test_lanes_v0_2_x_synthesis_brief.md)); [Seed v2](rfc_test_lanes_v0_2_x_seed_v2.md) (Claude, 2026-12-02); [response review](rfc_test_lanes_v0_2_x_response_review.md) with the maintainer decisions; [Type 2 response](rfc_test_lanes_v0_2_x_response.md) (Codex; accepted with its [drafted brief](rfc_test_lanes_v0_2_x_response_brief.md)); [seed v1](rfc_test_lanes_v0_2_x_seed.md) | **Withdrawn 2026-12-03 by the maintainer:** it adds lanes, ceilings and control-plane checks; superseded by [a plain test suite](#test-suite-plain); M1 lapsed and no bound was reset at Cut 29's close. **Opened 2026-12-02** during Cut 29 (the fast lane grew from 70.8 s to 306 s locally and is also the CRAN set). **Former decisions:** two memberships (CRAN runs fast), explicit profile failing closed, the local reference ceiling binding with a CI cost report. **M2 decided (2026-12-02):** every cut close runs the whole review profile. **Accepted 2026-12-02** with its drafted briefs. **Historical route only:** revision 19 routed implementation to the governance cut. That route, M1 and the profile-based close rule lapsed with the withdrawal; no open obligation. |
| <a id="strategy-authoring-api"></a>Strategy authoring API | **Obligations open** | [Accepted synthesis](rfc_strategy_authoring_api_v0_2_3_synthesis.md) (2026-10-28) and its [Section 7](rfc_strategy_authoring_api_v0_2_3_synthesis.md#7-future-obligations-and-downstream-consumers); [final review](rfc_strategy_authoring_api_v0_2_3_final_review.md); [maintainer decisions](rfc_strategy_authoring_api_v0_2_3_decisions.md); [completed Cut 7](../ledgr_v0_2_3_spec_packet/tickets.yml) | Cuts 7 and 9 delivered authoring and inspection. Sizing evidence is available in `R/sizing-evidence.R`. [Cut 44](#asset-precision-tradability) delivered quantity steps and [Cut 45](#portfolio-construction) delivered a decision-local basis. **Trigger:** a proposal promises independent capital, a decision graph, a new cash allocation rule or state storage changes justified by measurement. **Route:** Section 7 requires portfolio ownership before sleeves ([H011](../horizon.md#h011)), a provenance RFC before a general graph ([H010](../horizon.md#h010)), [execution policy](#execution-policy) for cash, and a measured storage RFC for state. [Restart from pulse one](#per-pulse-durable-records) superseded the research checkpoint split. Bound optional [factor evidence](../ledgr_roadmap.md#factor-research) and [score inspection](../ledgr_roadmap.md#external-predictions) to recorded values. Neither authorises a general decision graph. |
| <a id="release-candidate-ci-evidence"></a>Release candidate, CI gate, and evidence reuse | **Obligations open** | [Accepted synthesis](rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md) (Claude, 2026-10-28); [final review](rfc_release_candidate_ci_evidence_v0_2_3_final_review.md) (Codex); [seed v2](rfc_release_candidate_ci_evidence_v0_2_3_seed_v2.md), [seed v1](rfc_release_candidate_ci_evidence_v0_2_3_seed.md) (Codex); [Type 2 response](rfc_release_candidate_ci_evidence_v0_2_3_response.md) (Claude); [response review](rfc_release_candidate_ci_evidence_v0_2_3_response_review.md) (Codex); [decision bridge](../decisions.md#release-candidate-ci-evidence) | **Trigger:** before the WS13 cut. **Route:** the maintainer resolves the conflict between certification D3 G5's old isolated test profile and G8, D5's fast-profile example and D6's retired profile completeness, coverage threshold and local test budget, and the [plain suite](#test-suite-plain) and [release-gates contract](../contracts.md#contract-verification-release-gates). See the [decision bridge](../decisions.md#release-candidate-ci-evidence); existing minimal-dependency and platform checks stay. Cut 32 routes the conflict without choosing the certification gates. The v0.3.0 WS13 implementation cut, after that amendment, resolves synthesis Section 7 and registers Section 5 before coding. **Obligations:** amend the release-gates contract sentence on tag validity; replace the playbook's release order and green definition; split the CI matrix into the certification DAG; add the certification and publication workflows; make pkgdown dispatch-only; M4 minimum-environment manifest and the nightly G3 lane; the `release_evidence` ticket convention; the minimal ruleset and protected publication environment; always-ask agent rules for release commands; one rehearsal before the v0.3.0 publication cut. |
| <a id="documentation-roles-pin-reset"></a>Documentation roles and pin reset | **Obligations open** | [Stage 8 review](rfc_documentation_roles_v0_2_3_final_review.md) (clean-context Claude, PASS_AFTER_PATCHES, patches applied), [Synthesis](rfc_documentation_roles_v0_2_3_synthesis.md) (Codex, accepted 2026-12-26), [Maintainer decisions M1–M7](rfc_documentation_roles_v0_2_3_maintainer_decisions.md), [Seed v2](rfc_documentation_roles_v0_2_3_seed_v2.md), [Stage 4 review](rfc_documentation_roles_v0_2_3_response_review.md), [Type 2 response](rfc_documentation_roles_v0_2_3_response.md) (Codex, REVISE_SEED), [Seed v1](rfc_documentation_roles_v0_2_3_seed.md) (Claude), probes in `dev/spikes/documentation_roles/`; briefs for each stage drafted by Claude and authorized by the maintainer | **Accepted 2026-12-26** under [macro revision 59](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-59). **Trigger:** WS12 preparation on the surviving API after WS11b. Include the [2026-12-28 teaching amendment](rfc_documentation_roles_v0_2_3_synthesis.md#public-workflow-teaching). Synthesis D1–D5 with M1–M7 bind the WS12 design: seven installed guides with help as the offline reference, run-first Quickstart on bundled data, receipt in Experiment Store, two inspection starting points, thirteen documentation rules, and output and artifact checks before page moves or twin retirement. **Route:** the WS12 cut takes the implementation, the [Documentation Contract](../contracts.md#documentation-contract) amendments and the synthesis open questions; WS11a reviews the `run_id` and sweep-settings candidates; M5 writes the four help examples; WS13 tests the archive route and second-host receipt. Remove this row when that cut takes ownership. |
| <a id="persisted-data-execution-placement"></a>Persisted-data execution placement and DuckDB boundary | **Due** | [Next-release theme](../ledgr_roadmap.md#next-release); [exact verification spike](../spikes/fact_integrity_verification_spike/closeout.md); [membership-resolution spike](../spikes/duckdb_membership_resolution_spike/closeout.md); [rule-3 retrieval-memory evidence](../../../dev/bench/v0_2_2_snapshot_hash_rule3/evidence/ldg3019/summary.md) | **Due 2026-10-27:** the trigger fired with v0.2.2, and the placement decision remains in v0.3.0 under [WS9](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc). **Trigger (original):** after v0.2.2 and before any broad migration of hashing, fact resolution, validation, data preparation or result projection into DuckDB. **Route:** a focused RFC must bind R/DuckDB placement criteria and parity, identity and fallback gates before subsystem migration. Its inputs include the rule-3 close-review finding that whole-process verification peak grows about 125 MB per million bars at DuckDB retrieval rather than in the fixed-block R encoder. |
| <a id="shorting-leverage-contract"></a>Shorting and leverage contract | **Obligations open** | [Strategy-authoring helpers: Future obligations](rfc_strategy_authoring_helpers_v0_1_8_x_synthesis.md#future-obligations-recorded) | **Trigger:** Palomar constraint expansion or any release claims short, leveraged, hedged or market-neutral helper semantics. **Route:** a dedicated shorting/leverage RFC before the owning ticket cut. Address gross and net exposures and financing. [Joint allocation and internal crossing](../horizon.md#h011) also require [ownership across mandates](#strategy-authoring-api). |
| <a id="cross-asset-accounting-events"></a>Cross-asset accounting-critical events and non-spot accounting | **Obligations open** | [Asset availability Section 16](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#16-future-obligations-recorded); [cost API Section 14](rfc_public_transaction_cost_model_api_v0_1_9_x_synthesis.md#14-future-obligations-recorded); [typed-accounting synthesis Section 9](rfc_typed_accounting_event_boundary_v0_2_3_synthesis.md#9-future-obligations-and-speculative-deferrals) | **Trigger:** crypto, futures, margin, FX or derivatives work needs interest, borrow, funding, settlement or another accounting-critical event or source. **Route:** a focused cross-asset accounting RFC adds explicit typed fields and vocabulary entries and resets the current store schema; it coordinates with instrument and cost policy and does not add generic metadata. |
| <a id="spot-crypto-readiness"></a>Spot-crypto readiness | **Obligations open** | [Three-stage closeout](../../../dev/spikes/crypto-readiness/closeout.md) integrated at `7a4a1025`; [roadmap commitment](../ledgr_roadmap.md#existing-commitments-carried-forward) and [original note](../horizon.md#h084) | The CMC/crypto2 point-in-time top-100 exercise supersedes the smaller BTC/EUR and ETH/EUR prerequisite. Cut 20 covered only fractional-dust consistency, default metric-calendar disclosure and asset-neutral result wording. Cut 44 completed [WS10 precision](#asset-precision-tradability) and the private daily long-only spot replay. **Trigger:** the core v0.3.0 release ships. **Route:** keep the adapter, downloader and proof private in v0.3.0. Make no headline crypto claim and publish no provider rows. After v0.3.0 the separate `ledgr.crypto2` packet owns the [public adapter and survivorship-bias-aware study](../ledgr_roadmap.md#existing-commitments-carried-forward). Apply the [C10 companion guidance](../ledgr_roadmap.md#companion-boundary) to version support, installation and the shared example. The core release can ship independently. |
| <a id="asset-precision-tradability"></a>Cross-asset price precision and tradability | **Closed** | [Accepted synthesis](rfc_asset_precision_tradability_v0_2_3_synthesis.md) (2026-12-11); [Type 1 final review](rfc_asset_precision_tradability_v0_2_3_final_review.md) (PASS after focused confirmation); [maintainer decisions](rfc_asset_precision_tradability_v0_2_3_maintainer_decisions.md); [seed v2](rfc_asset_precision_tradability_v0_2_3_seed_v2.md); [Type 2 response](rfc_asset_precision_tradability_v0_2_3_response.md); [Windows probes](../../../dev/spikes/ws10-precision/probe_findings.md); [rounding and cash-cap spikes](../../../dev/spikes/ws10-precision/rounding_findings.md) | **Implemented by Cut 44 ([tickets](../ledgr_v0_2_3_spec_packet/tickets.yml), [evidence](../../../dev/bench/v0_2_3_cut44_precision/README.md); closed 2026-12-19):** exact OHLC and fill prices (workstream 73), and per-instrument steps through `1e-7` with the represented fractional `add_value` cap (workstream 74, LDG-3348 to LDG-3350); whole-unit sizing and volume are unchanged. Discharged there: the private final-core crypto replay (LDG-3351, PASS on the final kernel after the lot fix LDG-3353; adapter and data stay private), the paired timing record (LDG-3352, every whole-unit cell within its frozen bound) and the private count of decision (16) (no stored price changed). Added by the cut: a whole close takes every lot and leaves the position exactly zero (LDG-3353). Parked, not owed: [fixed-point quantities](../horizon.md#2026-12-19-execution-fixed-point-quantities). The sizing basis and the affordability decision stay with their own rows. |
| <a id="tax-accounting"></a>Jurisdictional tax accounting and after-tax returns | **Parked** | [Cross-Asset Accounting Critical Events](../research/Cross-Asset-Accounting-Critical-Events.md); [Original evidence question](../horizon.md#h025) | The [spot proof](#spot-crypto-readiness) ran. Revisit when evidence for the relevant [accounting events](#cross-asset-accounting-events) can distinguish recorded facts from jurisdictional policy, tax lots and reporting. |
| <a id="benchmark-methodology"></a>Peer benchmark suite and external claim prerequisites | **Obligations open** | [Accepted synthesis](rfc_peer_benchmark_suite_v0_2_3_synthesis.md) (maintainer, 2026-10-28), [Section 5](rfc_peer_benchmark_suite_v0_2_3_synthesis.md#5-open-questions-promoted-to-the-bounded-cuts) and [Section 6](rfc_peer_benchmark_suite_v0_2_3_synthesis.md#6-future-obligations-and-routes); [Amendment 1](rfc_peer_benchmark_suite_v0_2_3_synthesis.md#peer-suite-amendment-1) (fresh peer harness, independent A0); [Type 1 final review](rfc_peer_benchmark_suite_v0_2_3_final_review.md) (Codex, PASS focused round 2; FR1-FR3 closed); [seed v2](rfc_peer_benchmark_suite_v0_2_3_seed_v2.md); [response review](rfc_peer_benchmark_suite_v0_2_3_response_review.md); [executed probe](../../../dev/spikes/peer_suite_response/probe_findings.md); [accepted macro plan WS3](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws3-peer-benchmark-suite-x4-full-scope) | **Completed C1 prerequisite:** [cut 2](../ledgr_v0_2_3_spec_packet/tickets.yml) closed on 2026-10-30 after both independent workstream reviews were accepted. The immutable dense oracle is `cbf25359`; the accepted descriptive [current-tree record](../../../dev/bench/peer_benchmark/records/20261030-current-tree/) is not a later ratio arm or public speed claim. **Trigger:** v0.3.0 integration for internal measurements, then the post-release peer study before external claims. **Route:** [Revision 32](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-32) retains internal parity, performance and worker measurements in WS3 and WS9 for v0.3.0. The external suite and publication move together after v0.3.0. Apply these prerequisites to any [public comparison](../ledgr_roadmap.md#research-series), including blog posts. Publication never gates a package release. [Revision 35](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35) (maintainer, 2026-12-21) places the peer study in the public repository `blechturm/ledgr-bench` and adds one recorded, non-gating PMwR slice under WS3 in v0.3.0; the other obligations below stay here until transferred or explicitly dropped. **Deferred obligations:** full-suite reruns after WS4 and WS8; WS5's labelled flat-ctx recipe migration; each peer's reproducible provisioning and informative native row with a named release-gate owner; complete accepted results and reproducible self-contained Quarto render before external claims; benchmark-manual update with the first cut changing clocks/labels. C1 semantic decisions and WS9a memory baselines remain with their cuts. Peer environments and report work are not added C1 prerequisites. The final WS3 replacement cut retires the old peer driver only after coverage and consumer review, preserving historical records and A0. Obligations remain here until owned by a cut or explicitly dropped by the maintainer. |
| <a id="multi-asset-trade-definitions"></a>Multi-asset trade definitions | **Parked** | [Research index](../research/README.md) | Open with the non-spot accounting arc, before cross-asset trade statistics are claimed. |
| <a id="portfolio-construction"></a>Portfolio construction: optional sizing basis (WS10 / U2) | **Closed** | [Type 1 final review](rfc_portfolio_construction_v0_2_3_final_review.md) (Claude Fable 5, 2026-12-06, PASS; link patch applied); [Decision synthesis](rfc_portfolio_construction_v0_2_3_synthesis.md) (accepted by the maintainer, 2026-12-06); [Seed v2](rfc_portfolio_construction_v0_2_3_seed_v2.md) (Codex, 2026-12-06); [maintainer decisions M1-M3](rfc_portfolio_construction_v0_2_3_maintainer_decisions.md) (accepted 2026-12-06); [Response review](rfc_portfolio_construction_v0_2_3_response_review.md) (Codex, 2026-12-06, RESPONSE_ACCEPTED_AFTER_PATCHES); [Type 2 response](rfc_portfolio_construction_v0_2_3_response.md) (Claude Fable 5, 2026-12-05, ACCEPT_WITH_CHANGES); [Seed v1](rfc_portfolio_construction_v0_2_3_seed.md) (Codex, 2026-12-05); [strategy API D3](rfc_strategy_authoring_api_v0_2_3_synthesis.md#d3-two-ctx-first-target-verbs-with-visible-book-policy); [research UX brief](../ledgr_v0_2_2_spec_packet/research_strategy_ux_brief.md); [eight methods and Momento](../ledgr_v0_2_2_spec_packet/portfolio_method_ux_exercises.md); [five exercised strategies](../../../dev/spikes/portfolio-sizing-basis/probe.R); [NMOF probe](../../../dev/spikes/nmof-probe/probe_findings.md) | **Implemented by Cut 45 ([tickets](../ledgr_v0_2_3_spec_packet/tickets.yml), [evidence](../../../dev/bench/v0_2_3_cut45_sizing_basis/README.md); closed 2026-12-19):** synthesis Sections 2 and 3 as `ledgr_adjust_basis()` and `ledgr_target_adjust(basis = )` on one resolver shared with both bare verbs, which are unchanged; the Section 4 evidence is registered in workstream 75 and the [spec-cut questions](rfc_portfolio_construction_v0_2_3_synthesis.md#6-open-questions-promoted-to-spec-cut) are answered by the cut's decisions (3), (4), (9) and (10). Section 7's routes (sleeves, shorting, precision, cash shortfall, rebalance-with-keep, allocation diagnostics, learned policies, incremental sessions) stay with their records. [Accepted decision bridge](../decisions.md#portfolio-construction). **Trigger fired 2026-10-27:** public historical projection shipped. **Scope set 2026-12-05:** one optional decision-local budget/current-weights basis for selective adjustment, without a new optimizer, rebalance policy, or execution path. The historical held-estimate-exclusion and leaver-default questions (WS44 and Cut 17 decision 19) are inputs, not authority to change those defaults in this cycle. The [v0.3.3 allocation example](rfc_portfolio_construction_v0_2_3_synthesis.md#factor-allocation) reuses Cut 45 under the [factor panel route](#feature-data-projection-follow-ups). Broader sleeves, constraint relaxation and learned policies remain separate. |
| <a id="incomplete-reopen"></a>Verified incomplete reopening and terminal test reuse | **Obligations open** | [Accepted Sections 1-2](rfc_incomplete_reopen_v0_3_0_synthesis.md#reopen) and [verification](rfc_incomplete_reopen_v0_3_0_synthesis.md#verification), 2026-12-27 | **Trigger:** Cut 58 readers integrated. **Route:** M1 before v0.3.0 freeze. Protect prior publication on refused terminal reuse first, then verify incomplete reopening in a second workstream. Keep the [accepted staged checks](../../../dev/audit/m1/reopen/implementation_review.md) separate from the performance RFC. |
| <a id="snapshot-portability"></a>Self-contained snapshots and source integrity | **Obligations open** | [Accepted synthesis revision 2](rfc_snapshot_portability_v0_2_3_synthesis.md), [Type 1 final review](rfc_snapshot_portability_v0_2_3_final_review.md), [Seed v2](rfc_snapshot_portability_v0_2_3_seed_v2.md), [accepted P1–P4](rfc_snapshot_portability_v0_2_3_maintainer_decisions.md), [stage 4 review](rfc_snapshot_portability_v0_2_3_response_review.md), [Type 2 response](rfc_snapshot_portability_v0_2_3_response.md) (Claude Fable 5.2, `ACCEPT_WITH_CHANGES`), [seed v1](rfc_snapshot_portability_v0_2_3_seed.md), [probe](../../../dev/spikes/snapshot_portability/probe_findings.md), [review checks](../../../dev/spikes/snapshot_portability/response_review_probe.R), [WS11 controls](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability) | **Cycle closed 2026-12-21.** The maintainer accepted both framings and revision 2 after `PASS_AFTER_PATCHES` and F1–F5. **Trigger:** v0.3.0 WS11, before claiming portability. **Route:** [Cut 51](../ledgr_v0_2_3_spec_packet/tickets.yml) consolidates [Sections 1 and 3](../decisions.md#snapshot-portability) and [Sections 6–8](rfc_snapshot_portability_v0_2_3_synthesis.md#6-evidence-owed-before-the-claim-o) including the four verification amendments. Keep the combined pre-freeze check, WS12 teaching and WS13 independent handoff with their owners. |
| <a id="run-evidence-authenticity"></a>Run-evidence authenticity | **Obligations open** | [Portable experiments, Section 9 item 1](rfc_snapshot_portability_v0_2_3_synthesis.md#run-evidence-authenticity), accepted 2026-12-21 | **Trigger:** a release commits to authenticating the ledger, config or results, or to making changes to them detectable. **Route:** a separate RFC before making that claim. Snapshot verification alone does not establish run authenticity. Keep that limit in the documentation. Outside v0.3.0. |
| <a id="public-external-sources"></a>Public external sources | **Obligations open** | [Portable experiments, Section 9 item 2](rfc_snapshot_portability_v0_2_3_synthesis.md#public-external-sources), accepted 2026-12-21 | **Trigger:** a release proposes a public API to bind, relocate or rebind an external snapshot source. **Route:** a separate RFC before introducing the API. Internal split-store support and moving an embedded file remain within WS11. No public external-source API in v0.3.0. |
| <a id="strategy-helper-bundles"></a>Declared user strategy-helper bundles | **Closed** | [Independent verification](rfc_strategy_helper_bundles_v0_2_3_final_review_v2.md), [Synthesis revision 2](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md), [Supplementary decisions](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions_v2.md), [Focused Type 2 response](rfc_strategy_helper_bundles_v0_2_3_response_v3.md), [Stage 8 review](rfc_strategy_helper_bundles_v0_2_3_final_review.md), [Historical synthesis draft](rfc_strategy_helper_bundles_v0_2_3_synthesis.md), [Stage 6 decisions](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md), [Type 2 response to the v2 summary](rfc_strategy_helper_bundles_v0_2_3_response_v2.md), [Seed v2](rfc_strategy_helper_bundles_v0_2_3_seed_v2.md), [Stage 4 review](rfc_strategy_helper_bundles_v0_2_3_response_review.md), [extended probe](../../../dev/spikes/strategy_helpers/response_review_findings.md), [Type 2 response](rfc_strategy_helper_bundles_v0_2_3_response.md), [Seed v1](rfc_strategy_helper_bundles_v0_2_3_seed.md), [executed probe](../../../dev/spikes/strategy_helpers/probe_findings.md), [Release commitment](../ledgr_roadmap.md#reusable-r-functions), [WS11 U3 and R4](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-helpers), [research UX brief](../ledgr_v0_2_2_spec_packet/research_strategy_ux_brief.md), [deferred dependency contract](../ledgr_v0_1_7_2_spec_packet/ledgr_strategy_spec.md#10-sweep-dependency-contract), [preflight contract](../contracts.md#contract-strategy-reproducibility) | **Trigger fired 2026-10-27** with v0.2.2. **Committed to v0.3.0 on 2026-12-21.** The maintainer accepted the review framing on 2026-12-21. The maintainer accepted one readable source block for inspection on 2026-12-21. The maintainer accepted the [first charter review](../../../dev/spikes/strategy_helpers/charter_review.md) framing. The maintainer accepted [charter revision 2](../../../dev/spikes/strategy_helpers/charter_v2.md) and its [focused re-review](../../../dev/spikes/strategy_helpers/charter_v2_review.md) framing on 2026-12-21. The [composition spike](../../../dev/spikes/strategy_helpers/composition/README.md) was green for the transition pair. The maintainer accepted the [independent execution review](../../../dev/spikes/strategy_helpers/composition/review.md) framing on 2026-12-21. The maintainer settled the product choices on 2026-12-21. The additional response used a summary only. The synthesis used repository evidence. Stage 8 returned `NEEDS_TYPE_2`. The maintainer accepted the focused response framing and D7–D9 on 2026-12-21. Fresh Claude and Codex sessions produced revision 2 and its verification. **PASS_AFTER_PATCHES**. The maintainer accepted the framing, corrected revision 2 and [U1–U3](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md#helper-decisions-u1-u3) on 2026-12-22. The cycle is closed. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml) was accepted for v0.3.0 on 2026-12-22. No later RFC is required by this decision. **Separate correctness evidence.** WS86 and WS89 verified [MASK-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1) with and without composition. | The [reproducibility decision](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map) supersedes parts of revision 2.
| <a id="native-representation"></a>Native representation, experiment identity and provenance | **Obligations open** | [Session grids, 2026-12-22](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids), [Revision 4, Section 3](rfc_native_representation_v0_2_3_synthesis.md#3-decisions), [proof](rfc_native_representation_v0_2_3_synthesis.md#7-proof-obligations), [version map](rfc_native_representation_v0_2_3_synthesis.md#8-contracts-and-versions-to-amend) and [Section 10](rfc_native_representation_v0_2_3_synthesis.md#10-future-obligations-and-horizon), accepted 2026-12-22 | At [v0.3.0 spec cuts](../ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order) Cut 54 closed identity and PARAM-1. [Cut 55](../../../dev/identity/native-boundary.md) delivered typed experiment records and one complete effective grid per session, explicit access and copied-file proof under [D2](../decisions.md#walk-forward-grid). [Inspection Section 3.3](rfc_inspection_reporting_api_v0_2_3_synthesis.md#33-native-result-fields) settled the public field names on 2026-12-22. [Cut 57](../ledgr_v0_2_3_spec_packet/tickets.yml) delivered sealed inputs, parity evidence and dependency removal. The [D11 probe](../../../dev/spikes/sealed_inputs/README.md) informs review. [Economic ordering](rfc_native_representation_v0_2_3_synthesis.md#15-corporate-action-ordering) and [membership evidence](rfc_native_representation_v0_2_3_synthesis.md#16-membership-evidence) are implemented. The maintainer [accepted the timing misses for Cut 57](../ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition). [WS3 and WS9a](../ledgr_v0_2_3_spec_packet/macro_plan.md#verified-open-follow-up) retain the corrected realistic comparison. At the start of [first-CRAN compatibility work](../rfc_cycle.md#pre-cran-compatibility-policy), settle pinned R bytes versus a ledgr-owned grammar in that policy before release. [Decision index](../decisions.md#native-representation). |
| <a id="inspection-reporting-api"></a>Inspection and reporting API | **Obligations open** | [F1-only verification](rfc_inspection_reporting_api_v0_2_3_final_review_v3.md), [Focused Stage 8](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md), [Stage 8 verification](rfc_inspection_reporting_api_v0_2_3_final_review.md), [Synthesis revision 3](rfc_inspection_reporting_api_v0_2_3_synthesis.md), [Seed v2](rfc_inspection_reporting_api_v0_2_3_seed_v2.md), [Native field register](rfc_inspection_reporting_api_v0_2_3_native_fields.md), [D2](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d2-retain-the-effective-walk-forward-grid), [D1](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d1-a-bounded-hybrid), [Stage 4](rfc_inspection_reporting_api_v0_2_3_response_review.md), [reader checks](../../../dev/spikes/inspection_reporting/probe_findings.md), [Stage 3](rfc_inspection_reporting_api_v0_2_3_response.md), [Seed v1](rfc_inspection_reporting_api_v0_2_3_seed.md), [v0.3.0 scope](../ledgr_roadmap.md#inspection-reporting-ux), [WS11a](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting), [Round 2](../../../dev/audit/ws11a/round2.md), [result reads](../contracts.md#contract-result-read-surfaces), [API naming Section 8](rfc_api_naming_consistency_v0_1_9_5_synthesis.md#8-future-obligations-recorded) | [Stage 9](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#stage-9-acceptance) closed 2026-12-22. [Decisions](rfc_inspection_reporting_api_v0_2_3_synthesis.md#3-decisions), [proof](rfc_inspection_reporting_api_v0_2_3_synthesis.md#7-proof-and-measurement-before-the-cut), [contract map](../decisions.md#inspection-reporting-api), [spec questions](rfc_inspection_reporting_api_v0_2_3_synthesis.md#9-open-questions-promoted-to-the-spec-cut), [handoffs](rfc_inspection_reporting_api_v0_2_3_synthesis.md#10-future-obligations-and-horizon) and [NEWS](rfc_inspection_reporting_api_v0_2_3_synthesis.md#11-disclosures-for-news) bind [revision 57](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-57). The [native cuts](rfc_native_representation_v0_2_3_synthesis.md#17-implementation-record) have landed. Recheck the gallery and parity on the installed native surfaces. [D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d3-separate-reconciliation) resolves the memory escalation, explicit grid name and explanation grouping. [Revision 58](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-58) routed these changes to [Cut 55](../../../dev/identity/native-boundary.md) and measurements to WS9. WS11a retains comparison and broader inspection before WS11b. WS11b settles the by-ID reads, promotion context and identity naming. Apply the [2026-12-28 amendment](rfc_inspection_reporting_api_v0_2_3_synthesis.md#public-workflow-audit) to the same six tasks. Include [indicator discovery](#external-indicator-obligations) and any [family contraction](#public-api-follow-ups). WS12 teaches the reads and sharing limits. WS13 repeats the copied-file proof. [H141](../horizon.md#h141) is speculative. |
| <a id="execution-policy"></a>Execution policy, liquidity and capacity | **Obligations open** | [Cost API Section 14](rfc_public_transaction_cost_model_api_v0_1_9_x_synthesis.md#14-future-obligations-recorded); [OMS synthesis Section 14 liquidity/execution item](rfc_ledgr_oms_seed_synthesis.md#14-future-obligations-on-record); strategy-grammar spike stage 1 (`spike/strategy-grammar` at `55511d2f`); [core extension architecture Section 3.1](rfc_core_extension_architecture_v0_2_3_synthesis.md#31-timing-and-protective-parameters) (2026-11-04) | **Trigger:** before changing the default or the first CRAN release, whichever comes first. [Revision 32](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-32) supersedes the 2026-10-27 timing decision. [Cut 48](../ledgr_v0_2_3_spec_packet/tickets.yml) implemented WS10 disclosure of primary cash refusals in v0.3.0. Scaling and partial fills wait for the policy decision. The spike's nine translated strategies hit 39 `insufficient_cash` rejections across six strategies when sized to full investment at the decision close and filled at the next open. Rejection is all-or-nothing in stable-ID order. At the time of the spike it was visible only in diagnostics. **Route:** one focused RFC.<br>- It decides [OMS synthesis](rfc_ledgr_oms_seed_synthesis.md#13-open-questions-promoted-to-spec-cut) Q16 (cash insufficiency) and Q18 (simulated partial fills), stating each outcome in the OMS lifecycle vocabulary.<br>- It consumes or explicitly re-defers the Section 14 partial-fill, no-fill, volume-clipping and participation-cap obligations.<br>- Separate decision-time limits based on historical average volume from [realised participation](../horizon.md#h058). Preserve the distinction between an infeasible allocation, an authorised [relaxation](../horizon.md#h042) and a constrained fill.<br>- Disclosing the existing refusals needs no RFC.<br>- OMS lifecycle, paper/live and unified-event work remain with `oms-order-lifecycle`. Before any stop, bracket, trailing or other protective-order capability is cut, this route also binds the timing contract and the protective-parameter declaration surface of that Section 3.1. |
| <a id="instrument-master-data"></a>Instrument master, PIT regressors and snapshot administration | **Obligations open** | [Feature projection Section 7](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#7-future-obligations-recorded); [Asset availability Section 16](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#16-future-obligations-recorded); [Observable-data synthesis Section 8](rfc_lean_core_observable_data_v0_2_3_synthesis.md#8-future-obligations-recorded) | **Trigger:** a committed workflow needs identity mutation, PIT regressor facts, provider administration or lineage beyond current contracts. **Route:** the owning data RFC must preserve the accepted PIT and provider boundaries. The External Data And Point-In-Time Regressors RFC is due for [v0.3.1](../ledgr_roadmap.md#pit-inputs), independently of CRAN under the [2026-12-22 amendment](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-scheduling). Apply Section 8 and [PIT correctness by default](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-default) to numeric observations. Apply the [historical evidence requirements](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-revision-evidence) in the [review cases](#pit-review) and [comparative spike](#pit-provider-spike). Cover share-unit compatibility with [equity settlement](#exact-equity-quantity-settlement). Other data families remain conditional. No hold on v0.3.0. |
| <a id="ml-architecture"></a>ML strategy and fitted-imputer architecture | **Obligations open** | [Asset availability Section 16](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#16-future-obligations-recorded); [historical-projection v12 Section 11](rfc_point_in_time_historical_projection_v0_2_x_synthesis_v12.md#11-deferred-work-and-reopening); [decision-focused-learning probe](../ledgr_v0_2_2_spec_packet/decision_focused_learning_ux_probe.md) | Causal history shipped in v0.2.2. **Trigger:** a workflow requires fitted transforms, model identity, refitting or embargo-aware training. **Route:** a focused ML/preprocessing RFC must consume the accepted causality and model-lifecycle obligations. Apply the [R modelling amendment](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#ml-workflows) and the probe's row cutoffs, delayed labels, embargo, refit policy, fitted-artifact identity and solver reconstruction. [v0.3.4](../ledgr_roadmap.md#external-predictions) requires supplied model identity, score lineage and temporal eligibility with external fitting. [v0.4.x](../ledgr_roadmap.md#ml-research) adds managed artifacts, inference reconstruction, refits and fitted preprocessing. Apply safeguards at first use. Follow the [package boundary](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#ml-package-boundary) and [ML4T fitting lessons](#ml4t-fit-lessons). Run the [inference spike](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#inference-spike) and [recurrent fitting comparison](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#policy-fitting) before v0.4.0 architecture acceptance. Feature export and training-frame APIs remain with [projection](#feature-data-projection-follow-ups). Consider [nested robustness](rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#nested-robustness) in v0.4.3 only after separate acceptance. Preserve the [selection identity trigger](#objective-filtered-walk-forward-identity). |
| <a id="public-api-follow-ups"></a>Public API extensions deferred by naming and helper RFCs | **Obligations open** | [API naming Section 8](rfc_api_naming_consistency_v0_1_9_5_synthesis.md#8-future-obligations-recorded); [strategy-authoring helpers: Future obligations](rfc_strategy_authoring_helpers_v0_1_8_x_synthesis.md#future-obligations-recorded) | **Trigger:** streaming results, generic reopen, family contraction or a declarative strategy constructor enters committed scope. **Route:** one focused API RFC for the triggered surface; do not infer it from naming consistency alone. |
| <a id="availability-follow-ups"></a>Availability calendar, provider and live-feed follow-ups | **Obligations open** | [Asset availability Section 16](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#16-future-obligations-recorded); [Cut 7 history-selection handoff](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/strategy_authoring_closeout.md) | **Trigger:** multi-venue calendars, live-feed recovery, broad provider adapters, representation measurement, or a workflow needing more specific current-axis restriction reasons than `target_restricted` enters committed scope. **Route:** the owning focused availability/history-disclosure RFC or charter must consume the applicable accepted handoff. Maintainer decision 2026-11-03: context-frame retirement preserves today's generic `ledgr_history_frame()` `admissibility_reason`; it does not define the richer reason vocabulary. |
| <a id="feature-engine"></a>Feature engine (cost of feature preparation, pluggable adapters, sweep reuse) | **Closed** | [Seed v2](rfc_feature_engine_v0_2_3_seed_v2.md) (Claude, 2026-11-16), applying the [Type 2 review](rfc_feature_engine_v0_2_3_seed_review.md) of [seed v1](rfc_feature_engine_v0_2_3_seed.md) (Codex, REVISE_SEED, F1-F13; probe in [dev/spikes/feature_engine/seed_review_probe](../../../dev/spikes/feature_engine/seed_review_probe/)); measurement in [`dev/bench/v0_2_3_lean_tuning_profile`](../../../dev/bench/v0_2_3_lean_tuning_profile/summary.md) (`feature_steps.R`, `results/feature_steps.csv`) | The maintainer accepted the parent design on 2026-11-16 ([confirmation patches](rfc_feature_engine_v0_2_3_seed_v2_confirmation.md) at `c01e7445`) and the later stages on 2026-11-25. Cut 22 delivered stage 1. Cut 24 delivered the adapter registry (workstream 43) and dropped the direct path after its retention test failed on remeasurement (workstream 44, LDG-3265). See the [stages 2-3 synthesis](rfc_feature_engine_stages_v0_2_3_synthesis.md), [final review](rfc_feature_engine_stages_v0_2_3_final_review.md) and [decision bridge](../decisions.md#feature-engine-stages-2-3). A future feature store remains a separate [placement question](#persisted-data-execution-placement). |
| <a id="sweep-architecture"></a>Sweep architecture (fast large sweeps and simulations with every guarantee kept) | **Parked** | [Macro plan, item f](../ledgr_v0_2_3_spec_packet/macro_plan.md#sweep-architecture-seed) (maintainer, 2026-11-16), clarified in [revision 43](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-43) and [H117](../horizon.md#h117). Inputs include the [R-floor spike](../../../dev/spikes/r_floor/README.md), the [ephemeral-lane spike](../../../dev/spikes/ephemeral_lane/), the WS14 performance checkpoint, section 2 of the fold-core [reading pass list](../../../dev/bench/v0_2_3_cut41_reading_removals/reading/reading_pass_list.md#2-for-the-sweep-architecture-rfc) (Cut 41, 2026-12-13: eleven items on what the stages and a sweep candidate hand each other) | **Trigger:** [WS9 measurements](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc) show a material bottleneck that warrants an architecture decision. **Route:** Use WS3 attribution and any WS9b job-size comparison to distinguish dispatch from repeated candidate work. Measure large grids with WS14 phase clocks. Assess shared initialisation, immutable market and context inputs and individual numerical operations before considering pulse-first execution with concurrent books. Preserve the strategy API, individual callbacks and one economic fold for one or many books. Consider metrics by default and promotion by exact deterministic rerun only for a product reason (WS14). Address single-core cost before worker scaling. Compiled kernels require the maintainer's named decision. **First measurement (maintainer, 2026-11-27):** a real load test, after the switch and outside the parity harness: thousands of candidates; 100 to 500 instruments over several years of daily bars, plus one intraday shape; 1, 2, 4 and 8 workers; implicit preparation against precompute-and-reuse; candidates per second, per-phase clocks, peak memory per worker and in the parent, and worker start-up, compared with the pin and the peer benchmark. [Revision 32](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-32) separates internal measurements from the post-release external comparison. Cut 26's descriptive sweeps (lean 2.99 s for a selected sweep, 3.00 s on two workers of which 0.39 s worker loading; `dev/lean_core/parity/evidence/ldg3274/timing/`) show workers giving no gain at small size. |
| <a id="feature-data-projection-follow-ups"></a>Feature and data projection follow-ups | **Obligations open** | [Feature projection Section 7](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#7-future-obligations-recorded) | **Trigger:** multi-feature windows, training exports, PIT interchange or broader typed event metadata becomes necessary. **Route:** the focused feature, research-export, data-provider or event-schema cycle named by the source. For [v0.3.3](../ledgr_roadmap.md#factor-research), the focused RFC on [factor panels](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#factor-panels) covers populations, historical grouping, deterministic transforms and optional evidence. Exercise the [constrained reference allocation](rfc_portfolio_construction_v0_2_3_synthesis.md#factor-allocation). [v0.3.4](../ledgr_roadmap.md#external-predictions) needs [R data frames and language-neutral interchange](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#training-interchange) with historical row cutoffs, delayed labels, shared splits, embargo eligibility and prediction round trips. Reuse [PIT resolution](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-default) at each original decision cutoff for both panels and training rows. Check [ordered paths and masks](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#policy-panels). Coordinate [model identity](#ml-architecture). |
| <a id="cost-model-follow-ups"></a>Transaction-cost model extensions | **Obligations open** | [Cost API Section 14](rfc_public_transaction_cost_model_api_v0_1_9_x_synthesis.md#14-future-obligations-recorded) | **Trigger:** asymmetric adjustments, stateful tiers, maker/taker, model assignment, cost sweeps or TCA enters committed scope. **Route:** one focused cost or reporting RFC; financing, liquidity and OMS stay with their separate rows. |
| <a id="sweep-persistence-follow-ups"></a>Sweep persistence and retained-return follow-ups | **Obligations open** | [Sweep persistence Section 8](rfc_sweep_artifact_persistence_v0_1_9_x_synthesis.md#8-walk-forward-forward-obligation) and [Section 11](rfc_sweep_artifact_persistence_v0_1_9_x_synthesis.md#11-future-obligations-recorded); [snapshot-verification synthesis Section 9](rfc_snapshot_verification_policy_v0_2_2_synthesis.md#9-future-obligations-recorded) | **Trigger:** per-fold retention, decay layers, cross-sweep comparison, notes, schema migration, lazy projection, or making `ledgr_sweep_open()` a durable-result-only reader by persisting its universe enters committed scope. **Route:** the owning sweep/evaluation RFC must preserve retained-artifact identity and failure semantics; a class-2 `ledgr_sweep_open()` must remove its snapshot-row dependency rather than weaken verification. |
| <a id="strategy-context-preflight"></a>Strategy-context external-helper boundary | **Obligations open** | [Strategy-context Section 8](rfc_strategy_context_surface_v0_2_x_synthesis.md#8-scope-next-step-and-future-obligations); [unchanged approving final review](rfc_strategy_callback_contract_addendum_v0_1_8_10_final_review.md); [implemented inspection boundary](#ctx-frame-retirement) | **Inspection boundary discharged:** Cut 9 removed the prepared views and keeps `ledgr_pulse_features()` and `ledgr_pulse_wide()` as explicit inspection helpers. **Trigger:** a wrapped strategy or estimator design calls arbitrary external helpers. **Route:** external-helper work must bind source capture, recursive preflight, identity, recovery, package dependencies, run restart, worker reconstruction and mutable-state refusal explicitly. Historical-panel ownership remains with the feature/data-projection and ML rows. |
| <a id="ctx-frame-retirement"></a>Context frame retirement and explicit inspection helpers | **Closed** | [Accepted synthesis](rfc_context_frame_retirement_v0_2_3_synthesis.md) (Claude, maintainer acceptance 2026-11-03); [Cut 9 implementation](../ledgr_v0_2_3_spec_packet/tickets.yml) (workstreams 20-21, LDG-3194-LDG-3197); [Type 1 final review](rfc_context_frame_retirement_v0_2_3_final_review.md) (Codex, PASS_AFTER_PATCHES, P1 applied); [current-tree probe](../../../dev/spikes/ctx_frame_views/response_probe.R); [historical probe findings](../../../dev/spikes/ctx_frame_views/probe_findings.md) | Cut 9 implements synthesis Sections 5-7: the four frame fields refuse without aliases; P2 binds one frozen primitive lookup and builds no frame; the two explicit helpers manifest inspection output on demand with one alias source, Daxis order and typed mapped-empty output; readable names are prepared once; no bars helper, frame DSL, helper speed promise, hash, seal or durable context was added. Current behavior is consolidated in the linked contract groups. |
| <a id="per-pulse-durable-records"></a>Per-pulse durable records (pulse-level resume retired; decision trace stored compactly, rebuilt exactly on read) | **Closed** | [Accepted synthesis](rfc_per_pulse_durable_records_v0_2_3_synthesis.md) (Codex; maintainer acceptance 2026-11-03); [Cut 11 implementation](../ledgr_v0_2_3_spec_packet/tickets.yml) (workstream 25, LDG-3206-LDG-3209; [closeout](https://github.com/blechturm/ledgr/blob/ea580bc6b1d345f7aae9e6836b4f12fe94e18afe/inst/design/ledgr_v0_2_3_spec_packet/per_pulse_restart_decoder_closeout.md)); [Type 1 final review](rfc_per_pulse_durable_records_v0_2_3_final_review.md) (independent Codex session, PASS); inputs: [seed v2](rfc_per_pulse_durable_records_v0_2_3_seed_v2.md), [response](rfc_per_pulse_durable_records_v0_2_3_response.md), [response review](rfc_per_pulse_durable_records_v0_2_3_response_review.md); [seed v1](rfc_per_pulse_durable_records_v0_2_3_seed.md) historical | Cut 11 removed pulse-level resume. Nonterminal research runs restart from pulse one. Cut 28 installed terminal writes. [Cut 43](#diagnostic-records) superseded the original row-per-decision codec and closed the LDG-3209 read-cost exception through LDG-3210. Logical explanations survive reopening without strategy execution. See [the worked example](../../../vignettes/survivorship-bias.qmd) and [result reads](../contracts.md#contract-result-read-surfaces). |
| <a id="diagnostic-records"></a>Diagnostic records amendment (D3 terminal writes; event storage for WS17) | **Closed** | [Seed v1](rfc_diagnostic_records_v0_2_3_seed.md) (Claude, 2026-11-09); [Seed v2](rfc_diagnostic_records_v0_2_3_seed_v2.md) (Claude, 2026-12-12; D1, D2, D4, D5 and Section 4; D6 withdrawn; revised 2026-12-13 before review with the validation's memory figures, a changed D4 and a new D8); [Type 2 response to seed v2](rfc_diagnostic_records_v0_2_3_response_v2.md) (Codex, 2026-12-13, Revise before synthesis; brief drafted by Claude and issued by the maintainer; its probe files stay in scratch); [Seed v3](rfc_diagnostic_records_v0_2_3_seed_v3.md) (Claude, 2026-12-13, at the maintainer's request: the validation before commit stays, the store holds events and position anchors in place of hold rows, and the validation's cost follows the stored events); [Type 2 response to seed v3](rfc_diagnostic_records_v0_2_3_response_v3.md) (Codex, 2026-12-13, Revise before synthesis, with a working prototype; brief drafted by Claude and issued by the maintainer; its probe files stay in scratch); [Seed v4](rfc_diagnostic_records_v0_2_3_seed_v4.md) (Claude, 2026-12-13, after the maintainer's disposition that stored position anchors are trusted and checked for consistency with the ledger, not recomputed); [Type 2 response to seed v4](rfc_diagnostic_records_v0_2_3_response_v4.md) (Codex, 2026-12-13, Revise before synthesis with one finding and no further round assumed: the validation takes 0.32 s on the every-pulse run in its prototype; its probe files stay in scratch); [maintainer decisions](rfc_diagnostic_records_v0_2_3_maintainer_decisions.md) (2026-12-13, M1 to M5, recorded by Claude); [synthesis](rfc_diagnostic_records_v0_2_3_synthesis.md) (Codex, 2026-12-13; accepted by the maintainer on 2026-12-13 with three changes, listed in its acceptance note; brief drafted by Claude and issued by the maintainer); [final review](rfc_diagnostic_records_v0_2_3_synthesis_final_review.md) (Claude, PASS with corrections); [Type 2 response](rfc_diagnostic_records_v0_2_3_response.md) (Codex, 2026-11-09; probe paths are dev/spikes/diagnostic_records/type2_probe/); [D3 synthesis](rfc_diagnostic_records_v0_2_3_synthesis_d3.md) (Codex, 2026-11-10; maintainer acceptance 2026-11-10); [D3 final review](rfc_diagnostic_records_v0_2_3_synthesis_d3_final_review.md) (Claude, PASS); [spike closeout](../../../dev/spikes/diagnostic_records/closeout.md) | Maintainer routing of Cut 13 R3 on 2026-11-10 substitutes for the D3 response review only. D3 Sections 1-3 bind no persistent writes during pulse processing, per-pulse in-memory logical commitment and bounded terminal materialization; Sections 5-7 route proof/installation to WS16 and the atomic switch, with tickets.yml taking ownership at cut. Accepted for WS17 on 2026-12-13: D1, D4, D5, D8 and the trace on by default (synthesis Sections 2 to 5, as changed at acceptance), appended to the [per-pulse durable records synthesis](rfc_per_pulse_durable_records_v0_2_3_synthesis.md#amendment-diagnostic-event-storage-ws17). D2 and D3 are implemented; D6 is withdrawn; D7 keeps its separate route. **Implemented by [Cut 43](../ledgr_v0_2_3_spec_packet/tickets.yml)** (workstreams 71 and 72, LDG-3340 to LDG-3344 and LDG-3210; diagnostic codec rule 2, store schema 129; closed 2026-12-17; [evidence record](../../../dev/bench/v0_2_3_cut43_diagnostic_records/README.md)). The four obligations that were open are discharged there: the arithmetic-derived rounding bound of Section 2.3 (Cut 43 decision (5), adopted at the cut's acceptance); partial and interval membership, resolved as the provider resolves them and frozen as proof families; the explanation's anchor lookup (LDG-3343: the anchors where every opening anchor has one opening posting of exactly its quantity, the ledger replay otherwise); and the time and memory record of Section 5 (LDG-3210: one valid paired record, every gate passed). Returned to the maintainer with their records, in that record's findings: sets and interval facts cannot share a universe through the public constructors (4); a changed sealed close on a hold cell is no longer refused by the diagnostic read (6); a cutoff inside a coalesced boundary cannot be asked, so that demonstration of LDG-3343 has no reachable case, and no frozen record shows what its eligibility test protects (7, 9); one test outside the inventory changed its setup (8); the validation checks the anchors before the axis (10). The maintainer accepted the close of the cut on 2026-12-17 with the changed test setups and the validation's order; the cut's closeout in tickets.yml records what was put to him. Not installed: the contract sentence on private transient preparation reuse, because that reuse was not built. Maintainer, 2026-12-12: redesigning the stored trace is in scope for v0.2.3 ([macro plan WS17](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws17-stored-diagnostic-trace-redesign-maintainer-2026-12-12), revision 27); the maintainer declined seed v4's D9 and accepted a slower full-table read (M4, M5); WS17 owns reserved LDG-3210's diagnostic repair since revision 29. LDG-3219's sweep keep rule has its own Cut 13 record. Current behavior is consolidated in the contract groups linked from the [decision bridge](../decisions.md#diagnostic-event-storage). |
| <a id="lean-fold-core"></a>Lean fold core (a lean core grown under `dev/lean_core/` and switched in one cut) | **Closed** | [Accepted synthesis](rfc_lean_fold_core_v0_2_3_synthesis.md) (Codex; maintainer acceptance with amendment A1-A4 and no cap, 2026-11-03); [Type 1 final review](rfc_lean_fold_core_v0_2_3_final_review.md) (independent Codex session, PASS_AFTER_PATCHES; P1 applied); inputs: [seed v2](rfc_lean_fold_core_v0_2_3_seed_v2.md), [response](rfc_lean_fold_core_v0_2_3_response.md), [response review](rfc_lean_fold_core_v0_2_3_response_review.md); [seed v1](rfc_lean_fold_core_v0_2_3_seed.md) historical; evidence in the [R-floor](../../../dev/spikes/r_floor/README.md), [lean-FIFO](../../../dev/spikes/lean_fifo/README.md) and [data-layout](../../../dev/spikes/data_layout/README.md) spikes | Cut 12 delivered the first checkpoint. Cut 28 (workstreams 48 and 49, LDG-3284 through LDG-3293) switched to one engine and deleted the old fold. [Interface Section 19.16](../ledgr_v0_2_3_spec_packet/lean_core_interface.md#1916-the-switch-cut-28) records the switch obligations. The admitted sweep selector uses the [same R kernel](../contracts.md#contract-execution-compiled-accounting). Further native execution requires the [compiled envelope](#compiled-execution-envelope). |
| <a id="lean-core-skeleton"></a>Lean core skeleton (data structures and first checkpoint for WS16; child of the lean fold core synthesis, amendment A1) | **Closed** | [Synthesis](rfc_lean_core_skeleton_v0_2_3_synthesis.md) (Codex; accepted by the maintainer 2026-11-04); [Type 1 final review](rfc_lean_core_skeleton_v0_2_3_final_review.md) (independent Claude session, PASS_AFTER_PATCHES; P1-P3 applied); [Seed v2](rfc_lean_core_skeleton_v0_2_3_seed_v2.md) (maintainer with Claude, 2026-11-04); [response](rfc_lean_core_skeleton_v0_2_3_response.md) (Codex, Type 2, REVISE); [seed v2 review](rfc_lean_core_skeleton_v0_2_3_seed_v2_review.md) (Codex, ACCEPT_AFTER_PATCHES; N1 applied); [response review](rfc_lean_core_skeleton_v0_2_3_response_review.md) (maintainer, framing accepted, 2026-11-04); [maintainer decisions](rfc_lean_core_skeleton_v0_2_3_maintainer_decisions.md) D1-D2 (2026-11-04); [seed v1](rfc_lean_core_skeleton_v0_2_3_seed.md) historical | [Cut 12](../ledgr_v0_2_3_spec_packet/tickets.yml) owned the amended first checkpoint, workstreams 26-28 and LDG-3211 through LDG-3217. Preparation, FIFO and the stage evidence are recorded there. [Cut 28](#lean-fold-core) installed the core. |
| <a id="core-extension-architecture"></a>Core extension architecture (how the lean core is extended toward feature completeness: OMS and order types, short selling and leverage, asset classes, accounting events; child of the lean fold core synthesis) | **Closed** | [Synthesis](rfc_core_extension_architecture_v0_2_3_synthesis.md) (Codex; accepted by the maintainer 2026-11-04); [Type 1 final review](rfc_core_extension_architecture_v0_2_3_final_review.md) (independent Claude session, PASS_AFTER_PATCHES; P1-P5 applied); [Seed v2](rfc_core_extension_architecture_v0_2_3_seed_v2.md) (maintainer with Claude, 2026-11-04); [response](rfc_core_extension_architecture_v0_2_3_response.md) (Codex, Type 2, REVISE); [response review](rfc_core_extension_architecture_v0_2_3_response_review.md) (maintainer, framing accepted); [seed v1](rfc_core_extension_architecture_v0_2_3_seed.md) historical; [Skeleton maintainer decisions](rfc_lean_core_skeleton_v0_2_3_maintainer_decisions.md) D1-D2 (2026-11-04); inputs from the existing corpus: [OMS synthesis](rfc_ledgr_oms_seed_synthesis.md), [execution-policy north star](rfc_execution_policy_pipeline_audit_signal_north_star.md), [typed-accounting synthesis](rfc_typed_accounting_event_boundary_v0_2_3_synthesis.md), the [shorting and leverage](#shorting-leverage-contract), [cross-asset accounting](#cross-asset-accounting-events) and [asset precision](#asset-precision-tradability) rows | The [interface, Section 16](../ledgr_v0_2_3_spec_packet/lean_core_interface.md#16-fixed-boundaries-and-the-five-scenario-check) records the amended Section 4 check. Cut 28 owned the switch. Section 3 handoffs remain with [order lifecycle](#oms-order-lifecycle), [execution policy](#execution-policy), [shorting](#shorting-leverage-contract) and [cross-asset accounting](#cross-asset-accounting-events). [Cut 44](#asset-precision-tradability) delivered the precision work. |
| <a id="lean-core-observable-data"></a>Lean core observable data | **Closed** | [Accepted synthesis](rfc_lean_core_observable_data_v0_2_3_synthesis.md) Sections 1-5 and 8 (Codex, gpt-6.1-sol; maintainer acceptance 2026-11-04); [Type 1 final review](rfc_lean_core_observable_data_v0_2_3_final_review.md) (independent Claude session, ACCEPT_AFTER_PATCHES); inputs: [seed v2](rfc_lean_core_observable_data_v0_2_3_seed_v2.md) (maintainer with Claude), [response](rfc_lean_core_observable_data_v0_2_3_response.md) (Codex, Type 2, REVISE), [response review](rfc_lean_core_observable_data_v0_2_3_response_review.md) (maintainer, framing accepted); [seed v1](rfc_lean_core_observable_data_v0_2_3_seed.md) historical | Cut 12 took the preparation and interface work. The [interface, Sections 15-16](../ledgr_v0_2_3_spec_packet/lean_core_interface.md#16-fixed-boundaries-and-the-five-scenario-check) records the guard and fifth scenario. [Cut 28](#lean-fold-core) switched the core. The [2026-12-22 amendment](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-scheduling) sends Section 8's numeric observations to the [data RFC](#instrument-master-data) for v0.3.1. The lean-core cycle stays closed. |
| <a id="lean-core-pulse-plumbing"></a>Lean core pulse plumbing (where the lean core checks and writes its per-pulse data; child of the lean core skeleton synthesis) | **Closed** | [Seed v2](rfc_lean_core_pulse_plumbing_v0_2_3_seed_v2.md) (maintainer with Claude, 2026-11-06); [seed v1](rfc_lean_core_pulse_plumbing_v0_2_3_seed.md) historical, a proposed amendment to the skeleton synthesis; [response](rfc_lean_core_pulse_plumbing_v0_2_3_response.md) (Codex, Type 2, REVISE); [response review](rfc_lean_core_pulse_plumbing_v0_2_3_response_review.md) (maintainer, D1-D8, 2026-11-06); evidence: `dev/spikes/fold_plumbing/`, `edge_checks/`, `append_validator/`, `strategy_check/`, `write_mode/` | [Synthesis Sections 3-7](rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md#3-exact-skeleton-amendment-r1-r13) (Codex; accepted by the maintainer on 2026-11-06 after the Type 1 final review (PASS_AFTER_PATCHES, patches applied in 0f531a04)); [Type 1 final review](rfc_lean_core_pulse_plumbing_v0_2_3_final_review.md) (independent Claude session, PASS_AFTER_PATCHES). **Route:** WS16 families and WS14a switch own installation, failure-prefix proof, check census and identity change; tickets.yml takes ownership at cut. Final-review disposition is linked here. The fill `mark_age` read-validator gap (Section 8) is decided: the read validator refuses it ([decisions](../decisions.md#fill-mark-age-read-check)). The maintainer settled two spec-cut choices on 2026-11-06: the event limit counts fill events over the run (LR-19) and `checkpoint_every` retires with `execution_mode` (LR-20). D3's accepted [terminal-write amendment](rfc_diagnostic_records_v0_2_3_synthesis_d3.md) supersedes the in-loop chunk/working-storage clauses; per-pulse logical commitment remains. LR-19 and LR-20 are reconciled there. **Implemented by Cut 28** (the switch): the rules ledger is closed (LR-31 last), `db_live` and `checkpoint_every` are retired, and identity rule 6 and store schema 126 ship; [interface Section 19.16](../ledgr_v0_2_3_spec_packet/lean_core_interface.md#1916-the-switch-cut-28). Floor v1 stays frozen as a reference for WS14. |
| <a id="lean-core-whole-planes"></a>Lean core whole planes (prepared data as whole planes with chunked hydration; amends the lean fold core synthesis Section 4, the skeleton synthesis Sections 3 and 5.1, Cut 12 decision (6) and interface Section 12.3) | **Closed** | [Seed v1](rfc_lean_core_whole_planes_v0_2_3_seed.md) (maintainer with Claude, 2026-11-08), accepted by the maintainer on 2026-11-08 as written without a review cycle; evidence: `dev/bench/v0_2_3_ws28_prep_diag/`; installed as dated amendments in the [skeleton](rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-08-whole-planes) and [lean fold core](rfc_lean_fold_core_v0_2_3_synthesis.md#amendment-maintainer-2026-11-08-whole-planes) syntheses | Cut 12 workstream 28 completed whole-plane preparation, chunk-edge checks and the W3 measurement (LDG-3216 and LDG-3217, accepted 2026-11-13 with the recorded measurement disposition). [WS9](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc) retains integrated worker budgets. |
| <a id="lean-core-deletion-readiness"></a>Lean core deletion readiness (classifies every fallback in `lean_core_interface.md` Section 19.10 before the switch; macro plan switch obligations, item 1) | **Closed** | [Seed v2, accepted](rfc_lean_core_deletion_readiness_v0_2_3_seed_v2.md) (2026-11-15); [Type 1 review](rfc_lean_core_deletion_readiness_v0_2_3_review.md) of [seed v1](rfc_lean_core_deletion_readiness_v0_2_3_seed.md) CHANGES_REQUIRED (N1-N8 accepted); [confirmation](rfc_lean_core_deletion_readiness_v0_2_3_confirmation.md) of v2 PASS. Ratio: 2 reviews, 1 correction pass. [Addendum 1](rfc_lean_core_deletion_readiness_v0_2_3_addendum.md) (accepted 2026-11-28) classifies the eight double rules the holistic reviews found (A H7, B H1, B H3); the lot kernels merge in Cut 28. | The switch cut (macro WS14a) applies Section 4 under Section 5, with Q1-Q4 as decided: recorded pin outcomes as the oracle, the scripted old-fold caller list, the setup refusal of unresolved risk parameters, and the contract P2 amendment for the post-risk quantity check. **Implemented by Cut 28** (the switch): the retain, merge and delete classes and addendum 1 are applied (LDG-3287, LDG-3288; the deleted set in `dev/lean_core/parity/evidence/ldg3285/`). |
| <a id="exact-equity-quantity-settlement"></a>Exact equity quantity settlement | **Obligations open** | [Equity-settlement synthesis Section 9](rfc_equity_settlement_post_v0_2_0_2_synthesis.md#9-future-obligations-recorded) | **Trigger:** the next equity-accounting release that claims recipient quantities or basis transfer. **Route:** a dedicated exact-quantity RFC before ticket cut for [v0.3.2](../ledgr_roadmap.md#equity-continuity). Coordinate share units with [v0.3.1](#instrument-master-data). Address atomic parent and recipient changes, mixed cash, fractions, basis, off-axis valuation, failure and replay. Raw prices, fixed-point lot storage and payment-date receivables remain separate questions. |
| <a id="fold-execution-phase-ownership"></a>Fold execution phases and state ownership | **Obligations open** | [Accepted synthesis Sections 3-8 and 11](rfc_fold_execution_phase_ownership_v0_2_2_synthesis.md), implemented by closed Cut 15 Workstream 38; [fold-phase closeout](../ledgr_v0_2_2_spec_packet/fold_phase_extraction_closeout.md) | **R3 discharged:** v0.2.3 Cut 1 LDG-3129 binds one fill-row publication computation (`ledgr_fill_publication_deltas()`) for the canonical R payload builder and db_live writer, names `ledgr_fill_leg_fees()` as the leg-fee projection, and amends [Cost Resolution And Accounting Events](../contracts.md#contract-execution-accounting-events); planner, fold-state and compiled arithmetic are unchanged. **P2 limit consumed:** Cut 9 changed only P2 and context helpers, binding primitives and removing eager frames. **Trigger:** a future native execution proposal. **Route:** the [compiled envelope](#compiled-execution-envelope) consumes the P4 or P3 plus P4 seam, stage profile and live fold return. The fused P3 plus P4 kernel and unified stop-or-abort type remain non-binding horizon items. |
| <a id="typed-accounting-event-boundary"></a>Typed accounting event boundary and storage | **Obligations open** | [Accepted synthesis](rfc_typed_accounting_event_boundary_v0_2_3_synthesis.md) (Claude, maintainer acceptance 2026-10-29); [Type 1 final review](rfc_typed_accounting_event_boundary_v0_2_3_final_review.md) (Codex, PASS_AFTER_PATCHES, P1-P5 applied); [Seed v2](rfc_typed_accounting_event_boundary_v0_2_3_seed_v2.md) (Codex); [Type 2 response](rfc_typed_accounting_event_boundary_v0_2_3_response.md) (Claude); [response review](rfc_typed_accounting_event_boundary_v0_2_3_response_review.md) (Codex); [Seed v1](rfc_typed_accounting_event_boundary_v0_2_3_seed.md) (Codex); [decision bridge](../decisions.md#typed-accounting-event-boundary); [typed-boundary probe and field census](../../../dev/spikes/typed-accounting-boundary/closeout.md) at `269553ca`; redundant-accounting spike at `35adbc2a`; [v0.2.3 macro plan WS7 and WS8](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws7-one-result-reader-and-print-c8) | **Implementation complete:** Cut 11 (workstreams 23-24, LDG-3200-LDG-3205; closed 2026-11-05) implements synthesis Sections 5 and 6: one wide typed ledger, one validator and replay, the named `inline_summary()` exception, schema 125 with unconditional old-store refusal, public `SELECT *` ledger documentation and one rebuild. **Trigger:** a new accounting event or native accounting proposal. **Route:** [cross-asset accounting](#cross-asset-accounting-events) owns additional event kinds. The [compiled envelope](#compiled-execution-envelope) consumes the typed carrier. The companion physical layout is non-binding horizon memory. WS3 and WS9 retain integrated runtime and bounded-memory conclusions. |
| <a id="typed-fold-carrier"></a>Typed fold carrier | **Obligations open** | [Synthesis](rfc_typed_fold_carrier_v0_2_3_synthesis.md) (Codex, 2026-10-30; P1-P3 applied); [Type 1 final review](rfc_typed_fold_carrier_v0_2_3_final_review.md) (Claude, PASS_AFTER_PATCHES); [Seed v2](rfc_typed_fold_carrier_v0_2_3_seed_v2.md) (Claude, 2026-10-30; Section 1 rules on the response); [Type 2 response](rfc_typed_fold_carrier_v0_2_3_response.md) (Codex, ACCEPT_WITH_CHANGES); [Seed v1](rfc_typed_fold_carrier_v0_2_3_seed.md) (Claude); [WS4a carrier probe](../../../dev/spikes/ws4a-carrier-probe/probe_findings.md) and [typed-lots arm](../../../dev/spikes/ws4a-carrier-probe/typed_lots_findings.md); [shape audit](../../../dev/spikes/shape-audit/audit.md); [v0.2.3 macro plan WS4a](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws4-typed-carrier-then-minimal-execution-core-consolidation-c1-m8b) | [Cut 5](../ledgr_v0_2_3_spec_packet/tickets.yml) implemented WS4a. Cuts 6, 7 and 11 consumed the execution, authoring and typed evidence handoffs. Cuts 28 and 43 installed the single core and current diagnostic representation. **Trigger:** a proposal for native lot processing. **Route:** [compiled execution](#compiled-execution-envelope) takes Section 8's native-state requirement. A [focused held-valuation amendment](rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment.md) (Claude, 2026-12-10: a separate P1 record on eligible scheduled skips) was revised after its [Type 2 review](rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment_review.md) (Codex, `CHANGES_REQUIRED`, five findings applied) and [focused confirmation](rfc_typed_fold_carrier_v0_2_3_held_valuation_amendment_confirmation.md) (`PASS_AFTER_PATCHES`, one patch applied); accepted by the maintainer on 2026-12-10 and implemented by Cut 39, kept on 2026-12-11 ([decisions bridge](../decisions.md#held-valuation-record)). |
| <a id="compiled-execution-envelope"></a>Compiled execution envelope | **Obligations open** | [Accounting-core synthesis Section 9](rfc_accounting_core_consolidation_v0_2_0_2_synthesis.md#9-future-obligations-recorded); [typed-accounting synthesis Sections 3.5 and 9](rfc_typed_accounting_event_boundary_v0_2_3_synthesis.md#35-carrier-readers-and-the-memory-exception); [LDG-2992 closeout](../../../dev/spikes/compiled_availability_accounting/closeout.md) (feasibility measured). See the [roadmap direction](../ledgr_roadmap.md#canonical-r-and-native-acceleration). | LDG-2992 demonstrates one-seam parity for a hybrid availability-aware accounting path and workload-dependent speedups, but binds no public or default behavior. **Trigger:** before a release proposes another compiled call site, operation or default. **Route:** a focused compiled-execution RFC must decide the supported envelope, fallback, identity and parity contract using the accepted typed carrier and scaling evidence; it must not recreate accounting JSON or a second event authority. The 2026-10-30 shape audit ([`dev/spikes/shape-audit/`](../../../dev/spikes/shape-audit/audit.md), rows I1 and F10) measured the pre-switch `spot_fifo` path packing and unpacking the whole lot state across every instrument on each pulse with fills: about 18% of that compiled sweep. [LR-25](../contracts.md#contract-execution-compiled-accounting) now routes admitted sweeps through R FIFO. The historical default and macOS proposals ([H030](../horizon.md#h030), [H045](../horizon.md#h045)) cannot qualify a future native implementation. A new proposal needs fresh platform, parity and failure evidence. The RFC must keep lot state native across pulses and take typed columnar input, not a list per fill. Address the [review questions](#compiled-execution-review) for each proposed accelerator. |
| <a id="performance-admissibility"></a>M1 selection and promotion admission (Q1) | **Obligations open** | [§1](rfc_performance_admissibility_v0_3_0_synthesis.md#1-what-can-the-researcher-claim), [§2](rfc_performance_admissibility_v0_3_0_synthesis.md#2-positive-admission-at-both-boundaries-q1), [§8](rfc_performance_admissibility_v0_3_0_synthesis.md#8-independently-reviewable-obligations-for-v030), accepted 2026-12-28 | **Trigger:** Cut 58 and Cuts 59–60 integrated. **Route:** M1 before freeze. Repair the bypass and verify repeats and alternatives independently of rate policy and recovery. |
| <a id="sweep-review-selection"></a>M1 explicit review selection (Q6) | **Obligations open** | [§3](rfc_performance_admissibility_v0_3_0_synthesis.md#3-choose-within-the-review-q6), [§8](rfc_performance_admissibility_v0_3_0_synthesis.md#8-independently-reviewable-obligations-for-v030), accepted 2026-12-28 | **Trigger:** Q1 admission delivered. **Route:** Separate M1 verification of explicit selection from the full ranked population, including audit equality and the original-grid retry conflict. |
| <a id="performance-format"></a>M1 performance, inspection and persistence (Q3 and Q5) | **Obligations open** | [§4](rfc_performance_admissibility_v0_3_0_synthesis.md#4-standard-performance-and-inspection-q3), [§6](rfc_performance_admissibility_v0_3_0_synthesis.md#6-durable-selection-and-retries-q5), [§8](rfc_performance_admissibility_v0_3_0_synthesis.md#8-independently-reviewable-obligations-for-v030), [§9](rfc_performance_admissibility_v0_3_0_synthesis.md#9-open-questions-promoted-to-spec-cut), accepted 2026-12-28 | **Trigger:** Integrated Cut 58 readers and Cuts 59–60 evidence. **Route:** M1 before freeze. Coordinate one current-format transition for four projections, scoring states, stored evidence and audit equality. Resolve the version map at cut preparation. |
| <a id="sweep-export-consistency"></a>M1 retained exports (Q4a and Q4b) | **Obligations open** | [§5](rfc_performance_admissibility_v0_3_0_synthesis.md#5-retained-observations-q4a-b), [§8](rfc_performance_admissibility_v0_3_0_synthesis.md#8-independently-reviewable-obligations-for-v030), accepted 2026-12-28 | **Trigger:** Integrated sweep evidence after Cuts 58–60. **Route:** Separate M1 export correction before freeze. Check wide returns and equity, qualified long histories and trade access. Preserve completed-panel and objective exclusions. |
| <a id="performance-workflows"></a>M1 investigation and public workflows (Q2 and Q6) | **Obligations open** | [§3](rfc_performance_admissibility_v0_3_0_synthesis.md#3-choose-within-the-review-q6), [§7](rfc_performance_admissibility_v0_3_0_synthesis.md#7-walk-forward-and-deliberate-investigation-q2), [§8](rfc_performance_admissibility_v0_3_0_synthesis.md#8-independently-reviewable-obligations-for-v030), accepted 2026-12-28 | **Trigger:** Integrated public workflows under [revision 65](https://github.com/blechturm/ledgr/blob/eb41bc9b50380c12f594e1974cfd902430db1130/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65). **Route:** WS11b checks the six tasks using Q6 as a reference. WS12 teaches verified calls, population provenance, preview scope, statistical eligibility, retention and direct investigation on the frozen API. Repeat integrated checks in WS13. Keep safe retry and verified reopening separate. |
| <a id="investigative-reproduction"></a>Provenance-linked investigation (Q2 follow-up) | **Obligations open** | [§7](rfc_performance_admissibility_v0_3_0_synthesis.md#7-walk-forward-and-deliberate-investigation-q2), [§10](rfc_performance_admissibility_v0_3_0_synthesis.md#10-future-obligations-recorded), accepted 2026-12-28 | **Trigger:** v0.3.1 design intake. **Route:** Bounded spike distinguishing exact reproduction, diagnostic re-execution and changed assumptions. No API or implementation commitment. |
| <a id="objective-filtered-walk-forward-identity"></a>Objective-filtered walk-forward identity | **Obligations open** | [Validation synthesis Section 14](rfc_validation_toolkit_v0_1_9_x_synthesis.md#14-amendment-2026-06-26-maintainer-v0197-business-objective-promotion) | **Trigger:** a walk-forward workflow lets a business objective participate in selection. **Route:** the business-objective completion RFC and its implementation packet must bind session identity before execution. |
| <a id="oms-order-lifecycle"></a>OMS order lifecycle minimum scope and follow-ups | **Obligations open** | [OMS synthesis Section 12](rfc_ledgr_oms_seed_synthesis.md#12-v02x-minimum-scope) and [Section 14](rfc_ledgr_oms_seed_synthesis.md#14-future-obligations-on-record); [core extension architecture amendment](rfc_ledgr_oms_seed_synthesis.md#amendment-maintainer-2026-11-04-core-extension-architecture) (2026-11-04) | **Trigger:** an OMS implementation, paper/live, reconciliation, unified-event or intraday order-storage cycle opens. The [roadmap](../ledgr_roadmap.md#later-direction) retains OMS before paper and paper before live. The v0.3.0 version choice opens none of these cycles. **Route:** the owning spec cut or named follow-up RFC must consume the applicable lifecycle, adapter, reconciliation and storage obligation; the Section 14 liquidity/execution item belongs only to `execution-policy`. The OMS cut also consumes the [core extension architecture synthesis](rfc_core_extension_architecture_v0_2_3_synthesis.md) Section 3 constraints: cross-stream commit, scheduled-skip progress, ordered repeated fills. |
| <a id="validation-toolkit-follow-ups"></a>Validation and walk-forward robustness follow-ups | **Obligations open** | [Validation synthesis Section 12](rfc_validation_toolkit_v0_1_9_x_synthesis.md#12-future-obligations-recorded); [walk-forward Section 12](rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#12-future-obligations-recorded) | **Trigger:** one of the sections' named prerequisites or product demands fires. **Route:** a focused evaluation RFC; shorting-, lineage-, embargo- and benchmark-dependent items wait for their upstream contracts. Start the [private study](rfc_validation_toolkit_v0_1_9_x_synthesis.md#sparse-parameter-study) from v0.3.1. At the [conditional v0.3.5 review](../ledgr_roadmap.md#research-consolidation), decide whether the evidence merits a separate sparse diagnostic RFC. Keep the lattice unchanged. |
| <a id="strategy-callback-follow-ups"></a>Strategy-callback hardening and scalar-index follow-ups | **Obligations open** | [Strategy Callback Addendum: Future obligations](rfc_strategy_callback_contract_addendum_v0_1_8_10_synthesis.md#future-obligations-recorded); [feature-map synthesis Section 7 disposition](rfc_feature_map_read_surface_v0_2_x_synthesis.md#7-future-obligations-and-downstream-consumers) | **Trigger:** a real mutation bug, post-CRAN hardening need, separately authorized compiled core or measurement showing a public `ctx$feature_at(feature_id, idx)` shortcut is necessary beyond `ctx$feature(id, name)` and `ctx$vec$feature(name)[idx]`. **Route:** the named contract-hardening, scalar-index or compiled-callback RFC. Alias-map vector interactions and feature-map vector output are owned by v0.2.2 Cut 7; bulk multi-feature reads were rejected for v1; lookback-window vector access stays with historical projection. |

When a synthesis is accepted, update this pipeline and the
[decision bridge](../decisions.md) in the same acceptance step. The bridge
links here; it does not copy obligation text. At ticket cut, remove each newly
owned obligation from this table because `tickets.yml` becomes its executable
home.

<a id="parameter-decisions"></a>
### Native representation · research handoff and product decisions

[Spike 1](../../../dev/spikes/parameter_identity/README.md) and [Spike 2](../../../dev/spikes/native_persistence/README.md)
were green on their tested inputs. The maintainer accepted both execution
review framings. [Spike 3 revision 2](../../../dev/spikes/canonical_bytes/charter_v2.md)
and [focused framing](../../../dev/spikes/canonical_bytes/charter_v2_review.md)
were accepted with five clarifications. The maintainer accepted its
[execution review framing](../../../dev/spikes/canonical_bytes/review.md).
The [original seed](rfc_native_representation_v0_2_3_seed.md) carries the limits on workload and
fidelity claims, [exploratory batching](../../../dev/spikes/canonical_bytes/serialization_notes.md),
the external reader problem and whether fingerprint inputs need to be
readable. On 2026-12-22 the maintainer resolved Q4 in Section 5. New
sweep and walk-forward candidate-seed derivation may change draws across
the pre-CRAN format break. Preserve deterministic execution and replay
from recorded seeds. No legacy derivation path.

The maintainer accepted the [first charter review](../../../dev/spikes/parameter_identity/charter_review.md)
framing and F1–F6, then the [focused review](../../../dev/spikes/parameter_identity/charter_v2_review.md)
framing and [revision 2](../../../dev/spikes/parameter_identity/charter_v2.md)
with three clarifications. The [Spike 1 execution review](../../../dev/spikes/parameter_identity/review.md)
routes two decisions to the [v0.3.0 representation RFC](#native-representation).
The [maintainer decisions](rfc_native_representation_v0_2_3_maintainer_decisions.md)
settle the product scope below. The [reuse probes](../../../dev/spikes/parameter_identity/prior_art.md)
separate R serialization for private hashing from DuckDB storage.
[Spike 4](../../../dev/spikes/native_reuse/README.md) recovered the exercised
records across two Windows R patches with typed DuckDB rows and header-skipped
v2 serialization for private fingerprints. The [review](../../../dev/spikes/native_reuse/review.md)
passed with findings. The maintainer accepted its framing and resolved
the returned design question in D8. Rebuild all admitted values, including
ordinary vectors, in a fixed form before execution and fingerprinting.
The [follow-up](../../../dev/spikes/native_reuse/probe_review_findings.md)
separates direct delivery, feature-only and empty-record evidence from the
reviewed exchange. Preserve its platform and integration limits.

1. **Equality.** Test both false refusals and silent reuse across routes,
   including signed zero, nested order, scalar names, closures within the
   existing capture boundary and stochastic replay at fixed execution seed.
2. **Recovery.** Verify the admitted domain through a copied store without
   evaluating research code during inspection. The [saved sweep probe](../../../dev/spikes/native_persistence/probe_findings.md)
   and [extension](../../../dev/spikes/native_persistence/probe_findings.md#extension)
   show why unchanged scores and execution seeds are insufficient.

The [Spike 2 review](../../../dev/spikes/native_persistence/review.md)
challenged the need for a custom representation. [Revision 4](rfc_native_representation_v0_2_3_synthesis.md#3-decisions)
accepts typed queryable fields and a separately qualified private fingerprint input.
The [new probe](../../../dev/spikes/canonical_bytes/probe_findings.md) shows
why the stored configuration and the identity projection must stay distinct.
[Spike 3](../../../dev/spikes/canonical_bytes/README.md) found that current
admission refused Latin-1 text equal in R to admitted UTF-8 text. Apply
the accepted admission rules before encoding. Address the [remaining consumers](../../../dev/spikes/canonical_bytes/dependencies.md),
including SQL error translation, validation and random seed derivation.
The slice did not prove recovery from stored rows or complete identity.

<a id="ml-prior-art"></a>
### Prior art for the v0.3.3 panel design

Use the [factor example](../ledgr_roadmap.md#factor-research) to compare
how existing tools handle changing membership, a delayed label and a
revised predictor. Carry the findings into both future RFCs.

- **[Projection](#feature-data-projection-follow-ups).** Study ML4T's
  persistent and date-local panels and Qlib's training and inference
  views. Try the same split membership in rsample, mlr3 and scikit-learn.
  Check which clocks and exclusions survive a round trip.
- **[ML](#ml-architecture).** Compare an ordinary R model, a tidymodels
  workflow and a scikit-learn pipeline. Follow fitted preprocessing
  through a refit. Study Qlib's experiment records and what pins and
  vetiver can recover from a specific version. Record the provenance
  ledgr must still supply. Include [mizu](../horizon.md#h092) in the
  review of inference options. The later spike decides feasibility.

<a id="ml4t-fit-lessons"></a>
### ML4T case studies · fitting and reuse, 2026-12-26

The maintainer routed five lessons into the existing [ML](#ml-architecture)
and [projection](#feature-data-projection-follow-ups) follow-ups. These
examples come from the research code accompanying the book. They add
no dependency or v0.3.0 work.

| Prior art | Question for ledgr |
| --- | --- |
| [Model plan](https://github.com/stefan-jansen/machine-learning-for-trading/blob/a6b773efc8fd20573393764d477b74537fb3b35d/case_studies/research/model_planning.py#L47-L105) and [family dispatch](https://github.com/stefan-jansen/machine-learning-for-trading/blob/a6b773efc8fd20573393764d477b74537fb3b35d/case_studies/research/execution.py#L144-L183) | Which tasks can a family adapter group while preserving individual results and errors? |
| [Fold-major loop](https://github.com/stefan-jansen/machine-learning-for-trading/blob/a6b773efc8fd20573393764d477b74537fb3b35d/case_studies/utils/linear.py#L1394-L1436) | How much memory does the [one-fold fallback](rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#fit-recovery) save compared with independent GPU batches? |
| [Training and prediction keys](https://github.com/stefan-jansen/machine-learning-for-trading/blob/a6b773efc8fd20573393764d477b74537fb3b35d/case_studies/utils/registry/specs.py#L128-L190) | Can a [new scoring window](rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#prediction-identity) use the same fit without confusing its outputs? |
| [Checkpoint schedule](https://github.com/stefan-jansen/machine-learning-for-trading/blob/a6b773efc8fd20573393764d477b74537fb3b35d/case_studies/research/model_planning.py#L135-L168) | When can [several alternatives](rfc_asset_availability_point_in_time_universes_v0_1_9_8_synthesis.md#fit-checkpoints) share one training path? |
| [Fold completion](https://github.com/stefan-jansen/machine-learning-for-trading/blob/a6b773efc8fd20573393764d477b74537fb3b35d/case_studies/research/recovery.py#L148) and [restart](https://github.com/stefan-jansen/machine-learning-for-trading/blob/a6b773efc8fd20573393764d477b74537fb3b35d/case_studies/utils/deep_learning.py#L1655-L1669) | Can [recovery](rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#fit-recovery) skip each verified fit despite a change in batch order? |

<a id="documentation-review"></a>
### Documentation roles and checks for R2

> **Accepted 2026-12-26.** The [R2 synthesis](rfc_documentation_roles_v0_2_3_synthesis.md) with [M1–M7](rfc_documentation_roles_v0_2_3_maintainer_decisions.md) answers these questions. Its D1 makes [seed v2's dispositions](rfc_documentation_roles_v0_2_3_seed_v2.md#7-article-disposition) the WS12 working map and supersedes the destinations below. M6 supersedes the `.Rbuildignore` exclusion check.

[Revision 47](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-47) adopts
[Diátaxis](../vignette_styleguide.md#article-roles) as the editorial rule.
The map below was input to the [Type 2 review](#documentation-roles-pin-reset).
Use the accepted dispositions above for WS12.
Review the current tree against the [Documentation Contract](../contracts.md#documentation-contract)
before changing article placement or retiring a check. The existing contract
applies until amended.

- **What can a reader verify?** Apply [revision 49](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-49)
  in the existing homepage review. Do the README and pkgdown introduce
  the research use and supported scope in plain prose without a slogan?
  Follow the link to the saved example. Can a reader tell what the
  strategy requested, what happened and which evidence supports the
  explanation? Distinguish inspecting a record from rerunning code or
  judging investment merit. Retain the description of the deterministic
  core and its adapters to other R packages. Leave the exact wording
  to WS12.
- **Where does the reader start?** Trace one small example from Quickstart
  through a strategy edit, portfolio targets and Reading a Run. Can a reader
  find the next task and the precise function contract from each step?
  Keep core help and essential tutorials usable from an installed package
  without a browser, credentials or a visit to an external site.
- **Which page owns the answer?** Assign each page a primary job. Tutorials
  teach a workflow, how-to guides solve a task, concepts explain why and
  help specifies behaviour. Keep design rationale in the design records.
  Consider pkgdown-only articles for optional depth. Map each retired topic
  to its replacement and check installed paths, rendered links and anchors.
  Keep one executable source per example and regenerate rendered copies.
- **What ships offline?** Start with roughly 8–12 essential installed
  guides as a review estimate. Follow the workflow and all contractual
  links even if that changes the count. There is no quota or cap.
  Check the source archive separately from what R installs. For site-only
  depth under `vignettes/articles/`, verify exclusion in `.Rbuildignore`.
  Review the cost of Markdown twins here. Keep the current generation
  and freshness checks until an explicit change is agreed.
- **Which installation did the reader use?** Outside the checkout, in
  clean sessions without `pkgload::load_all()`, try the advertised paths.
  For an archive built with vignettes check `vignette(package = "ledgr")`,
  named lookups and `system.file("doc", "quickstart.html", package = "ledgr")`.
  Inspect actual content and links from Rscript. For a GitHub installation
  without built guides, check `?ledgr` and directions to a build with
  vignettes. Distinguish these routes in README and help. Describe a CRAN
  route only when available.
- **What would a broken example look like?** Recount the audit's checks.
  Exercise the installed candidate in a clean session. For the portable
  example, detect a changed fill or wrong reason for the missed purchase
  after reopening. Try a deliberately wrong expectation to check detection.
  For how-to guides, check the task result. For explanations, check
  the example that distinguishes the competing interpretations.
  For reference, verify the documented rules against the public API.
  Move normative assertions to reference and behaviour tests before
  relaxing incidental prose or output pins. Preserve required wording,
  claim limits and article execution.
- **Can a reader reproduce a dated result?** For optional external examples,
  identify the ledgr tag, source revision, dependencies, input vintage and
  seed where relevant. Label project helpers and optional packages separately
  from public ledgr calls. Prefer a small redistributable fixture and link
  to matching help. Frozen output alone cannot establish reproducibility.
  The [research series](../ledgr_roadmap.md#research-series) can reuse these
  examples. Its publication and the availability of external sites are
  outside the release checks.

<a id="r2-article-map"></a>
#### R2 working map of article destinations

At `b23e039` there are 26 top-level Quarto sources and two under
`vignettes/articles/`. Recheck the list against the frozen API. Each row
links a source to a proposed reader question, prerequisite, destination,
help topic and concept to explain or link. **Installed** includes a
guide in the full offline build. **Site** suggests optional depth on
pkgdown. **Keep URL** preserves the [essay route](../ledgr_roadmap.md#teaching-scope).
These are review choices, independent of the page's job. R help owns
reference throughout. Maintain this table in R2 without a second registry.

| Current source | Primary job and reader question | Assumes | Proposed destination | Help topic | Related explanation |
| --- | --- | --- | --- | --- | --- |
| [quickstart](../../../vignettes/quickstart.qmd) | Tutorial · Why did one purchase fill and another fail? | Installation | Installed · inspect, build and reopen | `ledgr_run_open` | Decision and execution times |
| [strategy-development](../../../vignettes/strategy-development.qmd) | Tutorial · How do I edit the rule? | Quickstart | Installed · Strategy Basics | `ledgr_strategy_context` | Intent versus execution |
| [strategy-authoring-tools](../../../vignettes/strategy-authoring-tools.qmd) | Tutorial · How do I size and adjust holdings? | Strategy Basics | Installed · Portfolio Targets, with stateful patterns on site | `ledgr_target_rebalance` | Reserved holdings and budgets |
| [metrics-and-accounting](../../../vignettes/metrics-and-accounting.qmd) | Tutorial · How do I trace a decision to the ledger? | Portfolio Targets | Installed · Reading a Run | `ledgr_results` | Actual fills and valuation |
| [data-input-and-snapshots](../../../vignettes/data-input-and-snapshots.qmd) | How-to · How do I seal my own bars? | Quickstart | Installed · data import | `ledgr_snapshot_from_df` | Adjusted prices and units |
| [indicators](../../../vignettes/indicators.qmd) | How-to · How do I declare and inspect a feature? | Strategy Basics | Installed · include a TTR example | `ledgr_feature_map` | Warmup and history dependence |
| [ttr-indicators](../../../vignettes/ttr-indicators.qmd) | How-to · How do I use a TTR bundle? | Indicators | Merge example into Indicators after contract change | `ledgr_ind_ttr` | Readiness by output |
| [custom-indicators](../../../vignettes/custom-indicators.qmd) | How-to · How do I supply a custom calculation? | Indicators | Site · custom features | `ledgr_indicator` | Causality and missing inputs |
| [causal-history](../../../vignettes/causal-history.qmd) | How-to · How do I read a usable window? | Sealed snapshot | Installed · causal history, then link to PIT inputs | `ledgr_history_frame` | Carried inputs and vintages |
| [point-in-time-inputs](../../../vignettes/point-in-time-inputs.qmd) | How-to · How do I supply dated facts? | Causal history | Site · PIT preparation, keep essential setup offline | `ledgr_facts` | When a fact becomes knowable |
| [missing-data-and-sessions](../../../vignettes/missing-data-and-sessions.qmd) | How-to · How do I investigate a missing bar? | Dated facts | Installed · consider combining with causal history | `ledgr_run_explain` | Halts and stale marks |
| [risk-and-cost](../../../vignettes/risk-and-cost.qmd) | How-to · How do I apply constraints and fees? | Portfolio Targets | Installed · risk and costs | `ledgr_risk_chain` | Intent and execution policy |
| [execution-semantics](../../../vignettes/execution-semantics.qmd) | Explanation · Why can a target go unfilled? | One run | Reading a Run plus linked explanation | `ledgr_timing_next_open` | Affordability and price basis |
| [metric-contexts-and-conventions](../../../vignettes/metric-contexts-and-conventions.qmd) | Explanation · Why can the same run give different metrics? | One run | Reading a Run comparison and help | `ledgr_metric_context` | Cadence and annualisation |
| [research-workflow](../../../vignettes/research-workflow.qmd) | Tutorial · Which step follows a single run? | Quickstart | Route through article index and installed package help | `ledgr_experiment` | Iteration versus evaluation |
| [sweeps](../../../vignettes/sweeps.qmd) | How-to · How do I compare and promote candidates? | One inspected run | Installed · sweeps | `ledgr_sweep` | Selection bias |
| [selection-integrity](../../../vignettes/selection-integrity.qmd) | Explanation · Why might the winner disappoint? | Sweeps | Site · link from the installed selection example | `ledgr_dsr` | Multiple trials |
| [walk-forward](../../../vignettes/walk-forward.qmd) | How-to · How do I evaluate a rule on held-out periods? | Sweeps | Installed · walk-forward | `ledgr_walk_forward` | Dependent folds |
| [experiment-store](../../../vignettes/experiment-store.qmd) | How-to · How do I copy and reopen the evidence? | One run | Installed · store handoff | `ledgr_run_list` | Whole-file disclosure |
| [reproducibility](../../../vignettes/reproducibility.qmd) | How-to · How do I repeat this run? | Store handoff | Installed · scripts, link to advanced package example | `ledgr_strategy_preflight` | Captured code and dependencies |
| [leakage](../../../vignettes/leakage.qmd) | Explanation · How can future data enter a signal? | Indicators | Site · retain prevention advice offline | `ledgr_feature_contract_check` | Limits of causal checks |
| [minimum-variance](../../../vignettes/minimum-variance.qmd) | Tutorial · How do I turn an estimate into targets? | Causal history and sizing | Site · worked example | `ledgr_align_weights` | Estimation exclusions and sales |
| [survivorship-bias](../../../vignettes/survivorship-bias.qmd) | Explanation · How can the universe change the result? | Membership data | Site · worked example | `ledgr_facts` | Held leavers and selection bias |
| [corporate-action-cash](../../../vignettes/corporate-action-cash.qmd) | How-to · How do I check a cash distribution? | Reading a Run | Site · cash events | `ledgr_corporate_action_summary` | Price basis and double counting |
| [corporate-action-adapter-authoring](../../../vignettes/corporate-action-adapter-authoring.qmd) | How-to · How do I map provider events? | Cash events | Site · adapter authoring | `ledgr_facts` | Event timing |
| [research-to-production](../../../vignettes/research-to-production.qmd) | Explanation · What does a research run establish? | One run | Keep URL · retain claim limits locally | `ledgr_run_info` | Research and deployment |
| [articles/who-ledgr-is-for](../../../vignettes/articles/who-ledgr-is-for.qmd) | Explanation · Does ledgr suit my research? | None | Keep URL · summarise on homepage | `ledgr-package` | Supported uses |
| [articles/why-r](../../../vignettes/articles/why-r.qmd) | Explanation · Why use R here? | None | Keep URL · background | `ledgr-package` | Strategy authoring |

Review the [discovery paths](../contracts.md#contract-documentation-discovery)
before renaming files. Prefer a title change when the installed name
still works. [Indicator teaching](../contracts.md#contract-documentation-indicators)
currently requires installed `ttr-indicators`. Resolve TR-1 and the
filename and title checks before merging it. Trace both the old
`ttr-and-adapter-indicators` redirect and the current URL to the final
destination. Preserve the [executed strategy and history examples](../contracts.md#contract-documentation-strategy-context)
and [required disclosures](../contracts.md#contract-documentation-terminal-disclosure)
when redistributing content. If moving a guide breaks an essential offline
task, keep it installed or move that task into a retained guide first.

<a id="pit-review"></a>
### PIT input review

Use these cases in the [External Data And Point-In-Time Regressors RFC](#instrument-master-data)
to test [PIT correctness by default](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-default).
For v0.3.1 apply [Amendment 4, 2026-12-23](rfc_lean_core_observable_data_v0_2_3_synthesis.md#pit-revision-evidence).
The existing execution and accounting boundaries stand.

- **Late amendment.** Q1 revenue of 100 and Q2 revenue of 120 are known
  in August. A September amendment raises Q1 to 105. The latest quarter
  remains Q2. Growth at the September decision becomes 14.29%, while the
  August feature remains 20%. Repeat with shuffled filings, a missing
  quarter and issuers on different fiscal calendars. Reject conflicting
  versions whose precedence cannot be established. At the same September
  cutoff, a comparison with Q1 as originally reported still gives 20%.
- **Incomplete history.** Give one source an original and a final value,
  another the dated intermediate revision as well. At a cutoff between
  revisions, require evidence for the selected interpretation. The first
  source can support the original without proving the intermediate value.
  Repeat with a vendor correction and a changed mapping under the same
  filing identifier. Reopen the earlier capture independently.
- **Independent fields.** Release earnings before the open and equity
  later. At a synthetic cutoff between publication and the open, only
  earnings are visible and the opening quote stays hidden. Exercise the
  reader without adding a pulse. Compare a date-only filing before a
  holiday, an assumed release lag and an unknown publication time.
  Adding a macro release between pulses must leave the pulse sequence,
  execution opportunities and quotes unchanged. Place SEC acceptance
  before the close, dissemination and vendor delivery after it, and local
  acquisition the next day. Neither public nor vendor availability permits
  use at that close. Repeat with missing timestamps.
- **Partial filing.** Change one field, introduce a second and omit an
  unchanged third. Check each side of the filing cutoff. Compare an
  explicit zero with a provider default of uncertain origin. Appending
  the filing must not reveal the new field through earlier absence reasons.
- **Derived quarter.** Reconstruct Q4 revenue from a full year and nine
  months. Change one input later and check the original feature vintage.
  Try a recast annual total against unrecast interim figures, different
  currency scales and a 53-week year with a normalised period key.
  Explain any refusal. Check that a current vendor ratio cannot leak
  through a historical read of its components.
- **Carry and withdrawal.** Contrast a gap, a known missing value, an
  expired value and a published exclusion. A withdrawal blocks carry
  only once known. Check that later eligible evidence restores coverage.
  Include a split between filing and decision. Prove compatible units
  or explain why the valuation ratio is unavailable.
- **Reproduction.** Append a future revision and compare earlier reads,
  missingness, derived values and decisions. Mutate the caller's inputs
  after sealing and verify the sealed run is unchanged. Compare the same
  cutoffs in a run, sweep and walk-forward window, including a filing
  before the window starts. Reopen the original run without the provider
  or strategy and recover the same evidence.

<a id="pit-provider-spike"></a>
### v0.3.1 comparative spike · Sharadar SF1, StockFit and the ML4T workflow

Before accepting the [data RFC](#instrument-master-data), run a bounded
comparison under the [spike protocol](../spike_protocol.md). Can one
cutoff-bound reader answer the same historical question from either
representation and explain when the evidence runs out?

Probe first whether each source identifies the same issuer, field,
fiscal period and basis. If the inputs cannot be aligned, stop that
comparison and record the missing evidence. Do not treat a mismatch in
definitions as a revision error. Build the smallest runnable comparison
before fixing expected results.

- Keep [Sharadar SF1](https://sharadar.com/docs/fundamentals) as the
  primary reference. Separate filing-dated AR observations from
  period-indexed MR values. Check what survives same-day catch-up
  filings. Never splice today's MR values into earlier AR rows.
- For [StockFit](https://developer.stockfit.io/blog/point-in-time-fundamentals-api),
  expand the normalised statements' per-fact `sources` and `before`
  chains once at ingestion. Check first appearances, changes in ordinary
  filings as well as amendments, and reconstructed quarters. Compare
  `acceptedAt` with evidence of delivery. Check `derived` fields and
  the unadjusted share basis requested with `splitAdjust=false`. Contrast
  the [raw as-reported endpoint](https://api.stockfit.io/docs/reference/v1/financials/as-reported)
  with the statement trail. Do not assume equivalent history from its name.
- Append a later filing to each history. Diff earlier values, absence
  reasons, derived features and decisions at unchanged cutoffs. Require
  invariance when the new filing adds no earlier eligible information.
- Draw a small sample from GE and 3M recasts, Apple amendments and
  concept changes, ServiceNow's split, Costco's irregular periods,
  a late filer and a 10-K/A. Check both mappings against the original
  SEC filings at matched cutoffs. Report what each can establish, which
  assumptions were needed and which questions remain unanswered.

**Compare research workflows.** Run the [late amendment and incomplete
history cases](#pit-review) through the ledgr prototype and an idiomatic
ML4T workflow. Give both the same synthetic filings, cutoffs and questions
about original and latest knowable values. Pin the versions and use
ML4T’s [revision selector](https://github.com/ml4t/data/blob/8b221fa6de9fad7ec63eafd973858d12b708a23b/src/ml4t/data/core/revisions.py)
and [auxiliary data support](https://github.com/ml4t/backtest/blob/5b796f69eaf4e04164afa8e97ef04b558d7b0052/docs/user-guide/strategies.md#read-a-frozen-auxiliary-source)
where applicable. Include upstream preparation in both workflows.

Append the amendment and recheck earlier decisions. Compare values and
reasons for absence at each cutoff. Report three things side by side.

- How much code must the researcher write? Separate reusable adapter
  work from logic repeated for each strategy.
- Which checks does the framework enforce and which must the researcher
  supply to select the right period, resolve revisions and detect gaps?
- After reopening the saved experiment without the provider or strategy,
  can the researcher recover the selected filing, timing evidence and
  inputs to growth, or explain why a value was unavailable?

Record equivalent results and limitations on either side. Separate gaps
in the source history from differences in framework behaviour.

<a id="pit-agent-adapter"></a>
**Independent agent experiment.** Can a fresh coding agent add a third
fundamentals source using only the documented public interface? Once the
two reference mappings run, check that the proposed public calls can
take a synthetic example through ingestion, sealing and a historical read.
If a private call is essential, stop and record the gap for the data RFC.

Give an agent uninvolved in either mapping only the public API docs,
adapter guide, conformance checks, synthetic Sharadar and StockFit
examples and a third synthetic feed with its own format and field guide.
Withhold private code, design discussions and reviewer cases. Ask for
a runnable adapter, a short usage example and a statement of supported
history and limitations. Keep ledgr and the checks unchanged. Record
the first unaided result before offering any help.

Have an independent reviewer replay the [PIT cases](#pit-review) with
unseen variations on a late amendment and a missing revision. Compare
values, absence reasons and filing evidence at matched cutoffs after
reopening the saved run. Check that the adapter flags ambiguous timing
instead of inferring delivery from filing acceptance. Record time spent,
human interventions and unsupported assumptions. Distinguish gaps in the
guide or public API from implementation errors and questions only the
provider can answer. Feed the findings into the RFC and the
[extensibility discussion](../horizon.md#h133). A third production
adapter and a new release gate are outside scope.

Use synthetic fixtures for public checks. Keep credentials and licensed
rows private. Separate synthetic results, documentation claims and
authorised empirical checks. If access or retention rights limit a
comparison, report that part as inconclusive. No subscription, provider
agreement or public adapter is a prerequisite for release. Feed the
protocol's runner, diff check, demonstrated failure and short closeout
into the RFC. The existing fold and v0.3.0 scope stand.

### Compiled execution review

Use these questions when the [existing trigger](#compiled-execution-envelope)
fires. They guide the future RFC under the [roadmap](../ledgr_roadmap.md#canonical-r-and-native-acceleration).
They open no cycle and add no release gate.

- **Need and maturity.** Which research workflow remains constrained after
  removing repeated work and optimising R? Name the operation, its economic
  assumptions and the state it owns. Show how a relevant feature change
  preserved its interface or why the arithmetic is independent of likely
  changes. Consider repeated fills, short positions, corporate actions,
  intraday timing and new asset classes where relevant.
- **Alternatives and ownership.** Compare current optimised R, generation
  from readable R and handwritten native code. Document reasons for
  excluding an option without a prototype. Account for duplicate logic,
  wrappers, build tools, platform support, debugging and ongoing tests.
  Include the [maintenance history of spot FIFO](../horizon_archive.md#open-036).
  The [existing FIFO decision](rfc_lean_fold_core_v0_2_3_synthesis.md#3-fifo-and-position-facts-d2-q4)
  retains `cpp11` and requires a separate decision to change course.
- **Measured benefit.** Report the operation's share of baseline wall time
  and the change in end-to-end time on a representative workload. Include
  packing, allocation, transfer and reconstruction. Check other affected
  workloads and explain any peak memory regression. A baseline share of
  15–20% and a 10–15% reduction in total time are illustrative figures
  only. Justify the decision by the workload's importance, frequency,
  measurement noise and maintenance cost.
- **Proof and withdrawal.** Define eligibility before mutation, including
  when to use R and when to refuse. Compare results, evidence, failures
  and rollback against canonical R on supported platforms using the
  contract's exactness and tolerance rules. Fail closed on divergence.
  Explain how to narrow or retire the accelerator while preserving the
  economic fold, identity rules and the ability to ship new capabilities
  in R. Decide any default change separately.
