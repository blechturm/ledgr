# Composing declared R helpers into one self-contained strategy, revision 2

Role: record, [helper RFC](../../../inst/design/rfc/README.md#strategy-helper-bundles), WS11.
Status: draft revision 2 by Claude Opus 5.5, 2026-12-21. Codex integrated the file-free revision.
Authority: [spike protocol](../../../inst/design/spike_protocol.md). No execution or implementation approved.

The maintainer accepted one readable block and the framing of the [review](charter_review.md)
of [revision 1](charter.md). F1 tests accidental capture. F2 tests drift within each form.
The scratch generator will not ship. This informs seed v2.

**Local evidence by Codex.** The [inline control](evidence/absent.csv) reproduced
after recovery and on [workers](evidence/sweeps.csv). A [nested edit](evidence/controls.csv)
changed both hashes and economics. The [extended probe](response_review_findings.md)
found binding and source failures without composition. MASK-1 and SOURCE-1
remain separate. Neither probe ran a generator.

## Empirical question

Can a generated strategy with nested helpers pass through existing execution,
source storage and trusted recovery, and produce the same economics as a
handwritten inline strategy, with no second resolver?

A second resolver is any product code that finds, loads or rebuilds a helper by
a route other than ordinary R scoping inside the one stored function.

## Two forms of the same two strategy callers

1. **Composed form.** Explicitly declared helper closures become nested
   definitions inside one readable strategy function. Each helper keeps its
   own callee in its own nested scope, using ordinary R lexical rules.
2. **Handwritten form.** A person writes each caller's logic inline from the
   standalone definitions before seeing the composed text. Inline the helper
   calculation without calling either function by name. Keep the caller's
   own local operation distinct.

The deliberate capture below guts the composed path in scratch.

## Cheaper prerequisite

Before generating code, can the chosen [research functions](research.R)
be interpreted unambiguously on their own and represented losslessly?

- **Binding.** Check free names and defaults against declared helpers and
  verified exports in each definition's own scope. No ambient data, forcing
  user promises or reading active bindings. A wrapper must not supply a
  missing name such as `params` by accident.
- **Literals.** Check bodies and defaults through the product's source
  representation in scratch. Literal types and values must survive exactly
  (`R/determinism.R:48-50`, `R/strategy-provenance.R:59-79`).

Reject unsafe inputs with a reason. No general resolver. If no meaningful
nested example qualifies, stop as inconclusive before generating code.

## Method

Start with one caller whose local function has the same name as the shared
helper's callee but a different economic meaning. The caller uses both the
helper and its local function. Compare trades on the same sealed inputs,
causal history, settings and seeds. Observe before writing a checker,
recording expected results or adding later cases.

Then add the second caller, which reuses the same helper without the name
clash. In both callers the helper must keep its standalone meaning. Compare
the two forms exactly for each caller on every path below, before and
after the edit.

Next, make a throwaway copy of the composed first caller in which the helper
wrongly picks up the caller's local function. Its trades must differ from the
handwritten form on the same data. If they do not, the comparison cannot
detect capture and cannot count as a pass. Revise the inputs and rerun both
forms and the probe within budget.

Keep the intentional edit separate. Change the declared body of the helper's
callee and make the matching change by hand in the handwritten form. Trades
must change from baseline in both callers, and the two forms must still
agree. Source and config identities must change within both forms. Record
warnings and errors. Later cases must follow observations.

## Separating shared defects from composition failures

Agreement between forms can hide drift that affects both. For each form and
caller, at baseline and after the intentional edit, also require agreement
within the form on these two paths.

- The original committed run matches its own trusted fresh execution. That
  execution has a new ID and starts from a closed copy of the store in a
  clean process without the author's bindings or script.
- Each serial sweep candidate matches its two-worker counterpart with the
  same execution seed.

Compare all exposed economic outputs exactly, including event timestamps, and
diagnostics where available. Run IDs and wall-clock run times may differ.
Within each form, equivalent fresh runs must retain source and config identity.
Hashes may differ across forms. Matching hashes never excuse different outputs.
Report shared drift without fixing it here. Check a control-only failure by hand.

## Constraints

- **Source fidelity.** Helper names and definitions must be recognizable
  in the composed block returned by `ledgr_run_strategy()`.
- **Safe inspection.** Respect the [recovery contract](../../../inst/design/contracts.md#contract-strategy-provenance).
  Default inspection must neither parse nor evaluate source. Only explicit
  trusted recovery may parse after verification. Observe the existing
  boundary without introducing another reader (`R/strategy-extract.R:180-193,238-249`).
- **Reproducibility.** Workers start without the author's workspace or startup
  files. The runner records the R version, locale, packages and random number
  settings. The same inputs must always generate the same text.
- **Provenance.** Evidence uses the identities and source records the product
  already writes.

## Scope and stop rule

Only test composition. Note per-pulse closure creation. Keep package policy,
saved-sweep storage, promotion audits and performance studies outside.
Unexercised promotion and walk-forward paths remain open for WS11.
Stop and return to the maintainer if matching the control requires a
second resolver or product change. Respect the initial ten-case limit.
Pause for discussion at 1,500 R lines total or a correction over 500 lines.

## Handoff

1. A runner that regenerates the raw evidence CSVs with one command.
2. A checker that reruns everything in a scratch directory and compares the
   results with the submitted CSVs. It names each field allowed to vary and why.
   Guard against changes during the run to `R`, `src`, `tests`, `NAMESPACE`,
   `DESCRIPTION`, `man` and `inst/design`, preserving existing edits.
3. An inventory showing one path gutted in a scratch copy and the failure that
   followed. It also records what was demoted, deleted and learned.

An independent reviewer who did not execute the spike reruns it, guts one
path and diffs the evidence. Record disagreements.

## Decision and closeout

- **Green** requires every comparison above to agree and the capture probe
  to differ as specified. The edit must take effect, inspection and recovery
  must obey their rules, and independent review must reproduce the evidence
  and the gutted failure. Green supports further design only.
- **Red** requires a failure traced to composition itself that can only be
  solved by another resolver or a product change.
- **Inconclusive** covers everything else, including a shared product defect,
  which blocks green but says nothing either way about composition.

In one page state the verdict and deciding clause, what ran, what seed v2
may use and what remains open. Link evidence. Red returns separate records
for consideration. No verdict authorizes implementation.
