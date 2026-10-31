# Peer Parity And Performance Benchmark

The fresh suite is under construction. Its first maintained component is the
[dense native oracle](dense/inventory.md) and the
[public cold/warm baseline](dense/timing_protocol.md). New compact timing
records live under `records/<record-id>/`; full native oracle data lives under
`dense/oracles/<record-id>/`. The [pre-C1 baseline](records/20261028-pre-c1/README.md)
is accepted at **9137a722** after independent Codex Type 1 PASS, recorded in
workstream 3's `tickets.yml` close_review; its README's candidate label is the
historical capture status. Native oracle **2499dc58** is also accepted. These
internal records make no peer or speed claim. The rest of the suite is owned
by accepted [cut 3](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml),
LDG-3139 through LDG-3154. Workstream4 is complete after independent
Codex review:45 fresh processes and90 financially checked cold/warm clocks,
five repeats for all nine workflows. Its [reviewed preliminary HTML](reports/20261030-ws4-observed/peer_suite.html)
shows full-output durable ledgr and separate canonical ephemeral/spot-FIFO
workflows, native disagreements, phase memory and observed background activity.
Workstream5 is complete after independent Codex Type1 PASS, first round with no findings. Its
[scaling, memory and session report](reports/20261031-ws5-observed/peer_suite.html)
contains235 completed processes/470 checked cold/warm clocks and seven
operator-unrun repeats. The maintainer curtailed the remaining N1000 ledgr
repeats: durable3, ephemeral2, spot-FIFO3; assigned peers have five. Ordinary
headline/scaling cells retain five observations, stress one descriptive case.
Maintainer2026-10-31 requires PMwR on every WS5 shape, adding20x23400 and
1166x7200. The accepted quantitative-only vectorbt addition raises the matrix
to116. Its existing Numba adapter covers native/headline/scaling/session
clocks and memory; rotation/authoring/custom callbacks/PIT remain deferred. The original
80-slot measured window is retained. Its70 non-PMwR observations combine
with32 new balanced PMwR/vectorbt scaling observations; the10 older PMwR
observations remain unpooled history. Session batches run actual N books
under the same cumulative budget and native contract.
Current workflow and clock boundaries are in [suite/protocol.md](suite/protocol.md).
Later lanes and integrated release reruns remain pending; the legacy driver
stays active until the replacement suite is accepted.

The commands and reports below belong to the **legacy peer driver**, which
stays maintained until the replacement suite's coverage and consumers are
reviewed. Existing commands remain supported; historical reports/records are
preserved. A0 remains a separate regression harness and is not deprecated.

The legacy driver has two separate outputs:

- a parity benchmark: do peer engines agree with the ledgr canonical row?
- a performance benchmark: how long did each local same-host row take under its
  declared timing boundary?

It is an internal maintainer artifact, not package documentation and not a
public release-note performance claim.

Run from the package root:

```powershell
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/peer_benchmark/peer_benchmark.R --preset smoke
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/peer_benchmark/peer_benchmark.R --preset record
```

The record preset is the primary artifact for closeout. It uses 100 instruments
and 252 daily bars. The smoke preset is only a harness verification.

## v0.2.0.1 Closeout Record

The v0.2.0.1 closeout deliberately overrides the unchanged record-preset shape
with this exact command:

```powershell
$env:R_PROFILE_USER = "C:\tmp\ledgr-batch10-profile.R"
$env:LEDGR_BATCH10_LIB = "C:\tmp\ledgr-quantstrat-batch10-lib"
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/peer_benchmark/peer_benchmark.R --preset record --release v0.2.0.1 --engine-set all --n-inst 500 --n-days 1260 --fast 5 --slow 10 --seed 20260530 --compiled-accounting-model spot_fifo
```

