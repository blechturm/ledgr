# Cut 58 WS117 part 1 evidence (LDG-3434, LDG-3435, LDG-3436)

Track 1, branch `cut58/track1`. Display and result-table changes on top of
WS114; no execution, identity, schema or stored-format change. Updated for
close review round 1
(`inst/design/ledgr_v0_2_3_spec_packet/ws117a_close_review.md`, F1-F10).

## Files

| File | What it shows |
| --- | --- |
| `first_screen.R` | Replays the Round 3 cases whose prints LDG-3434 and LDG-3435 change (Quickstart explanation, 16-candidate sweep with a failure and its review, 20-candidate sweep, candidate, promotion, the many-fold walk-forward and its grid, a walk-forward promotion) at 80 and 120 columns on one installed library. |
| `first-screen-base.csv`, `first-screen-candidate.csv` | Its output on the installed base (`E:/ledgr-tmp/c58/base-lib`, opening commit `d22beb29`) and on the candidate after round 1. Columns: lines, widest line, lines over 80 columns, first line naming status, counts, failures, a material warning, an outcome or a pointer. |
| `first-screen-candidate.txt` | Every candidate print behind the CSV, trailing padding removed. (The base text, with the 4,485-line promotion dump, stays on the host.) |
| `values_check.R`, `values-compare.csv` | LDG-3435 acceptance 2 and F7: the same heterogeneous sweep (a failure, a warning, a date and a character setting), its saved and reopened copy, review `top`, `issues` and `counts` on both, two extracted candidates and `ledgr_experiment_plan()$quantity_step`, captured on the base and on the candidate. 10 of 10 values identical (generated sweep ID, save time and timing columns excluded). |
| `fault_check.R`, `fault-check.csv` | One planted fault per new or strengthened witness in a scratch copy, its topic file run with debug on, including the round 1 faults (`F1-` to `F9-`) and the reviewer's two green mutations (`F4-reviewer-error-message-replaced`, `F6-reviewer-held-out-scores-replaced`). Round 0 had one green fault, `explain-reason-hidden`, which led to commit `d84098b0` and its red replacement `explain-reason-dropped-first`. |

## Pins

- Many-fold walk-forward (Round 3 `first_screen.csv`, status at line 21 on
  the base): `Status:` on line 4, the selection metric on line 5, fold
  selections and both count lines by line 10 and the health warning on line
  11, every line within 80 columns at width 80. Each visible fold line holds
  fold, status, selection source, training and test value of the selection
  metric (percentages for return and drawdown metrics), and the selected
  candidate.
- 16-candidate sweep with a failure: counts on line 2 and the issue pointer
  on line 3 at width 80 (base: lines 25 and none).
- Promotion context: 4,485 lines on the base, 11 (sweep) and 13
  (walk-forward) on the candidate.
- Walk-forward grid: widest line 89 on the base, 73 on the candidate.
- Settings renderer: the 13 records of
  `dev/audit/ws11a/round3/evidence/settings_renderers.csv` are pinned with
  their text in `test-candidate-evidence.R` and print identically in the
  grid and promotion prints.

## Checked-in captures

Only print blocks the tickets change were replaced, from fresh renders of a
scratch copy against the installed candidate; every other line is as it
was. Blocks whose only change is the added quantity-step scope line were
replaced chunk by chunk after confirming no other line differed.

- `vignettes/walk-forward.md`: the example is refreshed as a whole from one
  render (fold hash, session, fold table and candidate), so its identities
  agree. The narrative's held-out Sharpe extrema (lines about 212-214)
  predate this cut and are left for WS12.
- `vignettes/sweeps.md`: the sweep print block is the fresh render with the
  old illustrative sweep ID kept (the ID is generated per process and joins
  nothing in the example).
- `vignettes/quickstart.md`: only the `Strategy params:` line of the
  candidate block changed, to stay consistent with the stale table above it.

## Residual

pillar measures some double-width characters as one column inside tibble
rows (for example a wide `candidate_id` in a sweep print), so those rows can
pass 80 columns. ledgr's own lines (grid, walk-forward, review issues,
promotion, titles) budget display width.
