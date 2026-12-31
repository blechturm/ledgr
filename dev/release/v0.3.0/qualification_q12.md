# Combined qualification q12 (2026-12-30 and 31): Cut 65 with WS136

Role: record. Release lead. Authorized by the maintainer's eighteenth
message, item 3.

**Candidate.** `qual/c65-ws136` at `bc6e57f19`: `integration/v0.3.0` at
`3a828915a`, `fix/m1-ws127` at `661c93258` (Cut 65, WS127, LDG-3450 and
LDG-3451) and `fix/ws136-run-presentation` at `4582198da` (WS136 of Cut 72).
Integration has moved since then by planning text on the roadmap only.

**Archive.** `ledgr_0.3.0.tar.gz`, built with vignettes, SHA-256
`7fe9df4d075be507878fc4ca674938b5cd0b1a1d09125c4ccddaccdd87e35ec6`.

| Step | Started | Result |
| --- | --- | --- |
| Whole suite from source, debug on, Windows, R 4.6.1 | Dec 30, 21:58 | exit 0 (34.3 min); two tests fail there for want of an installed ledgr, see below |
| `R CMD build` with vignettes | 22:32 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on | 22:39 | **Status: OK**, no warnings or notes (38.1 min) |
| Install into a fresh library | 23:18 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 23:18 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |
| README example against the installed package | 23:20 | passed |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same archive, debug on | Dec 31, 10:44 | **Status: OK**, no warnings or notes (34.6 min) |

**The two source-run failures.** `test-fact-inspection-and-calendar-adapters.R:243`
and `test-fold-core.R:490` start a fresh R process that loads an installed
ledgr. The source run had none on its library path. Both pass with the
candidate installed and in both package checks.

**The Linux check ran late.** The run of December 30 covered Windows only,
an omission of the release lead. The Linux check ran the next morning on
the byte-identical archive.

**After the run** the working tree showed two regenerated binding files
(`R/cpp11.R`, `src/cpp11.cpp`). The copies in the archive equal the commit.

Codex sessions and driver exercises shared the machine during the Linux
check. Nothing here is timing evidence. Logs are under
`E:/ledgr-tmp/qual-c65b`, outside the repository.

**What this qualifies.** Cut 65 and WS136 together, for the maintainer's
acceptance of each. WS136 still needs WS12's scratch render and his visual
acceptance. The performance record of Cut 65 stays attached to
`da41a0869`, as he decided.
