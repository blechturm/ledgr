# Independent Review of Explicit Helper Composition and Execution Identity

Role: record, additional Type 2 response following [seed v2](rfc_strategy_helper_bundles_v0_2_3_seed_v2.md)
Status: draft
Authority: provisional, pending the maintainer's acceptance of the framing
Authorship: Claude Opus 5.5, fresh CLI session, 2026-12-21, brief drafted by Codex

**Scope note from Codex.** The reviewer received a generic section-by-section
summary after the earlier automatic approval rejection of repository access.
It saw neither the full seed nor the repository. Treat this as a challenge
to the summarized design. The reviewer did not verify ledgr behavior.
The [brief rule](../rfc_cycle.md#briefs) applies. The question was whether
the framing and proposal serve researchers, what would make them fail,
and what to change across the five areas in seed v2 Section 8.

## Disposition

Accept the direction with changes. An explicit function list is the right interface for a researcher working from one script. The proposal is weaker where it joins several independent repairs to that feature, allows captured data more loosely in one path than another, and leaves the random draw rule exposed to its own source generator.

This review rests only on the supplied summary. Statements about R are general knowledge. Statements marked as inference are my reading of how the design would behave.

## Findings

### 1. The framing combines a feature with defects (sections 1 to 6)

Composition is a product feature. Lossy numeric source, colliding keys, wrong function providers and unrecoverable publication are defects that exist without it. They should ship and be tested first, because bundles inherit every one of them. Effective identity must also exist before any captured value is admitted.

### 2. The explicit list is the best first interface (sections 1 and 2)

Automatic discovery would hide what is frozen, and requiring a package is too much for early research. A package remains the better route once helpers are shared between projects, and the documentation should say so.

The list will fail in practice if omissions are tedious to fix. Preflight should report every missing helper at once and print a corrected list. Because a list holds the definitions present when it was made, re-sourcing a script can leave it stale. The error should name the stale function and say to rebuild the list. Construction must repeat all checks, since preflight may describe an earlier state.

```text
Strategy calls 2 helpers that are not in the list.
  rank_assets, called by strategy
  clip_weights, called by rank_assets
Use list(score = score, rank_assets = rank_assets, clip_weights = clip_weights)
```

### 3. Two functions do not test the difficult cases (sections 2 and 3)

The demonstration supports further work and nothing broader. The minimum next set is a helper shared by two parents, a helper used as a default argument, a helper passed as a value, a local variable sharing a helper's name, and a helper whose name matches a base function.

Shared helpers matter most. If private scopes are produced by nesting copies, shared dependencies multiply the source and can make edits hard to audit. Each helper should be defined once and linked only to its direct dependencies. This is an inference about one possible implementation.

Refusing recursion is an acceptable product limit. Superassignment outside a function's own locals should also be refused. Rebuilding closures on each invocation would silently reset state that persisted in the original script, so the lexical meaning would change.

### 4. Non-standard evaluation is the largest usability risk (section 3)

Data-masked code uses column names that look like free variables. A static check may refuse valid code or match a column such as `close` to the base function of that name. I infer that this will cause more refusals than unusual closures will.

Refusal is still right when meaning cannot be established. The message should offer a specific rewrite, such as explicit column extraction. Before release, run the checker over realistic strategies written by people who did not design it. If many ordinary scripts need more than small local edits, the boundary is wrong even if every refusal is technically justified.

### 5. Inspection can run user code by accident (sections 3 and 5)

A function factory that does not force its argument leaves a delayed value in the returned closure. This is common R code, and reading the value normally evaluates it. Active bindings have the same problem, and generic operations such as `length` or `format` can dispatch to user methods on classed objects.

The implementation needs a supported way to detect these cases without evaluation, acceptable under CRAN rules. If it cannot distinguish them, it must refuse. This is a release gate because it concerns a non-negotiable.

### 6. Captured values can defeat the lookahead guarantee (section 4)

An ordinary captured table could contain future prices. Identity would faithfully record the leak, and a warning about recovery would not mention it. The engine can guarantee what it supplies, but it cannot prove that arbitrary captured data was known at decision time.

Bundles reject hidden data while ordinary strategies accept it with a warning. That gives researchers two rules and makes adding a helper trigger an unrelated refusal. I recommend refusing captured data in both paths before CRAN and directing settings to arguments. Relaxing this later is easy, while tightening it later breaks users.

If the maintainer keeps captures, limit them to small, plain atomic settings. Refuse tables, time-indexed objects, environments and functions. Documentation should also say that arguments can carry future information, so moving a value there improves visibility without proving it safe.

### 7. Mask refusal should be narrow (section 4)

Refuse only when a name the strategy actually uses has more than one plausible provider. Merely attaching a package with conflicts should not block work. The message should list the providers and give the qualified replacement.

For accepted unqualified calls, record the resolved provider and use it in workers and recovery. Otherwise attachment order can change the function outside the original session. Qualification does not fix every dependency, because method dispatch, options, locale and time zone can still affect results. These limits need disclosure.

### 8. Executable source needs a strict round trip (section 4)

Refusing lossy source and indistinguishable keys before registration is a correctness requirement. The check should rebuild the definition and compare values, types and attributes, including missing values and adjacent floating-point numbers.

Identity should use the stored text, not a later deparse, because deparsed text can vary by R version and encoding. The maintainer should state whether comment-only edits count as code changes.

### 9. Exact versions are useful but incomplete evidence (section 5)

Exact direct versions are a sensible default for execution. They do not cover indirect dependencies, the R version or numerical libraries. The interface should say direct package versions matched and should not claim that the environment matched.

Development packages are the serious gap. A researcher can edit a package without changing its version, so two different programs would share an identity. Refuse such packages where detectable, or add a content fingerprint. A warning alone leaves identity unreliable. Workers must check the version they loaded, since the parent may hold an older namespace than the one on disk.

### 10. Interrupted requests need rules based on state (section 5)

The proposal checks live versions for completed-ID requests yet allows interrupted publication to finish without live packages. These rules conflict unless the operations are separate.

| Stored state | Permitted action | Live packages |
| --- | --- | --- |
| No terminal evidence | Execute or resume after full identity validation | Required and exact |
| Terminal evidence, publication incomplete | Finish from stored evidence under its stored identity | Not needed |
| Published, reopened | Read results | Not needed |
| Published, execution requested again | Validate, then return the existing result or refuse | Required and exact |

Finishing must be idempotent and must verify the integrity of the evidence. If any published output still needs strategy code, the evidence is not terminal. A refused execution request should point to the finish or reopen operation and leave stored state unchanged.

### 11. Saved studies should contain their source (section 5)

Store the source once per study and disclose it when saving. A saved study whose code cannot be inspected is weak research evidence, and requiring a committed run is easy to forget. The disclosure should say that comments, literals and any admitted captures may be shared with the file.

Text-only inspection is the right default. It should escape terminal control characters. Verification should be described as proof that text is unchanged, never as proof that it is safe to run.

### 12. Separate identity from draws, but reconsider the draw input (sections 6 and 7)

Separating execution identity from draws is right. Holding draws fixed across a package change makes comparison clearer. Such runs are paired comparisons and should not be presented as independent replications.

Source-based draws have a cost. Moving inline code into a helper, or perhaps editing a comment, changes random results without changing intent. More seriously, if draws depend on generated bundle text, a formatting change in the generator could change economics for unchanged user code. That would breach a non-negotiable.

If source remains an input, derive draws from a versioned canonical form of the reachable user definitions. Wrapper text, list order and unused entries must have no effect. Because there is no compatibility obligation yet, the maintainer should also consider deriving draws from the declared seed and candidate settings alone. I prefer that option because it supports fair comparison between code variants.

### 13. Promotion and rolling evaluation need different severity (sections 6 and 7)

Warning is reasonable when a researcher deliberately promotes a different valid experiment. The difference must also be stored and shown with the result, because script warnings are easily lost.

Within one rolling evaluation, a train and test identity mismatch should be refused. The test result would otherwise be credited to a strategy that was not selected.

## Recommendations by Type

**Design defects to resolve**

- Lossy source, colliding keys and unrecorded function providers
- Any inspection path that can evaluate user code
- Development package edits that leave identity unchanged
- Draws that depend on generated wrapper text
- Conflicting rules for completed and interrupted requests
- Mixed identities within a rolling evaluation

**Product choices**

- Explicit lists, no recursion and refusal of unresolved dynamic lookup
- Whether small captured settings are ever allowed
- Exact versions as the default instead of a recorded warning
- Source storage in saved studies
- Warning on deliberate promotion of a different experiment

## Decisions for the Maintainer

1. Will the correctness repairs ship before composition? I recommend yes.
2. Will captured data follow one rule in both paths? I recommend refusal before CRAN.
3. How will development packages be identified? I recommend refusal unless a content fingerprint is available.
4. Is the state table in finding 10 accepted?
5. Will saved studies store source by default? I recommend yes, with disclosure.
6. Should source affect random draws at all? I recommend no. If it does, use a canonical form.
7. What refusal rate on independent realistic scripts would stop release? Set this before testing.

## Limitations

I saw no code, experiment output or repository, and I ran nothing. I cannot confirm that the demonstration worked, that the listed defects occur, or that the proposed checks are feasible. Overhead, package drift, failure recovery and cross-machine behaviour remain unproven. The usability predictions are inferences and should be tested with researchers. This record is a second response and does not bind the maintainer.

---

## Local evidence notes by Codex, outside the independent response

- Findings 1 and 10 describe a risk when adding version checks. Existing
  [terminal completion](../contracts.md#contract-persistence-run-lifecycle)
  already permits publication without strategy execution
  (`inst/design/contracts.md:2097-2102`, `R/backtest-runner.R:605-620`).
  A nonterminal retry restarts from pulse one (`R/run-resume.R:1-25`).
  The spike did not demonstrate an unrecoverable publication.
- Findings 3 and 5 should be read alongside the [clash experiment](../../../dev/spikes/strategy_helpers/composition/README.md)
  and [binding counters](../../../dev/spikes/strategy_helpers/response_evidence/bindings.csv).
  The former exercised one name clash. The latter tested active and delayed
  bindings in preflight. Neither established a general solution. The
  [roadmap](../ledgr_roadmap.md#next-release) excludes human sessions and
  adoption targets as release gates.
- For findings 8, 11 and 12 distinguish stored executable text from the
  author's script. The proposal does not promise to preserve comments or
  store every captured object. The source input to walk-forward draws is
  material (`R/sweep.R:321-332`, `R/walk-forward-identity.R:128-158`).
  The [spike](../../../dev/spikes/strategy_helpers/composition/evidence/sweeps.csv)
  covered ordinary sweeps only. Changing how draws are derived remains a
  proposal. No release rule or product choice follows from this response.
