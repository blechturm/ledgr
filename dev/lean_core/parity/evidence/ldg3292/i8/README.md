# LDG-3292 item 8: the deferred resource gates on the final candidate and the pin

## Answer

**One gated cell fails: the first checkpoint's W3 preparation-peak claim on
500 x 1,260.** The candidate's preparation peak is above the pin's there:

- one process: 429.7 vs 415.4 MiB (1.034);
- two harness processes: 428.7 vs 388.4 MiB (1.104).

The criterion is "at most the pin". The cells at 2,520 and 5,040 sessions
pass at 0.95-0.97 and 0.83-0.87. This failure is reported, not attributed,
rerun or worked around. The 2026-11-09 acceptance of the 456 vs 455 MiB
cell is not applied to it.

Every other gate with a numeric criterion passes:

- **H1 resource gate.** All five ratios are within 1.10 (ledgr-research
  `3abf009`, cited, not rerun here).
- **No whole-history bar frame.** The largest single bar fetch is 0.8, 0.4
  and 0.2 of the bars, against 1.0 on the pin.
- **Sweep agreement.** Sequential and two-worker sweeps agree exactly, on
  both arms and between them.
- **Worker origin.** Every daemon loaded its own arm's library.
- **Transport ratio.** The portable ratio is 0.059 (below 10%). On H1 it
  is about 0.126, at or above 10%. That routes it to the maintainer, who
  already declined to build shared memory on 2026-10-22.

The D3 capacity, terminal, finalization and reader peaks, and the other
first-checkpoint residuals, have no numeric criterion. They are recorded
below as observations for maintainer disposition.

DuckDB leftovers: ledgr disconnects every connection explicitly, but about
half of the driver objects it creates are never shut down explicitly; the
garbage collector finalizes them. Both arms behave identically. None of
those drivers is still a valid open database when checked.

## Arms and host

- **Pin:** `7f65733f`, installed at `C:/Users/maxth/ledgr-wt/pin-lib-7f65733f`
  (marker `LEDGR_INSTALLED_FROM_COMMIT`, `ledgr.rdb` md5 `67111be6...`).
- **Candidate:** the switch build `aeeb87d7`, installed at
  `C:/Users/maxth/ledgr-wt/cut28-lib-final` (`ledgr.rdb` md5 `e30c44ce...`).
  The library has no commit marker. Its `ledgr_pulse_context_helpers()`
  still has the inline `hold()` fast path, which `b2949cae` (WS49 close
  review C1) later moved into `ledgr_pulse_context_current_targets()`. So
  this is the `aeeb87d7` build, the same one H1 measured, not today's
  `R/`. `R/` has changed since `aeeb87d7` in two files (`fold-loop.R`,
  `pulse-context.R`); the brief said `R/` was unchanged.
- **Host:** High performance plan, recorded per cell. `driver.R` was
  launched through `run.ps1` with P-core affinity 0xFFFF, so every worker
  and daemon inherits CPUs 0-15. The working directory was
  `C:/Users/maxth/ledgr-wt/cut28-scratch/i8-run`, a neutral directory.
  - Each worker refuses a ledgr source tree as its working directory, and
    refuses a non-NULL `ledgr_parallel_ledgr_source_path()`.
  - Each worker checks that ledgr loaded from its arm library.
  - Each sweep daemon records its loaded ledgr path, `ledgr.rdb` md5,
    debug mode and the source path it was sent. `daemon_origin_ok` is
    TRUE in every two-worker cell (`worker_origin.csv`).
  - No other R process of this item ran. The two idle Positron `ark.exe`
    kernels are recorded as foreign R in `cells.csv`.
- **Arm order:** arms alternate within every repetition. Two repetitions
  per cell. The record ran from 2026-11-29 13:01:15 to 13:21:30 local time.
- **Snapshots:** each arm built its own sealed store per workload. The
  snapshot hashes match across arms for every workload.

**A first record was discarded.** The first record (`record1`, scratch
only, not committed) had a sampler defect. `ps::ps_children()` walks the
whole Windows process table, and the once-a-second descendant scan
stretched the sampling interval to about 3.8 s. That is H1 attempt 1's
failure again. The sampler now reads only known handles: the workers from
processx, and the daemons from the pid each writes when ledgr loads. The
interval is 0.031-0.048 s. Only the second record is used.

## Method

