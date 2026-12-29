# Combined qualification q7 (2026-12-29)

Role: record. Release lead.

**Candidate.** `fix/m1-ws125` at `094071b6`: integration `2ff4dd1c` plus
Cut 63 (WS125, LDG-3447). No Cut 70 and no WS135 in this candidate.

**Tarball.** `ledgr_0.3.0.tar.gz`, SHA-256 `af17477f13c004d1a29c0c48d4aa34f22146f41fe002abe3213d6316c7326934`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` | 17:45 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on, R 4.6.1 | 17:55 | **Status: OK**, no warnings or notes (45.5 min) |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same tarball, debug on, DuckDB 2.0.1, beside the Windows check | 17:55 | **Status: OK**, no warnings or notes (37.5 min) |
| Install into a fresh library | 18:40 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 18:41 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |

Logs are under `E:/ledgr-tmp/q7`, outside the repository.

**What this qualifies.** The whole suite with debug on, the debug
comparison and both package checks for Cut 63. M1's installed red and green
evidence, production controls and independent Type 1 review are in
`dev/audit/m1/handoff-ws125.md` on `plan/m1-v0.3.0`. M1's independent
qualification verification of this record follows.

**Parallel checks within one job.** This is the first fully clean run of
the driver that starts the WSL check beside the Windows check. The whole
run took 58 minutes while two other jobs (q8, then q9) shared the machine.
The driver is the standard form from here.
