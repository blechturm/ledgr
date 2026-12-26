# Documentation roles, inspection teaching and checks · Seed v2

Stage 5 · Seed v2 · Claude Opus 5.5 · 2026-12-26 · v0.3.0, retained v0.2.3 packet

Revises [seed v1](rfc_documentation_roles_v0_2_3_seed.md) (historical) after the
[Type 2 response](rfc_documentation_roles_v0_2_3_response.md) (Codex, REVISE_SEED) and the
[Stage 4 review](rfc_documentation_roles_v0_2_3_response_review.md). Labels used throughout:
**[D]** maintainer decision of 2026-12-26 from the discussion with the seed author (direction,
open to the synthesis), **[A]** an accepted response finding, **[P]** a proposal, **[O]** observed.
Evidence lives in the [seed probe](../../../dev/spikes/documentation_roles/probe_findings.md)
(E1–E8) and the [response probe](../../../dev/spikes/documentation_roles/response/evidence.csv).
Observed at `release/v0.3.0` `2b5a36fd`. The maintainer authorized a length above the 300-line
budget. Nothing here changes a contract, test, page or ticket. The maintainer accepted the framing
of the response, the Stage 4 review and this seed on 2026-12-26. Synthesis is the next stage.

## 1. Answer

1. **Rules first.** Thirteen documentation rules (§2) govern every page, help topic and example.
   The central ones are "teach one thing", "nothing the reader can't run" and "base R inside,
   tidyverse outside".
2. **Inspection is the spine of the learning path.** Run → Inspect → Explain → Modify → Compare →
   Hand off, one step per page, on one recurring example. There are two starting points: the
   author holding a run, and a recipient holding a file [A F3].
3. **Quickstart is four chunks** on the bundled demo data, with one explained refusal [D] (§5).
4. **Seven guides install; the rest go on the website** [D, A F2]. Help is the offline reference.
   Every essential task the seven guides don't carry has a worked help example.
5. **Check what readers get.** Render against the installed package. Run visible code outside the
   checkout. Verify the actual archive and site before moving a page [A F5].
6. **Assert values for economic claims, and inspect generated output for wording and debris**
   [A F6]. Never pin console output.
7. **Two WS11a repairs** [D]: `run_id` on every result table, and compact settings in the sweep
   print.
8. **The v0.2.2 pin reset is largely done** (Cut 30). TR-2, TR-5 and TR-6 lapse. TR-3 goes to M5.
   TR-4 keeps its table-against-behaviour model.

## 2. Documentation rules [D]

Proposed as an amendment to the [styleguide](../vignette_styleguide.md), which the maintainer
owns.

1. **One page, one job.** Each page is a tutorial, how-to, explanation or reference. Use Diátaxis
   where it helps the reader, without quotas.
2. **Problem first.** Open with the question or surprise the page resolves.
3. **Teach one thing.** Visible code serves the lesson. Remedies for setup the lesson doesn't
   teach, in order:
   1. choose an example that needs none;
   2. reuse a shared recipe;
   3. fold it visibly.

   A new function needs a reason that applies to real research, not to the page.
4. **Nothing the reader can't run.** No hidden chunk defines anything later code uses. Hidden
   chunks hold rendering settings only. Every page runs from its visible code in a fresh session
   outside the source tree.
5. **Bundled data before generated data.** Use `ledgr_demo_bars` and the shipped point-in-time
   inputs. One recurring example carries the learning path.
6. **Base R inside, tidyverse outside.** Internals use base R where speed needs it. Everything a
   researcher touches is tidyverse-native:
   - the base pipe `|>`;
   - dplyr, tidyr and purrr verbs, and the tidyverse style guide;
   - list-columns for nested values, and keys for joins.

   Examples use only packages in Suggests; purrr joins them in the WS12 cut. A hidden cleanup may
   stay in base R.
7. **Strategies are vector code.** A strategy receives the whole universe and returns one named
   vector, which is a design principle to teach in its own right. ledgr's pipeable helpers come
   second. No other package appears inside a strategy.
