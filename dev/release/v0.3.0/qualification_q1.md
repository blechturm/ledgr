# Combined integration qualification q1 (2026-12-29)

Role: record; combined integration evidence. Authorized by the maintainer
(one consolidated run for WS122, WS124 and Cut 66). This is separate from
each workstream's own qualification: WS122 at `8237bf58`, WS124 at
`61ce108a`, and Cut 66's final round at `a2c5219e`.

| Item | Value |
| --- | --- |
| Candidate | `candidate/v0.3.0-q1` at `f1e4ee8a` = `integration/v0.3.0` `65ac3a8d` (WS122, WS124) + Cut 66 (`fix/ws128-presentation` `a2c5219e`) |
| Tarball | `ledgr_0.3.0.tar.gz`, SHA-256 `a15fc498e778b85365e3cb9046943bbcf492c40af8da1e02f004b3a803074c9e`, built once with vignettes and used for both platform checks |
| Baseline for cross-build controls | `346216d7` (accepted M1 integration product) |
| Windows | R 4.6.1, DuckDB 2.0.1; Quarto and Pandoc from RStudio's bundle |
| Linux | WSL Ubuntu 24.04, R 4.6.0; fresh gate library `/root/R/gate-lib-q1` (DuckDB 2.0.1, all Imports and Suggests, Posit Package Manager binaries); `en_US.UTF-8` generated |
| Logs | `E:/ledgr-tmp/q1/` (`driver.log`, `check.log`, `debug-comparison.log`, `m1/`, `wsl-check3.log`) |

| Step | Result |
| --- | --- |
| Build | OK |
| Windows `R CMD check` (whole suite, debug on) | **Status OK** |
| Debug comparison (debug off against on) | **Identical**: 12 workloads, 63 outputs |
| M1 WS122: `retry.R --inject --require-admission`, `later.R --require-preservation` (debug 0) | **Pass** |
| M1 WS124: `retry136.R` create on the baseline, then retry, `admission.R` and `direct_controls.R` on the candidate (debug 0 and 1) | **Pass**, cross-build audit equality included |
| Linux `R CMD check` in WSL (whole suite, debug on, vignette code run) | **Status OK** |

Cut 66's 80- and 120-column sweep and review witnesses, the stable-region and
original-grid tests, and the promotion and retry topics all run in the whole
suite.

**Harness notes**, none a product finding:
1. The first WS124 attempt failed because the driver pre-created the output
   folder that `retry136.R create` must create itself.
2. The first WSL attempts failed on a stale gate library (DuckDB 1.5.6).
   With a fresh library, 4 of 17,108 tests failed because WSL had only C
   locales; tests that compare two locales cannot run without
   `en_US.UTF-8`. With the locale generated, the check passed.

   **For WS13:** the Linux gate must record its locales and gate library.
3. The committed-render check is not part of q1. Its pre-existing staleness
   is classified in the [README](README.md#render-classification-matched-baseline-2026-12-29).
