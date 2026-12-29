# Combined qualification q10 (2026-12-29)

Role: record. Release lead.

**Candidate.** The joint Cut 64 candidate `candidate/v0.3.0-cut64` at
`7bdc7dc8`: integration `c9ee62fb` (Cuts 61, 62, 63, 66, 67, 68, 69, 70 and
WS135), plus
- WS126 (LDG-3448), merged from `fix/m1-ws126` at `9a8a4017`;
- WS132 (LDG-3458), merged from `fix/ws132-member-digest` at `f5d5924e`
  with its round 3 re-check;
- LDG-3449, M1's format step: store schema 137, diagnostic codec rule 4,
  golden fixtures.

**Tarball.** `ledgr_0.3.0.tar.gz`, SHA-256 `17b885eb2378c3a314b3a977d6e530fade39b0eb95240e5cb7c7669c51134e5b`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` | 22:41 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on, R 4.6.1 | 22:49 | **Status: OK**, no warnings or notes (39.7 min) |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same tarball, debug on, DuckDB 2.0.1, beside the Windows check | 22:49 | **Status: OK**, no warnings or notes (34.8 min) |
| Install into a fresh library | 23:29 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 23:29 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |

Logs are under `E:/ledgr-tmp/q10`, outside the repository.

**What this qualifies.**
- The first whole-suite pass of the merged tree: Cuts 63, 68 and 70 and
  WS135, which had each passed on their own base, together with Cut 64 in
  the new store format.
- The joint candidate before the close-review patches.

**What it does not qualify.** The close review of WS132
(`dev/audit/ws132/close_review.md`, PASS_AFTER_PATCHES) asked for a test
case and narrower text, and the maintainer approved its two-line product
correction (finding 3) the same night. The patched commit is qualified by
the next run (q11). The Cut 43 gate window runs on that commit, not on this
one.
