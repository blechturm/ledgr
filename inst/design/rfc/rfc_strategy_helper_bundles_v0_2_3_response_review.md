# Which R functions ran this experiment? Response review

Role: record, RFC stage 4 for WS11 U3 and R4, v0.3.0. Codex, seed author, 2026-12-21.
Status: draft response review.
Authority: the maintainer accepted the review framing on 2026-12-21. This supersedes
the provisional notice on the [Type 2 response](rfc_strategy_helper_bundles_v0_2_3_response.md)
only. Product choices, cut order and implementation remain open.

**Revise [seed v1](rfc_strategy_helper_bundles_v0_2_3_seed.md).** Keep explicit
declarations. Broaden MASK-1 and give source precision its own disposition.
Test composition before choosing a storage format if one readable block is
acceptable. The [extended probe](../../../dev/spikes/strategy_helpers/response_review_findings.md)
ran against installed Cut 51. All seven original and nine new CSVs reproduced
on one Windows host. No proposed binding or composition code ran.

## 1. MASK-1 needs actual bindings, including values (F1–F3, P4)

- Attached dplyr made unqualified `lag` Tier 1 with no reported dependency.
  The author bought one share, fresh trusted recovery bought two under the
  same hashes. Serial and two-worker equity was 1,007 and 1,014 respectively.
  Substituting only `dplyr::lag` made it Tier 2, named dplyr and restored
  agreement. Numeric `setdiff` agreed on this input. That cannot justify
  silently choosing a provider. Refuse ambiguous masks, list all affected
  names and suggest explicit qualifications. Check the teaching example
  (`vignettes/strategy-authoring-tools.qmd:78,1040`).
- `findGlobals()` missed the calls in `weights <- weights(params)`,
  `signal <- signal(ctx)` and a call through a name assigned a number.
  All three passed Tier 1, then failed on fresh execution after extraction.
  A nested default and a masked operator changed trades under equal hashes.
  Check lexical scope, order and function versus value lookup, including
  defaults and named function references. Preserve genuine local functions.
  Filtering the globals list alone cannot work on either side
  (`R/strategy-preflight.R:281-298`, `R/strategy-extract.R:267-280`).
- Captured `gamma` failed after recovery. Adding the string `"threshold"`
  hid a capture and removed its Tier 2 warning. Captured `pi` changed two
  shares to three **with a different config**. Preserve legitimate Tier 2
  data with disclosure. A mistaken tier need not imply identical run keys
  (`R/determinism.R:137-164`).
- Active and delayed bindings each ran once during preflight before refusal.
  The rlang flag queries ran neither (`R/strategy-preflight.R:844-852`).
  Check before fetching or fingerprinting. Refuse uncertain user bindings.
  Share verified bindings across original execution, workers and recovery.
  Flags answer the narrow detection question. They do not prove a resolver.

## 2. Source precision is independently red (F3)

[Two literal strategies](../../../dev/spikes/strategy_helpers/response_evidence/literals.csv)
tested `1.0000000000000002 > 1` and `1 > 1`. Two shares versus one, identical
stored text and identical source and config hashes. Requesting the second
on the first ID returned two. Recovering the first and running afresh bought
one. Serial and worker agreement on the original missed this defect.

**SOURCE-1.** Default deparsing loses the distinction before hashing
(`R/determinism.R:48-50,166-171`, `R/strategy-provenance.R:59-79`).
Verify lossless source and distinct execution identity or refuse unsafe
input before registration. Keep this unbundled witness independent of
MASK-1. Rebinding or verifying the stored text alone cannot fix it.

## 3. Declaration and freezing are separate (F4–F7, P1)

Prefer an explicit named list for v2. Re-sourcing changed the old list's
outer call from two to one while its listed leaf still returned two and
the outer body was unchanged. A list retains definitions, not their lookup
environment. Check reachable definitions and stale conflicts at experiment
construction, freeze then, and never reconsult the script for that experiment.
A constructor needs a benefit beyond naming. Validate each definition in
its own scope before combining so a stray `ctx` or `params` cannot be supplied
by the wrapper. Keep reachable names in stable order. Reject hidden function
containers and helper data captures. Require qualified package calls in
helpers. Defer cyclic bundles until there is a use case and evidence for
recovery. Terminating graph traversal alone does not establish equivalence.

## 4. Identity and disclosure decisions survive composition (F8–F10)

- **P2.** Favour exact loaded direct versions for package-dependent execution,
  including workers and same-ID requests, checked before restart deletion.
  The [retry](../../../dev/spikes/strategy_helpers/evidence/retry.csv) changed
  trades under one config. Versions belong in execution identity, with no
  automatic change to random draws. Same-version rebuilds remain possible.
  Keep ordinary reads dependency-free. Specify how to finish interrupted
  publication without running code before tightening reuse. A blanket check
  could strand committed results (`inst/design/contracts.md:2097-2101`,
  `R/backtest-runner.R:470-517`).
- **F9 confirmed.** Changing a Tier 2 holding from one to two changed config
  and promoted equity from 1,007 to 1,014 without warning. Editing the body
  warned. Walk-forward sessions differed, train and test keys and seeds
  matched, test fills differed. Compare effective captures in the promotion
  audit and retain warning semantics. Decide candidate identity separately
  from seed policy. Equal draws alone are no defect (`R/sweep.R:824-846`,
  `R/walk-forward.R:408-415`, `R/walk-forward-identity.R:128-158`).
- **P3.** A reopened saved sweep exposed a hash but no source and had zero
  committed runs (`R/sweep-persistence-schema.R:61-89`,
  `R/sweep-persistence.R:593-599`). Prefer readable source once per saved
  sweep with a disclosure warning. Otherwise teach that sharing inspectable
  code requires a committed run. Source alone cannot reproduce Tier 2 data.

## 5. Is a composition spike worth doing? (F11)

**Yes, conditional on P1.** The handwritten inline control makes reuse of
existing run provenance plausible. It does not show that generated code
preserves lexical scope, avoids name capture or survives trusted recovery.
If individually addressable helper texts are required without parsing on
read, choose separate records directly. Otherwise resolve feasibility before
settling v2. An independent author owns any [charter](../rfc_cycle.md#spikes-inside-a-cycle).

First establish which standalone fixture bindings and literals can be checked
safely. Restrict the comparison to those inputs, without requiring a product
fix first. Compare generated and handwritten behavior through existing paths,
including fresh execution and nested edits. Account for per-pulse closure
creation. If economics diverge or faithful run inspection and execution need
another record or resolver, return to separate records. Independent version
or saved-sweep changes would not by themselves disprove composition.
No spike is chartered here.
