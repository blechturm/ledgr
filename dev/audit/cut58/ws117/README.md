# Cut 58 WS117 part 1 evidence (LDG-3434, LDG-3435, LDG-3436)

Track 1, branch `cut58/track1`. Display and result-table changes on top of
WS114; no execution, identity, schema or stored-format change.

## Files

| File | What it shows |
| --- | --- |
| `first_screen.R` | Replays the Round 3 cases whose prints LDG-3434 and LDG-3435 change (Quickstart explanation, 16-candidate sweep with a failure and its review, 20-candidate sweep, candidate, promotion, the many-fold walk-forward and its grid, a walk-forward promotion) at 80 and 120 columns on one installed library. |
| `first-screen-base.csv`, `first-screen-candidate.csv` | Its output on the installed base (`E:/ledgr-tmp/c58/base-lib`, opening commit `d22beb29`) and on the candidate. Columns: lines, widest line, lines over 80 columns, first line naming status, counts, failures, a material warning, an outcome or a pointer. |
| `first-screen-candidate.txt` | Every candidate print behind the CSV. (The base text, with the 4,485-line promotion dump, stays on the host.) |
| `values_check.R`, `values-compare.csv` | LDG-3435 acceptance 2: the same heterogeneous sweep (a failure, a warning, a date and a character setting), its saved and reopened copy, review `top`, `issues` and `counts` on both, and two extracted candidates, captured on the base and on the candidate. 9 of 9 values identical (generated sweep ID, save time and timing columns excluded). |
| `fault_check.R`, `fault-check.csv` | One planted fault per new or strengthened witness in a scratch copy, its topic file run with debug on. 23 of 24 rows red. The green row, `explain-reason-hidden`, showed that no witness exercised a narrow width; commit `d84098b0` reordered the narrow-width rule (target and position give way before the reason is shortened) and added a 50-column witness, and its replacement fault `explain-reason-dropped-first` is red. |

## Pins

- Many-fold walk-forward (Round 3 `first_screen.csv`, status at line 21 on
  the base): the candidate prints `Status:` on line 4, the selection metric
  on line 5, fold selections and both count lines by line 10 and the health
  warning on line 11, every line within 80 columns at width 80. Each visible
  fold line holds fold, status, selection source, training and test value
  of the selection metric, and the selected candidate.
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
replaced chunk by chunk after confirming no other line differed. In
`vignettes/sweeps.md` the LDG-3434 footer change kept the old sweep ID line;
the LDG-3435 projection then replaced that whole block. In
`vignettes/quickstart.md` only the `Strategy params:` line of the candidate
block was changed, to keep it consistent with the stale sweep table above it.
