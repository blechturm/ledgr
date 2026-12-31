# Rehearsal of 2026-12-31: findings

REHEARSAL. Nothing below is campaign evidence. Stand-in candidate
`5bec69a3`, sheet `rehearsal/ws3-ws9-2026-12-31` at `c9672da45`, one launch
22:00:15 to 22:16:42, report `E:/ledgr-tmp/night-prep/rehearsal-2026-12-31/run-1`.
Probes after the hand-back ran in shared mode, one R process at a time,
and are not timing records. No runner file was changed.

## Short answers

1. The guard can stop a healthy row. Proven as a mechanism on a copy;
   that it caused the Schur stop is probable, not proven.
2. The guard's process listing occupies one processor for about 4.4 of
   every 5.4 seconds, almost all of it kernel time, inside the affinity
   mask of the timed work. It can reach timed figures. The size is not
   measured.
3. The four passed rows ran their full command sets. Their short times are
   real: the measured work is small, and in the reads row the guard's
   listing, not the work, set the duration.
4. Night 1 should not be authorized on the present runner. Its long
   harness rows would very likely be stopped the same way.
5. Three small corrections are proposed below. None is implemented.

## 1. The Schur stop

The row was stopped at 22:06:46 with `STOPPED: process memory unreadable`
(`night.R` line 253). Slot 15 of 32 had just ended; all 15 slots were
`ok`.

How the guard samples: it lists the row's main process and its
descendants, then reads each one's memory. The row stops if a reading
fails while the main process is alive.

Proof of the mechanism (`night/guard_probe.R`, part B, the guard's own
calls copied): a main R process starts a `ping` child. The probe lists
the tree as the guard does, ends the `ping`, then reads as the guard does.

| Observation | Result |
| --- | --- |
| Reading of the ended child | error class `no_such_process` |
| Readings unreadable | 1 of 3 |
| Main process alive | yes |
| Guard's stop condition | true |
| Same, with ended processes dropped first | unreadable 0 of 2, condition false |

So a child that ends between the listing and the reading stops the row,
although nothing is wrong.

Why this fits the Schur stop, and what stays open:

- The stop fell in the same second in which the slot-15 worker ended. The
  harness runs every slot as a fresh process and a short host probe
  between slots, so several processes end at each slot boundary.
- The label has only two sources: a failed reading, or an empty listing.
  An empty listing needs an error in the listing other than "process
  gone". No probe produced one.
- The chance per ending child is small, roughly the reading time (15 to
  40 ms, the coordinator's figure) against the 5.4-second sampling period,
  under 1%. The rehearsal had on the order of a hundred such endings
  (20 opening processes, two arm installs, 15 slots) and one stop. That is
  consistent.
- Not done: a reproduction under the real harness. At under 1% per ending
  it would need hours. The coordinator's shared-mode attempt (120 short
  children, 10 samples) found none, which the low rate also explains:
  children shorter than one listing rarely reach the reading at all.

## 2. The listing's cost

Measured in shared mode on this host (594 process ids, 376 readable),
`ps` 1.9.3:

| Step | Elapsed | Processor time |
| --- | --- | --- |
| Guard's listing, `ps_children(recursive = TRUE)`, three calls | 4.29 to 4.48 s | system 4.1 to 4.4 s, user 0.05 to 0.24 s |
| of which: parent id of every process | 4.5 s (12 ms each) | |
| of which: handles and creation times of every process | 0.01 s | |
| Listing restricted to processes created at or after the row's main process, three calls | 0.04 to 0.09 s | below 0.1 s |

The restricted listing returned the same processes as the guard's
listing in the probe (main process, `ping`, console host). A descendant
is never older than its ancestor, so the restriction loses nothing.

What follows:

- The guard samples about every 5.4 seconds, not every second.
- While any row runs, the runner uses about 80% of one logical
  processor, in the kernel, taking a process snapshot per process.
- Paired harness rows: both arms meet the same load, so a ratio is not
  pushed one way. The load is in phases (4.4 s on, 1 s off) against slots
  of 2 to 3 seconds, so it can add slot-to-slot noise. Process start and
  end in the timed process meet the snapshot work in the kernel.
- Rows that report absolute seconds (reads, walk-forward, full-run
  clocks, grid wall clocks) are exposed directly. Worker rows that use
  all processors lose most of one to the runner.
- The baseline A/A calibration of 2026-12-31 ran under its own driver,
  without this runner. Night rows under the present guard would be
  measured under a different load than that calibration.
- Not measured: the size of any of these effects. That would need an
  exclusive A/A with and without the guard. Removing the cause is
  cheaper than measuring it.

## 3. Did the passed rows do their full work?

Counts from the report folder. Every command exited 0.

