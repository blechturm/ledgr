# Spike 1 · Independent charter review

**REVISE before execution.** Round 1, 2026-12-22. Fresh Claude CLI
Fable 5.2, high effort, read-only Type 2 review of the [draft](charter.md).
Condensed by Codex. The Codex-drafted framing and response are provisional
until the maintainer accepts them under [Briefs](../../../inst/design/rfc_cycle.md#briefs).
The charter passes the [protocol smell test](../../../inst/design/spike_protocol.md#8-seed-smell-test).

## Claude's blockers

1. **F1 · Test both directions of identity.** Different inputs can silently
   reuse a run. Equivalent inputs with different bytes could also cause a
   valid repeat to refuse ([registration](../../../R/run-registration.R#L81)).
   Require identical bytes for values independently constructed by different
   routes that compare equal under a stated working R equality rule, and
   on re-encoding a restored value. Stay within ten cases. Reserve final
   equivalence policy for the RFC ([verdict](charter.md#L50)).
2. **F2 · Bound the experiment to committed runs.** Precomputation builds
   the [candidate hash](../../../R/precompute-features.R#L542) through the
   proposed seam but [checks it directly](../../../R/precompute-features.R#L233)
   against canonical JSON. Replacing just one side could cause an unrelated
   refusal. Use fresh `ledgr_run()` calls. Inventory [grid admission](../../../R/param-grid.R#L253),
   [sweep storage](../../../R/sweep-persistence-schema.R#L153) and
   [promotion](../../../R/promotion-context.R#L260) for the later repair trace.
3. **F3 · Hold admission fixed.** [Current admission](../../../R/strategy-provenance.R#L35)
   requires successful JSON encoding and returns the original R value.
   Give both candidates that same admitted value. A candidate's inability
   to represent it counts against that candidate. Recharter only if the
   comparison itself needs to change admission or execution.

## Claude's advice

4. **F4.** Report identity and restoration separately. A successful trusted
   round trip cannot authorize opaque objects on the copied-file inspection
   path ([inspection contract](../../../inst/design/contracts.md#L2754)).
5. **F5.** Name the second supported runtime or record portability as
   inconclusive. Distinguish the experimental byte-stability criterion
   from the [R-version limit on source hashes](../../../inst/design/contracts.md#L2750).
6. **F6.** The [current encoding](../../../R/config-canonical-json.R#L168)
   loses information. This comparison cannot rank redesigned JSON or
   normalization or refusal at admission. Neither verdict settles those choices.

**Codex assessment.** Retain F1–F3 and incorporate the advice in a focused
revision. Keep one verdict with separate observations for identity and
restoration. Windows R 4.6.0 and 4.6.1 executables are present. Verify
usability before claiming coverage. Claude reviewed source only. Codex
reran the [baseline](probe_findings.md) and checked the cited paths.
[Reopened parameters](../../../R/sweep-persistence.R#L568) reach
[promotion](../../../R/sweep.R#L860). A change in that workflow remains
an untested hypothesis for [PARAM-1](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#param-1).
No experiment, charter revision or production change is authorized by this review.