8. **Read values, never console text.** Select fields and columns. Never parse printed output or
   query DuckDB. Print an assigned summary explicitly inside functions and loops.
9. **Help is the reference and the offline floor.** Core help pages keep one example without
   dependencies. Other examples use `@examplesIf requireNamespace("dplyr", quietly = TRUE)`.
10. **One home per concept.** Elsewhere, a one-sentence gloss and a link. Required disclosures are
    repeated verbatim.
11. **Show the claim, don't state it.** No slogans. Separate what the record establishes from the
    strategy's merit. No speed comparisons until the ledgr-bench study supports them.
12. **Clutter is a signal.** Route an API gap to its owner instead of hiding it.
13. **Check behaviour, not text.** Economic claims are asserted on returned values keyed by
    instrument and time. Wording is pinned only where a contract requires it. Rendered output is
    never an oracle.

## 3. What changed since the v0.2.2 audit

**[O]** Cut 30 replaced 681 documentation assertions with nine tests (348 lines). `claims.yml` and
the LTB IDs are gone. The `ttr-indicators` contradiction now sits between the contract, which
requires an installed adapter article, and WS12's merge plan. The 8 article-only behaviours are
partly stale and are rechecked at M5. Condition-class documentation is a review rule, so TR-4's
source scan conflicts with the [plain suite](README.md#test-suite-plain).

Two problems are new since the audit:
- CI runs `--no-build-vignettes`, and pkgdown builds only on `main`.
- Hidden setup chunks call `load_all()` on the checkout, so renders and the README check run the
  source tree, not the installed package (E3).

## 4. Architecture

```text
README       what a record lets you explain; scope; one refusal explained; link to receiving a file
Learn        Quickstart (I) -> Strategy Basics (I) -> Portfolio Targets (I) -> Reading a Run (I)
How-to       Import data (I) · Experiment store, receiving side first (I) · Indicators (I)
             TTR indicators · Causal history · Costs and risk · Sweeps · Walk-forward
             Reproducibility · PIT inputs · Sessions · Corporate actions · Adapters · Custom features
             Strategy patterns
Concepts     Why a target can differ from a fill · What a comparison establishes · Leakage
             Selection integrity · Metric conventions · Research to production
Examples     Minimum Variance · Survivorship Bias (indexed by research question)
Reference    R help: every export; ?ledgr start here and main first calls (always installed)
             (I) = installed guide; every other page is a website article at its current URL
```

**Offline coverage [A F2].** The seven installed guides are the learning path, data import,
Indicators and the receiving workflow. For every other essential task the offline route is a
worked help example with setup and an observable result, which `R CMD check` runs:
- comparing candidates (`?ledgr_sweep`);
- held-out evaluation (`?ledgr_walk_forward`);
- causal history (`?ledgr_history_frame`);
- rerun prerequisites (`?ledgr_run_strategy`).

If a help example cannot carry its task, the guide stays installed. The README and `?ledgr` name
the certified release archive, which includes the guides, and the install without guides. WS13
tests that route.

**Navigation.** Get Started, Learn, How-to, Concepts, Examples, Reference, News. Retitled pages
keep their filenames:
- `metrics-and-accounting` becomes Reading a Run;
- `strategy-authoring-tools` becomes Portfolio Targets;
- `execution-semantics` becomes Why A Target Can Differ From A Fill;
- `research-workflow` becomes What A Comparison Establishes.

**Troubleshooting [D Q6, A F3].** A "When results surprise you" section sits on the article index.
`?ledgr` names the main first calls and points there. The four cases a reader must tell apart:

| Situation | First call | Home |
| --- | --- | --- |
| Missing buy | `summary(bt, what = "completion")` → `ledgr_run_explain()` | Reading a Run |
| Strategy never trades: warm-up | `ledgr_pulse_snapshot()` + `ledgr_history_frame()` at the cutoff | Indicators |
| Run stopped early: incomplete | `summary(bt, what = "completion")`, then `"valuation"` | Reading a Run; Sessions |
| Source unavailable on a copy | `ledgr_run_list()`, `ledgr_run_info()` | Experiment Store |

The site table adds cash, walk-forward and reproduction rows.

**README [D].** Show the claim: a trade, or a missed trade, explained later from the stored record
without a rerun. [Opening A](../../../dev/spikes/documentation_roles/readme_openings.md) is the
working draft. The README shares Quickstart's example. It shows the run and one explanation, then
links to the receiving workflow.

## 5. Quickstart and the learning path

**Quickstart [D].** The README strategy runs on the whole `ledgr_demo_bars`. The installed probe:
seal in 0.3 s, run in about 1 s, 1,463 fills and 16 cash refusals at $10,000.

```r
library(ledgr)
snapshot <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = ledgr_temp_store())

above_trend <- function(ctx, params) {
  trend <- ctx$sma_20
  if (!ledgr_passed_warmup(trend)) return(ctx$flat())
  targets <- ctx$flat()
  targets[ctx$close > trend] <- params$qty
  targets
}

exp <- ledgr_experiment(snapshot, above_trend, features = list(ledgr_ind_sma(20)),
  opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
bt <- ledgr_run(exp, params = list(qty = 10), run_id = "first_run")
bt
```

The fourth chunk explains one refusal with `ledgr_run_explain()`, next to one fill. One paragraph
covers it: decided at the close, attempted at the next open, not enough cash. Because the strategy
restates its wish every day, the purchase is retried and not queued. Sealing gets one sentence.

**Later pages.**
- **Strategy Basics** teaches the vector design. It then shows the same rule as ledgr's pipeline,
  and carries hypothesis, rule change, comparison on the same sealed inputs and the in-sample limit
  together [A F4].
- **Portfolio Targets** works from one starting book.
- **Reading a Run** traces arithmetic, reconciliation and the guarded reverse lookup.
- **Experiment Store** starts from the receiving side: discover, verify, explain, read the strategy
  as text. It then covers sending, whole-file disclosure and recovery.

## 6. Teaching inspection

**Two starting points [A F3].**

*Author.* The author holds a healthy run and works down:
1. The ordinary display.
2. The warning it raises.
3. The relevant focused value, `summary(bt, what = )`.
4. The explanation or ledger rows.
5. Extraction for analysis.

*Recipient.* The recipient works through the reader classes of
[portability §3.4](rfc_snapshot_portability_v0_2_3_synthesis.md#reader-dependencies):
1. Discover what the file holds (`ledgr_run_list()`, `ledgr_run_info()`, `ledgr_walk_forward_list()`).
2. Open with verification.
3. Read what is needed.

The recipient also learns what durable results still answer when an external source is
unavailable, and that snapshot-dependent reads then refuse.

**Read semantics to teach.**
- An assigned summary prints nothing. Use `print(s)` in functions and loops.
- A saved summary reprints without reading the store.
- Each focused read keeps its own source boundary, so it can succeed where the overview refuses.
- Only reconciliation and diagnostics join, on `run_id` and `diagnostic_seq` [A F3].

**Explaining a decision.** Look up by instrument and decision time. Show:
- target before and after risk;
- attempt time (`execution_ts_utc`, Cut 55) and outcome;
- fill quantity and price when present;
- resulting position.

`quantity` is not the strategy's requested target: in the probe it read 0 against a target of 9.
Teach the guarded reverse lookup on a result whose attempt time is missing. For the sale that
funded or failed to fund a purchase, read reconciliation and the portfolio rows at the same
decision.

**What survives.** Strategy-supplied `intent_reason`, both targets, attempt and outcome, holdings,
fills, equity and reconciliation. Factor values, scores and predictions are not stored
[F: v0.3.3–v0.3.4]. Preparation records definitions, not use or motive, and has three answers:
proven empty, unavailable, and integrity refusal. Snapshot proof does not certify the experiment
record ([F](README.md#run-evidence-authenticity)).

**Where each distinction is taught.**
- Tutorials: no request, a target needing no change, a fill, an unaffordable purchase, a complete
  versus incomplete run.
- Why A Target Can Differ:
  - a failed sale;
  - an opening gap;
  - costs consuming headroom;
  - rounding to zero;
  - a risk step;
  - the final bar;
  - `DONE` alongside refusals.
- Help: failed runs, stop reasons and the code vocabulary.

**Walk-forward [A F4].** Associate training with test through `wf$candidate_comparison`, within
session and fold, then follow `test_run_id` to what ran. Look up settings with
`ledgr_walk_forward_grid()` by session plus both full fingerprints. The worked example is filtered,
and keeps criterion, bounds, opening policy, valuation flags and score states. It includes one
admitted setting with no test and one withheld or failed result, and distinguishes missing from
zero. It teaches that sharing discloses unselected settings. The warm-up example uses eligible
history from before scoring, with portfolio carry explained separately.

**Where each capability is taught.**

| Capability | First taught | Waits for |
| --- | --- | --- |
| Summary value and the four focused reads | Reading a Run; Portfolio Targets (sizing); Corporate actions | WS11a cut |
| Explanation with attempt time; reverse lookup | Quickstart; Reading a Run | Cut 55 |
| Reconciliation | Why A Target Can Differ | Cut 55 |
| Comparison table, grid | Walk-Forward | WS11a; Cut 55 |
| Session list, preparation, recovery as text | Experiment Store; Indicators | WS11a |

**Structured values.** Pages show one dplyr join, one `unnest_wider(params)` (with `names_sep`
where strategy and feature parameters meet), one `map() |> list_rbind()` across runs and one plot.
Reports and explorers stay future consumers ([H137](../horizon.md#h137), [H067](../horizon.md#h067)).

## 7. Article disposition

**I** means installed. **S** means a website article under `vignettes/articles/` at the same URL.
**K** means the URL is kept.

| Source | Role | Proposal |
| --- | --- | --- |
| quickstart | Tutorial | I · rewrite to §5; the sweep moves to Sweeps |
| strategy-development | Tutorial | I · vector design, pipeline, worked comparison and note |
| strategy-authoring-tools | Tutorial | I · retitle Portfolio Targets; patterns and memory go to S `strategy-patterns` with their labelled-chunk test |
| metrics-and-accounting | Tutorial | I · retitle Reading a Run |
| data-input-and-snapshots | How-to | I · keep; split-unit example |
| experiment-store | How-to | I · receiving side first |
| indicators | How-to | I · add a dated TTR declaration, its stored evidence and version boundary |
| ttr-indicators | How-to | S once Indicators carries that task; one-task rewrite [D Q4] |
| execution-semantics | Explanation | S · retitle; adds the WS12 multi-asset case |
| research-workflow | Explanation | S · What A Comparison Establishes [D Q7] |
| causal-history, sweeps, walk-forward, reproducibility | How-to | S, each with a worked help example (§4), or stays I |
| risk-and-cost, point-in-time-inputs, missing-data-and-sessions, custom-indicators, corporate-action-cash, corporate-action-adapter-authoring | How-to | S · show hidden setup (E5); disclosures verbatim |
| selection-integrity, leakage, metric-contexts-and-conventions | Explanation | S |
| minimum-variance, survivorship-bias | Example | S · show `snapshot_path`; disclosure verbatim |
| research-to-production, who-ledgr-is-for, why-r | Explanation | S · K |

That gives 7 installed pages and 22 website pages, against 26 and 2 today.

**Conditions on every move [A F5].**
- Leave the installed path until its replacement passes the offline task.
- Retarget help links and the discovery test.
- Exclude the moved source with `.Rbuildignore`, and move any test that reads it to checkout
  verification.
- Verify the tarball, installed HTML, site URLs, anchors and redirects (including the old
  `ttr-and-adapter-indicators`).

## 8. Verification and maintenance

| Guarantee | Check | When |
| --- | --- | --- |
| Articles run on the exported API | Setup without `load_all`; render from a clean installed namespace with an explicit path check | Every render |
| Readers can run what they see | Visible code on both source levels, documented prerequisites only, claimed result checked | Closeout; release |
| Economic claims of contracted examples | Topic test asserts values keyed by instrument and time (E6) | Suite |
| Required wording; no startup debris | Checked in the candidate's rendered articles, site Markdown and NEWS [A F6] | Release |
| Help is a usable offline reference | Core examples without dependencies run in `R CMD check`; help links resolve on the archive | Suite; release |
| Reference tables match behaviour | Authored table against callbacks (strategy context) | Suite |
| README is its own source | `README.Rmd` carries the discovery line; knit outside the checkout | CI |
| Agents can read current docs offline | Generated site Markdown and `llms.txt` (pkgdown 2.2 `build_llm_docs()`), installed guides and help | Release |

**Markdown twins [D Q5, A F6].** Retire them only once the output checks above cover the
candidate. Amend the playbook's freshness step at the same time. TR-2's ratchet lapses; its
freshness duty passes to those checks.

**Maintenance.** Each cut teaches what it changes (rule 7). The editorial pass edits once on the
frozen API. A changed example costs one re-render and at most one value assertion.

## 9. Findings and routes

| Finding | Kind and route |
| --- | --- |
| Walk-Forward article and `?ledgr_opening` claim every window re-warms (contradicts contract and WS103 help) | Teaching and reference; [inspection §3.7](rfc_inspection_reporting_api_v0_2_3_synthesis.md#37-routes-outside-this-rfc). State the bar-native rule too |
| `README.md` hand-edited; source lacks the contracted line (E4) | Documentation chore, can go early |
| Renders and README check use `load_all` (E3) | Documentation chore, can go early |
| Six articles need hidden state (E5) | Documentation chore, can go early |
| Read-only store gives a raw `duckdb_error` (E7) | Teach "copy, then open"; WS13 routes a refusal on a writable copy |
| Only `ledger` and `diagnostics` carry `run_id` | **WS11a candidate [D]** |
| Sweep print shows candidate IDs without settings | **WS11a candidate [D]**, consistent with the grid print |
| Run print points to diagnostics, not the explanation | WS11a display |

## 10. Decided, and still open

**Decided [D], open to the synthesis.**
- Q1: run-first Quickstart on bundled data.
- Q2–Q3: help as offline reference; seven installed guides.
- Q4: separate TTR how-to.
- Q5: retire twins after output checks exist.
- Q6: troubleshooting on the website, with `?ledgr` first calls.
- Q7: single-purpose comparison explanation.
- Style rules §2; the two WS11a candidates.

**For the maintainer.**
- Amend the [WS12 Quickstart bullet](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-portability) and
  the [styleguide reading flow](../vignette_styleguide.md#12-reading-flow), which still say "inspect
  before constructing".
- Record the WS11a candidates.
- Add purrr to Suggests at the WS12 cut.

**For the synthesis.**
- Whether pkgdown's Quarto rendering supports `code-fold` (rule 3).
- How a vignette can demonstrate receipt without a supplied file. WS13 still performs the
  independent handoff.

**Contract amendments at the WS12 cut.**
- Example Style: website placement.
- Discovery: installed list, help as the offline reference, the archive route.
- Indicator Teaching: placement of both articles.
- Strategy Context and Terminal Disclosure: paths only, wording unchanged.

## 11. Sequencing within WS12

| Work | Depends on |
| --- | --- |
| Setup without `load_all`; visible-code, discovery and output checks; README source; hidden-state fixes; warm-up correction; troubleshooting section; core help examples | Nothing. Independent of JSON removal |
| Record fields, grid, attempt time, reconciliation examples; `run_id` columns if WS11a takes them | Native cut 2 (Cut 55) |
| Snapshot provenance in Import and Experiment Store | Native cut 3 |
| Summary value, focused reads, comparison, session list, preparation, print pointer and sweep settings | WS11a cut |
| Final names and export tiers | WS11b |
| Re-render all; page moves; cold read; plot sign-off | Freeze, then editorial pass |
| Second-host handoff from rendered instructions; archive route and discovery | WS13 |

**Limits.**
- Observed on Windows only, using the author's library. No human reader took part.
- Calls in §5–§6 that WS11a or Cut 55 still has to land are accepted design, not observed
  behaviour.
- The `run_id` and settings findings are probes of one build.
