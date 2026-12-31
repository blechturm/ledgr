# Baseline calibration on 1c07054f8: record of the one attempt (valid)

Record of the A/A calibration of the accepted baseline `1c07054f8` against
itself, run in the exclusive period of 2026-12-31 (release lead's update 73
on the plan branch, `8c0f3889b`; maintainer's twenty-sixth message). One
attempt, completed, valid. Nothing was retried. The declaration this record
answers is section A of `record_declarations.md`.

An A/A record states validity and noise only. It is never gate evidence.

## Attempt

| Item | Value |
| --- | --- |
| Driver | `dev/audit/ws3_ws9/cut43_gate/run-aa.ps1` at `cbef7846d`, real mode; working copy compared with that commit immediately before the precheck (home substitution only) |
| Precheck | 00:23:53 to 00:24:32, exit 0; file byte-identical to the precheck of 2026-12-30 21:12; SHA-256 `BFC9FB06BC1B06DA9C0A226C1AA69559DDE9C44E886D048039B63C2E5BF7EC8A`, bound to the window by `-PrecheckSha256` |
| Window (local) | 00:25:34 to 01:37:04, 71.5 of the 90 booked minutes |
| Runner | up 00:25:47; measurement 00:26:59 to 01:36:53; 160 of 160 slots ok; exit 0; the minute-85 stop was not reached |
| Console | `PLAN_SAVED 381b4222-...`, `PLAN_RESTORED 381b4222-...`, `CALIBRATION_COMPLETED`; exit 0 |
| Status file | stage `completed`; `runner_exit` 0; `exit_code` 0; plan before and after `381b4222-...` (Balanced) |
| Session | protocol `cut43-diagnostic-records-1`, label `aa`, attempt 1, mode `aa`, status `complete`, inputs verified at start and end, both arms `1c07054f8` with equal product tree ids, root affinity 65535, plan `8c5e7fda-...` (High performance) |
| Declaration | in-window capture written 00:25; the driver's identity check between capture, bound precheck and session passed |

## Checker results

Each checker exited 0 with empty stderr.

**Shared checker** (`dev/bench/timing/check.R --aa`): `A/A VALID`. Eight
candidate and eight base slots per cell; every cell within margin.

| Cell | Clock | Median candidate (s) | Median base (s) | Ratio |
| --- | --- | ---: | ---: | ---: |
| run_sharadar_long | run | 10.9820 | 10.9810 | 1.0001 |
| run_sharadar_short | run | 7.4820 | 7.5978 | 0.9848 |
| run_dense | run | 1.4670 | 1.4592 | 1.0054 |
| sweep_sharadar_short | sweep | 7.9905 | 7.9680 | 1.0028 |
| sweep_dense | sweep | 2.1278 | 2.1369 | 0.9957 |
| run_sharadar_long_unscheduled | run | 23.6648 | 23.7044 | 0.9983 |
| read_full_unscheduled | first | 2.9937 | 2.9983 | 0.9985 |
| read_history_unscheduled | first | 3.6694 | 3.6679 | 1.0004 |
| read_point_unscheduled | first | 1.5888 | 1.6072 | 0.9886 |
| read_full_scheduled | first | 0.7598 | 0.7728 | 0.9831 |

**Cut 43 gates** (`gates.R`): `CUT43_AA_RECORDED`; `host: this window CLEAR,
A/A window CLEAR`. All ten gate rows carry the result `A/A`. The four ratio
rows read 0.9955, 0.9999, 0.9985 and 1.0004. No recorded cell is slower
beyond noise.

| Recorded cell | Change (ms) | Noise (ms) |
| --- | ---: | ---: |
| run_sharadar_long | 5.6 | 62.6 |
| run_sharadar_short | 49.8 | 115.0 |
| run_dense | 15.1 | 26.4 |
| sweep_sharadar_short | 23.6 | 55.7 |
| sweep_dense | -8.8 | 15.3 |
| run_sharadar_long_unscheduled | -31.7 | 82.5 |

**Work labels** (`record_labels.R`): `LABELS_EQUAL 10 of 10 cells; 0 cells
of the A/A record not in this record`; one label per cell.

## Manual check, 01:37

Active plan Balanced, read with the operating system's tool. A fresh
process reports affinity 16777215 (all 24 logical processors); the 0xFFFF
mask was set on the driver process only, restored and read back before it
ended. No R, Rscript or ark process on the host. The baseline checkout is
clean and detached at `1c07054f8`.

## Record location and digests

The record stays local and unchanged in `E:/ledgr-tmp/ws3-ws9-cut64-base/`.
It names private store paths and is not committed.

| File | SHA-256 |
| --- | --- |
| `aa-precheck.csv` | `bfc9fb06bc1b06da9c0a226c1aa69559dde9c44e886d048039b63c2e5bf7ec8a` |
| `aa-declaration.csv` | `ca299964a57d3a81dddde8cf82b206dab1fec6de7d039c027fa31f30b53e41e3` |
| `aa/attempt-1/raw.csv` | `039390c3eefd877c5356bdb6f91898784e6253a95871f1d23bc5b2dd83f95d6e` |
| `aa/attempt-1/session.csv` | `c33232ac6839e739d46ddcd37e7941083ea71d2789c142608475f21d45bed9cf` |
| `aa/attempt-1/host.csv` | `8c856d1b696476cb06e9606d1acecf5cbb6c0ba7f147eda703dbcc48fb6a14fc` |

The precheck files of 21:12 are kept unchanged in
`E:/ledgr-tmp/ws3-ws9-cut64-base-precheck-2112/`.

## Limits

- Accepted by the maintainer for this calibration only (seventeenth and
  twentieth messages): the frozen harness records no digest of the loaded
  native binary, and the four adequacy points do not carry to other
  comparisons or builds.
- Reuse in a campaign night holds only while the invalidation set of
  section A of `record_declarations.md` has not fired.
- Not exercised, because not reached: the timeout path. Two notes on it
  stand from the driver's review: the tree stop also ends tree members
  born after the enumeration, and the timeout verdict label is written to
  the console only.
