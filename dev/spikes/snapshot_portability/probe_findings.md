# Which file supplies the rows behind a run?

Role: record, prerequisite probe for WS11.
Status: working evidence, 2026-12-21.
Authority: non-binding observations of the current package.

Windows, R 4.6.1, DuckDB 2.0.1, installed
ledgr 0.3.0 at Cut 50 (`b9fa01ad`, package unchanged at `7b9393cc`).
Run `Rscript --vanilla dev/spikes/snapshot_portability/probe.R` with that
build, `callr` and `LEDGR_INTERNAL_DEBUG=1`. The [probe](probe.R) uses
temporary synthetic stores. Each copy inspection, reconstruction case and
calendar read starts in a fresh R process. The warm case verifies and then
damages the source within that process. The JSON checks run in the parent.
Reported errors are observations. Exit zero means the probe ran.

## A verified copy still depends on the old path

One share of AAA, 1,000 cash, zero costs, closes 10, 11, 12. The order
fills at 11. The original shows DONE, equity 1,000 / 1,000 / 1,001 and
three explanation rows. Close, copy to a new directory and rename.
The verified root matches, the run lists and its handle opens in all cases.

| What remains at the author's path | What the recipient sees |
| --- | --- |
| Original | The same values as above |
| Nothing | Completion, equity, fills and explanation raise `duckdb_error`. Reconstruction also fails and leaves equity intact. |
| Another sealed `study`, prices 40, 11, 42 | Completion and explanation raise `ledgr_diagnostic_corrupt`. Equity and fill price still agree. |

Changing only the last price in an earlier control left all four displayed
checks looking right. A passing comparison with the old file reachable
cannot establish independence. The code replaces one of two paths on open
(`R/run-store.R:1175`, `R/backtest-handle.R:186-195`).

## A valid seal can belong to the wrong run

The setup follows `tests/testthat/test-result-reads-and-explanations.R:205-223`.
The split run and its handle use internal constructors. Recovery uses
the exported `ledgr_state_reconstruct()`. With its real source the ending
equity stays 1,001. With no source, recovery refuses without changing it,
but even equity and bar-native fills raise `duckdb_error`. With the other
valid `study` at that path, recovery returns **1,031** and a new connection
reads **1,031**. The execution price stayed 11. The new mark of 42 accounts
for the difference. See `R/derived-state.R:30-48,201-209`.

## Two different verification boundaries

- **Cold read.** In a separate declared-session run, change only the session
  close for January 7 by SQL after closing the file. Reopen with
  `verify = FALSE` in a fresh process. `ledgr_run_fills()` now reports
  17:00 UTC instead of 16:00 for `recording_pulse_ts_utc`. Forced open
  rejects the same file with `ledgr_invalid_snapshot`. This is a derived
  field separate from the booked execution time (`R/execution-timing.R:157-177`).
- **Warm recovery.** Verify a separate source, close it and change the last
  bar to 42 by SQL without changing the root. Recovery in that process writes
  1,031. Cold recovery refuses with `LEDGR_SNAPSHOT_CORRUPTED` and leaves
  1,031 in place. The [accepted trust boundary](../../../inst/design/rfc/rfc_snapshot_verification_policy_v0_2_2_synthesis.md#33-trust-boundary)
  explicitly excludes external edits after proof. Stronger protection here
  would change policy. The valid replacement above needs no such edit.

## Rehashing decoded JSON would reject valid runs

Six run IDs cover six shapes of one unused parameter. Recomputing `config_hash`
after `ledgr_json_read_config()` matched for the scalar, numeric pair, named
list and nested list. It differed for `list(1L)` and `list(1L, 2.1)`. The
original rows were untouched. See `R/config-canonical-json.R:19-24,75-80`.
This rules out a blanket comparison using that decoder.

This is single-host evidence. It does not certify a cross-machine handoff,
prove exact equality of full explanation tables or measure verification cost.
