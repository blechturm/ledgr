# Night 1 without the memory record: sheet and launch

SUPERSEDED FOR THE LAUNCH by `campaign_launch.md` (both campaigns in one
launch, runner with `--until`). The sections "Environment, row by row",
"Cut 43 declaration" and "In the morning" below still apply as written; the
sheet, the runner call and the closed-hours statements do not.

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
$env:R_LIBS_USER = '<home>/AppData/Local/R/win-library/4.6'
$env:PATH = 'C:/rtools45/usr/bin;C:/rtools45/x86_64-w64-mingw32.static.posix/bin;' + $env:PATH
Remove-Item Env:R_LIBS -ErrorAction SilentlyContinue
Remove-Item Env:WS9_SCHUR_STAMP -ErrorAction SilentlyContinue
Set-Location <root of this checkout>
```

The user library and the Rtools prefix are set as the calibration's driver
set them. Check before the launch that the library exists and that
`gcc --version` answers from the Rtools 45 folder. `WS9_SCHUR_STAMP` would
override the Schur row's arm stamp file and is cleared.

Then the Cut 43 window capture (section "Cut 43 declaration" below), then
the runner call:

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
| `b_aa`, `b_compare` | `LEDGR_INTERNAL_DEBUG` unset or `0`; all five thread variables exactly `1`; DuckDB 2.0.0 and TTR 0.24.4; a fixed DuckDB thread count on the snapshot's connection | `b_aa` is the same-build calibration of the same launch | the five variables at 1, debug `0`; the runner puts the pinned library first; DuckDB's default under the runner's mask `0xFFFF` is 16 threads | yes since the correction registered at `6d477afb2` (the check at 16). See "Corrected in `ws3-integrated-1` before these rows can run" |

Why the two additional variables are neutral for the gate row:
`VECLIB_MAXIMUM_THREADS` is read only by Apple's Accelerate library and
`BLIS_NUM_THREADS` only by the BLIS library. Neither is present on this
host: R uses its own reference BLAS and LAPACK (`Rblas.dll`, `Rlapack.dll`),
which have no threads and read no variable. DuckDB's thread count is its own
setting, unchanged. The calibration's declaration does not list the two
variables, so the declared environments are equal.

Locale, user library, Rtools prefix and `R_LIBS` are as at the calibration.
The environment variables conflict with no registered protocol. The
processor mask did, for the two version-comparison rows, until the
correction registered at `6d477afb2`; it conflicts with none now.

Found on 2027-01-01 by exercising the version-comparison cells untimed:
without the five variables every cell of `b_aa` and `b_compare` stops in its
first slot ("thread environment differs"). A dry run cannot show this,
because it launches no child.

## Corrected in `ws3-integrated-1` before these rows can run

Found by the sheet's independent confirmation (2027-01-01). Both concerned
the registered protocol `ws3-integrated-1`. The maintainer approved the
correction (fiftieth message of 2027-01-01), and it is registered at
`6d477afb2`. No record existed under the protocol before.

1. Thread count. `workloads.R` line 104 required 24 DuckDB threads on the
   snapshot's connection, and `protocol.md` asks for affinity `0xFFFF` and
   "default 24" together. DuckDB's default follows the process mask: 24
   unmasked, 16 under `0xFFFF`. Under the night runner both rows would be
   refused in their first slot. The exercises of that morning ran unmasked
   and could not show it.
2. Sidecar names. Line 241 wrote `slot_<process id>.csv`. Windows reuses
   process ids within a window (the gate calibration did, twice), so a later
   slot can silently overwrite an earlier one, and the shared checker would
   not notice.

The correction: the check at 16 with the matching sentence in `protocol.md`,
and one sidecar per harness slot number, `slot_<n>.csv`, that refuses to
overwrite (an untimed exercise has no slot number and falls back to its
process id). The registered folder equals the draft, file by file. Both arms
of all eight cells ran through the registered folder under the mask `0xFFFF`
on the candidate `ebc9cb24` and on v0.2.2, untimed, with equal work labels.
Every exercise for a night row runs under that mask.

## Settings still open

| Setting | State |
| --- | --- |
| `candidate`, `candidate-library` | `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6` and `<home>/ledgr-wt/ws3-ws9-env/lib-ebc9cb24` (release lead's updates 100 and 103); installed with `SOURCE_COMMIT.txt`. If qualification changes the commit: install, both label checks and the precheck again |
| all others | in place; the verified-opening registry carries digests under the confirmed content rule (`5117f2abc`) |

## Before the launch

1. The maintainer's go-ahead and the release lead's numbered update.
2. The Schur repeat passed and the host restored.
3. Each registered protocol folder equal to its draft under
   `dev/audit/ws3_ws9/protocol_draft` (`ws9-schur-1`,
   `ws9-verified-open-1`, `ws3-integrated-1`), no difference allowed.
4. Work labels, untimed, on the candidate, each exercise under the
   environment above AND with its process masked to `0xFFFF` as the runner
   masks itself: the ten Cut 43 cells equal to the calibration record
   (`cut43_gate/label_check.R`); the eight version-comparison cells equal
   between v0.2.2 and the candidate (`tools/run_workloads.R` on both arms,
   with `first=<pinned library>` and a sidecar folder). The words
   `LABELS_EQUAL` must be read in the output: `label_check.R` and
   `record_labels.R` print a mismatch and still exit 0.
5. One standalone verified-opening preflight on the registry (15 to 20
   seconds); the night rows run their own fresh preflight.
6. The Cut 43 precheck capture, by day, and the independent statement that
   the calibration of 2026-12-31 still applies (section "Cut 43
   declaration").
7. A dry run before 22:00. It counts only if `actions.csv` says "dry-run;
   read-only probes" and every step verdict is `dry_run_pass`.
8. Host: no R, editor kernel, Quarto or container process; mains power;
   plan Balanced; free memory above 8 GiB and free disk above 20 GiB on the
   report drive; sleep and updates off.
9. No runner call at or after the window opens except the launch itself.

## Cut 43 declaration

Source: `record_declarations.md`, section B (audit branch), and the
pre-launch list of `wiring_report.md`, items 1 and 5. The gate row itself
runs the harness, the shared checker and the gate script; it does not
capture the declaration. The capture is `night/declare.R`, unchanged, run
by the operator as plain commands. No new script.

| When | What | Command |
| --- | --- | --- |
| By day, shared mode, after the candidate is installed | Precheck: resolves both commits, exports both archives and compares them with the trees, records compiler, library, registry and store identities. 38 seconds at the calibration | `$env:LEDGR_DECLARE_COMMAND = 'precheck'`, then `Rscript --vanilla dev/audit/ws3_ws9/night/declare.R <user library> <Cut 43 registry> <root of this checkout> 1c07054f87229dcc99bc8fdce5f94f2b55b6da3a <candidate> <records>/gate-precheck.csv <active plan> <affinity of the window> retained <report>/cut43_gate/window precheck` |
| By day | The operator reads the precheck file and gives the release lead its SHA-256 | `Get-FileHash` |
| By day | Independent statement that the calibration still applies: same base trees, six harness files, four protocol files, registry bytes and stores, R, compiler, dependency versions and locations, thread and debug variables, host. Compared between the calibration's declaration and the precheck | release lead |
| In the window, after the environment lines and before the runner call | Window capture: verifies the Git inputs against the precheck, records the exact launch command of the gate's harness call, the label, the output folder and the attempt it will reserve. Under a minute | `[Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF`; `$env:LEDGR_DECLARE_COMMAND = '"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/bench/timing/runner.R --protocol=dev/bench/timing/protocols/cut43-diagnostic-records-1 --base=1c07054f87229dcc99bc8fdce5f94f2b55b6da3a --candidate=<candidate> --label=retained --out=<report>/cut43_gate/window'`; then `Rscript --vanilla dev/audit/ws3_ws9/night/declare.R <same first five arguments> <records>/gate-declaration.csv <active plan> 65535 retained <report>/cut43_gate/window window <records>/gate-precheck.csv`; then `Remove-Item Env:LEDGR_DECLARE_COMMAND` |
| In the morning | Binding check: the captured command, label, output folder and attempt against the gate's `session.csv` (the session records the output folder's name, `window`, as its label; the command line's label is `retained`) | by hand, as in `record_declarations.md`, section A |

`<records>` is a folder beside the report folder, not inside the gate row's
output folder. Create it before the capture; `declare.R` does not. The
capture files hold store paths and the host name and stay local.

`declare.R` does not inventory the ten frozen files (six harness files,
four protocol files). Compare their SHA-256 separately with the frozen
copies in the calibration attempt (`<calibration attempt>/harness` and
`/protocol`); the result belongs to the applicability statement.

The binding check compares the command token by token after parsing: the
captured string quotes the executable, and section A's form quotes
differently.

Two differences from the calibration, stated plainly:

- At the calibration the driver captured after it had switched the power
  plan. Here the capture runs before the runner call, so the plan is still
  Balanced; the capture records the plan that is active at that moment. The
  runner switches the plan afterwards and records it in `actions.csv`, and
  the harness samples the plan in every slot.
- The window is masked to `0xFFFF` by the operator's line before the
  capture, so that the capture sees the same DuckDB default (16 threads) as
  the calibration's window capture. The runner masks itself again. The
  launch window stays masked after the runner ends, so the restoration
  check reads a fresh process's affinity from a shell opened independently
  of it.

Maintainer dispositions that existed for the calibration only ("None of
these acceptances applies to the gate window in B",
`record_declarations.md`). The maintainer accepted the five limits for the
gate run on the release candidate, for this run only (fiftieth message of
2027-01-01, item 2). The evening's window capture must match the
calibration statement, and the work labels must be equal before any gate
result is read. His words for the calibration:

1. Native binary: "I explicitly accept the disclosed limitation that the
   frozen harness does not record a digest of the compiled native binary
   actually loaded, specifically for the fixed-baseline A/A calibration on
   `1c07054f8`."
2. Dependencies: "Accept the pre-window dependency versions and resolved
   library locations, with the disclosed limitation that actual loading
   inside every timed process is not independently observed."
3. Archives: "Accept the pre-window archive-against-tree verification,
   recorded Git and attribute identities and associated checks, with the
   disclosed limitation that the frozen runner's own archive contents are
   not independently observed."
4. Capture placement: "Accept declaration capture inside the exclusive
   period before installation and outside the measured slots." For the gate
   window it would read: inside the exclusive period, before the runner
   call, with the power plan recorded as it is at that moment.
5. Checkers: "Retain all three post-run checks and their failure
   propagation." At night the shared checker and the gate script run inside
   the row; the third, `record_labels.R`, runs in the morning by hand and
   its printed verdict is read.

No declaration capture exists for the other six rows. They bind to the
candidate they measure; no reuse across commits is claimed for them here.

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

Before any row is relied on:

1. Sidecar completeness. `b_aa`: 48 files `slot_<n>.csv` in
   `<report>/b_aa/observations`, one per slot of `raw.csv`; `b_compare`:
   128. Each names DuckDB 2.0.0, TTR 0.24.4, 16 threads, the five thread
   variables at 1 and debug off. The gate row: the gate script checks its
   own sidecars; the verified-opening rows: the pair checker reads
   `<attempt>/observations`.
2. Checker replay. Each harness row's shared checker is run again on its
   attempt folder and must print the same verdict as in the row's log; the
   gate script and the pair checker likewise.
3. Labels. `cut43_gate/record_labels.R <attempt>/raw.csv <calibration
   raw.csv> <out csv>` must print `LABELS_EQUAL`; its exit status is not a
   verdict.
4. Verified-opening receipts: each attempt folder holds
   `preflight-receipt.rds`.
5. The Cut 43 binding check of the table above.
6. Then the approved rules: the noise margin (thirty-third message,
   decision 5), the reinstatement triggers of the run sheet, the Schur
   clock (decision 6).