The exact ignored local record prefix is
`dev/bench/results/peer_benchmark_record_20260918T140507Z`. It was produced
from accepted Stage O source commit
`bcced9457de58f10f9c862c2890576a7370b1140`; the exact harness SHA-256 is
`6b7ab57149a6e17b0f386117b82c8e33ac19eb3eb84eda3be6995571230b5f2f`.
The prior `20260917T212008Z` private-fold bundle and `20260917T231851Z`
working-tree correction remain diagnostic history and are not rewritten. The
final record ran under R 4.6.1
ucrt on Windows build 26200. Quantstrat completed from
`C:/tmp/ledgr-quantstrat-batch10-lib` with quantstrat 0.25 at
`1114e4a1a8a3b68d2fb7a62b52d743cbc5e4b39f`, blotter 0.17.0 at
`dddb448f7a5d6eb63dfbe421ba80779e820a3601`, FinancialInstrument 1.3.0 at
`98bcf09fc80e25611897404dcd59321ef67850ac`, xts 0.14.2, and TTR 0.24.4.
Backtrader and zipline-reloaded completed through their pinned `uv`
environments. Local LEAN was unavailable because the configured CLI root uses
an obsolete organization layout; no hosted service was used.
An external one-second sampler over the complete benchmark process tree
recorded a 1,754.3 MiB peak across 964 samples. The earlier Stage O attempts
at `20260918T130244Z`, `20260918T132659Z`, and `20260918T134600Z` remain local
non-promoted records: the first omitted the registered peak field, while two
sampler-wrapper post-processing defects lost the subsequent peak samples.

Parity is interpreted before timing. The compiled spot-FIFO and canonical
public-sweep ledgr rows are exactly identical across canonical equity, fills,
and trades after normalizing only the engine label. The timed public surface is
the complete one-candidate `ledgr_sweep()` call plus retained-result accessors;
richer cash, position and fill surfaces come from a disclosed untimed internal
oracle. Durable ledgr differs from the canonical sweep by at most `4.01e-7` in
equity and is exact on fills. Backtrader and quantstrat pass the registered
equity-level tolerance
with classified residuals. Zipline meets that numerical threshold but has only
0.146 daily-return correlation, so the report labels it a weak-tolerance review
result rather than full parity. This is an internal same-host method record,
not a public ranking or a claim that the engines expose identical lifecycle
boundaries.

Render the Markdown report from the package root:

```powershell
& "C:\Program Files\RStudio\resources\app\bin\quarto\bin\quarto.exe" render dev/bench/peer_benchmark/peer_benchmark.qmd -P run_harness:false -P results_preset:record
```

## v0.2.0.2 Workstream 8 Alignment Record

The tracked report now renders the ignored local prefix
`dev/bench/results/peer_benchmark_record_20260923T001439Z`. It uses the same
500-instrument, 1,260-day workload and dependencies as the v0.2.0.1 record.
The Zipline adapter maps its 1,260 output sessions positionally to the 1,260
source-bar sessions after asserting equal counts. The corrected row retains
all 1,260 reference sessions and records daily-return correlation 0.987974.
The prior 0.146064 result remains historical evidence of the one-day label
misalignment; it was not rewritten. A 0.99 retained-row floor accepts the
known 1,250-row Backtrader warm-up boundary and rejects the regressed
1,008-row Zipline join. The complete sampled process tree peaked at
1,753.8 MiB across 892 one-second samples.

## v0.2.1.0 Release Record

The release gate's record renders the ignored local prefix
`dev/bench/results/peer_benchmark_record_20261001T055357Z`, measured from the
release commit `cfa8c67127aa3e0ebd27714c147f11891ae5cbe5` with:

```powershell
& dev/bench/peer_benchmark/run_record.ps1 `
  -RepoRoot "C:\tmp\ledgr-ws29" `
  -Release "v0.2.1.0" `
  -LedgrOrder "ttr-first" `
  -RProfile "C:\tmp\ledgr-release-0210-profile.R"
```

