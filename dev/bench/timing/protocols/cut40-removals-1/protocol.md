# Cut 40: repeated and discarded per-pulse work removed (LDG-3336)

Run the shared timing runner from this protocol's committed tree on the
registered maintainer host: High performance plan, affinity 0xFFFF, debug
off, the same R, DuckDB and dependency library in both arms. The baseline is
`3e570a11` (product code `7cf432f9`, feature engine `ecf366fe`). Run the
same-build A/A on that commit before any product edit, then compare it with
the installed LDG-3336 candidate once. Each window is twelve alternating
fresh-process pairs per cell. No slot is dropped or retried.

## What is measured

The matrix, the workloads file and the lifecycle are those of
[cut36-feature-inputs-1](../cut36-feature-inputs-1/protocol.md), registered
again here so this cut's records stand on their own; `workloads.R` is a
byte-identical copy. Each slot loads the installed arm, opens its registered
store with `ledgr_snapshot_open(..., verify = TRUE)`, builds one experiment
with a 252-session return feature and the momentum strategy, and times one
call: a committed `ledgr_run()` (`n = 10`, seed 420) or a `ledgr_sweep()` of
three serial candidates (`n = 8, 10, 12`, one worker, seed 420). The clock
starts immediately before that call and stops when it returns. The verified
open, the experiment setup and the store copy are outside it.

| Cell | Store | Window | Call |
| --- | --- | --- | --- |
| `run_sharadar_long` | Sharadar, 5,481,906 bars | full history | run |
| `run_sharadar_short` | Sharadar | opening 2024-01-02 | run |
| `run_dense` | dense, 100 instruments by 756 sessions (seed 420) | all | run |
| `sweep_sharadar_short` | Sharadar | opening 2024-01-02 | sweep |
| `sweep_dense` | dense | all | sweep |

The Sharadar cells use month-start scheduling, the registered membership
universe, stale valuation of five sessions and zero cost. The full-history
run has 7,213 pulses of which 344 decide; the short-window cells have 672 of
which 33 decide. The dense cells are unscheduled, have no corporate-action
plan and are valued from complete closes: the settlement and mark-time
changes do not reach them, the pulse-name and accounting-row changes do.
They are regression cells.

## Inputs and private data

As in cut36-feature-inputs-1, with the same environment variable names:
`CUT36_INPUTS` names the local input registry and `CUT36_OBSERVATIONS` an
empty local folder per window, where each slot writes one sidecar with its
slot ID, cell, arm and the process peak working set read after the timed
call. No private path or record enters `args`, `work` or a committed file.

## Statistics and the keep rule

`dev/bench/v0_2_3_cut40_removals/check-pairs.R` calls the shared checker
and then computes, per cell, from a checker-valid record:

- A/A noise: the median absolute paired difference in ms, and in MiB of peak
  working set, of the same-build baseline record;
- change: the median paired difference in ms of the comparative record;
- saving: the median over pairs of `100 * (1 - candidate / base)`.

Keep the change only if `run_sharadar_long` saves at least 5% and its median
saving in ms exceeds its A/A noise, and no other cell's median change is a
slowdown larger than that cell's A/A noise. The full-history run is the main
cell because the work removed is paid on every pulse and every cash posting,
and that run has the most of both.

Peak working set is reported per cell as arm medians and paired change with
its spread. A median paired rise above the cell's A/A peak noise returns to
the maintainer, with the measured cost and the measured speedup together,
before the change is kept. No rise is approved in advance.

The window measures the verified candidate. If a later review changes a file
under `R/` or `src/`, whether this record stands for the changed product
returns to the maintainer before the close (cut decision 8).

A miss, a tie, a contradictory record or any output difference reverts the change and returns to the maintainer. No invalid,
dropped, late or retried pair is treated as green, and noise is never
widened after the fact. The shared ratio bounds are validity-only sentinels.
Correctness, output digests, debug runs and profiles use separate untimed
runs and contribute to no timing result.
