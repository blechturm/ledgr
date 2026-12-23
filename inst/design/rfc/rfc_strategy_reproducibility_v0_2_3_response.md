# What does ledgr promise when a strategy is reproducible? Response

Role: record, RFC stage 3 (Type 2 response) for WS11 in v0.3.0 (retained v0.2.3 packet).
Status: accepted framing, 2026-12-22, as recorded at [Stage 4](rfc_strategy_reproducibility_v0_2_3_response_review.md). Codex drafted the [brief](../rfc_cycle.md#briefs) for the maintainer.
Authority: design input only. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml) stays paused at WS85. The [accepted helper synthesis](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md) bound at review. See the [subsequent decision](rfc_strategy_reproducibility_v0_2_3_synthesis.md#5-supersession-map).
Authorship: Claude Fable 5.2 (`claude-fable-5-2`), fresh read-only session on `release/v0.3.0` at `28d8053d` plus the untracked [seed](rfc_strategy_reproducibility_v0_2_3_seed.md) and [probe](../../../dev/spikes/strategy_reproducibility/probe_findings.md). Codex wrote the seed. I executed nothing.

Labels used below:
- **[Code]**: source I read at this checkout.
- **[Executed by others]**: recorded output from the probe, the [WS85 review](../ledgr_v0_2_3_spec_packet/ws85_close_review.md) author verification or the Cut 52 checks. I did not reproduce it.
- **[Inference]**: my reasoning from R semantics, not executed.

## 0. Disposition

**SUPPORT_WITH_CHANGES.** The seed frames the problem correctly and its central move is right. ledgr should stop promising that the admitted function means what the author's session meant. It should promise a closed, rebuildable definition and refuse the conflicts it can actually observe.

Six changes are needed before synthesis:
1. Replace the proposed F1 rule with a comparison of fallback targets (finding 2).
2. State the expression rule by position and withdraw the name-collision refusal (finding 3).
3. Treat direct global access as a scope breach and option reads as a disclosed limit (finding 4).
4. Keep one cheap stale-list refusal (finding 7).
5. Keep reachable-only composition (finding 8).
6. Use the default-attached lookup rule instead of base-only (finding 9).

I reject the seed's Section 7 alternative of keeping S2 and S8 with a narrower R subset. Finding 1 gives the reason.

## 1. What ledgr should promise

| Claim | What ledgr stands behind | Standing |
| --- | --- | --- |
| Recorded | The text, providers, direct package versions, parameters, seed and sealed inputs of what ran | Accepted S5, S6, S12 |
| Closed | Free names in the admitted function resolve to its own locals, declared helpers, recorded providers and base. Never to the author's or a recipient's workspace | Finding 4 closes the known breach |
| Rebuildable | One builder makes the executable for first execution, workers, promotion and trusted recovery | Accepted S3 |
| Conditionally deterministic | Unchanged admitted behaviour and effective inputs give the same economics, provided the strategy is a function of `ctx`, `params` and recorded draws. ledgr refuses detected violations and certifies nothing | Findings 4 and 5 |
| Reproduced | Said only of an actual matching rerun | Seed Section 6, agreed |

Not promised:
- agreement with a console call of the author's original closure;
- isolation from process state such as options, locale, files and registered methods;
- numeric identity across machines.

## 2. Findings

**1. The reframing is right, because the stronger S2 promise could not be kept.**
- [Code] Today the two answers differ by construction. First execution registers and calls the author's live closure (`R/backtest-config.R:38-42`, `R/strategy-fn.R:13`, `R/backtest-runner.R:1039-1043`, `R/sweep.R:1732`). Trusted recovery rebuilds through a fresh search (`R/strategy-extract.R:267-281`).
- Accepted S3 removes that gap by itself (synthesis `:123-130`). The seed correctly isolates the disputed part: S2.1's "preserve the same meaning in each scope or refuse" (`:111`).
- [Executed by others] Two Tier 1 cases returned 99 directly and 1 rebuilt (`probe_findings.md:20-21`, `ws85_close_review.md:118-120`).
- [Inference] A case with no name collision shows S2.1 cannot be checked at all. The author defines `summary.lot` at top level and the strategy calls `summary(x)` on a `lot` object. S3 dispatch searches from the calling environment and then the registered methods. Called directly, it finds the workspace method. Rebuilt under `baseenv()` (`R/strategy-definition.R:51-57`), it falls to the default method. The method name never appears in the definition, so `R/strategy-scope.R` has nothing to compare.
- A subset narrow enough to prove equivalence would have to exclude calls to S3 generics, which is most of base R. That is why I reject the narrow-subset alternative.

**2. WS85 F1: compare the two fallback targets. Do not prove argument flow, and do not refuse on mere existence.**
- [Code] The call-site proof records only sites that name the local function (`R/strategy-scope.R:106,114`) and treats that list as complete (`:205-228`). That is the WS85 F1 hole.
- The seed's rule refuses a called formal whenever a same-named callable exists outside it in either scope. It is sound, but it also refuses when both scopes agree, for example any called formal named after a base function.
- Recommended rule: take any call-position name whose local binding is not certainly a function (a formal, a conditional local, a non-function local). Resolve it outside the definition in both scopes exactly as a free call. Refuse when the targets differ or the original binding is unsafe to read. Admit when both reach the same provider, and record it. Admit when both are absent.
- [Inference] This is sound because R's call lookup is lexical and skips non-functions frame by frame. Only the first function found outside can differ between scopes. `Recall`, dispatch and forwarding stop mattering, and the obligation queue can be deleted.
- Effect on witnesses:
  - The recall and dispatch cases refuse through the existing user-function check (`R/strategy-bindings.R:140-146`).
  - The `pick_qty` trap (`tests/testthat/test-strategy-reproducibility.R:665-670`) still refuses.
  - The negatives at `:674-680` become admitted, and fail or resolve identically in both scopes.
  - This removes an inconsistency: `{ min <- 1; min(2, 1) }` refuses at `:674`, while the same shape with `min <- 42` in the enclosure is admitted at `:743-744`.
- Each changed expectation is a revised S18 claim and needs its authority record under `tests/README.md`. The rule must run against the WS85 witnesses and the S18 controls before synthesis binds it.

**3. WS85 F3: state the expression rule by position, and withdraw the collision refusal.**
- [Code] `visit()` treats every symbol as a value lookup (`R/strategy-scope.R:96-97,196-200`), and an unresolved one refuses (`R/strategy-bindings.R:152-158`). [Executed by others] The formula, `quote` and `bquote` cases ran directly and were refused in preparation (`probe_findings.md:22-24`).
- Recommended rule:
  - Value-position symbols directly inside `quote()`, `bquote()` outside `.()`, one-argument `substitute()` and either side of `~` are not lookups. Neither resolve nor record them.
  - Call heads inside `~` stay function lookups under the normal provider rule. [Inference] `model.frame` evaluates `poly(x, 2)` or `lag(x)` in the data and then in the formula's environment, which is the closed scope. An unbound `poly` would fail and a masked `lag` still matters.
  - `.()` contents, defaults and nested functions stay executable. The private-carrier scan stays on all text (`R/strategy-preflight.R:592-593`).
- Synthesis Section 5 accepted "NSE column names that collide with bindings" as a refusal (`:446`). Withdraw it. Under a closed scope the collision cannot reach the admitted function. Keeping the refusal makes admission depend on unrelated workspace contents: a script passes in a fresh session and fails after `x <- 1` at the console.
- [Code] The public path has the mirror defect today. An otherwise unresolved name becomes Tier 2 when a same-named global exists (`R/strategy-preflight.R:295-298,796-805`).
- Late failure is acceptable here. [Inference] An operand missing from the data resolves in the closed scope to a strategy local or a base value such as `pi`, or it errors. It never reads the author's or a recipient's data, so D2's purpose holds for what ran.
- List the skipped names in the preflight result as "expected from data", so the author sees what was not inspected.
- Limits:
  - Formula specials that a package parses but never evaluates will refuse as unresolved calls.
  - Data-masking calls without quoting syntax (`subset`, `with`, dplyr verbs) stay refused when names are unresolved, as today.
  - The 588-input corpus has no formula case (`ws85_close_review.md:56`), and I did not count data-masking calls. The size of either cost is unknown.

**4. Ambient inputs: global access and option reads break different promises.**
- Direct global access breaks the Closed claim. `.GlobalEnv$x` in a rebuilt function reads the recipient's workspace, which the seed's own Section 4 forbids.
- [Code] `globalenv`, `pos.to.env` and `.GlobalEnv` appear in neither refusal list (`R/determinism.R:7`, `R/strategy-preflight.R:422-430`), although `as.environment` and `topenv` do. Base names pass resolution unexamined (`R/strategy-bindings.R:160`).
- [Executed by others] Both ambient cases were Tier 1 and returned 2 then 7 (`probe_findings.md:25-26`). Refuse them, as the seed proposes.
- Refusing `getOption()` is fine, but it is a spelling list. [Inference] `options()` and `.Options` read the same state and are missing from the seed's list. Add them, or call the list illustrative.
- The larger exposure is indirect, and finding 3 enlarges it by admitting formulas. [Inference]:
  - `lm()` and `model.frame()` read the `na.action` and `contrasts` options;
  - `sort()` and `order()` on character ids follow the collation locale;
  - date formatting follows the time zone;
  - `options(warn = 2)` changes `tryCatch` paths.
- [Code] ledgr's own code avoids collation with `method = "radix"` (for example `R/strategy-preflight.R:248-249`). Strategies get no such protection.
- Name these in the disclosed limit, with the explicit-argument remedy. Recording them beside `R_version` in existing run provenance (`R/strategy-provenance.R:165-167`), outside identity, is a maintainer option. I would only disclose in this cycle.

**5. The labels users read still claim reproducibility.**
- [Code] The internal path reports the option and global cases as Tier 1 with the reason "Strategy is self-contained under static preflight." (`R/strategy-definition.R:123-127`). That statement is false for both.
- The contract says "Strategy reproducibility is tiered" and defines Tier 2 as not "fully replayed", which implies Tier 1 is (`inst/design/contracts.md:2439-2448`).
- The vignette heads Tier 1 "Self-Contained" (`vignettes/reproducibility.qmd:251-263`). The printed record says `Reproducibility: tier_1` (`R/strategy-extract.R:301`).
- The seed keeps the tier interface and asks to describe a pass as what ledgr inspected. I agree, and suggest defining the tiers as recoverability classes:
  - Tier 1 rebuilds from stored text and R-distributed providers;
  - Tier 2 also needs recorded direct packages or contains detected ambient draws;
  - Tier 3 is refused.
- Change the display label. Renaming the stored `reproducibility_level` column could ride the S17 store bump. That is a maintainer choice.

**6. "Try the admitted function" has no access path yet and cannot count as a control.**
- [Code] The experiment stores the author's closure (`R/experiment.R:376-378`), and scheduled strategies carry an attribute and class (`:347-350`).
- [Code] No vignette reads `exp$strategy`. The tutorial calls the original function (`vignettes/strategy-authoring-tools.qmd:207-211`).
- [Code] `ledgr_pulse_snapshot()` takes a snapshot, universe and features, not an experiment (`R/pulse-snapshot.R:79-89`).
- Synthesis should say whether the documented path is the existing `strategy` field once S3 stores the built closure, or a new accessor. I recommend the field, which adds no export against WS11b. It must return a plain `function(ctx, params)` for function, composed and signal kinds.
- The step is advice. An author who skips it is protected only by refusals, so synthesis should not count it as mitigation for findings 2 to 4.
- I agree with the seed that there should be no automatic comparison run.

**7. Stale list: the list is authoritative, but keep one observed refusal.**
- In the seed's own step 3, re-sourcing leaves the old list entry. A console call of `strategy` then uses the new helper and the run uses the old one, with no notice. That is the seed's opening question answered silently, in the most ordinary edit loop.
- D1 requires that preflight "explain missing, stale and conflicting bindings before a run" ([decisions](rfc_strategy_helper_bundles_v0_2_3_maintainer_decisions.md) `:21-22`). Dropping all comparison would supersede D1, not only S8.
- Recommended check, at construction and for each listed name: if the root's or a listed function's original enclosure holds an ordinary function binding of that name whose definition differs from the entry, refuse with S8's "rebuild the list" (`:183`).
- Inspect binding flags first and read nothing unsafe (S2.3). Compare with the existing definition comparator (`R/strategy-definition.R:47-49`).
- Drop "and resolved dependencies" from S8 `:183`. Checking every listed name already catches a changed nested helper without comparing graphs.
- Cost: running an entry that deliberately differs from a same-named workspace function means removing or renaming that binding first. Refusing versus only reporting is a maintainer tradeoff. I lean to refusal, because a report is skipped as easily as the pulse test.

**8. Keep reachable-only composition.**
- None of the three observed failures concerns helper selection, and the seed offers no evidence for the change. Its own sentence holds: removing stale-binding comparison does not require sharing more.
- Costs of composing every listed function:
  - **Requirements.** S12 turns each qualified package in the admitted text into an exact requirement on every host (`:236-245`). An unused helper could block a worker or a recipient's recovery.
  - **Identity.** S6 calls the digest the effective strategy identity (`:150`). An edit to a helper the strategy never calls would change it. Promotion would warn and same-ID repeats would refuse for unchanged behaviour. D1 expects one list reused across strategies (decisions `:18-20`), which maximises this.
  - **Speed.** S10 defines each helper inside the function on every call (`:210-217`, cost at `:454`). Allocations per pulse would scale with list length instead of use. Nothing is measured, and the maintainer requires no speed regressions (`macro_plan.md:2953-2955`).
- What it would buy: [Inference] the only silent reachability miss I can construct is a helper that is an S3 method for a base generic, reached by dispatch and never named. Reachable-only drops it and the default method runs.
- S7 already reports unused names (`:173`). Make that report say an unused name is not composed. Helpers as methods would need a separate, explicit rule.
- The seed's "reject helper names colliding with reserved providers" is undefined, and S18 requires a base-named helper witness (`:361`). Define "reserved" as syntax names, operators, `ctx`, `params` and ledgr exports, or withdraw that witness explicitly.

**9. Lookup: default-attached packages unqualified, everything else qualified.**
- The seed allows only base unqualified, so `sd`, `median`, `quantile` and `head` would need `stats::` or `utils::`.
- [Code] A grep of the vignettes for eight such names found 13 unqualified uses in 8 files. This is a file-level count over a partial name list, not a strategy count, and it excludes tests.
- The ambiguity S3 guards against lies in packages a fresh session does not attach. [Executed by others] mgcv and nnet both export `multinom` (synthesis `:90`).
- [Code] A name missing from the cached prefix falls back to a walk over every recommended package (`R/strategy-bindings.R:58,61`, `R/strategy-preflight.R:777-790`). That walk loads each one (`:742-749`), which WS85 noted as a side effect (`ws85_close_review.md:82`).
- Recommended rule: unqualified names resolve only through ledgr exports and the seven default-attached packages in default order. That is the prefix already cached at `R/strategy-bindings.R:48-56`. Everything else needs `pkg::fn`, recommended packages included.
- Unqualified `multinom` then refuses with a qualified remedy, and S18's provider witness becomes a qualified pair.
- Keep recording and verifying the map. Observed masks keep refusing (`R/strategy-bindings.R:162-164`).
- Relative to the WS85 code this is a deletion. It keeps ordinary statistics unqualified and stops preflight loading unrelated packages.

**10. Passive inspection needs one sentence the seed omits.**
- [Code] Preparation calls `loadNamespace()` for qualified packages (`R/strategy-bindings.R:73,85`, `R/strategy-definition.R:112-118`). Namespace hooks therefore run inside preflight and construction. S12 needs loaded versions at construction (`:238`).
- Synthesis should state it outright:
  - preflight and construction may load directly qualified packages;
  - they never call the strategy, source files, force promises or read active bindings;
  - text-only inspection loads nothing (S11 `:226`).

## 3. Answers to the seed's Section 7

1. **Is a controlled first execution plus targeted refusals enough?** Yes, as the promise in Section 1. The differences too dangerous to permit are those where an observed original binding and the closed scope would give different values:
   - a user mask of a provider, already refused;
   - a differing call fallback (finding 2);
   - a stale listed helper (finding 7);
   - direct global access (finding 4).

   Differences ledgr cannot observe are disclosed, not refused: workspace S3 methods, registered methods, options and locale.
2. **Which lookup and expression rules?** Finding 9 for lookup, finding 2 for called locals, finding 3 for expressions. A late failure is acceptable when the closed scope can only error or resolve identically in both scopes. It is not acceptable when an observed binding shows the two scopes would return different values.
3. **Should an explicit list override stale lexical bindings? Is sending unused helpers acceptable?** The list should win, with a refusal when a same-named live function differs (finding 7). Sending and hashing unused helpers is not worth its cost (finding 8).
4. **What must authors and recipients see?** Three separately labelled things:
   - the exact admitted text with its kind and digest;
   - the providers, direct package versions and R version, with the named limits from finding 4;
   - rerun evidence, which today does not exist and should be shown as absent, never implied by a tier (finding 5).

## 4. Implications for the accepted helper design

| Accepted item | Under this response |
| --- | --- |
| S1, S3, S5, S6, S9, S11 to S17, D2 to D9, U1 to U3 | Unchanged. The S3 map shrinks (finding 9). S6 stays an effective identity (finding 8) |
| S2.1 | Replace "same meaning in each scope or refuse" with a closed scope plus refusal of observed conflicts (finding 1) |
| S2.2, Section 8 item 2, S10 `:221` | Replace the certain-local proof with the fallback comparison (finding 2) |
| S2.4, S18 providers | Default-attached rule and a qualified `multinom` pair (finding 9) |
| S4 | Unchanged. Add direct global access, and name the option and locale limits (finding 4) |
| S7, S8, D1 | Reachable-only kept. Stale comparison by name and definition only. D1 intact (findings 7, 8) |
| Section 5 `:446` | NSE collision refusal withdrawn (finding 3) |
| S18 MASK-1 | Add the recall and dispatch witnesses. Reclassify `test-strategy-reproducibility.R:674-680`. Keep the proven-argument control |
| Contracts | Reword the tiers and limits (`inst/design/contracts.md:2439-2448,2526-2530`) and the provenance label (finding 5) |
| WS85 F2 | Independent of this cycle and still due |

Constraints the brief asked to preserve:
- **Causal APIs.** Untouched. Admitting formulas proves nothing causal about their data, as D2 already discloses.
- **Deterministic economics.** S17 parity is unchanged for admitted behaviour. Finding 4 newly refuses some strategies and findings 2 and 3 newly admit others. Neither changes the economics of a strategy admitted on both sides.
- **Run idempotence.** Unaffected. Composing every listed helper would add identity churn (finding 8).
- **Passive inspection.** Needs the statement in finding 10.
- **One fold.** The built closure is called from the same sites (`R/backtest-runner.R:1043`, `R/sweep.R:1732`). Nothing here adds a branch.
- **Speed.** Nothing here is measured. Findings 2 and 9 remove preparation work, and nothing touches the fold path. [Executed by others] Preparation took 1,117 microseconds against 2,575 for the old preflight, explicitly without a speed claim (`dev/bench/v0_2_3_cut52_helpers/README.md:125-130`).
- **Pre-CRAN.** No migration or reader is implied. Any label rename rides the planned bump.

## 5. Evidence limits

- I ran nothing. Every behavioural statement marked [Inference] needs execution before synthesis binds it. The main ones:
  - the workspace S3 method case in finding 1;
  - the soundness of the comparison rule in finding 2;
  - formula evaluation in the closed scope in finding 3;
  - the option and locale reads in finding 4.
- The probe covers eight direct calls on one Windows host with a stub context. It involves no store, fold, worker, trusted recovery or timing (`probe_findings.md:6-10`).
- The corpus classification covers 588 literal definitions with 41 new refusals: 38 observer writes, one string callback and two examples (`dev/bench/v0_2_3_cut52_helpers/README.md:109-117`). It holds no formula, option or global-access case. The refusal and admission rates of every rule above are therefore unknown.
- The vignette count in finding 9 is a grep, not a parse.
- Read in full:
  - `AGENTS.md`, the RFC cycle, the seed, the probe and its findings, the WS85 review, synthesis revision 2 and decisions D1 to D6;
  - `R/strategy-scope.R`, `R/strategy-bindings.R`, `R/strategy-definition.R`, `R/strategy-preflight.R`, `R/strategy-extract.R`, `R/strategy-provenance.R`, `R/strategy-fn.R` and `R/determinism.R`.
- Read in part:
  - the contract's reproducibility and preflight groups;
  - `R/experiment.R`, `R/backtest-config.R`, `R/backtest-runner.R`, `R/sweep.R`, `R/parallel-workers.R` and `R/pulse-snapshot.R`;
  - the two WS85 test blocks, the Cut 52 README and `corpus-85.csv`;
  - macro plan WS11 and the Cut 52 performance requirement.
- Not read:
  - the Cut 52 ticket bodies, decisions D7 to D9, the earlier responses and final reviews;
  - the composition spike, the horizon entries and the rest of the test suite.
