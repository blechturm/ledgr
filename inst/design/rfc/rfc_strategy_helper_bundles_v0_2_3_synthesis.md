# Which R functions ran this experiment? Synthesis

Role: record, RFC stage 7 for WS11 U3 and R4, v0.3.0 in the retained v0.2.3 packet.
Status: draft
Authority: provisional pending maintainer acceptance of the framing and synthesis. Acceptance alone changes no shipped behaviour (contracts describe the package as built).
Authorship: Claude Opus 5.5 (`claude-opus-5-5`), fresh CLI session, 2026-12-21. Codex drafted the brief at the maintainer's request ([briefs](../rfc_cycle.md#briefs)). This is a read-only review of `release/v0.3.0` at `19c05266` plus local untracked records. I executed nothing.

**Stages and deviations.** The cycle ran stages 2–6 ([seed](rfc_strategy_helper_bundles_v0_2_3_seed.md), [response](rfc_strategy_helper_bundles_v0_2_3_response.md), [review](rfc_strategy_helper_bundles_v0_2_3_response_review.md), [seed v2](rfc_strategy_helper_bundles_v0_2_3_seed_v2.md), [maintainer decisions](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md)). A [composition spike](../../../dev/spikes/strategy_helpers/composition/README.md) sat between stages 4 and 5, and an [additional response](rfc_strategy_helper_bundles_v0_2_3_response_v2.md) came after seed v2.

Two deviations. That response saw only a summary. This author shares a model with the first response and the charter author. Rotation holds against seed v2 (Codex), but independence from the first response is partial. Stage 8 should come from a session that wrote none of these.

Labels: **[Code]** is source I read. **[Evidence]** is a recorded probe or spike output. **[Inference]** is my reasoning, not executed. **[Decision]** binds on acceptance. Stage 6 decisions D1–D6 govern where earlier proposals differ.

## 0. Disposition

Adopt explicitly declared helpers, composed into one readable strategy function at experiment construction. That function runs through the existing execution, provenance and trusted-recovery paths. There is no second resolver and no separate helper store.

Before that, repair three defects that exist without helpers:
- wrong function and value providers (MASK-1);
- lossy numeric source (SOURCE-1);
- implicit captured data (D2).

Add exact direct package versions to execution identity. Store source once per saved sweep. Let interrupted publication finish from stored evidence without research packages. Derive walk-forward draws from candidate coordinates instead of source text.

The composition shape chosen here differs from the spike's (S8), and its evidence is still due.

## 1. Code, evidence and pending design

- **[Code] Current preflight drops names before checking bindings.**
  - Names matching a recognised export are dropped before their binding is checked (`R/strategy-preflight.R:281-298`).
  - Operators are dropped by name (`:687-695`). String literals hide captures (`:292`).
  - Reading a binding can trigger an active or delayed one (`:803`, `:851`; `R/determinism.R:151-161`).
  - Signal wrappers skip analysis (`R/strategy-preflight.R:93-112`).
  - Recovery binds exports by `codetools::findGlobals()` (`R/strategy-extract.R:267-281`).
  - The live run calls the supplied closure (`R/strategy-provenance.R:25-31`).
- **[Code] Source and identity.**
  - Source is default `deparse()` (`R/determinism.R:48-50`).
  - The registry key is a body, formals and captures fingerprint (`R/strategy-fn.R:4-15`).
  - Dependency versions cover only core and adapter packages (`R/strategy-provenance.R:104-119`).
  - Saved sweeps store no source (`R/sweep-persistence-schema.R:61-89`).
  - Walk-forward seeds hash a candidate key that contains the source hash (`R/walk-forward-identity.R:91-113,128-158`).
