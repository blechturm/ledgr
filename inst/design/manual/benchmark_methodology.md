# Benchmark Methodology


**Status:** Maintainer manual updated for the v0.2.0.1 four-phase peer
clock (LDG-2732).

**Authority:** Synthesis plus implementation trace. Binding release
scope remains in versioned spec packets and release-gate tickets. Public
benchmark claims require explicit future scope; this article does not
create them.

This article explains how ledgr’s local benchmark records are generated,
checked, and used for release decisions. It complements
`performance_arc_v0_1_8_x.qmd`: that article explains what the v0.1.8.7
to v0.1.8.10 performance arc found; this article explains how future
records should be produced and read.

> [!WARNING]
>
> **Internal methodology, not marketing**
>
> `dev/bench/` records are local maintainer evidence. They support
> attribution, regression checks, and release-gate review. They are not
> hosted package benchmarks and they do not authorize public speed
> rankings.

## The Short Version

ledgr has two benchmark families:

- **Self-profiling workload grid:** `dev/bench/shared/run_benchmarks.R`
  measures package-owned scenarios and splits durable run and sweep rows
  into setup, engine, results, fill-extraction, and per-fill surfaces.
- **Legacy peer benchmark:** `dev/bench/peer_benchmark/peer_benchmark.R` runs a
  shared SMA crossover fixture across ledgr surfaces and optional peers,
  then writes parity, performance, status, divergence, and environment
  artifacts. Each completed row separates reusable snapshot preparation,
  experiment setup, engine execution, and required result
  materialization.

Both families write generated records under `dev/bench/results/`, which
is local-only and ignored by git. Tracked reports and closeouts cite
record prefixes, not a constantly committed result directory.

### Two clocks, two questions

Every snapshot-backed performance record should distinguish:

- **cold end-to-end time**, from source-data preparation through the
  required result surface; and
- **warm research-iteration time**, from an existing unchanged, verified
  snapshot through experiment-specific setup, execution, and the
  required result surface.

Cold end to end answers the fair lifecycle question for an
apples-to-apples peer comparison. Warm iteration answers ledgr’s normal
research question: how long does the next experiment take after the
snapshot has been ingested, validated, sealed, and prepared once? Both
matter, and neither may be presented as the other.

Reusable preparation is paid again when source data or snapshot facts
change. Anything rebuilt for each strategy, parameter set, or run
belongs to the warm clock even if the current implementation calls it
setup or ingestion. For `N` experiments over one unchanged snapshot, the
workflow interpretation is:

``` text
workflow_total(N) = snapshot_prepare + N * warm_research_iteration
```

The legacy peer harness records these four measured phase fields:

``` text
snapshot_prepare_sec
experiment_setup_sec
engine_sec
results_sec
```

It derives, without estimating missing components:

``` text
cold_end_to_end = snapshot_prepare + experiment_setup + engine + results
warm_research_iteration = experiment_setup + engine + results
```

If an engine cannot expose a component, that field and any derived clock
that needs it are unavailable with a reason. They are never filled with
zero merely to make the arithmetic close. The retained `ingestion_sec`
performance column is a compatibility aggregate of snapshot preparation
plus experiment setup; new interpretation uses the four named fields.

Cross-package cold comparisons require comparable input, outputs, and
lifecycle boundaries. Cross-package warm comparisons additionally
require every package to start from its own already prepared native data
boundary.

Release-gate benchmark review asks:

1.  Did the relevant smoke command run?
2.  If a record run was required, does the closeout name the record
    prefix?
3.  Are phase boundaries explicit?
4.  Is parity checked before performance is interpreted?
5.  Are public speed claims absent unless explicitly scoped?

## Fresh Dense Oracle And Public-Run Baseline (v0.2.3)

The fresh harness at `dev/bench/peer_benchmark/dense/` is the first component
of the accepted peer-suite replacement. It uses public `ledgr_run()` and
native result facts, with an exact lossless deletion oracle. A0 remains an
independent check; the new driver never executes/imports it. The old peer
driver remains maintained until the later full-suite replacement review.

The new timing clocks differ from the legacy four-phase aggregate below:

| Clock | Start | End / included work |
| --- | --- | --- |
| Process cold | Parent launches isolated R | Installed-package import/bootstrap, raw input IO, snapshot creation/sealing, new experiment, run, fills/equity/cash/terminal asset holdings |
| Warm iteration | New experiment on the same unchanged sealed snapshot | New opening/book, feature declaration/hydration, run and the same required result materialization |

