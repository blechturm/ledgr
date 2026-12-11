# Cut 40: repeated and discarded per-pulse work removed (LDG-3336)

2026-12-11. Windows R 4.6.1 and DuckDB 2.0.1, debug off for every timing.
Baseline `3e570a11` (product `7cf432f9`), candidate `5811b926`. The protocol
is [cut40-removals-1](../../timing/protocols/cut40-removals-1/protocol.md),
registered at `7148505a` before the product edit.

Result: the timing keep rule passes on every cell. The short-window
sweep's peak working set rose by more than its A/A peak noise and returned
to the maintainer, who accepted it. Both windows were run twice, by the
maintainer's decision; the second pair is the record. Its comparison window
shared the host too; see [Shared host](#shared-host).

## What changed

- **Pulse columns by the run's own names.** The envelope reads the history
  substrate's and the projection's `pulse_index` with
  `execution$pulses_iso` and hands the same names to
  `ledgr_history_substrate_fold_reader()` through the defaulted internal
  `pulse_names` argument. Three calls of `ledgr_projection_pulse_names()`
  per run are gone; the function is unchanged. With debug on the envelope
  checks, before the first index read, that the names are that function's
  formatting of the run's pulses.
- **Accounting rows without `as.data.frame()`.** `ledgr_accounting_rows()`
  returns its ordered columns as a frame directly when `.n` is positive and
  every column is plain: atomic, of length `.n`, and without attributes or a
  POSIXct of class exactly `c("POSIXct", "POSIXt")` with no attribute but
  class and an optional tzone (`ledgr_accounting_plain_column()`). Every
  other input goes to `as.data.frame()` as before. With debug on the direct
  frame is compared with `as.data.frame()`'s by `identical()` on every
  call. Canonical path: `as.data.frame()`. Exit: the direct frame goes when
  no caller on the fold path builds one frame per posting.
- **Settlement installed only after a post that wrote events.** `p1_value()`
  calls `settle()` and advances `event_seq` only when the post advanced the
  sequence. `post_cash()` returns the state it was given on each of its
  three returns that leave the sequence unchanged.
- **Mark source times from numbers.** The valuation's `advance()` fills a
  numeric vector from the pulses' numeric times and classes it once.

Four files under `R/`, 47 lines added and 11 removed. Nothing under `src/`.
One module-property case in `tests/testthat/test-fold-accounting.R`.

## Exact outputs and identity

- Stored outputs by Cut 34's method, two fresh baseline runs (the installed
  `7cf432f9`, whose `R/` and `src/` are those of `3e570a11`) and the
  candidate in one work folder: the three runs compare 191 of 195 columns
  exactly and the two sweeps 32 of 34. The excluded columns are the named
  wall clocks, which also differ between the two baseline runs.
  `runs/config_json` is compared.
- `ledgr_feature_engine_version()` is `ecf366fe` on both builds. `census.R`'s
  replacement proof passes on the candidate with `census.csv` unchanged
  (323 reachable, 162 bound). No identity changes; precomputed feature
  objects stay valid.

## Debug checks and the module case

- The whole suite passes with debug on and with debug off: 631 tests, 8,222
  expectations each, none failed or skipped. With debug on the pulse-name
  check runs once per run and the accounting-row comparison on every direct
  frame.
- The full-history run, the short-window run and the short-window sweep
  each complete once with debug on.
- `tools/debug-comparison.R`, fresh debug-off and debug-on processes
  against the installed candidate: identical, 12 workloads and 57 outputs.
- The module case "accounting rows are as.data.frame() of their ordered
  columns for every kind of column" compares the function with
  `as.data.frame()` of the same ordered columns: plain columns of every
  stored type with double-stored, integer-stored and zone-less plain times;
  a named column (the frame takes its row names); a POSIXct subclass with
  its own `as.data.frame()` method (its conversion is kept); list and
  matrix columns (expanded); factor, AsIs and attributed columns; a short
  column that recycles to a larger `.n` and one that refuses (class and
  message compared); and zero rows.

## Timing

The record is the second pair of windows (`aa-rerun`, `gate-rerun`). Each
has 120 of 120 slots and passes the shared checker, and the same-build A/A
ran first. Timing keep rule: PASS on every cell. The frozen script exits 3
for the peak working set rise below. [Aggregates](aggregates.csv) are the
frozen script's own output for all four windows.