- **`worker.R`** runs one measured process on one arm. It wraps namespace
  bindings to write timestamped marks: fold entry, first strategy call,
  terminal start, evidence write, fold exit, `ledgr_run_finalize`, every
  `ledgr_diagnostic_decision_order_bad` call, and each reader. It also
  reads the candidate's typed fold records when the terminal publication
  creates its diagnostic writer. `R/` is not changed.
  - **The preparation boundary** is the first strategy call. On both arms,
    every preparation step, inside the envelope or before it, has run by
    then. In the candidate the valuation state, which LDG-3217's boundary
    used, is built only when marks are needed. The momentum workload never
    builds it.
  - **Preparation peak** is the process's own lifetime peak private commit
    (PeakPagefileUsage) at that mark, as in LDG-3217.
- **`driver.R`** runs the cells and samples every worker and daemon about
  every 40 ms.
- **`summarize.R`** cuts the samples into windows between marks and writes
  the CSVs. A gate compares the larger value of each arm over repeats and
  processes, as LDG-3217's `summarize.R` does.
- **Workloads:** the registered portable shapes. Momentum (LDG-3217's
  memory workload) at 500 x 1,260, 2,520 and 5,040 sessions; the
  fill-heavy 500 x 1,260; crossover 10 x 7,200; and the exception-heavy
  200 x 500 of `parity/loop_memory.R`. Every run is followed by the fills,
  equity, full-diagnostics, point-explanation and history-explanation
  reads.

Reproduce, from a neutral directory:

```
powershell -NoProfile -ExecutionPolicy Bypass -File i8/run.ps1 -Wd <neutral dir> -Log <log> i8/driver.R --pin=<pin lib> --cand=<candidate lib> --work=<new dir> --plan=record
Rscript i8/summarize.R --work=<that dir> --out=<evidence dir>
```

## Gates

Definitions and sources are in `gates.csv`; every row is in `results.csv`.
Values are MiB of private commit unless stated otherwise.

| gate | workload | pin | candidate | ratio | criterion | verdict |
| --- | --- | ---: | ---: | ---: | --- | --- |
| G1 W3 preparation peak, one process | momentum 500 x 1,260 | 415.4 | 429.7 | 1.034 | <= 1.000 | **fail** |
| G1 | momentum 500 x 2,520 | 598.6 | 582.4 | 0.973 | <= 1.000 | pass |
| G1 | momentum 500 x 5,040 | 1,003.7 | 832.9 | 0.830 | <= 1.000 | pass |
| G2 W3 preparation peak, two harness processes | momentum 500 x 1,260 | 388.4 | 428.7 | 1.104 | <= 1.000 | **fail** |
| G2 | momentum 500 x 2,520 | 614.5 | 583.9 | 0.950 | <= 1.000 | pass |
| G2 | momentum 500 x 5,040 | 1,007.2 | 873.6 | 0.867 | <= 1.000 | pass |
| G3 W3 preparation peak on private H1 | H1 | - | - | - | <= 1.000 | not run: maintainer disposition needed |
| G4 largest single bar fetch / all bars | momentum 1,260 / 2,520 / 5,040 | 1.0 / 1.0 / 1.0 | 0.8 / 0.4 / 0.2 | - | < 1 | pass |
| G5 preparation-peak growth, 1,260 to 5,040 sessions | momentum | +588.3 | +403.2 | - | reported | observation |
| G6 run and process peaks, and the step that sets them | six workloads | see `results.csv` | | | none | observation |
| G7 retained views on the r1-r6 request workload | - | - | - | - | none | not measured: maintainer disposition needed |
| G8 preparation-phase process-tree peak, two processes | momentum 1,260 / 2,520 / 5,040 | 752.6 / 1,103.7 / 1,727.0 | 816.1 / 1,006.1 / 1,438.7 | 1.084 / 0.912 / 0.833 | none | observation |
| G9 LDG-3210 store-wide validation: peak rise inside its calls | momentum 5,040; fill-heavy | 1,037.1; 1,801.7 | 1,426.0; 1,824.8 | 1.375; 1.013 | none | observation |
| G10 H1 paired resource gate (`3abf009`) | H1 | 1,747.1 / 3,564.5 / 2,409.3 / 2,438.2 / 3,722.2 | 1,729.0 / 2,805.5 / 2,419.1 / 2,447.7 / 3,732.1 | 0.990 / 0.787 / 1.004 / 1.004 / 1.003 | each <= 1.10 | pass |
| G11 sweep outcome agreement | momentum 500 x 2,520, workers 1 and 2; H1 (`3abf009`) | identical | identical | - | identical | pass |
| G12 transport ratio | momentum 500 x 2,520 | 0.063 | 0.059 | - | < 0.10 stays rejected | pass (below 10%) |
| G12 transport ratio | H1 (`3abf009`: 471.9 MiB staged) | 0.127 | 0.126 | - | >= 0.10 routes to the maintainer | routed (already declined 2026-10-22) |
| G13 read-side peak on H1 | H1 | - | - | - | none | not in `3abf009`: maintainer disposition needed |
| G14 sweep parent / parent-plus-daemon peak, two workers | momentum 500 x 2,520 | 624.2 / 1,132.5 | 590.7 / 1,100.3 | 0.946 / 0.972 | none on portable | observation |
| G14 worker origin | momentum 500 x 2,520 | arm lib | arm lib | - | each daemon on its arm | pass |
| G16-G19 D3 capacity, terminal, finalization and reader peaks | six workloads | below | | | none (D3) | observation |
| G20 DuckDB leftover objects | momentum run and sweep; exception-heavy run | below | | | none | observation |
| I0 cell integrity | all 50 cells | | | | arm library, neutral directory, plan, affinity | pass |
| I1 run result agreement | six workloads | | | | equity and fee-free fills identical across repeats and arms | pass |

