# Cut 29 measuring probe (2026-11-29)

Input for the Cut 29 entry in `tickets.yml` (measured_input (a) to (c)). Not
evidence: LDG-3294 and LDG-3296 re-record what they rely on.

All scripts ran on the installed release head (the `ci-lint-repair` build,
`464ea74f`, whose R/ equals `48a68e7c` up to layout), from a neutral working
directory. Each script prepends that library path
(`C:/Users/maxth/ledgr-wt/cut28-scratch/lib-ci`); point it at any installed
build to rerun.

| Script | Output | What it shows |
| --- | --- | --- |
| `snap_cost.R` | `out/snap_cost.txt` | build and seal, reopen, and file-copy times of a small snapshot |
| `fixture_probe.R` | `out/fixture_probe.txt` | a copy keeps snapshot ID and hash; runs on two copies are identical; runs are written into the snapshot's own file; copying an open file; reading results after close |
| `tamper_probe.R` | `out/tamper_probe.txt` | a fresh tampered copy refuses at its first run; a copy already run in the process, and the master sealed in it, are not rehashed |
| `ro_probe.R` | `out/ro_probe.txt` | a write-protected master refuses to open; `file.copy()` carries the read-only flag unless `copy.mode = FALSE` |

Suite records:

- `out/suite_d0_48a68e7c_tree.csv`, `out/suite_d1_48a68e7c_tree.csv`: the
  full suite on the installed build with debug off and on (236 files, 1,369
  blocks, 24,699 expectations, 1,646 s and 1,654 s), one row per block with
  its time (`real`).
- `out/ci_fast_run1_summary_46294229844.csv`: the ordinary fast lane on
  GitHub run 46294229844 at `48a68e7c` (647 blocks, 417.3 s).

Counts taken on `48a68e7c` with `wc -l`: 257 R files and 91,660 lines under
`tests/testthat`, 66,661 lines under `R/`; `git grep` counts 537
snapshot-build or seal calls in 153 test files.

`fixture_probe.R` part 6 tampers before any run and is superseded by
`tamper_probe.R` (opening a snapshot does not verify its content; the first
content read does). `tamper_probe.R` part D (a fresh process) printed nothing,
because R deletes the first process's temporary directory at exit.