| Cell | Base (s) | Candidate (s) | Paired change (ms) | A/A noise (ms) | Saving | Pairs faster |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `run_sharadar_long` | 14.040 | 13.091 | -991.8 | 54.2 | 7.09% | 12/12 |
| `run_sharadar_short` | 8.503 | 8.371 | -96.7 | 18.4 | 1.14% | 10/12 |
| `sweep_sharadar_short` | 8.657 | 8.416 | -278.7 | 61.6 | 3.21% | 11/12 |
| `sweep_dense` | 2.272 | 2.219 | -45.0 | 17.4 | 2.03% | 10/12 |
| `run_dense` | 1.752 | 1.758 | -6.4 | 12.7 | 0.37% | 8/12 |

The keep rule asked for 5% on the full-history run, more than its noise,
and no slowdown beyond noise elsewhere.

### Two attempts and the maintainer's dispositions

Decision (6) allows no retry. The first pair of windows (`aa`, `gate`)
passed the keep rule and returned no memory rise, and shared the host. It
was reported to the maintainer with that, and on 2026-12-11 the maintainer
ordered both windows run again ("accepted, lets rerun the timing"). That
rerun is an exception to the no-retry rule by the maintainer's decision,
not a retry of a miss. The first records are kept and are not the record.

| Cell | First attempt: change (ms) | Saving | Pairs faster | A/A noise (ms) |
| --- | ---: | ---: | ---: | ---: |
| `run_sharadar_long` | -858.5 | 6.27% | 12/12 | 124.2 |
| `run_sharadar_short` | -83.8 | 1.01% | 11/12 | 30.9 |
| `sweep_sharadar_short` | -258.7 | 3.02% | 12/12 | 52.4 |
| `sweep_dense` | -35.1 | 1.60% | 11/12 | 11.6 |
| `run_dense` | +4.6 | -0.27% | 4/12 | 9.0 |

The rerun's comparison window shared the host again and its frozen script
returned the short-window sweep's peak working set. Both were reported to
the maintainer, who on 2026-12-11 accepted the memory rise ("yes I accept")
and chose the current rerun as the record with the sharing disclosed over a
third run of the comparison window ("Take the current rerun").

The probe before the cut showed 1,056.4 ms (7.71%) on the full-history run.
It carried a fifth change this cut dropped and a looser accounting gate,
and it was read against another build's A/A. The registered figure is the
result.

### Shared host

Foreign-R presence below combines `raw.csv`'s in-process snapshot and
`host.csv`'s pre-slot snapshot. CPU figures are deltas between successive
host snapshots for processes present and readable at both endpoints,
excluding the probing ancestor chain. A during row labelled slot s is taken
before s: except for the first row's setup interval, it covers the preceding
execution plus intervening work; the after row covers the final execution.
Slot numbers attached to CPU figures below are annotation labels, not
timed-call intervals. Around 210 processes per interval have unreadable CPU,
and processes missing at either endpoint are unmeasured. The shared checker
accepts these annotations. No process below was started by this work.

The record:

- **Same-build window (`aa-rerun`).** No other R process at any slot. The
  largest CPU use by another process between host snapshots has median 0.6 s
  and maximum 4.3 s; four annotations reach 3 s.
- **Comparison window (`gate-rerun`).** Eight other `Rscript.exe` processes,
  started between 14:45:56 and 14:52:48, were present at ten slots (49, 53,
  54, 63, 64 and 77 to 81): pair 9 of the full-history run, pairs 6 and 7 of
  the short-window run, pairs 5 and 8 of the dense sweep and pair 8 of the
  short-window sweep. The largest CPU use of any of them among an interval's
  five largest users is 0.7 s. `chrome.exe` was the largest other user with
  3 s or more in 31 annotations, up to 19.0 s (annotation 15), and
  `backgroundTaskHost.exe` used 15.1 and 11.7 s at annotations 114 and 115.
  In all, 34 pre-slot interval annotations record a maximum of at least 3 s:
  Chrome leads 31, `Snagit32.exe` one, and `backgroundTaskHost.exe` two; the
  median maximum is 1.5 s. These intervals span every pair. The base arm's
  medians are higher than in the same-build window (14.040 against 13.696 s
  on the full-history run).
- **Sensitivity, not a replacement record** (the protocol drops no pair):
  without the pairs that had another R process the changes are -969.9 ms
  (7.04%, 11 of 11 faster) on the full-history run, -96.7 ms on the
  short-window run, -45.0 ms on the dense sweep and -264.1 ms on the
  short-window sweep, whose peak rise is then 28.7 MiB. The Chrome load is
  not separable: it touches every pair. Every cell passes the timing keep
  rule with or without the marked pairs.

