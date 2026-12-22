# Which R functions ran this experiment? Type 2 response

Role: record, RFC stage 3 for WS11 U3 and R4 in v0.3.0 (retained v0.2.3 packet).
Status: draft. Type 2 response by Claude Opus 5.5 (`claude-opus-5-5`), 2026-12-21.
**Provisional**: Codex drafted the brief, so this stays provisional until the maintainer has reread brief and response together (`inst/design/rfc_cycle.md:356-360`).
Authority: design input only. Read-only review of `release/v0.3.0` at `1ededc25` plus the working seed, routing and probe. I executed nothing.

## Disposition

**MASK-1: ACCEPT_WITH_CHANGES.** The defect is real and the evidence supports it. The proposed fix is too narrow (F1 to F3). Accept it as its own synthesis section and cut it first, because helpers depend on the same checks.

**Helpers: REVISE, with a seed v2.** The problem and the explicit declaration are right. The record and identity design in seed Sections 6 and 7 is not yet justified. The seed never considers a cheaper design: compose the declared functions into one self-contained strategy, the shape its own probe shows already working (F4). One bounded spike should decide between them (F11).

Labels:
- **[Observed]**: recorded probe output.
- **[Code]**: source I read.
- **[Inference]**: my conclusion, not executed.
- **[Product]**: the maintainer's choice.

## Is the problem framed correctly?

Mostly. The seed separates three things that are easy to confuse: reading an old result, recovering code and running it again. It also keeps MASK-1 independent. Two parts of the framing need correction.

- It treats reuse as needing a new kind of stored object. The probe shows a narrower gap: ledgr already preserves nested functions but offers no way to write them once and use them twice.
- It treats MASK-1 as user functions hiding exports. The cause is broader: preflight classifies names, while R runs bindings.

## MASK-1 findings

### F1. The defect is confirmed, and attached packages can trigger it too

**[Observed]**
- The masked strategy was Tier 1 and bought 2 (`evidence/author.csv:11`).
- All three recipients saw 2 on reuse and 1 on a fresh run, with equal source and config hashes and no tier warning (`same.csv:6`, `absent.csv:6`, `changed.csv:6`).
- Serial and two-worker sweeps differed (`sweeps.csv:7`).

**[Code]** Names matching a recognised export are dropped at `R/strategy-preflight.R:285`. The search for functions from attached packages runs afterwards, on what is left (`:286-289`). A masking package is therefore neither reported nor attached on workers.

**[Inference]** With dplyr attached, `lag(x)` runs `dplyr::lag` for the author. Workers and trusted recovery use `stats::lag`. These functions do different things, so economics can change silently.

The seed's exit mentions attachment order, but its disposition refuses only "an undeclared user function". Extend the refusal to any actual binding that is not the expected export.

This has a usability cost. dplyr also masks `setdiff`, `intersect` and `union`. The strategy authoring article attaches dplyr and calls `setdiff()` inside a strategy (`vignettes/strategy-authoring-tools.qmd:78,1040`), so that pattern would be refused.

I still recommend refusing. Substituting the export would be harmless for `setdiff` and wrong for `lag`, and ledgr cannot tell which case it has. One message should list every masked name with its remedy, such as `base::setdiff`. Repair the article in the same cut.

### F2. Captured values have the same defect

**[Code]** Free variables are filtered by export name (`R/strategy-preflight.R:294`) before captured objects are detected (`:295-297`). They are also dropped when their name equals any string literal in the body (`:292`).

**[Inference]**
- A workspace `gamma <- 0.5` used as a value is dropped because `base::gamma` exists. The strategy is Tier 1 with no captured-object note, and recovery binds the function.
- That case fails loudly. A redefined `T` or `pi` would change results silently.
- A captured `threshold` disappears from the report if the body also contains `"threshold"`.
- `config_hash` does see these values, because the fingerprint captures free variables (`R/determinism.R:137-164`). The tier and recovery are wrong, not the run hash.

