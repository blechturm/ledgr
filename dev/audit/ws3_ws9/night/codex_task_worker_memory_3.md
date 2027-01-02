# Follow-up 2: what the record must also carry, and one job per cell

The release coordinator compared the tool with the accepted obligation.
Three additions. Same worktree, boundary and rules as before. Do not commit.

## 1. Free memory, process and thread counts

The obligation records eight-worker feasibility "from the two- and
four-worker runs: free memory and margin, process and engine thread counts".

- `capture.py`: per poll, record the available physical memory
  (`GlobalMemoryStatusEx`, the figure the guard already reads) and, per
  process, its thread count (`PROCESSENTRY32W` already carries it). Add both
  to the header's definitions. Nothing else in `capture.py` changes.
- `report.py` aggregate, per cell: lowest available physical memory over the
  cell's samples (GiB); the largest number of live processes in the cell at
  one poll (parent and workers, and separately any other job members);
  the largest thread total of the parent, of the workers together, and the
  largest thread count of a single worker.
- README: engine (DuckDB) threads are a configured value of the run, not
  observed separately; the thread counts are operating-system threads per
  process. Say where the configured value is to be read (the drivers set
  the thread environment variables to 1 and the engine's thread setting is
  the one the run's own record names).
- Old records without these fields: `check` and `aggregate` must refuse
  them with a fixed label (`record_version`), not guess. Raise the header
  version.

## 2. Worker presence, measured over the workers' own span

Workers may start well after the cell parent (the parent prepares first).
Change the presence rule: a worker must be alive in at least half of the
samples between the first and the last sample in which any worker of the
cell is alive, and active in at least one. The share of the parent's life
is reported in the aggregate (first worker sighting in seconds from cell
creation) but is not a refusal.

## 3. One job per worker count for the private row

In `memory_window.csv`, `worker_memory_g3` now runs three observed jobs, one
per worker count, like the synthetic row, so that each cell has its own
native job peak:

- for W in 1, 2, 4: a book command
  `night_wiring_inputs.R private-grid-book-cell "<grid-descriptor>" "<report>/worker_memory_g3/w<W>" <W>`
  (I add that mode to the wiring file myself; do not edit
  `night_wiring_inputs.R` or anything under `measure_private/`), then
  `observe.py run "<report>/worker_memory_g3/raw<W>" "<report>/worker_memory_g3/console<W>" <W> -- <Rscript> dev/audit/ws3_ws9/night/measure_private/grids.R schedule "<candidate-library>" "<duckdb-2.0.0-lib>" <candidate> "<report>/worker_memory_g3/w<W>/regular.rds" "<report>/worker_memory_g3/w<W>/expected.csv" "<report>/worker_memory_g3/w<W>/results"`,
  then the same `schedule-check`, then `check` and `aggregate` with that
  cell's one launch file
  `"<report>/worker_memory_g3/w<W>/results/n100_w<W>_r2.rds.launch.csv"`
  and the output `"<report>/worker_memory_g3/aggregate<W>.csv"`.
- Order: all three book, run and schedule-check groups first, then the
  three check and aggregate pairs, as in the synthetic row.
- README: the job peak is now per cell on both rows. Keep the sentence that
  a job with several cells repeats one peak, for a caller who still does
  that.

## Tests

- Update the planted cases and add one: a record of the old version
  (refused `record_version`).
- Run `rehearse.py` once more (synthetic, 10 candidates on 1, 2 and 4
  workers) so that new-version records exist, and show the new aggregate
  columns for them.
- Before each launch of R, wait while an `Rscript.exe` that is not yours is
  running (look every 20 seconds, at most 10 minutes, then go ahead).

The only reasons to stop: a step needs a forbidden path; free memory below
8 GiB. Otherwise skip, say so, carry on. Final message, at most 15 lines.
