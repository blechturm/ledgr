# WS12 editorial sample · 2026-12-29

[Quickstart](quickstart.qmd) → [Reading a Run](metrics-and-accounting.qmd) →
[Experiment Store](experiment-store.qmd) · [Installed execution evidence](evidence.md)

**For maintainer review.** Why did an account worth over $17,000 fail
to buy ten shares at about $111 each? Follow the refusal, check how much
cash was available, then see whether a colleague can establish the same
facts. On a separate copy, change the open and see which answer changes.

**Handoff to release lead.** Published samples `e9a8e6d9` on
`prep/ws12-v0.3.0`, base `integration/v0.3.0` at `65ac3a8d`. Initial
notice `ffc55567`. [Update 17](https://github.com/blechturm/ledgr/blob/a96145ac/dev/release/v0.3.0/messages.md#update-17-2026-12-29--to-the-ws12-preparation-agent-others-for-information)
and its ownership table apply. Only this README, three Quarto drafts
and their evidence under `dev/audit/ws12/`. All 25 visible chunks passed.
No product, identity, shipping, dependency or gate change. No cut or
release qualification claimed. No integration requested.

## What to retain and what to change

Use the [R2 map](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_seed_v2.md#7-article-disposition)
with [D1–D5](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_synthesis.md#binding-decisions),
[M1–M7](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_maintainer_decisions.md#decisions)
and the [WS11b handoff](https://github.com/blechturm/ledgr/blob/e82fd43e/dev/audit/ws11b/ws12_handoff.md).
Keep the seven proposed guides conditional on complete offline tasks.

- **Retain** the existing snapshot, target-vector, indicator and source
  recipes, the ledger-to-equity explanation and the whole-file warnings.
  Keep exact formulas in `?summary.ledgr_backtest`, annualization choices
  in Metric Contexts, the failed-sale case in Execution Semantics, and
  weight rounding in Portfolio Targets. Reading a Run checks three figures
  directly. Experiment Store separates inspection from explicit repair.
- **Restructure** the opening path. The current Quickstart moves into
  sweeps before explaining an order. Metrics opens with an inventory and
  still counts seven result views, omitting reconciliation. The store
  article buries receipt after two variants and recovery. Keep the
  lesson-specific code visible even when the small shared recipe repeats.
- **Still present by source review.** 28 Quarto pages, 26 top-level,
  14,361 lines, 385 R chunks and 26 checkout fallbacks. The
  [six R2 failures](../../spikes/documentation_roles/probe_findings.md#findings)
  still have hidden prerequisites. Expose `snapshot_path` in Causal
  History and Minimum Variance, `objective_sweep` in Selection Integrity,
  the rule-file write in Strategy Authoring Tools, package attachment
  in Corporate-Action Cash and the adapter helper reached via
  `knitr::current_input()` in Adapter Authoring. This is a source check,
  not a repeat of the full execution survey.
- **Already addressed.** Cut 55/58 delivered attempt times, reconciliation,
  result IDs, reusable summaries, preparation, session discovery and the
  comparison/grid reads. The walk-forward article and opening help now
  describe earlier eligible history. The retired standalone reference
  entries are absent from `_pkgdown.yml`. Preserve the result methods.
  Use the lead's [matched 14-render classification](https://github.com/blechturm/ledgr/blob/a96145ac/dev/release/v0.3.0/README.md#render-classification-matched-baseline-2026-12-29)
  in place of the earlier Cut 51 list.
- **Coordinate.** M1 corrects README first. Its source still calls
  `load_all()` and lacks the rendered `system.file("doc", package = "ledgr")`
  line. Checking the search path alone misses namespace substitution.
  Re-knit outside the checkout with a path check. WS12 owns the
  [home-page exception](../cut58/ws119/pkgdown/README.md) after freeze.
  Test the agreed archive-install block in a full site build. An isolated
  home build already succeeds and cannot close the exception.

## What still depends on integration

| State at the coordination refresh | Teaching consequence |
| --- | --- |
| Verified here on `65ac3a8d` | Both purchases, calculation and receipt above. WS122 and Cut 62 are merged per update 16. Their retry, candidate admission and contiguous-grid checks belong to M1. |
| Accepted, awaiting integration or verification | Cut 61 WS123 governs stopped runs, recovery and Windows sources. Cut 63 governs direct selection from a complete review. Cut 64 governs admissibility, membership proof and the combined format change. Repeat receipt on new stores. Cut 65 governs mixed exports. |
| Accepted, separate work | Cut 66 in q1 `f1e4ee8a` affects history and preview printing. Cut 67 has a branch recheck at `cd00474e`. Wait for integrated promotion lookup and Cut 68 fold slots. For now follow `fold_seq` to `test_run_id`. Cut 69 governs ties and attribution. No membership correspondence claim before Cut 64. |
| Unresolved or pending evidence | Cut 70's supported-use boundary has a maintainer decision, the repair awaits challenge. Leave shared-settings advice open. Cut 71 terminal reference and release tooling remain with WS13. Retain the [terminal disclosure](../../../inst/design/contracts.md#contract-documentation-terminal-disclosure) and avoid performance claims. |

## Lead routing

- Help owners should document `quantity` by stage, the attempted price
  and cash columns in `?ledgr_results`, and the starting holding in
  `?ledgr_run_explain`. The current help documents the join keys.
  Distinguish the raw observation window in `?ledgr_indicator_dev`.
  Preserve the four worked-help substitutions required by M5.
- For [revision 62](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-62),
  retain the [38 WS12 occurrences](../../governance_guard/v0_3_0_review.csv)
  as reconciled on this base. Both decision references now use a historical
  permalink or rehearsal anchor. The 35 synthesis references use pinned
  historical ranges or named replacements, including second occurrences
  at scan lines 225 and 233. The pipeline row now states the trigger and
  route under revision 59. Outside those rows, the synthesis paragraph
  on future obligations needs a repair. Its link to
  `README.md#L187-L188` now lands on native representation. Use
  [authenticity](../../../inst/design/rfc/README.md#run-evidence-authenticity)
  and [external sources](../../../inst/design/rfc/README.md#public-external-sources).
  M6 supersedes the leftover D5 exclusion sentence. Keep site sources in
  the archive, outside installed guides and `inst/doc`. Retain twin checks
  pending D5. Replace live `ledgr_run_completion()` guidance in the styleguide
  home table and WS12 plan with `summary(bt, what = "completion")`.
  Carry [WS119's five proposals](../cut58/ws119/revision62_rows.md)
  and the M1 execution-map pointer into the wider revision 63 pass.
  The fragment starting “recorded fill association” still interrupts the
  [fill timing rule](../../../inst/design/contracts.md#contract-result-completion-and-valuation).
  Preserve the non-persistence clause when fixing the sentence.

### P4 wording for the lead

Draft for the numbered NEWS rebuild section, checked against
`e8287b3b^` and current [fact help](../../../man/ledgr_facts.Rd).
Only the calendar adapter had the named argument. The other constructors
took the evidence in data columns. The shared table goes to the fact
constructor before sealing.

> `ledgr_facts_sessions_qlcal()` removed `provenance`. Use `source` for the
> feed and `source_text` for a note. In `ledgr_facts_sessions()`,
> `ledgr_facts_membership_intervals()`, `ledgr_facts_membership_snapshots()`,
> `ledgr_facts_trading_status()`, `ledgr_facts_lifetime()` and
> `ledgr_facts_equity_corporate_actions()`, replace row `provenance`
> list-columns with typed source fields. Link rows to the constructor's
> `source_metadata` table using `source_metadata_id`. Use
> `set_source_metadata_id` for a membership set. Rebuild the snapshot.

Draft for [GitHub Release Entry](../../../inst/design/release_ci_playbook.md#github-release-entry),
beside the [C10 item 5 cross-reference](https://github.com/blechturm/ledgr/blob/e82fd43e/dev/audit/ws11b/c10_acceptance/planning_patches.md#5-release_ci_playbookmd-cross-reference-line).

> In NEWS, name each removed or renamed public function, argument, class
> and condition. Describe each breaking change to a documented result
> shape. Give the replacement or migration steps where available. This
> preserves the pre-CRAN policy and adds no compatibility guarantee,
> mandatory deprecation period or automated gate.

Apply this to the fold layout when Cut 68 lands. Reconcile version and
rebuild wording after Cut 64. Keep the three essays available in place.

## Smallest continuation after feedback

1. **Independent drafts, 3–4 author days.** Strategy Basics with a
   same-input comparison, Portfolio Targets, Indicators and import,
   then the six visible-setup repairs. Reuse WS11b's worked cases.
2. **Coordinate with owners, 3–5 days.** Execution, reproducibility,
   comparison limits and symptom routes. Prepare help proposals, README
   and navigation with the lead. Link the M1 ownership map in the manual.
   Finish the sweep and fold examples only as the relevant cuts land.
   Preserve the full selection population, distinguish a missing grid
   point from zero, and separate selection from held-out evidence.
3. **Frozen candidate, 2–3 days plus review.** Reconcile remaining API,
   reference, design and release wording. Execute the retained sources
   and offline tasks, verify candidate output, links and redirects,
   then do the cold read. Keep guides whose replacements fall short.
   WS13 repeats independent receipt and certifies the archive.

Planning estimate, assuming one editorial pass and timely decisions.
No exclusive time for drafting. Provisionally allow **2–4 exclusive
machine hours** through the lead for frozen example execution, one
render pass, site and artifact checks, outside WS13 package qualification.
This is a budget, not a measured runtime. A failed full site build or
late format change can push the final work beyond the three-day target.

## Maintainer review

1. Is the technical depth appropriate?
2. Does the writing feel clear, natural and understated?
3. Is the balance between explanation and executable code right?
4. Does the example show something genuinely useful about ledgr?
5. Does the progression from running to understanding to sharing work?
6. Should we use this approach for the remaining documentation?

No further product decision requested. Preparation pauses here.

## Second editorial checkpoint in progress

Lead, the maintainer accepted the direction and requested one revision
with local rendered samples. Reusing the isolated 65ac3a8d install.
Only the three drafts, one article at a time, in scratch on E:.
No full site, shared files, qualification or external publication.
Please flag a conflicting measurement window through the usual messages.
