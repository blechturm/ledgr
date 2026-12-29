# Combined qualification q11 (2026-12-30)

Role: record. Release lead. The qualification of the commit the Cut 43 gate
window runs on.

**Candidate.** `candidate/v0.3.0-cut64` at `ab5e0794`: the joint Cut 64
candidate `7bdc7dc8` qualified by q10 (`qualification_q10.md`), plus
- the Type 1 close review of WS132 (`3d9024dd`, a record only);
- the close-review patches (`7a2f7006`): the two-line correction of
  finding 3 in `R/diagnostic-decoder.R`, approved by the maintainer on
  2026-12-29, with its permanent witness; the test case for three
  refusals; two more fault arms; narrower NEWS and contract wording; a
  header comment and help text;
- the handoff and the witness records (`ab5e0794`).
The close reviewer confirmed the patches, PASS, the same night.

**Tarball.** `ledgr_0.3.0.tar.gz`, SHA-256 `70b462be245bb94494730ffcc4cdcc286e7f1959e6d18e0a9b02c6386f52b9d9`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` | 23:46 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on, R 4.6.1 | 23:54 | **Status: OK**, no warnings or notes (38.3 min) |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same tarball, debug on, DuckDB 2.0.1, beside the Windows check | 23:54 | **Status: OK**, no warnings or notes (33.8 min) |
| Install into a fresh library | 00:32 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 00:33 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |

Logs are under `E:/ledgr-tmp/q11`, outside the repository. The campaign
owner's store rebuilds and untimed cell run shared the machine with the two
checks; nothing here is timing evidence.

**What this qualifies.** Cut 64 as it stands for the maintainer's
acceptance: WS126, WS132 with its close-review patches, and the format step
(store schema 137, diagnostic codec rule 4), on the integration line with
Cuts 61, 62, 63, 66, 67, 68, 69, 70 and WS135.

**Not part of it.** The Cut 43 gate window and its eight gates: see the
campaign owner's record of the window on this commit.
