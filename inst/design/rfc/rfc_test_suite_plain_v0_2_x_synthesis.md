# A plain test suite: decision synthesis

Author: Codex. Mode: Decision synthesis.
Status: accepted by the maintainer on 2026-12-03, with macro plan revision 21;
Type 1 final review (clean-context Claude agent) PASS_WITH_PATCHES, patches
applied. The three Section 8 decisions are recorded at the end of Section 8.
Amended by the maintainer on 2026-12-04: [the one full fault campaign](#amendment-maintainer-2026-12-04-one-full-fault-campaign),
recorded in Cut 30 LDG-3311.

Inputs: `inst/design/rfc/rfc_test_suite_plain_v0_2_x_seed.md` (seed), Section 2;
`inst/design/rfc/rfc_test_suite_plain_v0_2_x_response.md` (response), points 2-11;
the maintainer's 2026-12-03 decision in `inst/design/rfc/README.md`,
`test-suite-plain`, and subsequent order decision. Source review at
`02c8bffe`, including `inst/design/contracts.md`, `tests/README.md`, the
three pilot test files and `dev/test_cut/evidence/ldg3299/README.md` (close).
Withdrawn precedent: `inst/design/rfc/rfc_test_lanes_v0_2_x_synthesis.md`.
Paths below are repository-relative. No R, tests or timings were run.

## 1. Costs and scope

Rebuilding costs writing, review, old-case mining, fixture setup, platform/debug
runs and a fault campaign with miss investigation. Contracts and pins alone
miss defaults and interactions. The pilot measures cost; there is no supported
size or runtime forecast.

Start from scratch: agents copy tests left in place. Write rules first,
move the old suite away, then write the pilot before other topics.
Order: rebuild cut, product cleanup using the new suite, small governance cut,
then convergence. This supersedes macro plan revision 20's cleanup-first
keep-list and the withdrawn test-lanes synthesis's profiles, ceilings and M1.
Cut 29 stays closed. Keep product code frozen during the rebuild; product
semantics, identities and store formats do not change.

## 2. Rules for new tests

Ordinary code review checks these rules. No tool enforces them.

- One `test-<topic>.R` per contract topic, using ordinary `testthat::test_that()`
  and expectations. Titles state behaviour. No ticket/version filenames,
  declarations, claims, IDs, profiles or replacement metadata.
- A short header names relevant `inst/design/contracts.md#contract-...` rule
  groups and any independent reference. Put a defect's explanation and ticket
  source beside its regression. Headers establish no coverage.
- Keep setup and expectations readable together. Use small inputs and independent
  arithmetic or frozen data; never compute expectations with the tested code.
- Helpers only construct data, read fixtures or manage temporary resources.
  No reference engine, cache invalidation scheme, custom record format or
  general observer. Close connections, handles and workers on error too;
  write only in temporary locations. Seed random inputs and restore state.
- Compare numbers numerically, exactly where required; justify any tolerance
  beside the assertion. Check names, types, ordering, empty shapes, typed
  missing values, UTC instants and refusal classes/required message detail.
  Do not compare `%.17g`
  output or `.rda` metadata.
- Literal byte/root expectations stay for durable canonical JSON and snapshot
  identity (`contract-json-durable-bytes`,
  `contract-snapshot-identity-and-verification`). No incidental serialization
  or closure-source hash pins. Check identity sensitivity through results.
- No reading/parsing product source, inspecting bodies, statement probes,
  namespace censuses or rewritten functions to establish correctness. Calling
  internal producers directly is allowed. Test planner, lot and carrier
  properties there, and integration through run/sweep output. Delete
  statement-placement-only promises; add no general fold observer.
- Mocks may provoke failure at existing dependency boundaries, never supply
  asserted results. A missing necessary boundary is routed to the product
  cleanup cut or its owner; the rebuild changes no `R/` code.
- Text pins that a contract requires stay (for example the documentation
  contract test in `contract-documentation-terminal-disclosure`); no other
  documentation or design text is pinned.
- Use `skip_if_not_installed()` for optional packages. Use `skip_on_cran()`
  only for genuinely unsuitable workloads, explaining why; workers alone do
  not justify hiding core behaviour. No coverage-instrumentation or blanket
  platform skips. Report skips; exercise optional cases in equipped CI.
- No test-time, size or coverage thresholds, confirmation clocks, completeness
  checker or test-governance tests. Record elapsed time; check CRAN check time
  before submission. Existing product performance obligations remain separate.

## 3. Move and removal

> Campaign-tool retention is amended by [the maintainer's 2026-12-04 decision](#amendment-maintainer-2026-12-04-one-full-fault-campaign).

Tag the pre-move commit; record both in cut evidence. Move old `tests/` and
suite-only support files under `dev/old-tests/`, preserving relative paths.
Never edit, execute or copy this reference code. `.Rbuildignore` already
excludes `dev/`; CI must not load the archive.

Start `tests/testthat/` empty. Move pin fixtures as data, with their provenance
notes, into its `fixtures/`. Write fresh tests and genuinely needed small
readers/constructors under Section 2; no wholesale helper transfer.
Preserve pin commit, exact inputs/seed, projection, digests and accepted
differences. Parse CSV columns explicitly, distinguishing missing values from
literal `NA` identifiers. Never regenerate expectations from today's ledgr.

Use a standard `tests/testthat.R` entry with pre-load debug setting;
rewrite `tests/README.md`. The control plane (`tests/test-control-plane.R`),
the claims registry, view and index, profile declarations,
`tests/test-gates.yml`, `tests/heavy-protocols.yml`, the probe engine
(`helper-fold-probe.R`) and their runner, gate and index tools
(`run-test-profile.R`, `check-test-gate.R`, `check-release-test-profiles.R`,
`prepare-cran-test-library.R`, the heavy runner and checker,
`generate-claims-index.R`) move into `dev/old-tests/` with the suite and are
deleted with it; nothing of them stays in `tests/`, `tools/` or CI. The 66
`heavy_protocol` blocks are old tests: they are mined per topic like the
rest, becoming ordinary tests (`skip_on_cran()` only under Section 2) or
rejected with reasons. Existing `dev/bench` protocols such as
`dev/bench/v0_2_2_long_window_regression/run_release.R` stay where they are.
Move pin extraction and refusal capture to `dev/`: on demand, temporary
output, human review of value differences and their authority.

The rebuild owns removal and CI replacement. Delete the archive after
Section 7 passes; retain the tag and cut evidence. Delete the campaign tools
after the campaign's records are filed in the cut evidence.

## 4. CI and debug comparison

Every CI job runs the whole ordinary suite with plain testthat and
`R CMD check --no-manual --no-build-vignettes`; no file-name selections or
fast/review tiers within a job. The workflow's existing event tiering stays:
branch pushes run Linux; Windows, the `DESCRIPTION` R floor (currently
4.6.0) and coverage run on `main`, pull requests, tags and the nightly. Use
`NOT_CRAN=true` to exercise CRAN-skipped tests in CI. Keep an ordinary job
with optional packages installed.

A clean minimal-dependency job installs hard dependencies and direct test/check
dependencies, including testthat, with unrelated optional packages absent from
visible libraries. Run package check with `_R_CHECK_FORCE_SUGGESTS_=false`;
that variable does not remove installed packages. Use standard logs (response
point 7), with no copied-library manifest.

Run the suite debug-on. A fixed comparison starts separate installed-package
processes with `LEDGR_INTERNAL_DEBUG=0` and `1` before load, verifies observed
modes, and directly compares the same deterministic economic outputs and
production refusals. Two green runs are insufficient. It is one script outside
`tests/testthat`, run as one CI step on Linux and Windows; its workload is the
pin-fixture runs and the pilot's refusal cases, and any difference fails it. Retain module properties,
one debug-only malformed-handoff check and worker-mode mismatch refusal
(`contract-execution-fold-core`;
`inst/design/rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md`, R1).
Exercise locale ordering, paths, locks and cleanup on both platforms; provision
supported locales showing a real ordering difference. Report coverage and
uncovered areas without a percentage threshold or profile machinery:
`tools/check-coverage.R` is rewritten to report only (no
`LEDGR_COVERAGE_THRESHOLD`, no `LEDGR_TEST_PROFILES`), and the workflow drops
`LEDGR_COVERAGE_THRESHOLD`.

## 5. Mining each topic

Read the contract first, then relevant archived tests/helpers and tickets.
Before writing, put a short list in ordinary ticket evidence: named defects,
ticket-derived cases, public defaults,
output/empty shapes, missing-value handling, resource cleanup and consequential
interactions. Each entry names its input, expected behaviour, source path or
ticket and why it matters, as prose bullets in the ticket evidence, not a
table or a file. Do not copy bodies or inventory every assertion.

Triage the seven named regressions and 116 ticket-sourced entries identified
by seed Section 3.4. Keep useful behaviours unless explicitly changed by the
maintainer; explain rejections. Consult public documentation/examples where
contracts omit details. Config construction currently tests
next-open defaults, omitted-universe expansion and no run-row write. Reading
old claims supplies sources only; create no record format or synchronized
index (response points 5 and 9).

## 6. Pilot before expansion

Write config construction, fold accounting and canonical JSON afresh; mine
`dev/old-tests/tests/testthat/test-config-construction.R`,
`test-fold-accounting.R` and `test-json-durable-bytes.R` in that directory.
Include
cost-order arithmetic, FIFO fees, fractional closes, overflow/refusal precedence,
restart, no-lookahead and a numeric pin comparison; JSON retains literal bytes
and locale checks. Replace the old next-bar probe with distinct instrument
opens and resulting fills/fees (response points 2 and 4).

The maintainer reads the files, helpers, fixtures/provenance and mined
lists, plus clean results, relevant fault detections, platform/debug comparison,
elapsed times and old/new line counts including helpers. Continue when cases
are preserved and setup/assertions are understandable. Adjust and reread the
pilot for duplication, omissions or helper growth. Stop before other topics
if it needs another framework or costs too much. Measure size; set no advance
budget or permission per helper. Only the maintainer's continue decision
authorizes expansion.

## 7. Rebuild acceptance

> Recurring campaigns are superseded by [the maintainer's 2026-12-04 decision](#amendment-maintainer-2026-12-04-one-full-fault-campaign).

- Read every contract rule group once (82 at this checkout), including its
  consequential clauses and interactions. Record actual gaps and decisions
  in ordinary cut evidence; header counts confer nothing.
- Each of the 7 named regressions and 116 ticket-sourced entries is kept or
  rejected with a reason in its topic's mined list.
- Complete one fault campaign on the new suite against the registered product
  fault set, currently 123. Preserve each fault's registered debug mode and
  publication bounds, passing clean baselines and existing controls
  (`dev/test_cut/faults.R`; `dev/test_cut/evidence/ldg3298/README.md`, "Run 2").
  A detection requires an installed, exercised mutation and a relevant assertion failure or
  expected refusal. Injection errors and unrelated crashes do not count.
  Explain every miss; correct it before acceptance. A corrected miss is
  confirmed by rerunning that fault, plus the clean runs of any changed test
  file, under the same conditions; no full rerun. Retire only a genuinely
  obsolete fault with an accepted reason, never for a moved source anchor.
  Preserve unrelated/unreached controls as controls, not product detections.
  Workers load unmutated builds in `fault_run.R`; report worker evidence
  separately. Keep everyday detectors for the five review-only faults named
  in the close's "Detections made only by the review profile".
- Require package check and CI green, debug comparison passing and skips
  explained. Report time and coverage; neither is an acceptance threshold.

Then delete the archived suite. There is no completeness certificate or
permanent detector map. The Cut 30 campaign was the only full campaign.
Afterwards, a reviewer who doubts a test plants a targeted fault in a scratch
copy, as the Cut 30 cross-reviews did.

## 8. Contract decisions and routing

Resolve these three choices before cutting implementation:

1. **Coverage wording:** amend `contract-verification-release-gates` in the
   rebuild (recommended): replace 80% and threshold enforcement with coverage
   reporting and review. For example, 79% prompts review, not failure.
   Consequence: the contract edit lands in a test cut. Alternatively
   consolidate in governance, recording accepted supersession in
   `inst/design/decisions.md` now; enforcement still ends in the rebuild,
   but pending wording must be maintained. Example: `decisions.md` records
   "coverage threshold superseded" while `contracts.md` still says 80 % until
   the governance cut. Keeping the gate contradicts Section 7.
2. **Structural obligations:** retire automated source censuses/checks in
   `contract-verification-store-and-codebase-gates` (recommended), retaining
   architectural/naming/documentation rules in code review and store/version,
   fingerprint and worker refusals in tests. Explicitly remove the connection
   census, private-caller/condition-class scans, census-tool boundary tests and
   duplicate-substrate/source-reader detector obligations. Example: a new
   store entry is reviewed and tested for old-store refusal. Check fingerprint
   contents against an independent literal result, without enumerating the
   namespace. Consequence: an unreferenced private helper, or a public
   `ledgr_` condition class missing from the condition reference, no longer
   fails anything; review alone catches it. Alternatively retain
   static audits as on-demand `dev/` tools: more automation and scanner
   maintenance, with no test/CI invocation. Example: the maintainer runs the
   census before a release and fixes its findings. Both preserve runtime
   store checks, fingerprint membership and staged-worker identity refusal.
   Consolidate the chosen wording in the rebuild.
3. **Fold stage ownership:** `tools/check-fold-phase-contract.R` parses the
   fold envelope to enforce the stage ownership and P1/P2 isolation that the
   pulse-plumbing synthesis (line 374) and the fold-phase synthesis keep;
   `test-fold-carrier.R` calls it. Section 2's ban on parsing product source
   removes that call. Option A (recommended): run it on demand from `dev/`,
   with no test or CI call, and keep isolation as behaviour tests. Example:
   a P2 write moved into a helper is caught when the maintainer runs it at a
   close review. Consequence: no detection on every push. Option B: delete
   it and rely on review. Consequence: a stage write outside its owner
   reaches `main` unless a value test notices. Either way the rebuild amends
   the accepted-RFC text that keeps the check.

Update `inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md`'s order and obsolete
keep-list/claims/budget obligations when this synthesis is accepted;
`tickets.yml` alone sequences the cut.
In the rebuild, reword `contract-verification-terminal-and-snapshot-gates`
so the eight terminal cases each have a test, with no registry or block
mapping, and remove LTB-0293/LTB-0294, "fast boundary block" and "test lane"
from `contract-verification-store-and-codebase-gates` according to decision
2. Preserve the terminal scenarios, the `run_release.R --release` protocol,
the sealed-snapshot trust boundary and the cross-platform rule-4 roots.
Governance updates agent instructions and stale references; it adds no test
machinery.

**Maintainer decisions (2026-12-03).**

1. Coverage: option A, refined. The rebuild amends
   `contract-verification-release-gates` to keep the aim and drop the gate:
   at least 80 % coverage is the target, reported on every coverage run; a
   drop below 80 %, or a large drop in one change, is raised in review and
   does not fail the build. Precedent: r-lib's codecov setup reports coverage
   as informational, and CRAN does not measure it.
2. Structural obligations: option A. The automated source scans retire; the
   rules stay in review and the runtime refusals stay in tests.
3. Fold stage ownership: option A. `tools/check-fold-phase-contract.R` moves
   to `dev/` and runs on demand (at close reviews), with no test or CI call;
   stage isolation stays covered by behaviour tests. The rebuild amends the
   pulse-plumbing and fold-phase text that keeps the check.

The CI event tiering in Section 4 stays as written.

## Amendment (maintainer, 2026-12-04): one full fault campaign

Accepted by the maintainer on 2026-12-04, recorded in Cut 30 LDG-3311.
Run 3 is the last full fault campaign: recurring campaigns would bring back
the retired test machinery. Afterwards, a reviewer who doubts a test plants a
targeted fault in a scratch copy, as the Cut 30 cross-reviews did. There is no
campaign schedule or CI step. Once its records are filed in the cut evidence,
the campaign tooling is deleted; the tag, cut evidence and git history stay.

| Target artifact | Section | Disposition | Replacement |
| --- | --- | --- | --- |
| This synthesis | Section 3, campaign scripts retained after archive deletion | Amended | This amendment: delete campaign tools after filing records; retain tag, cut evidence and git history |
| This synthesis | Section 7, full campaigns after substantial suite changes and before release | Superseded | This amendment: Cut 30 is the only full campaign; subsequent targeted faults are planted by reviewers in scratch copies |
| This synthesis | Section 7, Cut 30 campaign acceptance and miss investigation | Unchanged | Section 7 |
