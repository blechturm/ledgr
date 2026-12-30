# WS3/WS9 morning state, 2026-12-30

Role: checkpoint for the release lead and the maintainer. Records are under
`dev/audit/ws3_ws9/cut43_gate/` on this branch.

## Completed overnight

| Item | Result | Record |
| --- | --- | --- |
| Close-review patches on the joint candidate | Applied and confirmed; candidate `ab5e0794` | candidate branch |
| Cut 43 gate window, the one authorized | Ran once, 00:37 to 01:48, 160 of 160 slots ok, Balanced restored. **Invalid: the shared checker refused the record** | `README.md` |
| Localization of the read cost | Arrives with Cut 64, in the LDG-3458 read paths | `localization.md` |
| Label defect | Cause, proposed correction, label dry run 10 of 10 | `label_defect.md` |

## What stopped and why

- **The window gives no verdict.** My input registry gave the rebuilt schema
  137 Sharadar store another source text than the base arm's store, so the
  checker found two work labels per Sharadar cell. My preparation error: the
  exercise before the window ran one arm only. Nothing was retried.
- **Two history gates read outside on the same data** (information only,
  frozen arithmetic without the checker): later history 1.205 and first
  history 1.133 against 1.05. All other gates read inside. The spread is
  tight, so a repeat with one label would very likely read the same.
- **Cause of the history cost:** an R check of every decision pulse's view
  against its committed header, added by LDG-3458 for review round 1,
  finding 1. About 0.4 s of the 0.5 to 0.6 s per history read. After rounds
  1 and 2 enlarged that check I did not measure it against a build from
  before the workstream. That omission is mine.
- **Not written:** any repair. A further correction on LDG-3458 is the
  maintainer's.

## Needed from the maintainer

1. **The invalid attempt.** The single window is spent. Is a second window
   authorized, and when: on this candidate as it is, or only after item 2?
2. **The history-read cost.** The options as I see them, without a
   recommendation on the first two:
   - a correction of the per-pulse R check in LDG-3458 (its own review and
     witnesses; this diagnostic cannot say whether the gate then holds: it
     would read between about 1.00 and 1.07);
   - a reading of the two 1.05 history gates for a candidate that adds this
     proof;
   - both gates stay as they are and Cut 64 does not pass them.
3. **The label.** May the two stores of one sealed snapshot at two store
   schemas carry one source text, as the protocol's wording suggests? If
   not, a new A/A record is needed before any window.
4. **A checker dry run before a second window** needs the timing power plan
   for about twelve minutes. Authorized or not?

## Running now

- The reuse-first tooling inventory (task 16), with Codex. Not reviewed
  yet; nothing from it goes on unreviewed.

## Parity table (completed after the first version of this file)

- The six corrections of the repair check are in
  `parity/maintainer_table.md`, with `parity/repair_check_answer.md`
  (`185c183f`), sent for the independent check.
- Outstanding coverage grew from 21 to 39 kinds: twelve supplementary
  numeric kinds, three candidate-label kinds, two without an established
  owner and one with open numeric attribution moved there, because no
  direct comparison or exact rule supports them. Class counts in kinds:
  8 direct, 36 conditional arithmetic, 8 identity, 27 structural, 39
  outstanding.
- For the maintainer: the table's last section prices four options
  (recovery after durable completion, the recorded two-fold selection, full
  two-worker traces, unread stored values) and asks which assertions remain
  release obligations.

## Still owed, unchanged

- The consolidated campaign budget, after the inventory.
- The protocol-review corrections to `ws3-integrated-1` and the calibration
  noise-margin proposal.

## Afternoon of 2026-12-30

The maintainer decided the morning checkpoint at about 09:15
(`dev/release/v0.3.0/maintainer_decisions_2026-12-30.md` on
`plan/release-v0.3.0`): decisions 1, 2, 3 and 5 approved, 4 open.

- **Decision 1, the bounded LDG-3458 correction: sized, insufficient, not
  built.** [cut43_gate/correction_sizing.md](cut43_gate/correction_sizing.md):
  in the gate's history read the held flags repeat on 31% of pulses and
  the positions on none, and the code already reuses the member part.
  Every R-side idea together saves 0.04 to 0.06 s of a 0.30 to 0.36 s
  check; later history would stay near 1.18. The release lead reran the
  replay, reproduced it and returned the findings to the maintainer. My
  morning estimate of what the wider rework would save was wrong by a
  factor of about four.
- **Decision 2:** the registry correction is recorded as a second file
  beside the unchanged original
  ([cut43_gate/label_defect.md](cut43_gate/label_defect.md), "Authorized
  on 2026-12-30"). The two-cell exercise and the window were authorized
  to follow the correction, its review and the requalification; with no
  correction they wait for his new disposition.
- **Decision 5, the four direct parity comparisons:** brief
  `night/codex_task_prep_20.md`; Codex runs comparisons 1 and 2. Parity
  tasks 18 and 19 and the union census are in the table
  (`185c183f`, `d6a21c42`, `3364111d`).
- **Lost time:** the tooling inventory (task 16) did not run for eight
  hours and the parity run for two: the Codex command line waited on an
  open standard input. Both relaunched with it closed and confirmed
  started. The inventory moves to this evening at the earliest, the
  budget table to 2026-12-31.
- **Prepared, not started:** `night/codex_task_prep_21.md`, the protocol
  review's corrections to `ws3-integrated-1` with the two-arm label
  prerequisite the maintainer asked for.

## Midday of 2026-12-30: the second gate session

The maintainer's second message (about 09:58, plan `e4799e3e8`) closed the
correction without implementation, set one-time acceptance ceilings for
candidate `1c07054f8` (later history 1.24, first history 1.16; protocol,
gate script and the 1.05 limits unchanged) and authorized the exercise and
one window on that candidate.

- **Ran once, 10:25 to 11:54. The record is valid.**
  [cut43_gate/session_2/README.md](cut43_gate/session_2/README.md),
  `70acf1a7b`. Exercise passed; window: runner 0, shared checker pass on ten
  cells, labels equal on both arms, host clear, Balanced restored.
- **The gate script prints MISS on later history (1.174) and first history
  (1.130), PASS on the other eight rows, and exits 1.** Both ratios are
  inside the ceilings. The verdicts stay as printed.
- Handed back to the release lead for the maintainer's decision on Cut 64.
  This record does not close the cut.
- The two Codex sessions stopped for the window (parity comparisons 1 and
  2, tooling inventory) were resumed at 11:58 and confirmed started. (An
  earlier version of this line said "about 12:20", written from an
  estimate; 11:58 is the creation time of the two task logs.)
- Owed after acceptance: a new A/A calibration on the accepted Cut 64
  commit, in the campaign budget, first night, with its own go-ahead.
