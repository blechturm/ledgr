# Partial rehearsal, 2026-12-31: sheet and launch

REHEARSAL. No output of this run is campaign evidence, and none enters a
record. It needs the maintainer's separate approval and the release lead's
numbered update; nothing here authorizes it.

## Sheet

`rehearsal_2026-12-31.csv`: five rows copied unchanged from the confirmed
sheets at `c35709da1` (`night1.csv`: `verified_open_v2`, `schur_fold`;
`night2.csv`: `reads`, `walk_forward`, `reconstruction_peak`). The two
night-1 rows gain the empty comment field of the night-2 header. Each
command is byte-identical to its source row.

| Order | Row | Build | Estimate / maximum min | Teaches |
| --- | --- | --- | --- | --- |
| 1 | verified_open_v2 | 5bec69a3 | 8 / 16 | cost of 20 processes where 14 were priced; first whole run |
| 2 | schur_fold | 5bec69a3 | 12 / 24 | cost; first whole run of 32 slots and 10 processes |
| 3 | reads | 5bec69a3 | 30 / 60 | 108 commands under the live runner; cost in an exclusive period |
| 4 | walk_forward | 5bec69a3 | 20 / 40 | same |
| 5 | reconstruction_peak | 5bec69a3 | 20 / 40 | same; follows reads through campaign G |

Total 90 estimated, 180 maximum. The stand-in candidate is the integrated
tree `5bec69a3e7e5846789bbb221d46d12dae865450d`, not a release candidate.

Left out: both verified-opening rows (the comparator's private store in
its own format does not exist; the protocol's cells cannot be reduced
without an edit), the Cut 43 gate row, the version comparison, every
night-2 harness row, every pending row.

## Which sheet, by start time

Approved window: 22:00 to 01:00 at the latest (maintainer's thirty-sixth
message). The operator does not stop the runner inside a row, so the sheet
is chosen before the launch such that the sum of the row maxima ends by
01:00. Rows are dropped from the end only; nothing is added or reordered.

| Launch no later than | Sheet | Rows | Estimate / maximum min |
| --- | --- | --- | --- |
| 22:00 | `rehearsal_2026-12-31.csv` | all five | 90 / 180 |
| 22:40 | `rehearsal_2026-12-31_4rows.csv` | without `reconstruction_peak` | 70 / 140 |
| 23:20 | `rehearsal_2026-12-31_3rows.csv` | without `reconstruction_peak` and `walk_forward` | 50 / 100 |

Later than 23:20: no launch. The two shorter files are the first five and
four lines of the full file, byte for byte; each dry-ran clean with the
settings below and a simulated 22:30 start.

## Launch

From the root of this checkout, directly, with no R process as parent
(the runner's host check refuses any R process outside its own chain):

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/night.R
  --plan=dev/audit/ws3_ws9/night/rehearsal_2026-12-31.csv
  --report=E:/ledgr-tmp/night-prep/rehearsal-2026-12-31/run-1
  --set candidate=5bec69a3e7e5846789bbb221d46d12dae865450d
  --set candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3
  --set v2-duckdb=2.0.1
  --set reads-library=<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3
  --set duckdb-2.0.0-lib=<home>/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0
```

The report folder must be new and below `E:/ledgr-tmp/night-prep`.

## What stops it

Each row is stopped at its maximum. A nonzero exit ends that row's chain
and its campaign (a failed `reads` also skips `reconstruction_peak`). A
failed host check or a launch exception ends the run. The sheet ends after
its fifth row. The runner restores the Balanced plan at the end; a hard
kill of the runner bypasses that, so the operator does not kill it.

## Before and after

Before: the release lead's numbered update; no R, editor kernel, Quarto or
container process on the host; plan Balanced; the dry-run below repeated.
After: plan and affinity read by hand; `steps.csv` and `not_reached.csv`
read even on exit 0; wall time per row against its estimate.

## Dry-run

2026-12-31, with the settings above, `--dry-run --now=2026-12-31T22:00:00
--simulate=host_check:pass`: exit 0; plan inputs observed `pass`; five
rows scheduled 22:00 to 23:30; nothing launched, no host setting touched.
