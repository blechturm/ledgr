# M3 worker memory (Windows x64, Python 3.13, standard library)

Run from the checkout root with fresh outputs. See ../memory_window.csv.
OBS means dev/audit/ws3_ws9/night/observe/observe.py.

```
python -B OBS run RAW LOGS 2 -- Rscript.exe ...booked-grid arguments...
python -B OBS check RAW
python -B OBS aggregate OUT.csv RAW
```

For each G3 schedule, append its .rds.launch.csv to check and aggregate
after schedule-check. For a combined schedule append all in book order.
Only these sidecars are read from results. Only the aggregate may be shown
to agents after private runs. Protect raw data, sidecars and console logs.
Run creates RAW, starts suspended, assigns a kill-on-close job, resumes and
polls through job drain. Below 8 GiB available physical memory it aborts.
If interrupted after root creation but before job assignment, the caller's
process-tree kill ends the run.
The child's stdout/stderr go to LOGS. Run returns the command status.
Check and aggregate require version 2 counters or refuse with record_version.

header.json defines counters. Each samples.jsonl entry lists live job members
by PID, creation FILETIME (100 ns), parent PID, role, CPU and byte counters.
G1 uses the booked wrapper's Rscript child. G3 joins PID and Unix creation
seconds (within 10 microseconds for floating conversion). Cell samples span
first through last observed presence of that parent. Parallel cells require
exactly the declared number of distinct R descendants, serial cells zero.
An extra R helper under the cell parent causes refusal. Each worker must be
active once and alive in at least half the polls from first through last
sighting of any worker. first_worker_s is relative to cell creation.
worker_alive_share counts parent polls with any worker, without a threshold.
The serial parent is the worker and counts once in the union. Match worker_peaks
to raw entries. Active means CPU rose since the previous poll.

min_available_gib is the host minimum during parent polls. Process maxima
separate parent plus workers from other job members. Thread maxima count OS
threads per process and across live workers. DuckDB threads are configured,
not observed separately. Drivers set thread environment variables to 1.
Read the engine thread setting from the run's own record.

CSV memory is GiB. worker_peaks tuples give PID, FILETIME, peak working set
and peak private commit. Parent and worker native peaks use the last observed
PeakWorkingSetSize and PeakPagefileUsage. They can miss final allocations.
Group maxima sum WorkingSetSize (resident, shared pages may repeat) or
PrivateUsage (private commit) within one poll. Each _s peak time is the first
maximum in seconds from cell creation. Poll reads are slightly staggered.
Mean and largest gaps describe achieved cadence against a one-second target.
Shares use all cell samples. two means at least two active, all means every
observed worker active. Intervals merge adjacent positive (previous, current]
poll windows. Concurrent CPU increments cannot establish instant simultaneity,
phase coverage or activity between polls. Driver timing is not evidence.

## Under the night runner

The runner starts only the fixed Rscript with an existing script, so the
sheet calls `observe.R`, which creates a round's folders (`mkdir`) or starts
`observe.py` with the same arguments and passes its exit status through.
`make_round_sheet.R` builds the three-round sheet from the two one-launch
rows. `guard_kill_test.R` shows with the runner's own guard that a cell
stopped at the time limit leaves no process behind.

## Limits (independent review, 2027-01-02)

- Worker identity is by count, ancestry and presence, not by the pool's own
  process list. If a cell lost one worker and an unrelated R process of about
  the same lifetime ran under the same cell parent, that process would be
  counted as the worker and its figures reported as a worker's. A run of the
  grid starts exactly the declared workers and no other R process, so this
  needs both faults at once. The job peak and the sampled sums would still be
  right; the per-worker figures would not. The aggregate's count of other job
  members per cell shows any process that is neither parent nor worker.
- A process created but not yet assigned to the job when the tool is killed
  stays suspended; the caller ends it by killing the process tree.
- Presence does not prove overlap; the overlap shares are reported as such.

PeakJobMemoryUsed is native peak commit across the entire command including
supervisors. Both rows use one job per cell. A multi-cell job repeats one
peak for all its cells. The gap is job peak minus sampled cell commit peak. It mixes
scope and sampling effects and cannot establish capture adequacy.

With WS9_ENV_ROOT set to the folder that holds the two installed libraries:
`python -B dev/audit/ws3_ws9/night/observe/rehearse.py NEW_E_SCRATCH`
then `python -B dev/audit/ws3_ws9/night/observe/test_observe.py NEW_E_SCRATCH`.
