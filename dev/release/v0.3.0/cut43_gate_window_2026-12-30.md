# Cut 43 gate window on the Cut 64 candidate, 2026-12-30

Status: **attempt INVALID; no gate verdict exists.** The same data show two
history-read gates outside their limits. Both return to the maintainer.
Nothing was retried.

Recorded by the release lead from WS3/WS9's hand-back message and from the
record itself (the informational CSVs and the runner log were read and match
the message).

## The attempt

| | |
|---|---|
| Authorization | One exclusive window, one attempt (maintainer, 2026-12-29; see `maintainer_decisions_2026-12-29.md`) |
| Base | `a4813f38` (calibrated baseline, store schema 136) |
| Candidate | `ab5e0794` on `candidate/v0.3.0-cut64` (store schema 137; q11 clean) |
| Window | 00:37:36 to 01:48:18 (+01:00) |
| Runner | exit 0; 160 of 160 slots ok; attempt complete |
| Host | this window CLEAR; A/A window CLEAR; no foreign R |
| Power plan | found Balanced, restored Balanced at 01:48:18, verified again afterwards |
| Record | `E:/ledgr-tmp/ws3-ws9-cut43-gate/` (`gate/attempt-1`, `gate-observations`, `gate-tmp/runner.err`, `informational/`); WS3/WS9 commits it with a README on `audit/ws3-ws9-v0.3.0` |

## Verdicts

- **Shared checker: CHECK FAIL (8), exit 1,** "work differs" on the eight
  Sharadar cells.
- **Gate script: refused** ("Shared timing checker refused the record"),
  exit 1. No gate line was printed. There is no `CUT43_` verdict.

### Why the checker refused

The work label carries the store registry's source text. The rebuilt
schema-137 store was labelled `sharadar-ab5e0794-long`; the base arm's
schema-136 store is `sharadar-b5f06b03-long`. The two dense rows share one
label and passed.

This is a preparation error by WS3/WS9, reported by WS3/WS9: its untimed
exercise ran one arm only and never put a two-arm record through the
checker. The stores hold the same content (same snapshot root, 29 of 29
content digests equal). The checker is right to refuse the record as
written. Nothing was relabelled.

## The eight gates, for information only

Computed by WS3/WS9 with the frozen arithmetic of `gates.R` but without the
checker. **These lines have no standing as a verdict.**

| # | Gate | Value | Limit | A/A | |
|---|---|---|---|---|---|
| 1 | validation before commit | 0.388 s | 0.75 s | | inside |
| 2 | validation on a first read | 0.393 s | 0.75 s | | inside |
| 3 | validation peak, unscheduled / scheduled | 1,184 / 1,183 MiB | 1,536 MiB | | inside |
| 4 | later full table | 1.006 | 1.60 | 0.996 | inside |
| 5 | **later history** | **1.205** | 1.05 | 1.000 | **outside** (2.239 s base, 2.697 s candidate) |
| 6 | first full table | 1.008 | 1.05 | 0.994 | inside |
| 7 | **first history** | **1.133** | 1.05 | 0.988 | **outside** (3.235 s base, 3.665 s candidate) |
| 8 | later decision / first decision | 0.871 s / 1.577 s | 1.00 s / 2.00 s | | inside (base 0.678 s / 1.391 s) |

All A/A screens are inside their half-margins. Requests and returned rows
equal the A/A record's.

### Where the cost sits

- In the reads that generate holds: later history read +0.46 s, later
  decision +0.19 s, first history read +0.43 s, all in the read itself.
- Unchanged: snapshot open, run open, validation time, full-table reads
  (scheduled and unscheduled).
- One more validation call on history and decision reads (5 against 4),
  costing about 0.01 s.
- The spread is tight (candidate later history 2.687 to 2.710 s over eight
  pairs). A repeat with a corrected label would very likely show gates 5
  and 7 outside again.

Recorded, not gated: three run cells slower beyond their A/A noise, 0.6 to
1.8 % (`run_sharadar_long` +72 ms, `sweep_sharadar_short` +140 ms,
`run_sharadar_long_unscheduled` +219 ms).

## What the comparison covers

`a4813f38` is an ancestor of `integration/v0.3.0`. The window therefore
compared the base with every product change integrated since (Cuts 61 to
70) **and** Cut 64. The record alone does not say that Cut 64 carries the
cost.

## What follows

1. **Both items return to the maintainer:** the invalid attempt (the one
   authorized window is spent) and the history-read cost.
2. **Localization** (release lead's machine-queue decision, 01:55; a
   diagnostic without gate standing, no product change, no repeat of the
   registered protocol): WS3/WS9 profiles the history and decision reads on
   three arms, base `a4813f38`, integration `c9ee62fb` and candidate
   `ab5e0794`, and names the statements carrying the time. The release
   lead has the attribution read independently before it goes to the
   maintainer.
3. **Preparation defect:** WS3/WS9 states where the work label lives,
   proposes the correction and runs a one-pair two-arm dry run through the
   shared checker only. Whether a second window takes place is the
   maintainer's decision.
4. Cut 64 is not offered for acceptance until the maintainer has disposed
   of the gate result.

## Localization (added 02:50)

Done by WS3/WS9 (`dev/audit/ws3_ws9/cut43_gate/localization.md` on
`audit/ws3-ws9-v0.3.0` at `0010bd1a`) and checked by the release lead
(`cut43_read_cost_check.md`): the cost arrives with Cut 64, in the read
paths of LDG-3458. Integration without Cut 64 is not distinguishable from
the base.
