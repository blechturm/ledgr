# Spike 3 · Independent charter review

**REVISE before execution.** Round 1, 2026-12-22. Fresh Claude CLI Fable
5.2, high effort, Type 2 review of the [draft](charter.md). Condensed by
Codex. The maintainer accepted the Codex-drafted [framing](../../../inst/design/rfc_cycle.md#briefs)
and recommendations on 2026-12-22. [Revision 2](charter_v2.md) addresses F1–F6. The brief
asked whether the proposed experiment can answer its question and inform
the RFC decision on keeping a private JSON writer.

## Claude's blockers

1. **F1 · Make the verdict comparative.** [One successful writer](charter.md#L70-L75)
   gives green. [Spike 1](../parameter_identity/README.md#L22-L32) already
   supports native feasibility on a narrower input. Report each writer's
   outcome and ask what concrete advantage, if any, warrants keeping JSON
   under the [plan](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order).
   Allow “no advantage shown”. Reconsider the [kill condition](charter.md#L50-L53)
   given that both writers can always receive the same R list.
2. **F2 · Test where the writers could differ.** Both [prior runtimes](../parameter_identity/evidence/environment.csv#L2-L5)
   shared a locale and yyjsonr 0.1.22. The [contract](../../../inst/design/contracts.md#contract-json-durable-bytes)
   depends on formatter behaviour and [DESCRIPTION](../../../DESCRIPTION#L29)
   specifies a minimum version. R patch repeats cannot establish stability
   across formatter changes. Report that gap. Explore difficult doubles,
   signed zero, typed missing values, escaped or non-ASCII text and names
   after a runnable pair exists. Claude questioned whether the shared
   semantics leave enough opportunity for the PARAM-1 cases to distinguish
   the writers. These edge risks remain hypotheses.

## Claude's advice

3. **F3 · Dependency.** Inventory remaining uses after native persistence.
   Keeping yyjsonr would still change the old ordering and hash rules.
4. **F4 · Cost.** Put per-call observations in context using realistic
   universe sizes and call counts for a run and a 1,000-candidate sweep.
   The JSON writer uses compiled code and the proposed native arm uses R.
5. **F5 · Equality.** Name an independent comparator and realistic routes
   to equal values. [The probe](probe.R#L12-L13) uses `identical(num.eq = FALSE)`.
6. **F6 · Limits.** Excluding [plan JSON and hashes](../../../R/backtest-config.R#L236-L243)
   leaves native cost and risk identity untested. The comparison cannot
   establish recomputation from stored rows.

**Verification.** Claude reproduced [the prerequisite](probe_findings.md)
including the two trade quantities, equal hashes and five JSON-labelled
fields. The charter passes the protocol smell test. Claude read the
[config](../../../R/config-hash.R#L2) and [walk-forward](../../../R/walk-forward-identity.R#L5)
hash paths. Neither writer, edge cases nor prior checkers ran in review.

**Codex cross-check.** Claude's 187 occurrences in 56 files could not be
reproduced as literal yyjsonr references. A search under `R/` found 14 in
five files, including ten `yyjsonr::` calls in two. Neither count measures
indirect use. Keep the PARAM-1 controls because a writer can still drop
a distinction required by the common rule. Measure actual invocations
before extrapolating sweep costs. Claude recommends one focused re-review.