Installation, ordinary package byte compilation and common synthetic input
generation are outside both clocks. Cold is process-cold, not a claim of an
empty OS disk cache. Warm retains loaded namespaces and first-use work but
no precomputed feature payload or previous strategy/book state. Record
writing, control validation, closing handles and inter-book gc are untimed.
Phases include setup/run/results in both clocks, plus cold startup/import/
input/snapshot and an explicit residual. Excluded warm preparation is NA,
not an invented measured zero. Engine-only time remains diagnostic.

The fixed baseline uses transition-only SMA5/10, seed 20260530, cash 1e7,
zero cost/no risk and one-share positions: 12 x 90 is a fixed-overhead
check, 500 x 1260 is the daily anchor. Five separate processes per shape
run cold then independently reset warm. Shapes are counterbalanced across
repetitions. High performance and actual inherited 0xFFFF masks are required;
thread/JIT settings, background load and other-R checks are retained. There
are no automatic retries or speed threshold; invalid/censored rows remain
visible and leave readiness incomplete. Limits are 20 minutes per process
and 90 minutes for the measured window.

Each process retains native full-precision controls for fills, terminal cash/
equity, all asset quantities, opening/state reset and snapshot/config hashes.
Cold/warm and all repetitions must be identical before any future ratio.
RDS is the lossless primary record; readable CSV times use 17 digits. A small
row also checks the frozen native oracle; the large row is timing-only and
is not a claim of full-path parity. Observed persisted strategy-state and
equity rows report decision callbacks/pulses without timing instrumentation.

See `dense/timing_protocol.md` for exact commands and endpoint definitions;
`dense/timing_check.R --records=<record-dir> --gut` validates a record and
demonstrates four timing failures. The six oracle corruptions remain separate.
New timing records use `dev/bench/peer_benchmark/records/<id>/`; full native
records use `dense/oracles/<id>/`. The complete peer suite and Quarto report
remain required before any external parity, speed or memory claim.

## Record Generation Workflow

Use smoke rows while editing. Use record rows only when a ticket or
release gate needs stable evidence.

These examples use plain `Rscript`; substitute your full R path on
Windows if your shell does not resolve it.

Self-profiling smoke:

``` powershell
Rscript dev/bench/shared/run_benchmarks.R --preset smoke --repeats 1 --warmup 1
```

Self-profiling record:

``` powershell
Rscript dev/bench/shared/run_benchmarks.R --preset record --repeats 3 --warmup 1
```

Peer smoke:

``` powershell
Rscript dev/bench/peer_benchmark/peer_benchmark.R --preset smoke
```

Peer record:

``` powershell
Rscript dev/bench/peer_benchmark/peer_benchmark.R --preset record
```

B2 peer sidecar, when explicitly scoped:

``` powershell
Rscript dev/bench/peer_benchmark/peer_benchmark.R --preset record --compiled-accounting-model spot_fifo
```

The generic record preset remains unchanged. For the v0.2.0.1 final
measurement checkpoint, however, the compiled spot-FIFO row is required
and the exact record command includes
`--compiled-accounting-model spot_fifo`. Quantstrat is also a required
completed row for that checkpoint. It is provisioned only in a dedicated
isolated R 4.6.1 benchmark library, with the resolved versions and
GitHub SHAs recorded; it does not become a package dependency. An
unavailable compiled or quantstrat row blocks that checkpoint, while
other peer rows retain their explicit availability semantics.

Generated files stay local. Closeout documents should name the record
prefix and summarize the relevant rows, not commit raw results by
default.

## Repeatability Expectations

Benchmark repeatability is not byte-identical wall time. The
reproducibility standard is:

- the command, preset, seed, and source version are recorded;
- environment metadata is written beside the result files;
- phase columns reconcile to the declared boundary;
- parity status is explicit for peer rows;
- unavailable peers are reported as unavailable, not substituted;
- the closeout links the exact record prefix used for conclusions.

The benchmark harnesses guard against stale source where possible. They
are still local records: hardware, operating system, loaded package
versions, Python peer environments, and thermal state can change the
timing rows.

## Release-Gate Checks

The release gate should use benchmark evidence only for the scope that
the cycle touched.

Use the self-profiling workload grid when a ticket changes execution,
output handlers, fill reconstruction, feature projection, or B2
accounting lanes. Use the peer benchmark when a ticket changes
peer-comparison claims, parity surfaces, or reports that already cite
peer rows.

If the cycle is documentation-only, rendering the manual and preserving
existing benchmark caveats is often enough. Do not create a new
benchmark claim just because the release gate mentions benchmarks.

