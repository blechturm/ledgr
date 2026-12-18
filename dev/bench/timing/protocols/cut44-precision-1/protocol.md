# Cut 44: exact prices and quantity steps (decision (15), LDG-3352)

Registered before the first timing slot. One paired record, base against
the final candidate, on run and sweep cells that size in whole units, and
one fractional cell reported apart. No speed claim is made from it.

Run the shared timing runner from this protocol's committed tree on the
registered host: High performance plan, affinity 0xFFFF, debug off, the
same R, DuckDB and dependency library in both arms. The base arm is commit
`717a258e`, the cut's base (product as on release/v0.2.3 `1ec67747`). The
candidate arm is the final candidate commit named in the gate window's
session record. Two windows, each eight alternating fresh-process pairs per
cell, 80 slots:

1. the A/A record: both arms the base commit;
2. the gate record: the base against the final candidate.

The bounds are frozen from the A/A record, by the rule below, and
committed before the gate window starts. No window starts until the
maintainer says the machine is free. No slot is dropped or retried. Every
attempt is kept; a second attempt under a label needs the maintainer's
disposition (the runner refuses otherwise).

## Cells

Each slot seals its own synthetic snapshot in its work directory, outside
the clock (`workloads.R`, `cut44_book()`): instruments `I001` to `I200`, one
bar per weekday from 2020-01-01, prices with long decimals made by
multiplication and division only. The base build rounds them to eight
decimals on import; the candidate stores them as given. Opening cash
1,000,000, zero cost, seed 44, `n = 10` (a sweep: `n` 8, 10, 12, serial).

| Cell | Sizing | Clock in `raw.csv` |
| --- | --- | --- |
| `run_rebalance_bars` | `ledgr_target_rebalance()` into the ten strongest 63-session returns, every pulse; 1,500 bars | `run`: the `ledgr_run()` call |
| `run_adjust_bars` | `ledgr_target_adjust()`: `add_value` 150 into the five strongest, exits of held names outside the top twenty, every pulse; 1,500 bars | `run` |
| `run_rebalance_sessions` | as `run_rebalance_bars` on declared sessions (weekends closed); 1,000 bars | `run` |
| `sweep_rebalance_bars` | as `run_rebalance_bars`, three candidates; 1,000 bars | `sweep`: the `ledgr_sweep()` call |
| `run_rebalance_fractional` | as `run_rebalance_bars`, with `quantity_step` 1e-4 and 1e-6 alternating on every other instrument where the build has the argument; the base sizes everything in whole units | `run` |

The first four cells size in whole units on both arms. The fractional cell
does different work on the two arms by construction: it is reported apart,
without a verdict and without a claim.

## Bounds and the gate

`dev/bench/v0_2_3_cut44_precision/timing/gates.R`:

- `freeze`: from a valid A/A record, for each whole-unit cell,
  `bound = 1 + max(0.03, 3 * |r_AA - 1|)` with `r_AA` the A/A ratio of
  medians. Written to `dev/bench/v0_2_3_cut44_precision/timing/bounds.csv`
  and committed before the gate window.
- `judge`: both records valid; the bounds file must be the rule's output
  for that A/A record; each whole-unit cell passes when the gate ratio of
  medians (candidate over base) is at most its bound. A value equal to its
  bound passes. The fractional cell is printed apart.
- `probe`: the rule on made-up cells: a ratio above its bound, a missing
  ratio and a foreign R process are caught.

A record is valid when the shared checker accepts it (`check.R`, `--aa` for
the A/A record) and no R process outside the runner's own chain appears in
any `raw.csv` row or `host.csv` snapshot (this cut's stricter host rule; the
shared checker only records such processes). A missed bound or an invalid
record returns to the maintainer with the record: no retry, widened bound,
selected subset or waiver.

The shared `thresholds.csv` bounds are validity sentinels only.

## Inputs and private data

No private path, row or value enters `args`, `work` or a committed file;
the input is generated in each slot. Output exactness is not judged here:
the cut's frozen records and controls carry it.

If a later review changes a file under `R/` or `src/`, whether a recorded
window stands for the changed product returns to the maintainer.