The seed asks to distinguish function from value lookup, but its exit tests only functions. Add a captured value named like an export, and one named like a string in the body. Operators need the same check, because syntax names including `%in%` are dropped without looking at their binding (`:281,687-694`).

### F3. `findGlobals()` alone probably cannot support the fix

**[Inference, run this first]** `codetools` treats a name assigned anywhere in a function as local. In `weights <- weights(params)`, R skips the local number and calls the outer function. I expect `findGlobals()` not to report that call.

If so, the most natural spelling of the bug escapes any fix built on its output. An undeclared `signal <- signal(ctx)` would also pass as Tier 1. Recovery uses the same function to choose bindings (`R/strategy-extract.R:273`).

**Proposed rule**
1. Collect every symbol in call position that has no local *function* definition. Treat uncertain cases as free.
2. Find the actual binding by walking the enclosing environments. Refuse active bindings, and lazy ones outside package environments. `rlang` is already imported (`DESCRIPTION:27`) and has tests for both.
3. Compare the function found with the export recovery would bind, through the existing shared rule (`R/strategy-preflight.R:777-790`).
4. For admitted Tier 1 code, run the original with the environment recovery builds (`R/strategy-extract.R:267-280`). Use one binding function for runs, sweep payloads and recovery.

Step 4 closes later redefinition and leaves one construction path. It should store nothing and leave `config_hash` byte-identical for accepted strategies. Make that an exit test.

**A related gap, tracked separately.** **[Inference]** Source text and fingerprint both use default `deparse()` (`R/determinism.R:48-50`), which prints doubles to 15 significant digits. A pasted 17-digit weight could be stored and recovered as a different number, and two such strategies could share a hash. A parse-and-compare check at admission would detect it.

## Helper findings

### F4. Composition is the missing alternative

At experiment construction, ledgr could build one ordinary strategy from the declared functions:

```r
function(ctx, params) {
  limit_step <- function(gap) min(2, max(-2, gap))
  move_book  <- function(ctx, goal) { ... }
  strategy   <- function(ctx, params) move_book(ctx, params$goal)
  strategy(ctx, params)
}
```

**[Observed]** This is the shape of the probe's `inline` strategy. It was Tier 1 with the helper body stored (`author.csv:2`). It matched on workers (`sweeps.csv:2`) and reproduced in all three recipient sessions with equal hashes and results (`same.csv:2`, `absent.csv:2`, `changed.csv:2`). Changing the nested limit changed both hashes and the results (`controls.csv:2`).

This supports the shape only. Nobody has run a composer, and the probe did not cover promotion or walk-forward.

| Concern | Seed's separate record | Composition |
| --- | --- | --- |
| Stored source | New versioned component record | Existing source text and hash |
| Run identity | New effective identity | Existing `config_hash` inputs |
| Sweep, promotion, walk-forward | Replace source-only comparisons at several sites | Unchanged, because the text contains the helpers |
| Seeds | New versioned encoding | Existing rule; an edited helper acts like an edited strategy |
| Workers and recovery | New shared environment | Existing closure transport and recovery |
| Store format | Bump and pins | None expected |
| Strategies without helpers | Must be proved unchanged | Same path as today |

**What composition costs**
- The stored text is generated. Inspection should say so through the existing capture-method field (`R/strategy-provenance.R:73-79`).
- Listing helpers as separate named texts would need parsing or a new field. Default inspection must not parse (`inst/design/contracts.md:2653-2657`), so the reader gets one readable block.
- Helper closures are recreated on each call, as inline code does today. The seed wants preparation only before the fold, so measure this.

**[Product P1]** I recommend composition unless the spike breaks it or the maintainer requires separately addressable helper records.

### F5. The rules helpers need under either design

- Check each helper **alone** before composing. Its free names must be declared helpers or verified exports. Otherwise a helper could read `params` from the enclosing function without declaring it.
- Refuse captured data, non-closures and meaningful attributes, as the seed proposes.
- Fix F2's string filter first. A larger composed body contains more strings and would hide more names.
- Include only reachable functions, in name order, so unused definitions neither travel nor change the hash.
- Allow recursion. The seed rejects cycles without a reason, and ordinary R lookup handles them. Traversal only needs to remember what it has visited.
- Reuse the existing private-context, RNG and forbidden-call checks on the composed function.

