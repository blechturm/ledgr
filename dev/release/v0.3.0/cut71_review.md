# Cut 71 Type 1 review

**Verdict — CHANGES_REQUIRED**

The three caller migrations are supported by the code and the scaled probe.
The cut needs witnesses that distinguish a skipped copy test from a passing
one, a completed diagnostic from a failed fixture, and an economic rejection
from an already failing identity comparison. The identity transition needs an
explicit approval boundary and a read-only comparison target.

Reviewed proposal `8a0ddd92`, readiness assessment and probe `e82fd43e`, and
integration tree `a6fe82d0`. I read the integration code and tested the record
checker in memory. The 504-session fixture and floor check were outside this
review run.

1. **Carry the authorization through to ticket acceptance.**

   | Maintainer authorization | Proposal coverage and gap |
   | --- | --- |
   | Prepare the terminal migration and floor repair through the ticket process. | The header and LDG-3462 assign both repairs and reserve registration to `tickets.yml`. The floor command, stale evidence and floor witness are missing. See finding 4. |
   | Proceed with one diagnostic full-fixture run without accepting new reference values. | LDG-3462 specifies one clean-install run without `--accept`. Its completion witness permits reaching the comparison while other checks fail. See finding 5. |
   | Record exact differences in strategy identity, configuration identity, economics, snapshot evidence, straight versus resumed comparisons and output schemas. | LDG-3462 lists all six. Its checker emits a generic equality failure, and the pin lacks raw schemas and separate reopened/resumed outputs. The ticket needs a reproducible report for each category. See finding 5. |
   | Prepare a dedicated ticket for the unavoidable strategy change. | LDG-3463 assigns the two fields. “Maintainer-authorized replacement” implies that the new values are already approved. See finding 7. |
   | Require the integrated product and full comparison evidence for final acceptance. | LDG-3463 lists both but leaves the evidence-to-build binding and the explicit maintainer acceptance step unstated. See finding 7. |
   | Route unexpected economic, snapshot or output differences for separate disposition. | LDG-3462 says so. Carry that boundary into LDG-3463 and route additional or unexplained identity changes there too. See findings 5 and 7. |
   | Preserve the immutable reference and its provenance. | LDG-3462 says to leave both intact. LDG-3463 proposes a dated record without specifying its bindings or how the two check paths consume it. See finding 7. |
   | Make a test-only TTR guard and preserve dependency-free coverage. | LDG-3461 states the goal and gives a conditional whole-case guard. The named case is native-record behaviour, and a passing file could have skipped it. See finding 2. |
   | Keep lint blocking and do one bounded, mechanical cleanup following integration. | The boundary paragraph preserves the block, deferral and absence of suppressions. Add the explicit mechanical scope and the timing in amendment draft row 20 and T5. |

   Replace the scope sentence under **Evidence** and the **Lint cleanup** bullet with:

   > LDG-3461 and LDG-3462 change tests and release tooling. The fixture strategy
   > edit changes its recorded strategy and config identities. Acceptance of any
   > replacement reference values belongs to LDG-3463. Package semantics,
   > contracts and stored formats are outside the cut.
   >
   > Formatting lint stays blocking with its existing configuration. Schedule one
   > bounded mechanical layout cleanup after the affected M1 and WS11b work
   > integrates, including any registered follow-on cut that touches those
   > surfaces, and before the release candidate. Keep it in its own cut and
   > verify the whole suite and debug comparison.

