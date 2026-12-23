# What does ledgr promise when a strategy is reproducible?

Role: record, RFC stage 2 for WS11 in v0.3.0 (retained v0.2.3 packet).
Status: draft seed v1 by Codex, 2026-12-22. Independent Type 2 response next.
Authority: design input only. The maintainer paused [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml)
at WS85. The [accepted helper synthesis](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md)
still binds pending work. This seed changes no decision, contract or implementation.

## 1. Which strategy did I test?

I test a position rule in R, run a sweep, edit my helpers and send a closed
snapshot to a colleague. We need to know which rule produced the trades.
If my console and the saved rule disagree, which answer should ledgr stand
behind? When must it refuse to run either one?

**Proposal. Make the explicitly declared, reconstructible definition
authoritative from the first execution.** Let me try that exact definition
on a causal pulse before committing a run. Keep specific refusals for
dangerous mistakes. Give up the general requirement to establish that the
original R session would interpret every expression the same way.

This distinction matters even without helpers. Accepted S3 already requires
one builder for first execution and recovery. The disputed work is S2's
comparison of scopes and callable arguments, S8's comparison of transitive
bindings, and what users may infer from successful preflight.

## 2. Three failures at the pause

The [probe and results](../../../dev/spikes/strategy_reproducibility/probe_findings.md)
repeat [WS85 F1 and F3](../ledgr_v0_2_3_spec_packet/ws85_close_review.md#author-verification-and-routing)
and change two ambient inputs. Public preflight called every example Tier 1.
The internal preparation path has yet to become the public execution path.

| Observation | Risk | Proposed response |
| --- | --- | --- |
| With recursion or S3 dispatch, a numeric argument named `min` falls through to an enclosing function. Direct calls returned 99, rebuilt calls 1. | A repeatable trade can still be unintended. | Refuse this visible name collision without proving all possible call sites. |
| `stats::lm(y ~ x, data = d)`, `quote(missing_column)` and the literal `bquote` case ran directly. Preparation refused all three. | Treating every symbol as a value lookup excludes ordinary research code. | Distinguish expressions from immediately evaluated references. |
| The same prepared functions returned 2 then 7 after changes to an option or a global. The parameter control stayed at 2. | Even the saved definition can depend on undeclared inputs. | Refuse direct ambient access. Disclose the limit for indirect access. |

See `R/strategy-scope.R:96-106,196-228`, `R/strategy-bindings.R:152-158`
and `R/strategy-definition.R:51-85`. A locked environment with a base parent
controls ordinary lookup. It cannot isolate the whole R process.

The [current contract](../contracts.md#contract-strategy-reproducibility)
already limits static checks and permits some captured Tier 2 values
(`inst/design/contracts.md:2439-2468,2506-2546`). Pending [D2](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md#d2-refuse-implicit-user-data-consistently)
removes those captures. Keep that prohibition. Reconsider how far ledgr
must go to detect violations and preserve the author's original lookup.

## 3. What the researcher would do

Illustrative author code, assuming a one-asset snapshot. The helper argument
is pending. The researcher sources a trusted file once.

```r
# helpers.R
limit_step <- function(gap) min(2, max(-2, gap))

# research.R
source("helpers.R")
rules <- list(limit_step = limit_step)
strategy <- function(ctx, params) {
  q <- ctx$hold()
  q[1] <- q[1] + limit_step(params$goal - q[1])
  q
}
ex <- ledgr_experiment(snapshot, strategy, helpers = rules,
                       opening = ledgr_opening(cash = 1000),
                       cost_model = ledgr_cost_zero())
bt <- ledgr_run(ex, params = list(goal = 5), seed = 42)
```

1. **Construct.** Freeze executable definitions, bindings and requirements
   once. Show which definitions travel and which packages are required. Do
   not call the strategy, source files, force unknown workspace promises
   or read active bindings to guess intent.
2. **Try the admitted function.** Given a pulse with zero holdings, the
   example should request two shares. Test before the `ledgr_run()` line
   above. Teach how to call the experiment's
   actual strategy with `ledgr_pulse_snapshot()` and those parameters.
   The [current tutorial](../../../vignettes/strategy-authoring-tools.qmd)
   calls the original function (`vignettes/strategy-authoring-tools.qmd:180-218`).
   No automatic comparison run. It could consume draws or cause side effects.
3. **Edit.** Changing the script to allow three shares leaves `ex` unchanged.
   Re-sourcing alone also leaves the old list entry intact. Rebuild the
   list and experiment to use the edit. The explicit list wins even if a
   different function now has the same name in the workspace.
4. **Share.** A recipient can read recorded code, settings and results from
   a moved file without parsing strategy text, loading research packages
   or executing code. Trusted reconstruction separately checks evidence,
   providers and exact direct research package versions. It returns usable
   code without running a pulse. A full rerun also needs the same snapshot,
   features, policies, opening, schedule, parameters and actual seed.

## 4. A bounded admission rule to challenge

**Lookup.** Keep ordinary locals and formals, explicitly named helpers in
their own enclosing scope, documented ledgr strategy names and base R.
Keep S10's separate root frame. Reject helper names colliding with reserved
providers. Require `pkg::fn` for other packages, including `stats::lag`
versus `dplyr::lag`. This is stricter than S3's provider map for R-distributed
packages (`R/strategy-preflight.R:777-790`). Compare its authoring cost with
keeping recorded, unambiguous providers. Never search the recipient's
workspace or substitute a different package. Keep provider evidence.

**Early refusals.** Keep [preflight](../contracts.md#contract-execution-preflight)
before registration and fold side effects. Reject detected implicit data,
undeclared functions, ordinary unresolved references, private context
access, forbidden calls, mutation and unsafe bindings throughout nested
definitions and defaults. Name the reference and remedy. Settings go in
`params`, time-dependent data in causal snapshot inputs, logic in helpers
or packages. Add direct `.GlobalEnv`, `globalenv()`, `pos.to.env()` and
`getOption()` to this boundary. Static checks do not certify user inputs
as causal or make arbitrary R code safe.

**Masks.** Preserve refusal for a directly observed conflict between a
used free name and its intended provider, including operators and attached
masks. Never silently replace a known mask. For F1, try a narrower rule
than proving argument flow. Refuse a formal used as a function when a
same-named callable could be found outside it in either scope. Treat an
unsafe binding as uncertain without reading it. Suggest renaming the
formal or qualifying the intended call. This may reject a valid call
even with a known function argument. Measure that cost against S18's
positive controls. Keep the unbundled [MASK-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1)
obligation even if the helper proposal changes.

**Expressions.** Permit literal quoted names and formula variables provided
by model data. Keep scanning executable subexpressions, including
`bquote` interpolation, formula calls and defaults, for prohibited access
and package requirements. Retain the existing private-carrier checks even
in quoted text. Formula evaluation can fall back to its environment when
a column is absent. A name might then fail or resolve to an unintended
provider. Do not promise general support for package-specific evaluation.

**Late failure.** If an undetected dependency is evaluated and fails, use
the normal execution failure path. Never retry against the author's session,
fill missing targets, or publish success. A failure after work starts can
leave ordinary failure evidence. Known Tier 3 cases still refuse before
execution. Some indirect dependencies can silently change results instead
of failing, including registered methods or external state read by a package.
The author owns those dependencies. Keep the tier interface, but describe
a passing check as what ledgr inspected. Avoid claiming verified reproduction.
Keep the ambient RNG classifications and worker restrictions for supported
calls, including qualified spellings. A saved seed cannot certify hidden draws.

## 5. What belongs in a helper bundle?

I lean toward freezing, checking, hashing and disclosing **every explicitly
listed function** in deterministic name order. One readable block, no file
argument, environment capture, separate resolver or automatic discovery.
An explicit declaration is sufficient. Drop the search for an equivalent
live helper in the original environment. Keep restrictions on helper shape,
cycles, data captures and wrapper use unless separately challenged.

This has a real price. An unused edit changes identity, an unused dependency
can block construction or recovery, and unused private code travels with the
file. An extra name can also supply a previously missing binding. Show the
entire list before sharing. Teach small lists and offer a versioned research
package as the progression. The alternative is to keep reachable-only
composition with the explicit list authoritative. Decide these two choices
separately. Removing stale-binding comparison does not require sharing more.

## 6. Consequences for accepted work

| Accepted scope | Proposed disposition for synthesis |
| --- | --- |
| D1–D3, S2–S4, S7–S8, S10 | Revisit lookup, early detection, helper selection and equivalence. Apply common checks to ordinary strategies and signal bodies. Keep bundles off wrappers. |
| S5–S6, S9, S11–S12 | Keep exact source, signal settings, trusted shape checks, versions and one effective identity. Include the binding-rule version and chosen helper set. Preserve SOURCE-1 independently. |
| S13–S17, D4–D9, U1–U3 | Retain saved sweep evidence, supplied-experiment promotion and audit, publication, draw coordinates, parity and pre-CRAN format rules. Reconcile any provider or helper-set effects explicitly. |
| S18 and Section 8 | Revisit the certain-local rule and provider cases such as unqualified `multinom`. Map each affected witness to a retained or deliberately revised claim before resuming. Keep the economic comparisons and frozen controls. WS85 F2 still needs a detector exercising the actual stored path on both arms. |

Preserve sealed inputs, causal ledgr APIs, one fold, idempotence and identical
economics for unchanged admitted behaviour and effective inputs. Compare
fresh executions across serial runs, workers and trusted recovery. Reusing
a completed ID proves no replay. Keep the [speed rule](../ledgr_v0_2_3_spec_packet/macro_plan.md#cut-52-speed)
including setup and recovery. The proposal has no measured speed result.

Provenance records what ran. Recoverability asks whether we can rebuild it.
Verified reproduction requires an actual matching rerun. No new rerun
service, tier redesign, sandbox, environment distribution or reporting API
is proposed. Same-version rebuilds, transitive packages and numeric libraries
still limit cross-machine claims.

## 7. Questions for this cycle

1. Is a controlled first execution plus targeted refusals enough? Which
   differences from a direct R call are too dangerous to permit?
2. Which lookup and expression rules best handle the WS85 cases without
   excluding ordinary research? Where is a late failure acceptable?
3. Should an explicit list override stale lexical bindings? Separately,
   is sending and hashing unused helpers an acceptable cost?
4. What must authors and recipients see to distinguish the code admitted,
   the dependencies required and the evidence of a matching rerun?

An alternative is to keep S2 and S8 and explicitly narrow the supported R
subset until the proof is tractable. It buys stronger early refusals at
the cost of rejecting more research programs. The response should weigh
that option and other approaches. The maintainer owns product tradeoffs.

Any accepted change needs an explicit supersession map to the helper
decisions and affected contract groups in its Section 11, then reconciliation
of Cut 52 before work resumes. Preserve the WS85 review and evidence.
This seed neither closes a finding nor authorizes a correction round.
