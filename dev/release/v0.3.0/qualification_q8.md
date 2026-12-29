# Combined qualification q8 (2026-12-29)

Role: record. Release lead. Requalification after the failed runs q5 and q6
(`qualification_q5_q6.md`).

**Candidate.** The Cut 64 baseline `baseline/cut64-v0.3.0` at `078a685e`:
integration `8a23c32d`, plus
- WS123 (Cut 61), merged from `fix/m1-ws123` at `3e47ed89`;
- Cut 70 (WS133, LDG-3459 and LDG-3460) as squashed commits from
  `fix/ws133-shared-settings`: the cut at `9011e79d`, its close-review
  patches at `4805f1db`, and the amended Cut 57 seal test at `2aba700e`;
- WS135 (Cut 72, LDG-3465 and LDG-3466), merged from
  `fix/ws135-explanation-presentation` at `1bb5565c`, with the
  reason-combination correction.

**Tarball.** `ledgr_0.3.0.tar.gz`, SHA-256 `56cd504974e70b41fe8d1334ce17d1477a21e8e17c69bf4fb5abdcf849f1040e`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` | 17:47 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on, R 4.6.1 | 17:57 | **Status: OK**, no warnings or notes (45.8 min) |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same tarball, debug on, DuckDB 2.0.1, beside the Windows check | 17:57 | **Status: OK**, no warnings or notes (39.7 min) |
| Install into a fresh library | 18:43 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 18:43 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |

Logs are under `E:/ledgr-tmp/q8`, outside the repository.

**What this qualifies.**
- **Cut 70** at its final content, including the amended Cut 57 seal test
  the maintainer disposed on 2026-12-29. The test that failed in q5 and q6
  passes on both platforms.
- **WS135** at its final commit `1bb5565c`.
- **WS123** again, on the baseline tree.
- The tree both Cut 64 owners build on.

Later baseline commits after `078a685e` change evidence files only.
