# Combined qualification q9 (2026-12-29)

Role: record. Release lead.

**Candidate.** `fix/ws130-walk-forward-folds` at `672147a9`: integration
`2ff4dd1c` plus Cut 68 (WS130, LDG-3455), with its close-review patches.
The later branch commit `786bb7e1` adds this evidence to the cut's record
and changes no other file.

**Tarball.** `ledgr_0.3.0.tar.gz`, SHA-256 `f314a45541dba28fa2855a341ca5f7df51ed8b70ae811444180cdce8b1100345`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` | 18:36 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on, R 4.6.1 | 18:45 | **Status: OK**, no warnings or notes (38.5 min) |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same tarball, debug on, DuckDB 2.0.1, beside the Windows check | 18:45 | **Status: OK**, no warnings or notes (33.7 min) |
| Install into a fresh library | 19:24 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 19:24 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |

Logs are under `E:/ledgr-tmp/q9`, outside the repository.

**Conditions of the run.** It started beside q7 and q8, a third concurrent
qualification the maintainer allowed once. It carries no timing evidence.

**What this qualifies.** Cut 68 on integration `2ff4dd1c`. That tree does
not contain Cut 63, Cut 70 or WS135, which integrated later. A trial merge
of the cut into integration `1b6d4552` is clean. The merged tree is
qualified by the next combined run, on the joint Cut 64 candidate, which
starts from the integration tip.
