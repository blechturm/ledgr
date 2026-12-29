# Cut 71 Type 1 close review

**Verdict — CHANGES_REQUIRED**

LDG-3461 passes. The LDG-3462 terminal migrations and economic control pass,
and the full diagnostic establishes the 25 identity differences on its
recorded candidate. The diagnostic reporter can conceal discrepancies the
strict checker catches. The floor runner regresses relative `--root` and
its queued witness has yet to reach `FLOOR_CHECKS_OK`.

Reviewed LDG-3461 and LDG-3462 in `192d5511..b000a14f` on
`fix/ws134-ws13-prep` against the acceptance registered at
`origin/integration/v0.3.0` (`ebef9aed`).
The diagnostic candidate `f305e6fc` has parents `3c64111e` and `32e1d8f1`.
The reviewed test and release scripts are identical between that candidate
and the branch head. The accepted direction supports the repairs below.
[Proposal at 4696b4f1](https://github.com/blechturm/ledgr/blob/4696b4f1/dev/release/v0.3.0/cut71_proposal.md) ·
[Proposal review](https://github.com/blechturm/ledgr/blob/4696b4f1/dev/release/v0.3.0/cut71_review.md) ·
[Registered tickets](https://github.com/blechturm/ledgr/blob/ebef9aed/inst/design/ledgr_v0_2_3_spec_packet/tickets.yml#L29909)

1. **LDG-3461 — pass.** The test diff replaces only the ATR setup. It retains
   the SMA, and `typical_price` reads and declares `high`, `low`, `close`
   in order and sorts after `sma_2`. Every original assertion remains,
   including config and checksum, payload-free summary, detached metric
   bindings, field order and the six invalid-declaration refusals. The
   guarded adapter tests explicitly assert ATR's ordered HLC declaration
   at lines 124–139 and compare ATR values with direct TTR at lines 172–182.
   The two fresh-session logs show debug set before package load, distinct
   library paths, `requireNamespace("TTR")` true and false respectively,
   and 28/28 copy-case expectations in each, with zero skips, errors or
   failures. The harness requires an executed copy case to pass.
   [Test diff at the copied case](../../../tests/testthat/test-native-run-record.R#L50) ·
   [ATR adapter tests](../../../tests/testthat/test-context-ttr-adapter.R#L124) ·
   [With TTR](evidence/ldg3461_with_ttr.log) ·
   [Without TTR](evidence/ldg3461_without_ttr.log)

   Dispatch `52396784180` checked out
   `32e1d8f13143f093d17e32f44ddf87eeb0138cc7` on the dedicated branch.
   Job `162075269663`, `R-CMD-check-minimal`, passed the stray-Suggests
   check, ran `testthat.R` and returned `Status: OK`. The `gh run view`
   request was blocked by the shell network restriction. I verified the
   same job data and checkout SHA through GitHub Actions' jobs and log
   endpoints. The workflow as a whole was red. Blocking formatting lint
   failed, and the Windows full job failed with `ledgr_run_hash_mismatch`
   in the unchanged split-run lifecycle case at
   `test-persistence-run-lifecycle.R:138`. These results leave the
   dedicated minimal-job witness green. No LDG-3461 patch.
   [Dispatch](https://github.com/blechturm/ledgr/actions/runs/52396784180) ·
   [Minimal job](https://github.com/blechturm/ledgr/actions/runs/52396784180/job/162075269663) ·
   [Windows job](https://github.com/blechturm/ledgr/actions/runs/52396784180/job/162075269689)

2. **LDG-3462 terminal migrations and economic control — pass.** The only
   fixture behavior edits are the restart scoped to the first attempt,
   the two public `summary()` readers, and the additional `equity$run_id`
   check and removal for cross-run parity. The retry uses the same ID
   and params. The interrupt pulse, failed status/message, completion
   refusal, rollback, captures, warning, normalization and exact raw
   reopen test remain. Straight, reopened and resumed equity IDs are
   checked before projection. The sealed-snapshot path, fixture
   scenarios, wrapper and checker are unchanged. Git and the run's
   before/after check agree on pin blob
   `f2563a8c7822d37390eaf62149a9eda002f3ed49`. The legacy `--accept`
   target still refuses on that blob. In memory, I reproduced zero
   comparator errors on pin against pin and exactly
   `Terminal record differs from its oracle` after changing only the
   trailing T10 disposition price from 0 to 1 at `/outputs/events/404`.
   The diff reported that single path. No migration or control patch.
   [Fixture](../../../dev/bench/v0_2_2_long_window_regression/terminal_release.R) ·
   [Control](evidence/positive_control.log) ·
   [Terminal and snapshot gate](../../../inst/design/contracts.md#contract-verification-terminal-and-snapshot-gates)

3. **LDG-3462 candidate result — verified.** The driver records the full
   504-session, 30-instrument run without `--accept`, exit 1, and a clean
   checkout. The build record, saved record and retained DLL agree on
   provenance. The build log records a successful install. R 4.6.1 and
   loaded dependency versions are recorded. The archived JSON and CSV
   match the files from the run. All 16 stages completed, and all 27
   assertion results are true. The attempt failed at
   `1998-07-17T21:00:00Z` with completion evidence unavailable. The
   three reported rollback row counts are zero, and the unchanged empty
   diagnostic-trace check precedes them. Both exact parity results are
   true, with 678 events, 504 equity rows and 17,017 raw diagnostic rows.
   The snapshot is `terminal-release-v1`, `SEALED`, and all four arms
   carry the observed root. The report supplies observed raw column order
   and classes before projection and valuation fields and types. It
   explicitly marks historical raw schema unavailable.
   [Driver](diagnostic/driver.log) · [Build record](diagnostic/build.json) ·
   [Diagnostic report](diagnostic/terminal_diagnostic.json)

   I independently read the saved `terminal_release.json` and the pin
   with the checker's JSON reader. Their complete normalized `outputs`
   are exactly identical, including nested types and order. The JSON
   and CSV enumerate the same 25 distinct paths, and every old and
   observed value matches the two source records. Applying only those
   25 old values to an in-memory copy restores exact equality of the
   entire payload and zero comparator errors.

   | Field | Differences |
   | --- | ---: |
   | `strategy_source_hash` | 4 |
   | `config_hash` | 4 |
   | `snapshot_hash` | 5, including the top-level snapshot |
   | `strategy_params_hash` | 4 |
   | `risk_chain_hash` | 4 |
   | `feature_set_hash` | 4 |

   The 17 additional paths go to the maintainer under the proposal's
   unexpected-drift rule. The current register records that disposition
   route. This review verifies the observed delta and leaves attribution
   and approval outside its scope.
   [Field-level diff](diagnostic/terminal_diff.csv) ·
   [Run README](diagnostic/README.md)

   **Evidence patch.** Retain the existing run's `build.log`, `run.log`
   and `terminal_release.json` with the diagnostic bundle, or link a
   durable archive with hashes for those original files. The driver
   lists them, and they were available for this review, but they are
   absent from the committed bundle. Add the wrapper invocation
   `Rscript --vanilla <candidate>/dev/bench/v0_2_2_long_window_regression/run_release.R --release terminal <candidate> <out>`
   and `LEDGR_INTERNAL_DEBUG=1` to the run record using path placeholders.
   In the README's comparison row replace “Refused, as expected: 25
   differences, all identity fields” with “The strict oracle refused on
   25 identity paths. Eight were anticipated by the proposal. The
   remaining 17 require maintainer disposition.” Retain the original
   comparison artifacts and provenance.

4. **LDG-3462 diagnostic detector — changes required.** In
   `terminal_release.R:66–94`, `report_diff()` discards object key order
   by walking a union, and `report_text()` coerces scalar values to text.
   `report_shape()` only records first-level keys or lengths. In two
   in-memory probes, the production checker refused both of these
   changes while the diagnostic underreported them:

   - Reversing the field order in both straight and reopened native
     identities produced zero diff rows and unchanged shape.
   - Converting the first normalized diagnostic count from integer to
     character produced one row with identical old and observed text
     and unchanged schema.

   **Patch.** In `report_diff()`, return early on `identical()`, and
   recurse only between matching container kinds. For two objects with
   differing order among their shared keys, emit a row at the parent
   path containing the old and observed ordered key lists before
   walking the children. In the leaf row, prefix both values with their
   types when types differ, for example `integer: 123` versus
   `character: 123`. Distinguish array, object, null and absent values.
   Keep the existing path and value representation for same-type
   identity hashes. Replace `report_shape()` with a recursive shape
   that includes container kind, ordered keys or positions, and leaf
   types. At the comparison call site, compare the shapes of
   `terminal_payload(pin)` and `terminal_payload(saved)`. Keep strict
   `check_terminal(saved, pin)` unchanged.

   Move `report_stage("build_provenance")` immediately before the
   initial pin hash, after `terminal_outside()`, so a pin-read refusal
   has an entered stage. In the rollback block, assign the decoded
   diagnostic count to `diagnostic_rows`, report
   `rollback_rows = list(diagnostics = diagnostic_rows)`, then keep
   `stopifnot(diagnostic_rows == 0L)` before querying the other three
   tables. This records the fourth rollback result even on failure.
   Reprocess the retained payloads and rerun the two in-memory faults
   and T10 control against the patched helpers. Require the same 25
   identity rows for the real record, explicit differences for both
   faults, and a single T10 price row. The original fixture run supplies
   the input to all of these checks.
   [Report helpers](../../../dev/bench/v0_2_2_long_window_regression/terminal_release.R#L66) ·
   [Strict comparator](../../../dev/bench/v0_2_2_long_window_regression/check_terminal_record.R#L19)

5. **LDG-3462 floor runner — changes required, witness pending.** Step 2
   runs `R CMD check --no-manual --no-build-vignettes <tarball>` from
   the fresh output directory under the same isolated `R_LIBS`,
   `R_LIBS_USER` and `R_LIBS_SITE` as the library probe. The install,
   README cold-start command, early failure handling and final exit
   aggregation are present. The fresh output guard and removal of the
   profile summary copy protect the tracked historical logs. The
   provisional run's driver records a clean build at `f305e6fc`;
   its tarball SHA-256 independently matches
   `75bac50e689c68cd82ccb40f94a9ea841d26f93b856f12757c09d46e5d5b7c04`.
   Steps 0 and 1 exited 0 with the isolated library and R base library.
   The check log has reached the tests. The driver and floor log have
   no completed step 2 or README result and no `FLOOR_CHECKS_OK` at
   review time. Record those outcomes when the queued run finishes.
   This is a command-wiring witness under a provisional library.
   [Floor runner](../../../dev/bench/v0_2_3_install_floor/run_floor_checks.R)

   **Patch.** Replace the `root` assignment at line 26 with

   ```r
   root <- normalizePath(
     value_arg("root", file.path(here, "..", "..", "..")),
     winslash = "/", mustWork = TRUE
   )
   ```

   Line 40 changes into the supplied checkout, and lines 78 and 80
   resolve a relative `root` a second time from a different directory.
   A small directory-only R probe reproduced the failure and verified
   that an absolute root can be restored. Normalize before the first
   `setwd()` so a relative argument retains its original meaning.
   Also reject a directory passed as `--tarball` before creating
   `--out`. After `normalizePath()`, add
   `if (dir.exists(tarball)) stop("--tarball= must name a tarball file.")`.
   An existing package directory would otherwise reach `R CMD check`
   without the required tarball identity.

6. **Product scope — pass.** The branch diff is limited to the native
   record test, terminal fixture and its README, floor runner and audit
   records. There are no edits under `R/` or `src/`, or to
   `NAMESPACE`, `DESCRIPTION`, `expected.json`, the legacy rebaseline
   record, the historical floor evidence or `verify.R`. No patch.

Independent execution was limited to serial comparisons and mutations of
saved records, a directory-path probe and read-only Git and CI inspection.
The existing full-fixture and floor runs supplied the heavy evidence.

## Focused re-check

**Verdict — PASS** for the finding 3–5 patches in `dc6c93a4`. The
LDG-3462 floor-runner acceptance result remains pending as recorded below.

3. **Diagnostic evidence.** The bundle retains `build.log`, `run.log` and
   `terminal_release.json`. All three original SHA-256 values match the
   recorded manifest. The archived logs match the originals line for line
   after home-directory redaction, and the archived JSON is byte-identical.
   The README records the wrapper invocation with placeholders and
   `LEDGR_INTERNAL_DEBUG=1`. Its comparison row distinguishes the eight
   anticipated paths from the 17 requiring disposition. The diagnostic
   build record, driver, environment, report and CSV are unchanged. The
   statement in `implementation.md` that the evidence patch was omitted
   is stale. [Diagnostic bundle](diagnostic/README.md)

4. **Detector.** I reran the probe serially on the original `f305e6fc`
   `terminal_release.json`. The scratch copy selected `b000a14f` explicitly
   for the pre-patch helpers because HEAD now contains the fix. The rerun
   exited 0 with `DETECTOR_PATCH_OK` and matched the archived log. The
   real comparison retains all 25 rows with their exact paths and values,
   with equal payload shapes. Reversing the two native identity objects
   emits two parent rows with both ordered key lists. Changing the count
   emits `integer: 14433` and `character: 14433` at the diagnostic path.
   Both faults change the recursive shape. The T10 price mutation produces
   only `/outputs/events/404` with an unchanged shape. The strict checker
   refuses all three faults. Small additional probes confirmed distinct
   array, object, null and absent values and a missing pin leaving
   `build_provenance` entered. The parsed rollback statements write the
   diagnostic count before refusing a nonzero count. The scaled smoke
   log shows the diagnostic count and the three table counts at zero.
   [Detector probe](evidence/close_review_detector.R) ·
   [Detector log](evidence/close_review_detector.log) ·
   [Scaled smoke log](evidence/smoke_migrated_fixture.log)

5. **Floor runner.** The patch normalizes `--root` before any `setwd()` and
   rejects a directory as `--tarball` before creating `--out`. In an
   independent run of the directory-only probe, the pre-patch expression
   failed on the second directory change and the patched expression resolved
   both changes to the checkout (`FLOOR_ROOT_OK`). The patched runner
   refused a directory tarball with exit 1 and left the output path absent.
   The wiring probes suffice for these two changes. The step commands,
   library isolation and exit aggregation are identical to the pre-patch
   runner. A fresh full witness for this patch is unnecessary. T6 owns
   frozen-manifest floor qualification.
   [Root probe](evidence/close_review_floor_root.R) ·
   [Root log](evidence/close_review_floor_root.log)

   At 10:02 CET on 2026-12-29, the existing provisional witness at
   `f305e6fc` had exited 0 for steps 0 and 1 and reached the tests in step 2.
   Step 2 and the README cold-start step had no recorded exit status, and
   `FLOOR_CHECKS_OK` was still pending. LDG-3462's end-to-end command-wiring
   acceptance still requires the result of that witness.

The `b000a14f..dc6c93a4` diff contains the close review, supporting audit
material and the two release-tooling repairs with their documentation.
Product files, `expected.json` (pin blob
`f2563a8c7822d37390eaf62149a9eda002f3ed49`), `check_terminal()`, `verify.R`
and the LDG-3463 ticket and deliverables are unchanged. The LDG-3463 note
in the diagnostic README records the maintainer’s existing scope decision.
Re-check runs were small and serial. The original fixture and floor check
supplied the full-run evidence.
