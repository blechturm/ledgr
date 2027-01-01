# Night 1 without the memory record: sheet and launch

NOT AUTHORIZED. Binding night 1 needs the maintainer's separate explicit
go-ahead and the release lead's numbered update. This file prepares the
sheet so that its independent confirmation can start before the candidate
exists.

## Sheet

`night1_no_memory.csv`: `night1.csv` without the `h1_record` row, every
other line byte for byte. The memory record moves to the reserve night
under the maintainer's thirty-third message, decision 2, because its
registration and prerequisites are not in place. `night1.csv` itself is
unchanged.

| Order | Row | Estimate / maximum min | Gate | Has it run under the night runner? |
| --- | --- | --- | --- | --- |
| 1 | `cut43_gate` | 70 / 140 | yes | no (same 160 slots ran at the calibration under its own driver, 71.5 min) |
| 2 | `schur_fold` | 12 / 24 | no | stopped by the runner defect on 2026-12-31; repeat on 2027-01-01, 22:00 |
| 3 | `verified_open_calibration` | 27 / 54 | yes | no |
| 4 | `verified_open_comparison` | 27 / 54 | yes | no |
| 5 | `verified_open_v2` | 8 / 16 | no | yes, 1.9 min |
| 6 | `b_aa` | 26 / 52 | no | no |
| 7 | `b_compare` | 87 / 174 | no | no |

Total 257 estimated, 514 maximum. A start at 22:30 ends at about 02:47 on
the estimates. The runner starts no row at or after 07:00; a row that
started earlier runs to its end or to its maximum.

## Launch

This checkout at the confirmed commit, working tree clean. Runner:
`night.R` as at `9e1553a27` (corrected and independently confirmed). One
fresh PowerShell window, no R process as parent, no script file. Paste the
environment lines, then the runner call as ONE line:

```
$env:LEDGR_INTERNAL_DEBUG = '0'
$env:OMP_NUM_THREADS = '1'
$env:OPENBLAS_NUM_THREADS = '1'
$env:MKL_NUM_THREADS = '1'
$env:VECLIB_MAXIMUM_THREADS = '1'
$env:BLIS_NUM_THREADS = '1'
$env:LC_ALL = 'English_United States.utf8'
Remove-Item Env:R_LIBS -ErrorAction SilentlyContinue
Set-Location <root of this checkout>
```

```
& 'C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe' dev/audit/ws3_ws9/night/night.R --plan=dev/audit/ws3_ws9/night/night1_no_memory.csv --report=E:/ledgr-tmp/night-prep/night1-<date>/run-1 --set candidate=<full candidate commit> --set candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-<first eight characters> --set cut43-inputs=<Cut 43 gate registry, operator-held local file> --set cut43-aa-record=E:/ledgr-tmp/ws3-ws9-cut64-base/aa/attempt-1 --set cut43-aa-observations=E:/ledgr-tmp/ws3-ws9-cut64-base/aa-observations --set cut33-inputs=<verified-opening registry, operator-held local file> --set v2-duckdb=2.0.1 --set aa-shape-cell=run_10x7200 --set duckdb-2.0.0-lib=<home>/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0
```

The runner refuses any argument it does not know before anything starts.
The dry run is the same call with `--dry-run --now=<evening>T22:30:00
--simulate=host_check:pass` and its own report folder.

## Environment, row by row

The runner hands its own environment to every row and adds only the pinned
library (`R_LIBS`) for rows that name it. One environment therefore serves
all seven rows.

| Row | Its protocol requires | Calibrated or declared with | The launch gives | Equal |
| --- | --- | --- | --- | --- |
| `cut43_gate` | nothing from the environment (each slot sets `ledgr.debug` off) | Calibration of 2026-12-31, declaration: `LEDGR_INTERNAL_DEBUG=0`, `OMP`, `OPENBLAS`, `MKL` threads 1; its driver also set the locale below and an empty `R_LIBS` | the same, plus `VECLIB` and `BLIS` threads 1 | yes on everything declared; the two additions are neutral, see below |
| `schur_fold` | `LEDGR_INTERNAL_DEBUG` unset or `0` | no calibration record; both arms run inside the row | `0`, thread variables 1 | allowed by the protocol. The rehearsal of 2026-12-31 and the repeat run with all of these unset; both cells also run under this environment (untimed exercise, 2027-01-01) |
| `verified_open_calibration`, `verified_open_comparison` | release debug off (each slot sets it), DuckDB 2.0.1 on both arms, threads per cell on the connection; nothing from the environment | calibration and comparison run in the same launch | the common environment | yes, by construction |
| `verified_open_v2` | nothing from the environment | none | the common environment | not applicable |
| `b_aa`, `b_compare` | `LEDGR_INTERNAL_DEBUG` unset or `0`; all five thread variables exactly `1`; DuckDB 2.0.0 and TTR 0.24.4 | `b_aa` is the same-build calibration of the same launch | the five variables at 1, debug `0`; the runner puts the pinned library first | yes |

