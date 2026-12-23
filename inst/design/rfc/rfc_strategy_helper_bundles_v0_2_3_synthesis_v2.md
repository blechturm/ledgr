# Which R functions ran this experiment? Synthesis, revision 2

Role: record, RFC stage 7 revision for WS11 U3 and R4, v0.3.0 in the retained v0.2.3 packet.
Status: accepted 2026-12-22
Authority: pending v0.3.0 implementation. The [contracts](../contracts.md) still describe the package as built. **Partly superseded 2026-12-22.** See the [strategy reproducibility map](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map).
Authorship: Claude Opus 5.5 (`claude-opus-5-5`), fresh CLI session. Codex drafted the brief at the maintainer's request ([briefs](../rfc_cycle.md#briefs)). Read-only review of `release/v0.3.0` at `19c05266` plus local untracked RFC records. I executed nothing.

**Revision note, 2026-12-21.** This replaces the [revision 1 draft](rfc_strategy_helper_bundles_v0_2_3_synthesis.md), which stays a historical record. It covers all seven [Stage 8 findings](rfc_strategy_helper_bundles_v0_2_3_final_review.md) (F1–F7), the [focused Type 2 response](rfc_strategy_helper_bundles_v0_2_3_response_v3.md) (R3-1 to R3-4) and the maintainer's decisions: [D1–D6](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md) and [D7–D9](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions_v2.md). Decision numbers changed. Section 4 maps revision 1's numbers to the new ones.

**Verification corrections, 2026-12-22.** Codex applied the six bounded corrections from the [independent review](rfc_strategy_helper_bundles_v0_2_3_final_review_v2.md) to Claude’s revision 2. That review cites the original line numbers and hash. Its items 1–6 correspond respectively to S2 and S18, S3 and S7–S11, S14, S6 and S13, S16–S17, and S12–S13.

