# Cut 54 · Unchanged-store observations

Windows R 4.6.1, DuckDB 2.0.1, digest 0.6.39, checked WS95 ledgr 0.3.0
on c5914141. Matched all 148 R files, tracked native sources and NAMESPACE to
the checked source directory ignoring CRLF. UTC, internal debug on except
[cost.R](cost.R). Only [snapshot.R](snapshot.R) requires private input.

- [probe.R](probe.R) added a disposable Spike 4 relation to a sealed
  six-bar product file. A verified open succeeded. The ten fields and the
  fingerprint matched after copying through DuckDB's inferred LIST columns.
  Bulk insertion into declared columns needs its own check.
- [PARAM-1](../parameter_identity/probe.R) reproduced both order and
  container collisions. B under A returned quantity 1 and equity 1,003
  instead of fresh B's 2 and 1,006. [Stage 4](../parameter_identity/probe_stage4.R)
  reproduced derived-ID reuse and different grid deliveries. The scalar
  control separated 3 from 4. [Public extension](../native_persistence/probe_extension.R)
  restored a labelled integer window as a list. [Indicator control](../native_reuse/probe_decisions.R)
  gave 50 vs 10 and 1 vs 0 under equal fingerprints.
- [Previous selection](../parameter_identity/probe_previous.R) ran SMA 3
  or 2 under one session ID, ending at 1,002.25 or 1,001.25.
  [baseline.R](baseline.R) replayed the seeded 2,3 control. Missing test
  then train Sharpe gave two audit warnings, NULL contexts and two repeat
  conflicts. Execution seeds matched at 945691603 and 1249728895. The six
  registered constructors are SMA, EMA, RSI, returns and both TTR forms.
- [grid.R](grid.R) saved FAILED, INCOMPLETE and DONE. Input rows 3,2,1
  reopened as 1,2,3 and 3,2 as 2,3. Emptying only grid_json on the copy
  changed neither result. The subset's candidate_features still contained
  all three labels and parameter data. Preserve that wider mapping and the
  saved order separately from original row numbers. The nested empty-vector
  record in baseline.R already differs on today's round trip. With distinct
  SMA 1, 2 and 3 settings the original saved, while reversal and subset
  both refused with `ledgr_sweep_storage_identity_mismatch` before the
  grid copy was touched. Equal feature sets mask the positional mismatch.
- [cost.R](cost.R), one exploratory debug-off trial, five bars, 1,000
  scalar candidates. Sweep 15.17 s, save 0.93 s, verified copy open 0.13 s,
  sweep reopen 0.21 s. Closed bytes 2,633,728 to 3,944,448. The reopened
  R object occupied 9,065,272 bytes by object.size. All parameters, seeds,
  row numbers and final equities matched. No precompute, expected warning.
  This times a different workload from the relation exercise.
- Replayed the existing parameter_identity, native_persistence and
  native_reuse checkers. All seven CSVs reproduced. Passing literal
  `gut` to each failed on exchange, selection and exchange respectively.
  An earlier PowerShell invocation split that flag into letters and was
  discarded. No checker reported package edits.
