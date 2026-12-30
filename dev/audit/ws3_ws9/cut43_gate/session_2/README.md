# Second Cut 43 gate session on the joint Cut 64 candidate

Role: timing record, WS3/WS9, 2026-12-30, 10:25 to 11:54 local time. The
session the maintainer authorized in his second message of 2026-12-30
(record: `dev/release/v0.3.0/maintainer_decisions_2026-12-30.md` on
`plan/release-v0.3.0`, commit `e4799e3e8`): one preliminary two-arm exercise,
then one complete window. Both ran once. Nothing was retried.

## Result

- **The record is valid.** The shared checker passed all ten cells. Both
  arms carry one work label per cell, equal to the A/A record's. The host
  rule is clear in this window and in the A/A window.
- **The gate script's verdict is a miss, as expected.** It printed PASS on
  eight rows and **MISS on later history (1.174 against 1.05) and on first
  history (1.130 against 1.05)**, printed `CUT43_GATE_MISS` and exited 1.
  Those two verdicts stand as printed. Nothing here relabels them.
- All four A/A ratios are inside their screens.

### Maintainer disposition of 2026-12-30, kept apart from the script

The maintainer set one-time acceptance ceilings for candidate `1c07054f8`
only (plan commit `e4799e3e8`), with the protocol, the gate script and the
1.05 limits unchanged:

| Gate, as the maintainer numbered it | Script verdict | Measured ratio | Acceptance ceiling | Against the ceiling |
| --- | --- | ---: | ---: | --- |
| Gate 5, later history | MISS (limit 1.05) | 1.1737 | 1.24 | inside |
| Gate 7, first history | MISS (limit 1.05) | 1.1303 | 1.16 | inside |

No other gate missed, no screen failed, no attempt was invalid. Acceptance
of Cut 64 is the maintainer's; this record does not close the cut.

## How it was run

- Protocol `cut43-diagnostic-records-1`, as registered: ten cells, eight
  alternating fresh-process pairs each, 160 slots, through the shared runner
  from a clean detached checkout at the candidate commit.
- Base `a4813f3826ec36591aa4c90080b26240b98c0907`; candidate
  `1c07054f87229dcc99bc8fdce5f94f2b55b6da3a` (`candidate/v0.3.0-cut64`).
- Inputs: the corrected local registry the maintainer authorized (one cell
  differs from the original; see `../label_defect.md`). The original
  registry and the first window's record are untouched.
- Host: High performance plan and P-core affinity `0xFFFF` during each
  stage, set by the driver. Balanced was found before each stage and
  restored after it; a separate check after the window confirmed Balanced
  and no running container. Debug off. DuckDB 2.0.1.
- Before each stage: no R, Quarto or editor-kernel process and no container.
  No slot of either stage saw a foreign R process.

| Stage | Driver start | Plan restored | Runner exit | Slots | Shared checker |
| --- | --- | --- | ---: | ---: | --- |
| Preliminary exercise | 10:25:18 | 10:42:23 | 0 | 32 of 32 ok | CHECK PASS (cell subset), exit 0 |
| Gate window | 10:42:49 | 11:53:54 | 0 | 160 of 160 ok | CHECK PASS, exit 0 |

The runner's own clock for the window: 10:44:01 to 11:53:49, after 71 s of
installing both arms.

## Preliminary exercise

Two Sharadar cells with all eight pairs, both arms, through the runner and
the checker; no gate is read from it.

| Cell | Base | Candidate | Ratio | Checker |
| --- | ---: | ---: | ---: | --- |
| `run_sharadar_short` | 7.489 s | 7.483 s | 0.999 | PASS |
| `read_point_unscheduled` (first) | 1.411 s | 1.610 s | 1.141 | PASS |

The checker's bound on a cell is a sanity bound of 1000, so its PASS says
the record is whole and the work equal, not that a gate is met. Labels:
`LABELS_EQUAL 2 of 2 cells`.

## Gate window: the script's output

Medians of eight slots per arm. Verdicts as printed by `gates.R`.