Why the two additional variables are neutral for the gate row:
`VECLIB_MAXIMUM_THREADS` is read only by Apple's Accelerate library and
`BLIS_NUM_THREADS` only by the BLIS library. Neither is present on this
host: R uses its own reference BLAS and LAPACK (`Rblas.dll`, `Rlapack.dll`),
which have no threads and read no variable. DuckDB's thread count is its own
setting, unchanged. The calibration's declaration does not list the two
variables, so the declared environments are equal.

Locale and `R_LIBS` are as at the calibration. No row's registered protocol
conflicts with the common environment.

Found on 2027-01-01 by exercising the version-comparison cells untimed:
without the five variables every cell of `b_aa` and `b_compare` stops in its
first slot ("thread environment differs"). A dry run cannot show this,
because it launches no child.

## Settings still open

| Setting | State |
| --- | --- |
| `candidate`, `candidate-library` | wait for the qualified candidate commit; install with `SOURCE_COMMIT.txt` (about 3 minutes) |
| all others | in place; the verified-opening registry carries digests under the confirmed content rule (`5117f2abc`) |

## Before the launch

1. The maintainer's go-ahead and the release lead's numbered update.
2. The Schur repeat passed and the host restored.
3. Each registered protocol folder equal to its draft under
   `dev/audit/ws3_ws9/protocol_draft` (`ws9-schur-1`,
   `ws9-verified-open-1`, `ws3-integrated-1`), no difference allowed.
4. Work labels, untimed, on the candidate: the ten Cut 43 cells equal to the
   calibration record (`cut43_gate/label_check.R`); the eight
   version-comparison cells equal between v0.2.2 and the candidate
   (`tools/run_workloads.R` on both arms, under the environment above).
5. One standalone verified-opening preflight on the registry (15 to 20
   seconds); the night rows run their own fresh preflight.
6. A dry run before 22:00. It counts only if `actions.csv` says "dry-run;
   read-only probes" and every step verdict is `dry_run_pass`.
7. Host: no R, editor kernel, Quarto or container process; mains power;
   plan Balanced; free memory above 8 GiB and free disk above 20 GiB on the
   report drive; sleep and updates off.
8. No runner call at or after the window opens except the launch itself.

## Fallback: the never-run rows as a rehearsal

NOT AUTHORIZED. Only if night 1 cannot start, and only with the
maintainer's authorization of the window.

`rehearsal_night1_rows.csv`: the five rows of `night1_no_memory.csv` that
have never run under the night runner (`cut43_gate`, the two
verified-opening rows, `b_aa`, `b_compare`), each line byte for byte.
237 estimated, 474 maximum. Same environment lines and the same runner
call, with these differences:

- `--plan=dev/audit/ws3_ws9/night/rehearsal_night1_rows.csv`
- `--report=E:/ledgr-tmp/night-prep/rehearsal-night1-rows-<date>/run-1`
- `candidate` and `candidate-library` name the stand-in `ac9083936`
  (`<home>/ledgr-wt/ws3-ws9-env/lib-ac908393`) unless the candidate exists.

REHEARSAL: no output is campaign evidence and none enters a record. All
records stay below the rehearsal's report folder. Reading rule: completion,
verdict class (completed, invalid, stopped), slot counts, wall time and the
guard line per row are read; ratios, medians and gate values are not, so
that no binding result is previewed.

## In the morning

`steps.csv` and `not_reached.csv` are read even when the runner exits 0: a
guard-stopped row does not change the exit status. Then restoration (plan,
a fresh process's affinity, survivors), failed steps and per-command logs.
A failed row, an invalid attempt or a gate miss returns to the maintainer;
nothing is retried.
