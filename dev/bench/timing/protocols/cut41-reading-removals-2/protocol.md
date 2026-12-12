# Cut 41: the reading pass's plain removals (LDG-3337), successor protocol

This protocol succeeds
[cut41-reading-removals-1](../cut41-reading-removals-1/protocol.md) under
Cut 42's decision (9), which the maintainer accepted on 2026-12-12 as an
amendment to Cut 41. Five gate windows under protocol 1 each lost a slot of
the unscheduled cell to a DuckDB 2.0.1 storage fault and were set aside with
no timing read. Both arms now carry Cut 42's stopgap for that fault. Only the
two measured commits and this paragraph differ from protocol 1: the matrix,
the workloads, the thresholds, the clock endpoints, the statistics, the keep
rule and the host rules are the same. Protocol 1 and its records stay as they
are and are not used for this comparison.

Run the shared timing runner from this protocol's committed tree on the
registered maintainer host: High performance plan, affinity 0xFFFF, debug
off, the same R, DuckDB and dependency library in both arms. The baseline is
B, `0b2525b1`: `fb4b2113` (product code `5811b926`, feature engine
`ecf366fe`) plus the stopgap's product commit. The candidate is C,
`131f0c71`: the LDG-3337 candidate `81dee06b` plus the same change and one
formatting correction to a line of that candidate (braces in
`ledgr_cash_reconciles()`, for the blocking lint). B to C changes only
product files LDG-3337 changed. Run the same-build A/A
on B after the maintainer has accepted Cut 42's close, then compare B with C
once. Each window is twelve alternating fresh-process pairs per cell, 144
slots. No slot is dropped or retried, and the permissions recorded for
windows lost under protocol 1 do not apply: an invalid or failed record
returns to the maintainer. On a miss the product is restored to B, which
keeps the stopgap.

## What is measured

Five cells are those of [cut40-removals-1](../cut40-removals-1/protocol.md)
with the same lifecycle, registered again here so this cut's records stand on
their own. `workloads.R` is that protocol's file with one addition: the cell
argument `schedule=none`, accepted only for the full-history Sharadar run,
builds the experiment with `schedule = NULL` and adds `:unscheduled` to the
work descriptor. The five earlier cells pass no such argument and take the
same code as before.

Each slot loads the installed arm, opens its registered store with
`ledgr_snapshot_open(..., verify = TRUE)`, builds one experiment with a
252-session return feature and the momentum strategy, and times one call: a
committed `ledgr_run()` (`n = 10`, seed 420) or a `ledgr_sweep()` of three
serial candidates (`n = 8, 10, 12`, one worker, seed 420). The clock starts
immediately before that call and stops when it returns. The verified open,
the experiment setup and the store copy are outside it.

| Cell | Store | Window | Schedule | Call |
| --- | --- | --- | --- | --- |
| `run_sharadar_long` | Sharadar, 5,481,906 bars | full history | month start | run |
| `run_sharadar_short` | Sharadar | opening 2024-01-02 | month start | run |
| `run_dense` | dense, 100 instruments by 756 sessions (seed 420) | all | none | run |
| `sweep_sharadar_short` | Sharadar | opening 2024-01-02 | month start | sweep |
| `sweep_dense` | dense | all | none | sweep |
| `run_sharadar_long_unscheduled` | Sharadar | full history | none | run |

The Sharadar cells use the registered membership universe, stale valuation
of five sessions and zero cost. The scheduled full-history run has 7,213
pulses of which 344 decide. The sixth cell decides on every one of the 7,213
pulses and takes about 41 s per call on the baseline; it is the main cell,
because most of the work this cut removes is done on a pulse that decides.

## Inputs and private data

As in cut36-feature-inputs-1, with the same environment variable names:
`CUT36_INPUTS` names the local input registry and `CUT36_OBSERVATIONS` an
empty local folder per window, where each slot writes one sidecar with its
slot ID, cell, arm and the process peak working set read after the timed
call. No private path or record enters `args`, `work` or a committed file.

## Statistics and the keep rule

`dev/bench/v0_2_3_cut41_reading_removals/check-pairs.R`, as changed with
this protocol to locate it, calls the shared
checker and then computes, per cell, from a checker-valid record of all six
cells and all twelve pairs:

- `d_i`: the paired difference `1000 * (candidate - base)` in ms;
- A/A noise `N`: `median(abs(d_i))` of the same cell's baseline A/A record,
  in ms, and the same statistic in MiB of peak working set. It is not the
  MAD about the paired median and not a percentage or ratio.

Keep the batch only if `median(d_i) <= N` in every cell and, for
`run_sharadar_long_unscheduled`, `-median(d_i) > N` and at least 7 of its 12
pairs have `d_i < 0`. A saving equal to the noise fails; a regression cell's
slowdown equal to its noise passes. There is no 5% threshold.

Peak working set is reported per cell as arm medians and paired change with
its spread. A median paired rise above the cell's A/A peak noise returns to
the maintainer, with the measured cost and the measured saving together,
before the batch is kept. No rise is approved in advance.

Host. The script reads `foreign_r` in every `raw.csv` row and every
`host.csv` snapshot of both windows. Any R process outside the runner's own
chain returns the window to the maintainer; a slot without its snapshot
refuses the record. Nothing is filtered. The snapshots are taken before each
slot and in each slot's own process: a process that starts and exits
entirely between two samples is not seen, so the host must be kept free of
other R work for the whole window, and the record cannot prove that it was.

`check-pairs.R --probe` runs the decision logic on synthetic records that
separately violate a regression bound, the main saving bound, the seven-pair
count, the peak-memory rule and the foreign-R rule, and on one with a missing
snapshot. They are checker probes, not product tests or a timing window.

The window measures the verified candidate. If a later review changes a file
under `R/` or `src/`, whether this record stands for the changed product
returns to the maintainer before the close (cut decision 9).

A failed bound or count, an invalid or contradictory record or any output
difference reverts the entire batch and returns to the maintainer. No retry,
no widened noise and no retained subset. The shared ratio bounds are
validity-only sentinels. Correctness, output digests, debug runs and profiles
use separate untimed runs and contribute to no timing result.
