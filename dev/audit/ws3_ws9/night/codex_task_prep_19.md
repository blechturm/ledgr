# Codex task, campaign preparation 19: four further corrections to the parity table

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparation 18; its rules, paths,
libraries and the digest condition apply unchanged.

## Why

The independent check of preparation 18 says the six corrections hold and
owes four further corrections, none a behavioural difference, plus guard
gaps in the scripts. Read it first, verbatim: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md`, the
section "Fifth check". Where this brief and the check differ, the check
wins. No recorded count may change; if one does, stop and report it.

## The four corrections

1. **Overlapping counts.** State in the table that the price census
   repeats 134 inventory cells (81 K49, 53 K51), and that inside the
   inventory four diagnostics and projection pairs repeat 1,624 physical
   cells (872 direct, 752 conditional). Name the four pairs. Regenerate
   both figures yourself from the evidence files and write the keyed list
   to the scratch folder.
2. **K3 and K4.** They are inherited reader projections: historical
   LDG-302 owns both reader columns (`v0_1_2_tickets.md:938`; find the
   file) and `R/backtest-results.R` computes both on the pin and the
   current build. The audit compares pin storage with a current reader
   projection. Say that, keep both in class 5, and name the comparison
   that would close them: both readers on keyed recorded equity. Do not
   run that comparison.
3. **The 109 and the 113.** Link the 109 position-delta differences to
   their exact conditional K31 rows and the 113 fill-quantity differences
   to their K30 and K44 rows, under Cut 44 (`tickets.yml`, the line the
   check cites). Write the keyed join to the scratch folder and state its
   counts. State the scope of the four `dense_risk_features`/tight repeats
   (events 6 and 8, two committed candidate witnesses). Say that
   LDG-3353's lot re-sum effect is not established by these rows. The 15
   seed-branch differences stay under Cut 54 / LDG-3398.
4. **Substitution counter.** In `pin_replay_injections.R`, a row that
   already differed before the substitution must not earn a direct flag.
   Six direct fill `+1` flags are affected (both arms of combo, risk and
   batch); their replay flags catch all six. Rerun the substitutions into
   a fresh scratch folder and restate the flag counts by comparator: how
   many cases are caught by the direct comparator, by the replay, by both.

## Also

- **Guard gaps.** For each gap the check lists, close it with a refusal
  (a classed stop, no silent default) where that is a few lines, or state
  it in the table as a limit with the baseline fact the check gives:
  `pin_exact_replay.R:13,343` and its price census; `pin_port_attention.py:44,72,137`;
  `pin_port_bounds.py:134`; `pin_check_report.py:86,88`;
  `pin_owed_surfaces.R:14`. After closing a gap, rerun the affected script
  and confirm its counts are unchanged.
- **Both-missing rows.** `row_homes.csv` puts the 1,061 both-missing rows
  in class 2 although they earn no arithmetic credit. Say so in the table
  where the class 2 counts are given.
- **The questions for the maintainer.** Replace the table's question
  section with the check's list "For the maintainer", attributed to the
  check, each question followed by the priced option it corresponds to
  where one exists. Keep the four priced options.

## What to produce

1. `dev/audit/ws3_ws9/parity/maintainer_table.md`, corrected in place.
2. `dev/audit/ws3_ws9/parity/repair_check_answer.md`: add a section
   "Preparation 19" of at most 30 lines: one row per correction and per
   guard gap, done with the result or stated and why, and a line saying
   which counts were recomputed and that none changed. Do not edit the
   existing sections.
3. The scripts you correct. Scratch outputs under
   `E:/ledgr-tmp/pin-port-all/prep19/`; `prep18/` is read-only.

## Rules that stay

- One R parent session at a time. The pin library, the pin source tree
  and the recorded outcomes are read-only. No pin or product workload is
  run for this task.
- Nothing is called equal that was not compared. Do not judge
  acceptability and do not write PASS.
- Plain words and short sentences in everything you add to the table.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration. Do not touch
  `dev/audit/ws3_ws9/cut43_gate/` or `checkpoint_2026-12-30.md`.
