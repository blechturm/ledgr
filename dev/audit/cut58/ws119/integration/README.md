# Cut 58 integration qualification (final candidate 973ef653)

After the maintainer accepted Cut 58 on 2026-12-28: revision 65 merged
(`b41b007e`), WS114's two documentation patches, the eight revision 62
repairs and the preserved evidence committed (`973ef653`). The product code
is the WS119 round 2 tree; the changes since are documentation, design and
evidence only. Everything below ran on `973ef653`, installed fresh into the
suite's track library before any run. Windows 11, R 4.6.1, High performance
power plan.

| Check | Result | Evidence |
| --- | --- | --- |
| Whole suite, debug on, one uninterrupted run | `SUITE files=85 tests=16741 failed=0 errors=0 skipped=1 warnings=0`; the skip is the installed-parent test that runs under R CMD check | `E:/ledgr-tmp/c58/int/logs/suite-20261228-153301.log` |
| Windows R CMD build and check | build with every Quarto vignette; `R CMD check --no-manual --no-build-vignettes` **Status: OK**; tests `PASS 16742`, no failure, warning or skip | `E:/ledgr-tmp/c58/integration/check3/` |
| Linux gate, Ubuntu 24.04 WSL, R 4.6.0, DuckDB 2.0.1, en_US.UTF-8, debug on | same tarball (SHA-256 `d54d0458a977fa43eedc4c2cf4d7b8aeb18961716bc7085a157152bac52b3483`); `R CMD check --no-manual --no-build-vignettes` **Status: OK**; tests `PASS 16737`, no failure, warning or skip | [linux-gate.log](linux-gate.log), script `E:/ledgr-tmp/c58/tools/wsl_gate.sh` |
| `tools/debug-comparison.R` | `DEBUG_COMPARISON_IDENTICAL: 12 workloads, 63 compared outputs` | run output |
| Two-install comparison `--ldg3437` | 481 checks, 0 FAIL, 0 PENDING | [compare-installs.csv](compare-installs.csv) |
| Read boundary `--cost` | 16 of 16 gates; 3 of 3 planted reads caught | [read-boundary-gates.csv](read-boundary-gates.csv), [controls.csv](controls.csv) |

Not repeated: copy without TTR, revision 60, the gallery and the score
states. Their inputs are unchanged since WS119 round 2 (product code
identical; round 2 changed a test and the gallery checker, both rerun there).

Recorded exception: the local pkgdown home page
([pkgdown/README.md](../pkgdown/README.md)), accepted by the maintainer and
routed to WS12.
