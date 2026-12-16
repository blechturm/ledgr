# Cut 43: stored diagnostic trace (LDG-3340, LDG-3210)

Registered under Cut 43's decision (13) before any product edit. It measures
the gates of decision (9) and the records the cut reports beside them.

Run the shared timing runner from this protocol's committed tree on the
registered maintainer host: High performance plan, affinity 0xFFFF, debug
off, the same R, DuckDB and dependency library in both arms. The base arm is
the pinned base build, product `2fc398a0` (release/v0.2.3 `dfda8552`). Two
windows, each eight alternating fresh-process pairs per cell, 160 slots:

1. in LDG-3340, the base A/A (both arms the base), which is also the entry
   measurement. It supplies the screen and the noise below, and no
   denominator;
2. in LDG-3210, the base against the verified final candidate, with the base
   installed again in the same slots.

No window starts until the maintainer says the machine is free. No slot is
dropped or retried. A window with a failed slot, a foreign R process or an
invalid record returns to the maintainer and is not rerun without their word.

## Cells

| Cell | What one slot does | Clock in `raw.csv` |
| --- | --- | --- |
| `run_sharadar_long`, `run_sharadar_short`, `run_dense`, `sweep_sharadar_short`, `sweep_dense`, `run_sharadar_long_unscheduled` | The six cells of [cut41-reading-removals-2](../cut41-reading-removals-2/protocol.md), unchanged in input, experiment and call: one committed `ledgr_run()` (`n = 10`, seed 420) or one `ledgr_sweep()` of three serial candidates | `run` or `sweep`: the call |
| `read_full_unscheduled` | Opens a stored unscheduled full-history run and reads the whole diagnostic table four times | `first` |
| `read_history_unscheduled` | The same run: one instrument's history four times, then another instrument's once | `first` |
| `read_point_unscheduled` | The same run: one decision, then six more | `first` |
| `read_full_scheduled` | The registered month-start run, read as `read_full_unscheduled` | `first` |

The Sharadar cells use the registered membership universe, stale valuation of
five sessions and zero cost; the unscheduled run decides on each of its 7,213
pulses.

A read cell first makes its run: the slot copies the registered store and
starts one child R process with the slot's own library, which runs the
experiment under run id `cut43`, writes the frozen requests and exits. The
slot's process then meets the stored run cold. Old and new stored forms are
therefore produced separately, each by its own build; no build reads the
other's store.

## Endpoints

- **Cold snapshot opening** (`snapshot_open_s`): `ledgr_snapshot_open(...,
  verify = TRUE)` with the identity check. Reported, charged to no gate.
- **First read** (`first`): from the verified snapshot to the first read's
  return, that is `ledgr_run_open()` plus the first call. This is the first
  diagnostic read on an already verified snapshot, with the validation and
  preparation it needs. Its two parts are reported (`run_open_s`,
  `first_read_s`).
