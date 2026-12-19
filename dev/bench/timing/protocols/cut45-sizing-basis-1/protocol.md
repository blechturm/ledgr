# Cut 45: the optional sizing basis (decision (12), LDG-3358)

Registered before the first timing slot. One end-to-end record of the bare
target verbs, whose shared sizing LDG-3355 split into a resolver and a
sizer, base against the final candidate. It satisfies the file-level
review obligation to record an end-to-end timing for work on the fold
path. It is reported, not gated: the sizing-basis synthesis adds no timing
gate (Section 4.4), no bound is set, and Cut 44's cell-specific bounds do
not apply to these cells. No speed claim is made from it. No basis cell is
timed: the base build has no production basis to compare with.

Run the shared timing runner from this protocol's committed tree on the
registered host: High performance plan, P-core affinity, debug off, the
same R, DuckDB and dependency library in both arms. The base arm is commit
`8f6b2a4e`, the cut's base (release/v0.2.3 on origin). The candidate arm is
the final candidate commit named in the window's session record. One
window, eight alternating fresh-process pairs per cell, 32 slots. No
window starts until the maintainer says the machine is free. No slot is
dropped or retried; every attempt is kept, and a second attempt under a
label needs the maintainer's disposition (the runner refuses otherwise).

## Cells

Each slot seals its own synthetic snapshot in its work directory, outside
the clock (`workloads.R`, `cut45_book()`): instruments `I001` to `I200`,
one bar per weekday from 2020-01-01 for 1,500 bars, prices made by
multiplication and division only. Opening cash 1,000,000, zero cost, seed
45, `n = 10`. Both arms run the same program.

| Cell | Sizing | Clock in `raw.csv` |
| --- | --- | --- |
| `run_rebalance_bars` | `ledgr_target_rebalance()` into the ten strongest 63-session returns, every pulse, remaining equity, leavers kept | `run`: the `ledgr_run()` call |
| `run_adjust_bars` | weighted `ledgr_target_adjust()`: 9 percent each on the ten strongest, held names outside the top twenty exited, other holdings kept, remaining equity, every pulse | `run` |

## Record

A record is valid when the shared checker accepts it (`check.R`) and no R
process outside the runner's own chain appears in any `raw.csv` row or
`host.csv` snapshot. The record reports, per cell, the base and candidate
medians and their ratio (candidate over base). A missing or invalid record
returns to the maintainer; no selected subset or waiver closes the
obligation. Any numerical performance gate beyond this needs the
maintainer's disposition and its own registered protocol before
measurement.

The shared `thresholds.csv` bounds are validity sentinels only.

## Inputs and private data

No private path, row or value enters `args`, `work` or a committed file;
the input is generated in each slot. Output exactness is not judged here:
the cut's witnesses carry it.

If a later review changes a file under `R/`, whether the record stands for
the changed product returns to the maintainer.
