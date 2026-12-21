# Portable research in ledgr

Working note for the maintainer, 2026-12-21. This records the discussion
before governance updates. It does not change contracts, approve an API,
open a cut or claim that the proposed behaviour ships today.

## What we want a colleague to be able to do

I keep a baseline, a sweep, a promoted run and a walk-forward study together.
I close one DuckDB file and give it to a colleague who may use the data.
On a different machine they can verify the inputs, see why a trade was
refused, read the strategy and its helpers, and try a variation. Reading the
file never executes research code. Running a strategy is an explicit choice
and may require external packages. The original evidence stays intact.

## Two decisions for v0.3.0

**Keep the single-file workflow (Option A).** A current-format DuckDB file
can contain a sealed snapshot alone or the snapshot and many experiments.
Runs against the same snapshot reuse its data. Copying the closed file is
the sharing workflow. It transfers the whole store, including unrelated
research and any sensitive data it contains. Teach that limit and check
redistribution rights. Use one redistributable example in the Quickstart,
README and site, and verify it through an independent handoff.

**Include reusable R functions in this release.** A researcher should be
able to factor out sizing, ranking or estimation logic, reuse it across
strategies and preserve the version used by each run. Maintaining a package
should be optional. The desired workflow is settled. Function names, syntax,
dependency rules and the stored representation still need design and review.

## Where storage stands

The provider lake owns acquisitions, revisions and canonical builds. The
adapter selects data for ledgr. The sealed snapshot fixes the inputs for
execution. An experiment records what the researcher did with those inputs.
Keep the provider update cadence separate from the decision to publish a
new research snapshot. A path locates a file. It cannot establish identity.

The [storage probe](../spikes/snapshot_storage/probe_findings.md) changed
the priority of the work.

- Of 261.51 GiB in the local research workspace, 224.84 GiB was under
  experiments. Much was development evidence. Four canonical builds shared
  one stock acquisition. Repeated builds and copied workspaces deserve
  separate attention.
- Two fresh snapshots spanning eleven years took 208.76 and 209.76 MiB.
  Adding a month preserved every earlier bar. Storing both took 418.52 MiB.
  There is real duplication across snapshots, but this case supports keeping
  simple files for now. It does not establish typical costs or delta savings.
- Two actual vendor acquisitions also changed earlier observations. Appending
  only new dates would miss revisions. Input vintage and what a strategy was
  allowed to know at each pulse are separate concerns.

**Two defects remain.** On Cut 50, a renamed copy could verify and list
runs while readers still looked up the author's path. Changing working
directory could be enough. In a separate synthetic split-store case,
reconstruction accepted a different valid snapshot with the same ID and
wrote 1,031 over ending equity of 1,001. Check the actual source against
the run's recorded identity before any dependent reconstruction writes.
Rejection must leave stored results unchanged. Preserve genuine split-store
controls internally. Public external bindings, a catalogue and shared
repository infrastructure are outside the chosen release scope.

Prove relocation with the original absent, still present and replaced.
Compare existing evidence, including incomplete runs and selection history,
then verify that new work on the copy leaves the original and the sealed
inputs unchanged. A successful fresh run alone missed the defect.

## How to teach reusable research code

1. Start with a self-contained strategy. A tiny helper can live inside it.
2. Move reusable definitions into a trusted local R script. Source it during
   authoring, explicitly name the functions in a bundle and reuse that bundle
   in several experiments. Keep ordinary settings in parameters.
3. Show the same logic in a small personal R package. Teach exported
   functions, qualified calls, tests, versioning and how to preserve the
   package source and runtime dependencies for another researcher.

Illustrative authoring pattern only. The bundle API below does not exist yet.

```r
source("R/portfolio.R")
portfolio <- ledgr_helpers(
  rank_assets = rank_assets,
  size_positions = size_positions
)

exp <- ledgr_experiment(
  snapshot, strategy = momentum, helpers = portfolio,
  opening = ledgr_opening(100000), cost_model = ledgr_cost_zero()
)
```

In the Cut 50 preflight check, an inline helper passed, a sourced helper
called by name and a captured function both failed, and a qualified external
package call passed with external dependencies. An inline helper calling
`Sys.time()` failed. Sourcing alone does not preserve a function for someone
else. A package name alone does not preserve the installed implementation.

The helper design should freeze declared code and its dependencies, make
helper changes affect execution identity, and reject undeclared or mutable
dependencies recursively. Inspect stored source without executing it.
Test a small transition function and a substantial estimator after removing
the original script, changing a nested helper and starting fresh R workers.
Check runs, sweeps, walk-forward, restart and recovery. Preserve no-lookahead
and identical economics for the same verified inputs and code. Avoid
capturing the whole environment or automatically sourcing files on read.

The [WS11 checks](../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3)
and [due helper RFC](../../inst/design/rfc/README.md#strategy-helper-bundles)
still govern design and implementation. The change in direction is the
release commitment to solve reuse. Keep this decision separate from storage.

## Future research workflows to preserve

| Workflow | What matters |
|---|---|
| Organise hundreds of experiments | Build on labels, tags, archiving and comparison. Collections could look like folders and share a benchmark. Moving or renaming research must leave execution identities intact. |
| Find and compare | Query runs, sweeps and studies from R. An optional read-only [research browser](../../inst/design/horizon.md#h067) could show lineage, differences in assumptions and the first divergent decision. Flag incomparable periods and incomplete results. |
| Share a selection | Build a clean new file from selected runs or collections and the complete original snapshot. Preview disclosure of strategy code, helpers, notes, dependencies and linked studies. Make omissions explicit. Never leave unrelated research behind in deleted pages. A reduced dataset would need a separate identity and proof of sufficiency. |
| Import or consolidate | For matching verified inputs, preserve evidence and resolve ID collisions and linked records explicitly. Never silently associate results with different data. |
| Re-evaluate on a newer vintage | Pin the chosen vintage once and create new, linked runs from the old recipe. Compare the original window first, including warm-up and execution boundaries. Then measure extension separately. Repeating parameter selection asks a third question. |
| Share storage at scale | Consider immutable partitions, verified shared inputs and self-contained exports once multiple real updates justify them. Keep every retained snapshot independently recoverable and protect data referenced by old experiments. |

The [synthetic comparison](../spikes/snapshot_storage/probe.R) illustrates
why the window matters. A correction reduced ending equity from 1,001 to
999. Another session brought it back to 1,001, concealing the correction in
a comparison of end values alone. All of these future workflows remain
outside v0.3.0.
