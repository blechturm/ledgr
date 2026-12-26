# Inspection and reporting · Maintainer decisions

2026-12-22 · Stage 6 product decision taken before Stage 5 to guide the redraft.
The maintainer accepted the [Stage 3 framing](rfc_inspection_reporting_api_v0_2_3_response.md)
and chose [alternative C](rfc_inspection_reporting_api_v0_2_3_response_review.md#compare-the-same-work)
after the comparison of current workflows and the roadmap.

## D1. A bounded hybrid

Use a reusable `summary(bt)` and a named `what` selector for a focused part
of that overview. A topic qualifies when the overview needs the value, a
researcher benefits from obtaining it alone and the focused call can return
the same value without computing the overview. Keep separate operations for
keyed lookups, calculations, independent audits and collections. Adding a
feature creates no automatic entitlement to a topic or export.

| Retire as a public export | Replacement |
| --- | --- |
| `ledgr_run_completion(bt)` | `summary(bt, what = "completion")` |
| `ledgr_valuation_summary(bt)` | `summary(bt, what = "valuation")` |
| `ledgr_corporate_action_summary(bt)` | `summary(bt, what = "actions")` |

Include `summary(bt, what = "sizing")` for the existing sizing evidence.
Each value has one producer. Retain the focused validation and read boundaries.
Update callers, tests and guidance together when implemented. No compatibility
aliases. The decision retires exactly these three exports. It leaves the
[existing result and explanation paths](../contracts.md#contract-result-read-surfaces)
and other exports in place.

A keeps clear signatures but makes every new focused part a separate name.
B encourages unrelated reports and their arguments to accumulate in one
method. C gives a researcher one place to look for an object's summary and
keeps the cost of a focused read independent of the full overview.
The exception for completion in [v1](rfc_inspection_reporting_api_v0_2_3_seed.md#L85-L94)
would leave two public routes for that same request.

D1 binds pending design and implementation. [Seed v2](rfc_inspection_reporting_api_v0_2_3_seed_v2.md)
proposes the detailed shapes, disclosures and verification. The maintainer
has not accepted those proposals by choosing C. Current contracts remain in
force until amended. No cut, ticket or package change is authorized here.

## D2. Retain the effective walk-forward grid

2026-12-22 · The maintainer chose **B** in [Stage 7, Choice 1](rfc_inspection_reporting_api_v0_2_3_synthesis.md#6-choice-for-the-maintainer)
for v0.3.0. A colleague opening the file must be able to recover the
effective strategy and feature settings for every admitted candidate,
including those never selected. Labels and scores alone cannot reveal whether
neighbouring settings performed similarly. The [copied-file evidence](../../../dev/audit/ws11a/round2.md#L140-L143)
shows the gap.

Store one grid per session in the existing native parameter relation and
provide explicit, read-only access. Keep the payload out of ordinary reads.
The [native amendment](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) records ownership, publication,
verification and cost measurement. The test run remains the authority for
what actually executed. Never invent held-out results for unselected candidates.

This adds no rejected-candidate traces, strategy evaluation on read, automatic
migration or general experiment administration. The public spelling remains
open. Choosing B settles this question alone. The maintainer accepted the
Stage 7 framing on 2026-12-22. See [Stage 9](#stage-9-acceptance) for closure.

### D2 change table

This table belongs to [native Section 13](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids).
All other provisions of revision 4 stand.

| Target/address | Disposition | Replacement/retained | Scope |
| --- | --- | --- | --- |
| [Native synthesis Section 3.4](rfc_native_representation_v0_2_3_synthesis.md#34-parameter-relation--q3) | amended | [Section 13](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) | Add session grid candidates to the owners. Selected extraction still reads the test run. |
| [Section 3.5](rfc_native_representation_v0_2_3_synthesis.md#35-draws-duplicates-and-replay--q4) | unchanged | [Section 3.5](rfc_native_representation_v0_2_3_synthesis.md#35-draws-duplicates-and-replay--q4) | Effective pair, duplicate refusal, grid identity and seeds. |
| [Section 3.6](rfc_native_representation_v0_2_3_synthesis.md#36-experiment-records-and-results) | amended | [Section 13](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) | Additional experiment evidence independent of the text replacements. |
| [Section 3.8](rfc_native_representation_v0_2_3_synthesis.md#38-release-boundaries--q5) | amended | [Section 13](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) | Deliver grid persistence and access with records in native cut 2. |
| [Section 7](rfc_native_representation_v0_2_3_synthesis.md#7-proof-obligations) | amended | [Section 13](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) | Extend the existing layout and copied-file proofs. |
| [Section 8](rfc_native_representation_v0_2_3_synthesis.md#8-contracts-and-versions-to-amend) | amended | [Section 13](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) | Include the new evidence in the planned format changes. |
| [Section 9 item 2](rfc_native_representation_v0_2_3_synthesis.md#9-open-questions-promoted-to-spec-cut) | unchanged | [Section 9 item 2](rfc_native_representation_v0_2_3_synthesis.md#9-open-questions-promoted-to-spec-cut) | The actual test run owns its execution inputs. |
| [Section 11](rfc_native_representation_v0_2_3_synthesis.md#11-disclosures-for-news) | amended | [Section 13](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) | Disclose what copying a session shares. |

## Stage 9 acceptance

On 2026-12-22 the maintainer accepted the [F1-only framing and PASS](rfc_inspection_reporting_api_v0_2_3_final_review_v3.md)
and [synthesis revision 3](rfc_inspection_reporting_api_v0_2_3_synthesis.md#3-decisions). The
[previous round](rfc_inspection_reporting_api_v0_2_3_final_review_v2.md) cleared F2–F5. This
closes the cycle. Statements awaiting review or acceptance in the frozen
synthesis and register describe their status when drafted. The hashes in
the final two reviews identify the accepted texts.

A recorded test requires agreement between the selected training evaluation,
the test evaluation and the linked run even when scoring failed. An invocation
failure with training rows alone remains legitimate. The receiving cut must
prove both cases on the actual readers.

[Section 3.3](rfc_inspection_reporting_api_v0_2_3_synthesis.md#33-native-result-fields) and its
[field register](rfc_inspection_reporting_api_v0_2_3_native_fields.md) settle the public native names.
D2 still requires an explicit grid read. Its spelling and the other
[spec questions](rfc_inspection_reporting_api_v0_2_3_synthesis.md#9-open-questions-promoted-to-the-spec-cut)
belong to the receiving cuts. [Revision 57](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-57)
routes the [open obligations](README.md#inspection-reporting-api). Shipped
behavior and ticket order are unchanged.

## D3. Separate reconciliation

**Maintainer decision, 2026-12-22, after Cut 54.** The
[measurement clause](rfc_inspection_reporting_api_v0_2_3_synthesis.md#7-proof-and-measurement-before-the-cut)
has fired. The maintainer accepted the [investigation recommendations](../../../dev/spikes/inspection_cost/inspection_choices.md).
This amends the accepted inspection design for v0.3.0. No shipped behavior
changes until implementation.

At one million decisions the proposed wide trace retained 220.26 MB in R
against 164.38 MB today for just 1,000 reconciliation rows. Seven fields
on every row cost about 56 bytes each time. Nesting those fields looked
attractive until the one-instrument, 10,000-pulse case retained 11.50 MB
against 4.76 MB today. The narrow trace and separate projection there
retained 4.06 and 0.77 MB in separate calls. See the [fixtures and limits](../../../dev/spikes/inspection_cost/observations/notes.md).
These are retained heap observations from a prototype, not process peaks
or a production speed guarantee.

**Decision.** Add `ledgr_results(bt, "reconciliation")` with matching
`as_tibble` access. Preserve the chronological diagnostics row, keys,
time, outcome and all other evidence. The six amounts and basis belong
only in the new result, joined by run and diagnostic sequence. A researcher
inspecting cash can read it directly. Cross-stage analysis takes an explicit
join. Accept this cost over sparse columns or one R record per pulse.
A hidden attribute would lose the association when a user subsets the trace.
One selector avoids another dedicated export. Keep the existing physical
sequence owner and candidate retention rules. No second stored copy,
new identity input, inferred posting or strategy replay.

**Related decisions.** Use `ledgr_walk_forward_grid(snapshot, session_id)`
with the ordered native columns and bounded display in Section 6. Land the
explanation's attempt time, native feature evidence, source and class together
at native cut 2. Keep the comparison eager for WS11a and carry the
recommended summary, condition and table names into its specification. Preserve both by-ID
readers pending WS11b. [Revision 58](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-58)
routes the costs to WS9. No relaxation of verification or resource limits.

| Target/address | Disposition | Replacement/retained | Scope |
| --- | --- | --- | --- |
| [Inspection Section 3.3](rfc_inspection_reporting_api_v0_2_3_synthesis.md#33-native-result-fields) | amended | [D3](#d3-separate-reconciliation) | Cash and exposure move to the separate result. |
| [Inspection Section 6](rfc_inspection_reporting_api_v0_2_3_synthesis.md#6-choice-for-the-maintainer) | amended | [D3](#d3-separate-reconciliation) | Name and present the explicit grid reader. |
| [Inspection Section 7](rfc_inspection_reporting_api_v0_2_3_synthesis.md#7-proof-and-measurement-before-the-cut) | amended | [D3](#d3-separate-reconciliation) | Resolve the memory return and verify selective answers. |
| [Inspection Section 8](rfc_inspection_reporting_api_v0_2_3_synthesis.md#8-contracts-to-amend-on-implementation) | amended | [D3](#d3-separate-reconciliation) | Update the raw result contract at delivery. |
| [Inspection Section 9](rfc_inspection_reporting_api_v0_2_3_synthesis.md#9-open-questions-promoted-to-the-spec-cut) | amended | [D3](#d3-separate-reconciliation) | Settle grouping and grid access before native cut 2. Carry the names for WS11a. |
| [Inspection Section 11](rfc_inspection_reporting_api_v0_2_3_synthesis.md#11-disclosures-for-news) | amended | [D3](#d3-separate-reconciliation) | Teach the join and the shared settings. |
| [Register Section 6](rfc_inspection_reporting_api_v0_2_3_native_fields.md#diagnostic-detail) | amended | [D3](#d3-separate-reconciliation) | Exact result keys and fields. Section 2 indexes the change. |
| [Native Section 3.6](rfc_native_representation_v0_2_3_synthesis.md#36-experiment-records-and-results) | unchanged | [Native Section 3.6](rfc_native_representation_v0_2_3_synthesis.md#36-experiment-records-and-results) | Same stored quantities and sequence. |
| [Grid amendment](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) | unchanged | [Section 13](rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids) | Membership, integrity and delivery boundary stand. |
| [Result reads](../contracts.md#contract-result-read-surfaces) | unchanged | [Current behavior](../contracts.md#contract-result-read-surfaces) | Update at implementation. D1 and D2 otherwise stand. |

## D4. Complete walk-forward metrics

On 2026-12-22 the maintainer accepted the focused WS105 decision.
A recorded evaluation has one row for every metric in the writer's
registry (currently nine), including when scoring fails. A present
undefined or withheld value stays typed missing. A fold without an
evaluation owes no rows for it. Absence of the session criterion
is a separate metadata question. Never synthesize a score.

Check links independently first. Missing required metric rows then raise
`ledgr_walk_forward_evidence_invalid` on open, both by-ID readers and
extraction, including from an existing locator. This supersedes tolerance
of absent rows for an existing evaluation in synthesis Sections 3.5 and 7.
The [copy probe](../ledgr_v0_2_3_spec_packet/ws105_close_review.md)
showed a lost training score persisting into a promotion. Reject silent
acceptance for that reason. Reject warning-only salvage because it would
add a second inspection state for a file no supported writer produces.
This is structural completeness, not authentication of metric values.

| Target/address | Disposition | Replacement/retained | Scope |
| --- | --- | --- | --- |
| [Inspection Section 3.5](rfc_inspection_reporting_api_v0_2_3_synthesis.md#35-see-who-reached-the-test) | amended | [D4](#d4-complete-walk-forward-metrics) | Missing metric rows on a recorded evaluation invalidate the session. |
| [Inspection Section 7](rfc_inspection_reporting_api_v0_2_3_synthesis.md#7-proof-and-measurement-before-the-cut) | amended | [D4](#d4-complete-walk-forward-metrics) | Require strict refusals and intact undefined and withheld values. |