## Implementation Trace

This trace follows the Section 3.7 two-layer standard. It maps the
methodology to concrete harness files, record shapes, and release-gate
failure modes.

### Data Structures

Self-profiling records:

| Artifact | Shape |
|----|----|
| `_raw.csv` | one row per scenario/repeat with phase and count columns |
| `_summary.csv` | grouped summaries by scenario and persistence surface |
| `_environment.json` | package, source, host, and argument metadata |
| `_results.json` | machine-readable result bundle |
| `_summary.md` | local human-readable closeout scaffold |

Peer records:

| Artifact | Shape |
|----|----|
| per-engine equity/fill/trade CSVs | canonical comparison surfaces |
| `*_status.csv` | engine availability and failure reasons |
| `*_parity.csv` | tiered parity checks against canonical ledgr |
| `*_performance.csv` | phase-separated timing rows |
| `*_divergence_summary.csv` | first divergence and attribution detail |
| `*_environment.json` | source, package, Python peer, and input hash metadata |
| `parity_history/*.json` | historical parity snapshots by run |

### Code Anchors

| Boundary | Anchor |
|----|----|
| Self-profiling argument shape and default output dir | `dev/bench/shared/run_benchmarks.R:16` |
| Source-version guard | `dev/bench/shared/run_benchmarks.R:91` |
| Durable result extraction timing helper | `dev/bench/shared/run_benchmarks.R:335` |
| Durable scenario execution | `dev/bench/shared/run_benchmarks.R:355` |
| Durable row phase and per-fill fields | `dev/bench/shared/run_benchmarks.R:432` |
| Sweep scenario execution | `dev/bench/shared/run_benchmarks.R:479` |
| Sweep phase extraction | `dev/bench/shared/run_benchmarks.R:533` |
| Self-profiling record writes | `dev/bench/shared/run_benchmarks.R:695` |
| Peer argument shape | `dev/bench/peer_benchmark/peer_benchmark.R:12` |
| Peer four-phase shape and reconciliation | `dev/bench/peer_benchmark/peer_benchmark.R:199-291` |
| Peer durable and memory-backed boundaries | `dev/bench/peer_benchmark/peer_benchmark.R:342-558` |
| Peer status and unavailable handling | `dev/bench/peer_benchmark/peer_benchmark.R:726-792` |
| Python peer phase normalization | `dev/bench/peer_benchmark/peer_benchmark.R:843-942` |
| Peer phase-boundary labels | `dev/bench/peer_benchmark/peer_benchmark.R:973` |
| Peer performance rows | `dev/bench/peer_benchmark/peer_benchmark.R:991` |
| Peer parity rows | `dev/bench/peer_benchmark/peer_benchmark.R:1029` |
| Peer divergence attribution | `dev/bench/peer_benchmark/peer_benchmark.R:1217` |
| Peer output writes | `dev/bench/peer_benchmark/peer_benchmark.R:1273` |
| Peer main dispatch | `dev/bench/peer_benchmark/peer_benchmark.R:1452` |

### Lookup And Dispatch Mechanisms

`run_benchmarks.R` dispatches package-owned workload-grid scenarios. The
command line parser selects smoke or record, repeat count, warmup count,
scenario filters, seed, output directory, and optional
`compiled_accounting_model`. Durable rows call `ledgr_run()` and time
result extraction separately. Sweep rows call `ledgr_sweep()` and read
candidate telemetry columns for engine and result phases.

`peer_benchmark.R` dispatches a shared bars CSV through ledgr durable,
ledgr memory-backed, opt-in B2 memory-backed, ledgr built-in SMA,
quantstrat, Backtrader, zipline-reloaded, and LEAN surfaces. It compares
every peer row to canonical ledgr before performance interpretation. Its
phase validator rejects a completed row whose four measured phases do
not reconcile with the outer row wall within tolerance. An unavailable
phase must carry an explicit reason.

### Edge Cases

Fail-loud or fail-visible cases:

- invalid preset or non-positive repeat/warmup values in the
  self-profiling harness;
- stale installed ledgr version relative to source `DESCRIPTION`;
- unsupported `compiled_accounting_model`;
- peer surface unavailable because optional local Python/R dependencies
  are missing;
- ledgr durable vs memory-backed parity failure before peer rows are
  accepted.

Non-failing cases:

- unavailable peer rows remain status rows with reasons;
- raw generated files are ignored by git;
- record timing drift is expected across host state and should be
  interpreted through phase columns and closeout context.

