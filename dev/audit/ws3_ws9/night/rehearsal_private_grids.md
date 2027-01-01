# Private grid row as a rehearsal: sheet and launch

NOT AUTHORIZED. REHEARSAL: no output is campaign evidence and none enters a
record. Running this row on real private inputs needs the maintainer's
authorization and the release lead's numbered update. Intended place: a
second launch after night 1 in the same exclusive window.

## Sheet

`rehearsal_private_grids.csv`: the header and the `sharadar_grids` row of
`night2.csv`, byte for byte. Estimate 114 minutes, maximum 228. Four
commands: the launch inventory, the 24 guarded runs, their check, the
aggregate.

The 24 runs, in the order the confirmed inventory helper fixes:

| Order | Cell | Runs | Inner limit per run |
| --- | --- | --- | --- |
| 1 | 10 candidates, full history, 1, 2 and 4 workers | 5 each | 10 min |
| 2 | 10 candidates, five years, 4 workers | 5 | 10 min |
| 3 | 100 candidates, full history, 1, 2 and 4 workers | 1 each | 30 min |
| 4 | 1,000 candidates, five years, 4 workers | 1 | 30 min |

The large slots come last. Putting them first would need a change to the
confirmed helper (`night_wiring_inputs.R`, `private-grid-book`), so the
order stays. A run that reaches its inner limit is stopped and the row ends
there; the row's maximum of 228 minutes bounds the whole.

## Inputs

Prepared by the operator outside the repository (preparation script and all
files operator-held, private folder):

- One copy of the sealed current-format store; the original is only read.
- Workload: the gate protocol's real experiment (`cut43_experiment`, real,
  monthly schedule): momentum on 252-day returns, top n, members universe,
  stale valuation 5, zero costs, opening equity 1e6. Strategy: the driver's
  own frozen `cut33_momentum`.
- Two windows: the full history, and the last five years (opening on the
  first declared open session five years before the last bar).
- Grids as in the synthetic grid row: n cycles through 8, 10 and 12, a
  candidate column makes the rows distinct. Sizes 10 and 100 (full history),
  10 and 1,000 (five years).
- One reference run per window in the store copy, which the driver uses to
  confirm the universe and its rule.
- Each descriptor passed the driver's own checks (`measure_input`,
  `grid_qualify_universe`, `grid_prepare`) in shared mode.
- The row's inventory helper accepts both descriptors (`PASS`), and one
  real cell ran through the confirmed driver untimed in shared mode on the
  stand-in `ac9083936`: 10 candidates, full history, one worker, `PASS`,
  about one and a half minutes of wall time. No larger cell has run.
- A dry run of the sheet passed and is confirmed dry.

## Launch

Same window and environment lines as night 1 (`night1_launch.md`), after
night 1's runner call has ended, as its own runner call and ONE line:

```
& 'C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe' dev/audit/ws3_ws9/night/night.R --plan=dev/audit/ws3_ws9/night/rehearsal_private_grids.csv --report=E:/ledgr-tmp/night-prep/rehearsal-private-grids-<date>/run-1 --set candidate=<full commit> --set candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-<first eight characters> --set duckdb-2.0.0-lib=<home>/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0 --set grid-descriptor=<operator-held file> --set grid-descriptor-5y=<operator-held file>
```

The runner refuses to start a row at or after 07:00. If night 1 has not
ended by then, this launch does nothing and restores nothing.

## Reading the result

The row's whole result tree is private. Read only: `steps.csv`,
`actions.csv` and `not_reached.csv`; the fixed console labels in the
per-command logs (`PASS` or `REFUSE <reason>`); and
`sharadar_grids/aggregate.csv`. Nothing else below `sharadar_grids/` is
opened by an agent. On a failure only the fixed label and the exit status
are read.

What the rehearsal answers: the wall time of each cell, whether the 100- and
1,000-candidate runs fit their 30-minute inner limit, and the row's real
price against 114 booked minutes.