- **Later reads** (`later_s`): the median of the slot's later calls, each
  timed alone, with a frozen count: three for the full table and the
  history, six for a decision. `later_max_s` and `other_s` (the other
  instrument's history) are reported.
- **Validation** (`validation_s`): every call of the one validation entry,
  `ledgr_diagnostic_require_coverage(con, run_ids)`, is timed by a wrapper
  installed before the snapshot opens. The slot's value is its longest call
  up to the end of the invocation (cells one to six) or of the first read
  (read cells): the complete uncached validation, since a call that reuses a
  proof returns in milliseconds. The candidate keeps this entry's name and
  signature and does all of the validation's preparation inside it; a
  candidate that prepares outside it has no valid record under this
  protocol. `validation_calls` and `validation_total_s` are reported.
- **Validation peak** (`validation_peak_out_bytes`): the Windows process
  peak working set read when that longest call returns, in the read cell's
  fresh process, before any diagnostic row is built.
  `validation_peak_in_bytes` is the same reading at its entry. `peak_bytes`
  is the process peak at the end of the slot.

Summary, terminal build and write, and decode are outside the validation
clock. The phase sampler reports them from its own marks, each beside the
inclusive interval it is taken from:

- **Summary, exclusive:** the calls of the function that produces the
  summary row, less the validation calls nested in them.
- **Terminal build and write, exclusive:** from the entry of the row
  layout inside the fold (`ledgr_marks_part_counts()`, which only the
  publication's layout calls) to the return of the fold's commit
  (`DBI::dbCommit`): the layout, the expansion, the appends, the completion
  row and the commit, less the summary calls and the validation calls inside
  that interval, each once. Before this mark, publication checks for no
  pulses and layout assigns np, constructs p, and extracts and converts
  hd_has_recon[p] to nrec. This pulse-sized setup is excluded; the clock
  starts at ledgr_marks_part_counts(), not at loop_layout() entry. A fold
  with no layout mark or no commit has no such clock, and none is estimated.
- **After the commit:** from the commit's return to the fold's return, the
  equity record and the returned state, reported apart. The run's
  finalization outside the fold is the named step `ledgr_run_finalize`.
- **Decode, exclusive:** in the sampler's read mode, the decoder's calls
  during one cold full-table read, less the validation nested in them.

## Frozen requests

Chosen by rule from the run's own ledger, so no private value is committed.
`one` is the instrument with the most buy fills (ties: first by name);
`other` is the instrument in the middle of that order. A request's time is
the first pulse at or after the instrument's buy fill at a quarter point,
where it is held and therefore decided.

- History: `one` (first), `one` three times (later), `other` once.
- Decision: `one` at the middle (first); then `one` at three quarters
  (forward), `one` at one quarter (backward), the same again (repeated),
  `other` at the middle (another instrument), `other` at three quarters, and
  the first request again.

Each slot records the digest of its request file and the row counts it got.
The checker requires one digest and one set of row counts per cell across
both arms and both windows.

A cutoff inside a coalesced boundary cannot be asked through the public
readers: every ledger event of one boundary carries one timestamp, and the
explanation's cutoff is a timestamp
([entry record](../../../v0_2_3_cut43_diagnostic_records/README.md), finding
7). Requests at equal economic times are frozen as exact records in the
proof families, not timed here.

## Gates

`dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R` calls the shared
checker and then judges, from a checker-valid record of all ten cells and
all eight pairs:

| Gate | Cell | Statistic | Limit |
| --- | --- | --- | --- |
| Validation before commit | `run_sharadar_long_unscheduled` | candidate median of `validation_s` | 0.75 s |
| Validation on a first read | `read_full_unscheduled` | candidate median of `validation_s` | 0.75 s |
| Validation peak | `read_full_unscheduled`, `read_full_scheduled` | candidate median of `validation_peak_out_bytes` | 1,536 MiB |
| Later full table | `read_full_unscheduled` | candidate median of `later_s` over base median | 1.60 |
| Later history | `read_history_unscheduled` | the same | 1.05 |
| First full table, first history | those two cells | candidate median of `first` over base median | 1.05 |
| Later decision | `read_point_unscheduled` | candidate median of `later_s` | 1.00 s |
| First decision | `read_point_unscheduled` | candidate median of `first` | 2.00 s |

A value equal to its limit passes. A missed gate is reported as missed and
returns to the maintainer with the record: no retry, widened limit, selected
subset or waiver.

**The A/A screen.** A ratio gate is judged only if the same cell's ratio in
the base A/A lies within half the gate's margin of one: 0.975 to 1.025 for
the 1.05 gates, 0.70 to 1.30 for the 1.60 gate. Otherwise the window returns
to the maintainer as too noisy to judge.

**Host.** Any R process outside the runner's own chain, in any `raw.csv` row
or `host.csv` snapshot of either window, returns the window. A slot without
its snapshot refuses the record. Nothing is filtered. A process that starts
and exits between two samples is not seen, so the host must be kept free of
other R work for the whole window, and the record cannot prove that it was.

Before any gate is read, every slot must have measured what its cell
measures: a slot that keeps a trace (every cell but the two sweeps) reports
at least one validation call, a positive validation time and positive peaks,
and a read slot positive read clocks. A missing, zero or negative measure
refuses the record.

`gates.R --probe` runs the decision logic on made-up records that violate
each gate, the screen and the host rule in turn, and on records with a
missing snapshot, a missing slot, a missing validation time, other requests,
other row counts, and a negative, zero or absent measure. They are checker
probes, not a timing window.

## Recorded, not gated

- The six invocation cells: arm medians, the paired change, the A/A noise
  (`median(abs(d_i))` of the cell's base A/A) and whether the cell is slower
  beyond it; the process peak per arm; the validation clock on each.
- Whether the validation sets the unscheduled run's process peak and by how
  much: `validation_peak_out_bytes - validation_peak_in_bytes` in
  `run_sharadar_long_unscheduled`.
- The phase sampler, `timing/marks.R`: per arm and schedule, one separate
  untimed run and one cold full-table read of the run it stored, with a time
  and memory mark at the entry and exit of the named internal steps and of
  every query on the validation path. It reports where the peak arises,
  each step's seconds, the R heap maximum and the three exclusive clocks
  above. A steps file gives each build's function for each role:
  `timing/steps_base.txt` for the base, `timing/steps_ldg3341.txt` for the
  build after LDG-3341; LDG-3210 adds the final candidate's before its
  window. `marks.R --probe` checks the clock arithmetic on made-up marks.
- The made-up scale shapes, `timing/shapes.R`, one fresh process to run and
  one to read, per arm: 100 instruments traded on every one of 15,000 and
  20,000 pulses (1.5 and 2 million fills), and 200 instruments over 5,000
  pulses with about 190 held nonmembers decided on every pulse. Each reports
  stored rows by table and kind, store bytes, the validation's seconds and
  the process peak at its entry and exit, against the same 1,536 MiB figure.
- Stored rows by table and kind and persistent bytes of the two real runs,
  taken from the read cells' stores by the same counts.

## Inputs and private data

`CUT43_INPUTS` names the local input registry of cut36-feature-inputs-1 (one
row per store schema and fixture: path, snapshot id, root, universe, source
label) and `CUT43_OBSERVATIONS` an empty local folder per window, where each
slot writes one sidecar of measure and value. A candidate with another store
schema needs its own registry rows for the same sealed snapshots. No private
path, row or value enters `args`, `work` or a committed file.

Output exactness is not judged here. The frozen records of the proof
families and the two private runs, compared outside any timed slot, carry
it; no wall-clock field is part of them. The shared ratio bounds in
`thresholds.csv` are validity sentinels only.

If a later review changes a file under `R/` or `src/`, whether a recorded
window stands for the changed product returns to the maintainer.
