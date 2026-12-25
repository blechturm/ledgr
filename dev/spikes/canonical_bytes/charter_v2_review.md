# Spike 3 · Focused independent charter re-review

**ACCEPT for execution with five advisory clarifications at acceptance.**
Round 2 of 2, 2026-12-22. Fresh Claude CLI Fable 5.2, high effort,
read-only Type 2 review of [revision 2](charter_v2.md). Condensed by
Codex. The maintainer accepted the [first review](charter_review.md)
framing and recommendations. The maintainer accepted this second Codex-drafted
[framing](../../../inst/design/rfc_cycle.md#briefs) and revision 2 with
all five clarifications on 2026-12-22. Links point to the accepted charter. The brief
asked whether F1–F6 were addressed without a material regression.
Claude found no remaining blocker and recommended no third round.

| Finding | Focused assessment |
| --- | --- |
| F1 | Resolved. [The verdict](charter_v2.md#L116-L131) allows no advantage shown. The [stop rule](charter_v2.md#L35-L38) tests the projection. |
| F2 | Resolved. [Writer risks and missing formatter evidence](charter_v2.md#L75-L92) are explicit. |
| F3 | Addressed. [The trace](charter_v2.md#L96-L100) must cover [admission](../../../R/strategy-provenance.R#L41-L50), [store validation](../../../R/store-gate.R#L128-L131) and [recovery](../../../R/derived-state.R#L42-L55). |
| F4 | Addressed. [Measured calls](charter_v2.md#L102-L114) avoid assuming one full config hash per candidate. |
| F5 | Addressed. [A named comparator](charter_v2.md#L47-L57) and [independent construction](charter_v2.md#L77-L80) supply a reference. |
| F6 | Resolved. [The limits](charter_v2.md#L40-L43) cover omitted plans and reconstruction from storage. |

## Advice for acceptance

1. Exercise JSON numbers first for finite doubles. Record any string
   workaround as a demotion and account for its costs. Otherwise the
   experiment could bypass the [formatter](../../../inst/design/contracts.md#contract-json-durable-bytes).
2. Bound timing work. Observe calls and cache behaviour on matching
   payloads. If their total cost is negligible against measured workflow
   time, report that evidence and skip the multi-size model. [Grid labels](../../../R/param-grid.R#L144-L146)
   and [run registration](../../../R/run-registration.R#L18) use different inputs.
3. Exclude R-version-sensitive fields such as the [strategy source hash](../../../inst/design/contracts.md#L2750-L2751)
   from the cross-runtime slice so they cannot confound writer comparisons.
4. Count every comparator inequality as a distinction, even with equal
   trades. Pass a live grid row directly to `ledgr_run()` to avoid the
   [known reopening defect](../native_persistence/probe_findings.md#extension).
   Specify how the original R values travel between processes for equality checks.
5. Apply the [scope limits](charter_v2.md#L64-L69) to both arms.

**Verification limits.** Source review only. No probe, writer, edge case
or checker ran. Call sites provide no runtime frequency. Comparator
behaviour across text encodings and formatter sensitivity remain untested.
A second formatter build was not established. The RFC owns final equality,
admission, plan identity and the dependency decision. Claude recommends
tracing dependency uses before building the smallest pair.