The first attempt, another Codex CLI session being active on the host:

- **Same-build window (`aa`).** Other R processes are annotated at slots 1
  to 3 (Rterm/ark, Positron open), 68 and 70 (pair 7), and 71 to 77 (pair
  8). Around pair 8, another `Rscript.exe` used up to 28.8 s of CPU between
  two host snapshots. Both arms of that pair's full-history run took about 1
  s longer than the other pairs (14.78 and 14.68 s).
- **Comparison window (`gate`).** In the first two pairs `codex.exe` used at
  most 2.2 s of CPU between host snapshots, and another `Rscript.exe` was
  present at seven slots (5, 7, 9, 12, 13, 16 and 20) without appearing
  among any interval's five largest CPU users.
- **Sensitivity:** without pair 8 the same-build noise is 142.0, 28.2, 51.9,
  8.6 and 8.6 ms (full-history run, short-window run, short-window sweep,
  dense sweep, dense run); without pairs 1 and 2 the comparison's changes
  are -869.8, -83.8, -273.1, -35.1 and +4.2 ms, and the full-history saving
  is 6.36%. These exclusions are not a subset free of other R processes:
  same-build pair 7 stays in.

Across the probe and the two registered comparison windows the
full-history run saves 7.71%, 6.27% and 7.09%, with every pair faster in
each.

## Peak working set

The frozen script exits 3: the short-window sweep's median paired rise,
23.9 MiB (1.9% of its peak), exceeds its A/A peak noise of 13.2 MiB. No
other cell rises beyond its noise, and the full-history run falls by 137.4
MiB (7.0%).

| Cell | Base (MiB) | Candidate (MiB) | Median paired change | Range over pairs | A/A peak noise |
| --- | ---: | ---: | ---: | ---: | ---: |
| `run_sharadar_long` | 1,954 | 1,817 | -137.4 | -157 to -78 | 6.1 |
| `run_sharadar_short` | 1,660 | 1,649 | -8.8 | -117 to +98 | 13.4 |
| `sweep_sharadar_short` | 1,255 | 1,266 | +23.9 | -7 to +114 | 13.2 |
| `sweep_dense` | 295 | 295 | -0.3 | -5 to +9 | 2.3 |
| `run_dense` | 409 | 408 | -2.8 | -21 to +8 | 10.4 |

