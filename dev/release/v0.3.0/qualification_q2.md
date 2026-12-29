# Combined qualification q2 (2026-12-29)

Role: record. Release lead.

**Candidate.** `candidate/v0.3.0-q2` at `cf7daf27`: integration `a4813f38`
plus Cut 67 (`fix/ws129-promotion-reader`, WS129, LDG-3454) and Cut 71's
LDG-3461 and LDG-3462 (`fix/ws134-ws13-prep`). One merge conflict, in
`NEWS.md`, was resolved by keeping both lines. The register was validated
after the merge: no duplicate IDs, every dependency resolves, and every
workstream names an existing cut.

**Tarball.** `ledgr_0.3.0.tar.gz`, SHA-256 `4b70d21a1a8ffcf0092282660d02efca5781074db27d44a397c6edda9572f1cd`.

| Step | Started | Result |
| --- | --- | --- |
| `R CMD build` (Quarto from RStudio's bundle) | 12:16 | exit 0 |
| Windows `R CMD check --no-manual --no-build-vignettes`, whole suite, debug on, R 4.6.1 | 12:22 | **Status: OK**, no warnings or notes |
| Install into a fresh library | 12:51 | exit 0 |
| `tools/debug-comparison.R` (debug off against on) | 12:51 | **DEBUG_COMPARISON_IDENTICAL**: 12 workloads, 63 compared outputs |
| WSL Ubuntu 24.04 `R CMD check`, R 4.6.0, same tarball, debug on, gate library with DuckDB 2.0.1 | 12:53 | **Status: OK**, no warnings or notes |

Logs are under `E:/ledgr-tmp/q2`, outside the repository.

**What this qualifies.** It provides the full-suite, debug-comparison and
package-check evidence owed by:
- Cut 67's close: its topic and fault evidence are in
  `dev/audit/ws129/`;
- Cut 71's LDG-3461 and LDG-3462: the diagnostic run and floor witness are
  in `dev/audit/ws134/`.

It doesn't cover LDG-3463, the identity transition, which runs later on the
integrated product.

**Not in q2.** Cut 69, Cut 70, WS135 and Cut 63 were still in
implementation or review.
