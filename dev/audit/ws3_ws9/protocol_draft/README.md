# Draft timing protocol for campaign B: revision 4 qualification

Revision 4 follows the short-books first check: full ordered economic
series (timestamp, equity, cash, positions_value) must be present and
finite and are hashed losslessly into every work label. All eight cells
match exactly across the two installed builds in `exercise_r4_*`.
See [After the short-books first check](corrections_answer.md#after-the-short-books-first-check)
for the reproduction and updated qualification/defect evidence. Revision 3
records below are historical and do not witness the full-series check.

Revision 3 applies the independent protocol review's corrections. See
[corrections_answer.md](corrections_answer.md) for witnesses and planted
defects. The eight-cell exercises on installed `ws3-ws9-env/lib-4bbd890d`
and `ws3-ws9-env/lib-v0.2.2` use `ws3-ws9-env/lib-duckdb-2.0.0` first
(these libraries are outside this checkout, under `<home>/ledgr-wt/`).
Records are named `exercise_r3_*`; their seconds are exercise metadata,
not results. The shared harness and exercise driver are unchanged.
Clean records: [release](exercise_r3_4bbd890d_duckdb2.0.0.csv) and
[v0.2.2](exercise_r3_7539be45_duckdb2.0.0.csv), each with an accompanying
`_sidecar.csv`. [Full work-label comparison](exercise_r3_labels.csv).
Planted-defect records: [release](exercise_r3_fault_4bbd890d_duckdb2.0.0.csv)
and [v0.2.2](exercise_r3_fault_7539be45_duckdb2.0.0.csv).

The grid is **one batch of 100 economically identical submissions**.
Returned parameter rows are verified; execution count is not claimed.
Before every future window, exercise both arms' actual inputs and compare
every cell's complete work string, including the input digest, between
arms and with the calibration record wherever one exists. A difference
blocks the window. There is no calibration record for this draft yet.

The run sheet uses the approved three-cell A/A (48 slots), followed by the
eight-cell comparison (128 slots). The A/A noise margin is **OPEN, owed by
the maintainer**. Thresholds remain 1000; no ratio is judged by this sentinel.

## Revision 2 exercise (historical)

Role: preparation record, 2026-12-29. The four files under
[ws3-integrated-1/](ws3-integrated-1/protocol.md) are revision 2 of the
draft protocol for the matched v0.2.2 comparison, revised on the
maintainer's four findings ([dispositions](dispositions.md)). They are
**not registered**: nothing is under `dev/bench/timing/protocols/`, no record
exists, and the shared harness is untouched. How a sitting would be run is
in the [run sheet](aa_run_sheet.md).

## Exercise

Each cell was called once per build in a fresh process, the way the
harness's `measure.R` calls a workload ([driver](../tools/run_workloads.R)).
Installed builds, **pinned DuckDB 2.0.0 on both**, Balanced power plan,
shared host. **Not timing evidence**: no pairing, no host check, one call.
Results: [release](exercise_r2_4bbd890d_duckdb2.0.0.csv),
[v0.2.2](exercise_r2_7539be45_duckdb2.0.0.csv), with their sidecar rows
([release](exercise_r2_4bbd890d_duckdb2.0.0_sidecar.csv),
[v0.2.2](exercise_r2_7539be45_duckdb2.0.0_sidecar.csv)).

**Economic work: equal on both builds in all eight cells.**

| Cell | Work string, release `4bbd890d` and v0.2.2 `7539be45` alike |
| --- | --- |
| `run_10x7200` | 2 books; 7,971 fills; final equity 10012372.434941748; digest `b63656f4…` |
| `run_1166x252` | 2 books; 29,111 fills; 10958659.657597443; `9e45e0c2…` |
| `run_500x1260` | 2 books; 67,725 fills; 10728506.707646202; `9a6f67a1…` |
| `run_20x23400` | 2 books; 51,242 fills; 10564607.716622392; `0ef40806…` |
| `book_12x90_cold` | 2 books; 109 fills; 10000016.978217633; `144cd08d…` |
| `books_12x90_n100` | 100 books, every one verified; 109 fills; 10000016.978217633; `144cd08d…` |
| `sweeps_12x90_n100` | 100 sweeps of one candidate, every one equal to a durable book of the slot; 10000016.978217633; 51 trades |
| `grid_12x90_n100` | One sweep of 100 candidates, every one equal to the book; 10000016.978217633; 51 trades |

Three of the shapes (10 x 7,200, 500 x 1,260, 20 x 23,400) carry the same
fills and final equity as the outcomes recorded on the pin `7f65733f`
([parity port](../parity/README.md), section 6).

**Positive controls**, both builds
([release](exercise_r2_fault_4bbd890d_duckdb2.0.0.csv),
[v0.2.2](exercise_r2_fault_7539be45_duckdb2.0.0.csv)): with unit 50's final
equity raised by 1 after it is read,

| Cell | Result |
| --- | --- |
| `books_12x90_n100` | Stops: "book 50 differs from book 1" |
| `sweeps_12x90_n100`, `grid_12x90_n100` | Stop: "first row that fails qualification: 50" |

**Sidecar.** One row per slot on both builds. Its clocks equal the ones the
workload returned; `warm_units` reads 1 for the two-book cells, 99 for the
two 100-unit cells and none for the grid; the peak working set and store
size are taken at the end of the last clock, before the economic checks run.

## What the single call showed, for sizing only

Seconds inside the clock each cell records. One call, CPU-affinity unpinned, shared
host: current-baseline observations that decide nothing.

| Cell | Clock | Release | v0.2.2 |
| --- | --- | ---: | ---: |
| `run_10x7200` | warm, 1 book | 3.4 | 12.5 |
| `run_1166x252` | warm, 1 book | 2.5 | 12.5 |
| `run_500x1260` | warm, 1 book | 3.3 | 23.9 |
| `run_20x23400` | warm, 1 book | 11.2 | 45.4 |
| `book_12x90_cold` | cold | 1.6 | 1.5 |
| `books_12x90_n100` | warm, 99 books | 87.3 (0.88 per book) | 58.8 (0.59 per book) |
| `sweeps_12x90_n100` | warm, 99 sweeps | 31.6 | 33.0 |
| `grid_12x90_n100` | first, 1 sweep of 100 | 5.6 | 14.7 |

The direction agrees with the bench container and with the earlier
exercise: short durable books are slower on the release build, everything
else is faster or level. That is the open short-book question, and it
needs the paired record on the retained product.

Whole-slot seconds, for the window arithmetic in the run sheet: 197 on the
release build and 344 on v0.2.2 in this run, summed over the eight cells;
191 to 232 and 318 to 344 across the runs made.

## Not yet exercised

- The harness itself: the host was on the Balanced plan and the runner
  refuses to start. In particular `check.R --aa` on a self-against-self
  record of this protocol.

## Before it is registered

1. The maintainer accepts the corrected draft and names the A/A noise margin.
2. The four files move unchanged to `dev/bench/timing/protocols/ws3-integrated-1/`.
3. An A/A record on the retained build, then the comparison, in a timing window.

## Earlier exercise

The first draft's exercise files (`exercise_4bbd890d.csv`,
`exercise_7539be45.csv` and their `_duckdb2.0.0` versions) are kept. They
used the first draft's workloads, with the overlay. The work strings of the
seven cells that existed then are unchanged.
