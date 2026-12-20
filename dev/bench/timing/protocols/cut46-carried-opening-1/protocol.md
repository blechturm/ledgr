# Cut 46: a carried opening's positions equal its lots exactly (decision (7), LDG-3339)

Status: registered, not run. On 2026-12-20 the maintainer disposed of the
timing obligation ("yes, skip it"; cut 46 `timing_disposition` in the
v0.2.3 tickets file). No window was run and no record exists.

Registered before the first timing slot. The changed configuration check
runs when a run is built and when a stored run is reopened, so the
file-level review obligation for reader paths applies (cut review round 1,
F3). This is one end-to-end record of both, base against the final
candidate. It is reported, not gated: the cut sets no timing threshold, and
no speed claim is made from it.

Run the shared timing runner from this protocol's committed tree on the
registered host: High performance plan, P-core affinity, debug off, the
same R, DuckDB and dependency library in both arms. The base arm is commit
`85fbbd32`, the cut's base (release/v0.2.3 on origin). The candidate arm is
the final candidate commit named in the window's session record. One
window, eight alternating fresh-process pairs per cell, 32 slots. No
window starts until the maintainer says the machine is free. No slot is
dropped or retried; every attempt is kept, and a second attempt under a
label needs the maintainer's disposition (the runner refuses otherwise).

## Cells

Each slot seals its own synthetic snapshot in its work directory and builds
the experiment, both outside the clock (`workloads.R`, `cut46_book()`):
instruments `I001` to `I050`, one bar per weekday from 2020-01-01 for 500
bars, prices made by multiplication and division only. The opening is cash
1,000,000 and the carried opening of decision (5)(iii): three FIFO lots of
`I001`, 0.1, 0.2 and 0.3, each at 10, with the position 0.6000000000000001.
The strategy holds every pulse. Zero cost, seed 46, run ID `cut46`. Both
arms run the same program.

| Cell | Operation | Clock in `raw.csv` |
| --- | --- | --- |
| `carried_run` | the complete `ledgr_run()` call through its return; the returned handle is closed after the clock | `run` |
| `carried_reopen` | before the clock, the same run is created, checked `DONE` and its handle closed; the clock surrounds the complete `ledgr_run_open(snapshot, "cut46")` call through its return, with the existing snapshot handle; the reopened handle is closed after the clock | `reopen` |

## Record

A record is valid when the shared checker accepts it (`check.R`) and no R
process outside the runner's own chain appears in any `raw.csv` row or
`host.csv` snapshot. The record reports, per cell, the base and candidate
medians and their ratio (candidate over base). A missing or invalid record
returns to the maintainer; no selected subset or waiver closes the
obligation, except the maintainer's explicit disposition recorded in the
cut. Any numerical performance gate needs the maintainer's disposition and
its own registered protocol before measurement.

The shared `thresholds.csv` bounds are validity sentinels only.

## Inputs and private data

No private path, row or value enters `args`, `work` or a committed file;
the input is generated in each slot. Output exactness is not judged here:
the cut's witnesses carry it.

If a later review changes a file under `R/`, whether the record stands for
the changed product returns to the maintainer.
