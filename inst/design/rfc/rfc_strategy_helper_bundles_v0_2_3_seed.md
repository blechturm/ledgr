# Which R functions ran this experiment?

Role: record, RFC stage 2 for WS11 U3 and R4 in v0.3.0 (retained v0.2.3 packet).
Status: draft seed v1 by Codex, 2026-12-21. Independent Type 2 response next.
Authority: design input only. No API, contract, format or ticket change.

## 1. One research workflow, two decisions

I keep a trading rule and its small rounding function in a local script.
Two strategies use them. I change the rounding rule next week. Can I still
show a colleague exactly which definitions produced Monday's trades, run
them with the script gone and distinguish the new experiment from the old?

[Reusable functions](../ledgr_roadmap.md#reusable-r-functions) are committed
to this release. I propose freezing explicitly named R functions when
authoring an experiment, then using those definitions everywhere it runs.
A personal package remains optional. A recipient can inspect a closed copy
without installing my research package or running my code.

[**MASK-1**](#mask-1) is a separate open correctness obligation in this
cycle. Ordinary strategies already have a way to get two different results
under one identity. Its resolution must survive any change to the proposal.

## 2. What the current package did

The [probe and rerun instructions](../../../dev/spikes/strategy_helpers/probe_findings.md)
cover installed Cut 51 (`1ededc25`), Windows R 4.6.1 and mirai 2.7.4.
Four demo series, 25 synthetic sessions, three decisions. A transition
toward five shares and a two-block Schur-complement allocation exercise
ordinary composition. The [research script](../../../dev/spikes/strategy_helpers/research.R)
also supplied two temporary packages. These are execution observations,
not a test of estimator quality, a bundle prototype or cross-host evidence.

- [Author](../../../dev/spikes/strategy_helpers/evidence/author.csv) and
  [controls](../../../dev/spikes/strategy_helpers/evidence/controls.csv).
  Nested inline code passed Tier 1. Changing its step limit changed the
  source and config hashes and purchases from 2/2/1 to 1/1/1. Sourced
  calls by name, a captured function and visible nested `<<-` were Tier 3.
  A global list of functions ran as Tier 2 locally and failed on workers.
- [Same package](../../../dev/spikes/strategy_helpers/evidence/same.csv).
  Both packaged strategies reproduced fills, equity and diagnostics after
  trusted recovery. [Without the package](../../../dev/spikes/strategy_helpers/evidence/absent.csv)
  inspection and completed package-run reuse worked. New runs failed at
  the first decision. A completed ID alone cannot demonstrate replay.
- [Changed package](../../../dev/spikes/strategy_helpers/evidence/changed.csv).
  A private edit in 0.1.1 changed purchases to 1/1/1 under the original
  hashes. The untouched estimator still matched. A genuine [failed retry](../../../dev/spikes/strategy_helpers/evidence/retry.csv)
  went from FAILED to DONE with the new behaviour under the same config.
  Preflight named the package for workers. Stored versions cover core and
  adapter packages (`R/strategy-provenance.R:104-118,167`). Today the
  [Tier 2 contract](../contracts.md#contract-strategy-reproducibility)
  assigns dependency parity to the researcher. Stronger enforcement below
  is a proposed change, separate from the Tier 1 defect.

<a id="mask-1"></a>
## 3. MASK-1. Tier 1 accepted a different function from the one it ran

**Open, v0.3.0, [WS11](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1).**
No bundle, dynamic lookup or package installation is needed to reproduce it.

```r
weights <- function(x) 2 * x$weights
strategy <- function(ctx, params) {
  q <- ctx$flat()
  q[1] <- weights(params)
  q
}
```

With `params$weights = 1`, the author bought two. A recipient inspected
two, repeated the completed ID and got two, then executed the trusted
recovered function under a fresh ID and bought one. Same source and config
hashes, no tier warning. [Two-worker sweeps](../../../dev/spikes/strategy_helpers/evidence/sweeps.csv)
also diverged from serial. Removing only the author's `weights` in the
[negative control](../../../dev/spikes/strategy_helpers/check.R) restored agreement.

Preflight drops recognised export names before examining their bindings
(`R/strategy-preflight.R:285-298,764-794`). The live call uses the original
closure (`R/strategy-provenance.R:25-30`). Trusted recovery binds the
export, here `stats::weights` (`R/strategy-extract.R:267-280`).
The function key captures free variables but misses this call target
(`R/strategy-fn.R:4-14`, `R/determinism.R:137-171`).

**Proposed disposition.** Check actual lexical resolution for free calls
and function references, including defaults and calls inside local functions.
Refuse an undeclared user function masking a recognised export as Tier 3,
naming the symbol, expected provider and remedy. Never substitute the
export silently. Respect local definitions, explicit qualification and
ordinary data fields. Distinguish R's function lookup from value lookup.
For admitted Tier 1 code, bind the verified exports once so a later
search-path or global edit cannot change the call. If the binding cannot
be established safely, refuse before execution.

**Independent exit.** Reproduce the original failure without helpers.
Require consistent public preflight and classed refusal before run,
sweep or walk-forward side effects. Keep positive controls for the
unmasked export, `stats::weights`, an inline local function and a field
named `weights`. Compare accepted controls in serial, on fresh workers and
in a fresh trusted rerun using a new ID. Check attachment order and a
post-admission redefinition. Carry this finding through synthesis to its
own reviewed evidence even if the bundle interface is reduced or deferred.

## 4. Proposed authoring boundary

Illustrative only. Keep the [functional signature](../contracts.md#contract-strategy-supported-surface)
and existing schedule and parameter surfaces.

```r
source("research.R")                 # trusted local author action
steps <- ledgr_helpers(move_book = move_book, limit_step = limit_step)
buy <- function(ctx, params) move_book(ctx, params$goal)
trim <- function(ctx, params) move_book(ctx, 0)
study <- ledgr_experiment(snapshot, buy, helpers = steps,
                          opening = ledgr_opening(10000),
                          cost_model = ledgr_cost_zero())
```

Use the same `steps` with `trim`. Give `ledgr_strategy_preflight()` the
same optional `helpers` input. Show the failing chain, for example
`buy -> move_book -> limit_step`, and the declared package requirements.
A helper is an ordinary R function. Settings belong in `params`, persistent
state in ledgr's declared state. No file argument, automatic sourcing,
strategy wrapper requirement or public dependency registry.

Freeze the named definitions at bundle construction. At experiment
construction freeze the strategy and resolve its reachable definitions.
Re-sourcing changes only a newly constructed bundle. A missing helper
should identify the declaration needed. Discovering and copying everything
in the author's environment would also pick up accidental dependencies
and make it hard to tell which private code leaves the machine.

## 5. Which functions may run?

- Require unique, explicit, syntactic names and ordinary R closures.
  Validate every declared definition, including default arguments.
  Resolve local formals and definitions first. A declared name explicitly
  selects that frozen definition, even when an export shares its name.
  Detect conflicting lexical bindings at capture and name both functions
  in the refusal. Use `pkg::fn` to select the export. An undeclared free
  helper, ambiguous binding or unsupported dependency fails with its path.
- Follow calls and named function values recursively. Start with acyclic
  helper dependencies. Reject cycles with their path. Record only the
  reachable subset for a given strategy, including all branches, regardless
  of parameters. Show that subset before storage. Unused valid definitions
  in a shared bundle should neither travel nor change that strategy's hash.
- For bundled code require all external data through arguments. Reject
  captured data, mutable environments, global assignment, private context
  access and dynamic ways to fetch code that cannot be resolved up front.
  Apply the existing forbidden-call, [RNG and causal access rules](../contracts.md#contract-strategy-reproducibility)
  throughout. A self-contained bound graph qualifies for Tier 1. Propagate
  the most restrictive tier and worker requirements across it. A list containing
  functions is no substitute for declaration. Existing ordinary Tier 2
  captures outside bundles need an explicit scope decision in Section 9.
- Construct a shared environment for the admitted definitions and exports
  with no lookup into the author's workspace. Lock its bindings. Preserve
  local R evaluation inside each call. Use the same preparation for the
  original run, a worker and trusted recovery. Prepare before the fold,
  never per pulse. Keep one fold and its public context, timing, target
  validation, typed state and no-lookahead rules. No hidden file reads
  to obtain history. Static checking cannot certify arbitrary R dispatch,
  third-party code or malicious code. This is no sandbox.
- Limit the new argument to functional experiment strategies. Existing
  signal wrappers have special preflight handling (`R/strategy-preflight.R:93-114`).
  Refuse attaching a bundle to an opaque wrapper until its inner code
  can meet the same checks. Keep indicator, metric and policy APIs outside
  this change. Preserve ordinary supported strategies without helpers.

## 6. What travels, and what needs trust?

**Proposed record.** Keep the top-level source text and its own hash.
Alongside it in run provenance, store versioned, name-ordered helper
definitions with formals and bodies, their source hashes, resolved binding
names and providers, and direct package requirements. Bind the complete
record to the execution config. Represent an empty set explicitly.
Exclude source paths, comments, workspace objects and serialized sessions.
Preserve executable definitions. Reformatting the script should be harmless.
Retain one record per committed run. Keep candidate rows compact, with
identity only. A saved sweep alone would still require the corresponding
experiment to execute a candidate. Challenge this limit against the
[portable file promise](../ledgr_roadmap.md#portable-experiments).

**Inspect.** Extend [`ledgr_run_strategy()`](../contracts.md#contract-strategy-provenance)
with named helper texts, requirements and verification results. Check
stored text and record consistency as data. Missing, duplicate, unexpected
or inconsistent components refuse extraction before any evaluation. Default
inspection must not parse, evaluate, load research packages or consult a
script. No code or research package required for ordinary result reads,
explanations or [equity repair](../contracts.md#contract-result-reconstruction).
A valid snapshot seal authenticates neither research code nor the ledger.

**Recover.** Only explicit `trust = TRUE` may reconstruct the functions.
Verify the record first, validate the permitted function shapes and
dependencies, then rebuild the same bindings. Return a strategy usable
with its frozen helpers, recovered parameters and schedule. A missing
dependency must leave source inspection available. Source recovery alone
does not reconstruct all experiment settings. Teach the difference between
recovering code, reading an old result and executing a new run.

**Personal packages.** Require qualified external calls inside bundles.
Keep Tier 2 for external packages. Record direct external package names
and exact versions for ordinary and bundled calls. Refuse missing or
changed requirements on trusted recovery and before execution or restart,
including on workers. A new experiment may deliberately bind a new version.
I would require a resolvable identity even on a completed-ID execution
request. With dependencies absent, use `ledgr_run_open()` to read the
result. This tightens today's reuse behaviour. Never install on open.
Identical version labels cannot distinguish local edits or pin transitive
dependencies. Teach preserving package source and the environment. The
alternative is warning-only version reporting under today's Tier 2 terms,
which permits the observed retry. This is a product choice.

## 7. Identity and execution consequences

Keep `strategy_source_hash` verifiable against the stored function text
(`R/strategy-provenance.R:59-79`, `R/strategy-extract.R:180-193`).
Use one effective strategy identity for execution. Include the current
strategy fingerprint inputs, reachable names and canonical definitions,
resolved providers, applicable package versions and the binding rule.
Keep settings, schedule and snapshot identities in their existing layers.
Declaration order, machine, path and worker count must not affect identity.

- Use the effective identity in registration, runtime function lookup and
  [config identity](../contracts.md#contract-execution-identity).
  A changed nested default or body must distinguish even two experiments
  alive in the same process. A keyed registry must never replace one
  experiment's implementation with another's (`R/strategy-fn.R:4-14`).
- Require agreement on same-ID requests before reuse or replacement.
  Keep [terminal and incomplete evidence](../contracts.md#contract-persistence-run-lifecycle)
  intact. Check a failed restart before the deletion boundary in
  `R/run-resume.R:1-25`. Distinguish opening a historical run from
  requesting execution with newly resolved dependencies.
- Replace source-only comparisons across sweeps, saved and reopened
  candidates, reproduction keys, promotion and walk-forward inspection
  (`R/sweep.R:323-325,625-646`, `R/sweep-persistence.R:593-599`,
  `R/promotion-context.R:7-10`, `R/walk-forward-inspection.R:838-843`).
  Preserve [promotion's warning and audit](../contracts.md#contract-promotion-commit)
  for a different valid experiment. Invalid code or unmet requirements
  still refuse execution. A promotion is a committed `ledgr_run()`.
- A walk-forward candidate key feeds its derived seed
  (`R/walk-forward-identity.R:128-158`). Preserve the existing strategy
  hash input for unchanged self-contained strategies with no new
  dependencies. Use a distinct versioned encoding for richer identities.
  Check train and test keys, session and experiment hashes, execution
  seeds and promoted results. Report deliberate seed changes separately.
  Preserve bit-identical economics for unchanged code, inputs and seeds.
- Expect a new store format and execution identity rule. Inventory saved
  sweeps, compact provenance, reproduction keys and session markers
  (`R/experiment-store-schema.R:1-4`, `R/config-hash.R:66-70`).
  Bump each changed format and its pins. Older stores refuse with a
  classed condition. No migrations, inferred empty bundles or dual readers.
  Keep snapshot rule 5 independent. Rebuild the private lake once at freeze.

## 8. Evidence still needed

The [WS11 exercise](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-helpers)
owes two real strategy callers, the nested transition and the causal
estimator. Change one leaf, remove the script, move the closed file and
inspect with research dependencies absent. Exercise the original and a
new experiment side by side. Compare actual orders, fills, cash, equity,
diagnostics and recorded identity on fresh executions and separate workers.
Include a real failed retry, an incomplete result, saved selection,
promotion and walk-forward. Check malformed source, forbidden nested access,
mutable state and dependency drift before writes. Keep MASK-1 independent.

Repeat the [Cut 51 handoff](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability)
before freeze. WS12 teaches inline, sourced and personal-package workflows,
including disclosure of code when copying the file. WS13 verifies the
handoff on another machine. Measure storage and worker overhead on the
existing performance route. The probe did not exercise a proposed resolver.

If review leaves feasibility in doubt, a bounded spike could ask whether
actual free bindings can be checked and reproduced across fresh processes
without forcing user promises or active bindings. This seed charters none.

## 9. Questions for this cycle

1. **MASK-1.** Which bindings can preflight establish safely, including
   masked exports, defaults and function values? Where should it refuse?
2. **Authoring.** Is explicit declaration of every helper worth the extra
   names over discovering callees from declared roots? How should shared
   bundles handle unused definitions and collisions?
3. **Scope.** Where should existing Tier 2 captures, function containers,
   attached-package calls, recursion and dynamic dispatch remain supported?
4. **Packages.** Should exact direct versions become execution requirements
   for all strategies or remain advisory? What should completed-ID reuse
   require when a package is absent? Resolve this before selecting a format.
5. **Record and identity.** Is a run-level source record sufficient for
   saved studies? Which identities and seeds should change, and can the
   existing execution and inspection paths agree without a second resolver?

The synthesis should settle these semantics before a cut. Column layout,
condition wording and fixture placement can follow at ticket cut. Environment
archiving, automatic dependency installation and distributing package source
are outside this proposal. No later RFC or ticket is opened by this seed.
