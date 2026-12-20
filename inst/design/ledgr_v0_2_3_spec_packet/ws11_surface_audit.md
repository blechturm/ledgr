# WS11 Public Surface Audit: First Pass

Role: H4/C10 evidence, not an accepted disposition or a cut.
Status: opened 2026-12-10 on release `cd056d51`, while Cut 39 runs.
Mode: input to a Type 2 audit. The questions below are drafted from the
maintainer's [WS11 direction](macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3);
there has been no independent review or decision to change an export.

## The question

Which parts of core are needed for actual research and for a vendor
adapter using public interfaces? Keep the working path recognizable; fix
only redundant or misleading entry points with a demonstrated replacement.
Measure the package seam before proposing a package split. Do not equate
few tutorial uses with no research value.

## Prior research for the six WS11 tasks

The [Cut 39 persona findings and task map](../../../dev/spikes/research_ux/design_inputs.md)
link all six tasks to runnable R scripts, saved results and a comparison of
two inspection recipes. Use the two reopened, zero-fill runs as a starting
case for tasks 4 and 6. Cut 48 added cash-refusal disclosure after this
study. Check what the current display answers before assessing the remaining
work to trace a decision to its execution.

## Executed evidence and inspection so far

- The current `NAMESPACE` declares 182 explicit exports. All 182 have an
  alias in generated `man/*.Rd`. Count unique names from `export(...)` and
  compare with `\\alias{...}`; do not count S3 registrations as exports.
  This is a coverage census, not a usability score or a proposed freeze.
- The [sealed-data guide](../../../vignettes/data-input-and-snapshots.qmd),
  [strategy development](../../../vignettes/strategy-development.qmd),
  [sweep guide](../../../vignettes/sweeps.qmd), and
  [experiment store](../../../vignettes/experiment-store.qmd) supply three
  paths for the audit: seal native inputs and run; sweep and promote; reopen
  and inspect results or recover the strategy. References in these sources
  are observed use, not a fresh execution of every code chunk.
- Existing real-data WS14 runs and sweeps exercise native snapshot open,
  experiment, run and sweep with point-in-time Sharadar. The
  [Cut 38 record](../../../dev/bench/v0_2_3_cut38_fact_intervals/evidence/README.md)
  includes completion, durable read and retained sweep parity. It does not
  prove that every evaluation, objective or inspection projection is useful.
- On the private Sharadar package source, the current native snapshot
  adapter assembles bars, instruments, membership, lifetime, sessions and
  dividend facts before handing them to the exported `ledgr_snapshot_from_df()`.
  It delegates sealing, verification and execution to ledgr. A literal
  qualified-call scan of that package's `R/` found 26 distinct
  `ledgr::` names and no `ledgr:::` name; that is not proof against dynamic
  lookups or a whole-package compatibility result. A separate scan finds
  older benchmark/test helpers explicitly reaching deleted internals.
  Do not promote historical probes to adapter API requirements.
- The private crypto work is a second, still-pending seam witness. Use
  current public ingestion, point-in-time fact constructors, sizing and
  results. The old spike's rescale and hand-sized targets are evidence for
  WS10, not an appropriate vendor-side substitute. No adapter source,
  secrets, paths to vendor payloads, or rows need to enter this packet.

## First candidates (not removals)

| Area | Evidence on this tree | Next discriminating check |
| --- | --- | --- |
| Run inspection | `ledgr_run_fills()` and `ledgr_results(x, "fills")` call the same extractor (`R/backtest-fills.R`, `R/backtest-results.R`). Strategy Development teaches the latter. Historical export audit F4 already owns the candidate. | Compare live and reopened handles and check help/examples plus actual downstream callers before preferring one entry. No extra reader. |
| Promotion inspection | `ledgr_promotion_context(bt)` and `ledgr_run_promotion_context(exp, id)` reach one fetch, but the latter can read by ID without building a handle. The sweeps article teaches reopen and read. | Exercise both handle and read-by-ID workflows on one promoted run, including a split-store reopen; preserve the cheaper valid operation if it earns its place. |
| Retained-return projections | The v0.2.2 audit F1 names five shape-specific exports, still present. Sweeps teaches wide; Selection Integrity teaches panel. Seeing the same primitive is not proof that interoperability and missingness match. | Use one real sweep to identify consumers of the wide/panel/xts edges; compare retained axes, NA policy, ordering and classes before suggesting which are views versus separate product needs. |
| Broker opening | `ledgr_opening_from_broker()` always raises `ledgr_broker_adapter_not_supported`; help still names v0.1.7. Ordinary explicit opening is taught and no adapter is being introduced here. Export audit F6 already owns the candidate. | Check current external consumers and the OMS route, then offer a keep-or-retire decision. Do not create a broker seam to justify a stub. |
| Interactive feature layouts | `ledgr_pulse_features()` and `ledgr_pulse_wide()` are both taught in Indicators; Cut 9 deliberately separated inspection from strategy context. | Observe whether the two shapes serve different inspection tasks on real contexts before revisiting export audit F2. Do not reintroduce a frame in the pulse. |
| Reusable helpers (U3) | Strategy recovery is already public through `ledgr_run_strategy()`. The [preflight contract](../contracts.md#contract-strategy-reproducibility) does not generally admit unqualified user helper calls. This is not a request for arbitrary environment serialization. | Try one named transition helper and one real estimator, then a saved/recovered strategy and worker run. Identify the first reproducibility failure not handled by ordinary public composition before asking for a helper declaration. |

Keep the [older export audit](../audits/v0_2_2_export_shape_audit.md) as input,
not an implementation list. Ordinary workflows and true recovery surfaces
are needed even if names or documentation change. There is no basis yet for
moving runtime strategy context, native identity or results out of core.
Vendor acquisition and interpretation already earn a private adapter seam.

## Next pass, after the timing window

1. Use a single actual Sharadar parameter sweep and promoted run to put the
   H4 blocks to work: validation toolkit, business objective, sweep
   filtering/review/retention, and walk-forward inspection beyond open,
   scores and folds. Record which decisions each enables; measure no timings
   unless needed to explain a failure. Compare against the plain native path.
2. Exercise indicator development, signal wrapping and synthetic PIT
   fixture generation as developer/teaching workflows, not artificial tasks
   on a private vendor lake. Record their independent consumers before a
   decision. Finish the adapter/public recovery and U3 checks above.
3. Return per-block keep, simplify, retire or defer recommendations with
   callers and affected contract/help, and a short core-boundary ADR input.
   Reconcile against the accepted final API before WS12 edits the articles.
   The export-tier mechanism/timing stays conditional under rule 9.

This pass did not open a private data store or start R jobs during Cut 39's
timing window. It added no exports, tests, contracts or implementation
tickets. Findings that need execution or a maintainer decision remain open.