### G1/G2: the failing cell

Each process's preparation peak, in MiB:

| arm | one process | two processes |
| --- | --- | --- |
| pin | 415, 389 | 387, 388, 378, 384 |
| candidate | 430, 427 | 425, 429, 421, 413 |

On both arms the peak is first shown between the store-wide
order-validation marks before fold entry: from the exit of the first
`ledgr_diagnostic_decision_order_bad` call to the entry of the second, or
inside one of those calls. On one pin process it is shown inside
`ledgr_history_substrate_for_experiment`. This records only where the
marks show the peak, not its cause.

LDG-3217 measured this cell at 456 vs 455 MiB against the earlier pin
`d5b3a151`. The maintainer accepted that cell on 2026-11-09, and that
acceptance does not cover this record.

### Residual observations (G5-G9)

- **Run and process peaks (G6).** On every workload but the
  exception-heavy one, the run peak is set inside the third store-wide
  order validation, the publication call during the fold, on both arms.
  The process peak with reads is set inside the fourth, the first public
  read's cold validation. The exceptions: the pin's crossover run peaks in
  the third; on exception-heavy the pin peaks at finalization and the
  candidate in the diagnostics read.
  - The exception-heavy run's peak is set in or just after finalization.
  - Process peaks, pin vs candidate: momentum 1,331 vs 1,377 (1,260),
    1,733 vs 1,773 (2,520), 1,829 vs 2,096 (5,040); fill-heavy 2,399 vs
    2,402; crossover 524 vs 497; exception-heavy 376 vs 386.
  - These are the process-peak steps that preparation does not move. Their
    owner is the diagnostic codec validation, which LDG-3210 owns in WS9b.
- **Store-wide validation calls (G9).** Every `ledgr_run()` calls
  `ledgr_diagnostic_decision_order_bad` three times on both arms, and the
  first public read calls it once more. On momentum 5,040 the peak rise
  inside those calls is 1,426 MiB on the candidate against 1,037 on the
  pin. No numeric criterion applies, and LDG-3210 stays routed to WS9b.
- **Preparation-phase process-tree peak (G8).** This was not measured in
  WS28; it is measured here (two-process cells). It follows G2's pattern:
  the candidate is above the pin only on 1,260 sessions.
- **History summaries and retained reads (G7).** These were not measured
  on the r1-r6 request workload. The `dev/bench/v0_2_3_ws28_prep_diag`
  harness binds pin-internal readers.
- **Private H1 preparation cell (G3).** Not run here: it needs the private
  store on E:, which this item does not touch. The O2 brief lists it as
  the outstanding private H1 preparation check.

### D3 (G16-G19, candidate unless both arms are given)

**Capacity at terminal start.** The terminal batch row limit is 65,536 on
every workload.

