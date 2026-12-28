# ledgr Vignette Styleguide

**Status:** Accepted in v0.1.8.5, revised 2026-09-28, 2026-12-22, 2026-12-23 and 2026-12-26.
**Owner:** Maintainer.
**Scope:** Installed vignettes and pkgdown articles. Apply the same entry
path to README and the homepage. Preserve their existing render workflows.

[WS12](ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-diataxis) adopts
Diátaxis for the v0.3.0 editorial pass. The [Documentation Contract](contracts.md#documentation-contract)
governs shipped behaviour, names, checks and mandatory wording.
[WS12](rfc/README.md#documentation-roles-pin-reset) verifies the accepted moves and
test changes. A new teaching title alone cannot retire a contracted path.

Use Quarto for articles. Keep a single executable source for each example.
Render the site, installed guides and required Markdown copies from their
sources. Never maintain a second hand-edited transcript.

**R2, 2026-12-26.** The maintainer accepted the [R2 synthesis](rfc/rfc_documentation_roles_v0_2_3_synthesis.md) with
[M1–M7](rfc/rfc_documentation_roles_v0_2_3_maintainer_decisions.md) ([macro revision 59](ledgr_v0_2_3_spec_packet/macro_plan.md#revision-59)).
The Documentation Rules below apply to every page and help topic from now on. Page
placement moves and the Documentation Contract amendments land with the WS12 cut.
Tracked Markdown renders stay until the synthesis D5 output checks pass on the candidate.

---

## Documentation Rules

These rules come from [R2](rfc/rfc_documentation_roles_v0_2_3_synthesis.md) and govern every article, help topic and
example. The house rules and numbered sections below refine them.

1. **One page, one job.** Each page is a tutorial, how-to, explanation or reference. Use
   Diátaxis where it helps the reader, without quotas.
2. **Problem first.** Open with the question or surprise the page resolves.
3. **Teach one thing.** Visible code serves the lesson. For setup the lesson does not teach,
   choose an example that needs none, reuse a shared recipe, or fold it visibly with
   `#| code-fold: true`. A new function needs a reason that applies to real research, not to
   the page.
4. **Nothing the reader can't run.** No hidden chunk defines anything later code uses. Hidden
   chunks hold rendering settings only. Every page runs from its visible code in a fresh
   session outside the source tree, against the installed package.
5. **Bundled data before generated data.** Use `ledgr_demo_bars` and the shipped
   point-in-time inputs. One recurring example carries the learning path.
6. **Base R inside, tidyverse outside.** Internals use base R where speed needs it. Everything
   a researcher touches is tidyverse-native: the base pipe `|>`, dplyr, tidyr and purrr verbs,
   the tidyverse style guide, list-columns for nested values and keys for joins. Examples use
   only packages in Suggests.
7. **Strategies are vector code.** A strategy receives the whole universe and returns one
   named vector, which is a design principle worth teaching. ledgr's pipeable helpers come
   second. No other package appears inside a strategy.
8. **Read values, never console text.** Select fields and columns. Never parse printed output
   or query DuckDB. Print an assigned summary explicitly inside functions and loops.
9. **Help is the reference and the offline floor.** Core help pages keep one example without
   optional dependencies. Other examples use `@examplesIf requireNamespace("dplyr", quietly = TRUE)`.
10. **One home per concept.** Elsewhere, a one-sentence gloss and a link. Required disclosures
    are repeated verbatim.
11. **Show the claim, don't state it.** No slogans. Separate what the record establishes from
    the strategy's merit. No speed comparisons until the peer study supports them.
12. **Clutter is a signal.** Route an API gap to its owning workstream instead of hiding it.
13. **Check behaviour, not text.** Assert economic claims on returned values keyed by
    instrument and time. Pin wording only where a contract requires it. Rendered output is
    never an oracle.

---

## House Rules

These rules apply to every article and keep the articles reading as one set.
The numbered sections carry the detail. Rules marked *checkable* can be
enforced by search over the sources or rendered Markdown; enforce them with a
documentation-contract block rather than by review.

1. Strategies read flat named columns such as `ctx$close`, `ctx$buyable`
   and `ctx[["return_5"]]` for a declared feature. Use
   `ledgr_pulse_features()` or `ledgr_pulse_wide()` for inspection and
   `ledgr_history_frame()` or `ledgr_history_matrix()` for causal windows.
   Follow [strategy context teaching](contracts.md#contract-documentation-strategy-context).

   Teach named vectors before helpers. In README and Quickstart, start
   from `ctx$flat()`, name the condition and assign directly, for example
   `targets[rising] <- params$qty`. In Strategy Basics show how helpers
   produce the same named share quantities for this example. Make the
   default for existing holdings explicit before generalising.

   After Strategy Basics, use the signal helpers for fixed features and
   the declared alias for a parameterised feature. With a registered
   20-bar return, illustrate how the selection treats missing values.

   ```r
   rising <- ledgr_signal_return(ctx, lookback = 20) > 0
   ctx |>
     ledgr_selection(where = rising, missing = "exclude") |>
     ledgr_target_quantity(ctx, params$qty)
   ```

   A rule sized from equity ends in `ledgr_weight_equal()` and
   `ledgr_target_rebalance()` instead. Later articles use the hand-built form
   only when manipulating the vector is the lesson.

   Handle warmup explicitly. For a common readiness check, show what the
   strategy should hold when `ledgr_passed_warmup(ctx, ret)` is false.
   For separate histories, name the mask, for example
   `rising <- ctx$buyable & !is.na(ret) & ret > 0`. Explain whether
   excluded holdings keep their quantity or receive a zero target.
   Never rely on R skipping missing indices in an assignment.
2. The reader sees every strategy the lesson depends on, and it executes. The
   first strategy a reader runs, in the README and Quickstart, is always
   visible. A later article may run a `ledgr_demo_*` strategy after one
   sentence saying what it does and what each parameter means.
3. A candidate ID never appears without the parameters that produced it.
   Print the candidate or select its parameter columns. If that takes
   clutter, route the gap as Section 5 describes.
4. Run and snapshot IDs are fixed literals, never built from `Sys.getpid()`,
   the clock or random draws. The freshness check needs deterministic renders.
   *Checkable.*
5. An article that closes and reopens a store names it with
   `ledgr_temp_store()` and says once that a real project passes a persistent
   path. Other articles may rely on the default temporary store.
6. Every `eval: false` chunk states its reason in the adjacent prose, and the
   reason is one of the four in Section 5. Chunk options use the `#|` form.
   *Checkable* for the header form.
7. Every warning the render shows is explained where it first appears in the
   article. A chunk may set `warning: false` only when its prose says why the
   warning is irrelevant to the lesson. No other stray console output reaches
   the render: package attach and masking messages, startup banners, progress
   output and incidental messages are suppressed where they arise, in the
   project or setup configuration, never by hiding output the lesson uses.
   *Checkable* for known stray-output patterns.
8. Output that looks alarming or impressive gets one sentence of
   interpretation. The common case is annualized metrics from a few bars of
   fixture data: say once that they are an artifact of the sample.
9. Link to the home of each fact in Section 9. Repeat required disclosures
   verbatim wherever the contract requires them.
10. Gloss a concept in one sentence and link its home unless a prior
    tutorial or stated prerequisite already teaches it.
11. No words a user cannot act on; Section 3 lists them. *Checkable.*
12. Where Next starts with the next step for this reader. Keep tutorials in
    sequence and give task pages a direct route to help and explanation.

---

<a id="article-roles"></a>
## 1. Article Job

Choose one primary [Diátaxis](https://diataxis.fr/) role by asking what
the reader is trying to do. State or demonstrate that job in the opening.
The same topic can serve four different needs.

| Role | Reader question | What the author supplies | What to check |
| --- | --- | --- | --- |
| Tutorial | Can I explain my first missed purchase? | Guide a beginner through one recorded run, a small change and an observable result. | The reader can reproduce and recognise the outcome from a clean start. |
| How-to | How do I find rejected purchases in a saved run? | State prerequisites, give the shortest complete procedure and show how to check the answer. | The task works from the stated inputs, including a relevant failure case. |
| Explanation | Why can a completed run contain an unfilled target? | Connect intent, the next open, price and available cash. Show what changes if a planned sale fails. | The reader can predict the outcome of a changed assumption and explain the limits. |
| Reference | What exactly does `insufficient_cash_count` count? | Describe precise inputs, outputs, units, edge cases and conditions in roxygen for R help and pkgdown. | Compare the documented rule with observed behaviour and its contract. |

When a page changes jobs, keep the short explanation needed to proceed
and link to the authoritative detail. For example, show how to compare
and promote candidates in Sweeps, link to Selection Integrity for why
selection can flatter a result and to `?ledgr_promote` for the call.
A worked example can teach or explain. Index it by its research question
without copying it or adding a fifth role. Keep internal design rationale
in the design records.

---

## 2. Opening Pattern

When a research problem motivates the lesson, let readers encounter it
before introducing the ledgr feature that helps them solve it. Show an
unexpected result, a familiar obstacle or the consequence of a plausible
assumption. Introduce each concept when it helps answer the question.
For a straightforward task, a direct statement of the goal is enough.

For a tutorial or how-to, tell readers what they will be able to do and
why it matters. Outline the steps or name the evidence they will use
before showing code. Save detailed vocabulary until readers need it.

For example, Quickstart could open with a missed purchase.

> Your strategy targeted ten shares, but your portfolio still holds one.
> What happened at the next open? Use the saved run to check the price,
> the cash available and the reason the purchase failed. You can do this
> without running the strategy again.

For an explanation, open with the puzzle and the observation that makes
it worth explaining. A reader arriving from search needs enough context
to follow the argument without reading the whole tutorial sequence.

Avoid opening with a list of sections. Show readers what they can
investigate first.

---

## 3. Voice

Use second person for workflow guidance:

- "You will create..."
- "Before you sweep..."
- "If this run has no fills, stop here..."

Use present tense unless discussing roadmap scope.

Contractions are allowed when they improve readability: "doesn't", "can't",
"you're". Do not become chatty. ledgr's voice should be warm, direct, and
technical.

Avoid:

- cute analogies;
- exclamation marks;
- apology language;
- long passive chains;
- internal project shorthand that a user cannot act on.

Internal shorthand includes at least: fold core, oracle, touchpoint,
accelerator (outside the compiled-accounting section of Sweeps), legacy and
pre-provenance, parity contract, composable bundle, B2, and ticket, test or
claim IDs such as `LDG-`, `LTB-` and `LCL-`. Say what the reader sees or does
instead: "the engine computes", "this check", "runs created by an older
version". "Tier" means a reproducibility tier and nothing else.

Do not narrate the test suite in a user article. A sentence such as "the
matrix below is the executable oracle used by ledgr's tests", or a section
that ties an article's example to a shared test fixture, is a maintainer
cross-check; it belongs in a test.

Avoid current-version framing in user-facing vignette prose. Do not write
"in v0.1.8.5, ledgr does..." or "currently, this feature works..." when the
article is simply showing the package behavior readers should rely on today.
Assume demonstrated behavior is current unless the article explicitly says it
is historical or unstable.

Roadmap anchoring is different. It is acceptable to say that a future capability
is planned for a named release when that boundary helps the reader understand
scope. Prefer wording such as "the stable public API is planned for v0.1.9.x"
over "in v0.1.8.5, the public API is still internal." The first describes a
future boundary; the second makes the vignette stale the moment the current
release changes.

---

## 4. pkgdown-Safe Callouts

Use ledgr callout divs for guidance the reader should scan before continuing.
Do not use native Quarto callouts in public pkgdown vignettes: pkgdown does not
currently support Quarto callout rendering and falls back to plain blockquotes.
The custom classes below are styled by `pkgdown/extra.css` and render reliably
on the package site.

Preferred forms:

```markdown
::: {.ledgr-callout .ledgr-callout-note}
**Running this yourself**

The code blocks below write to `artifacts/ledgr_store.duckdb`.
:::
```

```markdown
::: {.ledgr-callout .ledgr-callout-warning}
**Promotion is not validation**

Promotion records the selected candidate. It does not prove generalization.
:::
```

Use callouts for:

- runnability caveats;
- demo-data caveats;
- validation or selection-bias caveats;
- pre-CRAN compatibility;
- backup requirements;
- future-roadmap boundaries;
- "this is intentionally not implemented yet" notes.

Callout-type mapping:

| Use case | Callout type |
| --- | --- |
| Runnability caveat ("Running this yourself") | `ledgr-callout-note` |
| Demo-data caveat | `ledgr-callout-note` |
| Selection-bias or validation warning | `ledgr-callout-warning` |
| Backup or persistence requirement | `ledgr-callout-warning` |
| Pre-CRAN compatibility note | `ledgr-callout-warning` |
| Future-roadmap boundary | `ledgr-callout-important` |
| Exercise ("Try it") | `ledgr-callout-tip` |
| Best-practice nudge | `ledgr-callout-tip` |

Do not use callouts for ordinary paragraphs. Too many callouts flatten visual
hierarchy.

During migration, old `.Rmd` articles may use blockquote callouts as a
temporary substitute. Do not add native Quarto callouts or blockquote callouts
once the article is `.qmd`.

---

## 5. Code Chunks

Code should be complete enough that a reader can copy the chunk or understand
why it is illustrative.

Use runnable chunks for ordinary examples. Use `eval: false` only when:

- the article intentionally writes project-local artifacts;
- the example requires external data or network access;
- the section is conceptual and says so plainly;
- the chunk is intentionally a fragment and is labeled as such.

State which reason applies in the prose next to the chunk. A reader should
never wonder whether an unexecuted chunk would work.

Chunks with `include: false` or `echo: false` hold rendering settings only, such as
output width or knitr hooks. Setup that later code depends on stays visible, folded with
`#| code-fold: true` where the lesson does not teach it. Pages render against the installed
package. A setup chunk never calls `pkgload::load_all()`.

Quarto chunk options use YAML-in-comment syntax:

````markdown
```{r}
#| label: experiment-run
#| eval: false

ledgr_run(...)
```
````

Do not use R Markdown header-line syntax such as `{r, eval = FALSE}` in
Quarto files. Labels are useful for cross-referencing diagrams or tables; do
not add labels purely for documentation theatre.

Do not show orphaned fragments as executable chunks. If code depends on
objects such as `ctx`, `target`, or `params`, either show the minimal wrapper
or present it as an illustrative snippet with prose.

Good:

```r
strategy <- function(ctx, params) {
  target <- ctx$flat()
  # ...
  target
}
```

Acceptable illustrative snippet:

```r
values <- ctx[["return_5"]]
ledgr_passed_warmup(ctx, values)
```

Weak:

```r
target[[instrument_id]] <- params$qty
```

unless the surrounding scope has already been shown.

### Code Clarity

Vignette code should be as free of visual clutter as possible. Concretely:

- Use `library(pkg)` in the prerequisites block, then call functions unqualified. Do not write `dplyr::filter(...)`, `tibble::tibble(...)`, or `purrr::map(...)` in vignette code that has already attached the package.
- Inside a strategy function, use vector code or ledgr's pipeable helpers and never functions from other packages. A call into another package becomes an external dependency in the strategy's reproducibility tier.
- Reshape list-columns with tidyr, for example `sweep |> unnest_wider(params)`, adding `names_sep` where strategy and feature parameters meet. Iterate visibly with purrr (`map()`, `list_rbind()`, `map_dbl()`) once it is in Suggests. A hidden cleanup chunk may stay in base R.
- Use tidyverse verbs for data-wrangling examples when `dplyr` is attached. Prefer `filter()`, `arrange()`, `select()`, `mutate()`, `slice_head()`, `all_of()`, and `any_of()` over base-R row/column subsetting in user-facing table workflows. ledgr is tidyverse-adjacent; examples should look like readable data analysis, not defensive table plumbing.
- When an object has too many columns for a readable printed table, prefer `glimpse()` or a purposeful `select()` over letting wrapped output dominate the article. Use `select()` when the exact review columns are the lesson; use `glimpse()` when the object shape is the lesson.
- Avoid optional-argument boilerplate repeated across every chunk. If every example passes the same value for the same argument, ask whether the default should change rather than teaching users to repeat the boilerplate.
- Avoid repeated computed expressions when a single intermediate variable would carry the meaning.
- Avoid nested function calls more than two levels deep unless the nesting is the point of the example.

The valid exceptions are semantic. Use base R when base R is the subject of the
lesson, when the object is not tabular, or when preserving an S3 object requires
avoiding a table verb. Use qualified calls when the qualification is
semantically meaningful. The strategy preflight tier system uses `pkg::fn()`
form to distinguish Tier 1 (closed-form), Tier 2 (qualified external call), and
Tier 3 (unresolved external reference). When teaching tier semantics, the
qualification is the lesson; preserve it. The same applies to any explanation
where the qualification itself carries the point.

If a worked example needs visual clutter to make it work, treat that as a signal that the UX or API is missing something. The clutter is the API asking for a default change, a constructor, or a helper. Record the gap as a horizon item or as a note for the next spec packet; do not solve it by piling boilerplate into the vignette.

### Shape-Only Illustrative Snippets

When an article needs to show what a contract looks like without re-teaching
it — typically because the canonical home is another vignette and the
article only needs the shape to anchor a local teaching point — use a fenced
` ```r ` block (not a `{r}` Quarto chunk). The block is visible but does not
evaluate at render time.

The pattern has three parts: a framing sentence that names what the block
illustrates, the fenced block itself, and a cross-link to the canonical
vignette for the full contract.

Template:

````markdown
The demo strategy you assigned above has this shape internally:

```r
crossover_shape <- function(ctx, params) {
  targets <- ctx$flat()
  # ...
  targets
}
```

For a worked strategy, read `vignette("strategy-development", package = "ledgr")`.
See `?ledgr_strategy_context` for the exact columns.
````

Naming-collision footgun: if the shape-only block uses the same identifier
as a real variable assignment in an evaluated chunk above, careful readers
will wonder which definition the rest of the article uses. The block does
not actually shadow the variable at render time because it does not
evaluate, but the visual ambiguity costs comprehension. Either rename the
identifier in the illustrative block (`crossover_shape`, `strategy_body`,
`sma_strategy_skeleton`) or use disambiguating language in the framing
sentence ("has this shape internally" rather than just "follows this
shape").

Shape-only blocks are distinct from fragment snippets (a few lines out of
context to illustrate one call) and from `eval: false` chunks (real R code
that intentionally does not run for a stated reason). Use them only at
cross-vignette teaching boundaries — never as a substitute for evaluation
when the article's own teaching depends on the code actually working.

---

## Methodological Diagnostics

Methodological diagnostics must teach the method as ledgr ships it, not only
the function call. This applies to statistical, validation, selection-integrity,
business-objective, benchmark, risk, and similar diagnostics where a user can
misread a computed number as stronger evidence than it is.

Required coverage, scaled to interpretation risk:

- **Question:** the research doubt or decision the method addresses.
- **Evidence:** the ledgr artifacts consumed, such as retained returns,
  equity curves, closed trades, metric rows, sweep candidates, or
  walk-forward sessions.
- **Method shape:** enough of the computation to audit the shape and intuition.
  Defer full derivations to cited references.
- **Interpretation:** what high, low, pass, fail, or threshold-crossing values
  mean in ledgr's evidence chain.
- **Limits:** what the method does not prove.
- **Failure modes:** when ledgr refuses to compute, warns, or marks evidence
  incomplete.
- **References:** primary papers, package documentation, or implementation
  notes that justify the method.
- **Worked example:** a small executed example whose output teaches the
  interpretation.

Worked examples for methodological diagnostics must execute, subject only to
the standard `eval: false` exceptions in Section 5: artifact-writing,
external-data, conceptual, or labeled-fragment cases. For high-risk diagnostics,
at least one worked example should be disconfirming or cautionary: it should
show a case where the diagnostic prevents over-trust in an apparently
attractive result.

Worked examples must also be recognizable as research situations, not fixtures
constructed only to make a number appear. Prefer small scenarios with a
calibrating contrast -- for example high-risk versus low-risk evidence, short
sample versus longer sample, or clustered versus independent candidates -- so
the reader can see how interpretation changes.

Organize diagnostics by method family rather than one article per function.
For example, Selection Integrity can teach minimum track-record length, DSR,
effective-trial clustering, and later PBO/CSCV as one story. Clustering belongs
with the DSR/effective-trials evidence path unless a future packet gives it a
larger independent role.

Do not turn method sections into a statistics textbook. Teach the method as
ledgr feeds it and labels it, anchored to ledgr's evidence tables and failure
classes.

Each article or section that ships a methodological diagnostic must add
documentation-contract assertions for the relevant coverage. Do not add
vacuous tests for planned articles that do not exist yet; the assertions land
with the article or method section they cover.

---

## 6. Output

Show output when it teaches the reader what to expect. Prefer real rendered
output from executed chunks whenever the article can use package-owned data,
local fixtures, or a disposable store from `ledgr_temp_store()`. Hand-written `#>` transcript
blocks are brittle: they can drift away from the API and hide breakage that a
render would catch.

Use non-evaluated chunks only when the example cannot run safely or
deterministically during rendering. If a workflow would normally write to a
project-local artifact such as `artifacts/ledgr_store.duckdb`, run the vignette
against a temporary store and explain how users should change the path in a
real project.

If output is not rendered, compensate with:

- naming what the user should inspect;
- explaining what a plausible result would indicate;
- linking to the focused article where output is shown;
- adding a "Try it" exercise that tells the reader what to vary.

Do not leave long sequences of `summary(x)` or `ledgr_results(...)` calls
without saying what the reader is checking.

Do not maintain parallel manual output examples for chunks that are already
evaluated. The rendered output is the example. If that output is too wide,
verbose, or hard to read, simplify the code or improve the API surface instead
of replacing it with a hand-edited transcript.

---

## 7. Diagrams

Use diagrams when they reduce cognitive load or make an abstract distinction
concrete.

Good diagram jobs:

- workflow loops;
- artifact topology;
- train/test or selection/validation boundaries;
- before/after API migration;
- data lineage or provenance flow.

Weak diagram jobs:

- repeating a directory tree without adding meaning;
- decorative flowcharts that restate adjacent prose;
- diagrams whose labels require more explanation than the diagram saves.

Keep diagrams small enough to read at vignette width. As a default, stay under
about seven or eight nodes. If the idea needs more structure, split it into
multiple diagrams or use a static SVG/PNG designed for that complexity.

Mermaid is an acceptable source format for v0.1.8.5 Quarto articles, not a
requirement. Quarto rendering must be verified before accepting a diagram-heavy
article. If Mermaid rendering produces poor visual hierarchy in the target
output, simplify the idea into prose, a table, a text sketch, or a checked-in
static SVG/PNG asset.

---

## 8. Exercises

"Try it" exercises are encouraged when they make the reader test the concept.

Good exercises are:

- concrete;
- one or two questions;
- runnable without extra setup;
- tied to the preceding section;
- designed to reveal a useful tradeoff.

Good:

```markdown
::: {.ledgr-callout .ledgr-callout-tip}
**Try it**

Sort by `total_return` instead of `sharpe_ratio`. Does the first candidate
change? What does that tell you about the selection rule?
:::
```

Avoid broad exercises such as "try other parameters" without a reason to care.
Most articles should have one to three exercises, placed where they reveal a
tradeoff. Not every section needs one.

---

## 9. Cross-Links

Articles should link forward and sideways intentionally.

### Canonical Homes

Give each reader question one home. Link to it from other articles, with
a one-sentence gloss when needed. R2 accepted the destinations on
2026-12-26. The table names today's homes and changes with each move at the
WS12 cut.
Update the home and its inbound links together when a move lands.

| Topic | Home article |
| --- | --- |
| Sealed snapshots, snapshot hashes, bars-first input | Importing And Sealing Market Data |
| The strategy contract: `function(ctx, params)`, full target vectors, `ctx$flat()`, `ctx$hold()`, flat named columns | Strategy Basics |
| One-pulse testing, the selection-weight-target helper pipeline, share sizing, strategy state | Strategy Authoring Tools |
| Engine feature IDs, feature maps, aliases, active aliases, warmup, the warmup and zero-trade checklist | Indicators And Features |
| How to check indicator eligibility for a declared session calendar | Indicators And Features |
| TTR declarations, bundles, bundle naming, TTR warmup | TTR Indicators And Bundles |
| Scalar `fn` and `series_fn` indicators, `gap_contract`, R and CSV adapters | Custom Indicators And External Features |
| Ledger events, fills, trades, equity, metrics | The Accounting Model |
| Cost models and risk chains | Risk And Cost Execution Policy |
| The intent model: a strategy states what it wants to hold, and later steps decide what is allowed, when it executes and what it costs, and record the result; what happens to intent that cannot execute | Risk And Cost Execution Policy |
| Stores, run IDs, labels, reopening, comparing runs | Experiment Store |
| Reproducibility tiers, strategy preflight, source capture | Reproducibility |
| The research loop: project layout, iterating on strategy code with committed runs, when a parameter question calls for a sweep, the research note | Research Workflow |
| Sweeps, candidates, failure rows, promotion, reopening and recovering a promoted run, the compiled-accounting opt-in | Exploratory Sweeps And Candidate Promotion |
| Look-ahead and leakage, including the `lead(close)` example | Leakage |
| DSR, PBO/CSCV, MinTRL, business-objective criteria | Selection Integrity |
| Walk-forward folds and what they establish | Walk-Forward Evaluation |
| Causal windows, carry and panel readiness | Reading Causal History |
| Turning estimates into share targets | A Long-Only Minimum-Variance Strategy |
| Mapping provider records to corporate actions | Authoring A Corporate-Action Adapter |
| Availability-aware runs and what turns them on | Preparing Point-In-Time Inputs |
| Session calendars, missing observations, trading status, stale marks, quarantine, `ledgr_run_explain()` and `ledgr_run_completion()` | Missing Data And Session Calendars |
| The corporate-action lines in a result print | Cash Distributions |
| Membership, held nonmembers, survivorship | Survivorship Bias And Point-In-Time Universes |
| Decision and fill clocks, next-open fills, the last-bar no-fill, affordability, the `Fill Timing` summary line | How Targets Become Fills |
| Annualization and metric contexts | Metric Contexts And Conventions |
| What ships today versus the roadmap | Design Philosophy: From Research To Production |

### Facts That Must Read The Same Everywhere

These facts drifted apart between articles before. The home states each one;
other articles link to it. Preserve mandatory wording in every required location.

- **Affordability** (How Targets Become Fills). Trace a rejected purchase
  from target to `insufficient_cash`. A sale that fails cannot fund a
  purchase. Explain why the run can still finish. Check the
  [execution rules](contracts.md#contract-availability-affordability)
  and [README cases](ledgr_v0_2_3_spec_packet/macro_plan.md#readme-execution-checks)
  before claiming a difference between clocks.
- **Indicators** (Indicators And Features). Teach one supported declaration
  and how to recognise warmup, a gap and recovery. Link to function help
  for the certified forms, numerical conventions and exact readiness rules.
  Explain why first valid need not mean converged, and why changing older
  observations must leave a genuinely bounded window unchanged.
- **Active aliases** (Indicators And Features). Read a declared alias as
  a flat named column. Link to `?ledgr_strategy_context` and
  `?ledgr_feature_map` for the lookup rules.
- **Promotion** (Sweeps): promotion records which candidate was selected and
  why; it is not validation.
- **Selection diagnostics** (Selection Integrity): DSR, PBO/CSCV, MinTRL and
  business-objective criteria ship. No article lists them as non-goals.
- **Walk-forward** (Walk-Forward Evaluation): held-out folds are dependent
  evidence about a selection rule. They do not prove that it generalizes.
- **Corporate-action print lines** (Cash Distributions): what "Corporate
  actions: NOT SUPPLIED" and "Price basis: UNDECLARED" mean and when they
  matter. The first result in the README and Quickstart gives one sentence and
  links there.
- **Current capability** (Research To Production): ledgr is a research
  runtime; paper and live execution, broker adapters and operational
  observability are roadmap work.
- **Targets are intent** (Risk And Cost Execution Policy): a strategy states
  what it wants to hold. It does not place orders, check cash or keep the
  books. ledgr's later steps decide what is allowed, when it executes and what
  it costs, and record the result. ledgr has no order management yet, so an
  intent that cannot execute at its fill opportunity is recorded as not
  executed rather than queued, and the strategy states its intent again at the
  next decision. Strategy Basics comes earlier in the flow; it glosses this in
  one sentence and links to the home.
- **Departed and halted holdings** (Survivorship Bias for departed holdings,
  Missing Data And Session Calendars for halts): `ctx$flat()` is literal, so a
  rule starting from it sells a departed holding at the next open. A zero
  target for a halted holding is recorded as not executed and dropped, not
  queued; a rule starting from `ctx$flat()` states zero again on every pulse
  and so sells at the first open after the halt, while a zero stated once
  during the halt never sells. Name the helper and its leaver policy
  when comparing with raw targets. Show which holdings are reserved and
  why an attempted increase can fail. Link to `?ledgr_target_rebalance`.

Use `?function_name` for function-level details.

Avoid linking user-facing articles to internal RFCs unless the article is
explicitly a design or roadmap article. For ordinary package users, summarize
the future direction in user language and point to the public roadmap.

---

## 10. Reference Boundary

Vignettes teach workflows and concepts. Roxygen/help pages teach function
contracts.

Put these in help pages:

- argument validation;
- return object fields;
- condition classes;
- exact edge-case behavior;
- exhaustive parameter descriptions.

Put these in vignettes:

- why the function exists;
- where it fits in the workflow;
- how the output changes the next decision;
- common mistakes and how to notice them;
- small worked examples.

If a vignette starts sounding like a man page, shorten the vignette text and
make sure the roxygen page carries the contract.

Help is also the offline reference. Core pages (`?ledgr`, `?ledgr_run`,
`?ledgr_run_explain`) keep one example without optional dependencies. Examples that need
dplyr or another Suggests package use `@examplesIf requireNamespace("<pkg>", quietly = TRUE)`.

---

## 11. Related Articles Ending

Most articles should close with a short "Related articles" or "Where next"
section. Do not make users rediscover the reading flow from pkgdown navigation.

Good shape:

```markdown
## Where Next

- For strategy authoring, see ...
- For sweep mechanics, see ...
- For durable stores, see ...
```

The related links should be selective. Link to the next useful article, not the
whole site.

Closing-section order for workflow articles:

1. Final mechanical step, such as "Reopen From Store".
2. Reflective section, if any, such as "Why This Is Not Validation".
3. Prescriptive closing, such as "Report And Review Outline".
4. Forward pointer to the next conceptual layer, such as "Future: ...".
5. "Where Next" or "Related Articles" links.

The reader should finish having done the workflow, understood what it did and
did not prove, recorded the decision, and seen where to go next.

---

## 12. Reading Flow

Use one small redistributable dataset and strategy for the WS12 learning path.
These steps can share pages. Each page must run independently with its
declared prerequisites. Show the setup the reader needs. Never depend on
an earlier session, hidden project helpers or a source checkout.

1. In Quickstart run a visible rule on the bundled demo data and explain one
   fill and one cash refusal from the record.
2. In Strategy Basics edit the visible rule and predict its targets.
3. In Portfolio Targets decide what to keep, resize or sell.
4. In Reading a Run trace intent through execution to a recorded outcome.
5. Compare alternatives in a sweep.
6. Promote one candidate and say what the choice establishes.
7. Evaluate the selection rule on held-out periods.
8. In Experiment Store receive a file first. Close it, copy it under a new
   name, delete the original, reopen and verify the copy, then explain the same
   decisions. Then teach the sender side, whole-file disclosure and rerun
   dependencies.

Keep explanations easy to reach from the step where a reader needs them.
Preserve the reasons behind execution timing, price basis, affordability,
metric conventions, leakage, survivorship and selection bias, and numerical
limits. When combining pages, a linked section can be enough. Keep the
exact rules in help.

### Navigation and distribution

Use short curated pkgdown routes such as **Get Started**, **Learn**,
**How-to**, **Concepts**, **Examples**, **Reference** and **News**.
Get Started can link straight to Quickstart. Use the article index and
short task lists where a menu would grow long. Link to the existing
reference index. A menu label does not require a separate landing page.

Decide distribution separately. [R2 D1](rfc/rfc_documentation_roles_v0_2_3_synthesis.md#d1-assign-one-reader-task-per-page-and-protect-complete-offline-tasks-q2q4-q6q7)
installs Quickstart, Strategy Basics, Portfolio Targets, Reading a Run,
Importing And Sealing Market Data, Experiment Store and Indicators. Help is
the offline reference. A guide leaves the installed set only after a worked
help example or a retained guide carries its essential task. Optional depth
lives under `vignettes/articles/`. It stays in the source archive and never
appears as an installed guide or in `inst/doc`.
Label site-only destinations, link installed guides from package help
and keep browser-free discovery accurate for each documented install.
Keep the [three essays](ledgr_roadmap.md#teaching-scope) reachable until
their moves and redirects are verified. No tutorial depends on a blog.

### Release-Gate Roadmap Sections

Check retained package articles that summarise the product arc at every
release gate, including `research-to-production.qmd` while it ships. If an
article has a "delivered so far" / "planned next" section, update it against
`inst/design/ledgr_roadmap.md`, the active packet, and the release closeout
before tagging the release.

Keep these sections factual:

- list shipped capabilities only after they are in the release being gated;
- name future work with roadmap anchors such as `v0.1.9.x` or `v0.2.x`;
- avoid vague "future" phrasing when a cycle is already planned;
- do not imply that deferred runtime work has shipped.

---

## 13. Anti-Patterns

Avoid:

- README as a feature catalog;
- every vignette re-explaining sealed snapshots from scratch;
- feature factories taught as the primary parameterized sweep path;
- promotion presented as validation;
- exact-ID feature lookup presented as the primary active-alias workflow;
- per-instrument feature loops presented as the strategy path when the feature
  IDs are fixed;
- a concept used before its home article in the reading flow without a gloss
  and a link;
- one fact stated in different words in several articles;
- test fixtures, oracles or maintainer cross-checks narrated in a user
  article;
- internal RFC links in user-facing articles;
- orphaned code snippets that look executable but are not;
- diagrams that restate adjacent prose without adding structure;
- callouts used as decoration;
- output-free examples with no explanation of what to inspect;
- function signatures restated in vignette prose instead of using the function
  and linking to `?function_name`;
- package-qualified function calls (`dplyr::filter(...)`) in vignette code when the package is already attached and the qualification is not semantically meaningful;
- optional-argument boilerplate repeated across every chunk instead of changing defaults or adding a constructor;
- visual clutter in code that papers over a missing helper, default, or constructor instead of flagging the gap as a design note.

---

## 14. Review Checklist

For each article batch, reviewers should ask:

1. Does the opening name the user outcome?
2. Does the article have one primary job?
3. Are callouts used for scan-critical guidance?
4. Are examples runnable or explicitly conceptual?
5. Does rendered output appear where it teaches expectations?
6. Are diagrams doing teaching work?
7. Are exercises concrete and useful?
8. Are function contracts kept in help pages?
9. Are related articles linked intentionally?
10. Does the article avoid competing with another article's canonical home?
11. Does the article preserve the release boundary and roadmap sequence?
12. If the article summarizes delivered/planned capabilities, was that section
    updated during the release gate?
13. Does the article follow the house rules?
14. Can the reader answer the opening question and reach the relevant
    help, explanation or next step from this page?
15. Do the links and example work from the advertised installation?
16. Can readers tell why a capability is useful before learning how
    ledgr implements it?
17. Does the page run from its visible code in a fresh session outside the
    source tree, with every chunk that code depends on visible?
18. Is code around strategies tidyverse-style, and code inside strategies
    vector or ledgr pipeline code?

Use the checklist at two points:

- **Author self-check** before requesting batch review. The author should be
  able to answer all checklist questions positively or document exceptions.
- **Reviewer check** at batch close. The reviewer treats unresolved checklist
  items as findings unless the author has explicitly justified them in the
  batch notes.

The review is editorial and technical. A vignette can pass tests and still fail
the teachability bar.

### Flow Read

The checklist above works one article at a time. Problems between articles,
such as a concept used before it is taught or one fact told two ways, only
show up when someone reads the whole set in order. Once per release, and after
any change to the reading flow, one reader who did not write the changes reads
the README, follows the Section 12 learning path and visits every remaining
article from its task, concept or example link. Ask the following questions.

1. Is any concept used before its home article without a one-sentence gloss
   and a link?
2. Does every fact in Section 9's list read the same everywhere, with only the
   home explaining it?
3. Does every article follow the house rules?
4. Is every line of the first result a reader sees explained, including the
   corporate-action lines?
5. Can a beginner follow the path through handoff, and can a returning
   researcher find one task directly and look up its exact rules?

Findings from the flow read are recorded and corrected like article findings.
