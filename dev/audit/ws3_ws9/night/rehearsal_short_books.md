# Short-book row as a rehearsal: sheet and launch

REHEARSAL. No output of this run is campaign evidence, and none enters a
record. Approved by the maintainer (fifty-fifth message, release lead's
update 111, item 3): one exclusive rehearsal of the short-book row, one
attempt, after the Schur rehearsal has passed and the host is restored. It
opens only by the release lead's numbered update. A failure stops and goes
back to the maintainer.

Why: the paired harness refuses in shared mode, so no daytime trial has run
this row's 16 slots through the harness and into its tail in one chain.

## Sheet

`rehearsal_short_books.csv`: the header and the `short_book_split` line of
`campaign.csv`, byte for byte. Estimate 35 minutes, maximum 60. Registered
protocol `ws3-short-split-1`; v0.2.2 against the release candidate
`ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`. The candidate is named on the
launch line; it is not this checkout's commit.

## Launch

This checkout at the confirmed commit, working tree clean. Started as one
on-demand Windows scheduled task, in the way `campaign_launch.md` describes
for the campaign (maintainer's decision of 2027-01-01: "yes"), so that this
way of starting carries one real exclusive run before the campaign. The task
runs the operator-held launcher file `short-books-rehearsal-launch.ps1`,
which holds exactly: the environment lines of `night1_launch.md`, section
"Launch" (debug off, the five thread variables at 1, `R_LIBS` cleared), the
line `campaign_launch.md` adds, then this ONE line:

```
& 'C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe' dev/audit/ws3_ws9/night/night.R --plan=dev/audit/ws3_ws9/night/rehearsal_short_books.csv --report=E:/ledgr-tmp/night-prep/rehearsal-short-books-2027-01-01/run-1 --until=2027-01-02T12:00:00 --set candidate=ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6 --set candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-ebc9cb24 --set short-base-library=<home>/ledgr-wt/ws3-ws9-env/lib-v0.2.2 --set duckdb-2.0.0-lib=<home>/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0
```

The report folder is new. With `--until` the first call without `--dry-run`
is the one attempt. The dry run is the same call with `--dry-run
--now=<local time> --simulate=host_check:pass` and its own report folder.

## Before

- The release lead's numbered update; the Schur rehearsal passed and the
  host restored (plan Balanced, no process of that run left).
- No R, editor kernel, Quarto, Codex or container process on the host.
- Registered `ws3-short-split-1` equal to its draft under `protocol_draft`.
- The dry run, confirmed dry.

## After, to read

Read: completion, the verdict in `steps.csv` (`pass` expected; read it even
when the runner exits 0), `not_reached.csv` empty, the slot count (16 slots
ok in the paired record), the eight commands' exit lines, wall time of the
row and of each command against 35, the guard line (peak memory, lowest
free). Restoration by hand: plan Balanced, a fresh process's affinity
16777215, no surviving process.

Do NOT read: ratios, medians or any timing comparison between the arms. The
checker's verdict word is read, its numbers are not.
