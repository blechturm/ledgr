# Cut 36: unread and repeated work in feature input preparation

Run the shared timing runner from this protocol's committed tree. There are
twelve alternating fresh-process pairs per cell on the registered maintainer
host. Run a same-build A/A on the baseline `4a4655cc` first, then compare
that baseline with the LDG-3332 candidate. The shared ratio bounds are
validity-only sentinels. `dev/bench/v0_2_3_cut36_feature_inputs/check-pairs.R`
calls the shared checker before computing the binding statistics.

## What is measured

The cells, workload and lifecycle are Cut 35's
([cut35-p1-valuation-1](../cut35-p1-valuation-1/protocol.md)), registered
again here so this cut's records stand on their own. Each slot loads the
installed arm, opens its registered store with
`ledgr_snapshot_open(..., verify = TRUE)`, builds one experiment with a
252-session return feature and the momentum strategy in `workloads.R`, and
times one call:

- `run`: one committed `ledgr_run()` (`n = 10`, seed 420);
- `sweep`: one `ledgr_sweep()` of three serial candidates (`n = 8, 10, 12`,
  one worker, seed 420).

The clock starts immediately before that call and stops when it returns.
The verified open, experiment setup and the store copy are outside it.
Feature and history preparation are inside it.

| Cell | Store | Window | Call |
| --- | --- | --- | --- |
| `run_sharadar_long` | Sharadar, 5,481,906 bars | full history, opening at the first pulse | run |
| `run_sharadar_short` | Sharadar | opening 2024-01-02 | run |
| `run_dense` | dense, 100 instruments by 756 sessions (seed 420) | all | run |
| `sweep_sharadar_short` | Sharadar | opening 2024-01-02 | sweep |
| `sweep_dense` | dense | all | sweep |

The Sharadar cells use month-start scheduling, the registered membership
universe, stale valuation of five sessions and zero cost. Both arms read the
same schema-128 stores.

## Inputs and private data

`CUT36_INPUTS` names a local CSV with columns
`schema,fixture,path,id,root,source,universe`, one row per store. `source` is
a public synthetic fixture name or an aggregate input digest, never a path or
a vendor row. A committed run uses a disposable per-slot copy of the store;
benchmark inputs are never a run sink. Keep this CSV local and private.
`CUT36_OBSERVATIONS` names an empty local folder per window; each slot writes
one sidecar there with its slot ID, cell, arm and the Windows
`ps::ps_memory_info()` `peak_wset` read after the timed call. No private path
or record enters `args`, `work` or a committed file.

Use the same R, DuckDB, host, affinity and dependency library in both arms,
with `LEDGR_INTERNAL_DEBUG=0`.

## Statistics and the keep rule

`check-pairs.R` computes, per cell, from a checker-valid record:

- A/A noise: the median absolute paired difference (candidate minus base, in
  ms) of the same-build baseline record;
- change: the median paired difference in ms of the comparative record;
- saving: the median over pairs of `100 * (1 - candidate / base)`.

Keep the change only if `run_sharadar_short` saves at least 5% and its median
saving in ms exceeds its A/A noise, and no other cell's median change is a
slowdown larger than that cell's A/A noise. The short window is the main
cell because preparation costs the same in every window (history starts at
the data start) and is the largest share there. Peak working set is
report-only: the maintainer accepted, on 2026-12-09, a rise that repeats the
probe's; a result outside that returns to the maintainer before the change
is kept. A miss, a tie, a contradictory record or any output or harness
difference reverts the change and returns to the maintainer. No invalid,
dropped, late or retried pair is treated as green, and noise is never
widened after the fact.
