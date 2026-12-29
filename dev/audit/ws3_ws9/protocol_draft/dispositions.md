# Matched v0.2.2 protocol: dispositions of the maintainer's four findings

Role: disposition record, 2026-12-29, for the maintainer's decision 3
("revise before registration"). The revised draft is
[ws3-integrated-1](ws3-integrated-1/protocol.md), revision 2. It is still a
draft: not registered, no record, no definitive timing. The executed
verification is in the [exercise note](README.md).

| Finding | What was wrong | What changed | Executed |
| --- | --- | --- | --- |
| 3.1 Every durable book verified | The slot compared the first book with the last and trusted the 98 between | Every book of the slot is kept and its fill count, final equity and fill digest must be one value. The check runs after the clocks | 100 books equal on both builds. Positive control: with book 50's final equity raised by 1 the slot stops, "book 50 differs from book 1" |
| 3.2 Cold and warm clocks, matrix and sidecar reconciled; sidecar exercised | Every cell recorded `warm`; the campaign also named a cold cell; the grid cell's "warm" silently included snapshot creation; the sidecar had never run | Three clocks with stated boundaries (`cold`, `first`, `warm`). The matrix names one per cell: a new `book_12x90_cold` cell on `cold`, the grid cell on `first`, which starts after the verified open. The sidecar writes every clock, unit counts and the per-unit figure, with peak working set and store size taken at the end of the last clock | Sidecar rows written for all eight cells on both builds; they equal the clocks the workload returned |
| 3.3 Economic equivalence strengthened | Fill columns were taken with `intersect()`, so a missing column was skipped silently. A sweep was qualified by its first row's equity and a count | Required columns are named and a missing one stops the slot. Every candidate of every sweep must be `DONE`, share one final equity and one positive trade count, and that equity must equal a durable book run in the same slot after the clocks | Both builds: 100 candidates, one equity, equal to the book. Positive control: one candidate's equity raised by 1 stops the slot |
| 3.4 N100 denominator and clock boundaries stated | "100 books" and "100 sweeps" were timed over 99: the first unit is outside `warm` | The protocol states 99 units for both cells and that per-unit figures divide by 99. The grid cell is one call of 100 candidates. Boundaries are in a table | The sidecar's `warm_units` reads 99, 99 and, for the grid, none |

Also changed, found while preparing the A/A run:

| Change | Why |
| --- | --- |
| No candidate overlay; the fixture and the current strategy body are in `workloads.R` | The harness and its checker treat any record with an overlay as a gate, never as an A/A. With the overlay a valid self-against-self calibration was impossible |

Nothing in this revision changes a benchmark contract, a materiality rule or
a release obligation. The rule under test, the inputs, the arms, the pinned
DuckDB and the bounds are as before. Work strings are unchanged for the
seven cells that existed, so the earlier exercise still compares.
