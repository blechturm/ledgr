# Spike 1 · Focused independent charter re-review

**ACCEPT for execution.** Round 2 of 2, 2026-12-22. Fresh Claude CLI
Fable 5.2, high effort, read-only Type 2 review of [revision 2](charter_v2.md).
Condensed by Codex. The maintainer accepted the [first review](charter_review.md)
framing and F1–F6. This second Codex-drafted framing and disposition remain
provisional under [Briefs](../../../inst/design/rfc_cycle.md#briefs).
No remaining blocker or material regression. No third round requested.

## Disposition of the first review

| Finding | Claude's assessment |
| --- | --- |
| F1 | Resolved. [Equal routes, different inputs and re-encoding](charter_v2.md#L60) are covered. An unresolved equality conflict prevents green. |
| F2 | Resolved. [Committed runs only](charter_v2.md#L22). The [other paths](charter_v2.md#L96) stay outside the fork. |
| F3 | Resolved. Both arms receive the [unchanged admitted value](charter_v2.md#L24). An unsupported value fails the arm. |
| F4 | Addressed. [Identity and restoration](charter_v2.md#L58) are reported separately without authorizing shared-file deserialization. |
| F5 | Addressed. [Windows R 4.6.0 and 4.6.1](charter_v2.md#L48) are named, with explicit portability limits. |
| F6 | Addressed. [Neither verdict](charter_v2.md#L102) ranks redesigned JSON or a different admission policy. |

## Advice for acceptance

1. **Pass explicit, distinct run IDs.** [Registration](../../../R/run-registration.R#L20)
   can derive an omitted ID from the configuration hash and seed. Reuse
   could mask a changed input during the economic check. Include omitted
   IDs in the later PARAM-1 trace.
2. **Define any byte processing before comparing results.** Apply it
   identically in both runtimes and report original bytes alongside any
   adjusted result. Distinguish writer metadata from payload changes.
   A header-only difference is a hypothesis pending execution.
3. **Observe [strategy admission](../../../R/backtest.R#L176)** at
   `params_info$value`. Exclude the adjacent feature call and the
   [later configuration calls](../../../R/backtest-config.R#L187).

Claude also noted the one-line citation offset at [the conversion](../../../R/config-canonical-json.R#L169)
and the old draft's status label. Revision 2 names the draft it replaces.

**Codex assessment.** Retain all three clarifications at acceptance. The
reviewer inspected source only. Codex checked the admission and registration
paths and loaded both runtimes. No encoding comparison or omitted-ID test
has run. [PARAM-1](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#param-1)
remains open.
