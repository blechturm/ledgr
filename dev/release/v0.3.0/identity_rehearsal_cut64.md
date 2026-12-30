# Terminal identity comparison: rehearsal on the Cut 64 candidate

Date: 2026-12-30, 03:03 (machine clock). Run by the release lead in a
shared slot. **Diagnostic only:** no `--accept`, the pin untouched, no
reference changed. It is a rehearsal of the LDG-3463 tooling and an early
look at Cut 64's identity impact. It is not the LDG-3463 record, which
binds the exact integrated commit.

## Run

| | |
|---|---|
| Tree | clean clone of `candidate/v0.3.0-cut64` at `ab5e0794d` (the qualified tree; store schema 137, diagnostic codec rule 4) |
| Command | `Rscript --vanilla <clone>/dev/bench/v0_2_2_long_window_regression/run_release.R --release terminal <clone> <out>`, `LEDGR_INTERNAL_DEBUG=1` |
| Duration | 45 seconds after the clone |
| Pin blob before and after | `f2563a8c7822d37390eaf62149a9eda002f3ed49` both; working tree clean |
| Exit | 1, as expected: the strict oracle refuses on identity paths |
| Outputs | `E:/ledgr-tmp/c64-identity/` (`driver.log`, `run.log`, `out/`) |

## Result

- **The identity differences are the same 25 paths as before Cut 64,** with
  the same old and new value on every path: `terminal_diff.csv` of this run
  equals the committed diff of the LDG-3462 diagnostic run
  (`dev/audit/ws134/diagnostic/terminal_diff.csv` on `fix/ws134-ws13-prep`,
  taken on `f305e6fc`) row for row.
- **Cut 64 adds no identity path and changes none** in this fixture: the
  format step (LDG-3449), the rate rule (LDG-3448) and the membership proof
  (LDG-3458) leave snapshot, configuration, feature-set, strategy and
  risk-chain identities where they were.
- **Economics as before:** interruption at 1998-07-17 fails with no partial
  output; exact reopen and restart with 678 events, 504 equity rows and
  17,017 diagnostics, the figures of the earlier run.

## Limits

- One fixture (504 sessions, 30 instruments). It does not exercise sweeps,
  walk-forward or promotion.
- The 25 paths are still not attributed field by field; that is LDG-3463.
- A later change to the candidate (the history-read correction, if
  authorized) needs the comparison repeated; it takes a minute.
