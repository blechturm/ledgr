# Codex task 3 report

2026-12-29. Evidence-only replacement for close-review finding 1.

Changed `insertion_order.R` to insert one A bar, 125,000 F bars, the second A
bar, 125,000 F bars and the last A bar. The filler total remains 250,000;
the 768 MB limit, two threads and peer setting false are unchanged. The
control scans only `snapshot_id = 'large' AND instrument_id IN ('A')`,
without `ORDER BY`, exactly 50 times. It records the row-group count and
out-of-order count and stops with an explicit error if the latter is zero.
All existing consumer comparisons and hand-value assertions remain; their
individual results and hand values now appear in the CSV output too.

Commands as run, sequentially, from the checkout root:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/insertion_order.R . 2.0.1
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/insertion_order.R . 2.0.0 --duckdb-lib=../ws3-ws9-env/lib-duckdb-2.0.0
```

Each command ran once and exited 0, with debug enabled by `runtime.R`.

| Observation | DuckDB 2.0.1 | DuckDB 2.0.0 |
| --- | --- | --- |
| Physical row groups | 7 | 7 |
| A-only scans out of insertion order | 35 of 50 | 42 of 50 |
| Cold-run equity, true versus false | Identical | Identical |
| Recovered state, true versus false | Identical | Identical |
| Pulse axis, true versus false | Identical | Identical |
| Snapshot root, true versus false | Identical | Identical |
| Complete staged-worker substrate, true versus false | Identical | Identical |
| Cash under both settings | 100, 89, 89 | 100, 89, 89 |
| Equity under both settings | 100, 100, 101 | 100, 100, 101 |

The recorded seven groups and control counts are the observations from
these runs, rather than the close review's five groups and 50 of 50. Both
counts satisfy the required positive sensitivity control. No consumer
difference was observed and the fixture was not adjusted after execution.
Workers were staged and taken in the parent process, as before; no worker
process was started. Other qualification jobs were active on the shared
machine; these elapsed times are observations, not a timing gate. Both R
processes printed startup locale warnings and completed successfully.

The records are [insertion_order_2.0.1.csv](insertion_order_2.0.1.csv) and
[insertion_order_2.0.0.csv](insertion_order_2.0.0.csv), with the same five
columns. Removed the obsolete `insertion_order.csv` without staging it.
Updated the insertion-order entry in `handoff.md`. This checkout's
`inventory.md` had no existing citation to that witness; added the fixture,
counts and both version records to its existing availability-marks row
(`R/derived-state.R:348`), retaining its CHECK disposition.

`load_all()` rewrote only the line endings of `R/cpp11.R` and
`src/cpp11.cpp`; restored both with `git checkout --` as instructed.
No final change is left under `R/`, `src/`, `tests/`, `man/`, `inst/` or
`NEWS.md`, and `DESCRIPTION` is unchanged. No commit, push or power-plan
change was made.