2. **LDG-3461 must run the copy test without TTR.** The ATR call is setup.
   The test checks a detached copy, typed config equality, summary access
   without loading payloads, byte stability, independent metric bindings,
   ordered `high`, `low`, `close` fields and refusal of invalid persisted
   declarations. An all-close fixture or a skip of the whole block loses
   coverage. `R_LIBS` alone does not establish absence from `.libPaths()`.
   The dedicated minimal job refuses stray Suggests already.
   (`tests/testthat/test-native-run-record.R:50–108`, `tests/README.md:71–75`,
   `.github/workflows/R-CMD-check.yaml:247–291`.)

   Replace **Coverage**, **Unchanged** and **Witnesses** with:

   > Keep the copied-run case unconditional. Preserve the existing SMA and a
   > TTR-free second indicator declaring `c("high", "low", "close")`, such as
   > a small `ledgr_indicator()` that reads those three fields. Preserve all
   > copy, binding, field order, read-only and refusal assertions. Put any
   > ATR-specific coverage in an optional case starting with
   > `skip_if_not_installed("TTR")`. Existing guarded adapter coverage may
   > supply that witness if it covers the same claim. In fresh R sessions with
   > debug set before load, verify TTR visibility with `requireNamespace()` and
   > report the copied-run case as executed and passed in both environments.
   > Record the dedicated-branch dispatch run ID, head SHA and green minimal
   > job. A skipped or unexecuted copy case fails the ticket witness.