| workload | used / allocated rows | terminal batches | largest batch | owned typed records |
| --- | --- | ---: | --- | ---: |
| crossover 10 x 7,200 | fills 7,971/8,192 | 4 | 54,090 rows, 5.8 MiB | 2.2 MiB |
| exception-heavy 200 x 500 | explicit decisions 100,000/131,072 | 4 | 32,764 rows, 5.2 MiB | 8.7 MiB |
| fill-heavy 500 x 1,260 | fills 67,725/131,072 | 22 | 59,500 rows, 6.4 MiB | 19.2 MiB |
| momentum 1,260 / 2,520 / 5,040 | fills 904/1,024, 2,058/4,096, 4,132/8,192 | 2 / 4 / 6 | 28,500-56,000 rows, 3.1-6.0 MiB | 0.5 / 1.3 / 2.4 MiB |

Pulse headers and equity are allocated once at the pulse count and fully
used. The other records grow by doubling. Per-workload rows are in
`capacity.csv`.

**Peaks**, sampled per window (`run_windows.csv`):

- **Terminal batches** (from terminal start to the publication validation
  call): 397 MiB on crossover; 361 on exception-heavy; 588 on fill-heavy;
  440, 558 and 830 on momentum 1,260, 2,520 and 5,040.
- **Terminal phase to fold exit:** includes that validation call; 418, 382,
  766, and 559/794/1,114 MiB on the same workloads.
- **Pin:** has no terminal phase; it writes inside the loop.
- **Finalization** (`ledgr_run_finalize`), pin vs candidate: 449 vs 385
  (crossover), 376 vs 383 (exception-heavy), 541 vs 549 (fill-heavy), and
  471/599/733 vs 386/603/871 (momentum 1,260/2,520/5,040).
- **Full diagnostics read**, pin vs candidate: 2,310 vs 2,402 on
  fill-heavy (699,040 rows), and 1,720 vs 1,994 on momentum 5,040.
- **Point and history explanations:** below the diagnostics read on every
  workload (`results.csv`, G19).

## DuckDB leftovers (G20)

Every DuckDB driver and connection created in the parent process is
followed by a weak reference. The tracker records explicit
`dbDisconnect()` and `duckdb_shutdown()` calls, and checks DuckDB's own
validity before and after `gc()` (`duckdb_leftover.csv`). Both arms give
identical counts.

- **Connections:** every connection is explicitly disconnected. None is
  left open for a finalizer: 11 per run with its reads, 4 per sweep.
- **Drivers:**

  | case | created | explicitly shut down | collected earlier without shutdown | finalized by this check's `gc()` |
  | --- | ---: | ---: | ---: | ---: |
  | run with its reads | 21 | 10 | 4-7 | 3-6 |
  | sweep | 8 | 4 | 3 | 0 |

  So ledgr leaves about half its driver objects for garbage collection:
  their `rapi_shutdown` finalizer runs at a later `gc()`, during pulses or
  afterwards. This matches item 6's observation.
- **Validity:** none of these drivers is still a valid database when
  checked. In duckdb 2.0.1 `dbIsValid(driver)` is FALSE once its last
  connection is disconnected, before any shutdown.
- **Not covered:** the sweep daemons' own DuckDB objects.

## For the maintainer

1. **G1/G2 fail on momentum 500 x 1,260.** The candidate's preparation
   peak is 1.034x the pin's (one process) and 1.104x (two processes)
   against "at most the pin". It passes at 2,520 and 5,040 sessions. The
   earlier single-cell waiver is not generalized.
2. **G3 and G13 are not run.** The private H1 preparation cell and the H1
   read-side peak are outside this item.
3. **G7 is not measured.** These are the retained views on the r1-r6
   workload.
4. **G12 on H1 is about 0.126.** That is at or above 10% and so routed to
   you. It is unchanged from v0.2.2's 0.122, which you declined to build on
   on 2026-10-22.
5. **The observations have no criterion.** These are G5, G6, G8, G9 and
   G14-G20, including LDG-3210's store-wide validation peaks, which still
   set every run and process peak.
6. **The candidate is not today's `R/`.** The measured library is the
   `aeeb87d7` build; `R/` has changed in two files since (`b2949cae`).

## Files

- `gates.csv`: the gate table.
- `results.csv`: per-gate results.
- `run_workers.csv`, `run_windows.csv`, `capacity.csv`, `sweeps.csv`,
  `worker_origin.csv`, `tree_two_process.csv`, `duckdb_leftover.csv`,
  `cells.csv`: per-process and per-cell aggregates.
- `worker.R`, `driver.R`, `summarize.R`, `run.ps1`: the method.
- Raw samples and marks stay in the scratch work directory.
