# Revision 60 checklist (LDG-3439 acceptance 5)

[`revision60.R`](revision60.R) runs every item on one installed library and
writes `revision60.csv` (one row per item) and `revision60-prints.txt` (the
prints it read). A displayed number passes when it equals the returned value
within half a unit of its last displayed digit; a percentage is read as
percent. INFO rows are recorded, not gated.

| ID | Ticket | Check |
| --- | --- | --- |
| U1 | LDG-3428 | `summary(bt)` print: total and annualized return, drawdown, volatility, win rate and time in market are percentages of the returned metrics; Sharpe ratio in its own units; the lead return equals the value. |
| U2 | LDG-3428 | `print(bt)`: total return and drawdown are percentages of the returned metrics. |
| U3 | LDG-3434/3435 | Sweep print at 80 and 120 columns: each visible row's `total_return` and `max_drawdown` are percentages and `sharpe_ratio` is in its own units, equal to that row. |
| U4 | LDG-3434/3435 | Review top table: the same, against `review$top`. |
| U5 | LDG-3434 | Walk-forward fold lines: training and test values equal `wf$degradation`; percentages for `total_return`, own units for `sharpe_ratio`. |
| U6 | LDG-3434 | Promotion prints (sweep and walk-forward): scores equal the selected row or fold. |
| U7 | LDG-3434/3435 | Return differences in percentage points: recorded where a changed print displays one (INFO). |
| U8 | LDG-3434 | Explanation labels decision time and attempt time and shows both returned dates. |
| AL1 | LDG-3428 | Summary metric sections align their values in one column. |
| AL2 | LDG-3434 | Walk-forward training and test values are right-aligned. |
| AL3 | LDG-3434 | Explanation outcome and reason start under their headers. |
| AL4 | LDG-3434 | Promotion print aligns its values in one column. |
| P1 | LDG-3434/3435 | Sweep and promotion show `total_return` with the same precision. |
| T1 | LDG-3434/3435 | Sweep, review and promotion name metrics by the same identifiers. |
| T3 | LDG-3428 | `print(bt)` and `summary(bt)` each state cash refusals once, in the same words. |
| F1 | LDG-3434/3435 | Sweep first screen (80 columns, 20 lines) shows a setting column, the metrics and the row-order line; review names `rank_by`. |
| F2 | LDG-3434 | Walk-forward first screen names its criterion; each visible fold shows selection source, held-out value and selected candidate on one line, equal to the values, within 20 lines. |
| N1 | LDG-3428 | Refused purchase: the `ledgr_run_explain()` call printed by `print(bt)` and `summary(bt)` evaluates to the first counted refusal. |
| N2 | LDG-3428 | Incomplete run: its completion value carries the printed status and stop; a print names `summary(bt, what = "completion")`. N2-route (final round): `print(bt)` names it on the line under its status line, the call parsed from the printed text and evaluated with `bt` bound returns the completion value, and the DONE Quickstart print names no such route. |
| N3 | LDG-3434 | Truncated sweep names `$issues`; `review$issues` holds the failed row with its cause. |
| N4 | LDG-3430 | Reused selection: the reused fold exists and the comparison names its origin; the walk-forward print points to `wf$candidate_comparison`. N4-route (final round): every `x$` route in the printed footer, evaluated with `x` bound to the printed session, is a field; `x$candidate_comparison` equals the comparison and holds the reused fold's row from fold 1. |
| N5 | all three | Printing an explanation, summary value, sweep, review, promotion, walk-forward or comparison makes no store entry (Round 3 counters and DBI tracer). |