### F6. A named list may be enough

R closures keep their formals and body. In `steps <- list(move_book = move_book, limit_step = limit_step)`, re-sourcing the script does not alter the functions already in the list. The seed's first freezing point therefore comes free, and a constructor adds only early validation and a class.

I recommend `helpers = list(...)`, validated by `ledgr_experiment()` and `ledgr_strategy_preflight()`. That avoids a new export while WS11b is deciding which exports to keep. If early errors prove valuable in use, a constructor can follow.

Explicit declaration is worth the extra names. The refusal should print the exact missing entry, for example `add limit_step = limit_step (called by move_book)`. Discovering callees automatically would hide which private code leaves the machine.

### F7. The seed's collision rule needs one clarification

Section 4 says re-sourcing affects only a new bundle. Section 5 refuses when a declared name conflicts with a different function in scope. Together, an old list is refused after an edited script is re-sourced.

I would keep that refusal, because a stale list is the likely mistake: the researcher edits the rule, re-sources and unknowingly runs last week's version. State it as a stale-list check, compare definitions rather than object identity, and apply it only when an experiment is constructed. Existing experiments keep working side by side.

### F8. Personal packages: require the version, but do not oversell it

**[Observed]** A private edit in 0.1.1 changed purchases from 2/2/1 to 1/1/1 with the same source and config hashes (`changed.csv:4`). A failed run became DONE with the new behaviour under the same config (`retry.csv:2`). The package was named for workers but absent from the stored versions (`author.csv:7`).

**[Product P2]** I recommend exact direct versions as an execution requirement for every Tier 2 strategy.

- **Where it goes.** Put the versions in the run config by name, and leave the field absent when there are none. The fractional quantity-step policy sets this precedent (`contracts.md:868-886`).
- **What it reuses.** The registration check already refuses a changed config (`R/run-registration.R:81-84`) before the restart deletion (`R/backtest-runner.R:505-517`). The error must name the package and both versions.
- **Seeds.** Keep versions out of `strategy_hash`, which feeds walk-forward seeds (`R/walk-forward-identity.R:128-146`). A patch release then changes run and session identity but not the random draws.
- **Which version.** Record the loaded namespace's version. The installed one can change during a session.

Two limits belong in the documentation. A version label cannot detect a package rebuilt without a bump, which is common for a personal package under development. Fingerprinting the called function would not help: the probe's edit was in a private callee.

The stronger option is to declare the package's functions as helpers, so their code travels. The seed should say how closures from a package namespace are captured. I would accept them under the same rule, with private callees also declared.

### F9. Captured Tier 2 data has an existing identity gap

**[Code]** Sweeps, promotion and walk-forward use the source hash alone (`R/sweep.R:323-324`, `R/promotion-context.R:10`, `R/walk-forward-inspection.R:838-843`). Runs also include a key that covers captured values (`R/backtest-config.R:42-45`).

**[Inference]** Two strategies with identical text but captured thresholds of 100 and 200 get different run hashes. They share a strategy hash, and otherwise-equal walk-forward candidates share a key and seed. Promotion would not warn.

Helpers do not cause this, and composition does not fix it. Either compare the existing key at promotion or document the limit. Do not let it drive the helper design.

### F10. Saved sweeps cannot show their code

**[Code]** Source text is stored only with run provenance (`R/db-schema-current.R:109`). A saved sweep carries a hash. This applies to every strategy today.

The roadmap promises experiments and declared helpers "together in one portable file" (`inst/design/ledgr_roadmap.md:68`). A colleague who receives only a saved sweep cannot see what was tested.

**[Product P3]** I recommend storing the source text and hash once per saved sweep, never per candidate. It is a small format change, best made before the freeze. The alternative is to teach authors to commit a run before sharing.

## Answers to Section 9

