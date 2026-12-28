# Cut 71 proposal · WS13 preparation: dependency-free test, terminal fixture, floor runner

Role: record
Status: draft, revised after [independent review](cut71_review.md)
(CHANGES_REQUIRED; eight findings applied from its replacement text)
Authority: The maintainer authorized preparation through the ticket process
on 2026-12-28. Identifiers proposed: Cut 71, WS134, LDG-3461–3463. Only
tickets.yml registers. Source:
[WS13 readiness](https://github.com/blechturm/ledgr/blob/e82fd43e/dev/audit/ws13_prep/readiness.md).

Base: integration/v0.3.0. These tickets do not change package semantics.
They are test, release-script and evidence work and run in parallel with M1
and WS11b. LDG-3463's acceptance is the exception: it needs the integrated
product.

## LDG-3461 · keep native-record coverage without TTR

The researcher-facing effect: the no-Suggests CI job is red on a valid
product, so dependency-free qualification cannot pass.
`tests/testthat/test-native-run-record.R:56` builds an ATR feature with
`ledgr_ind_ttr()` and has no guard.

- **Keep the copied-run case unconditional.**
  - Preserve the existing SMA, and add a TTR-free second indicator declaring
    `c("high", "low", "close")`, such as a small `ledgr_indicator()` that
    reads those three fields.
  - Preserve all copy, binding, field-order, read-only and refusal
    assertions.
  - Put any ATR-specific coverage in an optional case starting with
    `skip_if_not_installed("TTR")`. Existing guarded adapter coverage may
    supply that witness if it covers the same claim.
- **Witnesses.**
  - In fresh R sessions with debug set before load, verify TTR visibility
    with `requireNamespace()`.
  - Report the copied-run case as executed and passed in both environments,
    with and without TTR.
  - Record the dedicated-branch dispatch run ID, head SHA and green minimal
    job.
  - A skipped or unexecuted copy case fails the ticket witness.

## LDG-3462 · migrate the terminal fixture and the floor runner; one diagnostic run

The release claim "terminal fixture on the committed candidate" cannot be
checked today.

**Terminal fixture migrations** (`dev/bench/v0_2_2_long_window_regression/terminal_release.R`):

| Line | Break | Migration |
| --- | --- | --- |
| 111 | The strategy reads `getOption()`, which strategy admission refuses (WS85) | See below |
| 140–141 | Readers removed in Cut 58 | See below |
| 190 | `equity` gained `run_id` (LDG-3436) | See below |

- **Line 111, interruption.**
  - Use `!is.null(findRestart("ledgr.probe.interrupt"))` in place of
    `getOption()`.
  - At lines 164–165, make that restart available with `withRestarts()`
    only around the first attempt.
  - At line 181, retry without the restart under the same ID and params.
  - Keep the interrupt pulse, `FAILED` status, unavailable completion
    evidence, rollback checks and identity checks.
- **Lines 140–141, removed readers.** Use `summary(bt, what = "valuation")`
  and `summary(bt, what = "actions")`. Keep the captures, warning and
  normalization.
- **Lines 185–190, equity `run_id`.**
  - Remove only the additional `equity$run_id` inside `comparable()`.
  - Preserve the exact raw straight-versus-reopened comparison.
  - Check the equity ID on each arm before stripping it for cross-run
    parity.
- **Keep unchanged:** the sealed-snapshot path, fixture scenarios, oracle
  and the existing `run_release.R --release terminal` entry point.

**Floor runner** (`dev/bench/v0_2_3_install_floor/run_floor_checks.R`):
- **Replace:** swap the retired profile step for
  `R CMD check --no-manual --no-build-vignettes <tarball>` against the
  isolated floor library.
  - Use the G0 tarball once G0 exists, and a clean build of the recorded
    checkout for the repair witness.
- **Preserve:** the library-path check, install step, README cold-start
  check and exit propagation.
- **Remove:** the profile-record option and the summary copy. Retain
  historical evidence with its original provenance.
- **Record:** the tarball identity, R version, resolved libraries, and fresh
  per-step logs and exit codes.
- **Pass condition:** all steps and `FLOOR_CHECKS_OK`. A missing or failing
  suite or README step fails.
- **Limit:** a repair run with a provisional library establishes command
  wiring only. T6 owns frozen-manifest qualification and keeps `verify.R`'s
  exact check.

**Diagnostic run.**
- **How it runs:**
  - Run the full 504-session, 30-instrument fixture once through
    `run_release.R --release terminal`, in one machine-queue slot.
  - Use a disposable clean checkout of a recorded integration commit, with a
    fresh build and output directory. Omit `--accept`.
  - Keep the build and run logs, `build.json`, `terminal_release.json` if
    produced, the exact command, the environment (including R and dependency
    versions), the checkout SHA and the exit status.
  - Record the original pin's Git blob before and after the run.
- **Field-level diff against the original pin:**
  - old and observed values for `strategy_source_hash` and `config_hash` in
    the straight, reopened, interrupted and resumed arms, and all other
    identity and value differences;
  - each existing economic assertion and rollback result;
  - exact reopen and straight/retry parity results;
  - the sealed snapshot ID, status and root, including the root in each arm;
  - raw column order and types before projection for the ledger, equity,
    diagnostics and outcomes;
  - the valuation fields and types, and the normalized record schema.

  Compare the normalized schema against the pin. Cite the source revision or
  recorded historical schema for any raw comparison, and mark unavailable
  historical raw detail explicitly.
- **Stop behaviour:** capture comparison evidence before the final equality
  refusal, when safe. Preserve early integrity refusals, identify the exact
  stage, and mark later checks as unreached.
- **What counts as a diagnostic result:**
  - The witness requires verified build provenance, the interruption and
    rollback, all completed-arm and economic assertions, and a recorded
    comparison against the original pin.
  - A pin mismatch limited to the documented strategy-driven identity delta
    is an expected result.
  - Any additional or unexplained identity, economic, snapshot or output
    difference is a finding for separate maintainer disposition.
  - Accept no new reference values. This run supplies diagnostic evidence
    only; the two-clone candidate gate in the fixture README remains due.

**Positive control.**
- Source the production `check_terminal()` comparator.
- Compare an in-memory copy of the immutable `expected.json` payload with the
  original and require zero errors.
- In a separate copy, change only the trailing price of the
  `DISPOSITION|T10|…|0` ledger entry (`outputs.events[[404L]]` in this pin)
  from `0` to `1`. Require the oracle-mismatch result, and record both
  outcomes.
- Run this control without building or rerunning the fixture. Rerun the
  standalone checker self-test on the matching integrated record at
  transition close.

## LDG-3463 · terminal identity transition (pending integrated product)

**What the record binds.** Prepare the identity-transition record for
explicit maintainer acceptance.
- Keep the original `expected.json`, the LDG-3363 rebaseline record and its
  historical control and provenance intact.
- The dated, committed transition binds:
  - LDG-3463 and its acceptance;
  - the original pin path, commit and blob;
  - the reviewed fixture strategy change;
  - the exact integrated commit, build, R and dependency versions;
  - the full comparison evidence used for approval.
- Record the old and approved new values at exactly the eight paths for
  `strategy_source_hash` and `config_hash` in the four arms.
- Record both R versions, and establish the same-R-version basis for direct
  source-hash comparison before attributing the changes to the fixture
  migration.
- Route any additional or unexplained drift for separate disposition.

**How the checkers use it after acceptance.**
- Use the same read-only target construction in the child and in the
  standalone checker, built from the verified original pin and the committed
  approved edits.
- Require exactly eight distinct paths with matching old values. Refuse
  missing, altered or out-of-scope transition entries, and compare the whole
  resulting expected payload exactly.
- Keep the legacy `--accept` path refusing on this pin, and document the new
  comparison target in the fixture README.
- Witnesses: a clean comparison, and refusal of a wrong base, a missing or
  extra edit, and an economic mutation.

**When it closes.** Only after all of:
- LDG-3462;
- integration of Cuts 61–68, and of Cuts 69–70 if registered;
- a full comparison on that exact integrated product;
- explicit maintainer acceptance.

Reuse the diagnostic evidence only if it covers that integrated build. If it
does not, obtain the integrated comparison under LDG-3463's separately
authorized acceptance work. Keep the candidate certification gate separate
from transition acceptance.

## Verification and boundary

- **Scope.** LDG-3461 and LDG-3462 change tests and release tooling. The
  fixture strategy edit changes its recorded strategy and config identities.
  Acceptance of any replacement reference values belongs to LDG-3463.
  Package semantics, contracts and stored formats are outside the cut.
- **Machine.** The diagnostic run is heavy and takes a queue slot.
- **Close review.** Register Cut 71 and its ticket sequence in `tickets.yml`.
  - At preparation close, independently review LDG-3461's executed
    native-record case and minimal CI result, and LDG-3462's floor command,
    terminal diagnostic and economic control. Record each witness and
    disposition.
  - Keep LDG-3463 pending until its own independent Type 1 review of the
    integrated evidence and the maintainer's explicit acceptance.
  - Preparation close does not discharge the transition or certify a
    release candidate.
- **Lint.** Formatting lint stays blocking with its existing configuration.
  - Schedule one bounded mechanical layout cleanup after the affected M1 and
    WS11b work integrates, including any registered follow-on cut that
    touches those surfaces, and before the release candidate.
  - Keep it in its own cut, and verify the whole suite and debug comparison.
