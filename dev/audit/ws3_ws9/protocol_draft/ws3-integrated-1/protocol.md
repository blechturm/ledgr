# DRAFT · ws3-integrated-1: the retained v0.3.0 product against v0.2.2

**Draft, not registered.** It lives under `dev/audit/ws3_ws9/protocol_draft/`
until the maintainer accepts it; then the four files move unchanged to
`dev/bench/timing/protocols/ws3-integrated-1/`. No record exists. An existing
protocol is never edited after its first record, so nothing here is final
until that move.

Records, not a gate. The bounds of 1000 check validity only, as in
`cut57-snapshot`. Rule 16 applies to what the ratios show: a material miss is
explained and corrected or disposed by the maintainer before certification.

## Arms

Base: tag `v0.2.2`, commit `7539be45`. Candidate: the retained v0.3.0
commit, named when it exists. Launch with
`--candidate-overlay=dev/bench/v0_2_3_lean_tuning_profile/descriptors.R,dev/spikes/r_floor/fixture.R`
so both arms read the same fixture definitions.

Both arms run on the pinned DuckDB 2.0.0 library, put first through `R_LIBS`
for the window ([procedure](../../tools/install_duckdb_pin.R)). v0.2.2 has no
workaround for the DuckDB 2.0.1 fault of Cut 42, and the harness never
retries a failed slot. The record states the DuckDB version of both arms.
Qualification on the current DuckDB is a separate record and not this one.

Registered Windows host, High performance plan, affinity `0xFFFF`, release
debug off, eight alternating fresh-process pairs per cell.

## What is run

One rule on both arms: TTR SMA 5 and 10 on closes; enter on a fresh
fast-above-slow crossing, exit on the reverse, both only after a usable
previous pulse; one share; cash 1e7; zero costs; no risk step. Deterministic,
no random numbers, no run ID read by the strategy. This avoids every intended
difference since v0.2.2 that can change fills or equity (native indicator
windows, affordability, seeds, exact prices beyond eight decimals). The
v0.2.2 strategy body is `cut28-switch-1`'s, unchanged.

Inputs: the `r_floor` fixture family through `bench_descriptor()`, as the
Cut 28 record used. Each slot seals its own store in its work directory.

| Cell | What one slot does |
| --- | --- |
| `run_10x7200`, `run_1166x252`, `run_500x1260`, `run_20x23400` | Two durable books on one verified snapshot |
| `books_12x90_n100` | 100 durable books with distinct run IDs on one verified snapshot |
| `sweeps_12x90_n100` | 100 separate one-candidate sweeps |
| `grid_12x90_n100` | One sweep of 100 candidates |

The last three answer different questions and retain different evidence: a
durable book stores its full record; a sweep stores nothing. Their difference
is not "the cost of durability".

## Clocks

`cold`: from just before snapshot creation to the end of the first book's
result reads (creation, sealing, verified open, experiment, run, fills,
equity). `warm`: the later books on the same verified snapshot, each a new
experiment and a new run ID, through fills and equity. Fills and equity are
materialized inside both clocks; cash and holdings are columns of those two
tables. The harness records the cell's clock, `warm`. With `WS3_SIDECAR`
set, both clocks, the mean per later book, the peak working set of the
process and the store size go to one CSV row per slot.

For the grid cell `warm` equals `cold`: one sweep is one unit of work.

## Economic work

Checked before any clock counts. A book that was meant to trade and filled
nothing stops the slot. The work string is the fill count, the final equity
at 17 digits and a digest of the economic fill columns (`ts_utc`,
`instrument_id`, `side`, `qty`, `price`, `realized_pnl`); the harness requires
every row of a cell, on both arms, to report the same string. `event_seq`,
`action`, the recording pulse and the leg fee are left out, as in the Cut 28
record, because they may differ without a changed fill.

## Not in this protocol

Memory limits (H1 has its own observer), phase clocks and operation counts
(companion scripts), private data, walk-forward, reads beyond fills and
equity, and any cell on the current DuckDB.

## Status of the draft

Exercised once per build, untimed, outside the harness, on the current
baseline `4bbd890d` and on `v0.2.2`: see the readiness note beside this
folder. Not yet exercised: the harness itself (the host was on the Balanced
plan), the 100-book cells at full size on v0.2.2 under DuckDB 2.0.0, and the
large shapes.
