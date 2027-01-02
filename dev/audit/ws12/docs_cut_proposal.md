# WS12 documentation cut proposal

Stage E, after product freeze. Compared with [c5c2da2b9](https://github.com/blechturm/ledgr/commit/c5c2da2b94a4b3bc10566701ebd830fc646252da).
The lead registers and sequences the cut. Independent cut review and
maintainer acceptance precede shipping edits. No change to execution or identity.

## 1. Establish the reader paths

Paths below use `vignettes/<name>.qmd`. Same-name drafts are in this
directory. [R2 §7](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_seed_v2.md#7-article-disposition)
gives the destinations. Integration has no article changes since preparation.

| Destination | Files and source of edits |
| --- | --- |
| Installed first | Use the drafts for quickstart, strategy-development, strategy-authoring-tools, metrics-and-accounting, data-input-and-snapshots, experiment-store and indicators. Preserve the same-input comparison and note, receipt by copy and dated TTR check. |
| Optional depth | Extract `articles/strategy-patterns.qmd` from the current strategy-authoring-tools rules, memory, script and patterns sections with its [patch](visible-setup.patch) setup. Keep a working offline authoring route. The Portfolio Targets draft replaces the main page. |
| Site candidates from drafts | execution-semantics, research-workflow, sweeps, walk-forward and reproducibility. Retain the integrated warm-up, fold cleanup and admissibility rules. |
| Site candidates from same-name patch hunks | causal-history, minimum-variance, selection-integrity, corporate-action-cash, corporate-action-adapter-authoring, custom-indicators, point-in-time-inputs, ttr-indicators, missing-data-and-sessions, metric-contexts-and-conventions, risk-and-cost, survivorship-bias and research-to-production. Keep the adapter recipe visible. |
| Remaining pages | Remove the checkout loader from leakage (lines 21–35), keep its public setup and retarget links. Keep articles/who-ledgr-is-for and articles/why-r accessible with the third essay. No external move. |

Move to `vignettes/articles/` only after step 2 proves the offline task.
Retain any failing guide. Preserve slugs and the TTR redirect. Update
`.Rbuildignore` with each move. Keep the approved composition bar and the
two tables. Other retained plots need M7 sign-off, captions and alt text.

## 2. Establish help before moving guides

[Help proposals](help-proposals.md) supply the wording and examples.
Pin roxygen collation before regeneration (H5b). Below, each `R/<stem>.R` maps to
`man/ledgr_<topic>.Rd` unless named explicitly. Regenerate only affected help.

| Purpose | Source → topic |
| --- | --- |
| Discovery and inspection | ledgr-package → ledgr-package.Rd, signal-strategy → signal_strategy, availability-results → run_explain, backtest-results → results, snapshots-list → snapshot_list. Keep WS135 discovery, WS136 displays and DuckDB settings. |
| Feature and pulse distinctions | indicator-dev → indicator_dev, pulse-snapshot → pulse_snapshot, indicator → indicator_register, indicator_get, indicator_list. Use public cleanup. |
| Worked offline tasks | history-frame → history_frame, sweep → sweep, sweep-review → sweep_review, walk-forward → walk_forward, strategy-extract → run_strategy. Preserve rank versus ID, selected fold, trust and cleanup. |

Retarget only links to moved IDs and regenerate the corresponding Rd
pages. Additional `R/*.R` stems from the current link scan are
availability-facts, availability-policy, backtest, condition-reference, demo-strategies, experiment, feature-map, history-policy, indicator-adapters, precompute-features, promotion-context, run-store, snapshot_adapters, strategy-preflight, validation-dsr, validation-k-ratio, validation-min-track-record, validation-pbo. Check aliases and examples against WS11b (M5). Route R2’s `DESCRIPTION` Suggests
entry for purrr through the lead.

## 3. Reconcile shared files and verify

- [Shared copy](shared-copy.md) → `README.Rmd`, generated `README.md`,
  `_pkgdown.yml` and `NEWS.md`. Use the receipt recipe once. Apply
  [M1’s correction](../m1/followup/README.md) at `README.Rmd` lines 66–72.
  Test the homepage installation block. Add only missing selection,
  provenance, rebuild and [measured-cost](shared-copy.md#saving-runs-and-opening-verified-snapshots)
  text after lead review. Keep integrated schema, membership,
  completion and fold guidance. Coordinate export copy with M1.
  Preserve the required Sharadar sentence in current NEWS and articles.
- Lead reconciles `inst/design/manual/{execution_fold_core,identity_contract,snapshots_data,sweep,walk_forward_machinery}.{qmd,md}`
  against the switched core, native snapshot rule 6 and fold evidence.
  Distinguish historical examples from current instructions.
- Reconcile `inst/design/{contracts,vignette_styleguide,release_ci_playbook}.md`
  and `tests/testthat/test-documentation-{discovery,example-style,indicators,strategy-context,terminal-disclosure}.R`
  with [R2 D5](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_synthesis.md#d5-verify-the-installed-and-published-artifacts-before-dropping-old-coverage).
  Keep detecting assertions for excluded files in checkout CI.
- Adapt `tools/check-readme-example.R` to knit outside the checkout and
  assert the installed namespace path. Run all visible code independently,
  including helper script and personal package. Check economic values by
  instrument and decision time, reopening, disclosure and closure.
  Verify archive and no-guide routes,
  local help, browser-free HTML, site links, anchors, generated Markdown
  and `llms.txt`. Retain the matching `.md` and `*_files/` twins,
  `tools/render-vignettes-gfm.R --check --all` and its
  `.github/workflows/R-CMD-check.yaml` step until replacement coverage passes.
  Then retire them together under lead approval. Finish with the
  maintainer cold read and WS13 independent receipt. M6 waits for CRAN.

Allow 8–12 author days and 2–4 scheduled machine hours for documentation
verification. Qualification stays separate.