The release profile puts CRAN's duckdb 1.5.6, which the release requires,
first on the library path; the 2026-09-26 record below ran on duckdb 1.5.2, and
the environment sidecar does not record the duckdb version. Correctness,
canonical-versus-compiled differential parity, surface retention and peer
parity all pass; the public sweeps and durable ledgr are exact across 1,260
equity rows and 68,201 fills. LEAN was unavailable (obsolete local CLI root).
This is the second of two runs from the same commit and command; the first,
`peer_benchmark_record_20261001T053231Z`, passed the same checks with its
durable public TTR row at 64.89 seconds against 57.94 here and 60.94 in the
promoted record, while the other rows reproduced within about 8 percent. That
spread is host variance on one row, not a package change. Against the 2026-09-26
record every ledgr row is as fast or faster, but the unchanged peer engines
were also 5 to 22 percent faster, so no ledgr speedup is claimed. The sampled
process tree peaked at 2,284.1 MiB across 885 one-second samples.

## v0.2.2 Descriptive Release Record

The tracked report renders the ignored local prefix
`dev/bench/results/peer_benchmark_record_20261024T050123Z`, acquired from
source commit `3483a688` after accepted Workstream 53. The product tree is
unchanged from accepted Workstream 52 commit `0ffaaa0f`. The registered shape
is 500 instruments by 1,260 sessions. Public durable TTR, public one-candidate
sweep, compiled spot-FIFO sweep and built-in SMA rows complete; their required
ledgr parity surfaces are exact. Backtrader and zipline-reloaded complete with
their classified residuals. Quantstrat is unavailable because its isolated
library is absent, and LEAN is unavailable because the local CLI root uses its
retired layout. Missing phases remain `NA` with reasons.

The report separates snapshot preparation, experiment setup, engine and
required results; cold end-to-end and warm research-iteration clocks reconcile
to those phases. The sampled complete process tree peaks at 1,449.7 MiB across
486 one-second samples. These are internal same-host observations, not a
public ranking, cross-version speedup or general claim about R. The wrapper's
quantstrat environment sidecar records `UNAVAILABLE` when the declared library
does not exist instead of turning an honestly unavailable peer into a failed
benchmark record.

## v0.2.1.0 Public TTR Boundary Record

Workstream 17 replaces the private benchmark-only TTR wrapper with exported
`ledgr_ind_ttr("SMA")` in every published TTR-labelled row. The durable public
TTR and built-in SMA rows run in separate fresh R processes, and their metadata
must resolve the same R, library paths and package versions. The tracked report
renders the sampled prefix
`dev/bench/results/peer_benchmark_record_20260926T080725Z`, produced from
commit `c7d936ddccbdf7affbdcd1c9be22f7d8fdaa7eb0` with:

```powershell
& dev/bench/peer_benchmark/run_record.ps1 `
  -RepoRoot "C:\tmp\ledgr-ws12" `
  -Release "v0.2.1.0" `
  -LedgrOrder "ttr-first"
