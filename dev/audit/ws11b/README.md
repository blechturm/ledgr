# WS11b · Public API and package boundary audit

**Status:** revised after the independent Type 2 challenge
([review](challenge_review.md): REVISE_SEED; [disposition](challenge_disposition.md)).
Ready for maintainer acceptance; nothing is implemented, numbered or
registered. Operative briefs: the [maintainer's WS11b brief](maintainer_brief.md)
and the maintainer's [dispositions](maintainer_dispositions_2.md) (revised,
governing; [earlier](maintainer_dispositions.md)). Investigation briefs in
[briefs/](briefs/) and this synthesis are agent-drafted by Claude.
Baseline: Cut 58 product `e062efe0` at `4bbd890d` ([baseline.md](baseline.md)).
Reconciled with release `4168ab82` (revision 66), M1 integration `346216d7`
and the registered Cuts 61–62 (`plan/m1-v0.3.0` at `4d2089b1`).

## Executive assessment

**The six research workflows work through the public API.** Every task
completes with documented operations and ordinary R joins on documented
keys, live, reopened and from a moved copy ([workflows](workflows/README.md)).
Ordinary `$`, list columns and joins on documented keys are not defects.

**Two findings rise above teaching.** Positional access to `wf$test_runs`
silently returns another fold's held-out run after a fold without a test,
live, reopened and copied; three investigators and the challenger hit it
([challenge folds](challenge/folds.csv)). History frames fail to autoprint
after `select()`/`mutate()` and print headers that misdescribe the rows after
`filter()`/`head()`/`bind_rows()` ([history_print](history_print/README.md)).
Both get bounded v0.3.0 repairs (P5, P3).

**One confirmed correctness defect.** `ledgr_run_promotion_context(exp, id)`
returns `NULL` for unknown runs and another snapshot's audit for foreign IDs
([promotion_context](promotion_context/README.md)). `NULL` can only mean
"no promotion audit is stored" (P1).

**The public surface earns its place.** 184 exports and 107 S3
registrations verified and documented ([inventory](inventory/README.md)).
The challenge rejected two proposed retirements (the by-ID promotion reader,
`ledgr_indicator_dev()`); the remaining pre-CRAN candidates go to the C9
export decision with their capability objections ([deferrals](deferrals.md)).

**The core boundary holds** with the refinements from the challenge
([C10 proposal](c10_decision_proposal.md)): the Sharadar production adapter
uses only exported calls; an ordinary indicator definition reproduces TTR
exactly while certification and attestation stay core-only; validation stays
in core for its evidence binding, not its arithmetic (`ledgr_pbo()` equals
`pbo::pbo()`; DSR and MinTRL are the typed hand-off into objectives).

## v0.3.0 proposal

[implementation_proposal.md](implementation_proposal.md):

| Change | Exception | Sequencing |
| --- | --- | --- |
| P1 promotion reader scoped to the experiment's run | Correctness | After Cut 62; revalidate after Cut 63 |
| P2 varying settings first in bounded sweep/review prints (judged on printed rows) | Task 5 obstacle | Now, coordinated with Cut 62's files |
| P3 history print fallback, exact structural checks, origin label | Tasks 1–2; stale header | Now (no M1 overlap) |
| P4 NEWS line for removed `provenance`; standing removal rule in release-notes guidance | Publication | WS12 |
| P5 fold-aligned `wf$test_runs` with contiguous-prefix reader check | Correctness; task 5 | After Cut 61 WS122/WS123 |

Not proposed: a fold-to-run accessor or `close(wf)` (challenge rejected both).

## Strongest evidence against these recommendations

- **P5 changes a public shape.** Existing iteration and `length()` counts
  change meaning, and one lifecycle test deliberately uses compact index 1.
  The verified ID recipe already works everywhere; P5 is chosen because the
  silent wrong-fold result is reachable with ordinary indexing.
- **P3's promise is structural.** A same-shape `bind_rows()` of two bar
  fields can pass, the wide layout has no row source column, and in-place
  cell edits keep the rich header.
- **P2 judges variation only on printed rows.** Variation below the preview
  keeps the old order; large-sweep print cost is unmeasured.
- **Thinner core:** PBO arithmetic, TTR SMA and the Sharadar adapter all
  work through public seams. Core keeps them for evidence binding,
  certification and attestation, not calculation.

## Deliverables

1. Executive assessment: this file.
2. Export inventory: [inventory/exports.csv](inventory/exports.csv), [census](inventory/census.md).
3. Six-workflow findings: [workflows/README.md](workflows/README.md).
4. Executable probes: area scripts; [promotion_context](promotion_context/probe.R); [history_print](history_print/prototype.R); [challenge evidence](challenge/evidence.md).
5. H1/H4 dispositions: [surfaces/README.md](surfaces/README.md), revised by [deferrals.md](deferrals.md).
6. Coupling and ownership map: [boundary/coupling.md](boundary/coupling.md).
7. Private adapter and extension points: [surfaces E3](surfaces/README.md), [extension_points.md](inventory/extension_points.md).
8. Proposed C10 decision: [c10_decision_proposal.md](c10_decision_proposal.md).
9. WS12 handoff: [ws12_handoff.md](ws12_handoff.md).
10. Implementation proposal: [implementation_proposal.md](implementation_proposal.md) (supersedes [scope_proposal.md](scope_proposal.md)).
11. M1 revalidation: [m1_revalidation.md](m1_revalidation.md).
12. Independent challenge: [brief](challenge_brief.md), [review](challenge_review.md), [disposition](challenge_disposition.md).
13. Deferrals: [deferrals.md](deferrals.md).

## Decisions for the maintainer

1. Accept P1–P5 as proposed, and the grouping: part A (P3, P2) now; P4 in
   WS12; part B (P1) after Cut 62; part C (P5) after Cut 61.
2. Accept the C10 decision with the challenge revisions and the location
   (operative acceptance record, manual article, `decisions.md` row, roadmap
   and macro-plan ADR wording amended).
3. Accept the standing NEWS rule's location in the release playbook's
   release-notes guidance.
4. Accept the revised C9 inputs (keep the by-ID promotion reader and
   `ledgr_indicator_dev()`).
5. Allocate numbers for the WS11b repairs when coordinating with M1.
