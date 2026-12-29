# DRAFT · ws3-integrated-1: the retained v0.3.0 product against v0.2.2

**Draft, revision 2, not registered.** It lives under
`dev/audit/ws3_ws9/protocol_draft/` until the maintainer accepts it; then
the four files move unchanged to `dev/bench/timing/protocols/ws3-integrated-1/`.
No record exists. An existing protocol is never edited after its first
record, so nothing here is final until that move.

Records, not a gate. The bounds of 1000 check validity only, as in
`cut57-snapshot`. Rule 16 applies to what the ratios show: a material miss is
explained and corrected or disposed by the maintainer before certification.

## Arms

Base: tag `v0.2.2`, commit `7539be45`. Candidate: the retained v0.3.0
commit, named when it exists. **No candidate overlay.** The fixture and both
strategy bodies are in `workloads.R`, so both arms read one definition, the
two arms differ in their ledgr alone, and a window with one commit on both
arms is an A/A record that `check.R --aa` accepts.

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

Inputs: the `r_floor` fixture (simulated daily bars, seed 20260530, rounded
to eight decimals), copied into `workloads.R`. Each slot seals its own store
in its work directory.

A **unit** is one durable book or one sweep call.

| Cell | Clock | What the clock covers | Units in the clock |
| --- | --- | --- | ---: |
| `run_10x7200`, `run_1166x252`, `run_500x1260`, `run_20x23400` | `warm` | The second durable book on the verified snapshot | 1 |
| `book_12x90_cold` | `cold` | Snapshot creation, sealing, verified open and the first durable book | 1 |
| `books_12x90_n100` | `warm` | Books 2 to 100 on the verified snapshot, each with its own run ID | **99** |
| `sweeps_12x90_n100` | `warm` | Sweep calls 2 to 100, one candidate each | **99** |
| `grid_12x90_n100` | `first` | One sweep call of 100 candidates, after the verified open | 1 call, 100 candidates |

Per-book and per-sweep figures divide the 100-unit cells by 99, not 100.
The first unit of those slots is outside their clock.

The last three cells answer different questions and retain different
evidence: a durable book stores its full record; a sweep stores nothing.
Their difference is not "the cost of durability".

## Clocks

Four boundaries, `as.numeric(Sys.time())`: before snapshot creation; after
the verified open; after the first unit; after the last unit.

| Clock | From | To |
| --- | --- | --- |
| `cold` | Before snapshot creation | End of the first unit |
| `first` | After the verified open | End of the first unit |
| `warm` | End of the first unit | End of unit n |

A book's unit ends when its fills and equity are in R; cash and holdings are
columns of those tables. A sweep's unit ends when its result frame is in R.
The grid kind returns no `warm` clock: it has one unit.

The harness records the one clock its cell names. With `WS3_SIDECAR` set to
an existing directory, each slot also writes one row with all its clocks,
its unit counts, `warm` per unit, the process's peak working set and the
store size. The sidecar is an observation beside the record, not part of
what the checker validates.

## Economic work

Checked after the clocks and before the slot reports. Any failure stops the
slot, and the harness never retries.

- **Every durable book of the slot**, not a sample: fill count, final
  equity at 17 digits and a digest of six named fill columns (`ts_utc`,
  `instrument_id`, `side`, `qty`, `price`, `realized_pnl`) must be one
  value across all n books.
- **Every candidate of every sweep**: status `DONE`, one final equity, one
  positive trade count, and that final equity equal to a durable book run
  in the same slot after the clocks.
- A book that was meant to trade and filled nothing.
- A result that lacks a required column. Columns are named; none is
  skipped when absent.

The work string carries the unit count, the fill count or trade count, the
final equity and, for books, the digest. The harness requires every row of
a cell, on both arms, to report the same string. `event_seq`, `action`, the
recording pulse and the leg fee are left out of the digest, as in the Cut 28
record, because they may differ without a changed fill.

`fault=<i>` is an argument of the workloads for the positive control of
these checks: it adds 1 to the final equity read for book or sweep row i,
and the slot must stop. No cell of the matrix sets it.

## Not in this protocol

Memory limits (H1 has its own observer), phase clocks and operation counts
(companion scripts), private data, walk-forward, reads beyond fills and
equity, and any cell on the current DuckDB.

## Status of the draft

Exercised once per cell, untimed, outside the harness, on the release build
`4bbd890d` and on `v0.2.2`, both with the pinned DuckDB 2.0.0, with the
sidecar and with the positive controls: see the note beside this folder.
Not yet exercised: the harness itself.
