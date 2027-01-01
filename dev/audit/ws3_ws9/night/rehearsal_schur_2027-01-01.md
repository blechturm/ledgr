# Schur repeat, 2027-01-01: sheet and launch

REHEARSAL. No output of this run is campaign evidence, and none enters a
record. Authorized by the maintainer's forty-fifth message, section 2: one
repeat of the interrupted Schur row, one attempt; any failure returns to
him. Its start time follows the fifty-fourth message: as soon as preparation
is ready and the maintainer releases the computer, no longer 22:00. It opens
only by the release lead's numbered update, and only on the confirmed
runner, which is now `night.R` as merged from `fix/night-until` (`4723a51e7`,
update 108) and needs `--until`.

## Sheet

`rehearsal_schur_2027-01-01.csv`: the header and the `schur_fold` row of
`night1.csv`, byte for byte. Estimate 12 minutes, maximum 24. Same stand-in
candidate and inputs as on 2026-12-31: the integrated tree
`5bec69a3e7e5846789bbb221d46d12dae865450d` against the Schur base
`19c05266c99693b8524e58fd34af0d61e86d17bb`.

## Launch

From the root of this checkout at the confirmed runner commit, working tree
clean, directly, with no R process as parent and no wrapper script:

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/night.R
  --plan=dev/audit/ws3_ws9/night/rehearsal_schur_2027-01-01.csv
  --report=E:/ledgr-tmp/night-prep/rehearsal-schur-2027-01-01/run-1
  --until=2027-01-02T12:00:00
  --set candidate=5bec69a3e7e5846789bbb221d46d12dae865450d
  --set candidate-library=<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3
```

One line when pasted. The report folder is new. The record of 2026-12-31
(`E:/ledgr-tmp/night-prep/rehearsal-2026-12-31/run-1`) stays unchanged.
With `--until` a runner call without `--dry-run` is a live launch at any
hour: after the numbered update, the first such call is the one attempt.

## Before

- The release lead's numbered update.
- No R, editor kernel, Quarto or container process on the host; plan
  Balanced.
- Registered `ws9-schur-1` equal to its draft under `protocol_draft`.
- A dry run before the update opens the period, with `--dry-run
  --now=<local time> --simulate=host_check:pass`, the same `--until` and its
  own report folder. It counts only if
  `actions.csv` says "dry-run; read-only probes" and the step verdict is
  `dry_run_pass`.

## After, to confirm

- `steps.csv`: `schur_fold` verdict `pass`, exit 0, and no guard stop.
  `not_reached.csv` empty. Read both even when the runner exits 0.
- All 32 slots of the paired command recorded as ok, then the checker, the
  parent measurement and its check: four commands, four `command-<n>.log`.
- The expected work: the checker's pass on the paired record and the
  Schur check's pass on the observations.
- Restoration read by hand: plan Balanced, a fresh process's affinity
  16777215, no surviving process of the run.
- Wall time of the row against 12, and of each command.