- **[Code] Terminal publication recovery.** It is reachable only through `ledgr_run()` with a live experiment (`R/backtest-runner.R:461-488,605-620`). That experiment's config must match (`R/run-registration.R:81-84`) and its strategy must pass preflight (`R/backtest-config.R:38-42`).
- **[Evidence] Probes on Cut 51, one Windows host** ([probe](../../../dev/spikes/strategy_helpers/probe_findings.md), [stage 4](../../../dev/spikes/strategy_helpers/response_review_findings.md)):
  - Masked `weights` and attached `lag` diverged after recovery and on workers under equal hashes. So did a nested default and a masked operator.
  - Same-name assignments, captured `gamma` and string-hidden captures failed on recovery (`response_evidence/recovery.csv:2-17`).
  - `1.0000000000000002` and `1` shared text and hashes (`literals.csv:2`).
  - Preflight read active and delayed bindings (`bindings.csv:2-3`).
  - A captured threshold, Tier 2 today, is refused on recovery (`recovery.csv:12`).
  - A changed capture changed promoted equity without warning (`promotion.csv:3`).
  - A private package edit changed a retry under one config (`evidence/retry.csv`).
- **[Evidence] Composition spike.** It was green for one hard-coded pair on nine bars, purchases only. An independent review reproduced it ([review](../../../dev/spikes/strategy_helpers/composition/review.md)). Flat insertion changed trades. This is feasibility for that pair, not a general composer.
- **Pending design.** Everything in Section 2. No binding analyser, composer, rebinding, version check or seed rule has run.

## 2. Decisions

**S1. Three repairs are independent of helpers.**
- S2–S5 apply to every functional strategy, with or without helpers.
- Each keeps its own unbundled witness and independent evidence before freeze ([MASK-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1), [SOURCE-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-source-1)).
- S10 and S12–S15 also apply to ordinary strategies.
- Composition (S6–S9) reuses the S2 analysis and the S5 round trip. That is a design dependency, not a cut sequence, which stays with `tickets.yml`.
- If helpers slip, everything else still ships.

**S2. Admission checks actual bindings, not names (MASK-1).**
1. Analyse the root, every nested function and every formal default. Treat call position with R's function lookup and value position with value lookup. This includes syntax names and operators (`if`, `[`, `+`, `%in%`), which R also looks up.
2. A name is local only when that is certain:
   - in call position, a formal or an unconditional `name <- function(...)` before first use;
   - in value position, a formal or an assignment before first use.

   An uncertain case refuses with a rename or qualify remedy. Examples are `weights <- weights(params)`, a conditional definition, or a non-function local later called.
3. For each free name, walk the enclosing frames without reading values. Check active and lazy flags on the frame holding the binding first. Refuse user active bindings and unforced promises outside package namespaces without triggering them. Package lazy-load bindings are allowed.
4. Admit a binding only if it is identical to the provider the shared rule binds: ledgr exports, then base and recommended packages in search order (`R/strategy-preflight.R:777-790`).
   - A user or attached-package binding that differs refuses.
   - The refusal lists every affected name, both providers and the qualified remedy (`base::setdiff`, `dplyr::lag`).
   - Never substitute the export. Attaching a conflicting package without using the name is no refusal.
5. A binding to a user function, direct or captured, is an undeclared helper. It is Tier 3 without helpers and handled by S7 with them.
6. A value binding to user data falls under S4. A rule-provider value (`pi`, `letters`) is allowed only if it is the package's own binding.
7. All of this precedes reading any user value, fingerprinting and registration.

**S3. One binding construction everywhere.**
- After admission, build the executable closure once, exactly as trusted recovery does. Its environment holds the admitted rule providers over `baseenv()`. Recovery generalises from `findGlobals()` to the S2 symbol set (`R/strategy-extract.R:272-280`).
- The experiment holds this closure. Runs, sweep workers, promotion and walk-forward use it, and recovery rebuilds it from text.
- Later global edits, redefinitions and attachment order cannot change an admitted experiment.
- For admitted unchanged strategies, source text, strategy key and `config_hash` stay byte-identical. That is an exit test.