| Row | Commands | Outputs | Wall | Time inside the drivers' own clocks |
| --- | --- | --- | --- | --- |
| verified_open_v2 | 2 (parent, check) | 20 opening results, 22 stores, check passed | 114 s | not summed |
| reads | 108: 6 builds, 1 inventory, 101 reads | 6 manifests with digest, 101 clock files in 25 families (16 of 5, 8 of 2, warm 5) | 469 s | 27.7 s over the 101 reads |
| walk_forward | 5 | 5 clock files, 5 digests | 70 s | about 5.4 s each |
| reconstruction_peak | 8 | 8 clock files | 49 s | 4.5 s in total |

The commands are byte-identical to the confirmed sheet rows, so the
workloads are the intended ones. The estimates (30, 20, 20 minutes) were
campaign allowances, never measurements; my earlier shared-mode trials
had already shown 5.2, 1.3 and 0.6 minutes.

Guard share of the wall time:

- A command cannot end before the first listing ends, so every command
  lasts at least 4.4 seconds; longer commands are rounded up to the next
  sample.
- reads: 108 commands at 4.3 seconds each. 107 of 108 ended within the
  first listing. The same commands without the guard took 2.9 seconds
  each in the shared-mode trial. About a third of the row (2.6 of 7.8
  minutes) is guard waiting. Only 6% is measured work; the rest is
  process start and package loading.
- reconstruction_peak: 6.1 seconds per command, likewise set by the
  listing.
- walk_forward: 14 seconds per command; up to one sample of rounding
  each, below 20%.
- verified_open_v2: two commands, at most about 10 of 114 seconds.

The peaks of `0.00 GiB`: the guard did see the R process (an empty
listing would have stopped the row). It read it once, at the start,
before R had loaded anything, and the command had ended before the next
sample. 99 of the 108 reads commands show `0.00`. For commands shorter
than about five seconds the guard's memory limit is therefore not
enforced in practice. No measurement is lost: the drivers record their
own peaks (reads: 176 to 388 MiB working set).

Not rehearsed to the end: the Schur row. From its 15 slots: 84 seconds
for the two installs, then 13.4 seconds per slot, so about 8.5 minutes
for the paired command. Its three following commands (check, own
observations, check) did not run and stay unpriced. A projection, not a
result.

## 4. Budget and night 1

- Night 1 booked total (289 to 302 minutes) stands. `verified_open_v2`
  took 1.9 of 8 minutes; the open question "20 opening processes where 14
  were priced" is settled downward. The Schur row stays unconfirmed.
- Night 2: the three synthetic script rows need about 10 minutes where
  70 are booked. I do not lower them yet. The allowances are shared with
  the private rows, whose real cost is unknown until the private
  rehearsal.
- Overhead between rows is negligible: 16 seconds in the whole run.
- Risk for night 1: its rows are long harness rows. The Cut 43 gate row
  alone has 160 slots in its protocol, each ending at least two processes. At the rate
  seen tonight a stop inside that row is very likely, and a stopped gate
  row returns to the maintainer with no retry. The present runner should
  not carry a binding night.
- Still unrehearsed under the runner: every harness row to its end, the
  private rows, the verified-opening comparison rows.

## 5. Proposed corrections (not implemented)

All three are in `night.R`. A and B belong together: with a cheap
listing the guard samples about five times as often, which without B
would raise the false-stop chance by the same factor.

| | Change | Size | Confirmed property touched | To reconfirm |
| --- | --- | --- | --- | --- |
| A | List only processes created at or after the row's main process, then follow parent ids among those (the probe's `cheap_list`) | about 10 lines in `guarded()` | "limits cover the whole step, including checker children": which processes count | one real-process check: a grandchild that allocates memory is seen and the memory limit still stops the row; same process set as the old listing |
| B | A failed reading of a process that is no longer running is dropped, not counted as unreadable | 2 lines | "unreadable memory stops the row": narrowed to processes still running; the main process stays covered | probe part B as the witness (listed child ends, no stop); a still-running unreadable process still stops, by reading |
| C | Refuse any argument outside the known set (`--plan`, `--report`, `--dry-run`, `--simulate`, `--now`, `--set`) before any probe | about 3 lines at the argument reader | argument handling | `night_selftest.R` (16 cases) plus one new case: unknown argument, nonzero exit, nothing probed |

Smaller alternative to A: keep the present listing but run it every
thirtieth second. One line. It leaves 4.4-second kernel bursts inside
timed rows and checks the memory limit only every 30 seconds. I
recommend A.

Not proposed, for the record: the runner exits 0 when a row is stopped
by the guard. The sheet already tells the operator to read `steps.csv`
on exit 0.

## 6. The two calls before the window

21:31:52 and 21:54:24, both meant as dry runs. My launcher (a scratch
file, not in the repository) handed `--dry-run,--now=...` to the runner
as one argument; `night.R` ignores an argument it does not know (item C)
and ran live. Its closed-hours rule refused both before the window: only
read-only probes, no row, no host setting changed. A dry run is
recognisable in `actions.csv` by the words "dry-run"; I did not check
that the first time. The launcher is not repaired; a night is launched
with the line from the sheet document.
