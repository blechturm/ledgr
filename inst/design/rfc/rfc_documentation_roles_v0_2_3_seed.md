# Documentation roles, inspection teaching and checks

Stage 2 · Seed v1 · Type 2 · Claude Opus 5.5 · 2026-12-26 · v0.3.0, retained v0.2.3 packet

**Proposal for independent Type 2 review** of the [R2 cycle](README.md#documentation-roles-pin-reset),
observed at `release/v0.3.0` `2b5a36fd` (Cut 55 open; origin's planning-only `6a42418b..937387a9`
changes no input). Evidence: [probe findings](../../../dev/spikes/documentation_roles/probe_findings.md)
(**E1–E8**), [comparative research](../../../dev/spikes/documentation_roles/comparative_research.md) (**R**).
**[O]** observed · **[B]** binding · **[P]** proposed · **[Q]** maintainer decision · **[F]** after v0.3.0.
Nothing here changes a contract, test, page or ticket.

## 1. Question and short answer

How should ledgr organise, check and maintain its documentation so a researcher learns it by
running, inspecting and explaining real results, and how should the accepted inspection design
shape that? Seven recommendations follow.

1. **Inspection is the spine of the learning path, not of every page:** Run → Inspect → Explain →
   Hand off → Modify → Compare on one small multi-asset example. How-tos stay task-shaped.
2. **Start by running, not by opening a shipped file** [Q1]. A bundled three-bar store is ~10 MB,
   fails to open read-only and needs regeneration at every format bump (E7).
3. **R help is the offline floor** [Q2]. The advertised install builds no guides (E1). `?ledgr`
   gets a start-here workflow and symptom table; the certified archive is the offline route.
4. **Install fourteen guides; move the rest to site-only articles** [Q3]. Each page costs
   1.1–2.6 MB whatever its length (E2); `vignettes/articles/x` keeps its `articles/x.html` URL.
5. **Fix how pages are checked before tightening what they say.** Renders run the source tree (E3),
   the contracted README line lives only in a hand-edited render (E4), six articles need hidden
   state (E5). Render against the installed package; run visible code outside the checkout.
6. **Protect economic teaching with value assertions; pin no output** (E6). Print layouts are
   product surface owned by WS11a.
7. **The v0.2.2 pin reset is largely done.** Cut 30 replaced 681 assertion sites with nine tests.
   TR-2, TR-5 and TR-6 lapse; TR-1, TR-3 and TR-4 survive in narrower form (§7).

## 2. What changed since the v0.2.2 audit

| Audit claim (2026-10-06) | State at `2b5a36fd` | Consequence |
| --- | --- | --- |
| 681 documentation assertions, 68% exact output or prose | **[O]** 9 `test_that` blocks, 348 lines. `tests/README.md` bans text pins outside contracts | The pin problem is solved. Keep the rule. |
| `claims.yml`, LTB IDs, untagged blocks | **[O]** Both retired by the [plain suite](README.md#test-suite-plain) | TR-6's tagging lapses |
| No freshness gate for `.md` renders | **[O]** `render-vignettes-gfm.R --check --all` is a [playbook](../release_ci_playbook.md) release step. No CI job runs it | Freshness lapses with every product change (§7) |
| `ttr-indicators` contradicts the contract | **[O]** The [contract](../contracts.md#contract-documentation-indicators) now names it the installed adapter article, and a test pins its title | The conflict is now with WS12's merge plan ([Q4](#9-decisions-for-the-maintainer)) |
| Behaviour taught only in articles (8 gaps) | Partly stale, since dense mode and other names changed | Recheck at M5 against current help |
| Condition classes unverified | **[B]** [Codebase gates](../contracts.md#contract-verification-store-and-codebase-gates) make alias and prose a review rule. Scans retired | TR-4's scan conflicts with accepted policy |

**[O] New since the audit.** CI runs `--no-build-vignettes` and pkgdown builds only on `main`, so a
broken article first shows in the local release build. Hidden setup chunks `load_all()` the checkout
(E3), so the README "installed" check exercises the source tree.

## 3. Binding inputs

The [Documentation Contract](../contracts.md#documentation-contract), in force until amended.
Revisions [47](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-47) (Diátaxis),
[49](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-49) (no slogan),
[44](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-44), [52](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-52)
and [53](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-53), [WS12](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-diataxis)
routing and the [scope freeze](../ledgr_roadmap.md#scope-freeze). [Inspection revision 3](rfc_inspection_reporting_api_v0_2_3_synthesis.md#3-decisions)
with [D1–D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md), its Section 10 teaching
obligations and Section 11 disclosures. [Portability](rfc_snapshot_portability_v0_2_3_synthesis.md#1-guarantees-for-v030)
G1–G5, [reader classes](rfc_snapshot_portability_v0_2_3_synthesis.md#reader-dependencies) and
whole-file disclosure. [Native revision 4](rfc_native_representation_v0_2_3_synthesis.md#38-release-boundaries--q5)
retires public JSON fields over three cuts.

## 4. Proposed architecture

```text
README / homepage   what ledgr is, scope, one run explained from its reopened record
      |
Learn (installed tutorials)     Quickstart -> Strategy Basics -> Portfolio Targets -> Reading a Run
      |                                   \  Research Workflow (one run to a claim)
How-to (installed unless marked)  Import data · Indicators · Causal history · Costs and risk
      |                           Sweeps · Walk-forward · Experiment store · Reproducibility
      |                           site: custom & TTR indicators, PIT inputs, sessions, actions, adapters
Concepts (site; one installed)  Why a target can differ from a fill (installed) · leakage
      |                         selection integrity · metric conventions · research to production
Examples (site)   Minimum Variance · Survivorship Bias (indexed by research question)
Reference (R help, always offline)  ?ledgr start here and symptom table · every exported function
```

**[P] Principles.** One job per page, where Diátaxis improves reading; a worked example teaches or
explains and is indexed by its research question, with no fifth role. One small, redistributable
multi-asset example runs from README through Reading a Run and the handoff (§5.2); specialist pages
may bring their own data. One home per concept, which other pages gloss and link. Help carries
exact rules, and every installed guide links its help topics.

**[P] What a reader knows when.** Five minutes (README): daily long-only equity research, close to
next open; one run's fill and refused purchase explained from its reopened record. Thirty minutes
(Quickstart, Strategy Basics): run, inspect, explain, hand off, edit a rule, meeting snapshot,
experiment, `ctx` and timing where needed. First project: own data, features, sizing, costs,
comparison, sweep, held-out test and a shared file, each a how-to linked from help.

**[P] Navigation.** The styleguide's labels (Get Started, Learn, How-to, Concepts, Examples,
Reference, News) and an Examples index by research question. Retitle and keep filenames:
`metrics-and-accounting` → Reading a Run, `strategy-authoring-tools` → Portfolio Targets,
`execution-semantics` → Why A Target Can Differ From A Fill. Installed lookups and test paths survive.

**[P] Troubleshooting [Q6].** A symptom table, not a new article, in `?ledgr` (offline without
vignettes) and on the article index. mlr3book 10.2 and targets give failure discovery a route;
tidymodels guides never show a failure (R, Q3).

| Symptom | First call | Home section |
| --- | --- | --- |
| My strategy never trades | `print(bt)`, then `ledgr_run_explain()` on one instrument | Indicators · Troubleshoot Warmup And Zero Trades |
| My indicator is always NA | `ledgr_pulse_snapshot()` + `ledgr_history_frame()` at the cutoff | Indicators; Causal History |
| My purchase did not execute | `summary(bt, what = "completion")` → `ledgr_run_explain()` | Reading a Run; Why a Target Can Differ |
| I hold more cash than expected | `summary(bt, what = "sizing")`, `ledgr_results(bt, "reconciliation")` | Portfolio Targets |
| My backtest stopped early | `summary(bt, what = "completion")`, then `"valuation"` | Reading a Run; Missing Data (site) |
| Walk-forward differs from what I expected | `wf$candidate_comparison`, `ledgr_walk_forward_grid()` | Walk-Forward |
| I cannot reproduce a result | `ledgr_run_info()`, `ledgr_run_strategy()` | Reproducibility |

## 5. Teaching inspection

### 5.1 The ladder, and what each rung returns

| Rung | Reader question | Accepted call | Returns | Cost |
| --- | --- | --- | --- | --- |
| 1 Overview | What happened? | `bt` / `summary(bt)` | print / reusable `ledgr_backtest_summary` | print reads; reprinting a saved summary reads nothing |
| 2 Warning | Can I trust the number? | the overview's completion, cash-refusal and valuation lines | fields of the value, never print only | none beyond rung 1 |
| 3 Focus | Which evidence matters? | `summary(bt, what = "completion" \| "valuation" \| "actions" \| "sizing")` | one value each, identical to the overview part | its own read boundary |
| 4 Explain | Why this decision? | `ledgr_run_explain(bt, id, ts)` | one row per decision, with `execution_ts_utc` | filtered decode |
| 5 Extract | Analyse it in R | `ledgr_results(bt, what)`, `as_tibble()`, `"reconciliation"` | tibbles joinable by `run_id`, `diagnostic_seq` | full table read |
| 6 Reopen | Is it the same evidence elsewhere? | `ledgr_snapshot_open(verify = TRUE)`, list, info, session list, grid, preparation | values on a copy, no code run | verification pass |

**[P] Rules taught once (Reading a Run) and applied everywhere.** An assigned summary prints
nothing: write `print(s)` inside functions, loops and reports; reprinting is free and needs no
store. Pages read values with `$` and columns, never by parsing console text or querying DuckDB
tables. Keys are used as returned: the reverse lookup is the guarded `!is.na(at) & at == t` form,
and a walk-forward join uses session and both fingerprints, never labels or candidate keys.

### 5.2 The introductory walkthrough

One fill and one missed purchase, like the probe's rotation (E6), rebuilt by WS12 on demo data:

1. Reads the question first: the strategy wanted nine BBB; the account holds none.
2. Seals a few bars and runs a visible rule (about 20 lines).
3. Prints `bt`: complete, one closed trade, one cash refusal, 0% invested. The run is trustworthy;
   something requested was not done.
4. `summary(bt, what = "completion")` names the first refused instrument and decision time, which
   leads to `ledgr_run_explain(bt, "BBB", t)`: target 9, attempt next open, `no_fill`,
   `insufficient_cash`, position 0.
5. Checks the arithmetic: fills show 10 AAA sold for $100; cash after the sale is $101; nine BBB at
   the $12 open cost $108. Decision time and execution time are now distinct.
6. Closes, copies and renames the file, reopens with verification and gets identical values with no
   strategy code run. The page states what the copy discloses.
7. Changes one assumption and compares two runs. Strategy Basics then edits the rule, Portfolio
   Targets sizes from equity, Reading a Run adds the reverse lookup, Experiment Store receives cold.
   The first economically meaningful result arrives at step 4; a shipped store would only hide step 2.

### 5.3 Decision and execution evidence, and what does not survive

| Link | Public evidence | Limit to state |
| --- | --- | --- |
| Information at the decision | `ledgr_pulse_snapshot()`, history readers at the cutoff, `ledgr_run_preparation()` | Preparation proves neither use nor motive |
| Strategy intent | `intent_reason` (strategy-supplied label), `quantity` | Factor values, scores and predictions are not stored [F: v0.3.3–v0.3.4] |
| Requested → risk-adjusted target | `target_before_risk`, `target_after_risk` | — |
| Attempt → outcome | `execution_ts_utc` (Cut 55), `execution_outcome`, `execution_reason(s)` | More than one attempt row refuses |
| Holdings and value | `resulting_position`, fills, equity, reconciliation | Run authenticity is not certified ([F](README.md#run-evidence-authenticity)) |

**[P] Where each distinction is taught.** Tutorials: no request, a target needing no change, a
fill, an unaffordable purchase, a complete versus an incomplete run. The installed explanation: a
failed sale that cannot fund a purchase, the opening gap, costs consuming headroom, rounding to
zero so the order cannot be sized, a risk step, the final bar that cannot fill, and why `DONE` and
a positive refusal count coexist. Help and the symptom table: failed runs, stop reasons, secondary
reasons and the full code vocabulary.

### 5.4 Where each accepted capability is taught

| Capability | First taught | Reinforced | Waits for | Reader verifies |
| --- | --- | --- | --- | --- |
| Summary value, silent assignment | Quickstart, Reading a Run | Sweeps loop | WS11a cut | `identical(summary(bt, what = "completion"), s$completion)` |
| completion / valuation / actions / sizing | Quickstart; Reading a Run; Cash Distributions; Portfolio Targets | Survivorship | WS11a cut | value matches explanation rows |
| `execution_ts_utc`, guarded reverse lookup | Quickstart; Reading a Run | Why a Target Differs | Cut 55 | one attempt row per decision |
| Reconciliation join | Why a Target Differs | Portfolio Targets | Cut 55 | cash before purchase = fills arithmetic |
| `wf$candidate_comparison`, criterion and states | Walk-Forward | Sweeps link | WS11a | selected row matches the test run's fingerprints |
| Session list, grid, preparation | Experiment Store (receiving a file) | Walk-Forward; Indicators | WS11a; Cut 55 (grid) | on a renamed copy, no research packages |
| Promotion note, recovery as text | Sweeps; Reproducibility | Experiment Store | WS11b naming | note readable without rerun |
| Whole-file disclosure, unselected settings | Experiment Store | Walk-Forward | Cut 55 grid | grid lists never-tested candidates |

**[P] Task 3.** Portfolio Targets uses WS12's one starting book, labels supplied reference weights
apart from values read back, and values sizing, rounded targets and fills at common closing marks
to separate rounding, price moves and costs from what failed. **Task 5.** Sweeps compares and
promotes and says what promotion does not establish. Walk-Forward teaches the comparison and its
qualifiers, separating strategy parameters, feature parameters, candidate identity and settings read
from the linked run. Research Workflow keeps the worked comparison and note [Q7] and names six kinds
of change: implementation, rule, parameter, economic assumption, data, held-out period.
**Structured values.** Rungs 3–6 return lists or tibbles; pages show one join and one plot from them.
Reports and explorers stay future consumers ([H137](../horizon.md#h137), [H067](../horizon.md#h067)).

## 6. Article disposition

**I** installed · **S** site-only under `vignettes/articles/` (same URL) · **K** keep URL · retitles keep filenames.

| Source | Role | Proposal | Reason and conditions |
| --- | --- | --- | --- |
| quickstart | Tutorial | I · rewrite to §5.2 | Drop the sweep, which the macro plan also moves |
| strategy-development | Tutorial | I · keep | Contracted strategy examples stay. Edit the Quickstart rule |
| strategy-authoring-tools | Tutorial | I · retitle Portfolio Targets. Patterns and memory go to S `strategy-patterns` | Move labelled chunks with their test; 1,234 lines carry two jobs |
| metrics-and-accounting | Tutorial | I · retitle Reading a Run | Gains rungs 3–6 and one metric comparison |
| execution-semantics | Explanation | I · retitle Why A Target Can Differ From A Fill | Home of affordability; adds the WS12 multi-asset case |
| research-workflow | Tutorial | I · shorten [Q7] | Comparison, note and kinds of change survive |
| data-input-and-snapshots | How-to | I · keep | Own data offline; split-unit example lands here |
| indicators | How-to | I · keep, add one TTR line | Feature contract and zero-trade checklist |
| ttr-indicators | How-to | S · keep separate [Q4] | TTR facts are in `?ledgr_ind_ttr`; a merge makes about 1,100 lines |
| custom-indicators | How-to | S | Optional depth; `?ledgr_indicator` offline |
| causal-history | How-to | I · show `snapshot_path` | Contracted content; history start home |
| point-in-time-inputs | How-to | S · keep minimal setup in `?ledgr_facts` examples | Specialist preparation |
| missing-data-and-sessions | How-to | S · carries the verbatim disclosure | Test path moves; wording unchanged |
| risk-and-cost | How-to | I · keep | Every experiment needs a cost model |
| sweeps | How-to | I · keep | Compare and promote; link Selection Integrity |
| walk-forward | How-to | I · correct warm-up (§8) | Comparison table and grid |
| experiment-store | How-to | I · keep, receiving side first | Handoff is the release promise |
| reproducibility | How-to | I · keep | Helper script and personal package are release scope |
| selection-integrity | Explanation | S | Linked from Sweeps and Walk-Forward |
| leakage | Explanation | S · causal boundary stays in Strategy Basics | Contract check help offline |
| metric-contexts-and-conventions | Explanation | S · comparison into Reading a Run | Formulas in help |
| corporate-action-cash | How-to | S · show `library(ledgr)` | Print-line meanings home |
| corporate-action-adapter-authoring | How-to | S · visible helper source | Fails outside knitr today (E5) |
| minimum-variance | Example | S · show `snapshot_path` | Indexed under Examples |
| survivorship-bias | Example | S · carries the verbatim disclosure | Indexed under Examples |
| research-to-production | Explanation | S · K | Update the layer description |
| articles/who-ledgr-is-for, why-r | Explanation | S · K | Homepage keeps a short audience statement |

14 installed and 15 site pages (one new: `strategy-patterns`), against 26 and 2 today. Contractually named installed articles stay
installed except as Q4 decides. Each S move retargets help links to the site URL, updates the
discovery test's list, moves pin and chunk paths without weakening them, keeps an offline route for
its essential task (a retained guide or a help example) and carries contracted disclosures verbatim.

## 7. Verification and maintenance

| Guarantee | Check | When | Status |
| --- | --- | --- | --- |
| Articles run on the exported API | Remove the `load_all` branch from setup chunks; render against an installed build | Every render | [P] |
| Readers can run what they see | Visible-code run in a fresh process outside the checkout (probe `articles` mode, about 100 s) | Closeout of doc-changing work; release | [P] |
| Economic claims of contracted examples | Topic test runs the labelled chunk and asserts values keyed by instrument and time (E6) | Suite | [B] extend only for the portable example |
| Required wording | Verbatim pin (terminal disclosure) | Suite | [B] keep |
| Installed discovery | Help references resolve on an archive with vignettes (probe `discovery`) | Release | [P] |
| Reference tables match behaviour | Authored table compared with real callbacks (strategy context) | Suite | [B] model for any new table |
| README is its source | `README.Rmd` carries the discovery line; checker knits outside the checkout | CI | [P] |
| Designed print output | Product topic tests from WS11a | Suite | not documentation |
| Rendered article output | none | — | [P] never an oracle |

**[P] Markdown twins [Q5].** They exist "for repository browsing"; product changes stale them (Cut 51
found 14). Retiring them removes 28 generated files and a release step; the two tests reading them
(terminal disclosure, startup debris) move to the `.qmd` sources.

**[P] TR dispositions.** TR-1 becomes this seed (roles, pin types per role, Q4). TR-2 lapses: its
ratchet has nothing to ratchet; keep the release `--check` until Q5. TR-3 goes to M5 as a recheck of
the gap list against current help. TR-4 keeps its model, the strategy-context check; its class scan
conflicts with the plain-suite rule. TR-5 and TR-6 lapse, done by Cut 30. **Maintenance:** each cut
teaches what it changes (rule 7); the editorial pass edits once on the frozen API; a changed teaching
example costs one re-render and at most one value assertion, never a prose edit forced by a pin.

## 8. Correctness findings

| Finding | Workflow and promise at stake | Kind |
| --- | --- | --- |
| Walk-Forward article and `?ledgr_opening` say every window re-warms; contract and WS103 help say history starts at the data start | Task 5; causal history | Teaching and reference. Route: [inspection §3.7](rfc_inspection_reporting_api_v0_2_3_synthesis.md#37-routes-outside-this-rfc). The WS103 help covers availability-aware sessions only; state the bar-native rule |
| README.md hand-edited; README.Rmd lacks contracted line and is newer (E4) | Discovery contract | Teaching tooling (WS12) |
| README check and renders use `load_all` (E3) | All executed examples | Verification tooling (WS12) |
| Six articles need hidden state (E5) | Task 1, 3, 5 examples | Teaching (WS12) |
| Read-only store fails with raw `duckdb_error` (E7) | Recipient on read-only media | Possible gap against [portability §3.6](rfc_snapshot_portability_v0_2_3_synthesis.md#36-refusals-d) named refusals. Teach "copy, then open"; escalate if WS13 meets it |
| README slogan, "dense run" wording | Homepage, M1 README checks | Teaching (WS12, M1) |
| Run print points to diagnostics, not explanation | Task 4 discovery | Inspection display (WS11a) |

## 9. Decisions for the maintainer

| Decision | Recommended | Alternatives | Evidence |
| --- | --- | --- | --- |
| Q1 Quickstart order | A · run, inspect, explain, hand off | B · open a shipped or template file first, as WS12 and the styleguide's reading flow say; needs a bundled store or demo helper. Revisit only if the rev 53 spike shows the template route cheap and isolated | E7; comparators reach a first result in a few calls (R, Q1) |
| Q2 Offline route before CRAN | A · `?ledgr` start-here and symptom table work without guides; README names the WS13 certified archive, which carries built guides, as the offline install | B · tell users to set `pkg.build_vignettes`, which needs the Quarto CLI and every Suggests · C · site only | E1, E2 |
| Q3 Installed set | A · the 14 in §6 | B · keep all 26 (11.2 MB archive). In either case measure a lighter Quarto HTML format first | E2 |
| Q4 TTR article | A · keep `ttr-indicators` separate and site-only; Indicator Teaching names `indicators` the installed concept page and help owns TTR facts | B · merge into Indicators (WS12) · C · today's installed pair | §2, §6 |
| Q5 Markdown twins | A · retire | B · regenerate in the editorial pass and at release only | §7 |
| Q6 Troubleshooting | A · symptom table in `?ledgr` and on the article index | B · a dedicated how-to page | R, Q3 |
| Q7 Research Workflow | A · short installed bridge | B · dissolve into Quickstart (comparison) and Sweeps (note) | WS12 |

**Rejected.** A claim registry or ratchet (the plain suite forbids one). Snapshotting rendered
articles (E6: it couples to width and misses wrong claims). A docs framework or generator (the probe
needs about 200 lines of plain R). A demo API here (rev 53). A separate book site (R, Q4). Teaching
retiring exports.

**Contract amendments at the WS12 cut.** Example Style (site-only placement beyond the two essays);
Discovery (installed list, routes for installs without guides); Indicator Teaching (Q4); Strategy
Context (labelled-chunk paths if Patterns moves); Terminal Disclosure (paths only, wording unchanged).

## 10. Sequencing within WS12

| Work | Depends on |
| --- | --- |
| Setup chunks without `load_all`; visible-code and discovery scripts; README source repair; `snapshot_path` and hidden-state fixes; the Walk-Forward and `?ledgr_opening` correction; symptom table text; site moves of unaffected pages | Nothing. Independent of JSON removal |
| Reading a Run extraction examples using record fields; Walk-Forward grid; explanation attempt time; reconciliation example | Native cut 2 (Cut 55) |
| Snapshot provenance and source fields in Import and Experiment Store | Native cut 3 |
| Summary value, focused reads, comparison table, session list, preparation reader | WS11a cut |
| Final names (by-ID readers, promotion reader, `strategy_identity`) and export tiers | WS11b |
| Executing and re-rendering everything; cold read; maintainer sign-off on retained plots | Freeze, then the editorial pass |
| Second-host handoff from the rendered instructions; archive discovery check | WS13 |

**Limits.** Windows only, with my user library; no human reader. §5's calls are accepted design, not observed
behaviour (E8), so every example is regenerated on the frozen candidate. Not measured: Linux and
macOS, `load_all` use by R CMD build and pkgdown (read only), lighter HTML formats.
