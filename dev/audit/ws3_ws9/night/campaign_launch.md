# Both campaigns in one launch: sheet and launch

NOT AUTHORIZED. Each binding campaign needs the maintainer's explicit
go-ahead and the release lead's numbered update. This note replaces the
launch section of `night1_launch.md`; that note's sections "Environment, row
by row", "Cut 43 declaration" and "In the morning" still apply as written.

## Sheet

`campaign.csv`, 15 rows, one launch, one report folder. Estimates 558
minutes, maxima 1,234. Header as in `night2.csv` (with the comment column).

| Order | Row | Campaign | Estimate / maximum | Taken from | Differs from its source line in |
| --- | --- | --- | --- | --- | --- |
| 1 to 7 | `cut43_gate`, `schur_fold`, `verified_open_calibration`, `verified_open_comparison`, `verified_open_v2`, `b_aa`, `b_compare` | as before, except `b_aa` | 257 / 514 together | `night1_no_memory.csv` | an empty comment field appended; `b_aa` campaign `B_calibration` -> `B`, so that a failed or missed calibration also stops `b_compare` |
| 8 | `sharadar_grids` | E | 70 / 228 | `night2.csv` | estimate 114 -> 70 |
| 9 | `synthetic_grids_remaining` | E (was D_remaining) | 4 / 12 (the PENDING row had 4 / 8) | new text | the PENDING text is replaced by the private profile pair: `measure_private/grid-phases.R` profile, then check against `sharadar_grids`' first record; the maximum rose from 8 to 12 |
| 10 | `synthetic_grids` | D | 170 / 260 | `night2.csv` | protocol path: draft folder -> registered `dev/bench/timing/protocols/ws3-assembly-1` (five places); estimate 94 -> 170 and maximum 188 -> 260 |
| 11 | `reads` | G | 6 / 50 | `night2.csv` | estimate 25 -> 6 |
| 12 | `walk_forward` | F | 2 / 40 | `night2.csv` | estimate 20 -> 2 |
| 13 | `reconstruction_peak` | G | 1 / 40 | `night2.csv` | estimate 20 -> 1 |
| 14 | `reads_private` | G_private | 13 / 30 | `night2.csv` | estimate 15 -> 13 |
| 15 | `short_book_split` | C | 35 / 60 | `night2.csv` | protocol path: draft folder -> registered `dev/bench/timing/protocols/ws3-short-split-1` (two places); estimate 30 -> 35 |

Every other byte of a row is its source line. The new estimates are the
shared-mode trials of 2027-01-01 on the candidate, rounded up. Two maxima
changed: the profile pair's (8 -> 12, a new row) and `synthetic_grids`'
(188 -> 260). The maintainer allowed the latter on 2027-01-01 ("I allow the
higher grid limit"): the row's fifteen 1,000-candidate runs alone measured
124 minutes under shared load (one worker 783 s, two 431 s, four 271 s, five
of each), the whole row about 167. Minute figures inside the comment column
are the budget paper's bookings, not these estimates.

With the end time of noon all maxima (20 h 34 min) fit if the launch starts
by 15:26. Later launches still run everything on the estimates (9 h 18 min);
the fit rule then refuses rows only if earlier rows ran long.

Not on the sheet: `sampler_neutrality`, its compatibility record, `h1_record`
and Q11's separate phase and workspace evidence (deferred by the maintainer
to a later memory session, fifty-fifth message), and `walk_forward_private`
(the driver's independent fill reference is being extended; the row joins
only after that is confirmed).

`sharadar_grids`: the first complete run of this row in the campaign launch
is BINDING, designated in advance by the maintainer (fifty-fifth message).
The two trials of 2027-01-01 (100 and 1,000 candidates) stay trials.

What the later memory session needs, for the record only: an observer bound
to harness slots (neutrality: five unsampled references, then four
alternating runs; compatibility: a 16-slot same-build record); H1's installs
with the private adapter on both arms, its input build per arm, state files,
qualification commands, three sustained controls, registration and a night
row; and workspace instrumentation for the reconstruction row that separates
retained output growth from reconstruction memory.

