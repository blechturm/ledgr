# Task: worker-memory observer and memory-only driver (M3)

Authority: release updates 136 and 138 (2027-01-02). The timed grids ran
without memory sampling, so parent and worker memory is measured in its own
window, where no clock is read. You build the tool and test it on synthetic
inputs. You do not run any private input; the operator does that later.

Work in `<home>/ledgr-wt/prep-observer` (branch
`prep/worker-memory-observer`). If git refuses the folder, use
`git -c safe.directory=* -C <home>/ledgr-wt/prep-observer ...` and
carry on. Do not commit; I commit.

## Boundary

Open, list or search nothing in any path containing `ledgr-research` and
nothing under `E:/ledgr-data`. Do not load or list
`<home>/ledgr-wt/ws3-ws9-env/lib-research*`. The tool must never
write a command line, an argument, a path of the observed processes or any
file content into its records or its console: only process IDs, creation
times, parent links, role labels, counters and times.

## What is measured

Cells: the grid of 100 candidates on 1, 2 and 4 workers, on two inputs:
G1 (public synthetic, run by
`<home>/ledgr-wt/prep-observer/dev/audit/ws3_ws9/night/night_wiring_inputs.R booked-grid`
after `dev/audit/ws3_ws9/night/measure/grids.R init`; read line 11 of
`<home>/ledgr-wt/prep-observer/dev/audit/ws3_ws9/night/campaign.csv`
for the exact commands) and G3 (private, run by
`dev/audit/ws3_ws9/night/measure_private/grids.R schedule` with a three-row
book, line 3 of `dev/audit/ws3_ws9/night/repeat_window_b.csv`). In G3 one
command runs the three cells one after the other; each cell is a child R
process of that command, and its workers are that child's descendants.

Per cell the record must give:

1. The parent process's own peaks and each worker's own peaks: peak working
   set and peak private commit as the operating system keeps them per
   process (`PeakWorkingSetSize`, `PeakPagefileUsage`), read at every sample
   and kept from the last sample before the process ends.
2. The native peak of the whole process tree: launch the observed command
   inside a Windows job object and read the job's peak commit
   (`PeakJobMemoryUsed`) at the end. For the three-cell G3 command say
   plainly that this figure is for the whole command, not per cell.
3. Sampled sums over the processes alive at one instant: working set and
   private commit, for the parent alone, the workers alone and all together,
   with their maxima and the sample times of the maxima.
4. Overlap evidence (decision Q8 in
   `dev/audit/ws3_ws9/night/measurement_decisions.md`, lines 184 to 190):
   for every sample, which workers are alive and which are active (their
   CPU time rose since the previous sample). From that: the intervals and
   the share of the cell's samples in which two or more workers, and all
   workers, are active together; how many distinct workers were seen; the
   sampling cadence actually achieved and its largest gap. State the counter
   definitions in the record. Do not compare a working-set sum with a job
   commit peak as if they were one quantity; report the gap between the
   sampled commit sum's maximum and the job's peak commit and call it what
   it is.

A cell is identified by the cell parent's process ID and creation time. For
G3 the driver writes `<result file>.launch.csv` with the pid and creation
time of each cell's process; take the cell boundaries from process creation
and exit as you observe them, and let the aggregate step join by pid and
creation time when that file is given. Do not open any other file of a
result tree.

## What to build

A small tool, one language, no new package dependency (Python 3.13 with
ctypes is installed; PowerShell with P/Invoke is the alternative). Put it in
`<home>/ledgr-wt/prep-observer/dev/audit/ws3_ws9/night/observe/`:

- `run`: start one command in a job object, sample its tree about once a
  second (process listing must be cheap: a toolhelp snapshot or equivalent,
  not a WMI query), write the raw samples and a small header (counter
  definitions, cadence, observer version) into a new folder, pass the
  command's exit code through. The observed command's own console goes to
  files in a folder the caller names; the tool prints one fixed line.
- `check`: refuse a record, with a fixed reason label, when: the command's
  exit code is not zero; a cell has no samples; fewer distinct workers were
  seen than the cell declares; a process has no identity (pid and creation
  time); the job peak is missing; the largest sampling gap exceeds five
  seconds; a worker never showed activity. Prints `PASS` or `REFUSE <label>`.
- `aggregate`: one row per cell with the figures of 1 to 4 above in GiB and
  shares, and nothing else. This file is the only one an agent may read
  after a private run.
- Tests that use real processes: the G1 cells below, and planted defects
  that `check` must refuse (a record with a cell's samples removed; a worker
  removed; a gap of ten seconds; a nonzero exit). Show that each refusal
  fires.
- Two sheet rows in the format of
  `dev/audit/ws3_ws9/night/repeat_window_b.csv`, as a file
  `dev/audit/ws3_ws9/night/memory_window.csv`: `worker_memory_g1` (init,
  then the three cells at 100 candidates, each under `run`, then `check` and
  `aggregate`) and `worker_memory_g3` (the book command with
  `private-grid-book-second`, the `schedule` command under `run`, then
  `schedule-check`, `check` and `aggregate`). Placeholders as in that file
  (`<report>`, `<candidate-library>`, `<duckdb-2.0.0-lib>`, `<candidate>`,
  `<grid-descriptor>`). Leave the minute columns as `PENDING`; I price them.
- `README.md` there, at most 60 lines: what each counter means, what the
  record can and cannot show, how to run and read it.

## Real test you run (shared machine, synthetic only)

Candidate library `<home>/ledgr-wt/ws3-ws9-env/lib-ebc9cb24`,
DuckDB library `<home>/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0`,
commit `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`, Rscript
`C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe`, scratch
`E:/ledgr-tmp/worker-memory/dev-1` (new folders below it, on `E:` only).
Run G1 `init` once, then the 10-candidate grid on 1, 2 and 4 workers under
`run`, then `check` and `aggregate`. Then once the 100-candidate grid on 2
workers (about seven minutes). Report the aggregate rows.

Other sessions share this machine. Before each launch of R, wait while an
`Rscript.exe` that is not yours is running (look every 20 seconds, at most
20 minutes, then go ahead anyway and say so). Never stop a process that is
not yours. No power plan or affinity change. Stop your own run if free
memory falls below 8 GiB.

## The only reasons to stop

A step needs a forbidden path; free memory below 8 GiB. Anything else that
cannot be done as written: skip that part, say so, carry on. Built-in clocks
of the drivers run as always; no time from these runs is evidence.

## Final message

At most 25 lines: files written, the aggregate rows of the real test, each
planted defect with the label that refused it, what the tool cannot show,
and anything skipped.
