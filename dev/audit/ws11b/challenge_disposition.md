# Disposition of the independent Type 2 challenge

Orchestrator (Claude) disposition of every item in
[challenge_review.md](challenge_review.md) (verdict REVISE_SEED). Provisional
until the maintainer accepts; where a disposition changes a maintainer
preliminary preference it is marked **changes preference**.

| Item | Challenge | Disposition | Where revised |
| --- | --- | --- | --- |
| Executive assessment | REVISE_SEED: promote silent wrong-fold retrieval and false history presentation above teaching | **Accepted.** Both are now correctness-class findings with v0.3.0 repairs (P5, P3). | [README](README.md) |
| P1 promotion context | PROCEED | **Accepted as proposed.** Challenger's scoped control confirms direct, valid promoted and audit-write-failed cases unchanged; unknown, foreign and orphaned IDs refuse `ledgr_run_not_found`; malformed and incompatible audits keep their refusals for a valid owner. Positive control = remove the scope gate. | [implementation_proposal](implementation_proposal.md) |
| P2 sweep/review print | REVISE_SEED: prefer variation among the actual preview rows; use the existing projection order; treat visible missingness as a difference; do not prioritise clipped settings that render identically; a single row or variation only below the preview keeps current order | **Accepted.** Variation is judged on the printed prefix of already-projected columns (no second full-population scan). Narrow amendment to the Cut 58 print sentence under the task 5 exception. Large-sweep cost to be measured at implementation. | implementation_proposal |
| P3 history frames | REVISE_SEED: fix failed autoprint, provably stale summaries and the classless matrix refusal in v0.3.0; exact column and type checks (base renaming can trigger partial `$` matching; non-numeric replacement can coerce to `NA`); check explicit long `source`; label rich metadata as the originating read; cheap shape prechecks before the axis scan | **Accepted.** Extends the [prototype](history_print/README.md): exact name and type checks replace `$` access in the consistency path; the rich header says it describes the originating read. Known limit kept explicit: a same-shape close/volume `bind_rows()` can pass structural checks, and the wide layout has no row source column; structural validity is the promise, not provenance of cell values. | implementation_proposal, [history_print](history_print/README.md) |
| P4 NEWS | PROCEED: location = release playbook release-notes guidance, cross-referenced from C10, delivered by WS12; include documented result-shape breaks (P5) | **Accepted.** Location changed from "documentation contract" to `release_ci_playbook.md` release-notes guidance. | implementation_proposal, [C10](c10_decision_proposal.md) |
| P5 fold alignment | REVISE_SEED: align a plain named list to the **validated recorded fold prefix** with explicit `NULL`s; add the missing reader check that recorded sequences are a contiguous prefix (the reader accepted a planted gap); assemble live results from the existing compact acquired-handle list; document availability; migrate callers (one lifecycle test uses compact index 1 deliberately) | **Accepted.** Interior no-selection holes with later tests are unreachable on the baseline; the aligned view covers the reachable leading-skip, failed-tail and partial cases. `NULL` wording adopted: "this recorded fold has no test exposed in this collection; consult the fold record". Recipes: `Filter(Negate(is.null), wf$test_runs)` for available-only iteration and counts; guarded cleanup `inherits(run, "ledgr_backtest")`; check name membership before reading `[["k"]]` because unknown names also return `NULL`. | implementation_proposal |
| Fold-to-run accessor | REJECT | **Accepted.** Not proposed. | — |
| `close(wf)` | REJECT | **Accepted.** Not proposed. | — |
| H1 by-ID promotion reader retirement | REJECT: narrower read, lower cost, audit readable when `ledgr_run_info()` refuses on a damaged run field | **Accepted; changes the surfaces agent's recommendation.** Keep through C9 unless an equivalent selective path is demonstrated. P1 keeps the selective read (row lookup, not full run verification). | [deferrals](deferrals.md) |
| H1 fills reader retirement | PROCEED (evaluate at C9; `tibble::as_tibble(ledgr_results(bt, "fills"))` replacement) | **Accepted** for C9 evaluation only. | deferrals |
| H1 broker opening placeholder | PROCEED (C9; disclose removal of the refusal surface) | **Accepted** for C9. | deferrals |
| H1 by-ID walk-forward folds/scores | REVISE_SEED: preserve for C9 until M1-integrated cost and access comparisons on partial, failed and damaged studies | **Accepted.** | deferrals |
| H1 return projections | REVISE_SEED: C9 after M1 export and format work; test each consumer separately; arithmetic equality does not justify consolidation | **Accepted.** | deferrals |
| H1 pulse feature projections | PROCEED (keep both; teach the parameterised-map read) | **Accepted.** | [WS12 handoff](ws12_handoff.md) |
| H1 `strategy_identity` digest name | PROCEED (teach now; C9 rename of the extracted field to `strategy_hash` with NEWS migration) | **Accepted.** | deferrals, WS12 |
| H4 validation and PBO | REVISE_SEED: native PBO is evidence-bearing but neither PBO implementation can be supplied to the threshold criterion; DSR and MinTRL are the typed, hashed criterion hand-off | **Accepted; corrects the synthesis's evidence-chain statement.** | README, C10 |
| H4 business objectives, sweep review/filter/retention, synthetic PIT, signal helpers, walk-forward inspection | PROCEED | **Accepted.** | deferrals |
| H4 `ledgr_indicator_dev()` retirement | REJECT: keep the snapshot-only raw observation probe; teach the window semantics | **Accepted; changes the surfaces agent's recommendation.** WS12 documents raw-window semantics beside the pulse method. | deferrals, WS12 |
| C10.1–3, C10.9 | PROCEED | **Accepted.** Note added: the closed `source_metadata` vocabulary is vendor-shaped; test against a second provider before widening. | C10 |
| C10.4 one-way dependency | REVISE_SEED: allow companion-owned integration checks against installed ledgr; internal access is evidence to assess, not a mandate for a new export | **Accepted.** | C10 |
| C10.5 compatibility | REVISE_SEED: state tested ledgr versions or range, not only a minimum; P4 rule covers functions too | **Accepted.** | C10 |
| C10.6 graduation | REVISE_SEED: weigh demand, dependency or ownership cost, documentation and maintenance against a worked example; no mandatory dependency/licence penalty | **Accepted.** | C10 |
| C10.7 independent install/tests | REVISE_SEED: installed ledgr and a worked example that exercises the actual seam (seal-run-reopen for ingest; verified outputs for reporting) | **Accepted.** | C10 |
| C10.8 discovery | REVISE_SEED: supported versions, minimum install and tested example reachable from both sites; navigation layout stays with its publication owner | **Accepted.** | C10 |
| C10 location | REVISE_SEED: an operative acceptance record; manual carries rationale; `decisions.md` points to exact accepted sections while needed; amend roadmap and macro-plan ADR references on acceptance; keep modular constraints in their operative roadmap, synthesis and contracts | **Accepted; refines the maintainer's preference** (manual + `decisions.md`) by adding the operative acceptance record so new obligations have an operative source. | C10 |
| M1 revalidation | REVISE_SEED: add P5 prefix, identity, exposure, copy and cleanup checks, broader P1 corruption cases, P2/P3 replays; use the challenger's integrated-evidence table | **Accepted.** | [m1_revalidation](m1_revalidation.md) |
| WS12 handoff | REVISE_SEED: held-out key plus status, explicit absent slots, guarded cleanup, origin-only history metadata, full reviewed population, accepted integrated forms at publication | **Accepted.** | WS12 handoff |
| Explicit deferrals | PROCEED (record the H1/H4 capability objections for C9) | **Accepted.** | deferrals |
| CI and lint | Carry the TTR minimal-job blocker and comparative lint to WS13 preparation | **Accepted;** recorded separately in [../ws13_prep/certification.md](../ws13_prep/certification.md). | — |

No challenge item is rejected by this disposition. Items marked as changing
a recommendation reverse the surfaces agent's proposals, not a maintainer
decision.
