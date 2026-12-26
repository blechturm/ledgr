# Documentation roles, inspection teaching and checks

Stage 2 · Seed v1 · Type 2 · Claude Opus 5.5 · 2026-12-26 · v0.3.0, retained v0.2.3 packet

**Proposal for independent Type 2 review** of the [R2 cycle](README.md#documentation-roles-pin-reset),
observed at `release/v0.3.0` `2b5a36fd` (Cut 55 open; origin's planning-only `6a42418b..937387a9`
changes no input). Evidence: [probe findings](../../../dev/spikes/documentation_roles/probe_findings.md)
(**E1–E8**), [comparative research](../../../dev/spikes/documentation_roles/comparative_research.md) (**R**).
**[O]** observed · **[B]** binding · **[P]** proposed · **[D]** maintainer direction · **[F]** after v0.3.0.
Nothing here changes a contract, test, page or ticket.

**Pre-review revision, 2026-12-26.** Before any review, the maintainer discussed the first draft
with its author. He gave the direction recorded as **[D]** in §9. That direction changed §1, §4,
§5.2, §6, §7 and §9. It is direction, not a Stage 6 decision. Stage 3 may challenge it like any
other proposal. The first draft is commit `434c5e8a`. The maintainer authorized exceeding the
[spike protocol's](../spike_protocol.md#4-size-budgets-are-stop-signals) 300-line seed budget on 2026-12-26.

## 1. Question and short answer

How should ledgr organise, check and maintain its documentation so a researcher learns it by
running, inspecting and explaining real results, and how should the accepted inspection design
shape that?

1. **Inspection is the spine of the learning path, not of every page.** Each page adds one step:
   Run → Inspect → Explain → Hand off → Modify → Compare. How-to guides stay task-shaped.
2. **Quickstart is short.** It has four chunks and one explained refusal (§5.2). The handoff,
   the arithmetic and the comparison each move to the page where they are the main lesson.
3. **R help is the complete offline reference** [D Q2–Q3]. The advertised install builds no
   guides (E1), and most readers use the website. Install about five guides. Everything else
   becomes a website article at an unchanged URL. The certified release archive is the route for
   readers who want those five guides offline.
4. **Fix how pages are checked before tightening what they say.**
   - Renders run the source tree, not the installed package (E3).
   - The contracted README line lives only in a hand-edited render (E4).
   - Six articles need hidden state (E5).
   Render against the installed package, and run visible code outside the checkout.
5. **Protect economic teaching with value assertions, and pin no output** (E6). Print layouts are
   product surface owned by WS11a.
6. **Generated output serves agents, not maintained copies** [D Q5]. Retire the Markdown twins.
   pkgdown 2.2 already writes `llms.txt` and a Markdown copy of every page.
7. **The v0.2.2 pin reset is largely done.** Cut 30 replaced 681 assertion sites with nine tests.
   TR-2, TR-5 and TR-6 lapse. TR-1, TR-3 and TR-4 survive in narrower form (§7).

## 2. What changed since the v0.2.2 audit

| Audit claim (2026-10-06) | State at `2b5a36fd` | Consequence |
| --- | --- | --- |
| 681 documentation assertions, 68% exact output or prose | **[O]** 9 `test_that` blocks in 348 lines. `tests/README.md` bans text pins outside contracts | The pin problem is solved. Keep the rule |
| `claims.yml`, LTB IDs, untagged blocks | **[O]** Retired by the [plain suite](README.md#test-suite-plain) | TR-6's tagging lapses |
| No freshness gate for `.md` renders | **[O]** `render-vignettes-gfm.R --check --all` is a [playbook](../release_ci_playbook.md) release step that no CI job runs | Renders go stale with every product change (§7) |
| `ttr-indicators` contradicts the contract | **[O]** The [contract](../contracts.md#contract-documentation-indicators) now names it the installed adapter article, and a test pins its title | The conflict is now with WS12's merge plan (Q4) |
| Behaviour taught only in articles (8 gaps) | Partly stale, since dense mode and other names changed | Recheck at M5 against current help |
| Condition classes unverified | **[B]** [Codebase gates](../contracts.md#contract-verification-store-and-codebase-gates) make alias and prose a review rule, and source scans were retired | TR-4's scan conflicts with accepted policy |

**[O] New since the audit.**
- CI runs `--no-build-vignettes` and pkgdown builds only on `main`, so a broken article first shows
  in the local release build.
- Hidden setup chunks `load_all()` the checkout (E3), so the README "installed" check exercises the
  source tree.

## 3. Binding inputs

- The [Documentation Contract](../contracts.md#documentation-contract), in force until amended.
- Revisions [47](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-47) (Diátaxis),
  [49](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-49) (no slogan),
  [44](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-44), [52](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-52)
  and [53](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-53). Also the [WS12](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-diataxis)
  routing and the [scope freeze](../ledgr_roadmap.md#scope-freeze).
- [Inspection revision 3](rfc_inspection_reporting_api_v0_2_3_synthesis.md#3-decisions) with
  [D1–D3](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md), its Section 10 teaching
  obligations and its Section 11 disclosures.
- [Portability](rfc_snapshot_portability_v0_2_3_synthesis.md#1-guarantees-for-v030) G1–G5, its
  [reader classes](rfc_snapshot_portability_v0_2_3_synthesis.md#reader-dependencies) and
  whole-file disclosure.
- [Native revision 4](rfc_native_representation_v0_2_3_synthesis.md#38-release-boundaries--q5),
  which retires public JSON fields over three cuts.

## 4. Proposed architecture

```text
README / homepage   what a record lets you explain; scope; one refusal explained from the record
      |
Learn       Quickstart (I) -> Strategy Basics (I) -> Portfolio Targets -> Reading a Run (I)
      |
How-to      Import data (I) · Experiment store and handoff (I) · Indicators · TTR indicators
      |     Causal history · Costs and risk · Sweeps · Walk-forward · Reproducibility · PIT inputs
      |     Sessions · Corporate actions · Adapter authoring · Custom indicators · Strategy patterns
Concepts    Why a target can differ from a fill · What a comparison establishes · Leakage
      |     Selection integrity · Metric conventions · Research to production
Examples    Minimum Variance · Survivorship Bias (indexed by research question)
Reference   R help: every export, ?ledgr start here (always installed, checked by R CMD check)
            (I) = installed guide; every other page is a website article at its current URL
```

**[P] Principles.**
- One job per page, applying Diátaxis where it improves reading. A worked example teaches or
  explains, is indexed by its research question and takes no fifth role.
- One small multi-asset example runs through the learning path. Specialist pages may bring their
  own data.
- Each concept has one home, which other pages gloss and link to.
- Help carries the exact rules, and pages link to their help topics.

**[O] Why so few installed guides.** pkgdown serves `vignettes/articles/x` at the same
`articles/x.html` URL as an installed guide. R Packages 2e describes installing a few vignettes and
publishing the rest as articles (R, Q4). Installed copies matter to three readers: someone offline,
a CRAN binary user who calls `vignette()`, and a sandboxed agent. Help pages serve all three,
because they always install and their examples run in `R CMD check`.

**[P] What a reader knows when.**
- Five minutes (README and Quickstart): ledgr runs daily long-only equity research, deciding at
  the close and filling at the next open. One run's refused purchase is explained from its record.
- First hour: edit and compare rules (Strategy Basics), size from equity (Portfolio Targets), and
  trace a target to its fill and cash (Reading a Run).
- First project: import data, add features, apply costs, sweep, test held out and share a file.
  Each step is a how-to linked from help.

**[P] Navigation.**
- Use the styleguide's labels: Get Started, Learn, How-to, Concepts, Examples, Reference and News.
- Retitle pages and keep their filenames:
  - `metrics-and-accounting` becomes Reading a Run.
  - `strategy-authoring-tools` becomes Portfolio Targets.
  - `execution-semantics` becomes Why A Target Can Differ From A Fill.

**[D Q6] Troubleshooting.** Put a "When results surprise you" section on the website's article
index. `?ledgr` carries a three-line pointer to it, naming `print(bt)` and `ledgr_run_explain()`.
Each row names the first call and the section that explains it.

| Symptom | First call | Home section |
| --- | --- | --- |
| My strategy never trades | `print(bt)`, then `ledgr_run_explain()` on one instrument | Indicators · Troubleshoot Warmup And Zero Trades |
| My indicator is always NA | `ledgr_pulse_snapshot()` + `ledgr_history_frame()` at the cutoff | Indicators; Causal History |
| My purchase did not execute | `summary(bt, what = "completion")` → `ledgr_run_explain()` | Reading a Run; Why a Target Can Differ |
| I hold more cash than expected | `summary(bt, what = "sizing")`, `ledgr_results(bt, "reconciliation")` | Portfolio Targets |
| My backtest stopped early | `summary(bt, what = "completion")`, then `"valuation"` | Reading a Run; Sessions |
| Walk-forward differs from what I expected | `wf$candidate_comparison`, `ledgr_walk_forward_grid()` | Walk-Forward |
| I cannot reproduce a result | `ledgr_run_info()`, `ledgr_run_strategy()` | Reproducibility |

**[D] README.** Show the claim rather than state it, with no slogan (rev 49). The distinctive
claim is that a trade, or a missed trade, can be explained later from the stored record, by the
author or a colleague, without a rerun. Point-in-time data and the sealed one-file record explain
why that explanation can be trusted and shared. Introduce internal words such as snapshot, pulse
and fold only where a reader needs them. [Draft openings](../../../dev/spikes/documentation_roles/readme_openings.md)
are non-binding.

## 5. Teaching inspection

### 5.1 The ladder, and what each rung returns

| Rung | Reader question | Accepted call | Returns | Cost |
| --- | --- | --- | --- | --- |
| 1 Overview | What happened? | `bt` / `summary(bt)` | print / reusable `ledgr_backtest_summary` | Printing reads the store. Reprinting a saved summary reads nothing |
| 2 Warning | Can I trust the number? | The overview's completion, cash-refusal and valuation lines | Fields of the value, never print alone | Nothing beyond rung 1 |
| 3 Focus | Which evidence matters? | `summary(bt, what = "completion" \| "valuation" \| "actions" \| "sizing")` | One value each, identical to that part of the overview | Its own read boundary |
| 4 Explain | Why this decision? | `ledgr_run_explain(bt, id, ts)` | One row per decision, with `execution_ts_utc` | Filtered decode |
| 5 Extract | Analyse it in R | `ledgr_results(bt, what)`, `as_tibble()`, `"reconciliation"` | Tibbles joinable by `run_id` and `diagnostic_seq` | Full table read |
| 6 Reopen | Is it the same evidence elsewhere? | `ledgr_snapshot_open(verify = TRUE)`, list, info, session list, grid, preparation | Values on a copy, with no code run | Verification pass |

**[P] Rules taught once, in Reading a Run, and applied everywhere.**
- An assigned summary prints nothing. Write `print(s)` inside functions, loops and reports.
  Reprinting is free and needs no store.
- Pages read values with `$` and columns, never by parsing console text or querying DuckDB tables.
- Use keys as returned. The reverse lookup is the guarded `!is.na(at) & at == t` form. A
  walk-forward join uses the session and both fingerprints, never labels or candidate keys.

### 5.2 Quickstart: four chunks, one question

The example is one fill and one missed purchase, like the probe's rotation (E6). WS12 rebuilds it
on demo data.

1. Seal a few demo bars. If the rev 53 spike recommends a data-only helper such as
   `ledgr_demo_snapshot()`, this is one line. The strategy and `ledgr_experiment()` stay visible,
   because the reader will write both for their own research.
2. Run a visible rule.
3. Print `bt`: complete, one cash refusal, 0% invested. The print names the next call, which
   depends on the WS11a display work.
4. Call `ledgr_run_explain(bt, "BBB")`: target 9, `no_fill`, `insufficient_cash`. One paragraph
   explains it: decided at the close, attempted at the next open, not enough cash.

That is about 30 lines of code and five minutes. The other material moves:
- The arithmetic, reconciliation and the reverse lookup go to Reading a Run.
- Close, copy and reopen go to Experiment Store, receiving side first.
- Editing a rule and comparing two runs go to Strategy Basics.

The README shows the reopen in three lines. Portability is then visible on the first page, and
Quickstart is not overloaded. **[O]** A shipped closed store costs about 10 MB, fails read-only
and needs regeneration at every format bump (E7). A helper that builds a template in `tempdir()`
avoids all three costs. It still runs strategy code locally, so it teaches reading a record, not
inspecting a stranger's file.

### 5.3 Decision and execution evidence, and what does not survive

| Link | Public evidence | Limit to state |
| --- | --- | --- |
| Information at the decision | `ledgr_pulse_snapshot()`, history readers at the cutoff, `ledgr_run_preparation()` | Preparation proves neither use nor motive |
| Strategy intent | `intent_reason` (a label the strategy supplies), `quantity` | Factor values, scores and predictions are not stored [F: v0.3.3–v0.3.4] |
| Requested → risk-adjusted target | `target_before_risk`, `target_after_risk` | — |
| Attempt → outcome | `execution_ts_utc` (Cut 55), `execution_outcome`, `execution_reason(s)` | More than one attempt row refuses |
| Holdings and value | `resulting_position`, fills, equity, reconciliation | Run authenticity is not certified ([F](README.md#run-evidence-authenticity)) |

**[P] Where each distinction is taught.**
- Tutorials: no request, a target needing no change, a fill, an unaffordable purchase, and a
  complete versus an incomplete run.
- Why A Target Can Differ:
  - a failed sale that cannot fund a purchase;
  - the opening gap;
  - costs consuming headroom;
  - rounding to zero, so the order cannot be sized;
  - a risk step;
  - the final bar that cannot fill;
  - why `DONE` and a positive refusal count coexist.
- Help: failed runs, stop reasons, secondary reasons and the full code vocabulary.

### 5.4 Where each accepted capability is taught

| Capability | First taught | Reinforced | Waits for | Reader verifies |
| --- | --- | --- | --- | --- |
| Summary value, silent assignment | Reading a Run | Sweeps loop | WS11a cut | `identical(summary(bt, what = "completion"), s$completion)` |
| completion / valuation / actions / sizing | Reading a Run; Corporate actions; Portfolio Targets | Survivorship | WS11a cut | Value matches the explanation rows |
| `execution_ts_utc`, guarded reverse lookup | Quickstart; Reading a Run | Why a Target Differs | Cut 55 | One attempt row per decision |
| Reconciliation join | Why a Target Differs | Portfolio Targets | Cut 55 | Cash before the purchase matches the fills arithmetic |
| `wf$candidate_comparison`, criterion and states | Walk-Forward | Sweeps link | WS11a | Selected row matches the test run's fingerprints |
| Session list, grid, preparation | Experiment Store (receiving a file) | Walk-Forward; Indicators | WS11a; Cut 55 (grid) | On a renamed copy, with no research packages |
| Promotion note, recovery as text | Sweeps; Reproducibility | Experiment Store | WS11b naming | Note readable without a rerun |
| Whole-file disclosure, unselected settings | Experiment Store | Walk-Forward | Cut 55 grid | Grid lists never-tested candidates |

**[P] Task 3.** Portfolio Targets uses WS12's single starting book. It labels supplied reference
weights separately from values read back. It compares sizing, rounded targets and fills at common
closing marks, so rounding, price moves and costs separate from what failed.

**[P] Task 5.** Sweeps compares and promotes candidates and says what promotion does not
establish. Walk-Forward teaches the comparison and its qualifiers. It separates strategy
parameters, feature parameters, candidate identity and the settings read from the linked run.

**[D Q7] What a comparison establishes.** Research Workflow becomes this single-purpose
explanation. It covers six kinds of change: implementation, rule, parameter, economic assumption,
data, and a held-out period. For each it states what the comparison can support. The research note
is how the reader records that answer. The worked comparison moves to Strategy Basics.

**[P] Structured values.** Rungs 3–6 return lists or tibbles. Pages show one join and one plot
built from them. Reports and explorers stay future consumers ([H137](../horizon.md#h137),
[H067](../horizon.md#h067)).

## 6. Article disposition

**I** = installed · **S** = website article under `vignettes/articles/`, at the same URL ·
**K** = keep the URL · retitled pages keep their filenames.

| Source | Role | Proposal | Reason and conditions |
| --- | --- | --- | --- |
| quickstart | Tutorial | I · rewrite to §5.2 | Drop the sweep, which the macro plan also moves |
| strategy-development | Tutorial | I · add the worked comparison | Contracted strategy examples stay |
| metrics-and-accounting | Tutorial | I · retitle Reading a Run | Gains rungs 3–6 and one metric comparison |
| data-input-and-snapshots | How-to | I · keep | Own data offline. The split-unit example lands here |
| experiment-store | How-to | I · keep, receiving side first | The handoff is the release promise |
| strategy-authoring-tools | Tutorial | S · retitle Portfolio Targets. Patterns and memory become S `strategy-patterns` | Move labelled chunks with their test. The 1,234 lines carry two jobs |
| execution-semantics | Explanation | S · retitle Why A Target Can Differ From A Fill | Home of affordability. Adds the WS12 multi-asset case |
| research-workflow | Explanation | S · What a comparison establishes [D Q7] | One purpose |
| indicators | How-to | S · keep, add one TTR line | Feature contract and zero-trade checklist |
| ttr-indicators | How-to | S · separate, rewritten as one task [D Q4] | TTR facts live in `?ledgr_ind_ttr` |
| custom-indicators, causal-history, point-in-time-inputs, missing-data-and-sessions, risk-and-cost, sweeps, walk-forward, reproducibility | How-to | S | Help examples carry the essential calls offline. Show `snapshot_path` in Causal History. Correct the warm-up claim in Walk-Forward (§8) |
| selection-integrity, leakage, metric-contexts-and-conventions | Explanation | S | Strategy Basics keeps the causal boundary. Formulas live in help |
| corporate-action-cash, corporate-action-adapter-authoring | How-to | S | Show `library(ledgr)` and the helper source (E5) |
| minimum-variance, survivorship-bias | Example | S · show `snapshot_path` | Indexed under Examples. Survivorship keeps the verbatim disclosure |
| research-to-production, articles/who-ledgr-is-for, why-r | Explanation | S · K | The homepage keeps a short audience statement |

That gives 5 installed pages and 24 website pages, against 26 and 2 today. Each S move must do five
things:
- retarget help links to the site URL;
- update the discovery test's list;
- move pin and chunk paths without weakening them;
- keep the essential task runnable offline through a help example;
- carry contracted disclosures verbatim.

## 7. Verification and maintenance

| Guarantee | Check | When | Status |
| --- | --- | --- | --- |
| Articles run on the exported API | Remove the `load_all` branch from setup chunks and render against an installed build | Every render | [P] |
| Readers can run what they see | Visible-code run in a fresh process outside the checkout (probe `articles` mode, about 100 s) | Closeout of documentation work; release | [P] |
| Economic claims of contracted examples | A topic test runs the labelled chunk and asserts values keyed by instrument and time (E6) | Suite | [B] Extend only for the portable example |
| Required wording | Verbatim pin (terminal disclosure) | Suite | [B] Keep |
| Help is a usable offline reference | `?ledgr` start-here example runs in `R CMD check`; help links resolve (probe `discovery`) | Suite; release | [P] |
| Reference tables match behaviour | Authored table compared with real callbacks (strategy context) | Suite | [B] The model for any new table |
| README is its own source | `README.Rmd` carries the discovery line, and the checker knits outside the checkout | CI | [P] |
| Designed print output | Product topic tests from WS11a | Suite | Not a documentation check |
| Rendered article output | None | — | [P] Never an oracle |

**[D Q5] Agents.**
- Retire the 28 Markdown twins and the release step that refreshes them. Cut 51 found 14 stale.
- The two tests that read the twins (terminal disclosure, startup debris) move to the `.qmd` sources.
- **[O]** pkgdown 2.2.1 `build_llm_docs()` writes `llms.txt` and a Markdown version of every page.
  It is on by default and generated from the same site build, so it never drifts.
- A skill, if any, only points there and at installed help.

**[P] TR dispositions.**
- TR-1 becomes this seed.
- TR-2 lapses: it has nothing left to ratchet.
- TR-3 goes to M5 as a recheck against current help.
- TR-4 keeps the strategy-context check as its model. Its class scan conflicts with the plain-suite
  rule.
- TR-5 and TR-6 were done by Cut 30.

**Maintenance.** Each cut teaches what it changes (rule 7). The editorial pass edits once, on the
frozen API. A changed example costs one re-render and at most one value assertion.

## 8. Correctness findings

| Finding | Workflow and promise at stake | Kind |
| --- | --- | --- |
| The Walk-Forward article and `?ledgr_opening` say every window re-warms. The contract and the WS103 help say history starts at the data start | Task 5; causal history | Teaching and reference. Route: [inspection §3.7](rfc_inspection_reporting_api_v0_2_3_synthesis.md#37-routes-outside-this-rfc). The WS103 help covers availability-aware sessions only; state the bar-native rule |
| `README.md` was hand-edited. `README.Rmd` lacks the contracted line and is newer (E4) | Discovery contract | Tooling (WS12) |
| The README check and renders use `load_all` (E3) | All executed examples | Tooling (WS12) |
| Six articles need hidden state (E5) | Examples for tasks 1, 3 and 5 | Teaching (WS12) |
| A read-only store fails with a raw `duckdb_error` (E7) | Recipient on read-only media | Possible gap against [portability §3.6](rfc_snapshot_portability_v0_2_3_synthesis.md#36-refusals-d) named refusals. Teach "copy, then open"; escalate if WS13 meets it |
| README slogan and "dense run" wording | Homepage; M1 README checks | Teaching (WS12, M1) |
| The run print points to diagnostics, not to the explanation | Task 4 discovery | Inspection display (WS11a) |

The first four findings repair defects the macro plan already names. They need no R2 decision and
can be cut early as a documentation chore.

## 9. Direction and alternatives

| Question | Direction (maintainer, 2026-12-26) | Alternatives kept for Stage 3 | Evidence |
| --- | --- | --- | --- |
| Q1 Quickstart | Run first; four chunks (§5.2). Route a data-only helper to the rev 53 spike | Open a shipped or template file first, as WS12 and the styleguide say | E7; R, Q1 |
| Q2–Q3 Offline balance | Help is the complete offline reference; about five installed guides; everything else on the site; the certified archive is the offline route | Install all 26 (an 11.2 MB archive), or about 14 | E1, E2; R, Q4 |
| Q4 TTR | A separate one-task how-to on the site; help owns TTR facts | Merge into Indicators (WS12) | §2 |
| Q5 Agents | Retire the Markdown twins; rely on pkgdown `llms.txt`; a skill at most points | Keep the twins; maintain a content skill | §7 |
| Q6 Troubleshooting | A website section, plus a pointer in `?ledgr` | The full table in `?ledgr`; a dedicated page | R, Q3 |
| Q7 Research Workflow | One purpose: what a comparison establishes | A bridge page that also teaches the comparison | WS12 |

**Rejected.**
- A claim registry or ratchet: the plain suite forbids one.
- Snapshotting rendered articles: it couples to print width and misses wrong claims (E6).
- A documentation framework: the probe is about 200 lines of plain R.
- A demo API in this seed: that question belongs to the rev 53 spike.
- A separate book site.
- Teaching exports that are being retired.

**Contract amendments at the WS12 cut.**
- Example Style: website placement beyond the two essays.
- Discovery: the installed list, help as the offline reference, and routes for installs without
  guides.
- Indicator Teaching: placement of both indicator articles (Q4).
- Strategy Context: labelled-chunk paths.
- Terminal Disclosure: paths only, with the wording unchanged.

## 10. Sequencing within WS12

| Work | Depends on |
| --- | --- |
| Setup without `load_all`; visible-code and discovery scripts; the README source; hidden-state fixes; the warm-up correction; the troubleshooting section; website moves of unaffected pages | Nothing. Independent of JSON removal |
| Reading a Run record fields; the Walk-Forward grid; attempt time; the reconciliation example | Native cut 2 (Cut 55) |
| Snapshot provenance in Import and Experiment Store | Native cut 3 |
| Summary value, focused reads, comparison table, session list, preparation reader, print pointer | WS11a cut |
| Final names and export tiers | WS11b |
| Re-render everything; cold read; plot sign-off | Freeze, then the editorial pass |
| Second-host handoff; archive discovery check | WS13 |

**Limits.**
- Observed on Windows only, using my own R library. No human reader took part.
- §5's calls are accepted design, not observed behaviour (E8). Every example must be regenerated
  on the frozen candidate.
- Not measured: Linux and macOS, `load_all` use by `R CMD build` and pkgdown (read only), and
  lighter HTML formats.