3. **Keep the three caller edits narrow.** At `terminal_release.R:110–123`,
   admission sees `getOption()` before any run. The readiness probe observed
   `ledgr_strategy_tier3`, then passed with the restart pattern used at
   `tests/testthat/test-persistence-completion-evidence.R:102–112`. At
   `terminal_release.R:138–151`, both removed readers feed the outcomes and
   warning. The probe found the two `summary()` replacements returned
   identical objects and warning on all three completed captures. At
   `terminal_release.R:185–190`, the equality currently removes ledger and
   diagnostic identifiers but leaves `equity$run_id`, which the public
   equity reader adds. The probe failed before that one-column removal and
   passed after it. `run_release.R:8–20` already builds, dispatches and forwards
   the child exit status. LDG-3462 can retain that wrapper and the strict
   checker. LDG-3463 must wire the accepted target into both checker call
   sites. The probe was eight instruments over 60 sessions.
   [Readiness §5 and terminal probe](https://github.com/blechturm/ledgr/blob/e82fd43e/dev/audit/ws13_prep/readiness.md#5-terminal-release-fixture).

   Replace the migration column, in row order, and add this boundary below it:

   > At line 111 use `!is.null(findRestart("ledgr.probe.interrupt"))` in place
   > of `getOption()`. At lines 164–165 make that restart available with
   > `withRestarts()` only around the first attempt. At line 181 retry without
   > the restart under the same ID and params. Keep the interrupt pulse,
   > `FAILED` status, unavailable completion evidence, rollback checks and
   > identity checks.
   >
   > At lines 140–141 use `summary(bt, what = "valuation")` and
   > `summary(bt, what = "actions")`. Keep the captures, warning and
   > normalization.
   >
   > At lines 185–190 remove only the additional `equity$run_id` inside
   > `comparable()`. Preserve the exact raw straight/reopened comparison and
   > check the equity ID on each arm before stripping it for cross-run parity.
   > Keep the sealed-snapshot path, fixture scenarios, oracle and existing
   > `run_release.R --release terminal` entry point.

4. **Give the floor repair its own executable witness.** The caller is
   `dev/bench/v0_2_3_install_floor/run_floor_checks.R:44–47`. Lines 95–96
   still copy a fast-profile summary if a stale file exists. Lines 28–30,
   39–43, 48–50 and 65–101 supply the isolation, installation, README and
   exit-status checks. Amendment draft row 18 and T2 specify the replacement
   command and evidence retirement. T6 owns regeneration and proof of the
   frozen dependency floor.

   Replace the two-sentence floor description with:

   > In `dev/bench/v0_2_3_install_floor/run_floor_checks.R`, replace the retired
   > profile step with `R CMD check --no-manual --no-build-vignettes <tarball>`
   > against the isolated floor library. Use the G0 tarball once G0 exists and
   > a clean build of the recorded checkout for the repair witness. Preserve
   > the library-path check, install step, README cold-start check and exit
   > propagation. Remove the profile-record option and summary copy from the
   > runner. Retain historical evidence with its original provenance. Record
   > the tarball identity, R version, resolved libraries and fresh per-step
   > logs and exit codes. Require all steps and `FLOOR_CHECKS_OK`. A missing or
   > failing suite or README step fails. A repair run with a provisional
   > library establishes command wiring only. T6 owns frozen-manifest
   > qualification and retains `verify.R`'s exact check.

5. **Make the one diagnostic report usable even when the comparison fails.**
   A nonzero exit caused by the old pin is expected. The same exit can also
   hide rollback, parity, economic or build failures. `terminal_release.R:159,
   164–190` can stop before it writes a record. Lines 194–225 normalize away
   raw schema detail. Lines 338–367 save normalized straight outputs and four
   identities before the checker, whose equality check at
   `check_terminal_record.R:19–23` gives no field-level diff. The sealed root
   in the pin and four identities is evidence to compare while preserving
   normal snapshot verification. See [`contracts.md`, snapshot identity](../../../inst/design/contracts.md#contract-snapshot-identity-and-verification)
   and [terminal and snapshot gates](../../../inst/design/contracts.md#contract-verification-terminal-and-snapshot-gates).

   Replace **Diagnostic run**, **Rules** and the first diagnostic witness with:

   > Run the full 504-session, 30-instrument fixture once through
   > `run_release.R --release terminal` from a disposable clean checkout of a
   > recorded integration commit, with a fresh build and output directory, in
   > one machine-queue slot. Omit `--accept`. Keep build and run logs,
   > `build.json`, `terminal_release.json` if produced, and the exact command,
   > environment (including R and dependency versions), checkout SHA and exit
   > status. Record the original pin's Git blob before and after the run.
   >
   > Produce a reproducible field-level diff against the original pin. Report
   > old and observed values for `strategy_source_hash` and `config_hash` in
   > straight, reopened, interrupted and resumed, and all other identity and
   > value differences. Record each existing economic assertion and rollback
   > result, exact reopen and straight/retry parity results, and the sealed
   > snapshot ID, status and root, including the root in each arm. Report raw
   > column order and types before projection for ledger, equity, diagnostics
   > and outcomes, the valuation fields and types, and the normalized record
   > schema. Compare the normalized schema against the pin and cite the source
   > revision or recorded historical schema for any raw comparison. Mark
   > unavailable historical raw detail explicitly.
   >
   > Capture comparison evidence before the final equality refusal when safe.
   > Preserve early integrity refusals, identify the exact stage and mark later
   > checks unreached. A diagnostic witness requires verified build provenance,
   > the interruption and rollback, all completed-arm and economic assertions,
   > and a recorded comparison against the original pin. A pin mismatch
   > limited to the documented strategy-driven identity delta is an expected
   > diagnostic result. An additional or unexplained identity, economic,
   > snapshot or output difference is a finding for separate maintainer
   > disposition. Accept no new reference values. This run supplies diagnostic
   > evidence. The two-clone candidate gate in the fixture README remains due.

6. **Plant the economic change against a passing comparison baseline.**
   `check_terminal_record.R:141–145` already names a real T10 write-off and
   changes its ledger price from 0 to 1. Its direct `--self-test` path first
   requires the whole live record to match (`:122–128`), so running that path
   on the expected identity-mismatching diagnostic cannot witness the change.
   In R 4.6.1 I sourced `check_terminal()` and verified that pin against pin
   returned no errors and the T10 edit returned `Terminal record differs from
   its oracle`. I also verified that identity-only and identity-plus-price
   mutations each return that same message. A pre-existing mismatch makes the
   proposed witness ambiguous.

   Replace the positive-control bullet with:

   > Source the production `check_terminal()` comparator. Compare an in-memory
   > copy of the immutable `expected.json` payload with the original and
   > require zero errors. In a separate copy change only the trailing price of
   > the `DISPOSITION|T10|…|0` ledger entry (`outputs.events[[404L]]` in this
   > pin) from `0` to `1`. Require the oracle-mismatch result and record both
   > outcomes. Run this control without building or rerunning the fixture.
   > Rerun the standalone checker self-test on the matching integrated record
   > at transition close.

7. **Bind the dated record to the old pin, the authorized delta and the
   integrated evidence.** A dated record beside the reference preserves its
   provenance if the original remains the base of every comparison. The
   integration pin is `f2563a8c7822d37390eaf62149a9eda002f3ed49`, introduced
   by `bdf950b9`. The LDG-3363 path checks its own older blob and historical
   control, reads reviewed field edits and then replaces the pin
   (`check_terminal_record.R:53–104`). Updating that path's blob check and
   calling `--accept` would overwrite the very file this authorization
   preserves. The child and direct checker currently read the pin separately
   (`terminal_release.R:32, 361–368`, `check_terminal_record.R:122–147`).
   Amendment draft T3 calls for a named target. The effective strategy digest
   enters the config via `R/backtest-config.R:38–48`, and the source hash is
   R-version-sensitive. [Execution identity](../../../inst/design/contracts.md#contract-execution-identity),
   [strategy provenance](../../../inst/design/contracts.md#contract-strategy-provenance),
   [standing release-claim gates](../../../inst/design/release_ci_playbook.md#standing-release-claim-gates).

   Replace the LDG-3463 authorization, mechanism and dependencies with:

   > Prepare the LDG-3463 identity-transition record for explicit maintainer
   > acceptance. Keep the original `expected.json`, the LDG-3363 rebaseline
   > record and its historical control and provenance intact. The dated,
   > committed transition binds LDG-3463 and its acceptance, the original
   > pin path, commit and blob, the reviewed fixture strategy change, and the
   > exact integrated commit, build, R and dependency versions and full
   > comparison evidence used for approval. Record the old and approved new
   > values at exactly the eight paths for `strategy_source_hash` and
   > `config_hash` in the four arms. Record both R versions and establish the
   > same-R-version basis for direct source-hash comparison before attributing
   > the changes to the fixture migration. Route
   > any additional or unexplained drift for separate disposition.
   >
   > After acceptance, use the same read-only target construction in the child
   > and standalone checker. Construct it from the verified original pin and
   > the committed approved edits. Require the exact eight distinct paths and
   > matching old values. Refuse missing, altered or out-of-scope transition
   > entries, and compare the entire resulting expected payload exactly. Keep
   > the legacy `--accept` path refusing on this pin and document the new
   > comparison target in the fixture README. Witness a clean comparison and
   > refusal of a wrong base, missing or extra edit and an economic mutation.
   >
   > Close only after LDG-3462, integration of Cuts 61–68 and Cuts 69–70 if
   > registered, full comparison on that exact integrated product, and
   > explicit maintainer acceptance. Reuse the diagnostic evidence only if it
   > covers that integrated build. If it does not, obtain the integrated
   > comparison under LDG-3463's separately authorized acceptance work. Keep
   > the candidate certification gate separate from transition acceptance.

8. **Keep one preparation cut and record two review points.** The three
   tickets fit one WS13 preparation cut because they restore evidence needed
   for that release gate sequence. LDG-3461 can run independently. LDG-3462's
   floor and terminal witnesses demonstrate different checks and need separate
   results. LDG-3463 depends on LDG-3462 and integration. Its acceptance freezes
   evidence and should get its own independent Type 1 close. This fits
   amendment draft T1–T3 and the [RFC cycle's workstream rules](../../../inst/design/rfc_cycle.md#review-modes-workstreams-and-routes).

   Replace **Close review** with:

   > Register Cut 71 and its ticket sequence in `tickets.yml`. At preparation
   > close, independently review LDG-3461's executed native-record case and
   > minimal CI result, LDG-3462's floor command and its terminal diagnostic
   > and economic control. Record each witness and disposition. Keep LDG-3463
   > pending until its own independent Type 1 review of the integrated evidence
   > and the maintainer's explicit acceptance. Preparation close does not
   > discharge the transition or certify a release candidate.