Order rules that must survive any edit: `reconstruction_peak` after `reads`
(it reads their manifests; same campaign, so a failed `reads` blocks it);
`synthetic_grids_remaining` after `sharadar_grids` in the same campaign (it
reads `<report>/sharadar_grids/regular.rds` and `results/n10_w1_r1.rds`).

## Runner

`night.R` as merged into this branch from `fix/night-until` (`4723a51e7`,
confirmed by the release lead, update 108). Every launch gives
`--until=2027-01-02T12:00:00` once, as plain local time. With it a launch
may start at any hour; a row starts only if its maximum ends by that time;
a row that does not fit also blocks the later rows of its campaign. The
preflight checks the whole sheet, including rows that are later skipped.

## Launch

This checkout at the confirmed commit, working tree clean. The three steps
below are held, exactly as written here, by the operator-held launcher file
`campaign-launch.ps1`, which the release lead checked line by line against
this note.

How it is started (maintainer's decision of 2027-01-01, "scheduler", on the
condition that the short-book rehearsal has passed the same way): as ONE
on-demand Windows scheduled task that runs the launcher file. The task is
registered by the operator-held `campaign-task.ps1` with priority 4 (normal;
the scheduler's default 7 lowers processor, disk and memory priority),
interactive logon of the logged-on user with normal rights, no time limit,
no battery or idle condition, one instance, no restart and no trigger; its
console is copied to a log file. It is started once with
`Start-ScheduledTask` and removed after the run. Tested on 2027-01-01 with
the launcher's dry-run switch: the task's process hangs below the Windows
service host, not below the editor or an agent's shell, runs at Normal
priority with an R child at Normal, and outlived its starting call by eleven
minutes until it ended by itself.

Equivalent, if the maintainer is at the computer: one fresh PowerShell
window outside the editor, running the launcher file or pasting its lines.
A start from an agent's session is ruled out: a process started that way was
reaped within minutes in a test, and no such process is known to survive
the length of this run.

Earliest start: the runner refuses an end time more than 24 hours ahead, so
with `--until=2027-01-02T12:00:00` no launch can start before 12:00 on
2027-01-01.

1. The environment lines of `night1_launch.md`, section "Launch", and with
   the line that clears `R_LIBS` also:
   `Remove-Item Env:LEDGR_MEASURE_CHILD, Env:LEDGR_MEASURE_VERBOSE -ErrorAction SilentlyContinue`
   (the private drivers read both).
2. The Cut 43 window capture of `night1_launch.md`, section "Cut 43
   declaration", with this launch's report folder. The precheck capture is
   taken again by day after this branch's last commit, and its SHA-256 goes
   to the release lead for the applicability statement.
3. The runner call, ONE line:

```
& 'C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe' dev/audit/ws3_ws9/night/night.R --plan=dev/audit/ws3_ws9/night/campaign.csv --report=E:/ledgr-tmp/night-prep/campaign-<date>/run-1 --until=2027-01-02T12:00:00 --set candidate=ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6 --set candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-ebc9cb24 --set reads-library=<home>/ledgr-wt/ws3-ws9-env/lib-ebc9cb24 --set short-base-library=<home>/ledgr-wt/ws3-ws9-env/lib-v0.2.2 --set duckdb-2.0.0-lib=<home>/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0 --set cut43-inputs=<Cut 43 gate registry, operator-held local file> --set cut43-aa-record=E:/ledgr-tmp/ws3-ws9-cut64-base/aa/attempt-1 --set cut43-aa-observations=E:/ledgr-tmp/ws3-ws9-cut64-base/aa-observations --set cut33-inputs=<verified-opening registry, operator-held local file> --set v2-duckdb=2.0.1 --set aa-shape-cell=run_10x7200 --set cut56-dependency-library=<the user library of the environment lines> --set cut56-base-library=<provisioned Cut 56 base library> --set cut56-candidate-library=<provisioned candidate library> --set grid-descriptor=<operator-held file> --set grid-descriptor-5y=<operator-held file> --set grid-10=<operator-held file, the 10-candidate grid of the full-history window> --set reads-descriptor=<operator-held file> --set reads-largest-descriptor=<operator-held file>
```

The candidate `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6` is the product commit
under measurement. It is NOT this checkout's commit: this checkout is the
campaign branch, which carries the runner, the sheets and the protocols.

`grid-10` is exactly the 10-candidate grid file that `grid-descriptor` (the
full-history window) selects; the profile pair is checked against a record
made with that file. Quote every `--set` value that contains a space. The
report folder must not exist, or must be empty.

The dry run is the same call with `--dry-run --now=<local time>
--simulate=host_check:pass` and its own report folder. It counts only if
`actions.csv` says "dry-run; read-only probes", every verdict is
`dry_run_pass` and the "plan inputs" line observes `pass`.

The two Cut 56 libraries are provisioned installs (`tools/cut56_manifest.R`);
an ordinary install of the same commit fails the row's preflight.

If the window is closed during the run, the runner dies without its final
step: no report files, the power plan stays on High performance, nothing
restarts. Recovery is by hand, from this checkout's root:
`& 'C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe' dev/audit/ws3_ws9/night/restore_plan.R`,
then a process list.
A closed window is an ended attempt, not a reason for a second launch.

## Before the launch

As `night1_launch.md`, section "Before the launch", with these changes:

- Item 3, registered folder equal to its draft: now also `ws3-assembly-1`
  and `ws3-short-split-1`.
- Item 4, work labels under the mask: also the assembly cells on both
  provisioned libraries and the short-book cell on both arms.
- Item 7, the dry run: at any hour, with `--until`.
- Disk: at least 150 GiB free on the report drive before the launch.
  `sharadar_grids` alone leaves four store copies per run, about 58 GiB for
  its 24 runs. The runner's 20 GiB floor is checked before a row, not during
  it.
- `short_book_split` refuses from a checkout with LF files (its helper pin
  is the digest of the CRLF bytes). This checkout is CRLF.

## What no daytime trial has shown

Rows that use the paired harness refuse in shared mode, because the
harness's own host admission needs the power plan of the window. Their
workloads, checkers and tails were exercised separately, not as one chain:
`cut43_gate`, `verified_open_calibration`, `verified_open_comparison`, `b_aa`,
`b_compare`, `short_book_split`, and the paired part of `synthetic_grids`.
Their first run under the night runner is the binding one, with one attempt.

## Store copies: what may be deleted, and when

Nothing is deleted before the morning checks are done and their results are
with the release lead. Then, and only these, by the operator:

| Row | May be deleted | Why they are not evidence |
| --- | --- | --- |
| `sharadar_grids` | `<report>/sharadar_grids/results/grid-*.duckdb` (this pattern includes `grid-qualification-*.duckdb`) and the folders `results/temp-<n>/` | Disposable copies of the sealed store that each run, the schedule's validation and the check open; four per run, about 58 GiB. The sealed original is unchanged and named by the descriptor |
| `synthetic_grids_remaining` | `<report>/synthetic_grids_remaining/profiles/grid-*.duckdb` and `profiles/temp<n>/` | The same kind of copy, seven at the trial of 2027-01-01 |
| `reads_private` | the folders `<report>/reads_private/results/temp-<n>/` | Each holds one disposable copy (`lifecycle.duckdb` or `reader.duckdb`), 30 in all |

Everything else in these three trees stays: every `.rds` record with its
`.launch.csv`, `.csv`, `.sha256`, `.stdout.log` and `.stderr.log`, the `driver.*.log`
files, `expected.csv`, the descriptors the row wrote (`regular.rds`,
`five-year.rds`), `aggregate.csv`, the profiles' `.Rprof`, `.phases.csv` and
`.functions.csv`, and the runner's `command-<n>.log` files. The trees stay
private after the deletion as before.

## Reading the results

- Night 1 rows: `night1_launch.md`, section "In the morning".
- `synthetic_grids`: if the assembly check reports a ratio above the bound,
  the row stops before its last command. Run `tools/cut56_summary.R
  <report>/synthetic_grids/observations` by hand the next morning on the
  kept files; the check's verdict stays as it is.
- `sharadar_grids`, `synthetic_grids_remaining`, `reads_private`: the whole
  result tree of each is private. Read only `steps.csv`, `actions.csv`,
  `not_reached.csv`, the fixed labels in the per-command logs (`PASS` or
  `REFUSE <reason>`), `sharadar_grids/aggregate.csv`, and for
  `reads_private` each run's clock file through `night/read_private_clocks.R`.
  Nothing else below these folders is opened by an agent.