1. **MASK-1.** Ordinary bindings can be established for free calls, defaults and named function values by walking the environments (F3). Refuse active bindings, lazy user bindings and any provider other than the expected export, including attached packages. Check values as well as functions (F2).
2. **Authoring.** Yes, declare every helper. Ignore unused definitions for identity. Refuse stale or conflicting definitions at construction (F6, F7).
3. **Scope.**

| Case | Ordinary strategy | Declared helper |
| --- | --- | --- |
| Captured data | Keep Tier 2 | Refuse |
| List of functions | Refuse and point to `helpers` | Refuse |
| Unqualified call to an attached package | Keep Tier 2 if no export is masked | Require `pkg::fn` |
| Recursion | Inline only, as today | Allow |
| Dynamic dispatch | Keep the documented static limit | Same limit |

   Refusing function lists changes current behaviour. **[Observed]** The list strategy ran locally, failed on workers and was refused after recovery (`sweeps.csv:4`, `same.csv:3`).

4. **Packages.** Make exact direct versions a requirement (F8). With a package absent, an execution request should refuse even for a completed ID, because the request can no longer be shown to match. Point to `ledgr_run_open()`. One consequence to accept: finishing an interrupted publication through `ledgr_run()` would also need the package, although it runs no strategy code (`contracts.md:2097-2100`).
5. **Record and identity.** A run-level source record is enough for runs and walk-forward test runs, but not for saved sweeps (F10). With composition, the existing identities and seeds change only when code changes, and no second resolver is needed. If P1 goes the other way, the seed's Section 7 inventory is a sound starting list.

## F11. Does any uncertainty merit a spike?

**First, extend the probe. This is not a spike.** Run the cases I could only infer:
- `weights <- weights(params)` and an undeclared `signal <- signal(ctx)`
- `lag()` and `setdiff()` with dplyr attached
- a captured `gamma`, and a captured name that also appears as a string
- a 17-digit literal

These settle MASK-1's scope and need no design choice.

**Then one bounded spike.** Question: can declared helpers be composed into one self-contained strategy that reproduces the hand-written inline version through the existing paths with no new stored field?

- **Prerequisite:** free-name detection is reliable on the composed function.
- **Scope:** the transition and Schur helpers, two strategies, one run, a two-worker sweep, promotion, one walk-forward and trusted recovery in a fresh process.
- **Stop if** composition changes results against the inline version, or needs a new field or a second resolver. Then return to the seed's separate record.

The seed's own candidate spike, checking bindings without forcing promises, is better handled by the probe extension. Someone other than the seed author writes the charter (`rfc_cycle.md:377-380`).

## Decisions for the maintainer

| | Choice | Recommendation |
| --- | --- | --- |
| P1 | Composed source or a separate helper record | Composed, if the spike holds |
| P2 | Package versions required or advisory | Required for all Tier 2 strategies |
| P3 | Store source with saved sweeps | Yes, once per sweep, before the freeze |
| P4 | Exports masked by attached packages | Refuse, listing every name and remedy |

## Smallest acceptable result

If time runs short, ship these in order:
1. MASK-1 with F1 to F3, the article repair and its independent evidence.
2. Named-list helpers through composition.
3. Package version requirements.
4. Source text on saved sweeps.

Items 1 and 2 meet the roadmap's reuse commitment. Item 1 must ship whatever happens to the others.

## Review limits

- I ran no code. Statements about `codetools`, `deparse()`, dplyr masking and `rlang` rest on general R knowledge and need the probe extension.
- I read the recorded CSVs but did not reproduce them. The masking control (`--gut`) has no recorded output, only the summary at `probe_findings.md:52-54`.
- The checker refuses a tree with changes under `inst/design` (`check.R:4-9`). The working tree has such changes, so it cannot rerun until they are committed or it runs in a clean worktree.
- The evidence covers one Windows machine and one small dataset. It does not cover walk-forward, promotion or a second host.
- I checked the seed's R citations and found them accurate. I did not audit every reader of strategy identity or any performance effect.
