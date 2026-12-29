# Documentation roles and inspection teaching

**Stage 7 · Decision synthesis · R2 · v0.3.0 · 2026-12-26.**  
**Status** — Accepted 2026-12-26 with [M1–M7](rfc_documentation_roles_v0_2_3_maintainer_decisions.md#decisions) after Stage 8 and its patches.
[Revision 59](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-59) records acceptance. The [WS12 cut](README.md#documentation-roles-pin-reset)
owns implementation and contract amendments. WS13 verifies the independent handoff.
**Amended 2026-12-28.** The maintainer accepted the [teaching amendment](#public-workflow-teaching) under [revision 65](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65).
**Clarified 2026-12-29.** The [WS12 handoff](#ws12-workflow-friction) keeps unresolved workflow friction as evidence under [revision 67](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-67).
[Brief](rfc_documentation_roles_v0_2_3_synthesis_brief.md#L3-L13) · [RFC cycle](../rfc_cycle.md#L28-L43) ·
[Scope freeze](../ledgr_roadmap.md#scope-freeze) · [Revision 44](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-44) · [Revision 52](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-52)

**Stage 8 patches, 2026-12-26.** The [final review](rfc_documentation_roles_v0_2_3_final_review.md)
returned PASS_AFTER_PATCHES. Its F1 and F4 patches are applied in place:
- D2 and open question 3 now follow the single-session receipt of M7;
- five citations are corrected.

No decision changed. F2 and F3 patch the [maintainer decisions](rfc_documentation_roles_v0_2_3_maintainer_decisions.md).

The design weighs [seed v1](rfc_documentation_roles_v0_2_3_seed.md), the [Type 2 response](rfc_documentation_roles_v0_2_3_response.md)
and [brief](rfc_documentation_roles_v0_2_3_response_brief.md), the [Stage 4 dispositions](rfc_documentation_roles_v0_2_3_response_review.md#L23-L64),
and [seed v2](rfc_documentation_roles_v0_2_3_seed_v2.md). Evidence comes from the
[seed probe](../../../dev/spikes/documentation_roles/probe_findings.md), [response probe](../../../dev/spikes/documentation_roles/response/evidence.csv)
and [synthesis rerun](../../../dev/spikes/documentation_roles/synthesis/evidence.csv). Source references
are to `84aa4d78`. Executed observations use the installed `2b5a36fd` archives on Windows R 4.6.1.
The receiving test was same-host, and the folding test was a scratch article. The frozen API,
full site, maintainer cold read and independent handoff still need their scheduled verification.

## Binding decisions

### D1. Assign one reader task per page and protect complete offline tasks (Q2–Q4, Q6–Q7)

- Use the four Diátaxis roles. Tutorials share a redistributable example and run independently.
  How-to guides state prerequisites and show a result. Explanations own the reasoning. Roxygen,
  installed help and the generated reference own exact behaviour and conditions. Index worked
  examples by research question. Use Get Started, Learn, How-to, Concepts, Examples, Reference
  and News on the existing site. [Revision 47](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-47) ·
  [Styleguide](../vignette_styleguide.md#article-roles)
- Baseline installed set in the certified archive built with vignettes is Quickstart, Strategy
  Basics, Portfolio Targets, Reading a Run, Importing And Sealing Market Data, Experiment Store
  and Indicators. Use seed v2's article dispositions as the WS12 working map. Put site-only
  depth under `vignettes/articles/` and label those links accordingly. Keep URLs and vignette
  IDs where a title change suffices. Keep Strategy Patterns as optional site depth and
  put the worked rule change, same-input comparison, research note and in-sample limit together
  in Strategy Basics. Research Workflow becomes the single-purpose explanation What A Comparison
  Establishes. [Seed v2 map](rfc_documentation_roles_v0_2_3_seed_v2.md#L259-L290)
- Help is the offline reference for every documented install. README and `?ledgr` name the
  certified archive and explain guide discovery with `vignette()` and `system.file("doc", ...)`.
  The install without guides gives the route to that archive and local help. For each move,
  exercise the complete essential task offline, with stated setup and an observable result.
  Start with worked help examples for sweeps and promotion, held-out evaluation, causal history
  and rerun prerequisites. Keep any guide installed until help or another installed guide
  carries the task. Exercise risk, sessions and PIT prerequisites where an offline task needs
  them. Seven is a starting set. The rerun found 26 guides in one arm and zero in the other,
  with no archive-build direction in package help. That supports differentiating the install
  routes. It supplies no usage estimate or basis for a quota. [WS12 discovery](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-diataxis) ·
  [Installed evidence](../../../dev/spikes/documentation_roles/synthesis/evidence.csv#L20-L35)
- Keep TTR Indicators as a separate one-task site how-to once installed Indicators teaches a
  dated TTR declaration, reading stored feature evidence, readiness and the resolution/installed
  version boundary. Help owns exact names, formulas and refusals. Preserve the adapter and causal
  preparation boundaries. Test both the current URL and the retired `ttr-and-adapter-indicators`
  redirect. [Indicator Teaching](../contracts.md#contract-documentation-indicators) · [Redirect](../../../_pkgdown.yml#L89-L90)
- Put the full symptom table on the article index. In `?ledgr`, give first calls and local
  destinations for a missing buy (completion, explanation), warm-up (pulse and history at the
  cutoff), an incomplete run (completion, valuation) and an unavailable source (run list and
  info). The site adds cash, walk-forward and reproduction routes.
  [Seed v2 routes](rfc_documentation_roles_v0_2_3_seed_v2.md#L128-L138) ·
  [WS12 symptom review](../ledgr_v0_2_3_spec_packet/macro_plan.md#r2-research-teaching)

### D2. Run first in Quickstart and receive first in Experiment Store (Q1)

Quickstart uses four short chunks on the whole bundled `ledgr_demo_bars`. Seal it, show the
vector strategy, run and display, then explain one funded purchase and one cash refusal from
the record. Give the decision and attempt clocks, fill quantity and price when present, and
the refusal reason. Explain that a later target is stated anew. The baseline bought 10 DEMO_02
at 65.5253658521718 on January 29, 2018, from the January 26 decision. DEMO_01's December 14,
2021 decision targeted 10, had quantity and resulting position zero, and returned `no_fill` /
`insufficient_cash` in a `DONE` run. These are fixture observations. Recheck the public fields
and timestamps on the candidate. [Maintainer direction](rfc_documentation_roles_v0_2_3_response_review.md#L34-L55) ·
[Executed demo](../../../dev/spikes/documentation_roles/synthesis/evidence.csv#L2-L19) ·
[Attempt-time design](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L138-L155)

README and the homepage state the supported scope in ordinary prose without a slogan. Show an
outcome from the reopened demo, then link directly to Experiment Store's receiving procedure.
The procedure starts with a closed compatible file supplied by a sender, makes a writable
copy and uses discovery, verification and inspection. In the article's single R session, a
visible sender recipe creates the same fixture. D4 governs how that recipe is placed and shown.
The article then closes every handle, copies the file under a new name, deletes the original and
reopens the copy to recover the same answers (M7). One sentence says a real recipient does this
on their own machine. The article starts no second R process, and receipt reads only the copy.
No bundled database, mandatory download or demo API is needed. The probe reopened a renamed copy
after removal of the original and recovered both outcomes with identical file bytes. The Stage 8
rerun repeated this inside one session ([single-session receipt](../../../dev/spikes/documentation_roles/final_review/receipt_one_session.txt)).
The earlier read-only
control raised `duckdb_error`, which supports making the writable copy explicit.
[Revision 49](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-49) ·
[Receipt probe](../../../dev/spikes/documentation_roles/synthesis/probe.R#L19-L67) ·
[Read-only control](../../../dev/spikes/documentation_roles/response/evidence.csv#L22-L34)

Experiment Store also teaches whole-file inventory and disclosure, including archived runs
and unselected settings. Cover redistribution rights, strategy and helpers as text, explicit
recovery, and a separate write on a copy. Distinguish inspection from trusted rerun and
explain outstanding dependencies and what snapshot verification proves. Keep the independent
second-host handoff on rendered instructions in WS13. Route a failed handoff on a compatible
writable copy to the owning cut. [Portability guarantees and limits](rfc_snapshot_portability_v0_2_3_synthesis.md#L25-L47) ·
[WS12 and WS13 at synthesis](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L1942-L1966) ·
[Rehearsal](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-portability)

### D3. Teach inspection by the question and its evidence
> [Amendment, 2026-12-28](#public-workflow-teaching) adds the WS12 objective for using public results.
- **Author with a healthy run.** Show the default display, follow the warning to one of the
  four focused reads (completion, valuation, actions, sizing), then explain or extract values.
  Teach silent `s <- summary(bt)`, explicit `print(s)` in functions and loops, and zero store
  reads when reprinting it. A focused read has its own source boundary and can succeed where
  the overview refuses. [Accepted overview and focused reads](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L56-L95)
- **Recipient.** Discover runs and sessions, verify the recorded source where required, then
  choose the read. Teach what durable evidence can answer with an unavailable external source
  and the named refusal for snapshot-dependent reads. Indicators shows recorded versus configured
  feature identity and distinguishes proven-empty preparation, unavailable evidence and
  integrity refusal. Preparation records definitions. Motive, consultation and unrecorded
  factor values or predictions cannot be inferred. Snapshot proof establishes the bound inputs.
  [Reader classes](rfc_snapshot_portability_v0_2_3_synthesis.md#L175-L183) ·
  [Feature identity source](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L107-L115) ·
  [Preparation reader](rfc_inspection_reporting_api_v0_2_3_synthesis.md#36-inspect-a-colleagues-file)
- **Decision and cash.** Key explanation by instrument and decision time. Show the two risk
  targets, attempt time and outcome, fill quantity and price, and resulting position. Teach
  reverse lookup with a missing attempt time and an explicit `!is.na()` guard. Read
  reconciliation for cash and exposure. Join it to diagnostics by `run_id` and
  `diagnostic_seq` only when both are needed. Tutorials distinguish no request, no change,
  fill, refusal and incomplete run. Why A Target Can Differ explains the failed sale, opening
  gap, costs, rounding, risk, final bar and a completed run with refusals. Portfolio Targets
  uses one starting book to compare reserved holdings, target sizing and fills. Help owns the
  code vocabulary. [D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#L117-L133) ·
  [WS12 sizing case](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L2028-L2035)
- **Comparison.** Use `wf$candidate_comparison` for train/test association within session and
  fold, and follow `test_run_id` to the actual run. The explicit grid lookup uses session and both
  full fingerprints. Filter a worked example while retaining criterion, bounds, opening policy,
  valuation flags and score state. Show a numeric score, an admitted setting with no test and a
  withheld or failed result. Explain missing evidence and zero separately. Correct the warm-up
  claim in the article and opening help through the accepted route. Demonstrate eligible
  pre-scoring history, explain portfolio carry separately and cover both clocks.
  [Comparison design](rfc_inspection_reporting_api_v0_2_3_synthesis.md#35-see-who-reached-the-test) ·
  [Warm-up route](rfc_inspection_reporting_api_v0_2_3_synthesis.md#37-routes-outside-this-rfc) ·
  [Article](../../../vignettes/walk-forward.qmd#L130-L145) · [Opening help](../../../man/ledgr_opening.Rd#L13-L17)

### D4. Keep executable teaching code visible and use the accepted example style

Adopt seed v2's thirteen house rules for this teaching pass. Begin with the problem and prefer
bundled data. Use one executable source per example. Remove incidental setup, reuse a visible
recipe, or fold it visibly. Hidden chunks hold render settings only. Use `|>`, dplyr, tidyr
and purrr for table work, reshape list-columns explicitly and join on returned keys. Show one
keyed join, one parameter expansion, one bind across runs and one plot where they answer a
reader's question. Use structured values instead of parsing displays or reading private SQL.
Teach complete named numeric vectors with base R and ledgr inside the standard strategy,
then equivalent ledgr pipelines. Preserve the separate qualified-call example for package
dependencies and source recovery. Keep one core help example independent of optional packages.
Guard other examples with `@examplesIf` for each required package and use declared Suggests
for optional teaching dependencies, including purrr at WS12. Route API gaps to their owners.
[House rules](rfc_documentation_roles_v0_2_3_seed_v2.md#L36-L78) ·
[Advanced reproducibility teaching](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L1952-L1957) ·
[Current Suggests](../../../DESCRIPTION#L32-L52)

The scratch pkgdown 2.2.1 / Quarto 1.6.42 build emitted a `details` element containing the
executable setup. Disabling `code-fold` removed the fold while the example still ran. Use
`#| code-fold: true` only when the installed and published artifacts expose the code to readers,
including on the browser-free route. Leave the setup expanded on any surface where it would
otherwise disappear. [Fold control](../../../dev/spikes/documentation_roles/synthesis/evidence.csv#L36-L43)

### D5. Verify the installed and published artifacts before dropping old coverage

| Existing checkpoint | Required evidence |
| --- | --- |
| Render and README CI | Use a clean installed namespace with an explicit namespace path check. Knit `README.Rmd` outside the checkout and put the contracted discovery line in that source. Derive `README.md` from it. |
| WS12 closeout and release | Execute published examples independently of rendering, using only visible code and stated prerequisites. Include top-level sources and `vignettes/articles/`. Repair hidden snapshot paths, sweep and file setup, library attachment and adapter helper lookup. Check the actual result for each essential task. |
| Topic suite and M1 | Assert economic values by instrument and decision time. For receipt, detect a planted wrong fill and refusal. Keep M1's separate short and affordability witnesses on both clocks with a funded control. Check authored reference tables against behaviour. `R CMD check` executes the help examples. WS11a owns designed displays. |
| Each move and WS13 | Check the tarball, installed HTML and site URLs, anchors and redirects. Exclude site-only sources with `.Rbuildignore` and move any check that needs an excluded source to checkout verification with its detecting assertion. Verify both install routes, named lookups and usable browser-free content. |
| WS12/WS13 output and freshness | Check candidate rendered articles and generated site Markdown for missing required wording and startup debris. Check the disclosure in current NEWS and align release copy with the evidence. Verify current generated Markdown and `llms.txt` alongside installed guides and help. Retire the twins and their freshness command together only once these replacement checks pass on the candidate. |

[README checker and setup](../../../tools/check-readme-example.R#L37-L55) · [README source](../../../README.Rmd#L9-L23) ·
[Earlier probe findings](../../../dev/spikes/documentation_roles/probe_findings.md#L25-L50) ·
[R2 artifact checks before M6](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/rfc/README.md#L329-L355) · [M1](../ledgr_v0_2_3_spec_packet/macro_plan.md#readme-execution-checks) ·
[Playbook](../release_ci_playbook.md#L205-L215)

Cut 30 supplies the retired pin machinery disposition. Close TR-1 through this design and its
contract amendments. Drop TR-2's ratchet and replace its freshness duty as above. Route TR-3's
article-only claims to the M5 help audit. Keep TR-4's table-against-behaviour check and review
condition aliases and prose without a source scan. Close TR-5 and TR-6 on Cut 30's evidence.
[Plain suite record](README.md#test-suite-plain) · [TR-1–TR-6](../audits/v0_2_2_teaching_reference_audit.md#L187-L256)

Source and tooling repairs can precede the native cuts. Cut 55 supplies attempt time,
reconciliation and the grid. Native cut 3 supplies snapshot provenance. WS11a delivers the
remaining inspection and display work, with comparison after the native cut 1 repair. WS11b
settles public names and overlaps. Cuts teach what they change. Review the rendered pages once
on the frozen API after WS11b and WS14, including the cold read and essential plot sign-off.
WS13 certifies the matching archive, site and receipt. [Revisions 57–58](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L3622-L3671) ·
[WS12 editorial timing](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L1802-L1815) ·
[Cold read](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-portability)

## Alternatives weighed

- **Receive-first Quickstart, a bundled closed store or a locally generated stand-in.** F1 exposed a
  real receiving task. Run-first follows the maintainer's tested choice and reaches an explained
  result with bundled data. Give receipt its own entry and a separate process. A bundled copy
  adds distribution and regeneration costs. A locally executed recipe alone only demonstrates
  authoring. [F1 disposition](rfc_documentation_roles_v0_2_3_response_review.md#L27-L47) ·
  [Earlier handoff evidence](../../../dev/spikes/documentation_roles/response/evidence.csv#L22-L34)
- **Five guides, a fixed count or today's entire installed set.** Five omits sizing and
  indicator prerequisites. Retaining every guide regardless of task duplicates optional depth.
  The move-by-task rule answers F2 and preserves coverage when a compact help recipe fails.
  The comparison evidence measures distribution costs and leaves reader preferences unmeasured.
  [F2](rfc_documentation_roles_v0_2_3_response_review.md#L28) ·
  [Archive sizes](../../../dev/spikes/documentation_roles/probe_findings.md#L17-L25)
- **Merge away the TTR how-to.** Keep a focused home for the adapter walkthrough while
  installed Indicators covers the offline task and help owns the exact rules. This preserves
  the two reader needs without requiring a second installed guide for TTR.
  [Maintainer direction](rfc_documentation_roles_v0_2_3_seed_v2.md#L327-L334) ·
  [Earlier merge proposal](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L2007-L2016)
- **One inspection ladder, a universal result join, or summary text as an oracle.** F3 and F4
  identify different reader inputs and different key scopes. The receipt and comparison
  procedures use the appropriate reader and keys. Returned values detect wrong instrument,
  reason or fill claims that transcript checks can miss. [Response findings](rfc_documentation_roles_v0_2_3_response.md#L98-L179) ·
  [Planted value controls](../../../dev/spikes/documentation_roles/evidence/verify.csv#L2-L9)
- **Source-only wording checks, a pin registry, a content skill or a second book/site.** F5 and
  F6 expose archive omissions and render-only failures. Verify the candidate deliverables
  directly with the existing checks. A maintained content copy introduces another freshness
  obligation without replacing an executable source. [F5–F6 disposition](rfc_documentation_roles_v0_2_3_response_review.md#L31-L32) ·
  [Plain suite](../../../tests/README.md#L64-L74) · [Publication boundary](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-44)

## Amendments and maintainer routing

| Accepted text or written direction | Disposition at the receiving cut |
| --- | --- |
| [Example Style And Article Placement](../contracts.md#contract-documentation-example-style) | Extend site-only placement to approved optional depth and carry the example conventions in D4. |
| [Installed Documentation Discovery](../contracts.md#contract-documentation-discovery) | Bind the installed spine, both install routes, local help as reference and task-based substitutions. Keep interactive and browser-free lookup for installed guides. |
| [Indicator Teaching](../contracts.md#contract-documentation-indicators) | Replace the installed TTR adapter requirement with the conditional site how-to and installed Indicators task in D1. This supersedes any TTR merge direction in the [R2 map](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/rfc/README.md#L378-L389) and [WS12](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L2007-L2016). |
| [Strategy Context Teaching](../contracts.md#contract-documentation-strategy-context) | Update affected article and labelled-example paths, including causal history, strategy patterns and the estimation example. Preserve the executed strategy and history obligations and the callback-table check. |
| [Terminal And Release Disclosure](../contracts.md#contract-documentation-terminal-disclosure) | Update paths and enforce the same verbatim sentence on the generated articles and current NEWS. Preserve its upstream evidence condition. |
| [WS12 recorded-decision and Quickstart directions](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L1918-L1949), [repeated reading order](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L1992-L2001), [styleguide §12](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/vignette_styleguide.md#L685-L700), [R2 working map](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/rfc/README.md#L378-L407) | Maintainer reconciles inspect-before-constructing and the old placement proposals with D1–D2. Keep the reopened README evidence and the cold read from homepage through receipt. |
| [WS12 Markdown-render direction](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L1817-L1826), [styleguide render instruction](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/vignette_styleguide.md#L15-L18), [R2 freshness direction](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/rfc/README.md#L326-L338), [playbook freshness steps](../release_ci_playbook.md#L92-L103) and [release checklist](../release_ci_playbook.md#L205-L215) | Supersede tracked-twin generation and freshness when D5 passes. Maintainer adopts the revised styleguide and canonical homes, including the existing [code clarity](../vignette_styleguide.md#code-clarity) and [home table](../vignette_styleguide.md#canonical-homes). |

Ask the maintainer to record the two [Stage 4 candidates](rfc_documentation_roles_v0_2_3_response_review.md#L62-L64)
for WS11a review: `run_id` on all result tables and compact sweep settings in the print.
They are product proposals for that cut. WS12 uses only keys and display cues that land.
Record purrr in Suggests at WS12. Confirm retirement of the remaining [revision 53 template
comparison](../ledgr_v0_2_3_spec_packet/macro_plan.md#L1888-L1916) now that D2 chooses visible
fresh setup. The helper is withdrawn. The independent receipt witness remains due.

## Open questions for the WS12 spec cut

1. What certified archive name, acquisition/install command and local help links identify the
   matching offline build? Default to the certified source archive with built vignettes.
   Exercise that published route in WS13.
2. Which compact help examples carry each displaced essential task on the frozen API?
   Start with the four in D1 and keep the affected guides installed where the route fails.
   The existing R2 map carries the result.
3. Which existing checkout and candidate steps will receive the relocated assertions and
   generated Markdown checks? Default to checkout verification for excluded sources and
   candidate output checks for disclosure and freshness. A failing replacement retains the
   old path or check. The cut also chooses the final fixture row keys and the in-session copy
   path under D2 and M7. WS13 executes the second-host handoff from the rendered instructions.

## Future obligations for the RFC pipeline

R2 adds none. Carry forward the accepted triggers for [run-evidence authenticity and public
external sources](README.md#L187-L188). An authenticated or tamper-evident experiment claim or a
public API for binding, moving or rebinding an external source first requires its separate RFC.

## Speculative horizon

Quarto reports, an explorer, follow-up inspection reads, real-market demo data and persistent demo
caching stay outside this cut. [H137](../horizon.md#h137) · [H067](../horizon.md#h067) ·
[H141](../horizon.md#h141) · [H131](../horizon.md#h131) · [Demo scope](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L1913-L1916)

Stage 8 checks the dispositions against seed v2 and maintainer direction, the cited public
surfaces, and the worked evidence. Changes to `tickets.yml`, contract text and the pipeline
belong to their receiving stages. [Final-review scope](../rfc_cycle.md#L238-L255)

<a id="public-workflow-teaching"></a>
## Amendment · From inspection to analysis in R, 2026-12-28

Use the [WS11b examples](rfc_inspection_reporting_api_v0_2_3_synthesis.md#public-workflow-audit)
in the existing [WS12 teaching pass](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-public-workflows).
A reader should be able to repeat the analysis from visible code and
documented results. Show the public call, the relevant fields and the
next decision. Keep filtering, plotting and documented joins in ordinary R.
Show when a step needs the original evidence, how to find the test run
and which resources the reader must close.

For example, use a small table to plot scores and retain the ranked
population for selection. Once [M1 Q6](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65)
is available, select explicitly from the review. Moving a displayed ID
back to the original sweep can change the selection audit. Show how an eligible benchmark can have undefined Sharpe.
Use the existing example checks and cold read. Keep article placement,
coverage and the independent receipt exercise intact.

<a id="ws12-workflow-friction"></a>
**Clarification, 2026-12-29.** When teaching the accepted examples exposes
public-workflow friction that teaching cannot resolve, keep it as evidence
for the existing later reviews in [H141](../horizon.md#h141),
[H001](../horizon.md#h001) and the [v0.3.1 research workflows](../ledgr_roadmap.md#research-read-followups).
D1–D5, M1–M7, the article disposition, offline discovery and the existing
verification duties stand. No new documentation review mechanism follows.

| Target | Addressed passage | Disposition | Replacement or retained address |
| --- | --- | --- | --- |
| This synthesis | D3, following the evidence into analysis | Amended | [Public workflow teaching](#public-workflow-teaching) |
| This synthesis | D1–D2 and D4–D5 | Unchanged | [Binding decisions](#binding-decisions) and [M1–M7](rfc_documentation_roles_v0_2_3_maintainer_decisions.md#decisions) |