- **The rise is in every comparison window.** The short-window sweep's
  median paired change is +14.6 MiB in the first attempt (recorded, not
  returned, against that window's A/A peak noise of 28.1), +18.2 in the
  probe and +23.9 in the record; 29 of the 36 pairs rise. The two
  same-build windows have medians of -0.7 and +2.2 MiB, with 13 of 24
  pairs rising.
- **One diagnostic, not a record.** Three fresh processes per build of the
  short-window sweep on the unpinned host, with R's heap statistics reset
  before the timed call (`cell_heap.R`): the reported maximum-used Ncell
  and Vcell sizes are 130.7 and 843.0 MiB on both builds in all six runs,
  summing to 973.7 MiB, and again in a repeat of the six whose output is
  `cell_heap40.log`. These are separate
  component maxima, not a measured maximum combined heap at one collection.
  The diagnostic's own collections change when later ones run, so its
  working set is not comparable with a slot's. The cause of the working-set
  rise is not established.
- **Maintainer disposition, 2026-12-11 ("yes I accept"):** the change is
  kept with the registered rise on the short-window sweep, reported beside
  the speedup and the full-history run's fall as decision (7) requires. No
  numerical memory rule follows, and no `gc()` call or other workaround
  was added.

The full-history run's peak falls by about what Cut 39's registered record
had it rise (117.4 MiB). The cause of neither movement is established.

## The full-history profile beside the baseline's

Three profiled runs per build at a 5 ms request (Windows samples about
every 15.6 ms); inclusive seconds per run. A decomposition, not a clock.

| Function | Baseline | Candidate |
| --- | ---: | ---: |
| `ledgr_run` | 13.64 | 12.52 |
| `ledgr_fold_envelope` | 7.02 | 6.08 |
| `p1_value` | 3.46 | 2.63 |
| `ledgr_accounting_rows` | 0.60 | 0.13 |
| `as.data.frame` | 0.56 | 0.05 |
| `settle` | 0.20 | 0.02 |
| `ledgr_projection_pulse_names` | 0.18 | 0.07 |
| `[<-.POSIXct` | 0.07 | 0.01 |
| `ledgr_marks_pulse` | 1.78 | 1.78 |
| `loop_publish` | 1.55 | 1.55 |

Each change's functions fell. Of the candidate's nine `as.data.frame`
samples, seven are under `ledgr_accounting_rows()` and two are elsewhere.
Accounting inputs outside the plain gate retain canonical conversion. The
mark source times show in the classed assignment and not in the inclusive
time of the per-pulse marks, which did not move in these samples.
`ledgr_accounting_plain_column()` has no sample.

## Final verification

- Whole suite, debug off and debug on: 631 tests, 8,222 expectations each,
  none failed or skipped. Both ran about 30% longer than Cut 39's
  (881 and 918 s against 681 and 679 s) on the unpinned Balanced host,
  which other sessions were using; they are not timing evidence.
- `R CMD build --no-build-vignettes` and `R CMD check --no-manual
  --no-build-vignettes` on `b780cd95` (the candidate plus the NEWS line):
  both exit 0. The tests step passes 8,222 expectations, none failed,
  warned or skipped. Status is 2 warnings, both the absence of built
  vignettes that follows from the build option.
- `tools/run-advisory-lint.R --fail-on-findings=true` on the working tree
  of `b780cd95`: 229 files, zero findings, blocking mode.
- Seven shapes over the touched lines: the change removes repeated
  conversion of a constant (the pulse names), a frame built from columns
  that are already a frame, and an installation of unchanged state. It
  adds one pass over the 31 fixed event columns per accounting call, which
  does not grow with bars, pulses or events, and no frame, accumulator,
  per-row loop or environment-held vector.

## Identity and handoff

- Identity impact: none. No contract text changes. One NEWS line.
- WS3 owns the affected point-in-time peer cells before certification;
  this record is not a peer or public speed claim.

## Remaining options

Not taken by this cut and listed for the maintainer: the decision axis
without `unique()`; building the history-read owner summaries on first use
(prepared before the loop by a stated design choice); moving the diagnostic
re-check at publication to debug; names on the valuation's per-pulse
vectors. The macro plan schedules a reading pass of the fold core after
this cut, as the last WS14 pass.

## Reproduction and data boundary

Scripts, logs and installed libraries are in the scratch folder
`C:/Users/maxth/ledgr-wt/quiet-shared/` (`run-window40.ps1`,
`run-window40-rerun.ps1`, `chain40.sh`, `chain40_final.sh`,
`removals_profile_compare.py`, `rerun40_evidence.py`, `cell_heap.R`,
`cell_heap40.log`). Private records stay
under `E:/ledgr-data/sharadar/experiments/WS14-cut40-removals/`; this
record holds aggregates only.

## Close review

Workstream 68's Type 1 close review at `09d86dc1` returned
PASS_AFTER_PATCHES ([close_review_68.md](../../../inst/design/ledgr_v0_2_3_spec_packet/close_review_68.md)):
three corrections to this record and the ticket, no product defect and no
Type 2 concern. All three are applied with the review's text.

- **F1 (medium).** The host account omitted first-attempt slots 68, 70 and
  9, and read each CPU annotation as the labelled slot's own interval; an
  annotation is taken before its slot and covers the preceding execution.
  [Shared host](#shared-host) now states what the annotations measure and
  what they cannot.
- **F2 (low).** The heap diagnostic reports separate maxima for cells and
  vectors, not one combined maximum at one collection.
- **F3 (low).** Two of the candidate's nine `as.data.frame` samples are
  outside `ledgr_accounting_rows()`.

The review recomputed all 20 aggregate rows from the raw pairs and
sidecars, reproduced the foreign-R slots and the sensitivity figures of the
record, re-ran the census proof, counted the profile stacks, ran the module
case with three scratch faults in the gate (each fails it in both debug
modes), and found the three maintainer dispositions accurately recorded.

Final head `8b7bcd87`: no file under `R/`, `src/`, `tests/` or `tools/`
differs from `5811b926`; blocking lint with `--source-commit`, 229 files and
zero findings. The package check built from 661f2d1d exits 0: the tests step
passes 8,222 expectations with none failed, and the two warnings are the
absence of built vignettes; later commits change only tickets.yml, which the
build ignores. The maintainer accepted the close on 2026-12-11.
