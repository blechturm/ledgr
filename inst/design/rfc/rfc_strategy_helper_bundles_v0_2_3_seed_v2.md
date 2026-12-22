# Which R functions ran this experiment? Seed v2

Role: record, RFC stage 5, WS11 U3 and R4, v0.3.0 in the retained v0.2.3 packet.
Status: draft by Codex, 2026-12-21. Supersedes [seed v1](rfc_strategy_helper_bundles_v0_2_3_seed.md) as the proposal.
Authority: design input only. No contract, format, cut or implementation approved.

## 1. Recommendation and evidence boundary

I want to source my trading rules once, reuse them in two experiments and
send Monday's work to a colleague after editing the rules on Friday. The
colleague should be able to inspect Monday's definitions without my script,
my workspace or permission to run my code.

**Compose explicitly declared helpers into one ordinary strategy at
experiment construction.** Keep one readable function in existing run
provenance. Teach the script workflow and a personal package separately.
The [roadmap](../ledgr_roadmap.md#reusable-r-functions) commits to reuse.
The maintainer accepted one readable block, [charter revision 2](../../../dev/spikes/strategy_helpers/charter_v2.md)
and the [independent execution review](../../../dev/spikes/strategy_helpers/composition/review.md)
framing on 2026-12-21. This resolves the provisional framing notice in the
[closeout](../../../dev/spikes/strategy_helpers/composition/README.md).
The architecture, package policy and saved-study promise remain proposals.

The [response](rfc_strategy_helper_bundles_v0_2_3_response.md) challenged
the separate component record. [Stage 4](rfc_strategy_helper_bundles_v0_2_3_response_review.md)
confirmed that a list alone cannot freeze lexical lookup. The spike
(`19c05266`, installed Cut 51 `1ededc25`, Windows R 4.6.1) established more.

- Two callers shared a transition and its nested step limit. One caller
  also used a different local function of the same name. Private scope
  preserved both meanings. The [seven result tables](../../../dev/spikes/strategy_helpers/composition/evidence/comparisons.csv)
  agreed across forms and fresh recovery, including economic timestamps.
  [Serial and two-worker candidates](../../../dev/spikes/strategy_helpers/composition/evidence/sweeps.csv)
  agreed at matched seeds. The deliberate edit changed trades and both
  identities. With a name clash, two buys of two became four buys of one.
- Removing the private scope produced one buy of four and raised equity
  from 1,026 to 1,028. Recovery faithfully repeated the wrong trade.
  **Reject flat insertion.** Agreement after recovery cannot show that
  generated code preserved the author's meaning.
- This was a hard-coded pair on nine synthetic bars, purchases only. It
  establishes neither a general free-name analysis nor arbitrary graph
  composition. It did not price closure creation, exercise the estimator,
  test general defaults, promotion or walk-forward, or use a second host.

## 2. Author once, freeze at construction

Illustrative proposed interface. Only the researcher runs the script.

```r
source("research.R")
steps <- list(move_book = move_book, limit_step = limit_step)
buy <- function(ctx, params) move_book(ctx, params$goal)
trim <- function(ctx, params) move_book(ctx, 0)
ledgr_strategy_preflight(buy, helpers = steps)
study <- ledgr_experiment(snapshot, buy, helpers = steps,
                          opening = ledgr_opening(10000),
                          cost_model = ledgr_cost_zero())
```

Reuse `steps` with `trim`. Add the same optional named argument to both
entry points (`R/experiment.R:260-278`, `R/strategy-preflight.R:86-114`).
Omission and an empty list mean ordinary strategy admission. A new
constructor buys little if only construction can validate the caller.
Preflight reports reachable and unused names, tier, direct requirements
and all actionable conflicts. Give a missing path and remedy, for example
`buy -> move_book -> limit_step` and `add limit_step = limit_step`.
Preflight explains. Construction repeats the checks and freezes the result.

The [re-sourcing probe](../../../dev/spikes/strategy_helpers/response_evidence/resourcing.csv)
changed the old list's outer call from two to one while its listed leaf
still returned two. A list is a declaration. Before freezing, compare each
reachable free helper reference with its declaration in the original scope.
An absent binding may be supplied by explicit declaration. A conflicting
present definition, stale leaf or different provider refuses with the path.
Compare executable definitions and their resolved dependencies, never
addresses. An intentional local binding remains local. A fresh list after
re-sourcing builds Friday's experiment. Monday's existing experiment never
consults that list or script again.

## 3. Admissible code and composition

1. Require unique syntactic names and ordinary closures. Check structure
   for every entry. Follow reachable free references through all branches,
   nested functions and defaults, regardless of current parameters. Validate
   each reachable definition independently before composition. A stray
   `ctx` or `params` must not become bound by the caller. Ignore unused
   definitions for binding, disclosure in stored text, dependencies and
   identity. Do not copy undeclared private callees by discovery.
2. Start with acyclic declared graphs. Return the cycle path on refusal.
   R recursion may work, but graph traversal alone proves nothing about
   recovery or name capture, and the research examples do not require it.
   Permit a named function value only where its binding is established.
   Refuse unresolved dynamic lookup, hidden function containers, meaningful
   closure attributes, mutable state and ambient data in bundled code.
   Use arguments, `params` and declared strategy state. No serialized session.
3. Keep the [functional surface](../contracts.md#contract-strategy-supported-surface).
   Preserve schedules as a separate declaration (`R/experiment.R:332-349`).
   Do not attach bundles to opaque wrappers, indicators or policies.
   Keep the existing signal wrapper's own contract separate. Require
   qualified external package calls in bundles. Use package namespaces by
   reference, not as a source of helper closures or private package code.
4. Compose only the reachable graph in deterministic name order, independent
   of list order, paths and source locations. Preserve the binding of every
   free reference, including those in the caller, defaults and operators.
   Isolate helper dependencies from caller locals, other helpers' locals and
   generated names. If a legal meaning cannot be preserved, refuse before
   registration. Apply the same preflight to the final function. Recheck
   private context, forbidden calls, RNG and [causal access](../contracts.md#contract-strategy-reproducibility)
   throughout. Static checks cannot certify arbitrary dispatch or hostile R.
5. Freeze source and providers once. The [spike form](../../../dev/spikes/strategy_helpers/composition/compose.R)
   instantiates local closures on each invocation. This revises the first
   seed's blanket ban. Measure it under WS9. No per-pulse graph discovery,
   parsing, package resolution or source reads. One fold, identical target,
   state and timing rules. No lookahead or change in economics for identical
   inputs, code and execution seeds.

Prefer this over a second helper record and resolver. Reopen that choice
if realistic supported code cannot retain meaning, readable inspection or
acceptable measured cost. A separate issue requiring a schema bump is no
reason by itself to store each helper twice.

## 4. Two independent correctness obligations

Both defects occur without helpers. Require separate dispositions and
reviewed unbundled witnesses before freeze, whichever representation wins.

**[MASK-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1).** Check
actual providers before accepting Tier 1. The [extended probe](../../../dev/spikes/strategy_helpers/response_review_findings.md)
found an attached `lag` buying one locally and two after trusted recovery
under equal hashes. Qualification restored agreement. Name filtering
precedes binding checks (`R/strategy-preflight.R:281-298`). Recovery also
depends on globals discovery (`R/strategy-extract.R:267-280`).

- Respect lexical scope, order, local definitions, function versus value
  lookup, operators, defaults and genuine data fields. A string matching
  a symbol cannot erase a capture. `weights <- weights(params)` escapes
  globals discovery. Neither a name whitelist nor that report is sufficient.
- Before fetching or fingerprinting a user binding, reject active or
  unforced lazy bindings without triggering them. The [counters](../../../dev/spikes/strategy_helpers/response_evidence/bindings.csv)
  show preflight currently touches both. Distinguish ordinary package
  lazy loading. A binding that cannot safely be established must refuse.
- Reject ambiguous masks, including attached packages, with every affected
  name and qualification remedy. Never substitute the expected export.
  Keep verified locals, unmasked exports and explicit qualification working.
  Bind verified providers consistently for original execution, workers and
  recovery. Check later redefinition and attachment order. Repair the
  teaching example (`vignettes/strategy-authoring-tools.qmd:78,1040`).
- Retain ordinary Tier 2 immutable data with explicit capture identity,
  warning and recovery limits, including `gamma`, `pi` and names shared
  with strings. Keep unambiguous attached external calls Tier 2 outside
  bundles. Refuse external containers hiding functions and point to
  `helpers`. This intentionally tightens [current behavior](../../../dev/spikes/strategy_helpers/evidence/sweeps.csv).

**[SOURCE-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-source-1).**
[Distinct literals](../../../dev/spikes/strategy_helpers/response_evidence/literals.csv)
`1.0000000000000002` and `1` produced two shares and one with identical
text and hashes. Reuse returned two, recovery bought one. Default deparsing
loses information before hashing (`R/determinism.R:48-50,166-171`,
`R/strategy-provenance.R:59-79`). Require lossless executable source
including bodies and defaults and distinct keys for distinct literal
semantics. Preserve already faithful text where possible. If a function
cannot round-trip exactly, refuse it before registration, registry insertion
or candidate execution. Check the original, every included definition and
the generated result. Hash verification alone cannot recover lost values.

## 5. What travels and what may run

**Committed runs.** Store one readable function block for declared
helpers in existing provenance. Label generated source in capture metadata.
Show the actual readable code, hash, tier and requirements. No separate
helper lookup on read. [Default inspection](../contracts.md#contract-strategy-provenance)
never parses or evaluates source, reads a script or loads research packages.
Only explicit trust permits reconstruction after text and metadata checks
(`R/strategy-extract.R:180-193,225-249`). Validate the single function shape
before evaluation. A verified hash establishes neither safety nor authorship.
Return code, parameters and schedule separately. Do not silently fill
absent Tier 2 captures from the recipient's workspace. Unavailable captures
leave inspection available and prevent claims of executable recovery.

**Saved sweeps (P3).** The [sweep-only store](../../../dev/spikes/strategy_helpers/response_evidence/saved.csv)
had zero runs and exposed a hash without text (`R/sweep-persistence-schema.R:61-89`,
`R/sweep-persistence.R:593-599`). Prefer saving verified source and direct
requirements once per saved sweep from the evaluated strategy, inspectable
without promotion. Keep [candidate evidence](../contracts.md#contract-promotion-candidate-evidence)
compact. Do not duplicate source per row or invent a committed run.
Disclose before saving or sharing that literals and private code travel.
If declined, narrow the documentation to require a committed run to share
inspectable code. Neither option archives an R environment.

**Packages (P2).** A [private package edit](../../../dev/spikes/strategy_helpers/evidence/retry.csv)
changed purchases on retry under the same config. Core and adapter versions
do not establish strategy dependency parity (`R/strategy-provenance.R:104-118,167`).
Prefer exact loaded namespace versions for directly referenced external
packages in ordinary and composed strategies. Record sorted names, versions
and provider bindings at construction. Check trusted reconstruction and
each execution host before work, including workers. Refuse mismatches with
both versions before writes or restart deletion. New versions require a new
experiment. Same-version rebuilds and transitive dependencies remain the
researcher's responsibility. Never install on open.

- A request to execute must establish matching identity even for a completed
  ID. With dependencies absent use `ledgr_run_open()` for DONE or INCOMPLETE.
  Keep [opening](../contracts.md#contract-persistence-run-lifecycle), explanation
  and [equity repair](../contracts.md#contract-result-reconstruction) free of
  strategy code and research package dependencies.
- For a failed or running attempt with validated committed completion,
  publication needs no strategy execution (`inst/design/contracts.md:2097-2102`,
  `R/backtest-runner.R:461-488,605-620`). Preserve publication from the
  recorded identity without requiring a new package installation. Require
  the same source, config, calendar and terminal proofs. A conflicting
  invocation cannot publish. Do not turn open into a write. If the existing
  request cannot prove identity without live code, expose explicit
  publication recovery from the stored record. Absent terminal proof,
  apply full execution checks before replacing any attempt.

## 6. Identity, promotion and randomness

Keep source verification, execution identity and draw selection distinct.

- Verify the source hash against exactly the stored text at its recorded R
  version. Include effective code, resolved providers, direct requirements,
  admitted captures and binding rule in the strategy identity used for
  execution and function lookup. Keep schedule, settings, features and
  snapshot in their existing layers. Two live experiments must not replace
  each other's functions (`R/backtest-config.R:34-54`, `R/strategy-fn.R:4-14`).
  Changed reachable defaults or bodies must distinguish executions. Preserve
  run-level idempotence and reject conflicting same-ID requests before
  reuse or deletion (`R/run-registration.R:62-101`, `R/run-resume.R:1-25`).
- **Promotion audit, independently of composition.** A [changed capture](../../../dev/spikes/strategy_helpers/response_evidence/promotion.csv)
  changed promoted equity from 1,007 to 1,014 without warning. An edited
  body warned. Carry effective identity through in-memory and saved sweeps,
  reproduction keys, reopened selection and both sides of the [promotion
  audit](../contracts.md#contract-promotion-commit). A different valid
  experiment warns and records differences. Invalid code or unmet execution
  requirements refuse. Preserve snapshot admission and the candidate's actual
  seed (`R/sweep.R:624-650,824-846`, `R/promotion-context.R:7-10`).
- [Walk-forward](../../../dev/spikes/strategy_helpers/response_evidence/walk.csv)
  sessions differed while keys and seeds agreed for changed captures.
  Include effective identity in both train and test evidence keys and
  session verification. Today the unseeded key also feeds the draw
  (`R/walk-forward-identity.R:128-158`, `R/walk-forward-inspection.R:838-843`).
  Propose retaining the source-based strategy input for draw derivation,
  with the existing remaining seed inputs. An edited helper acts like
  edited strategy text. A capture or package-only change distinguishes
  evidence without gratuitously changing draws. Version the distinction
  explicitly. Preserve ordinary sweep seeds and test stochastic replay.
- Version every changed [identity](../contracts.md#contract-execution-identity)
  and stored format with its pins, including affected saved, compact,
  promotion and session records. Keep rule-5 snapshot content independent.
  Compare unchanged admitted strategies for economic parity and account
  for intentional identity or seed changes. Pre-CRAN, refuse old formats
  with classed conditions. No migrations, inferred defaults or dual readers.

## 7. What would justify shipping?

[WS11](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-helpers) should run the
transition and causal Schur estimator with two independent callers. Preserve
the clash and fresh-process comparisons. Add sales, defaults, shared leaves,
unused helpers, stale declarations, name collisions, malformed source,
forbidden access and mutation. Exercise two live versions, remove the script
and move a closed copy. Compare economic evidence, diagnostics and identity
on new IDs, serial and worker candidates, promotion and walk-forward.
Check genuine failed restart, publication recovery and incomplete prefixes.
Retain independent unbundled witnesses for Section 4 and the promotion audit.

WS9 measures construction, per-pulse allocation, worker transport and stored
bytes. WS12 teaches the trusted script, explicit list, private package and
disclosure limits. WS13 repeats the portable handoff on another host. No API
for folders, selected export, dependency installation or environment archives.

## 8. Questions before synthesis

1. **Composition.** Is the private-scope proposal sufficient for the intended
   research workflow? Which inputs must refuse or need evidence before a cut?
2. **Admission (P4).** Should ambiguous masks refuse even for familiar
   attached packages? Are the Tier 2 and wrapper boundaries defensible?
3. **Packages (P2).** Require direct versions as proposed or keep them
   advisory? What should an absent dependency mean for repeat requests and
   interrupted publication?
4. **Saved studies (P3).** Save readable source once per sweep or require a
   committed run for code sharing? Which disclosure is needed?
5. **Identity.** Should capture and package changes distinguish evidence while
   preserving draw inputs? What would break promotion or inspection?

The maintainer requested a second Type 2 response after the spike. It
precedes product decisions and a separate synthesis. Settle semantics in
this cycle. Leave physical layout, condition spelling and test placement
to a later cut.
