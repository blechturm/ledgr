# WS11b → WS12 teaching handoff

Agent-drafted by Claude. Every example below was executed against the
installed Cut 58 baseline; rerun them after M1 integration
([m1_revalidation.md](m1_revalidation.md)) before they enter articles.

## Verified shortest public examples

| Workflow | Examples |
| --- | --- |
| Tasks 1–6, one example each | [workflows/README.md#ws12-handoff-verified-shortest-examples](workflows/README.md#ws12-handoff-verified-shortest-examples) (scripts `task1.R`–`task6.R`) |
| Walk-forward navigation, cleanup, promotion provenance | [navigation/README.md#verified-shortest-public-recipes-ws12-handoff](navigation/README.md#verified-shortest-public-recipes-ws12-handoff) (`recipes.R`, 10 checks) |
| Sweep analysis and review, a refused buy within a full rebalance, indicator discovery and history | [analysis/README.md#shortest-verified-public-examples-for-ws12](analysis/README.md#shortest-verified-public-examples-for-ws12) |

## Changes after the independent challenge

- **Held-out navigation (P5):** once P5 lands, teach `wf$test_runs` as one
  slot per recorded fold, named by `fold_seq`, with explicit `NULL` for no
  exposed test; `NULL` is not evidence that nothing executed, so pair the
  slot with the fold row's status and `test_run_id`. Teach
  `Filter(Negate(is.null), wf$test_runs)` for available tests and the
  guarded cleanup loop. Until P5 lands, teach only the fold-row recipe.
- **History frames (P3):** the rich header describes the originating read;
  after transformations the frame prints as a plain table. Still teach
  `as_tibble()` before analytical reshaping.
- **`ledgr_indicator_dev()`:** keep and document its raw last-N observation
  windows beside the engine pulse method (challenge rejected retirement).
- **Selection:** teach the complete reviewed population, not the preview.
- **NEWS:** the removed `provenance` input (P4), named with its replacement.
- Use the accepted integrated forms (M1 Cuts 61–65, P1–P5) at publication.

## What to teach (consolidated)

1. **Held-out evidence.** `ledgr_candidate(wf, k)` is a promotion input, not
   the held-out result. The held-out run is
   `wf$folds$test_run_id[wf$folds$fold_seq == k]` then
   `ledgr_run_open(snapshot, id)`, live and reopened alike. Never index
   `wf$test_runs` by position: it holds only folds that produced a test, so
   `wf$test_runs[[2]]` can be another fold's run. Use
   `wf$candidate_comparison` rather than joining train and test scores by
   `candidate_key` (keys differ in seeded sessions). The walk-forward
   article, help and print do not yet show this route.
2. **Cleanup.** Only a live walk-forward result holds handles; a reopened
   one holds run ID strings, so `lapply(wf$test_runs, close)` errors there.
   Handles hold no connection between calls; not closing costs one console
   line. Show the guarded idiom where articles currently hide cleanup in
   `include: false` chunks.
3. **Promotion provenance.** `ledgr_promotion_context(bt)` and
   `ledgr_run_info(snapshot, id)$promotion_context` give the compact audit;
   `candidate_summary` is a list of member records (per-member `lapply`,
   not `bind_rows()`). A recorded sweep ID does not guarantee a saved,
   reopenable sweep (promote from the saved, reopened sweep when the
   population must be reopenable). `NULL` means no audit is stored, not
   necessarily a direct run (see [promotion_context](promotion_context/README.md)).
   Sweeps record view order, member metrics and the note, not the ranking
   expression.
4. **Selection.** Until Q6 lands, extract from the intact ranked table:
   `ledgr_candidate(review$ranked, 1)`. After Q6, `ledgr_candidate(review,
   which)`; teach that preview size does not limit selection, an ordinal is
   no performance guarantee, and moving an ID back to the original sweep can
   change the audited population. Objective filters refuse
   `ledgr_candidate()` by design; route eligible IDs → filtered sweep →
   review → candidate.
5. **Sweep sensitivity (revision 66).** Parameter tables come from
   `as_tibble(sw) |> unnest_wider(feature_params) |> unnest_wider(params)`
   with role prefixes for overlapping names; keep plotting tables separate
   from the ordered selection population. Distinguish a failed evaluation,
   an untried setting and a measured zero; filtering rows cannot establish
   support across a gap. The 80-column print can show a constant setting
   while hiding a varying one ([scope P2](scope_proposal.md)); read settings
   from the values.
6. **History frames.** Convert with `as_tibble()` before dplyr verbs:
   `print()` of a `ledgr_history` frame fails after `select()`/`mutate()`
   and its header goes stale after `filter()`/`head()`. One help sentence
   on `?ledgr_history_frame` ([scope P3](scope_proposal.md)).
7. **Explanations.** Decision time versus attempt time; the `sizing` stage
   and the meanings of `target_before_risk`, `target` (pre-floor) and
   `quantity` (rounded) belong in `?ledgr_results`, not only in contracts.
   Explanations carry no indicator values; recompute them with
   `ledgr_pulse_snapshot()` using the run's recorded parameters
   (`ledgr_run_info()` / `ledgr_run_preparation()`); custom closures need
   recovered code. Keep historical explanation separate from preview.
8. **Indicators.** Teach `ledgr_indicator_remove()` in the registry examples
   (three help examples reach into the private registry). Teach the
   preparation receipt (`verified_adapter` vs `custom`, attestation).
   `ledgr_indicator_dev()` windows are the last N raw bars, not the engine's
   session-aligned, gap-treated window; say so in its help.
9. **Validation.** `ledgr_dsr()` and `ledgr_k_ratio()` input expectations
   on real correlated sweeps (refusal message, `periods_per_year`).
10. **Copies and held-out checks.** A copied store reopens from its own
    path. A held-out check by promoting onto an extended snapshot starts
    from the in-sample state; walk-forward is the supported held-out route.
11. **NEWS discipline.** Name removed public arguments (the fact
    constructors' `provenance`, Cut 57) so companions can adapt.

Carried from Cut 58 (already in the macro plan's WS12 site-repair entry):
the pkgdown home-page exception and the five WS11a citation repairs.
