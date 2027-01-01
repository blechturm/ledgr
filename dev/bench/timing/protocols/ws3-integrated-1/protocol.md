# DRAFT · ws3-integrated-1: the retained v0.3.0 product against v0.2.2

**Draft, revision 4, not registered.** It lives under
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
for the window ([procedure](../../../../audit/ws3_ws9/tools/install_duckdb_pin.R);
the link works here and in the registration folder). v0.2.2 has no
workaround for the DuckDB 2.0.1 fault of Cut 42, and the harness never
retries a failed slot. The record states the DuckDB version of both arms.
Qualification on the current DuckDB is a separate record and not this one.

Registered Windows host, High performance plan, affinity `0xFFFF`, release
debug off, eight alternating fresh-process pairs per cell. Effective DuckDB
2.0.0, TTR 0.24.4, DuckDB's default thread count under the registered
affinity, 16, and the five numeric-library thread variables set to 1 are
frozen and checked per slot; the sidecar records these and the effective
debug flag. Each slot writes one sidecar named by its harness slot number,
`slot_<n>.csv`, and refuses to overwrite one. See the run sheet for startup.

## What is run

One rule on both arms: TTR SMA 5 and 10 on closes; enter on a fresh
fast-above-slow crossing, exit on the reverse, both only after a usable
previous pulse; one share; cash 1e7; zero costs; no risk step. Deterministic,
no random numbers, no run ID read by the strategy. This avoids every intended
difference since v0.2.2 that can change fills or equity (native indicator
windows, affordability, seeds, exact prices beyond eight decimals). The
v0.2.2 strategy body is `cut28-switch-1`'s, unchanged.

Inputs: the `r_floor` fixture (simulated daily bars, seed 20260530, rounded
to eight decimals), copied into `workloads.R`. Both simulators are called
under Mersenne-Twister/Inversion/Rejection. Outside the clocks, a SHA-256
digest covers canonical generated bar values and the full sorted universe;
it joins the work string for comparison across arms and slots. Each slot
seals its own store in its work directory.

A **unit** is one durable book or one sweep call.

| Cell | Clock | What the clock covers | Units in the clock |
| --- | --- | --- | ---: |
| `run_10x7200`, `run_1166x252`, `run_500x1260`, `run_20x23400` | `warm` | The second durable book on the verified snapshot | 1 |
| `book_12x90_cold` | `cold` | Snapshot creation, sealing, verified open and the first durable book | 1 |
| `books_12x90_n100` | `warm` | Books 2 to 100 on the verified snapshot, each with its own run ID | **99** |
| `sweeps_12x90_n100` | `warm` | Sweep calls 2 to 100, one candidate each | **99** |
| `grid_12x90_n100` | `first` | One batch of 100 economically identical submissions, after the verified open | 1 call, 100 submitted rows |

Per-book and per-sweep figures divide the 100-unit cells by 99, not 100.
The first unit of those slots is outside their clock.

The last three cells answer different questions and retain different
evidence: a durable book stores its full record; a sweep stores nothing.
Their difference is not "the cost of durability".
The grid's returned parameter rows are checked against all 100 submissions;
this is not evidence that 100 candidates were executed. No general
parameter-search or per-evaluation performance claim follows from it.

## Clocks

Four boundaries, `as.numeric(Sys.time())`: before snapshot creation; after
the verified open; after the first unit; after the last unit.

| Clock | From | To |
| --- | --- | --- |
| `cold` | Before snapshot creation | End of the first unit |
| `first` | After the verified open | End of the first unit |
| `warm` | End of the first unit | End of unit n |

A book's unit includes experiment and indicator construction, product
preparation and store access, execution and publication, fills/equity reads,
and backtest close, including any checkpoint. Cash and aggregate position
value are equity columns. A sweep's unit includes experiment, indicators
and grid construction, sweep execution, and result-frame conversion.
The timed strategy adapters differ between versions in state access,
coercion and return construction; the ratio includes these API adapter
costs. First use may include lazy TTR loading. The grid kind returns no
`warm` clock: it has one unit.

"Cold" begins at snapshot creation in an already running R process,
after bar generation and input hashing. Process startup and initial ledgr
load, final snapshot close, sidecar collection and qualification checks
are outside every reported clock. Explicit snapshot creation, sealing,
closing its creation handle and verified reopening precede `first`/`warm`.

The harness records the one clock its cell names. `WS3_SIDECAR` must name
an existing directory; each slot also writes one row with all its clocks,
its unit counts, `warm` per unit, the process's peak working set and the
store size. The sidecar is an observation beside the record, not part of
what the checker validates.

## Economic work

Checked after the clocks and before the slot reports. Any failure stops the
slot, and the harness never retries.

- **Every durable book of the slot**, not a sample: fill count, final
  a lossless full-series economic digest and a digest of six named fill columns (`ts_utc`,
  `instrument_id`, `side`, `qty`, `price`, `realized_pnl`) must be one
  value across all n books. The complete expected equity pulse axis must
  match in order; equity, cash and positions_value are required and every
  pulse value must be finite. The ordered timestamp/equity/cash/positions_value
  series is hashed as serialized double vectors. Fill doubles are hashed
  as serialized numeric primitives, without decimal-string conversion.
- **Every submitted sweep row**: nonmissing status `DONE`, finite final
  equity and positive closed-trade count equal to the reference durable
  book run after the clocks. Every separate call returns exactly one row;
  the batch returns exactly its submitted parameter rows in order.
- A book that was meant to trade and filled nothing.
- A result that lacks a required column. Columns are named; none is
  skipped when absent.

The work string carries the unit count, the fill count or trade count, the
the input digest, the full economic series digest (including terminal
equity) and, for books, the fill digest. Sweeps carry their reference book's
series digest as well as explicit final equity. The harness requires every row of
a cell, on both arms, to report the same string. `event_seq`, `action`, the
recording pulse and the leg fee are left out of the digest, as in the Cut 28
record, because they may differ without a changed fill.

`fault=<i>` is an argument of the workloads for the positive control of
these checks: it adds 1 to the final equity read for book or sweep row i,
and the slot must stop. No cell of the matrix sets it.

## Not in this protocol

Memory limits (H1 has its own observer), phase clocks and operation counts
(companion scripts), private data, walk-forward, timed reads beyond fills
and equity, and any cell on the current DuckDB. Closed trades are read
only for the untimed sweep reference book's trade-count qualification.

## Status of the draft

Untimed qualification and planted-defect records are indexed
in [corrections_answer.md](../corrections_answer.md). The exercise builds
are `4bbd890d` and `7539be45`, both with pinned DuckDB 2.0.0.
The eventual retained build still needs qualification before a window.
Not yet exercised: the harness itself. No calibration record exists.
