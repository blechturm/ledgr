# Combined qualification q3 (2026-12-29)

Role: record. Release lead.

**Candidate.** `candidate/v0.3.0-q3` at `51dec905`: integration `71fd1ab4`
plus WS135 (`fix/ws135-explanation-presentation` at `6f8376c3`: Cut 72,
LDG-3465 and LDG-3466, before the reason-combination correction) and Cut 69
(`fix/ws131-membership-ties` at `811a71a2`: WS131, LDG-3456). Both merged
without conflict. The register validated after the merge.

**Tarball.** `ledgr_0.3.0.tar.gz`, SHA-256 `9e17701bb11949d6008b0a1e84bdad8820eee98a1b552d447c9fb6d61da5d546`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` | 14:07 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on, R 4.6.1 | 14:15 | **Status: OK**, no warnings or notes (35.5 min) |
| Install into a fresh library | 14:51 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 14:51 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same tarball, debug on, DuckDB 2.0.1 | 14:53 | **Status: OK**, no warnings or notes (32 min) |

Logs are under `E:/ledgr-tmp/q3`, outside the repository.

**What this qualifies.**
- **Cut 69:** the whole suite, debug comparison and package checks owed at
  its close. Its other evidence is in `dev/audit/ws131/` on its branch and
  in `dev/audit/ws3_ws9/cut69_evidence/` on `audit/ws3-ws9-v0.3.0`.
- **WS135 at `6f8376c3`.** The later reason-combination correction
  (`1bb5565c`) is not in this candidate and rides the next combined
  qualification.

**Concurrency.** From 14:39 the q4 qualification ran beside this one, with
the maintainer's approval, as a trial. Each had its own source archive,
library, temp folder and WSL directory. The Windows check here took 35.5
minutes against 28.5 minutes alone in q2.