### Hot And Cold Paths

Cold benchmark work includes reusable bars preparation, snapshot
construction, native bundle ingestion, experiment setup, feature setup,
peer environment initialization, execution, and required result
materialization. Harness-level metadata and report writes remain outside
an engine row and are not smuggled into an engine claim.

Warm benchmark work begins after the reusable native data boundary. It
includes experiment-specific construction, the measured execution
surface, and required result materialization. For a future
availability-enabled peer row, provider construction is warm setup when
it is rebuilt per experiment. The current peer workload declares no
availability facts and therefore measures no provider build. Result
materialization is warm work and has its own phase.

The release gate should read hot, warm, and cold phases separately. A
result extraction regression should not be described as an engine
regression, and a B2 engine win should not be described as a durable-run
speed claim.

The peer harness now records all four phases. Durable ledgr puts CSV
parsing, normalization, and sealed-snapshot creation in
`snapshot_prepare_sec`, then experiment and run-identity construction in
`experiment_setup_sec`. Memory-backed ledgr puts reusable bars matrices
and views in preparation, then feature projection and the execution
specification in setup. The peer engines use the equivalent native
boundary: prepared xts bars, grouped pandas bars, or an ingested Zipline
bundle are reusable preparation; strategy, portfolio, feed, and callback
construction are experiment setup. LEAN’s CLI-internal data load cannot
be separated from execution and remains honestly inside its engine
subprocess boundary.

Reusable feature or provider compilation belongs to snapshot preparation
only when it survives across the declared experiment set. In a future
availability-enabled peer row, the availability provider would be
rebuilt per experiment and therefore belongs to experiment setup. The
current peer row does not construct one. Required result extraction
belongs to every warm iteration; an optional or lazy result surface must
be timed and named separately rather than silently omitted.

### Concrete Examples

Closeout wording should be record-specific:

``` text
Smoke benchmark completed with:
  dev/bench/shared/run_benchmarks.R --preset smoke --repeats 1 --warmup 1

Record prefix used for release-gate comparison:
  dev/bench/results/ledgr_bench_record_YYYYMMDDTHHMMSSZ

Interpretation:
  Compare engine_sec and results_sec separately. Do not quote a public speed
  claim from this row.
```

Peer closeout wording should include parity:

``` text
Peer benchmark completed with:
  dev/bench/peer_benchmark/peer_benchmark.R --preset record \
    --release v0.2.0.1 --engine-set all \
    --n-inst 500 --n-days 1260 --fast 5 --slow 10 --seed 20260530 \
    --compiled-accounting-model spot_fifo

Parity:
  canonical ledgr vs memory-backed ledgr must pass before peer performance
  rows are interpreted. The compiled spot-FIFO row must match canonical ledgr
  exactly, and quantstrat must finish as DONE from its pinned isolated library.

Interpretation:
  Compare only under the report's declared same-host fixture and phase
  boundaries.
```

## Maintainer Checklist

Before closing a benchmark-sensitive ticket:

- Run the scoped smoke command or explain why the ticket is
  documentation-only.
- Record command, preset, repeats, warmup, seed, and source state.
- Link the result prefix when a record run was required.
- Confirm the four phase columns reconcile with the outer row wall.
- Confirm parity before interpreting peer performance.
- Report cold end-to-end and warm research-iteration clocks separately
  when a reusable snapshot is part of the workflow.
- Treat an unavailable phase as unavailable; do not estimate or
  zero-fill it.
- Keep raw results local unless the packet explicitly asks to track a
  report.
- Avoid public-speed-claim language.

## Source Links

- `../../../dev/bench/README.md`
- `../../../dev/bench/shared/run_benchmarks.R`
- `../../../dev/bench/peer_benchmark/peer_benchmark.R`
- `performance_arc_v0_1_8_x.qmd`
- `../ledgr_v0_1_8_7_spec_packet/benchmark_attribution_closeout.md`
- `../ledgr_v0_1_8_8_spec_packet/peer_benchmark_parity_closeout.md`
- `../ledgr_v0_1_8_9_spec_packet/v0_1_8_9_release_closeout.md`
- `../ledgr_v0_1_8_10_spec_packet/v0_1_8_10_release_closeout.md`

## Where Next

- Use `performance_arc_v0_1_8_x.qmd` for the performance history and
  caveated interpretation of v0.1.8.7 to v0.1.8.10.
- Use `sweep.qmd` for memory-backed sweep and B2 candidate execution
  boundaries.
- Use `execution_fold_core.qmd` for the fold hot path.
