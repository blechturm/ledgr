# Combined qualification q4 (2026-12-29)

Role: record. Release lead.

**Candidate.** `candidate/v0.3.0-q4` at `bb32b44e`: the q3 candidate
`51dec905` (integration `71fd1ab4`, WS135 at `6f8376c3`, Cut 69 at
`811a71a2`) plus WS123 (`fix/m1-ws123` at `3e47ed89`: Cut 61, LDG-3444 and
LDG-3464). Merged without conflict. The register validated after the merge.

**Tarball.** `ledgr_0.3.0.tar.gz`, SHA-256 `88727c1cfe50954b5db69ce0cc084bc5b8a52bb4ffe5eaf4d079d2c7d4926ebd`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` | 14:38 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on, R 4.6.1 | 14:46 | **Status: OK**, no warnings or notes (29.8 min) |
| Install into a fresh library | 15:16 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 15:16 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same tarball, debug on, DuckDB 2.0.1 | 15:18 | **Status: OK**, no warnings or notes (34.7 min) |

Logs are under `E:/ledgr-tmp/q4`, outside the repository.

**What this qualifies.** The whole suite with debug on, the debug
comparison and both package checks for WS123. Not covered here and owed by
M1 for the close: its installed production controls, the Windows
short-path witnesses under both alias spellings and debug modes, the
dedicated Windows CI run, and its independent qualification verification.

## Concurrency trial

With the maintainer's approval, q4 ran beside q3 and then beside q5. Each
run had its own source archive, library, temp folder on E: and WSL
directory. All three runs that have finished or overlapped were clean.

| Step | Alone (q2) | Beside another run |
| --- | --- | --- |
| Build | 6.6 min | 7.9 min (q3), 7.6 min (q4) |
| Windows check | 28.5 min | 35.5 min (q3, beside q4's build and check); 29.8 min (q4, beside q3's WSL check) |
| Debug comparison | 2.0 min | 1.8 min |
| WSL check | 33.3 min | 32.2 min (q3); 34.7 min (q4, beside q5's build and check) |
| Whole run | 70.7 min | 77.9 min (q3); 74.4 min (q4) |

Two runs side by side finished in 105 minutes of wall time (14:07 to
15:53) against about 141 minutes one after the other. The Windows check
used about 1.2 of 24 logical processors and under 0.7 GB while sampled.