```

The feature axes and NA masks are exact. Public TTR and built-in values pass
the registered `1e-8` tolerance over 1,260,000 cells, with maximum absolute
residual `7.567e-10`; equity, fills and realized trades are exact. Timing does
not identify an indicator-source cost. The promoted TTR-first warm clocks are
53.02 seconds for public TTR and 68.33 for built-in. The six-permutation
attribution spike, not this fixed-order peer pair, establishes that every
source contrast changes direction by process position and that the old
9.57-second gap is order-confounded. A later built-in-first diagnostic is
excluded because its command was not recorded and its first-position clock
does not reproduce the registered attribution cell. The boundary correction
is not claimed as a package speedup. The sampled process tree peaked at
1,715.7 MiB across 1,036 one-second samples.

## Strategy Semantics

All engines use SMA crossover-event semantics:

- compute fast and slow SMA from the current close;
- enter long on a transition from `fast <= slow` to `fast > slow`;
- close on a transition from `fast > slow` to `fast <= slow`;
- market fills occur at the next bar open;
- final-bar target changes are not fillable.

The ledgr row stores the previous `fast > slow` relation in `state_update` and
reads it from `ctx$state_prev` on the next pulse. This matches the event-style
Backtrader `CrossOver`, quantstrat `sigCrossover`, the full zipline
`run_algorithm` row, and a real LEAN CLI row when that CLI is locally usable.

## Engine Rows

- `ledgr_ttr_canonical`: canonical ledgr row using exported
  `ledgr_ind_ttr("SMA")` features in a fresh R process.
- `ledgr_ttr_canonical_sweep`: public one-candidate sweep using the same
  TTR-backed features, with retained returns and trades inside the clock.
- `ledgr_ttr_compiled_spot_fifo_sweep`: the same public sweep with the explicit
  compiled spot-FIFO selector.
- `ledgr_builtin_sma`: ledgr diagnostic row using `ledgr_ind_sma()` in a
  separate fresh R process.
- `quantstrat`: R quantstrat crossover strategy when local packages exist.
- `backtrader`: uv-managed Backtrader row.
- `zipline-reloaded-full`: uv-managed zipline-reloaded row that writes a
  temporary csvdir bundle, ingests it, and runs `zipline.run_algorithm()`.
- `LEAN`: uv-managed real LEAN CLI subprocess row. If the local CLI is not
  configured, the row is `UNAVAILABLE` with the CLI failure reason.

Python peers live under `python/<engine>/`. Runtime uv cache, Python install,
and virtualenv paths are placed under `LEDGR_PEER_UV_HOME` when set, otherwise
under a temporary directory, so generated environments do not live under the
package tree.

## Outputs

Outputs are local-only under `dev/bench/results/`:

- shared bars CSV and input hash;
- per-engine canonical equity CSV;
- per-engine fills/trade tables where available;
- engine status and surface-status CSVs;
- Tier 1/Tier 2/Tier 3 parity CSV;
- performance timing CSV;
- environment JSON;
- benchmark method and exact harness SHA-256 in the environment JSON;
- compact Markdown summary;
- parity history JSON under `dev/bench/results/parity_history/`.

Parity failures keep the three-source attribution rule: ledgr, peer, or harness.
Residual divergences are attributed to indicator initialization, fill timing,
cost/margin defaults, position-sizing rounding, timestamp alignment, or float
ordering.

## Performance Boundaries

The performance CSV reports:

- `full_row_sec`: elapsed time around the whole harness call for that engine row;
- `snapshot_prepare_sec`: reusable native data preparation;
- `experiment_setup_sec`: per-experiment setup and public-workflow orchestration;
- `engine_sec`: the declared engine execution boundary; and
- `results_sec`: required canonical result materialization.

The boundaries are intentionally explicit. Durable ledgr timing is
`ledgr_run()` over the snapshot-backed fold with feature plumbing and durable
ledgr surfaces. Memory-backed ledgr timing is the public one-candidate
`ledgr_sweep()` workflow; its internal candidate engine/results clocks are
reconciled to the complete public call, and its untimed parity oracle is not
part of any reported phase.
For those sweep rows, `experiment_setup_sec` is the residual public-call wall
outside the candidate fold and inline-results clocks, plus experiment/grid
construction. It includes warm snapshot reads, matrix/view preparation and
retention assembly. Durable ledgr exposes no matching subclock: analogous work
inside `ledgr_run()` remains in that row's engine phase. Compare cold and warm
totals across those rows; the components explain each row's declared boundary.
Backtrader's core timing includes CSV read, feed construction, `cerebro.run()`,
and canonical output writes. LEAN is a real CLI subprocess boundary when
locally configured; no substitute loop is emitted. `zipline-reloaded-full` is
the full zipline row for this harness: it includes temporary csvdir bundle
construction, bundle ingestion, and `zipline.run_algorithm()`.

`cold_end_to_end` sums all four phases. `warm_research_iteration` excludes only
reusable snapshot preparation. Use those clocks across engines only when input,
output, and lifecycle boundaries are meaningfully comparable. Data or fact
changes invalidate snapshot reuse and incur preparation again.
An unavailable engine has `NULL` performance clocks in the report. Any elapsed
time for its failed wrapper attempt remains diagnostic metadata, not a benchmark
result.

The tracked report uses `ggplot2` for every figure. Base-R plotting is not part
of the report path.
