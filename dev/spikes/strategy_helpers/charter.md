# Spike Charter for Composing Declared R Helpers into One Self-Contained Strategy

Role: record, [helper RFC](../../../inst/design/rfc/README.md#strategy-helper-bundles), WS11.
Status: draft by Claude Opus 5.5, edited by Codex, 2026-12-21. Pending review.
Authority: [spike protocol](../../../inst/design/spike_protocol.md). No execution or implementation approved.

The maintainer accepts one readable source block for inspection. This spike
would inform seed v2. Any generator it needs is scratch code that will not ship.

**Local evidence note by Codex.** Claude drafted from a file-free brief.
Codex linked the probes and aligned terminology and checks with ledgr here.
The [inline control](evidence/absent.csv) reproduced after recovery and on
[workers](evidence/sweeps.csv). A [nested edit](evidence/controls.csv) changed
both hashes and the economics. The [extended probe](response_review_findings.md)
found binding and numeric source failures without composition. MASK-1 and
SOURCE-1 remain separate. Neither probe ran a generator.

## Empirical question

Can a generated strategy with nested helpers pass through existing execution,
source storage and trusted recovery, and produce the same economics as a
handwritten inline strategy, with no second resolver?

A second resolver is any product code that finds, loads or rebuilds a helper by
a route other than ordinary R scoping inside the one stored function.

## Alternatives

1. **Handwritten inline strategy.** A person writes the helper logic directly
   into the strategy. This is the control.
2. **Generated nested strategy.** A scratch generator places the declared helper
   definitions at the top of the strategy body.

Both are stored as a single function. No outer expression or fallback form.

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

An input that fails either check is rejected with a reason. The spike does not
search for missing names or grow into a general resolver. If no meaningful
nested example passes, the spike ends as inconclusive before any generator is
written.

## Method

Start with one seam. Generate one ordinary strategy from declared definitions
and run it through existing ledgr paths. Observe before adding cases. A useful
comparison must exercise a nested call that affects trades and reuse the same
helper in two callers. A trivial helper cannot support a pass alone.

Use the same sealed inputs, causal access, settings and seeds. Compare
committed runs, serial and two-worker sweeps, and fresh execution after
trusted recovery from a closed copy without the script. Use new run IDs.
Compare exposed economic results exactly within each path, including fills,
cash, equity and diagnostics where available. Preserve economic timestamps.
Compare candidate outputs where sweeps expose only summaries. Record errors
and warnings. Source hashes may differ across forms. Within a form, unchanged
inputs must retain source and config identity on equivalent fresh runs.

The spike then changes the inner helper in a way that should alter trades and
makes the matching edit in the handwritten strategy. Source and config identities
and economics must change in both alternatives, and the new economics must match. An
unchanged result suggests a stale or unused definition.

Raw observations come before any checker or expected results. Later cases are
chosen from those observations, and each records what prompted it. Extend
through promotion and walk-forward only where needed to isolate an observed
difference. Unexercised paths remain open for WS11.

## Points the design must respect

- **Source fidelity.** Helper names and definitions must be recognizable
  in the single block returned by `ledgr_run_strategy()`.
- **Safe inspection.** Respect the [recovery contract](../../../inst/design/contracts.md#contract-strategy-provenance).
  Default inspection must neither parse nor evaluate source. Only explicit
  trusted recovery may parse after verification. Observe the existing
  boundary without introducing another reader (`R/strategy-extract.R:180-193,238-249`).
- **Reproducibility.** Workers start without the author's workspace or startup
  files. The runner records the R version, locale, packages and random number
  settings. The same inputs must always generate the same text.
- **Provenance.** Evidence uses the identities and source records the product
  already writes.

## Separating shared defects from composition failures

A defect seen in both alternatives is shared. It is reported to the maintainer,
is not fixed here and makes the case inconclusive for composition. A failure
only in the generated strategy counts against composition once the inputs have
passed the prerequisite. A failure only in the handwritten strategy points to a
faulty control and is reviewed by hand.

## Scope and limits

Only the composition seam is in scope. Note per-pulse closure creation.
Package version policy, saved-sweep storage, promotion audit changes and a
performance study stay outside. Initial cap of ten cases. Stop for discussion
at 1,500 R lines total or a correction over 500 lines.

## Stop rule

Stop when the generated strategy cannot match the handwritten one without a
second resolver or product change, or when a limit is reached. Only the
maintainer may recharter the work or raise a limit.

## Handoff

1. A runner that regenerates all evidence with one command, with its CSVs of raw
   observations.
2. A checker that reruns everything in a scratch directory and compares the
   results with the submitted CSVs. It names each field allowed to vary and why.
   Guard against changes during the run to `R`, `src`, `tests`, `NAMESPACE`,
   `DESCRIPTION`, `man` and `inst/design`, preserving existing edits.
3. An inventory showing one path gutted in a scratch copy and the failure that
   followed. It also records what was demoted, deleted and learned.

An independent reviewer who did not execute the spike reruns it, guts one
path and diffs the evidence. Record disagreements.

## Decision and closeout

The one-page closeout states the verdict and deciding clause, what ran,
what seed v2 may consume and what remains open. Link claims to evidence.

- **Green** means the prerequisite passed, the meaningful nested example matched
  in every setting and the changed definition took effect. All completed cases
  matched, inspection and recovery obeyed their rules, and review reproduced the
  evidence and saw the gutted path fail.
- **Red** means a composition failure could not be resolved without a second
  resolver or product change.
- **Inconclusive** means anything else, including a shared defect that blocks
  judgment or a limit reached before the evidence was complete.

Green supports considering composition in seed v2. Red returns separate
records to the maintainer for consideration. Inconclusive names the missing
observation. No verdict authorizes implementation.
