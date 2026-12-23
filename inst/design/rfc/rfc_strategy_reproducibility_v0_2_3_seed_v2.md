# What must a colleague be able to reproduce?

Role: record, RFC stage 5 for WS11 in v0.3.0. Codex, 2026-12-22.
Status: draft seed v2. The maintainer endorsed simplifying the contract
around the core research workflow after [Stage 4](rfc_strategy_reproducibility_v0_2_3_response_review.md).
Authority: proposal only. [Cut 52](../ledgr_v0_2_3_spec_packet/tickets.yml)
stays paused at WS85. The [accepted helper decisions](rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md)
bind until explicitly superseded.

## 1. The promise

> ledgr records the strategy it ran, the declared inputs and requirements,
> and the results alongside the sealed research data. You can inspect the
> record without executing research code. With the required software you
> can explicitly recover the strategy. Given the same effective inputs and
> deterministic strategy behaviour, ledgr produces the same economic results.

The admitted definition governs from the first run. A direct console call
can behave differently. Preflight catches common mistakes. Only a fresh
execution and comparison can establish that a particular rerun matched.

In the [Stage 4 probe](../../../dev/spikes/strategy_reproducibility/response_review_findings.md),
changing R's model contrasts changed a purchase from one share to two under
matching hashes. Setting contrasts explicitly kept it at one. This was
one of eight selected public-path examples on one host. The pending WS85
analyser refused both versions of the model. We should let researchers
write the explicit version and teach why the choice matters.

## 2. One research workflow

1. Source a trusted script locally. Supply ordinary named functions through
   `helpers = list(score = score, allocate = allocate)`. Put settings in
   `params` and time-dependent inputs in causal snapshot data or features.
   A versioned personal package remains optional.
2. At construction, build the exact definition ledgr can save. Freeze its
   text, providers, settings and direct requirements. Show which helpers
   are included and which are omitted. Editing a script leaves an existing
   experiment unchanged. Rebuild the list and construct a new experiment to adopt edits.
3. Use `ex$strategy(pulse, params)` with a matching `ledgr_pulse_snapshot()`
   to try the admitted function. This checks one decision. Never run the
   original and rebuilt functions automatically. Today the field still holds
   the supplied function (`R/experiment.R:347-350,376-378`).
4. Run, sweep and walk forward with the same builder and fold. After sharing
   a closed file, inspect results and readable code without parsing strategy
   text, loading research packages or calling the strategy. Explicit trust
   permits reconstruction after verification. Preflight, construction and
   trusted recovery can load namespaces and run package hooks.
5. To repeat the research, restore the experiment settings, features, policies,
   opening, parameters and actual seed as well as the strategy and data.
   Reusing a completed ID returns recorded work. Compare a fresh ID for a rerun.

## 3. Where checks stop

**Names and callbacks.** Keep normal local scope and declared helpers.
Use ledgr exports, then the fixed R provider order in
`R/strategy-preflight.R:764-773`. Require qualification elsewhere. Keep
observed mask refusals, including attached packages. Record and verify
non-base providers. Never search the recipient's session for replacements.

For an uncertain local call, compare the observable callable fallbacks
outside the local definition. Refuse different targets or unsafe bindings
without forcing user promises or reading active bindings. The same verified
function is acceptable. Absence on both sides need not reject a callback.
An ordinary unresolved free call still refuses. Drop the obligation to prove
every possible argument at every call site (`R/strategy-scope.R:205-228`).
The [lookup observations](../../../dev/spikes/strategy_reproducibility/response_evidence/fallback.csv)
support the distinction. They do not prove coverage of dynamic dispatch.

**Formulas and quotation.** Permit ordinary formulas with explicit data.
Withdraw Stage 4's proposed special check for collisions between model
columns and providers. The same `pi` spelling can denote a supplied column
or fall through to base pi. The researcher owns the column check. Explain
that a missing column may silently bind another value. Do not infer schemas
or simulate model evaluation. Keep normal checks on executable calls,
defaults, nested functions and both forms of `bquote` interpolation. Preserve
private-carrier checks even in literal text. No blanket exemption inside `~`.

**Helpers.** Follow explicit references, including defaults and function
values. Compose only reachable definitions in one readable block. Unused
private code stays out of the file, identity and requirements. Do not
discover methods by dispatch. Never replace a listed function from the
workspace. Check obvious same-name conflicts without comparing transitive
environments. A [same-text wrapper](../../../dev/spikes/strategy_reproducibility/response_evidence/helpers.csv)
hid a changed leaf. No claim of freshness follows from passing this check.

**External state.** Refuse detected implicit user data, direct workspace
access and the existing forbidden operations before side effects. Keep RNG
and worker restrictions. Undetected dependencies can fail during execution
or silently affect results. Use the existing failure path without workspace
fallback. Researchers own external data, process options, registered methods,
locale, numerical libraries and their software environment. Teach explicit
model settings and stable ordering. No process fingerprint or R sandbox.

## 4. Proposed changes to accepted work

| Area | Proposed change before Cut 52 resumes |
| --- | --- |
| S2, S3, S4, S10, Section 8 item 2 · LDG-3374–3375 | Replace workspace equivalence and callable proof with the bounded checks above. Remove the search through other recommended packages. Keep exact source and provider verification. |
| D1–D2, S7–S8 · LDG-3382 | Drop transitive freshness proof. Retain the explicit list, separate root frame, captured-data prohibition and reachable-only storage. |
| S18 · LDG-3373–3375, 3383 | Reconcile changed refusal and provider expectations individually. Preserve independent MASK-1 and SOURCE-1 evidence, the WS85 F1 and F3 cases and F2's outstanding stored-path detector. |
| S11, S13 · LDG-3379, 3384 | Label tiers as preflight findings. Teach inspection, preview and recovery. No new reader, stored tier taxonomy or reproduction service from this RFC. |

Keep S5–S6 identity, S9 signals, S12 exact direct research package versions,
promotion and publication safeguards, draw rules, idempotence, causal APIs,
one fold and pre-CRAN format policy. The [speed gate](../ledgr_v0_2_3_spec_packet/macro_plan.md#cut-52-speed)
still covers setup and recovery. No performance gain has been measured.
No ticket is cancelled by this draft. The main savings are inside admission.

## 5. Two remaining product choices

1. **A listed helper visibly differs from a live function of the same name.**
   Prefer refusing at construction with rebuild or rename guidance. This
   catches the ordinary stale-list edit but makes intentional version
   comparisons less convenient. The alternative is to warn and use the list.
2. **A strategy explicitly reads an R option.** Prefer refusing direct
   `getOption()`, `options()` and `.Options` access and suggesting `params`.
   The alternative permits direct reads with disclosure. Either choice
   leaves indirect effects such as formatting and model defaults with the author.

No separate spike. The [response](rfc_strategy_reproducibility_v0_2_3_response.md)
and executed probes expose the tradeoffs. Synthesis should name the exact
supersessions and remaining evidence before any cut revision. The original
[seed](rfc_strategy_reproducibility_v0_2_3_seed.md) remains historical.
