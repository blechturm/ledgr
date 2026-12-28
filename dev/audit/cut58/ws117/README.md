# Cut 58 WS117 part 1 evidence (LDG-3434, LDG-3435, LDG-3436)

Track 1, branch `cut58/track1`. Display and result-table changes on top of
WS114; no execution, identity, schema or stored-format change. Updated for
close review round 1
(`inst/design/ledgr_v0_2_3_spec_packet/ws117a_close_review.md`, F1-F10) and
re-review 1 (`ws117a_close_rereview_1.md`, F2, F4, F5, F8, F11-F13).

## Files

| File | What it shows |
| --- | --- |
| `first_screen.R` | Replays the Round 3 cases whose prints LDG-3434 and LDG-3435 change (Quickstart explanation, 16-candidate sweep with a failure and its review, 20-candidate sweep, candidate, promotion, the many-fold walk-forward and its grid, a walk-forward promotion) at 80 and 120 columns on one installed library. |
| `first-screen-base.csv`, `first-screen-candidate.csv` | Its output on the installed base (`E:/ledgr-tmp/c58/base-lib`, opening commit `d22beb29`) and on the candidate after re-review 1. Columns: lines, widest line, lines over 80 columns, first line naming status, counts, failures, a material warning, an outcome or a pointer. |
| `first-screen-candidate.txt` | Every candidate print behind the CSV, trailing padding removed. (The base text, with the 4,485-line promotion dump, stays on the host.) |
| `values_check.R`, `values-compare.csv` | LDG-3435 acceptance 2 and F7: the same heterogeneous sweep (a failure, a warning, a date and a character setting), its saved and reopened copy, review `top`, `issues` and `counts` on both, two extracted candidates and `ledgr_experiment_plan()$quantity_step`, captured on the base and on the candidate. 10 of 10 values identical (generated sweep ID, save time and timing columns excluded). |
| `fault_check.R`, `fault-check.csv` | One planted fault per new or strengthened witness in a scratch copy, its topic file run with debug on, including the round 1 faults (`F1-` to `F9-`) and the reviewer's two green mutations (`F4-reviewer-error-message-replaced`, `F6-reviewer-held-out-scores-replaced`). Round 0 had one green fault, `explain-reason-hidden`, which led to commit `d84098b0` and its red replacement `explain-reason-dropped-first`. Re-review 1 adds the `R2-` faults, one per new witness; 52 of 52 red. `R2-F2-names-unclipped` was green on its first run, which added the wide setting-name witness; its row is the rerun. |
| `rereview1-probe.txt` | The reviewer's re-review probe (`E:/ledgr-tmp/c58/r1/rr1-independent/probe.R`) replayed on the corrected tree at width 80: line number, display width and text of each print. |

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
- Re-review 1 replaced, chunk by chunk, the sweep print in
  `vignettes/sweeps.md` (old sweep ID kept) and the comparison prints in
  `vignettes/experiment-store.md`, `vignettes/research-workflow.md` and
  `vignettes/survivorship-bias.md` (chunk `ledgr_run_compare(snapshot)`
  only; the held lines around 787-794 and the stale plan block above them
  are untouched).

## Re-review 1

- F2: the tibble printer shortens wide characters by count. Table prints
  (`ledgr_print_view()` in `R/display-text.R`, used by the curated tibble
  prints and the review's top table) now shorten display copies of text
  cells and column names by display width, turn the printer's own
  shortening off, and fit columns in order at their narrowest (a text
  column down to its name, at least 5 columns), widening shortened columns
  with the room left. A width past the display width keeps the printer's
  tiers (the run list prints with `width = Inf`). In the reviewer's probe
  the 116- and 103-column rows are now 78 and 80 (`rereview1-probe.txt`).
- F5: `keep` columns (candidate ID, status, Sharpe, total return, maximum
  drawdown, trades; the review adds `rank`) are taken first; parameter
  columns use the remaining width and the printer's overflow list names the
  rest. The reviewer's 16-parameter sweep keeps every metric on its header
  line.
- F4: the review keeps the typed settings of its first ten issue rows as the
  attribute `ledgr_issue_settings` of the review object; `top`, `issues`
  and `counts` are unchanged (`values-compare.csv`, 10 of 10) and the code
  that builds `ranked` is not touched. The
  issue panel previews them on the compact renderer and names
  `ledgr_candidate(sweep, "<candidate_id>", allow_failed = TRUE)` (sweep
  input) or the reviewed table's `params` and `feature_params` columns.
- F8: the reviewer's diff is applied. Shape change in
  `ledgr_param_columns()`: groups are read by position (`p$groups[[j]]`, no
  per-key name scan), role prefixes are one vectorised test per role, and
  labels and columns are preallocated. No counting hook exists; the
  `R2-F11-groups-by-name` fault (a lookup by name) is red through the
  unnamed-setting witness.
- F11, F12, F13: reviewer diffs applied, with witnesses for an unnamed
  setting, a shortened escaped quote and the exact four-column explanation
  selection (plus the 23-name explanation schema).

## Re-review 2 (third correction round, maintainer disposition 2026-12-28)

Re-review 2 (`ws117a_close_rereview_2.md`) returned CHANGES_REQUIRED. The
maintainer took the round: the orchestrator applies the reviewer's patches
and the whole suite gates, with no further review round; F17 order chosen
by the maintainer.

- F14, F15, F16: the reviewer's patch (`proposed.patch` in the reviewer's
  scratch area) applied as given.
  Factor cells become text in the display copy, a column with no measured
  body counts as too wide; the comparison, saved-sweep list and
  degradation prints keep the plain tibble print (captures restored); a
  selection of explanation columns keeps and shortens its last column and
  shows an explicit instrument selection.
- F17 (maintainer): sweep and review prints keep candidate ID, status,
  Sharpe ratio and total return (and the review's rank); the first three
  settings come next, then maximum drawdown and trades, each while it fits;
  the overflow list names the rest, moved columns first. `prefer` in
  `ledgr_print_view()` carries the order. The three-setting witness shows
  all three settings; the 16-setting review at width 100 shows drawdown and
  trades before a fourth setting.
- Faults: 58 of 58 red (`fault-check.csv`); the R3 rows are new and the
  two R2-F5 rows were rerun after their anchors moved.
  `R3-F17-review-prefer-ignored` was green at width 80 only, so the
  width-100 review witness was added; the recorded row is the rerun.
- Captures: the sweep print in `vignettes/sweeps.md` (old sweep ID kept);
  the three comparison captures as restored by the reviewer patch.
