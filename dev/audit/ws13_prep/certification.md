# WS13 preparation: certification issues found during Cut 58 close and WS11b

Kept separate from the WS11b audit (maintainer, 2026-12-28). Recorded for
the early WS13 certification handoff; no fix is proposed here. Agent-drafted
by Claude.

## Remote CI on the Cut 58 product

- Push runs for `e062efe0` were cancelled by later pushes (concurrency
  cancels in-progress release-branch runs) and documentation-only pushes
  skip the R CMD check jobs, so the Cut 58 product had no complete remote
  result until a manual dispatch.
- Manual dispatch: workflow R-CMD-check, `workflow_dispatch`, tested SHA
  `4168ab822ce1c0875a59f3ec368358e79b4233b2` (release/v0.3.0; product
  identical to `e062efe0`), run
  https://github.com/blechturm/ledgr/actions/runs/52371991864.

| Job | Result |
| --- | --- |
| plan | success |
| R-CMD-check (ubuntu-latest, R 4.6.0) | success |
| R-CMD-check (ubuntu-latest, release, debug) | success |
| R-CMD-check (windows-latest, release) | failure: `--as-cran`, 1 ERROR, 3 NOTEs; tests FAIL 2, PASS 16,725 (blocker 5 below) |
| R-CMD-check-minimal | failure: 1 error, `test-native-run-record.R:55` calls `ledgr_ind_ttr()` without an optional-provider guard; 13,869 passed, 44 skipped |
| Lint (formatting, blocking) | failure: pre-existing findings (below) |

## Certification blockers for WS13

1. **Optional-provider guard (blocker).** The minimal job installs without
   suggested packages; `tests/testthat/test-native-run-record.R:55`
   (`copied runs retain ordered input fields, values and independent
   bindings`) builds an experiment with `ledgr_ind_ttr()` and errors with
   `ledgr_missing_optional_dependency`. Present on `960934bd` (before Cut 58)
   and unchanged by Cut 58. Smallest fix: the existing optional-provider
   skip guard used by other TTR tests.
2. **Blocking formatting lint (blocker).** Comparable local runs (lintr
   3.4.0, styler 1.11.0, same `.lintr`, roots `R;tests;tools`):
   pre-Cut 58 base `d22beb29` 386 findings; released tree `4168ab82` 387.
   Cut 58 introduced 2 (`R/promotion-context.R:359` if/else braces;
   `tests/testthat/test-walk-forward-fold-lifecycle.R:971` multi-line
   function body braces), resolved 1 (`R/walk-forward-grid.R:120`); 385
   pre-existing. Matching on file, linter, message and the flagged source
   line. No unbounded cleanup proposed; WS13 decides between fixing the
   findings and changing the job's blocking mode.
3. **CI cancellation and doc-only skips.** Release-branch pushes cancel
   in-progress full checks and doc-only pushes skip them; a certification
   candidate needs a protected window or a dispatch on a tag or dedicated
   ref.
4. **Local pkgdown home page.** Accepted Cut 58 exception, routed to WS12
   before publication ([evidence](../cut58/ws119/pkgdown/README.md)).
5. **Windows: a missing split source reports a binding mismatch (blocker;
   product defect, Windows short paths).** Two tests expect
   `ledgr_snapshot_source_unavailable` after the external source file is
   renamed away, and both get `ledgr_run_hash_mismatch` ("Existing run
   snapshot binding does not match this invocation") from
   `ledgr_run_registration()`:
   - `tests/testthat/test-persistence-run-lifecycle.R:164`;
   - `tests/testthat/test-state-reconstruction.R:419`.

   Both tests were added in Cut 51 (`1ededc25`). Before this run, the last
   full-tier Windows CI was 2026-12-08, so these tests had never run on
   Windows CI. They pass locally on Windows.

   Likely cause, mechanism reproduced locally on R 4.6.1:
   - The stored locator is `normalizePath()` of the existing file, which is
     the long form.
   - Once the file is missing, `normalizePath()` cannot expand an 8.3 short
     path (`.../Temp/FILE26~1.DUC` stays short), so it no longer equals the
     stored long form.
   - GitHub Windows runners use a short temp root (`RUNNER~1`), so the
     source comparison fails before the availability check runs.
   - Local runs use a long temp root, so they pass.

   Impact: the run is still refused, but with the wrong condition class.
   An existing source normalizes correctly. The source binding is in run
   registration and opening (`R/run-store.R`, owned by M1 Cut 61 WS123),
   so this goes to M1 for the fix or a ruling; the test is not changed.
