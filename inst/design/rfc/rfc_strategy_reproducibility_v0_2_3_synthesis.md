# What does ledgr promise when a strategy is reproducible? Synthesis

Role: record, RFC stage 7 (decision synthesis) for WS11 in v0.3.0, retained v0.2.3 packet.
Status: accepted 2026-12-22. The maintainer accepted the [focused verification framing and corrected synthesis](rfc_strategy_reproducibility_v0_2_3_final_review.md#confirmation) after the [Stage 8 corrections](#15-revision-note). Codex drafted the briefs for the maintainer ([briefs](../rfc_cycle.md#briefs)).
Authority: Sections 1, 3 (SR1–SR11), 5–8, 11 (cut defaults) and 12 bind pending v0.3.0 work. Only the changes in [Section 5](#5-supersession-map) supersede the [accepted helper synthesis](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md). [Section 16](#16-supported-r-evaluation) amends the scope of Sections 1 and 3 at WS85 close. See [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml) for implementation status. The [contracts](../contracts.md) still describe the package as built.
Authorship: Claude Fable 5.2 (`claude-fable-5-2`), fresh read-only session on `release/v0.3.0` at `28d8053d` plus working files. I executed nothing. The Stage 8 corrections come from the same model in a later fresh read-only session on the same checkout. That session executed nothing either.

**Stages and rotation.** The cycle ran these stages, all on 2026-12-22:
- [seed](rfc_strategy_reproducibility_v0_2_3_seed.md) (Codex);
- [Type 2 response](rfc_strategy_reproducibility_v0_2_3_response.md) (Claude Fable 5.2);
- [response review](rfc_strategy_reproducibility_v0_2_3_response_review.md) with an [executed probe](../../../dev/spikes/strategy_reproducibility/response_review_findings.md) (Codex);
- [seed v2](rfc_strategy_reproducibility_v0_2_3_seed_v2.md) (Codex);
- [Stage 6 decisions R1 and R2](rfc_strategy_reproducibility_v0_2_3_maintainer_decisions.md);
- [Stage 8 final review](rfc_strategy_reproducibility_v0_2_3_final_review.md) of this synthesis's original draft (fresh Codex agent), verdict CHANGES_REQUIRED.

There was no separate research stage; the [first probe](../../../dev/spikes/strategy_reproducibility/probe_findings.md) served as executed input. The same model wrote the response, this synthesis and its Stage 8 corrections, in separate sessions. Rotation holds against the Codex-authored seed v2 and Stage 8 review. Stage 8 reproduced both probes and added direct checks. It ran no revised analyser, so the checks in [Section 8](#8-evidence-owed-before-freeze) remain owed.

Labels used below:
- **[Code]**: source I read at this checkout.
- **[Evidence]**: recorded output that someone else executed. I did not reproduce it. An item marked Stage 8 is a direct check recorded in the final review, outside the committed runner.
- **[Inference]**: my reasoning from R semantics or code reading. Not executed.
- **[Decision]**: binds on acceptance.

R1 and R2 are the Stage 6 decisions. SR1 to SR11 are this synthesis.

## 0. Disposition

**Adopt the seed v2 contract, with the changes in Section 3.** ledgr stands behind the definition it admitted, not behind what the author's R session would have meant. It records that definition, builds it once into a closed scope, runs it from the first execution, and refuses the conflicts it can observe. It names the dependencies it cannot observe and leaves them with the researcher. "Reproduced" is said only of a fresh execution whose compared results matched.

This serves the core workflow better than the accepted S2 and S8 equivalence duties because those duties could not be kept and cost ordinary research code:
- **[Evidence]** A strategy that both the public path and the WS85 analyser called Tier 1 bought two shares in the author's session and one after recovery, under matching hashes. The cause was a workspace S3 method whose name never appears in the strategy (`response_evidence/scope.csv:2`, `author.csv:2`, `reader.csv:7`).
- **[Evidence]** The same analyser refused `stats::lm(y ~ x, data = d)`, including the version with explicit contrasts that keeps the trade stable (`author.csv:6-7`).

The pending design therefore refused the remedy and admitted the hazard.

Acceptance includes two judgments beyond the earlier cycle records.
1. I bound D2's detection duty at model-data names in formulas (SR5).
2. I require the R1 comparison to ignore source references (SR7). The draft rested this on code reading. Stage 8 executed it and found the normalization necessary.

The draft carried a third point. It read R1 as covering composed helpers only and left unused list entries uncompared. Stage 8 found that reading narrower than R1. It is withdrawn, and SR7 now checks every listed name ([revision note](#15-revision-note)).

## 1. The contract

> ledgr records the strategy it ran, the declared inputs and requirements, and the results alongside the sealed research data. You can inspect the record without executing research code. With the required software you can explicitly recover the strategy. Given the same effective inputs and deterministic strategy behaviour, ledgr produces the same economic results.

| Claim | What ledgr stands behind | Source |
| --- | --- | --- |
| Recorded | Exact text, kind, providers, direct package versions, parameters, actual seed and sealed inputs of what ran | S5, S6, S12, unchanged |
| Closed | Free names in the admitted definition resolve to its own locals, reachable declared helpers, recorded providers and base. Never to the author's or a recipient's workspace. The claim covers lexical lookup in the admitted text. Method dispatch is outside it (SR8) | SR3 to SR6 |
| Rebuildable | One builder makes the executable for first execution, workers, promotion, walk-forward and trusted recovery | S3, unchanged |
| Conditionally deterministic | Unchanged admitted behaviour and effective inputs give the same economics, provided the strategy is a function of `ctx`, `params` and recorded draws. ledgr refuses detected violations and certifies nothing | S17, SR6, SR8 |
| Reproduced | Said only of a fresh execution on a new ID whose results were compared with the original and matched. A comparison can also find a difference | SR1 |

Not promised:
- agreement between the admitted definition and a console call of the author's original function;
- isolation from process state: options read indirectly, locale, files, and methods found by dispatch, whether registered or defined in the running session's workspace;
- that a passing preflight means anything beyond what ledgr inspected;
- freshness of a helper list beyond the direct check in SR7;
- numeric identity across machines, R versions or rebuilt packages.

## 2. What the evidence shows

All rows are **[Evidence]**: executed by Codex on one Windows host with R 4.6.1 and synthetic inputs. Rows marked Stage 8 are direct checks by the Stage 8 reviewer on Windows with R 4.6.1. They are recorded in the [final review](rfc_strategy_reproducibility_v0_2_3_final_review.md) and are not part of the committed runner.

| Observation | Record | Bears on |
| --- | --- | --- |
| Four of eight chosen public author-to-reader reruns changed fills under matching source and config hashes. The explicit controls held | `response_review_findings.md:21-29`, `author.csv`, `reader.csv` | SR1, SR8 |
| Workspace method: direct 2, built 1, Tier 1 on both paths. Registering a method later moved the same built function from 1 to 7 | `scope.csv:2`, `registered.csv:2` | SR1, SR8 |
| Stage 8: dispatch inside package code found a workspace method. A Tier 1 prepared function calling `stats::mad()` on a classed object returned 1, then 7 with a global `median.lot` defined, then 1 after its removal. Nothing was registered. A direct `stats::median` call in a separately prepared function stayed at 2.5 | final review `:29-46` | SR8 |
| WS85 F1 witnesses: 99 direct, 1 built, Tier 1 | `probe_findings.md:20-21`, [WS85 review](../ledgr_v0_2_3_spec_packet/ws85_close_review.md) `:118-120` | SR4 |
| Called formal: same base fallback 1 and 1; private mask 9 and 1; absent on both sides errors twice; a `median` fallback needs the `stats` binding supplied; a handled error hides 2 against 1. Zero reads of active and lazy bindings | `scope.csv:4-7,10`, `fallback.csv:2-7` | SR4 |
| WS85 refused ordinary and explicit-contrast models. Present data wins. A missing column read 9 from the workspace directly and errored when built. A missing `pi` column silently became base pi. A call head in a formula needs its provider. `~.GlobalEnv$x` was Tier 1 and read 2 then 7 | `probe_findings.md:22-24`, `author.csv:6-7`, `scope.csv:12-18`, `column.csv` | SR5 |
| `quote(no_column)` behaved identically everywhere. `bquote` interpolation read the workspace directly and errored when built | `scope.csv:19-21` | SR5 |
| Stage 8: a locally rebound `quote` around a direct option read passed current Tier 1 preparation and returned 2 then 7 on the same built closure | final review `:61-76` | SR5, SR6 |
| Six direct forms of global and option access read 2 then 7 on the same built function. The parameter control stayed at 2 | `probe_findings.md:25-27`, `scope.csv:24-27,34-35` | SR6 |
| Indirect state changed results. `digits` and contrasts moved fills on the public path, and their explicit controls held. `na.action` and collation changed scalar results only: a residual count in a hand-fed build and an order index. No trade was measured for those two. Radix order held as a scalar | `author.csv:5-8`, `reader.csv:2,4-6`, `scope.csv:28-33` | SR8 |
| Stage 8: with `na.action = stats::na.omit` the residual length stayed at 2 under both settings. This is a scalar and no trade. The runner has no explicit missing-data control | final review `:78-86`, `response_review_probe.R:166-175,195-201,269-284` | SR8 |
| A same-text wrapper hid a changed private leaf: listed 2, live 7, no direct conflict | `helpers.csv:2-3` | SR7 |
| Stage 8: a braced helper re-sourced with source retention on, and then changed only in its comment, compared unequal in both cases under the bare comparator and equal in both after `utils::removeSource()` on both definitions | final review `:101-105` | SR7 |
| One unknown name loaded 19 namespaces. The three admitted literals of 509 with a non-ledgr provider all use `stats` or `utils` | `providers.csv:4`, `corpus.csv:2-4`, `sizes.csv` | SR3 |
| Stage 8: the 639 captured literals hold eight `getOption` uses (four Tier 1, three Tier 2, one Tier 3), one `.GlobalEnv` use (Tier 3) and no `~` | final review `:48-59` | SR5, SR6 |
| `ex$strategy` returned 2 where the built function returned 1 | `author.csv:2` | SR2 |
| Text-only inspection left `dplyr` unloaded and returned no closure | `inspection.csv:2` | SR10 |

Limits of this evidence:
- No rule in Section 3 has run as an analyser. The `base` and `supplied` columns are hand-fed builds of refused code. They show R lookup, not admission (`response_review_findings.md:31-34`).
- The corpus holds no formula case (WS85 review `:56`; Stage 8 found no `~`). It does hold direct ambient reads, counted in the Stage 8 row above. **[Inference]** SR6 newly refuses the seven that the scanner placed in Tier 1 or Tier 2. No revised rule has run on the corpus, so the refusal and admission rates of the new rules are unknown.
- **[Code]** The three examples Stage 8 cites are failure-then-restart controls. A process option makes the first attempt fail or interrupt, and the same experiment then completes under the same run ID (`helper-workloads.R:335-349`, `test-fold-core.R:659-670` and `test-strategy-outputs.R:242-256` in `tests/testthat/`). I did not classify the other uses.
- Stage 8 reproduced both probes and all eleven CSVs (final review `:99`). Each of its direct checks is a single observation.
- No worker, cross-host or timing claim.

## 3. Decisions

All items are **[Decision]** unless labelled.

**SR1. The admitted definition is the strategy.**
- From the first execution ledgr runs the definition built at construction: stored text, recorded providers and reachable declared helpers, closed over base. S3 already requires one builder.
- This cycle removes the competing duty to preserve "the same meaning in each scope or refuse" (S2.1, synthesis `:111`). A console call of the author's function may differ. ledgr refuses the differences it can observe (SR3 to SR7) and names the ones it cannot (SR8).
- Vocabulary for contracts, help and teaching:
  - *recorded* means what ran is stored;
  - *recoverable* means it can be rebuilt under stated requirements;
  - *reproduced* means a fresh execution on a new ID was compared with the original and the results matched. A comparison can also find a difference, as four of the eight Stage 4 reruns did.
- Reusing a completed ID returns recorded work and proves no replay. No reproduction service is added.

**SR2. Try the admitted function on a pulse.**
- Once S3 is active, `ex$strategy` holds the admitted closure (synthesis `:126`). Teach `ex$strategy(pulse, params)` with a matching `ledgr_pulse_snapshot()`.
- The field must be directly callable as `function(ctx, params)` for function, composed and signal kinds. No new export, and no experiment method on `ledgr_pulse_snapshot()` (`R/pulse-snapshot.R:79-89`).
- **[Code]** Today the field holds the supplied function (`R/experiment.R:376-378`). Do not teach it as the admitted one before activation.
- This is advice for one decision. It is not a control and does not count as mitigation for SR4 to SR7. ledgr never runs the original and the built function against each other: that could consume draws or cause side effects.

**SR3. Lookup.**
1. Unqualified names resolve, in order, through:
   - locals and formals;
   - reachable declared helpers in the S10 shape;
   - ledgr exports;
   - the fixed list `stats`, `graphics`, `grDevices`, `utils`, `datasets`, `methods`, `base` (`R/strategy-preflight.R:766`), independent of what the session has attached.

   Everything else needs `pkg::fn`, recommended packages included.
2. Remove the walk over the remaining priority packages from admission (`R/strategy-bindings.R:58,61` into `R/strategy-preflight.R:777-790`). An unknown name refuses without loading anything.
3. Keep S3 as written: record the non-base providers, build from the record, verify, never search again, never substitute.
4. Keep refusing observed conflicts on names the definition uses. The original scope binds:
   - a different function than the admitted provider (masks, including attached packages and operators);
   - a user function (an undeclared helper);
   - user data (D2);
   - an active binding or unforced promise, which is refused unread (S2.3).

   Attaching a package without using a conflicting name is no refusal.

**SR4. A call that might leave the definition is checked where it would land (WS85 F1).**
- **Scope.** A name in call position whose binding inside the definition is not certainly a function at that use: a formal, a conditionally assigned local, a local assigned a non-function, or a name assigned only later.
- **Reasoning.** **[Inference]** R's call lookup skips non-function bindings frame by frame. Inside the definition both scopes run the same code. Only the first function found outside the definition can differ.
- **Rule.** Check such a name additionally as a free call under SR3, after continuing outward through the definition's own frames. There is one relaxation: a name absent in both scopes is admitted.
  - The same verified function on both sides is admitted. Record a non-base provider, because the build fails without it (`scope.csv:7`).
  - Absent on both sides is admitted. The call fails identically in both (`scope.csv:6`).
  - Everything else refuses, with a rename or qualify remedy: a different function, a user function, an unsafe binding.
- Compare against the verified export by function identity, never by environment label (`fallback.csv:5`).
- **Still certain without this check:** an unconditional `name <- function(...)` before first use that is never rebound to a non-function (synthesis `:113`).
- **Withdrawn:** proof of arguments at call sites and the obligation queue (`R/strategy-scope.R:42-52,205-228`). **[Inference]** `Recall`, dispatch into a local method and forwarding then need no special case.
- **Value position is unchanged.** The value-position bullet of S2.2 stays (synthesis `:115`).
- **Effects.** **[Inference]**
  - Both WS85 F1 witnesses and the error-handler witness refuse through the enclosing user function.
  - The agreeing cases the WS85 code refused become admitted (`scope.csv:4,8,9`), as does `weights <- weights(params)`.
- **Cost.** A called formal refuses when its fallback outside the definition is a user function, a different function than the verified provider, or an unsafe binding. It refuses even when every call passes a function. Rename the formal. A formal that only shares its name with the same verified function on both sides is admitted.

**SR5. Formulas and quotation are read by position (WS85 F3).**
1. **Model-data names.** A symbol in value position on either side of `~` is expected from the model's data. Do not resolve it, record it or compare it with the workspace. List these names in the preflight result as not inspected.
2. **Executable parts of a formula stay inspected:** call heads (providers, masks, forbidden calls, SR6), qualified packages and nested function literals. A call head needs its provider (`scope.csv:18`). There is no blanket exemption inside `~`.
3. **Literal text.** Only the `expr` operand of base `quote()` or base `bquote()` contains no lookups. The name alone does not establish that. The call must be spelled `base::`, or be an unqualified name that has no binding in the definition's own frames or among reachable helpers and resolves to base under SR3.
   - Any other call named `quote` or `bquote` is an ordinary call with ordinary arguments: a local, a formal, a helper, a mask or an uncertain binding under SR4. **[Evidence]** Stage 8 rebound `quote <- function(x) x` around a direct option read. Current Tier 1 preparation admitted it, and the same built closure returned 2 then 7 (final review `:61-76`).
   - Inside base `bquote()`, the contents of `.()` and `..()` are ordinary code (`scope.csv:20-21`). So is every other argument, `splice` included.
   - A supplied `where` still refuses, as today (`R/strategy-preflight.R:564-575`).
4. **All text, including items 1 and 3,** keeps the private-carrier scan (`R/strategy-preflight.R:592-593`) and refuses the names `.GlobalEnv` and `.Options` (`scope.csv:15`).
5. **No schema inference,** no simulated model evaluation and no check for a column that shares a name with a base value. The researcher owns the column check.
6. **Unchanged limits.**
   - Data-masking arguments without quoting syntax refuse on unresolved names, as the public path does today. Examples are `subset()`, `with()`, dplyr verbs, and `weights = w` in `lm()`. The remedy is an explicit reference such as `d$w`.
   - A formula special that a package parses but never evaluates refuses as an unresolved call unless qualified.
   - ledgr promises no general support for package-specific evaluation.

Why this is safe enough:
- **[Evidence]** A missing column read the workspace in a direct call and errored when built (`scope.csv:13`). The built function cannot capture the author's or a recipient's data.
- **[Evidence]** A missing column named like a base value binds that value silently (`scope.csv:16-17`). The result is stable and differs from the console. This is a modelling error that plain R has too, not a reproduction failure. Teach it.

D2 stands. Its duty is to refuse *detected* implicit data. A model-data name is outside detection, and the closed build is what keeps D2's purpose.

**SR6. Direct reads of the workspace or of R options refuse in [supported R code](#16-supported-r-evaluation) (R2).**
- Refuse `.GlobalEnv`, `globalenv()`, `pos.to.env()`, `getOption()`, `options()` and `.Options`. This covers unqualified and `base::` spellings in bodies, defaults, nested functions, formulas and interpolations. It also covers every argument that is not a literal operand under SR5 item 3, such as the arguments of a shadowed `quote`.
- Name the reference and point to `params`. Refuse before fingerprinting, registration or any side effect.
- R2 binds the option forms. Global access breaks the Closed claim, because a rebuilt function would read the recipient's workspace.
- This is a closed list of spellings beside the existing ones (`R/determinism.R:7`, `R/strategy-preflight.R:420-437`). It is not a sandbox. Adding a spelling needs an observed case and a maintainer disposition.

**SR7. The explicit list is authoritative; only what is reachable travels (D1, R1).**
1. Keep S7, S10 and S8 apart from one clause (Section 5).
   - Compose, hash, disclose and require only reachable definitions.
   - Report unused names as not composed. They are still checked under item 2.
   - Do not discover methods by dispatch. A listed function reached only as an S3 method is unused.
2. **R1 as a check on every listed name, reachable or not.** Resolve each listed name with the safe lookup (`R/strategy-bindings.R:4-39`) from the original scope of the root and of each listed definition (response `:112`).
   - Absent: the declaration supplies it (synthesis `:181`).
   - A function with the same executable definition: the entry stands, and is composed if reachable.
   - A function with a different definition: refuse construction. Name the helper and advise rebuilding the list or renaming the intended version. This covers a stale entry, used or not, and an entry that would shadow a different function the definition actually resolves to.
   - An active binding or unforced promise: refuse unread.
   - Example: the root calls only `score`, the list holds `score` and `allocate`, and the author visibly redefines `allocate` without rebuilding the list. Construction refuses. Once the list is rebuilt, `allocate` passes, stays out of the composition and leaves identity and requirements unchanged.
3. **Same executable definition.** Check function kind first. A visible primitive always conflicts with a listed plain closure (S7). Only for two closures, compare formals and body after removing source references only, as S5 does (`R/strategy-definition.R:93-94`). A comment-only edit, or re-sourcing an unedited script, is not a conflict. The bare comparator at `:47-49` keeps source references. **[Evidence]** Stage 8 re-sourced one braced helper with source retention on, then changed only its comment. The bare comparator returned unequal in both cases. After `utils::removeSource()` on both definitions it returned equal in both (final review `:101-105`). The normalization stays.
4. **Not compared:** enclosing environments, resolved dependencies or addresses. **[Evidence]** A same-text wrapper with a changed private leaf passes (`helpers.csv:2`). ledgr claims no freshness and never substitutes the workspace function.
5. **Where it applies.** Preflight reports the conflict and construction refuses. Recovered code re-admits without a list (S11).

R1 says a listed helper. The check therefore covers every listed name, while composition, identity and requirements keep the reachable set. The draft exempted unused entries on my own reading. Stage 8 found that narrower than R1, and a narrower rule would need an explicit maintainer change to R1. One lookup serves all names, so an unused entry that shares its name with a different visible function, a package function included, refuses as a used one does.

**SR8. Limits ledgr names and does not police.**
- **Methods found by dispatch.** The builder closes lexical lookup only (`R/strategy-definition.R:51-57`).
  - A workspace method is invisible to a generic the built function calls directly. `summary.lot` gave 2 directly and 1 built (`scope.csv:2`).
  - Dispatch inside package code still finds a method defined in the workspace of the session that runs it. **[Evidence]** Stage 8 called `stats::mad()` on a classed object. It returned 1, then 7 with a global `median.lot` defined, then 1 after its removal, with nothing registered (final review `:29-46`).
  - A method registered later changes the same built function (`registered.csv:2`).
- **Options read indirectly:** `digits`, contrasts, `na.action`, warning level.
- **Locale:** collation, and **[Inference]** time zone and date formatting.
- **A model column that is missing** and shares a name with a base value.
- **Helper freshness** beyond SR7.
- **Software:** same-version rebuilds, transitive packages, recommended-package versions, R and numeric libraries (S12).
- **Names built at run time** and the other routes already listed in the contract (`inst/design/contracts.md:2510-2519`).

Teach the explicit-argument remedies, and say what each control showed:
- explicit `digits` and explicit contrasts kept fills equal on the public path (`author.csv:7-8`, `reader.csv:4-5`);
- `method = "radix"` held a scalar order under changed collation (`scope.csv:33`). No trade was measured;
- an explicit missing-data policy has no control in the runner. **[Evidence]** Stage 8's direct check with `na.action = stats::na.omit` held the residual length at 2 under both settings (final review `:78-86`). No trade was measured.

There is no process fingerprint, no option capture and no sandbox.

**SR9. Tiers are preflight findings.**
- Keep `tier_1`, `tier_2`, `tier_3`, the Tier 3 refusal and the stored `reproducibility_level` spelling.
- Define them by what recovery needs:
  - Tier 1 rebuilds from stored text with ledgr and R-distributed packages;
  - Tier 2 also needs recorded direct packages or contains detected ambient draws;
  - Tier 3 is refused.
- Change what users read. **[Code]** Three places claim more than was inspected:
  - "Strategy is self-contained under static preflight." (`R/strategy-definition.R:127`);
  - the printed `Reproducibility` label (`R/strategy-extract.R:301`);
  - the "Self-Contained" heading (`vignettes/reproducibility.qmd:251-263`).
- A pass is described as what ledgr inspected. No tier implies a matching rerun.

**SR10. Passive inspection.**
- Preflight, construction and trusted recovery may load the fixed R providers and directly qualified packages. Namespace hooks can run.
- They never call the strategy, source a file, force a user promise or read an active binding.
- Text-only inspection of runs and saved sweeps parses nothing, evaluates nothing and loads nothing.

**SR11. Late failure.**
- An undetected dependency that fails during execution takes the normal failure path.
- ledgr never retries against the author's session, never fills missing targets and never publishes success.
- Known Tier 3 cases still refuse before execution.

## 4. Consequential rejections

- **Keeping S2 and S8 with a narrower R subset, or patching the call-site proof for `Recall` and dispatch** (seed Section 7; WS85 F1's proposed fix).
  - The dispatch case offers no name to compare, and Stage 8 and WS85 each found another bypass.
  - A subset without S3 generics excludes most of base R.
  - The proof also refuses cases that agree in both scopes (`scope.csv:4,8,9`).
- **Refusing a called formal whenever a same-named callable exists outside** (seed Section 4). It refuses every formal named after a base function, including when both scopes agree.
- **Using argument proof as a shortcut before the comparison.** The WS85 witness passes the proof at its only recorded site and still returns 99 against 1.
- **Treating formula operands as value lookups** (WS85 as built). It refuses ordinary models and the explicit-contrast remedy.
- **Refusing a formula name that collides with a workspace binding** (helper synthesis `:446`), **or with a base value** (Stage 4, F3).
  - The first makes admission depend on unrelated workspace contents.
  - The second rejects a real `pi` column to guard against a modelling error, not a reproduction failure. Its author withdrew it in seed v2.
- **A blanket exemption inside `~`.** An explicit global read in a formula was Tier 1 and moved from 2 to 7.
- **Composing every listed helper** (seed Section 5).
  - Edits to unused helpers would change identity.
  - Unused requirements could block a worker or a recipient.
  - Private code would travel.
  - Closures per pulse would scale with list length.

  No observed failure concerned helper selection. Its author withdrew it at Stage 4.
- **Dropping all stale comparison, or only warning.** Rejected by R1.
- **Transitive freshness by comparing resolved dependencies** (S8 `:183`). It would catch the wrapper case. It also needs the workspace-equivalence machinery this cycle withdraws, and R1 forbids expanding the check. The cost is recorded in SR7 item 4.
- **Disclosing direct option reads, or refusing `getOption()` alone.** Rejected by R2. `options()` and `.Options` read the same state.
- **A process fingerprint, option capture or sandbox.** R2 requires none. A registered method changed the same built function, so a blacklist cannot close the process.
- **Base-only unqualified lookup** (seed Section 4). It forces `stats::` on ordinary statistics for no ambiguity gained.
- **Searching all recommended packages** (S2.4's shared rule). It loaded 19 namespaces for one unknown name and leaves `multinom` to search order.
- **An automatic comparison run of the original against the built function.** It can consume draws and cause side effects.
- **Renaming the stored tier field or redesigning tiers.** The misleading claim is in the display text.
- **A second spike or partial analyser before synthesis.** The existing builder and the public path exposed the tradeoffs (Stage 4, Section 2).

## 5. Supersession map

Everything in the helper synthesis that is not listed here stands as accepted. Line numbers are in `rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md`.

| Accepted item | Disposition | Governed by |
| --- | --- | --- |
| S2.1 `:111` | **Superseded in part.** Analysis coverage and the forbidden-call, private-context, mutation and causal checks stay. "Preserve the same meaning in each scope or refuse" is replaced | SR1, SR3 item 4 |
| S2.2 `:112-117` | **Superseded for call position.** `:113` stays as the only form needing no outside check. `:114` and the refuse-everything-uncertain sentence at `:117` are replaced. `:115` (value position) stays | SR4 |
| S2.4 `:119` | **Superseded in part.** The shared rule becomes the fixed list. Mask refusal and recorded re-admission stay | SR3 |
| S3 `:123-130` | Retained. The map shrinks to ledgr and six R packages, and carries SR4 fallback providers | SR3, SR4 |
| S4 `:132-140` | Retained and extended with direct workspace and option access. Model-data names are outside detection | SR5, SR6 |
| S7 `:172-176` | Retained. "Stale or conflicting" means SR7 item 2, for every listed name | SR7 |
| S8 `:183` | **Superseded in part.** "and resolved dependencies" is removed. The comparison covers every declaration, reachable or not | R1, SR7 |
| S10 `:221` | **Superseded.** A called formal follows SR4 against the composed scope, where a same-named helper is the built target | SR4 |
| S11, S13 display | Retained. Printed tier label follows SR9 | SR9 |
| S18 MASK-1 `:324-325` | Witnesses retained. Expectations follow SR4. Recall and dispatch witnesses added | Section 8 |
| S18 Providers `:329` | **Revised.** Unqualified `multinom` refuses. A qualified pair replaces the recorded-search-order case | Section 8 |
| S18 S10 shape `:361,363` | Retained under SR7 item 2 | Section 8 |
| Section 5 `:446` | "NSE column names that collide with bindings" **withdrawn**. "Formals called where a fallback exists" narrowed to differing fallbacks | SR4, SR5 |
| Section 8 item 2 `:486` | **Superseded** | SR4 |
| D1 | Intact. Its "stale and conflicting" duty is discharged by R1 and SR7 for every listed name | SR7 |
| D2 | Intact. Detection is bounded at model-data names | SR5 |

Unchanged in full:
- S1, S2.3, S2.5, S2.6, S5, S6, S9, S12 and S14 to S17;
- Section 8 items 1 and 3 to 11;
- D3 to D9 and U1 to U3.

The rejection at `:380` stands and now extends to argument proof.

Stage 9 closed on 2026-12-22 with maintainer acceptance of the corrected synthesis.
- The affected helper sections carry supersession notices ([cycle rule](../rfc_cycle.md#file-naming-conventions)).
- The [decision bridge row](../decisions.md#strategy-helper-bundles) lists this synthesis beside the helper sources.
- The [pipeline row](README.md#strategy-reproducibility) records closure. [H125](../horizon.md#h125) preserves the speculative ideas.

## 6. Retained obligations

- **MASK-1.** Independent, unbundled evidence before the v0.3.0 freeze, even if helpers slip ([macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1)). The mask refusals themselves are unchanged.
- **SOURCE-1** and the Cut 52 locale rule are untouched ([macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-source-1); `tickets.yml:11080-11092`).
- **Promotion audit,** saved-sweep recovery, publication without research code and walk-forward draws (S13 to S16, D5 to D9, U1 to U3).
- **One effective identity** and every S17 format change. The binding rule has not shipped, so the revised rule is still version 1. This synthesis adds no format change.
- **Economic parity** for unchanged admitted behaviour and actual seeds (S17; `tickets.yml:11172-11181`).
- **WS85 F2.** A detector that exercises the stored path on both arms, with the frozen hashes unchanged.
- **Corpus disposition.** The maintainer still owes a disposition of the classified refusals (S18 `:365`; WS85 review `:84`). The direct option reads that SR6 newly refuses join it (Section 2).
- **Speed.** The [no-regression rule](../ledgr_v0_2_3_spec_packet/macro_plan.md#cut-52-speed), M1 and the cost offsets due at each activation (`tickets.yml:11193-11246`, `23989-23999`).
- **Tests.** Every changed expectation needs its authority, an intact fixture, an adverse control and a positive witness (`tickets.yml:11319-11322`; [tests rules](../../../tests/README.md#rules-for-a-test-file)).
- **Failure and restart controls.** Existing tests switch a failed or interrupted first attempt on through a process option and then restart under the same run ID. SR6 refuses that read. The same-ID failure and restart assertions stay. `params` is no remedy for these tests, because changing parameters between attempts changes the recorded inputs. The cut revision disposes each affected control, and this synthesis chooses no replacement trigger. A control that cannot keep its assertions goes to the maintainer.
- **WS9, WS12 and WS13** duties as accepted.

## 7. Implications for the paused cut

The pause stands (`tickets.yml:10970-10976`). Nothing below resumes work. After Stage 8, acceptance and routing, the cut needs a revision that reconciles the items below, and that revision's review. Work then returns to WS85 before WS86. The third-correction rule still applies to WS85.

| Cut 52 item | Standing | To reconcile in the cut revision |
| --- | --- | --- |
| WS85 F1 | Design settled by SR4 | The proposed escape rule for `Recall` and dispatch is not needed. Both witnesses become refusing cases with an agreeing-fallback control |
| WS85 F2 | Open and independent | Unchanged |
| WS85 F3 | Type 2 question answered by SR5 | Formula, quotation and interpolation cases, with the shadowed-quotation witness |
| WS85 notes `:79,82` | Answered by SR6, SR10 and SR3 item 2 | Refusals, loading statement, removal of the package walk |
| LDG-3373 | Evidence stands. Protocol, windows and limits were frozen against base `19c05266` and do not depend on WS85 product code | `boundaries.R internal` expectations change under SR4 and SR5. F2 is still owed |
| LDG-3374 `:23931-23937` | Acceptance text conflicts with SR4 | Replace "allow only S2.2 certain locals" and "fallback through non-function formals". Keep the recovery rows, the error-handler witness, four fallback scopes, zero reads and dynamic strings |
| LDG-3375 `:23983-23988` | Provider test conflicts with SR3 | Replace the unqualified `multinom` orders with the qualified pair. The component costs were measured on code that will change and must be remeasured |
| LDG-3377 | Scope unchanged | It activates the field SR2 teaches. Vignette and tier wording follow SR9 |
| LDG-3379 | Scope unchanged | Printed label per SR9 |
| LDG-3382 `:24242-24247` | Conflicts with R1 | Drop "and resolved dependencies". Stale means SR7 item 2, checked for every listed name. Composition stays reachable-only |
| LDG-3383 | Scope unchanged | A consistent edit to an unused entry must leave identity and requirements unchanged. A visible conflict on an unused entry must refuse. The corpus run classifies the direct option reads SR6 refuses. Preserve the four Tier 3 quotation controls. The corpus has no formula cases. Section 8 supplies formula cases, positive quotation cases and shadowed calls |
| LDG-3384 | Scope extended | Teach SR2, the SR8 limits and their explicit remedies |
| LDG-3385 | Scope extended | Consolidation also takes the groups in Section 12 |
| Defaults `:11146-11148` | Extended | Direct workspace and option access join the named reasons under `ledgr_strategy_tier3`. No new class |
| Failure and restart controls in existing tests | Affected by SR6 (R2) | Inventory every direct option read in the corpus that SR6 newly refuses. Three examples in `tests/testthat/`: `helper-workloads.R:335-349`, `test-fold-core.R:659-670`, `test-strategy-outputs.R:242-256`. Keep each same-ID failure and restart assertion. `params` cannot carry the switch, because changing it between attempts changes the recorded inputs. No replacement trigger is chosen here |
| Identity `:11157-11171` | Unchanged | None |
| Timing and resource gates | Unchanged | Confirm the frozen workloads and comparators are still admitted. If one refuses, stop for the maintainer. Never edit a recorded protocol (`:11295`) |
| Sequencing 85 to 90 | Unchanged | No ticket is cancelled |

**[Inference]** Every rule change sits in admission and construction, which scale with code size. Nothing touches the fold or the pulse path, and no execution branch is added. SR3 and SR4 remove work. SR5 and SR7 add a branch and a comparison. Nothing is measured, and no speed claim follows.

## 8. Evidence owed before freeze

These revise S18. Nothing here has run under a revised analyser.

- **MASK-1, calls.**
  - Both WS85 F1 witnesses and the error-handler witness refuse.
  - Agreeing fallbacks are admitted and give equal results directly and built. Include a recorded non-base fallback.
  - A name absent on both sides fails identically.
  - Active and lazy bindings record zero reads.
- **Expressions.**
  - An ordinary model, an explicit-contrast model, base `quote` and base `bquote` are admitted with equal economics.
  - Both interpolation forms refuse a workspace value. So does a workspace value in `splice` or another executable `bquote` argument.
  - A supplied `where` still refuses.
  - A shadowed `quote` or `bquote` gets no literal exemption. Its arguments are inspected as ordinary code.
  - A global read inside a formula refuses.
  - A masked call head in a formula refuses.
  - A provider call head survives recovery.
  - A missing column takes the normal failure path with no workspace read.
- **Ambient.**
  - All six spellings refuse before side effects, in a body, a default, a nested function and a formula.
  - A direct option read inside a locally rebound `quote` refuses. This is the R2 witness from Stage 8 (final review `:71-76`).
  - The `params` control is admitted.
  - The explicit `digits`, contrast, missing-data and radix controls keep equal fills across settings that change the implicit versions. So far only `digits` and contrasts are measured as fills. The radix and missing-data observations are scalars, and the runner has no missing-data control.
- **Helpers.**
  - A direct conflict refuses with rebuild or rename guidance, for a reachable entry and for an unused one. The unused witness: the root calls only `score`, the list holds `score` and `allocate`, and `allocate` is visibly redefined.
  - A re-sourced, unedited helper and a comment-only edit do not refuse with source retention on.
  - A consistent edit to an unused entry, with the list rebuilt, is admitted and changes neither identity nor requirements.
  - A list entry that would shadow a different resolved function refuses. Include a listed `min = function() NULL` with `base::min` visible. The primitive must refuse even though `R/strategy-definition.R:43-49` projects both to the same formals and body.
  - The same-text wrapper stays a documented limit.
- **Providers.**
  - Unqualified `multinom` refuses in both attachment orders.
  - A qualified `nnet` and `mgcv` pair each runs its named provider.
  - A missing or altered recorded binding refuses.
  - An unknown name loads no namespace.
- **Preview.** `ex$strategy(pulse, params)` returns the built function's decision for function, composed and signal kinds.
- **Corpus.** Rerun at the corrected pin, keeping the WS85 classification as a record. Classify every new refusal for maintainer disposition, including the direct option reads SR6 refuses and any formula or data-masking case. The failure and restart controls among them keep their same-ID assertions (Section 6).

## 9. Costs

- **Authors lose** direct option and workspace reads, unqualified calls into recommended packages, and the claim that a console call shows what will run.
- **New refusals:**
  - a called formal whose outside fallback is a user function, a different function than the verified provider, or an unsafe binding. Sharing a name with the same verified function on both sides is no refusal;
  - a list entry, used or not, that differs from a visible same-named function, including a deliberate version comparison;
  - unqualified formula specials.
- **Accepted silent differences from the console:** a workspace method for a generic the admitted text calls directly, a missing model column that matches a base value, and a changed private leaf behind a same-text helper.
- **Accepted dependence on the running session:** methods found by dispatch inside package code, whether registered or defined in that session's workspace.
- **Existing tests** that switch a failure on through a process option need another trigger that keeps their same-ID assertions (Section 6).
- **Late failures replace some early refusals:** uncertain calls absent in both scopes, and missing model columns.
- **Teaching** must carry what preflight no longer implies. WS12 owns that.

## 10. Residual uncertainty

- **Nothing in Section 3 has run.** The soundness of SR4 is reasoning about R's call lookup, supported by eight hand-fed rows. It says nothing about dispatch, which SR8 discloses.
- **Dispatch inside package code.** Stage 8 ran the draft's open inference. A generic called from package code finds a method defined in the workspace of whichever session runs it (SR8). The Closed claim covers lexical lookup in the admitted text only. The observation is one generic on one host.
- **The SR7 comparator.** Stage 8 confirmed on one braced helper that the bare comparator needs the normalization. The check over every listed name has not run.
- **Usability.** The cost of the data-masking and formula-special limits is unknown.
- **Coverage.** One Windows host, synthetic data, no workers.

## 11. Open questions, obligations and speculation

**Open questions promoted to the spec cut.** Each default stands unless the cut records a reason.
1. **Display text** for the tier label and reasons. Default: label "Preflight tier", with reasons that state what was inspected.
2. **Where model-data names appear.** Default: the existing `notes`, with no new field.
3. **One-argument `substitute()`.** Default: no special rule. Locals resolve and unbound names refuse.
4. **A qualified recommended package that is absent on a host.** Default: S12 unchanged, so no presence check and a normal late failure. Disclose it.
5. **Function slots once the queue is gone.** Default:
   - literal strings refuse as in Section 8 item 3 of the helper synthesis;
   - a name in a function slot follows SR4;
   - a local visibly assigned a non-function there refuses as dynamic lookup;
   - a string that arrives through a formal at run time stays the documented limit.
6. **The schedule on `ex$strategy`.** Default: the field is plainly callable and the schedule is read from `ex$schedule`.

**Future obligations recorded.** None. v0.3.0 owns every binding item above through the reconciled Cut 52.

**Speculative, non-binding.** Possible horizon entries:
- recording selected process settings beside the R version, outside identity;
- detecting workspace methods for called generics;
- declared support for formula specials or data-masking calls;
- a helper freshness check with declared dependencies.

## 12. Contract rule groups affected on implementation

| Rule group | Change |
| --- | --- |
| [Reproducibility and preflight](../contracts.md#contract-strategy-reproducibility) | Tier wording (`:2439-2448`). Fixed provider list (`:2454-2458`). Six refused spellings (`:2464-2467`). Formula and quotation positions. Named limits (`:2526-2530`). SR4 replaces the pending S2.2 text |
| [Strategy preflight](../contracts.md#contract-execution-preflight) | Semantics unchanged. Refusals precede side effects. Loading statement from SR10 |
| [Provenance and recovery](../contracts.md#contract-strategy-provenance) | The tier is a preflight finding. The experiment field holds the admitted closure |

These join the helper synthesis Section 11 groups at consolidation.

## 13. Constraints the brief asked to preserve

- **Causal APIs.** Untouched. Admitting a formula proves nothing causal about its data, as D2 already discloses.
- **Economic parity.** S17 is unchanged for strategies admitted with unchanged behaviour and effective inputs. A strategy that depended on the workspace is one whose behaviour changes. That is the repair, not a parity exception.
- **Idempotence.** Refusals happen at construction, before registration. Reachable-only composition keeps identity still when an unused entry is edited and the list rebuilt.
- **Passive inspection.** Stated in SR10.
- **One fold.** **[Code]** The built closure is fetched by the existing runner site (`R/backtest-runner.R:1039-1043`). Nothing adds a path.
- **Speed.** Nothing measured. M1 binds unchanged.
- **Pre-CRAN.** No migration, reader or compatibility argument. No format change beyond S17.

## 14. Author checks and limits

Read in full:
- `AGENTS.md` and the RFC cycle;
- the five cycle records, both probes with their runner, and all eleven evidence files;
- helper synthesis revision 2 with D1 to D9;
- the WS85 review;
- the Cut 52 record, workstreams 85 to 90 and LDG-3373 to LDG-3385;
- `R/strategy-scope.R`, `R/strategy-bindings.R`, `R/strategy-definition.R` and `R/strategy-fn.R`;
- the Cut 52 evidence README and `tests/README.md`.

Read in part:
- `R/strategy-preflight.R`, `R/strategy-extract.R`, `R/determinism.R`, `R/experiment.R`, `R/backtest-config.R`, `R/backtest-runner.R` and `R/pulse-snapshot.R`;
- the contract's reproducibility, preflight and provenance groups;
- the WS85 test block (`tests/testthat/test-strategy-reproducibility.R:660-746`);
- macro plan WS11 and the Cut 52 performance requirement;
- the decision bridge, the pipeline rows and the two cited vignette passages.

Not read:
- `R/sweep.R` and the worker code;
- the composition spike, the earlier helper responses and reviews;
- the Cut 52 review files;
- the rest of the test suite.

I ran nothing. Every executed fact comes from the cited records.

## 15. Revision note

**2026-12-22, Stage 8 corrections.** The [final review](rfc_strategy_reproducibility_v0_2_3_final_review.md) returned CHANGES_REQUIRED on the original draft (SHA-256 `ecfbe39a5e3601fb8814db231ed0c9f87efc5b8ed986c5c9ba48f8afc8f23916`). The maintainer accepted the review's framing and asked for its five findings and its editorial check to be corrected in place ([cycle rule](../rfc_cycle.md#final-review-scope)). Line numbers in the review refer to that draft, not to this text. R1 and R2 are unchanged, and no decision, acceptance or implementation was added. The draft remained provisional pending the recheck and maintainer acceptance. The [focused recheck](rfc_strategy_reproducibility_v0_2_3_final_review.md#focused-recheck) found two further corrections. Codex updated SR7 and Section 8 to distinguish primitives from closures before comparing definitions, and the LDG-3383 row to preserve four existing Tier 3 quotation controls.

| Review item | Correction | Where |
| --- | --- | --- |
| 1. R1 and unused entries | The stale check covers every listed name. Composition, identity and requirements stay reachable-only. The draft's narrower reading is withdrawn | Section 0, SR7, Sections 5, 7, 8, 9 and 13 |
| 2. Workspace methods | Dispatch inside package code finds workspace methods. The Closed claim is limited to lexical lookup. The `summary.lot` observation is kept | Sections 1 and 2, SR8, Sections 9 and 10 |
| 3. Corpus and failure controls | The corpus has no formula case and does hold direct option reads. The affected failure and restart controls go to cut reconciliation with their same-ID assertions kept | Section 2, Sections 6 to 9 |
| 4. Quotation | The literal exemption applies only to the `expr` operand of base `quote()` and `bquote()`. Shadowed calls and executable arguments are inspected. The `where` refusal stays. The shadowed call is an R2 witness | Section 2, SR5, SR6, Sections 7 and 8 |
| 5. Costs and evidence | The called-formal cost is limited to conflicting or unsafe fallbacks. `na.action` and collation are labelled as scalar results. The missing-data control is labelled as a Stage 8 direct check | Section 2, SR4, SR8, Sections 8 and 9 |
| Editorial check | "Reproduced" requires that the compared results matched | Section 0, Section 1, SR1 |

Also updated, because Stage 8 overtook the wording:
- the status, authorship, stage list and evidence label in the header;
- SR7 item 3 and Section 10, where Stage 8 executed the comparator check the draft asked for.

Two parts of correction 1 are my wording and not the review's. The recheck should look at them:
- SR7 item 2 resolves each listed name from the original scope of the root and of each listed definition. That is the response's formulation (response `:112`). The draft resolved from the referring definition, which an unused entry does not have.
- One lookup serves all names. An unused entry that shares its name with a different visible package function therefore refuses, as a used one already did in the draft.

Correction session checks and limits:
- Read in full: `AGENTS.md`, the RFC cycle, this synthesis, the final review, the Stage 6 decisions, seed v2, the response and its review, the Stage 4 findings and runner, the first probe's findings, the WS85 review, `R/strategy-definition.R`, `R/strategy-scope.R`, `R/strategy-bindings.R`, and eight of the eleven evidence files (`scope`, `author`, `reader`, `sizes`, `helpers`, `registered`, `fallback`, `corpus`).
- Read in part: `R/strategy-preflight.R:410-609` and `R/determinism.R`; the three test passages cited in Section 2; the Cut 52 record with LDG-3373 to LDG-3375 and LDG-3382 to LDG-3384; helper synthesis S1 to S13 and S18; the contract's reproducibility group.
- Not read: the original seed, `probe.R`, the other three evidence files and everything not named here.
- I ran nothing and reproduced no Stage 8 check. Every Stage 8 observation is cited from the review.

## 16. Supported R evaluation

**Maintainer amendment, 2026-12-22, after WS85 round 5.** Strategies and
declared helpers must preserve standard R evaluation of language constructs
and fundamental operators. Local redefinitions that change those semantics
are unsupported. For example, a replacement for `function` can execute a
body while defining it, and replacements for `$` and `@` can evaluate a
field name as code. Admission can miss these cases. No tier certifies that
the author stayed within this boundary.

Apply Sections 1 and 3, including SR5 and SR6, within that model. Refuse
all listed direct workspace and option reads in supported code, including
executable arguments of a shadowed `quote` or `bquote`. Ordinary masks,
nested functions, field access and method dispatch keep their existing
rules and limits. Retain the existing checks and witnesses. This amendment
adds no forbidden spelling and requires no new detector.

[WS85 round 5 D1](../ledgr_v0_2_3_spec_packet/ws85_close_review_5.md#author-verification-and-routing)
demonstrated three real option reads under redefined syntax. None of the
748 inspected definitions used these rebindings. The maintainer chose
to document this assumption and close WS85 without a fourth correction.
Modelling arbitrary changes to R evaluation or promising to detect them
adds complexity without a demonstrated research use. The independent
verdict stands. Public activation and its evidence remain due in Cut 52.
