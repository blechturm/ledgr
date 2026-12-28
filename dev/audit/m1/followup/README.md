# M1 remediation · 2026-12-27

**Keep M1 open.** The independent audit correction and the two designs
are accepted. No product repair, release merge or qualification claimed.
The maintainer explicitly kept the research work unnumbered until the
other planner confirms. [Audit and spike review](reviews.md) and
[performance handoff](referrals.md) supplement the original 00c8afd0 record.

## Dispositions

| Finding | Evidence | Review | Resolution | Implementation | Remaining dependency |
| --- | --- | --- | --- | --- | --- |
| A1 ordered IDs | [Controls](https://github.com/blechturm/ledgr/blob/9377d8b3/dev/audit/m1/research/acceptance.md) | Cut review accepted | Compare fields to ordered columns before selection. Misreported order on edited input, no demonstrated numeric reassignment. | Pending R/sweep-retention.R | Planner coordination and packet registration |
| A2 mixed rows | Same controls, both numeric families reverse heavy eligibility | Cut review accepted | Reject missing, empty, malformed or conflicting row sources before snapshot. Preserve foreign sweep refusal. | Pending R/business-objective.R | Same workstream as A1, independent Type 1 close |
| A2 direct source | [RFC](https://github.com/blechturm/ledgr/blob/design/m1-diagnostic-source/inst/design/rfc/rfc_diagnostic_panel_source_v0_3_0_synthesis.md) | Type 2 response and Type 1 final PASS accepted | Uniform relabeling flips both numeric decisions. Require direct native agreement, exclude subordinate diagnostics. Only edited inputs demonstrated. | Separate pending constructor change | After A1/A2, separate cut |
| D1 prefix | [Both clocks](https://github.com/blechturm/ledgr/blob/6512a01c/dev/audit/m1/reopen/README.md) | Type 2 response and Type 1 final PASS accepted | Use the proven source clock shared with reconstruction. Read-only and incomplete throughout. | Pending R/derived-state.R and R/run-store.R | Cut 58 overlap, separate cut review and approval |
| D1 refusal on reuse | [RFC](https://github.com/blechturm/ledgr/blob/fix/m1-incomplete-reopen/inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md) | Same accepted design | Preserve prior scores when terminal admission fails. Keep snapshot binding and fresh execution failure publication. | Pending R/walk-forward.R | Verify separately including alternate ID and later fold |
| D1 stronger proof | Two deliberate store edits in reopening probe | Outside accepted repair | Unknown matching reason and impossible in-horizon fill time pass. Preserve current proof scope. | No change | Separate disposition before stronger requirements |
| B README | [Six controls](../evidence.md) | Audit confirmed | Correct the guidance below | No shared edits | Integrated reader, review and WS12 |
| C, E, F | [Ownership](../ownership.md), [reviews](reviews.md), [defensive code](../residual.md) | Accepted review, inconclusive extraction | Retain carrier, stages, publisher, tolerance, retry and tests. Align headers only on a future authorized touch. | No runtime change | Architecture investigation can close. H114 remains parked. |
| D2, D3 | [Recount and handoff](referrals.md) | Audit confirmed | WS3 and WS9a to measure materiality | No optimization | Integrated workload and reader measurements |

## Review record and test scope

The maintainer accepted REVISE, the inconclusive spike outcome and the
focused Type 2 PASS at 037720b0. Agent-drafted follow-up brief to
audit_review asked whether the corrections addressed its REVISE findings.
The reviewer reran both companions, confirmed PARTIAL score loss and DONE
preservation, both eligibility reversals, the direct hash contradiction
and the P4 comment correction. No remaining audit gap. The later
alternate-ID case extends that record. No unsupported claim of self-review.

Private installed d22beb2919bb5a42877c6dc43789cefa0fb8d1b7, Windows x64,
R 4.6.1, DuckDB 2.0.1. R startup emitted locale warnings. Debug off except
specified controls. Original audit 00c8afd0 remains at its historical
baseline e2caaa789d530a2b021454393116bb0c0d1ec779. Local integration is
16 commits ahead of that remote release tip, unchanged R, src, DESCRIPTION
and NAMESPACE. No newer product baseline on release at handoff.
Rerun the affected probes and counts after integration. Do not compare
an older store to the new schema as a correctness control.

## WS11a and WS12 handoff

Tracks inspected at 29152b8c, 545b081b and 0b79e72a, including local
changes. Cut 58 owns WS114-119, LDG-3427-3439. Changes touch run-store,
walk-forward, completion, result readers and decisions. No overlap detected
in the two research source or topic files or fold-loop. Check generated
candidate labels and the planned store rebuild on the integrated candidate.
A by-ID session reader may still work while the terminal test cannot open.
Avoid retrying affected studies on original stores until repaired. Preserve
inspection of achieved scores without representing them as full performance.

Proposed correction to README.Rmd:66-72 after LDG-3428/3429 integration,
pending verification against the final public reader.

> On both bar and declared-session calendars, a target that would open or
> increase a short after risk checks fails the run before any fill on that
> pulse. Use `ledgr_run_info(snapshot, run_id)` to inspect the failure.
> An unaffordable purchase receives no fill and the run can continue.
> Check `summary(bt, what = "completion")$insufficient_cash_count` and
> follow the printed `ledgr_run_explain()` example to inspect a refusal.
> Use `ledgr_risk_long_only()` to remove short targets before execution
> and size purchases to available cash.

Retarget the six-case probe on the integrated build, keeping the original
as evidence. Compare live and reopened fills, timestamps, diagnostics,
cash, holdings and completion. FAILED stays info-only. Regenerate README.md
from source, execute visible examples and hand the verified language to
WS12 for site reconciliation. No general onboarding rewrite.

## Order and risk

The two accepted validation checks are small. Follow with the scoped
direct-source rule. Coordinate the higher-risk reader and retry repair
with Cut 58 in parallel. Require red witnesses, topic tests, installed
debug and production comparisons, independent Type 1 close, full suite,
package checks and integrated qualification. Preserve all recovery and
atomicity controls. Documentation can follow reader integration independently.
The main immediate exposure is lost published test scores on ordinary
retry. Recreate suspect edited diagnostic inputs from original panels.
No retry repair can infer scores already lost from the failed publication.
