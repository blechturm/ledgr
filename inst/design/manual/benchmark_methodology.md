# Benchmark Methodology


**Status:** Maintainer manual, updated for v0.2.3: the shared harness
for before/after regression gates (LDG-3155). The peer-clock sections
date from the v0.2.0.1 four-phase peer clock (LDG-2732).

**Authority:** Synthesis plus implementation trace. Binding release
scope remains in versioned spec packets and release-gate tickets. Public
benchmark claims require explicit future scope; this article does not
create them.

**Amended 2026-11-06 (pulse plumbing):** the [pulse plumbing
synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
Section 6, accepted by the maintainer on 2026-11-06 after the Type 1
final review (PASS_AFTER_PATCHES, patches applied in 0f531a04), adds
WS16 family-budget text to Before/After Regression Gates and Attributing
A Change With Profile Samples for the pending WS16 lean core only; see
the local notices there and the [appended skeleton
amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing).

**Amended 2026-12-21 ([macro plan revision 35](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-35)):**
current peer commands and records belong to the public repository
`blechturm/ledgr-bench`. The peer-driver commands in this article stay
until the ledgr retirement cut marks them historical. Before/After
Regression Gates and the shared harness `dev/bench/timing/` are unchanged.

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
- **Peer benchmark:** `dev/bench/peer_benchmark/peer_benchmark.R` runs a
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

A current-tree descriptive baseline records those clocks and exact
result controls without asserting an improvement. It is not a base arm
for a later regression ratio. Each same-engine before/after gate owns
its proportional protocol under `dev/bench/timing/protocols/` and uses
the shared paired timing harness. Tiny fixtures may diagnose fixed call
overhead but must not rank scaling. Cross-engine comparisons and
process-tree memory keep their separate peer-suite owners; phase and
worker memory keep their release-plan owner.

Reusable preparation is paid again when source data or snapshot facts
change. Anything rebuilt for each strategy, parameter set, or run
belongs to the warm clock even if the current implementation calls it
setup or ingestion. For `N` experiments over one unchanged snapshot, the
workflow interpretation is:

``` text
workflow_total(N) = snapshot_prepare + N * warm_research_iteration
```

The peer harness records these four measured phase fields:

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

## Timing Gates On The Maintainer Host

The fast-profile gate (`tools/run-test-profile.R`,
`tools/check-test-gate.R`) compares a wall clock with an absolute bound,
so the host conditions are part of the measurement. The maintainer host
is an i9-12900K with performance cores (logical processors 0-15) and
efficiency cores (16-23). A single-threaded R loop runs in about 2.15
seconds on a performance core and 5.2 seconds on an efficiency core, and
the Balanced power plan lets Windows schedule R on the efficiency cores.
On 2026-10-19 the same accepted tree took 148.88 seconds under Balanced
and 100.19 seconds pinned under High performance.

Time a gate under these conditions:

- the High performance power plan (`powercfg /getactivescheme`);
- the process affinity pinned to the performance cores before R starts,
  so every child inherits it: in PowerShell,
  `[System.Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF`,
  then call `Rscript` by its full path;
- background applications closed (audio workstation, launchers, video
  editors) and no other R session running;
- base and candidate runs alternating, one each in turn, when the record
  compares two trees, so drift over the session reaches both.

`run-test-profile.R` writes `power_plan` and `process_affinity` into
each run summary, so a gate record shows the conditions it was measured
under. A record whose summaries name another plan or an unpinned mask is
not gate evidence on this host.

## Before/After Regression Gates

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core
> only, the pulse-plumbing amendment supersedes the addressed clauses
> below. Shipped behavior changes only at the switch; unrelated rules
> and historical rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
> and the [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

A before/after regression gate asks whether a candidate tree is slower
than a base tree by more than a stated bound. This section governs those
paired gates only. It does not change the five-process descriptive
baseline, the peer-comparison policies or the fast-profile gate above;
they keep their own rules.

Every such gate uses the shared harness in `dev/bench/timing/` (runner,
measurement process, host checks and checker). A cut never copies or
forks it; it adds one protocol folder,
`dev/bench/timing/protocols/<protocol id>/`, holding exactly four files:

| File | Content |
|----|----|
| `matrix.csv` | one row per cell: `cell,workload,clock,args,pairs`; `pairs` is one integer of at least 8 on every row |
| `thresholds.csv` | `cell,bound`, naming every matrix cell exactly once |
| `workloads.R` | one function per workload, `function(args, work_dir)`, returning `list(seconds = <named clocks>, work = <string>)` |
| `protocol.md` | what is measured, clock endpoints, inputs, seeds, retained surfaces and why these bounds |

`dev/bench/timing/protocols/smoke-1/` is the minimal example. A changed
protocol is a new folder with a new id; an existing one is never edited
after its first record.

The rules:

- **Arms.** Base and candidate are pinned commits. Each is exported with
  `git archive` and installed with `R CMD INSTALL` into its own library.
  Every measured process loads ledgr from its arm’s library and records
  the loaded namespace path and the arm’s commit stamp; the checker
  refuses a row that loaded the other arm.
- **Pairing.** Each slot is one fresh R process for one cell and one
  arm. Within a pair every cell runs once per arm, the two arms back to
  back, base first in odd pairs and candidate first in even pairs. The
  checker verifies that order from the operating system’s process
  creation times, not from the runner’s plan.
- **Host.** Of the conditions in [Timing Gates On The Maintainer
  Host](#timing-gates-on-the-maintainer-host), the harness enforces the
  High performance power plan and affinity 0xFFFF. The runner refuses to
  start unless both hold and probes again before every slot. Every
  measured process records the affinity of each process from itself up
  to the runner. Each process is identified by PID plus creation time,
  and an affinity counts only when it was read from the process with
  that creation time, so a reused PID is never mistaken for its
  predecessor and an unreadable identity fails. A failure invalidates
  the window.
- **Background activity.** Gates run on the normal desktop. Background
  activity is recorded and never refuses, stops or invalidates a window
  (maintainer, 2026-10-29). Each host snapshot records:
  - the CPU load;
  - the top five processes by CPU-time increase since the previous
    snapshot (matched by PID plus creation time; processes that start
    and exit between snapshots are not seen);
  - other R processes, as an annotation.

  A wall-clock probe with alternating fresh-process pairs on a desktop
  with Positron, Chrome and Codex open gave A/A ratios within about 1%,
  while process CPU time was noisier
  (`dev/bench/timing/records/clock-probe/`). The harness therefore keeps
  wall time.
- **Short cells.** Under one second a cell swings about 5% per pair, so
  every timed section should last about 3 s or more. A protocol
  lengthens a short cell by repeating its timed path a frozen number of
  times inside one timed section, with distinct run identifiers per
  repetition.
- **Inputs.** The runner records the commit it runs from. Before the
  first slot it copies the six harness files and the four protocol files
  into the attempt and checks the copies against that commit. Every slot
  executes the copies, never the live files. After the window it checks
  the copies against the commit again, and any departure invalidates the
  attempt. The checker compares the saved copies with that commit again
  whenever it reads the record, so a copy changed after the run also
  fails.
- **Attempts.** A refusal before the window writes nothing, because
  nothing was measured. From the first slot on, the attempt is persisted
  in a newly created directory, numbered above the highest existing
  attempt:
  - the session, with its status;
  - the full slot plan, written before the first slot;
  - every executed row, including failures;
  - every unrun slot, when the window stops early;
  - one host snapshot before the window, one before every executed slot
    and one after the window;
  - the frozen inputs.

  The checker refuses a record whose plan, slots or snapshots do not
  cover the window exactly.
- **Another attempt.** A second attempt under the same label needs a
  recorded disposition of the first: its text, who wrote it
  (`maintainer` or `agent`) and, for a gate, the maintainer decision it
  rests on. The checker refuses a later gate attempt unless the
  disposition is the maintainer’s and names that decision. The first
  attempt stays in the record.
- **Statistic.** For each cell, the candidate median over the base
  median must be at most the cell’s bound. One attempt is checked as
  recorded:
  - no retry, dropped pair or re-pairing;
  - an invalid record fails before any ratio counts;
  - a cell over its bound stays a failure, and any exception is a
    separate maintainer record.
- **A/A records.** A record whose arms are one commit establishes
  validity and noise only. It is checked with `--aa`, which reports each
  ratio as a noise observation. Run on the normal desktop, it calibrates
  the noise a later gate on that desktop can expect. In gate mode an A/A
  record always fails.
- **Memory.** The harness has no memory sampler. Peak-memory gates wait
  for the peer suite’s sampler to land on the release branch.

A raw row records the slot, pair, cell, arm, clock, seconds, outcome and
work, plus the evidence the checker re-reads: launch time, PID, creation
time, affinity, the ancestor chain, other R processes (annotation),
power plan, loaded namespace path and commit. Arm and clock are
independent fields. A workload must report a work string, and every row
of a cell must report the same one. Records live under
`dev/bench/timing/records/<protocol id>/<label>/attempt-<n>/`, with the
frozen inputs in its `harness/` and `protocol/` folders. They are
committed when a cut names them as evidence, which is an exception to
the local-only rule for generated results above.

Launch the runner from the package root, in one PowerShell call that
pins the affinity first. Call `Rscript` by its full path; a bare
`& Rscript` does not resolve in PowerShell on the maintainer host.

``` powershell
[System.Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF; `
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/runner.R `
  --protocol=dev/bench/timing/protocols/<id> --base=<commit> --candidate=<commit> --label=<name>
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/check.R `
  --protocol=dev/bench/timing/protocols/<id> --record=dev/bench/timing/records/<id>/<name>/attempt-1
```

`--cells=<a,b,...>` times only the named protocol cells. A gate that
covers only some cells uses it, so it does not spend the window on cells
it does not gate. The runner records the subset in `session.csv`. The
checker applies the same subset and lists the other cells as not
measured; it never reports them as passing.

`dev/bench/timing/demo/check_demo.R` shows the checker failing on each
invalid case and passing its controls.
`dev/bench/timing/demo/frozen_inputs_demo.R` edits the live harness
during a smoke window and shows that later slots are unchanged, and that
an edit to a frozen copy invalidates the attempt.

WS16 family budgets use frozen floor v1 with only the owning stage
active; other stages are stubs. Measure cost above floor on both
reference workloads and a separate matched pinned no-regression
comparison under R11. Charge floor-resident work once to its owning
family. Include retained guards, copies and bounded output expansion in
the declared boundary; report loop and boundary clocks separately.
Per-function samples supplement these gated comparisons; WS16 is
excepted from the milestone-only rule. Paired gates use the unchanged
shared harness/protocol rules.

## Attributing A Change With Profile Samples

> Pulse-plumbing amendment (2026-11-06): For the pending WS16 lean core
> only, the pulse-plumbing amendment supersedes the addressed clauses
> below. Shipped behavior changes only at the switch; unrelated rules
> and historical rejection reasons remain. See the [pulse plumbing
> synthesis](../rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md)
> and the [appended skeleton
> amendment](../rfc/rfc_lean_core_skeleton_v0_2_3_synthesis.md#amendment-maintainer-2026-11-06-pulse-plumbing),
> accepted by the maintainer on 2026-11-06 after the Type 1 final review
> (PASS_AFTER_PATCHES, patches applied in 0f531a04).

Rule 16 of the v0.2.3 macro plan checks performance at milestones, not
per workstream. A cut that removes or adds hot-path work still reports
what it did to that work (maintainer, 2026-11-03). It reports profiler
sample counts for the functions it touches, not a wall-time verdict.

Wall time answers “is the run faster?” and folds every change into one
number. A saving and a new cost of the same size cancel and read as
noise. Per-function sample counts separate them. In the WS20 case:

- the first measurement was a 2% whole-run difference, inside the noise,
  which read as “the context-frame retirement did nothing”;
- the per-function diff of the decide stage showed what happened: 53
  samples of frame building were gone, and 58 samples of a new per-pulse
  `ledgr_utc()` parse had appeared;
- between the two measurement sessions the base build’s wall median
  moved by 0.4 s while its frame-building counts stayed at 25 to 32
  samples.

The method:

- Base and candidate are installed from pinned commits into separate
  libraries, as in the regression gates above.
- Each arm runs the same workload in fresh processes, alternating arms,
  with one `Rprof()` rep at a 10 ms interval per process and at least
  two processes per arm.
- Samples are assigned to the innermost fold stage on the stack, and
  within a stage counted per function on the callee side of the stage
  frame (`dev/bench/v0_2_3_fill_heavy_profile/classify.R` does the stage
  split).
- The report names each removed or added function with its before and
  after count, and the stage totals. A removal claim needs the removed
  functions at zero samples and a smaller stage total. If the total did
  not shrink, find what grew.

Sample counts are a decomposition, not a clock. They compare two arms on
one workload, interval and host. They support no whole-run or public
speed claim; those stay with the milestone measurements.

WS16 family budgets use frozen floor v1 with only the owning stage
active; other stages are stubs. Measure cost above floor on both
reference workloads and a separate matched pinned no-regression
comparison under R11. Charge floor-resident work once to its owning
family. Include retained guards, copies and bounded output expansion in
the declared boundary; report loop and boundary clocks separately.
Per-function samples supplement these gated comparisons; WS16 is
excepted from the milestone-only rule. Paired gates use the unchanged
shared harness/protocol rules.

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
- When the ticket removes or adds hot-path work, report before/after
  profiler sample counts for the functions it touches and the stage
  totals.
- Keep raw results local unless the packet explicitly asks to track a
  report.
- Avoid public-speed-claim language.

## Source Links

- `../../../dev/bench/README.md`
- `../../../dev/bench/timing/`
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
