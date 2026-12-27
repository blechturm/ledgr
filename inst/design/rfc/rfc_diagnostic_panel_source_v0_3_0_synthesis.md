# Direct panel agreement for diagnostic thresholds

Role: record
Status: accepted
Authority: Binding for the stated pending scope. Current contracts govern shipped behavior.

**Accepted 2026-12-27, implementation pending.** The maintainer accepted
the agent-drafted briefs, [independent Type 1 PASS](rfc_diagnostic_panel_source_v0_3_0_final_review.md)
and synthesis at 97a941e0. [Product decisions](rfc_diagnostic_panel_source_v0_3_0_maintainer_decisions.md)
stand. The original provisional status below is historical. See the
[pipeline](README.md#diagnostic-panel-source). No ticket or implementation authority.

**Decision synthesis, 2026-12-27.** Provisional under an agent-drafted brief.
Independent Type 1 final review and maintainer acceptance remain pending.
The maintainer accepted the [response and seed author review](rfc_diagnostic_panel_source_v0_3_0_response.md)
and chose mandatory direct agreement on 2026-12-27. The clarification fits
the [seed](rfc_diagnostic_panel_source_v0_3_0_seed.md) without a revised seed.
This draft changes no shipped rule and authorizes no cut.

## 1. Why require both copies?

The documented input is a whole diagnostic result. Both native producers
already supply the direct hash (at 6c3d02c9, R/validation-dsr.R:211-247
and R/validation-min-track-record.R:51-80). No intact producer mismatch
was found. In the [probe](../../../dev/audit/m1/research/probe.R) and the
response's equal-label control, relabelling every summary row of a
negative-return diagnostic with the original panel hash reverses both
candidates' eligibility under each numeric filter. The direct hash still
exposes the edit. R/business-objective.R:691-718 discards that evidence.

Rows alone miss this contradiction. Optional metadata permits deleting
the conflicting copy. Metadata alone could override conflicting rows.
Requiring both excludes stripped results at the only point that sees both
copies, with one extra scalar comparison per criterion.

<a id="direct-panel-agreement"></a>
## 2. Constructor rule

Under [Business Objectives](../contracts.md#contract-result-business-objectives),
apply this rule in `ledgr_objective_diagnostic_threshold()` before building
records for DSR `dsr_probability` or `status` and MinTRL
`min_track_record_length` or `status`.

1. Use the single nonmissing, nonblank character source established across
   the nonempty summary by the separate [M1 row check](../../../dev/audit/m1/research/proposal.md).
2. Require exactly one field at each step of `x$metadata$panel$panel_hash`,
   using exact names in the native lists. Require a nonmissing character
   scalar without dimensions whose value equals that source exactly.
   Reject missing, ambiguous, malformed or conflicting direct evidence with
   both `ledgr_invalid_diagnostic_threshold` and `ledgr_invalid_args`.
   No partial matching, coercion, normalization, hash syntax test or fallback.
3. Freeze the same summary scalar in `source_metadata$panel_hash` as before.
   Leave existing snapshots and their verification unchanged. Coherent
   foreign evidence still constructs. Only comparison with the target
   [return panel](../contracts.md#contract-result-return-panels) at filtering
   raises `ledgr_sweep_filter_diagnostic_source_mismatch` for that difference
   (R/sweep-filter.R:211-231).

Exclude subordinate diagnostics, including `metadata$cluster$summary` in
clustered DSR (R/validation-dsr.R:167-176,237-243). Their presence and
hashes have no bearing on this check. Agreement cannot authenticate values
or detect coordinated edits. No score recomputation, new candidate loop,
store read, provenance field, format, identity or selection change follows.

<a id="direct-panel-verification"></a>
## 3. Verification and handoff

After both accepted M1 checks, a separately authorized cut must demonstrate
the following through the public constructor, objective and filter.

- For both families and all four field choices, hold candidate IDs and
  labels fixed. Refuse uniformly relabelled foreign rows and, separately,
  a swapped direct panel with untouched rows. Isolate these from mixed rows.
  Verify both condition classes for absent, prefix-only, duplicate and
  malformed paths and for missing, blank, noncharacter or nonscalar hashes.
- Compare intact retained and equivalent user-panel results before and
  after the change. Preserve snapshots, source, criterion and objective
  hashes, scores and eligibility. Check coherent foreign refusal at filtering.
- Exercise explicit trials and default clustered DSR. Use distinct return
  patterns yielding at least two clusters for the latter. Changing only
  the subordinate hash must leave the threshold unchanged. A matching
  subordinate hash cannot rescue a missing or conflicting direct hash.

Upon acceptance, route Sections 2-3 as a separate pending obligation.
The M1 cut retains its original scope. No H110 work is implied.
