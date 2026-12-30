# Cut 43 gate window on the joint Cut 64 candidate

Role: timing record, WS3/WS9, night of 2026-12-29 to 30. The one window the
maintainer authorized. **The attempt is invalid: the shared checker refused
the record, so no gate has a verdict.** The same data show two history-read
gates outside their limits. Both findings return to the maintainer. Nothing
was retried, relabelled or re-paired.

## How it was run

- Protocol `cut43-diagnostic-records-1`, whole, as registered: ten cells,
  eight alternating fresh-process pairs each, 160 slots, through the shared
  runner from a clean detached checkout at the candidate commit.
- Base `a4813f3826ec36591aa4c90080b26240b98c0907`; candidate
  `ab5e0794d7b4c2c675eeb001d78019e1ae79ecc5` (`candidate/v0.3.0-cut64`).
- Host: High performance plan and P-core affinity `0xFFFF` for the window,
  set by the driver. The plan found was Balanced; the driver restored
  Balanced at 01:48:18 and a separate check afterwards confirmed it. Debug
  off. DuckDB 2.0.1.
- 00:37:36 to 01:48:18 local time. Runner exit 0. 160 of 160 slots ok. No
  slot dropped or retried.
- Before the start: no R, Quarto or editor-kernel process and no container.
- Inputs: the base arm reads the schema 136 stores of the morning baseline;
  the candidate reads stores rebuilt at schema 137 (the format step is part
  of the candidate). Sharadar snapshot root equal on both sides; 29 of 29
  content digests of the rebuilt store equal the base arm's store; dense
  root equal. The private registry and stores stay local.

## Checks

| Check | Result |
| --- | --- |
| Shared checker, `check.R` | **CHECK FAIL (8): work differs** on the eight Sharadar cells; exit 1 |
| Cut 43 gate script | refused: "Shared timing checker refused the record"; exit 1; no `CUT43_` line |
| Host rule (read without the checker) | CLEAR in this window and in the A/A window |

### Why the checker refused

The work label of a slot carries the `source` text of the input registry.
The registry row for the rebuilt schema 137 Sharadar store said
`sharadar-ab5e0794-long`; the base arm's row says `sharadar-b5f06b03-long`.
The checker requires one work label per cell across both arms, and the gate
script requires the labels of the A/A record. The two dense rows share one
label and passed.

This is a preparation error of the WS3/WS9 agent. The untimed exercise
before the window ran the candidate arm only, so no two-arm record went
through the checker before the window. Whether two builds of one data
source at two store schemas are one work, and so may share a label, was not
put to anyone before the start.

## The gate arithmetic, for information only

`gate_values_informational.R` evaluates the definitions of the frozen
`gates.R` and applies them to the record without the shared checker. It has
no standing as a verdict. Medians of eight slots per arm.

| Gate | Cell | Base | Candidate | Value | Limit | A/A ratio | Reads as |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| Validation before commit | `run_sharadar_long_unscheduled` | 0.352 s | 0.388 s | 0.388 s | 0.75 s | | inside |
| Validation on a first read | `read_full_unscheduled` | 0.389 s | 0.393 s | 0.393 s | 0.75 s | | inside |
| Validation peak, unscheduled | `read_full_unscheduled` | 1,174 MiB | 1,184 MiB | 1,184 MiB | 1,536 MiB | | inside |
| Validation peak, scheduled | `read_full_scheduled` | 1,175 MiB | 1,183 MiB | 1,183 MiB | 1,536 MiB | | inside |
| Later full table | `read_full_unscheduled` | 2.245 s | 2.259 s | 1.006 | 1.60 | 0.996 | inside |
| **Later history** | `read_history_unscheduled` | 2.239 s | 2.697 s | **1.205** | 1.05 | 1.000 | **outside** |
| First full table | `read_full_unscheduled` | 2.985 s | 3.008 s | 1.008 | 1.05 | 0.994 | inside |
| **First history** | `read_history_unscheduled` | 3.235 s | 3.665 s | **1.133** | 1.05 | 0.988 | **outside** |
| Later decision | `read_point_unscheduled` | 0.678 s | 0.871 s | 0.871 s | 1.00 s | | inside |
| First decision | `read_point_unscheduled` | 1.391 s | 1.577 s | 1.577 s | 2.00 s | | inside |

All four A/A ratios are inside their screens. The requests asked and the
rows returned equal the A/A record's.

Recorded, not gated:

| Cell | Base | Candidate | Change | A/A noise | Slower beyond noise |
| --- | ---: | ---: | ---: | ---: | --- |
| `run_sharadar_long` | 10.92 s | 10.99 s | +72 ms | 18 ms | yes |
| `run_sharadar_short` | 7.48 s | 7.51 s | +31 ms | 62 ms | no |
| `run_dense` | 1.46 s | 1.48 s | +1 ms | 22 ms | no |
| `sweep_sharadar_short` | 7.93 s | 8.08 s | +140 ms | 41 ms | yes |
| `sweep_dense` | 2.17 s | 2.17 s | 0 ms | 21 ms | no |
| `run_sharadar_long_unscheduled` | 23.50 s | 23.76 s | +219 ms | 123 ms | yes |

In the unscheduled run the validation raises the candidate's process peak
by 215 MiB.

## What the data say

- **The cost is in the reads that generate holds.** A later history read is
  0.46 s slower, a later decision 0.19 s slower and the first history read
  0.43 s slower than on the base. Full-table reads are unchanged, scheduled
  and unscheduled.
- **It is not opening or validation.** Snapshot open, run open and
  validation time are equal within 0.02 s. The candidate makes one more
  validation call in the history and decision cells (5 against 4), costing
  about 0.01 s.
- **It is not noise.** The candidate's eight later history medians lie
  between 2.687 and 2.710 s, the base's between 2.231 and 2.285 s. A repeat
  with one label would very likely read the same.
- **The decision reads stay inside their absolute limits**, with the later
  decision at 87 percent of its limit (68 percent on the base).
- **The earlier estimate was wrong.** The baseline record expected the
  digest comparison to cost about 2 percent of a history read. The joint
  candidate costs 20 percent. The cause is not localized: the proof in the
  reads that generate holds, the read transaction, the view checks and the
  format step are all in the candidate and none is measured apart here.

## Open, for the maintainer

1. The invalid attempt. The single authorized window is spent.
2. The history-read cost against `a4813f38`, which a repeat with one label
   would not remove.

## Files

`raw.csv`, `host.csv`, `session.csv` and `plan.csv` are the harness record.
`observations.csv` collects the 160 slot sidecars. `driver_output.txt` is
what the driver printed, including the checker's refusal; `runner_log.txt`
is the runner's log; `run-gate.ps1` is the driver. In those three the home
directory is written `<home>`. `gate_arithmetic_informational.csv`,
`recorded_cells_informational.csv`, `read_cells_by_part.csv` and
`slots_with_observations.csv` are the output of
`gate_values_informational.R`. Paths are machine-local scratch paths and
name no user.