**S4. Refuse implicit user data in every functional strategy (D2).**
- Tier 2 loses "resolved immutable non-function closure objects" ([reproducibility](../contracts.md#contract-strategy-reproducibility)).
- Any outside value binding refuses: factory-captured scalars, tables, environments and lists holding functions. The refusal names the symbol and offers a remedy:
  - `params` for settings;
  - snapshot inputs or features for time-dependent data;
  - helpers or packages for logic.
- Literals, local calculations, qualified package calls, declared strategy state, ambient-RNG Tier 2 and ledgr-managed wrapper settings stay.
- `ledgr_signal_strategy()` no longer skips analysis. Its inner function passes S2–S5. Helpers do not attach to wrappers in v0.3.0.
- **Unqualified calls into packages outside the R distribution refuse**, with the `pkg::fn` remedy. Today recovery binds only rule providers, so such runs cannot execute after recovery. Workers need an attach list (`R/strategy-preflight.R:213-216,356-367`) that would be a second binding rule.
- Remove the attach path and `attached_package_dependencies`. No compatibility field.
- Disclose that explicit arguments are visible but not proven causal.

**S5. Executable source must round-trip exactly (SOURCE-1).**
- Keep the current deparse as the one text form.
- Before registration, registry insertion or candidate execution, parse the text back. Require identical formals and body: types, NA kinds, integer versus double, attributes and adjacent doubles. Check the root, every included helper and the composed result. The spike's prerequisite used this comparison (`composition/inputs.R:58-60`).
- Otherwise refuse, naming the definition. The remedy is an exactly representable expression or `params`.
- Comments are not executable source. Default `deparse()` ignores source references, so comment-only edits leave text and identity unchanged.

**S6. Interface: an explicit named list (D1).**
- `helpers = list(name = fn, ...)` goes on `ledgr_experiment()` and `ledgr_strategy_preflight()` only (`R/experiment.R:260-277`, `R/strategy-preflight.R:86`).
- Omitting it or passing an empty list means ordinary admission.
- No constructor class, file argument, sourcing or workspace discovery.
- Names are unique and syntactic. Values are ordinary closures without meaningful attributes.
- Preflight reports reachable and unused names, tier and direct packages. It reports every missing, stale or conflicting binding at once, with its path, and prints a corrected `list(...)` call.
- Construction repeats every check and freezes the result. Preflight output is advisory.
- Functional strategies only: not wrappers, indicators or policies.

**S7. What a declared graph may contain.**
- **Reachability.** Follow references from the root through call and value positions, all branches and defaults, regardless of parameters. Only reachable definitions are composed, disclosed or hashed. Unused entries affect nothing.
- **Admission alone.** Each reachable definition passes S2–S5 alone, in its own environment. Its free names may only be declared helpers, rule providers or qualified calls. A free `ctx` or `params` refuses.
- **Freshness.** Where a definition's own scope binds a declared name, that binding must be the same executable definition: formals, body and resolved dependencies, recursively, never by address. An absent binding is supplied by the declaration. A different present one refuses as stale with "rebuild the list" (`resourcing.csv:2`). Constructed experiments never consult the list again.
- **Refused:**
  - cycles, including self-recursion through a declared name, reported with their path (local recursive functions inside one definition stay as today);
  - package-namespace closures (call them as `pkg::fn`), so private package code never travels;
  - captured data, mutable state, `<<-`, and dynamic lookup whose target cannot be established statically.

**S8. Composition shape.** Use one stored function in which each reachable helper appears once, in radix name order, and the root runs in its own frame:

```r
function(ctx, params) {
  limit_step <- function(gap) min(2, max(-2, gap))
  move_book <- function(ctx, goal) { ... }
  (function(ctx, params) { ...root body... })(ctx, params)
}
```

- No root local can intercept a helper's lookups. Helpers see each other as they did in the script.
- The outer frame binds only `ctx`, `params` and helper names, all of which S7 polices. There are no generated identifiers.
- Identical inputs generate identical text. The result passes S2–S5 again as a whole.
- Capture metadata labels generated source. Closures are created per call (S16 measures this).
- **[Inference] Correction to the spike shape.** The spike inserted a per-dependency factory inside the caller body (`composition/compose.R:4-11`), so its helpers are enclosed by the caller frame. It preserved the `limit_step` clash only because the factory bound that name. A caller local named after an export the helper uses, such as `min`, would be found first. A shared leaf would also be copied once per parent.
- Flat insertion stays rejected on evidence.

**S9. Inspection and trusted reconstruction.**
- Committed runs keep composed text, hash and capture method in existing provenance.
- `ledgr_run_strategy(trust = FALSE)` adds the direct versions read from config. It never parses, evaluates, reads a script or loads research packages ([provenance](../contracts.md#contract-strategy-provenance), `R/strategy-extract.R:180-216`).
- Print escapes terminal control characters. Returned values are unmodified.
- `trust = TRUE` order: verify the hash, check versions (S10), parse, validate a single function shape, then apply S3.
- Code, parameters and schedule are returned separately. Recovering source does not reconstruct experiment settings, and a verified hash never implies safety.

**S10. Exact direct research package versions (D4).**
- "Direct" means packages named in qualified calls of the admitted function, other than ledgr, base and recommended packages.
- At construction, load each namespace and record sorted names and loaded versions in a config field that is absent when empty. This follows the quantity-step precedent ([identity](../contracts.md#contract-execution-identity)), so versions enter `config_hash` but not walk-forward draws (S14).
- A missing package refuses construction.
- Versions are checked before:
  - trusted reconstruction;
  - each worker's first candidate (the sweep fails, not individual candidate rows);
  - a nonterminal restart (the identity check at `R/run-registration.R:81-84` precedes deletion at `R/backtest-runner.R:505-517`);
  - a DONE or INCOMPLETE repeat.
- A mismatch names the package and both versions, and points to `ledgr_run_open()` and S12.
- Disclose what is not covered: same-version rebuilds ([H124](../horizon.md#h124)), transitive dependencies, R and numeric libraries, and recommended-package updates.

**S11. Saved sweeps carry source (D5).**
- The parent row stores source text, hash, capture method, tier and direct versions once. Candidate rows are unchanged.
- A reopened sweep shows text without parsing. Promotion from a saved file reconstructs through S9's trust path.
- Documentation and print disclose that source and literals travel with the file. There is no runtime warning.

**S12. Finishing publication is not execution (D6).**
- `ledgr_state_reconstruct(run_id, con)` also finishes a FAILED or RUNNING run that has valid committed terminal completion evidence ([reconstruction](../contracts.md#contract-result-reconstruction)):
  - one owned transaction and fresh source proof;
  - stored config identity, calendar and completion checks;
  - equity rebuild, then finalisation;
  - idempotent, with no strategy code and no research packages.
- `ledgr_run()` keeps its terminal branch for a matching full request. A request without terminal proof gets full admission. `ledgr_run_open()` stays non-mutating.

| Operation | Entry point | Direct packages |
| --- | --- | --- |
| Execute, repeat a completed ID, restart without terminal proof | `ledgr_run()`, `ledgr_sweep()`, walk-forward | Required, exact |
| Finish publication from terminal evidence | `ledgr_state_reconstruct()` | Not needed |
| Reopen, explain, inspect text | `ledgr_run_open()`, readers, `trust = FALSE` | Not needed |
| Reconstruct code | `trust = TRUE` | Required, exact |

**S13. Execution identity and audits (D3 first part).**
- Effective identity is the executable text and its hash, the strategy key, direct versions and the binding rule.
  - S4 leaves no captures, and S3 makes providers a function of text and rule. So versions are the only new identity input.
  - The registry key is unchanged. Masked targets and captures can no longer collide.
- Bind versions by name, absent when empty, in:
  - sweep provenance and reproduction keys (`R/sweep.R:645-650`);
  - the walk-forward candidate payload (`R/walk-forward-identity.R:33-63`);
  - promotion identities (`R/promotion-context.R:7-26`);
  - walk-forward config verification (`R/walk-forward-inspection.R:838-844`).
- Promoting a different valid experiment still warns and records the difference ([promotion](../contracts.md#contract-promotion-commit)). Invalid code or unmet versions refuse.
- Inside one walk-forward session, a test run whose strategy identity differs from the session refuses as an integrity failure.
- The capture case behind the promotion finding now refuses at admission.

**S14. Walk-forward draws (D3).**
- New `ledgr_walk_forward_seed_v2` derives from master seed, fold number, train or test role, and the candidate's canonical strategy and feature parameter values.
- It excludes source text, versions, metric, cost, risk, schedule and quantity-step identity, and the evidence key.
- `candidate_key` keeps the strategy and the actual seed as evidence.
- Single-run, ordinary sweep (`R/sweep.R:1287-1293`), pulse-seed, unseeded and promotion seed rules are unchanged.
- Seeded walk-forward economics change once, recorded in `seed_contract` (`inst/design/contracts.md:2576-2583`). Equal seeds are neither aligned draws nor independent replications ([H122](../horizon.md#h122), [H123](../horizon.md#h123)).

**S15. Formats, versions and parity.**
- Bump the experiment store format and its fingerprint pins, the saved-sweep schema, candidate reproduction key v3, walk-forward candidate schema and provenance, and promotion context v4.
- Identity rule 7 stays: the version field is absent when there are none.
- Older stores refuse with a classed condition. No migrations, inferred empty lists or dual readers.
- Rule-5 snapshot content stays independent. Rebuild the lake once after freeze together with the portability bumps.
- **Parity.** Admitted unchanged strategies with unchanged seeds keep byte-identical economics in runs, sweeps at any worker count, and promotion. Package-free ones also keep source, key and `config_hash`.
- **Intended changes.** New refusals, `config_hash` for package-dependent strategies, and seeded walk-forward draws.

**S16. Evidence before freeze.** No numeric refusal-rate gate.
- **MASK-1, unbundled:**
  - every row of `recovery.csv`, plus active and lazy bindings with zero reads;
  - positive controls (unmasked export, `stats::weights`, inline local function, data field named `weights`);
  - serial runs, fresh workers and fresh trusted execution under new IDs;
  - attachment order and redefinition after admission;
  - whether feature and indicator fingerprints share the classifier.
- **SOURCE-1:** the literal pair, integer versus double, NA kinds and attributes.
- **S8 shape** with the transition and the causal Schur estimator in two callers:
  - the clash, edit and flat-insertion fault, a root local shadowing `min`, a diamond, a helper used as a default and as a value, a base-named helper, and a stale list;
  - sales, promotion, walk-forward, workers, and a moved closed copy with the script removed.
- **Versions:** mismatch at construction, on a worker, at restart, on repeat and at trust; publication finished without packages.
- **Corpus:** preflight over vignettes, tests and the research exercise. Classify each new refusal as a true hazard (with remedy), a defect or a documented limit, for maintainer disposition.
- **WS9** measures construction, per-call closures, transport and bytes. A material regression returns to the maintainer.
- **WS12** teaches. **WS13** repeats the [handoff](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability).

## 3. Consequential rejections

- **A separate helper record and resolver** (seed v1 Sections 6–7). It needs a second binding path and new comparisons at several sites. Reopen only if S8 cannot preserve meaning.
- **Flat insertion.** It changed trades on evidence.
- **The spike's factory shape as product.** Export shadowing [Inference] and duplicated leaves (S8).
- **Workspace discovery.** It hides what code leaves the machine.
- **A `ledgr_helpers()` constructor.** Only construction can validate a caller, and WS11b is reducing exports.
- **Package closures as helpers** (response F8). Private callees break, and package code would duplicate.
- **Recursion** (response F5). No use case and no recovery evidence.
- **Tier 2 captures, or a small-atomic exception** (seed v2 Section 4, response v2 F6). Rejected by D2: no size or type limit separates a setting from a full-sample estimate.
- **Substituting the export, or warning only.** ledgr cannot tell harmless `setdiff` from wrong `lag`.
- **Refusing merely for attaching a package.** Only names actually used matter (response v2 F7).
- **Keeping unqualified attached calls Tier 2** (seed v2 Section 4). A second binding rule, and not executable after recovery.
- **A high-precision second source form.** It changes faithful text and hashes and adds a platform-dependent parse.
- **Source-based walk-forward draws.** Rejected by D3.
- **Advisory versions.** The retry evidence rules them out.
- **A blanket development-package ban or content fingerprints.** Rejected by D4; see H124.
- **Requiring a committed run to share code.** Rejected by D5.
- **A new finish export, or a writing `ledgr_run_open()`.** Export pressure, and the open contract forbids mutation.
- **A refusal-rate release gate.** The roadmap excludes adoption targets; S16 uses corpus classification instead.

## 4. Costs

- **Authors lose captured settings, factory-built strategies and unqualified external calls.**
  - [Reproducibility](../../../vignettes/reproducibility.qmd) teaches captured Tier 2 values (lines 277-346).
  - The authoring article attaches dplyr and uses `setdiff` (`vignettes/strategy-authoring-tools.qmd:78,1040`).
  - Seven Tier 2 or external-object assertions in two test files change. WS12 rewrites the teaching.
- **More refusals.** With dplyr attached: `lag`, `filter`, `setdiff`, `intersect`, `union`. Non-standard-evaluation column names that collide with user bindings. Precise literals.
- **Package-dependent repeats need exact versions.** Recipients without them can only read or finish publication.
- **Other costs:**
  - closures are created per call;
  - seeded walk-forward results change once;
  - several format bumps and one lake rebuild;
  - `ledgr_state_reconstruct()` gains a status transition.

## 5. Residual uncertainty

- No analyser, composer or rebinding has run. S2's certainty rules over real code are inferred. `findGlobals()` alone is insufficient on evidence. The rlang flags answer detection only.
- S8 is unexecuted. Its isolation argument is R scoping reasoning.
- **Unchecked possible sibling defect.** I did not verify that `params` canonical JSON preserves doubles exactly. If it does not, that would be a sibling of SOURCE-1, and S5's `params` remedy would need checking.
- Parsing deparsed doubles on another host is untested. Source hashes stay R-version-sensitive ([provenance](../contracts.md#contract-strategy-provenance)).
- Recommended-package drift is unrecorded. The feature and indicator capture path is unexamined.
- Signal-wrapper source still shows wrapper text, not the inner function. WS11b decides whether the wrapper survives.
- "Candidate parameter coordinates" in D3 is read here as strategy plus feature parameters. Confirm at acceptance.
- The evidence covers one Windows host, small synthetic data and purchases only. The second response saw a summary only.

## 6. Open questions promoted to the spec cut

Each default stands unless the cut records a reason to change it.

1. **Spellings.** Capture method `composed_helpers`. Config field `strategy.dependencies`. Reuse `ledgr_strategy_tier3` and `ledgr_run_hash_mismatch`, plus one class for a version mismatch.
2. **Certain-local rule (S2.2).** Formals plus unconditional top-level definitions before first use. Anything else refuses.
3. **Dynamic lookup sites.** Refuse character `FUN` arguments to the base apply family, `match.fun()`, and `Map`/`Reduce`/`Filter` with strings.
4. **Saved-sweep source access.** A reopened-sweep attribute and print. No new export.
5. **RUNNING finish under S12.** Same staleness and lock semantics as today's terminal branch.
6. **Workstreams.** `tickets.yml` decides. S2–S5, S8, S12 and S14 change public semantics and take Type 2 first.

## 7. Future obligations recorded

None. v0.3.0 owns every binding item above. On acceptance, update [decisions.md](../decisions.md) and the [pipeline](README.md#strategy-helper-bundles).

Possible later horizon entries, non-binding: declared data artifacts as a relaxation of D2, recursive helpers, package-closure helpers, and recording recommended-package versions. H122–H124 already hold draws, repeated seeds and same-version detection.

## 8. Contract rule groups affected on implementation

| Rule group | Change |
| --- | --- |
| [Reproducibility and preflight](../contracts.md#contract-strategy-reproducibility) | S2, S4, S5. Tier 2 narrowed. Dependency declaration is S6–S7. |
| [Strategy preflight](../contracts.md#contract-execution-preflight) | Helpers argument; refusals before side effects. |
| [Provenance and recovery](../contracts.md#contract-strategy-provenance) | S9, S10 display, S11. |
| [Execution identity](../contracts.md#contract-execution-identity) | S10, S13, S14 version bindings. |
| [Candidate evidence](../contracts.md#contract-promotion-candidate-evidence), [promotion](../contracts.md#contract-promotion-commit) | S11, S13. |
| Telemetry and recovery, [run lifecycle](../contracts.md#contract-persistence-run-lifecycle), [reconstruction](../contracts.md#contract-result-reconstruction) | S10 repeat checks, S12. |
| Reproducibility RNG rules (`inst/design/contracts.md:2576-2583`) | S14 seed contract v2. |
