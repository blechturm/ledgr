# WS11b independent challenge brief (Type 2)

**Operative brief, accepted by the maintainer on 2026-12-28 with amendments.**
Drafted by Claude, the WS11b orchestrator, who also wrote the investigation
briefs and the synthesis. The maintainer accepted this draft as the
operative Type 2 brief together with the amendments and additions in
[maintainer_dispositions_2.md](maintainer_dispositions_2.md) (revised,
governing) and [maintainer_dispositions.md](maintainer_dispositions.md)
(earlier; superseded where they differ). Those files bind where they differ
from this text: read `maintainer_dispositions_2.md` in full. Its P1–P5, C10,
the five additional challenges, the required review output and the
explicit deferrals are part of your scope. You remain free to disagree with
the synthesis and with the maintainer's preliminary dispositions.
Store substantial P5 executable evidence under `dev/audit/ws11b/challenge/`
and keep `challenge_review.md` as its concise index. Role rotation: the synthesis is Claude's and three of the six
investigations were Codex's; the challenger should be an independent Codex
CLI session with no WS11b context (or a clean-context Claude agent if the
maintainer prefers), reading this brief and the maintainer's WS11b brief
(`dev/audit/ws11b/maintainer_brief.md` on this branch).

## Mode and question

Type 2. Challenge the design conclusions, not the bookkeeping. For each
recommendation, can you show it is wrong, overbuilt, too timid, or a
teaching problem mistaken for a product defect (or the reverse)? Is there
valuable functionality that a proposed retirement or consolidation would
remove? Return `PROCEED`, `REVISE_SEED` (with the specific revisions) or
`REJECT` per item, and an overall verdict.

## Material under challenge

On branch `audit/ws11b-v0.3.0`, `dev/audit/ws11b/`:

1. [README.md](README.md): executive assessment and findings.
2. [scope_proposal.md](scope_proposal.md): P1 (necessary), P2–P4
   (maintainer decisions), deferrals.
3. [c10_decision_proposal.md](c10_decision_proposal.md): proposed core and
   companion boundary, items 1–9, alternatives and location.
4. [promotion_context/README.md](promotion_context/README.md): the
   five-case table and the proposed repair.
5. [surfaces/README.md](surfaces/README.md): H4 and H1 dispositions,
   especially every Retire/Consolidate recommendation.
6. [m1_revalidation.md](m1_revalidation.md) and
   [ws12_handoff.md](ws12_handoff.md): completeness and accuracy only.

## Specific challenges to address

- **P1:** is "refuse unknown or foreign run IDs" the smallest consistent
  repair, or does it break a legitimate use (reading an audit across
  snapshots in one store)? Is the proposed `NULL` wording accurate for
  every reachable state? Rerun `promotion_context/probe.R`.
- **Fold-to-run and `close(wf)` rejected:** run
  `navigation/recipes.R`. Is the recipe genuinely ordinary R, or does the
  positional trap (`wf$test_runs[[k]]`) make a public operation necessary
  for task 5 under the scope freeze?
- **H1 retirements:** for `ledgr_run_promotion_context()`,
  `ledgr_run_fills()`, `ledgr_opening_from_broker()`,
  `ledgr_indicator_dev()`, `ledgr_walk_forward_scores()`/`_folds()` and the
  return projections, find a real caller or research task the replacement
  does not serve (source requirements, validation, error class, read cost,
  avoiding a full open).
- **C10:** does any evidence contradict the accepted direction (TTR/talib
  in core, Sharadar private, validation in core)? Is the NEWS obligation
  (item 5) a sufficient companion protection, or does it smuggle in a new
  gate? Is the recommended location (manual article plus a `decisions.md`
  row) consistent with `inst/design/adr/README.md` and the governance
  lifecycle?
- **Teaching vs defect:** W1 (history frames under dplyr), W8/P2 (constant
  setting shown, varying hidden), and `ledgr_indicator_dev()` near gaps:
  argue each the other way. For P3, judge whether a bounded print fallback
  (rich print for intact histories, ordinary table when metadata no longer
  describes the data) can be safe, including the raw `simpleError` after a
  long `rename()` followed by `ledgr_history_matrix()`.
- **Walk-forward navigation (maintainer addition):** challenge the
  deferral of fold-to-run navigation as the maintainer's additions list,
  across live, reopened, skipped, failed and incomplete folds; establish the
  smallest sufficient intervention (documentation, representation or
  public operation) from evidence.
- **Arithmetic vs evidence:** for every retirement or consolidation and for
  the validation-in-core position, keep arithmetic equivalence (e.g.
  `ledgr_pbo()` vs `pbo::pbo()`) distinct from evidence-bearing
  integration.
- **Revision 65 lens:** did the audit treat any ordinary `$`, list column or
  join as a defect, or miss a case where a researcher must read internals?

## Rules

Read the maintainer's WS11b brief first. Work against the installed
baseline described in `dev/audit/ws11b/baseline.md`; do not modify
production code, tests, contracts or design documents; write only your
review file and scratch. M1 reserves Cuts 59–65, WS120–127 and
LDG-3440–3451; use no numbers. Write
`dev/audit/ws11b/challenge_review.md`: verdict first line, then one row per
challenged item, then evidence; under 200 lines.