| Gate | Cell | Base | Candidate | Value | Limit | A/A ratio | Script |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| Validation before commit | `run_sharadar_long_unscheduled` | 0.346 s | 0.393 s | 0.393 s | 0.75 s | | PASS |
| Validation on a first read | `read_full_unscheduled` | 0.398 s | 0.405 s | 0.405 s | 0.75 s | | PASS |
| Validation peak, unscheduled run | `read_full_unscheduled` | 1,185 MiB | 1,189 MiB | 1,189 MiB | 1,536 MiB | | PASS |
| Validation peak, scheduled run | `read_full_scheduled` | 1,186 MiB | 1,187 MiB | 1,187 MiB | 1,536 MiB | | PASS |
| Later full table | `read_full_unscheduled` | 2.218 s | 2.230 s | 1.005 | 1.60 | 0.996 | PASS |
| **Later history** | `read_history_unscheduled` | 2.308 s | 2.709 s | **1.174** | 1.05 | 1.000 | **MISS** |
| First full table | `read_full_unscheduled` | 2.959 s | 2.994 s | 1.012 | 1.05 | 0.994 | PASS |
| **First history** | `read_history_unscheduled` | 3.277 s | 3.704 s | **1.130** | 1.05 | 0.988 | **MISS** |
| Later decision | `read_point_unscheduled` | 0.685 s | 0.882 s | 0.882 s | 1.00 s | | PASS |
| First decision | `read_point_unscheduled` | 1.402 s | 1.612 s | 1.612 s | 2.00 s | | PASS |

`host: this window CLEAR, A/A window CLEAR`, then `CUT43_GATE_MISS`; exit 1.
Labels: `LABELS_EQUAL 10 of 10 cells`. The requests asked and the rows
returned equal the A/A record's.

Recorded, not gated:

| Cell | Base | Candidate | Change | A/A noise | Slower beyond noise |
| --- | ---: | ---: | ---: | ---: | --- |
| `run_sharadar_long` | 10.94 s | 11.01 s | +140 ms | 18 ms | yes |
| `run_sharadar_short` | 7.49 s | 7.46 s | -9 ms | 62 ms | no |
| `run_dense` | 1.49 s | 1.48 s | -11 ms | 22 ms | no |
| `sweep_sharadar_short` | 7.94 s | 8.04 s | +114 ms | 41 ms | yes |
| `sweep_dense` | 2.20 s | 2.19 s | +2 ms | 21 ms | no |
| `run_sharadar_long_unscheduled` | 23.77 s | 23.96 s | +155 ms | 123 ms | yes |

In the unscheduled run the validation raises the candidate's process peak
by 221 MiB.

## What a reader should know beyond the verdicts

- **The later decision read passes at 88 percent of its limit** (0.882 s of
  1.00 s; 68 percent on the base). It is the gate with the least room.
- **Three cells that are recorded but not gated are slower beyond the A/A
  noise**: 1.3 percent on the long run, 1.4 percent on the short sweep and
  0.7 percent on the unscheduled long run.
- **One slot ran beside a busy desktop program.** During slot 75 (candidate,
  history read) a screen-capture editor used 21.9 s of processor time. That
  slot is the candidate's slowest history slot (3.944 s first, 2.802 s
  later; the other seven lie between 3.646 and 3.754 s and between 2.696 and
  2.723 s). By arithmetic on the record, leaving that slot out would give
  1.172 instead of 1.174 and leave 1.130 as it is. The host rule of the gate
  script looks for foreign R processes only, and there were none.
- **Against the first window (invalid, no standing):** the later history
  ratio read 1.205 there and reads 1.174 here. The candidate did not move
  (2.697 s, now 2.709 s); the base read 3 percent slower in this window
  (2.239 s, now 2.308 s). First history is unchanged (1.133, now 1.130).
  The candidate is 0.40 s slower per later history read here (0.46 s there)
  and 0.43 s slower per first history read (0.43 s there).
- The history and decision cells make one more validation call on the
  candidate (5 against 4), about 0.01 s.

## Files

`prelim/` and `window/` each hold the harness record (`raw.csv`, `host.csv`,
`session.csv`, `plan.csv`), `observations.csv` (the slot sidecars bound into
one file), `labels.csv` (output of `../record_labels.R` against the A/A
record), `runner_log.txt` and `driver_output.txt` (what the driver printed,
with the checker's and the gate script's output). `window/` also holds
`read_cells_by_part.csv` and `slots_with_observations.csv`, written by
`../gate_values_informational.R` from the same record. `run-gate-2.ps1` is
the driver; `collect.R` copied the files here. The home directory is written
`<home>`. Other paths are machine-local scratch paths and name no user. The
private registry and stores stay local.