**Acceptance, 2026-12-22.** The maintainer accepted the review framing, this revision after the [focused verification](rfc_strategy_helper_bundles_v0_2_3_final_review_v2.md#focused-type-1-recheck-2026-12-22) and all three [Section 7 decisions](#helper-decisions-u1-u3). The verified hash in the review predates this status and decision record. Cut 52 is a draft. The maintainer requires no speed regressions.

**Stages and deviations.** The cycle ran these stages:
- [seed](rfc_strategy_helper_bundles_v0_2_3_seed.md);
- [response](rfc_strategy_helper_bundles_v0_2_3_response.md);
- [response review](rfc_strategy_helper_bundles_v0_2_3_response_review.md);
- a [composition spike](../../../dev/spikes/strategy_helpers/composition/README.md);
- [seed v2](rfc_strategy_helper_bundles_v0_2_3_seed_v2.md);
- an [additional response](rfc_strategy_helper_bundles_v0_2_3_response_v2.md), which saw only a summary;
- Stage 6, synthesis revision 1 and Stage 8, which returned `NEEDS_TYPE_2`;
- the focused response and the supplementary decisions.

The same model wrote the first response, the additional response, revision 1 and this revision. Rotation holds only against the Codex-authored seed v2, Stage 8 and the focused response. Renewed verification should come from a session that wrote none of these.

Labels used below:
- **[Code]**: source I read at `19c05266`.
- **[Evidence]**: probe, spike or review output that someone else recorded. I did not reproduce it.
- **[Inference]**: my reasoning. Nothing was executed.
- **[Decision]**: binds on acceptance.

D1–D9 govern wherever earlier proposals differ.

## 0. Disposition

Adopt explicitly declared helpers. They are composed at experiment construction into one readable strategy function, which runs through the existing execution, provenance and trusted-recovery paths. There is no second resolver and no helper store.

Several repairs exist without helpers, and each ships independently of them:
- the wrong function and value providers (MASK-1);
- the lossy numeric source (SOURCE-1);
- implicit captured data (D2);
- the signal wrapper's lost identity (F1, D7);
- the promotion trust boundary and audit (F2, D8, D9);
- publication that can only finish with live code (D6, F5).

One mandatory **effective strategy identity** replaces text-only and capture-only comparisons wherever strategies are compared. Promotion always uses the supplied experiment. Access to an executable version of stored code requires separate, explicitly trusted recovery.

## 1. Verified code and evidence

**[Code] Current behaviour behind the findings.**

Signal wrapper (F1):
- `ledgr_signal_strategy()` returns a closure. Its body calls `fn(ctx)` and reads three forced quantities (`R/signal-strategy.R:63-68,91,130`). A bare attribute marks it as a wrapper (`:165`).
- Preflight returns Tier 2 for any function carrying that attribute, without analysis (`R/strategy-preflight.R:93-112`).
- The registry fingerprint includes the body, formals and the values identified by `findGlobals()$variables` (`R/determinism.R:137-171`). It sees the quantities but misses the call target `fn`.
- Registration overwrites by key (`R/strategy-fn.R:4-15`). The runner fetches by key (`R/backtest-runner.R:1039-1044`).
- Stored source is the deparsed outer closure (`R/strategy-provenance.R:59-80`). It is identical for every wrapper.
- The outer body calls unexported `ledgr_strategy_eligible` and `ledgr_validate_strategy_targets` (`R/signal-strategy.R:73,100,144,163`). Export-only recovery cannot bind them (`R/strategy-extract.R:267-281`).

Trusted recovery:
- It evaluates the parsed expression and only then checks that the result is a function (`R/strategy-extract.R:238-256,268`). A hash-valid non-function expression would run under `trust = TRUE`.

Promotion (F2, D9):
- `ledgr_promote()` runs the supplied experiment with the candidate's parameters, seed, cost, risk and quantity steps (`R/sweep.R:813-830`).
- It compares identities. The comparator treats a candidate field that is not a single string as unrecorded (`R/promotion-context.R:31-48`).
- It writes the audit with `INSERT OR REPLACE` and a fresh timestamp (`:81-104`).
- The reopened sweep takes `strategy_hash` from the first row and drops the capture method (`R/sweep-persistence.R:574,593,598`).
- A plain-table selection loses sweep metadata (`R/sweep.R:543-547`).

Provider choice (F4):
- The Tier 1 rule searches ledgr first, then a fixed order for the standard attached set, then remaining eligible packages in radix order. Actual attachment order does not set that priority. The installed set is cached per session and loading can fail (`R/strategy-preflight.R:701-723,732-750,764-790`).
- Recovery rebinds by re-running that search (`R/strategy-extract.R:272-278`).

Empty valued prefix (F5):
- Terminal recovery returns an empty equity record when there is no achieved end (`R/run-finalize.R:154-155`). Finalisation accepts exactly zero rows (`:105-111`).
- The prefix commit opens its own `dbWithTransaction` (`:392`). Telemetry follows separately (`:497-502`).
- State reconstruction owns one transaction (`R/public-api.R:219-230`) and refuses an empty prefix (`R/derived-state.R:48-51`; [reconstruction](../contracts.md#contract-result-reconstruction), `inst/design/contracts.md:3406-3407`).

Format markers (F7):
- Store 130, saved sweep 7, `ledgr_provenance_v2` and reproduction key v2 (`R/experiment-store-schema.R:1-4`).
- Walk-forward candidate schema `v2` (`R/walk-forward-identity.R:1`).
- `ledgr_promotion_v3` (`R/promotion-context.R:1`).
- Walk-forward seed marker `ledgr_walk_forward_seed_v1`, written at `R/walk-forward-inspection.R:240,304` and required at `R/rng.R:128-135`.
- Walk-forward seeds use a key that contains the source hash (`R/walk-forward-identity.R:91-113,128-159`). Extraction reads a test run’s source hash (`R/walk-forward-inspection.R:223,838-844`). The linked-run verifier checks snapshot, cost, risk and metric identities (`:558-573`). The session lacks an independent strategy digest and seed marker (`R/walk-forward.R:1078-1105`).

**[Evidence] Stage 8** (Windows R 4.6.1, current functions sourced directly):
- LONG and FLAT wrappers had equal text and keys. After FLAT was registered, the LONG key returned FLAT.
- At the public run boundary, FLAT on a reused ID returned the earlier LONG result of 1,007.
- `g <- function(min) min(2, 1)` returned 99 under an enclosing `min` and 1 over base.
- mgcv and nnet export different functions named `multinom`, in that search order.
- A sourced, commented function reparsed unequal until source references were removed.
- `1 + .Machine$double.eps` survived the parameter JSON round trip exactly. This settles revision 1's sibling concern for that value only.

**[Evidence] Focused response:**
- A quantity-only wrapper change gave different keys but equal source hashes.
- A wrapper attribute on an arbitrary function returned `tier_2`.
- Promoting saved LONG with FLAT gave 1,000 and recorded no difference.
- The recovered wrapper passed text verification. Calling it failed to find `ledgr_strategy_eligible`.
- In a sweep-only file, a recipient without the author's package promoted with their own strategy, which warned and recorded `strategy_hash`.
- Two different selections promoted onto one run ID left only the second audit.

**[Evidence] Earlier probes** ([probe](../../../dev/spikes/strategy_helpers/probe_findings.md), [stage 4](../../../dev/spikes/strategy_helpers/response_review_findings.md), [spike review](../../../dev/spikes/strategy_helpers/composition/review.md)) stand as summarised in revision 1 Section 1. The spike covered one hard-coded pair on nine bars, purchases only.

**Pending design.** Everything in Section 2. No analyser, composer, provider-map builder, wrapper reader, digest, sweep recovery or publication branch has run.

## 2. Decisions

**S1. Repairs independent of helpers.** S2–S6, S9 and S11–S17 apply to every functional strategy, with or without helpers. Composition (S7, S8, S10) reuses S2, S3 and S5. That is a design dependency, not a cut order, which belongs to `tickets.yml`. MASK-1, SOURCE-1 and the [promotion audit](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-source-1) each keep an unbundled witness. If helpers slip, everything else still ships.

**S2. Admission checks actual bindings, not names (MASK-1, D2, F3).** **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR1, SR3 and SR4 replace scope equivalence, provider search and the uncertain-call rule. Value lookup stands.
1. Analyse the root, every nested function and every formal default. Use R's function lookup for call position and value lookup for value position, including syntax names and operators. Check the original environment of each definition and the proposed isolated and composed scopes. Include enclosing user bindings, attached packages, defaults, caller locals and reachable helpers. Preserve the same meaning in each scope or refuse. Apply existing forbidden-call, private-context, mutation and causal-access checks throughout.
2. **A name is certainly local only in these cases:**
   - in call position, an unconditional `name <- function(...)` before first use that is never rebound to a non-function in that scope;
   - in call position, a formal only when every admitted argument or default is provably a function at that call and no reassignment can invalidate the proof. A numeric argument can fall through to a user function in the original environment even when the isolated environment has no such binding. Refuse uncertain cases before rebuilding. Check the original lexical chain as well as the generated one.
   - in value position, a formal or an unconditional assignment before first use.

   Refuse uncertain cases with a rename or qualification remedy. Examples include `weights <- weights(params)`, conditional definitions and an unproven callable formal with a base, user, attached or helper fallback. The absence of a fallback in the constructed environment proves nothing about the original lookup.
3. Inspect binding flags before fetching any value. Refuse user active bindings and unforced promises outside package namespaces without triggering them. Permit ordinary package lazy loading. If proof would force an unknown binding, refuse.
4. At initial admission a free provider must match the shared rule (`R/strategy-preflight.R:777-790`). Reject masks with the affected names, providers and qualified remedies. Attaching a package without using a conflicting name is no refusal. Re-admission of verified code uses its recorded bindings under S3.
5. A user function binding is an undeclared helper: Tier 3, or S8 when helpers are declared. User data follows S4.
6. Verify each binding safely before reading its value. Complete admission before fingerprinting or registration.

**S3. One binding construction from recorded providers (F4).** **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR3–SR4 fix the provider set and include non-base fallbacks.
- At admission, record a **provider map**: each free unqualified name bound to a provider other than base, with its package, sorted.
- Build the executable closure from the source text and that map. Bind names by `getExportedValue(package, symbol)`, with base as the parent. Never repeat the search.
- The experiment holds this closure. Runs, sweep workers, promotion, walk-forward and trusted recovery use the same builder.
- If a recorded package cannot be loaded, no longer exports the symbol, or the effective binding disagrees with the verified map, refuse with a classed condition before executing the strategy or changing evidence.
- Preserve the recorded provider through trusted recovery and re-admission, even when a new search would prefer another installed package. A new search winner alone does not disqualify an available recorded provider. Never replace a missing provider with another export. Global edits and attachment order cannot change admitted bindings.
- The map enters S6. Recommended-package versions stay unrecorded, as D4 allows, and that limit is disclosed.
- Revision 1's exit test of byte-identical source, key and `config_hash` is withdrawn. S17 replaces it with economic parity.

**S4. Refuse implicit user data (D2).** **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR5 bounds model-data detection. SR6 adds direct workspace and option refusals.
- Tier 2 loses "resolved immutable non-function closure objects" ([reproducibility](../contracts.md#contract-strategy-reproducibility), `inst/design/contracts.md:2439-2448,2459-2463`).
- Refuse implicit user-data bindings with the symbol and a remedy. Verified provider constants and the managed settings below remain admissible.
  - `params` for settings;
  - snapshot inputs or features for data that changes over time;
  - helpers or packages for logic.
- Literals, local calculations, qualified package calls, declared strategy state, ambient-RNG Tier 2 and the ledgr-managed wrapper settings of S9 remain allowed.
- Unqualified calls into packages outside the R distribution refuse with the `pkg::fn` remedy. Remove the attach path and `attached_package_dependencies` (`R/strategy-preflight.R:204-221`; `inst/design/contracts.md:2536-2540`).
- Disclose that explicit arguments are visible but not proven causal.

**S5. Executable source must round-trip exactly (SOURCE-1, F6).**
- Keep the current deparse as the only text form (`R/determinism.R:48-50`).
- Before registration, registry insertion or candidate execution, reparse the text with `keep.source = FALSE`. Compare it with the original after removing only source-reference attributes (`srcref`, `srcfile`, `wholeSrcref`, recursively, as `utils::removeSource()` does).
- Formals and body must otherwise be identical, including types, NA kinds, integer versus double, all other attributes and exact doubles.
- Check the root, each reachable helper, a signal's inner function and the composed result.
- Refuse otherwise, naming the definition. The remedy is an exactly representable expression or `params`.
- Comment-only edits leave text and identity unchanged.

**S6. One effective strategy identity (D3, R3-4, F1, F7).**
- Compute a mandatory digest using canonical JSON and versioned component hashes (below) covering these inputs:
  - the identity version;
  - the strategy kind: `function`, `composed_helpers` or `signal`;
  - the executable text hash;
  - the S3 provider map;
  - the binding-rule version;
  - exact direct package versions, with an explicit empty set;
  - for `signal` only, the mapping version and the three quantities.
- Keep the text hash separate. It only verifies stored text.
- The digest is:
  - the registry key and `strategy.params.strategy_key` in the config. Distinct effective strategies can then no longer overwrite each other, and the key enters `config_hash`;
  - carried in each compact candidate provenance row and reproduction key alongside the component evidence below, including for walk-forward selections;
  - part of the walk-forward candidate payload. Persist an independent copy in session metadata and compare every linked test run against it on read and extraction (S16).
  - compared on both sides of promotion.
- Each selectable row carries compact component hashes, bound to the overall digest, sufficient to distinguish text, kind, binding rule, providers, requirements, mapping version and each signal quantity. Represent empty sets and inapplicable components explicitly. Compute the overall digest from the versioned, canonical component hashes. Check internal agreement and agreement with parent evidence wherever present. A detached row must support the same comparison without `sweep_meta` (`R/sweep.R:513-558`). Missing, inconsistent or stale required evidence refuses before execution. Never copy source into rows.
- Store the readable components (kind, settings, providers, versions) once beside the text, in run provenance and on the saved-sweep parent, so a difference can be explained.

**S7. Interface: an explicit named list (D1).** **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR7 defines conflicts for every listed name.
- `helpers = list(name = fn, ...)` goes on `ledgr_experiment()` and `ledgr_strategy_preflight()` only. Omission or an empty list means no new composition. An ordinary author function gets ordinary admission. Verified recovered code retains its kind under S11.
- There is no constructor class, file argument, sourcing or workspace discovery.
- Names are unique and syntactic. Values are plain closures without meaningful attributes.
- Preflight reports at once:
  - reachable and unused names;
  - tier, providers and direct packages;
  - every missing, stale or conflicting binding with its path;
  - a corrected `list(...)` call.
- Construction repeats every check and freezes the result.
- Helpers apply to functional strategies only, not wrappers (D7), indicators or policies.

**S8. What a declared graph may contain.** Follow the original scope of each definition. **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR7 replaces dependency comparison with a direct definition check, including unused entries.
- Follow free references in call and value positions, all branches, nested functions and defaults. Compose, hash and disclose only reachable helpers. An absent binding may be supplied by an explicit declaration. Preserve intentional local meanings.
- Admit each reachable definition independently in its own environment. Reject free `ctx` and `params` in helpers.
- Compare present bindings with declarations by executable definition and resolved dependencies, never by address. A stale binding refuses with “rebuild the list”.
- Refuse cycles, package-namespace closures, captured data, mutable state, `<<-` and unresolved dynamic lookup.

**S9. Signal wrappers stay recoverable (D7, F1, R3-1, R3-2).**
- **Convention.** Keep `ledgr_signal_strategy()`, its `fn(ctx)` call and its [eligibility mapping](../contracts.md#contract-strategy-decision-axis). Never pass the outer `params` to the signal function. Some tests declare an unused second formal (`tests/testthat/test-strategy-decision-axis.R:170-181`). A direct call to the wrapper stays ordinary R.
- **Admission.** The attribute grants nothing.
  - Treat a closure as a wrapper only if:
    - its formals and body equal the current constructor's template;
    - its enclosure was created by ledgr's constructor, with ledgr's namespace above it;
    - its bindings are ordinary;
    - its quantities are finite numeric scalars.
  - Refuse a labelled closure that has been modified or is inconsistent, with a classed condition.
  - Then admit the inner function independently under S2–S5. This covers defaults, masks, implicit data, forbidden and private context, RNG findings and exact source. A free `params` refuses. A wrapper cannot hide the inner function's data dependencies (D2).
- **Representation.**
  - Kind `signal`.
  - The stored executable text is the inner function.
  - The three settings are exact doubles in existing strategy evidence, following the [durable bytes contract](../contracts.md#contract-json-durable-bytes).
  - A ledgr signal-mapping version constant.
  - All of these enter S6. A plain function and a signal with identical text stay distinct.
- **Execution.** Build the inner closure through S3, then call the existing constructor once with validated quantities. There is no per-pulse construction, no second mapping implementation and no user access to the namespace.
- **Inspection.** Text-only inspection shows:
  - the inner function, labelled as a signal function that receives `ctx` only;
  - all three quantities, including defaults and directions the signal never returns;
  - the rule that ineligible holdings keep their current quantity.
- **Trusted recovery.** Rebuild the same way and return a usable `function(ctx, params)`, with the schedule separate. Re-admission under the same R version must reproduce the digest.
- **Preflight.** Report the inner function's tier, packages and ambient RNG, so worker refusals still apply. Helpers stay off wrappers.

**S10. Composition shape (D1).** Keep revision 1 S8: **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR4 checks called formals against the composed scope.

```r
function(ctx, params) {
  limit_step <- function(gap) min(2, max(-2, gap))
  move_book <- function(ctx, goal) { ... }
  (function(ctx, params) { ...root body... })(ctx, params)
}
```

- Each reachable helper appears once, in radix name order. The root runs in its own frame, and there are no generated identifiers.
- A called formal with an unproven function argument refuses under S2.2, including when a same-named helper could intercept the call.
- The result passes S2–S5 again as a whole.
- [Inference] The spike's factory form encloses the caller (`dev/spikes/strategy_helpers/composition/compose.R:4-11`). Stage 8 confirmed that a caller-local `min` changes the spike form but not a handwritten S10 form, for one example only.

**S11. Run inspection and trusted reconstruction.** **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR9 governs tier display.
- `ledgr_run_strategy(trust = FALSE)` adds kind, settings, providers and direct versions. It never parses, evaluates, reads a script or loads research packages ([provenance](../contracts.md#contract-strategy-provenance)). Printing escapes terminal control characters.
- The `trust = TRUE` order is:
  1. verify the text hash and the digest components;
  2. check versions and providers;
  3. parse;
  4. require exactly one `function` expression **before any evaluation**, which is new relative to `R/strategy-extract.R:238-256`;
  5. build through S3, and through S9 for signals.
- Re-admitting the recovered function alone, without the original script or helper list, must preserve kind, verified providers and digest under unchanged requirements and R version. This includes `composed_helpers` and `signal`. Recheck the executable definition and its binding evidence. A label alone grants no authority. Refuse inconsistent recovery evidence rather than silently treating composed text as an ordinary function.
- Code, parameters and schedule are returned separately. A verified hash never implies safety, and package loading can run namespace hooks.

**S12. Exact direct research package versions (D4, D8).**
- "Direct" means packages named in qualified calls of the admitted function, other than ledgr, base and recommended packages.
- Record loaded versions at construction. A missing package refuses.
- Recheck exact loaded namespace versions on every execution host before work, including fresh serial runs, sweeps, promotion and walk-forward after construction. A changed or missing requirement refuses before registration, reuse, deletion or changes to evidence. Also check:
  - before trusted reconstruction;
  - before each worker's first candidate, where a mismatch fails the whole sweep;
  - at a nonterminal restart, where the identity check at `R/run-registration.R:81-84` precedes the deletion at `R/backtest-runner.R:505-517`;
  - on a DONE or INCOMPLETE repeat.
- A mismatch names the package and both versions, and points to reading or S15.
- Disclose what is not covered: same-version rebuilds ([H124](../horizon.md#h124)), transitive dependencies, R and numeric libraries, and recommended-package versions.

**S13. Saved sweeps carry source; promotion runs the supplied experiment (D5, D8, F2, R3-3).** **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR9 governs tier display.
- **What is stored.** Store the text, text hash, capture method, kind, settings, tier, provider map, versions and digest once on the parent. Rows carry the compact digest and component hashes required by S6. Before saving or sharing, disclose in the save documentation and sweep display that private source, signals, reachable helpers, settings and literals travel with the file.
- **Text-only access.** Validates records and the text hash as data. It never parses, evaluates or loads packages.
- **Explicit recovery from a saved sweep.** This includes a file with no committed runs. It is the sweep counterpart of `ledgr_run_strategy()` and shares its reader (U3). `trust = TRUE` follows S11 against the saved strategy's own packages and providers. It returns code and schedule and runs no pulse.
- **Promotion of candidate A with experiment B,** in memory or reopened:
  - Runs B's admitted strategy. Only B's direct packages are required.
  - Never parses, instantiates or runs A. Never loads a package because A names it. A's missing package cannot block promotion.
  - Keeps the [contracted inputs](../contracts.md#contract-promotion-commit): strategy and feature parameters, actual execution seed, cost and risk plans, quantity steps, the snapshot check and its override, and the status and seed-marker refusals.
  - B's schedule, features, opening and wrapper quantities belong to B. Wrapper quantities are distinct from the candidate's quantity-step policy.
  - Compare the two verified identities and their compact components, including on detached rows. A valid difference warns and records both digests plus the differing components. This includes version differences when B’s own requirements are satisfied. Describe the outcome as evaluating the selection under B. An equal seed alone cannot establish replication.
  - There is no trust switch and no fallback to A.

| Action | Permitted work | Packages required |
| --- | --- | --- |
| Open, inspect, rank, select A | Validate records and text as data | None |
| Promote with B | Admit and run B | B's, exact |
| Explicitly recover A | S11 on the sweep record, no pulse | A's, exact |
| Finish publication | S15 | None |

**S14. Preserve the first selection audit (D9, R3-4).** Before `ledgr_run()`, read any existing run and promotion context for the requested ID:
- **No run.** Proceed. Write the audit after success and keep the [post-commit warning](../contracts.md#contract-promotion-commit) if the write fails.
- **Existing run with an equal audit.** The selection evidence is equal (Section 8, item 6). Repeat with full admission and preserve the original audit, including its timestamp.
- **Existing run with a different selection.** Refuse before reuse, restart or deletion, even if economics and config agree. The remedy is a fresh ID.
- **Completed fold with no audit.** Refuse promotion and require a fresh ID. This includes completed direct runs, failed audit writes and FAILED or RUNNING rows with valid committed terminal evidence. A matching config cannot prove the original selection. S15 can finish publication independently without adding a selection audit.
- **Unfinished attempt with no audit.** Only a genuinely nonterminal attempt with no committed completion may restart under full matching admission and write its first audit after successful execution. Malformed or conflicting completion evidence refuses.

Further rules:
- Audit writes become insert-only.
- Selection evidence stays outside economic identity.

**S15. Finishing publication is not execution (D6, F5).**
- **One routine.** One internal publication routine is shared by `ledgr_run()`'s terminal branch and a store-only path. Only one caller owns the transaction, so the prefix commit no longer opens its own (`R/run-finalize.R:392`).
- **Store-only path.** `ledgr_state_reconstruct(run_id, con)` finishes a FAILED or RUNNING run that has valid committed terminal evidence. Inside its one owned transaction it:
  - takes fresh source proof;
  - checks the stored config identity, calendar and completion;
  - checks the stop diagnostic for INCOMPLETE;
  - writes the exact equity prefix, which is exactly zero rows when the valued prefix is empty;
  - changes the status atomically;
  - rolls everything back on failure.
- **What it never does.** It runs no strategy code, loads no research packages, infers no selection and mutates nothing on a refusal.
- **Without terminal proof.** Refuse and point to full admission through `ledgr_run()`.
- **Empty valued prefix.** The result is a state with zero-row equity, cash and pnl tables, and positions as of before the first pulse, which is the opening book. A repeat returns the same result. This narrows the reconstruction contract's empty-prefix refusal for terminal runs. It is consistent with "later fills stay in ledger and fills" (`inst/design/contracts.md:3411-3412`). See U1.
- **Documentation.** Repair rewrites equity under an unchanged status. Publication also changes status. Document them as distinct operations.
- `ledgr_run_open()` stays non-mutating.

**S16. Walk-forward draws (D3).**
- **New seed rule.** `ledgr_walk_forward_seed_v2` derives from the master seed, fold number, train or test role, and the candidate's canonical strategy and feature parameter values (U2).
- **Exclusions.** It excludes text, digest, versions, wrapper quantities, metric, cost, risk, schedule, quantity steps and the evidence key.
- **Evidence key.** `candidate_key` still binds the digest and the actual seed, so a changed strategy changes evidence even when draws are equal.
- **Marker checks.** Persist the candidate-seed rule and effective strategy digest in each session at creation, including unseeded sessions. Validate stored markers on read and at extraction before constructing a candidate. Propagate the verified rule to the candidate and check it again on promotion (`R/rng.R:128-135`). Do not stamp a constant onto extracted evidence as at `R/walk-forward-inspection.R:240,304`. Check the unchanged pulse rule separately.
- **Session integrity.** Verify every linked test run’s digest against the independently stored session digest on reopen and extraction (`R/walk-forward-inspection.R:385-423,540-570`). A mismatch or missing digest refuses. A candidate cannot supply its own verification reference.
- **Unchanged rules.** Single-run, ordinary sweep, pulse, unseeded and promotion seed rules do not change. Equal seeds are not aligned draws ([H122](../horizon.md#h122), [H123](../horizon.md#h123)).

**S17. Formats, versions and parity (F4, F7).**

| Record | Today | Change |
| --- | --- | --- |
| Experiment store and fingerprint pins | `130L` | Bump. Run provenance gains kind, settings, provider map and digest |
| Saved sweep | `7L` | Bump. Parent source block (S13) |
| Compact candidate provenance | `ledgr_provenance_v2` | v3, with mandatory row digest and component hashes |
| Candidate reproduction key | v2 | v3, with the digest in its strategy block |
| Walk-forward candidate schema | `v2` | v3, with the digest in the payload |
| Walk-forward session | `v1` (`R/walk-forward-folds.R:1`) | Bump. Record independent strategy digest and candidate-seed rule in session metadata |
| Walk-forward seed rule | `ledgr_walk_forward_seed_v1` | v2 (S16) |
| Promotion context | `ledgr_promotion_v3` | v4: both digests, a component explanation, insert-only |
| New constants | none | Effective identity, binding rule and signal mapping versions, all store-format bindings |

- Stale or missing markers refuse with classed conditions. There are no migrations, inferred empty sets or dual readers.
- Snapshot rule-5 content stays independent. Rebuild the lake once after freeze, together with the portability bumps.
- **Parity claimed.** Admitted strategies whose behaviour is unchanged, run with unchanged seeds, produce byte-identical economic evidence in runs, sweeps at any worker count, and promotion.
- **Parity not claimed.** Strategy keys, `config_hash`, candidate and reproduction keys all change once. Seeded walk-forward economics change once, recorded through the seed marker.

**S18. Evidence before freeze.** There is no numeric refusal-rate gate. All items are unbundled unless stated. **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** Section 8 of the later decision revises MASK-1, provider and helper witnesses and adds controls.

- **MASK-1:**
  - every row of `recovery.csv`;
  - active and lazy bindings with zero reads;
  - the formal-fallback case with base, attached, enclosing private and same-named helper bindings. Include the [unbundled error-handler witness](rfc_strategy_helper_bundles_v0_2_3_final_review_v2.md) that changes the target from two to one after isolation. Refuse before forcing unknown bindings;
  - a proven function argument as a positive control;
  - the revision 1 controls;
  - serial runs, fresh workers and fresh trusted execution;
  - attachment order and redefinition after admission.
- **Providers:** recover with recorded nnet when mgcv becomes available, and with recorded mgcv when nnet becomes available. Preserve the recorded `multinom` binding. Refuse a missing or unusable recorded provider despite an available substitute. Verify ordinary, composed and signal functions re-admitted from recovered code alone retain their original kind, provider map and digest.
- **Direct versions:** exercise a missing package at construction and an absent or changed loaded namespace after construction on a fresh serial ID, worker, retry, completed repeat and trusted recovery. Require refusal before evidence changes. Permit inspection and verified publication without research packages.
- **SOURCE-1:**
  - the literal pair;
  - integer versus double, NA kinds and attributes;
  - a script sourced with source retention on;
  - a comment-only edit.
- **Wrapper.** On the [nine bars](../../../dev/spikes/strategy_helpers/response_review_findings.md), LONG with quantity 1, LONG with quantity 2 and FLAT should finish at 1,007, 1,014 and 1,000.
  - Compare orders, fills, times and holdings under alternating live experiments, fresh IDs, workers and trusted recovery after the script is removed.
  - Check unused settings, a trade-affecting inner default, exact quantity round trips and conflicting same-ID refusal before reuse or deletion.
  - Check that a forged or modified wrapper refuses.
  - Check the empty-axis call, eligible coverage, held ineligible instruments and target validation.
- **Saved promotion:**
  - repeat the three-way comparison in memory, on detached plain rows and from a moved sweep-only file. Check disclosure before save and sharing. Require a quantity-only difference to remain explainable with identical text and no parent attributes;
  - cross the empty and non-empty package boundary in both directions;
  - cover version-only, provider-only and quantity-only differences;
  - observe that inspection, selection and promotion with B never parse A, load A's packages or call A;
  - supply hash-valid malformed text, which recovery must reject without evaluating;
  - cover A missing versus B missing, and an exact match raising no warning;
  - require both digests recorded on every difference.
- **Audit:**
  - an equal repeat preserves the timestamp;
  - a different selection, or a completed direct run on the same ID, refuses;
  - a failed audit write still warns after commit and is never backfilled. FAILED and RUNNING IDs with matching economics, terminal proof and no audit refuse promotion, yet allow independent publication. A real nonterminal restart can earn a first audit after success;
  - snapshot, seed and status refusals are retained.
- **Publication:** FAILED and RUNNING, with empty and non-empty prefixes, and no research packages. Also refusal without terminal proof, rollback on injected failure and an idempotent repeat.
- **Walk-forward:** change evidence under fixed draw coordinates. Refuse a mismatched linked run and stale or missing session evidence at extraction. Independently refuse stale or missing candidate-seed markers at promotion. Keep the pulse marker checks separate for both seeded and unseeded sessions.
- **S10 shape:**
  - the transition and causal Schur estimator in two callers;
  - the clash, edit and flat-insertion fault;
  - a root-local `min`;
  - a diamond;
  - a helper used as a default and as a value;
  - a base-named helper;
  - a stale list;
  - sales, promotion, walk-forward, workers and a moved closed copy.
- **Corpus:** preflight over vignettes, tests and the research exercise. Classify each new refusal as a hazard, a defect or a documented limit, for maintainer disposition.
- **WS9** measures construction, per-call closures, transport and bytes. **WS12** teaches. **WS13** repeats the [handoff](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability).

## 3. Consequential rejections

- **A separate helper record and resolver** (seed v1 Sections 6–7). It needs a second binding path. Reopen only if S10 cannot preserve meaning.
- **Flat insertion.** It changed trades on evidence.
- **The spike's factory form as product.** It encloses the caller and duplicates shared leaves.
- **Workspace discovery and a `ledgr_helpers()` constructor.** Discovery hides what code leaves the machine. A constructor adds an export, and only construction can validate.
- **Package closures as helpers, and recursion.** Private callees break, and neither has evidence.
- **Tier 2 captures or a small-atomic exception.** Rejected by D2.
- **Substituting the export, or only warning on a mask.** ledgr cannot tell harmless masks from harmful ones.
- **Refusing merely because a package is attached.** Only names actually used matter.
- **Unqualified attached calls as Tier 2.** That would be a second binding rule, not executable after recovery.
- **A high-precision second source form.** It changes faithful text and adds a platform-dependent parse.
- **Accepting a formal as proof of a local function** (revision 1 S2.2). Rejected per F3.
- **Rebinding by re-running the search at recovery or on workers** (revision 1 S3). The provider depends on the host (F4).
- **Byte-identical keys and `config_hash` as an exit test** (revision 1 S3, S15). Contradicted by F4 and by S6.
- **An unchanged registry key** (revision 1 S13). It lets wrappers overwrite each other (F1).
- **Retiring the signal wrapper, refusing its trusted recovery, or keeping it as an opaque Tier 2 exception.** Rejected by D7. The last two leave admitted experiments indistinguishable.
- **Letting the wrapper attribute grant admission.** Any function can carry it (R3-2).
- **Reconstructing the saved strategy for promotion** (revision 1 S11), a trust switch on promotion, or switching automatically to A. Rejected by D8.
- **Relabelling an audit with `INSERT OR REPLACE`.** Rejected by D9.
- **Routing every terminal case through state reconstruction unchanged** (revision 1 S12). It refuses the empty prefix and nests transactions (F5).
- **Source-based walk-forward draws.** Rejected by D3.
- **Advisory versions.** The retry evidence rules them out.
- **A blanket ban on development packages, or content fingerprints.** Rejected by D4.
- **Requiring a committed run to share code.** Rejected by D5.
- **A writing `ledgr_run_open()`.** The open contract forbids mutation.
- **A refusal-rate gate.** The roadmap excludes adoption targets.

## 4. Traceability

| Finding | Disposition | Where |
| --- | --- | --- |
| F1 wrapper replaces strategy | Accepted. D7 keeps it recoverable | S6, S9, S18 |
| F2 saved-promotion trust | Accepted. D8 runs B, with separate recovery | S6, S13, S18 |
| F3 formal is not proof | Accepted | S2.2, S10, S18 |
| F4 provider differs by host | Accepted. Parity claim narrowed | S3, S6, S17 |
| F5 empty prefix, transactions | Accepted. Opening book confirmed | S15, U1 |
| F6 source references | Accepted | S5, S18 |
| F7 format and evidence inventory | Accepted | S6, S14, S16, S17, S18 |
| R3-1 wrapper loses signal and quantity | Accepted | S6, S9 |
| R3-2 label cannot admit | Accepted | S9 |
| R3-3 selection versus recovery | Accepted | S13, U3 |
| R3-4 identity survives selection; repeat audit | Accepted | S6, S14, S17 |

| Decision | Where | Decision | Where |
| --- | --- | --- | --- |
| D1 | S7, S8, S10 | D6 | S15 |
| D2 | S2, S4, S9 | D7 | S9 |
| D3 | S6, S16 | D8 | S12, S13 |
| D4 | S3, S12 | D9 | S14 |
| D5 | S13 | | |

Revision 1 to revision 2 numbers. S1 stays S1, extended. The others:

| Revision 1 | Revision 2 | Status |
| --- | --- | --- |
| S2 | S2 | Revised |
| S3 | S3 | Revised |
| S4 | S4 | Wrapper text moved to S9 |
| S5 | S5 | Revised |
| S6 | S7 | Kept |
| S7 | S8 | Kept |
| S8 | S10 | Kept |
| S9 | S11 | Shape check added |
| S10 | S12 | Scoped to the executing strategy |
| S11 | S13 | Promotion path superseded |
| S12 | S15 | Revised |
| S13 | S6 | Replaced |
| S14 | S16 | Marker checks added |
| S15 | S17 | Revised |
| S16 | S18 | Expanded |

## 5. Costs

- **Authors lose** captured settings, factory-built strategies and unqualified external calls.
  - [Reproducibility](../../../vignettes/reproducibility.qmd) teaches captured values at lines 277-346.
  - The authoring article attaches dplyr and calls `setdiff` (`vignettes/strategy-authoring-tools.qmd:78,1040`).
  - Assertions change in `tests/testthat/test-strategy-reproducibility.R:78-88`, which covers captures and the wrapper tier.
- **More refusals.** With dplyr attached: `lag`, `filter`, `setdiff`, `intersect` and `union`. Also NSE column names that collide with bindings, precise literals, formals called where a fallback exists, and reuse of a promoted run ID. **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** The column-collision refusal is withdrawn. SR4 distinguishes differing fallbacks from agreeing ones.
- **One new public access point** for sweep recovery, against WS11b's export reduction (U3).
- **More work in shared code.** A typed signal case in the shared reader and builder, and a provider map at admission and recovery.
- **Recipients missing A’s exact packages** can inspect A and finish verified publication. They can still promote with a valid B that does not require the missing packages. They cannot reconstruct or execute A.
- **Other costs:**
  - every strategy key and `config_hash` changes once;
  - seeded walk-forward results change once;
  - the changed records require version updates and one lake rebuild after freeze,
  - closures are created per call;
  - `ledgr_state_reconstruct()` gains a status transition and handles the empty prefix.

## 6. Residual uncertainty

- **Nothing in Section 2 has run.** The S2 certainty rules, wrapper recognition (S9) and provider binding on a second host (S3) are reasoned, not observed. The S10 isolation argument is R scoping reasoning plus one Stage 8 example.
- **R-version sensitivity.** Deparsed text, and therefore the digest, depends on the R version. Re-admission and promotion across R versions may report a difference for unchanged code. Disclose this.
- **Parsing deparsed doubles on another host** is untested beyond the single parameter value Stage 8 checked.
- **Feature and indicator fingerprints.** Whether they share the S2 classifier is unexamined.
- **Usability.** The NSE refusal burden and the corpus refusal rate are unknown.
- **Empty-prefix state.** U1 settles the return value. Rollback and repeatability with no valued pulse still need execution evidence.
- **Coverage.** The evidence covers one Windows host, small synthetic data and purchases only.

<a id="helper-decisions-u1-u3"></a>

## 7. Maintainer decisions on revision 2

Accepted 2026-12-22. No unresolved product choices remain in this cycle.

- **U1. Verified terminal publication with no valued pulse** returns the opening positions and typed zero-row equity, cash and pnl tables. Ledger and fill evidence survives. A repeat returns the same state. This keeps one return shape and avoids inventing a valuation. Retain refusal where S15 proof fails.
- **U2. Draw coordinates** use canonical strategy and feature parameter values alongside the master seed, fold number and role. Exclude wrapper quantities and strategy evidence. A quantity edit changes execution identity without moving the draw.
- **U3. Sweep recovery** uses `ledgr_sweep_strategy(snapshot, sweep_id, trust = FALSE)`. Keep the run reader's ID unambiguous and share its trust checks internally. WS11b counts the additional export.

## 8. Open questions promoted to the spec cut

Each default stands unless the cut records a reason to change it.

1. **Spellings.**
   - Capture methods: `deparse_function`, `composed_helpers` and `signal_strategy`.
   - Field `strategy_identity`.
   - Reuse `ledgr_strategy_tier3`, `ledgr_run_hash_mismatch` and `ledgr_promote_identity_mismatch`.
   - Add one class each for: version mismatch, unavailable provider, invalid wrapper, conflicting selection.
2. **S2.2 detail.** Only the listed certain-local forms are accepted. Everything else refuses. **[Update, 2026-12-22](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map)** SR4 replaces this default.
3. **Dynamic lookup.** Refuse character `FUN` arguments to the apply family, `match.fun()`, and `Map`, `Reduce` and `Filter` with strings.
4. **Wrapper tier.** Report the inner function's tier, with a reason naming the wrapper.
5. **Wrapper recognition.** Template comparison or data stamped by the constructor, provided the S9 invariants hold.
6. **Equal selection evidence.** The whole v4 audit except the timestamp, note included.
7. **Promotion onto a nonterminal ID without an audit.** Apply S14. The restart default excludes any committed terminal proof.
8. **RUNNING finish.** Same staleness and lock semantics as today's terminal branch.
9. **Store-only publication telemetry.** Record the status inside the transaction, with no new clocks.
10. **Identity rule.** Stays 7. The store-format gates separate old configs, as in the quantity-step precedent (`inst/design/contracts.md:868-886`).
11. **Workstreams.** `tickets.yml` decides. S2–S6, S9, S10 and S13–S16 change public semantics and take Type 2 first.

## 9. Future obligations recorded

None. v0.3.0 owns every binding item above. On acceptance, update [decisions.md](../decisions.md) and the [pipeline](README.md#strategy-helper-bundles).

## 10. Speculative, non-binding

Possible horizon entries:
- declared data artifacts as a relaxation of D2;
- recursive helpers and package-closure helpers;
- helpers on wrappers;
- recording recommended-package versions;
- environment archival.

H122–H124 already hold shared draws, repeated seeds and same-version detection.

## 11. Contract rule groups affected on implementation

| Rule group | Change |
| --- | --- |
| [Reproducibility and preflight](../contracts.md#contract-strategy-reproducibility) | S2, S4, S5, S9. Tier 2 narrowed. Attach metadata removed. Helpers S7–S8 |
| [Strategy preflight](../contracts.md#contract-execution-preflight) | Helpers argument. Refusals before side effects |
| [Supported surface](../contracts.md#contract-strategy-supported-surface), [decision axis](../contracts.md#contract-strategy-decision-axis) | S9 wrapper admission and recovery, behaviour unchanged |
| [Provenance and recovery](../contracts.md#contract-strategy-provenance) | S3, S11, S13 |
| [Execution identity](../contracts.md#contract-execution-identity) | S6, S12, S16 |
| [Candidate evidence](../contracts.md#contract-promotion-candidate-evidence), [promotion](../contracts.md#contract-promotion-commit) | S6, S13, S14, S17 |
| [Run lifecycle](../contracts.md#contract-persistence-run-lifecycle), [reconstruction](../contracts.md#contract-result-reconstruction), failed-after-fold rule (`inst/design/contracts.md:2097-2104`) | S12, S15 |
| RNG and seed rules (`inst/design/contracts.md:2576-2583,2629-2639`) | S16 |

## 12. Author checks and limits

I read these inputs in full:
- `AGENTS.md` and the RFC cycle;
- all ten named RFC records;
- the WS11 macro plan entries (`macro_plan.md:994-1063`);
- the cited contract groups;
- the composition review, `inputs.R`, `compose.R` and `saved.csv`.

I read and line-checked these code and test paths:
- R: `signal-strategy.R`, `strategy-fn.R`, `determinism.R`, `strategy-extract.R`, `strategy-preflight.R`, `strategy-provenance.R`, `backtest-config.R`, `backtest-runner.R`, `run-registration.R`, `run-finalize.R`, `derived-state.R`, `public-api.R`, `promotion-context.R`, `sweep.R`, `sweep-persistence.R`, `experiment-store-schema.R`, `walk-forward-identity.R`, `walk-forward-inspection.R`, `rng.R`;
- tests: the three tests cited above.

Two relevant observations from the code and prior reviews follow.
- Trusted recovery evaluates before checking the function shape.
- The promotion audit uses `INSERT OR REPLACE` with a wall-clock timestamp.

I ran nothing. Executed facts come from the cited records. I did not read the vignettes beyond the lines cited in earlier records, or the full test suite.
