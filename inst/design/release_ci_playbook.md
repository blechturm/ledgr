# ledgr Release CI Playbook

Role: living; release procedure and evidence routes.
Status: working
Authority: the [release-gates contract](contracts.md#contract-verification-release-gates)
and the active release cut govern verification. The certification transition
is routed to [WS13](rfc/README.md#release-candidate-ci-evidence).

This playbook records the release-gate lessons from v0.1.7.2. It is meant for
maintainers and coding agents working the final release ticket.

## What Went Wrong in v0.1.7.2

The release was not blocked by one bug. It was blocked by several different
classes of failure that looked similar from the outside:

- **DuckDB cross-connection visibility on Ubuntu.** Windows read-after-write
  behavior was forgiving. Ubuntu exposed cases where a write connection had
  committed data, but a fresh read connection did not reliably observe mutable
  metadata until an explicit checkpoint had happened.
- **DuckDB native instability on parameter-bound metadata queries.** The
  original comparison metadata query used a complex SQL shape with joins,
  subqueries, window-like aggregation, and DBI parameters. On Ubuntu CI this
  could abort inside DuckDB native code. The fix was to simplify metadata reads
  and do enrichment in R.
- **Main and tag CI are separate evidence.** A green `main` run does not prove a
  moved release tag is green. Tag pushes create a fresh workflow run on fresh
  runners, with fresh dependency installs and timing.
- **Coverage is not the same gate as `R CMD check`.** The coverage step runs the
  installed test suite again under `covr` instrumentation. That adds another
  layer around native code. A coverage-only native abort can happen after the
  strict package check already passed.
- **Local WSL parity is useful but not complete.** Matching Ubuntu and R
  versions reduces drift, but it does not perfectly match GitHub Actions runner
  timing, filesystem, package binaries, or process scheduling.

The practical lesson: treat each failed step as a separate signal. Do not call a
release ready because a similar run passed elsewhere.

## CI Tiers

The ordinary check workflow uses a planner. A quick push stops after planning
only when the diff is usable, nonempty and entirely under `inst/design/` or
`docs/`. Read the plan before waiting for check jobs.

| Event | Tier | Checks |
| --- | --- | --- |
| Ordinary branch push | Quick | Ubuntu R release and the minimal dependency check, unless the planner skips them |
| Main push, pull request or nightly at 04:17 UTC | Full | Ubuntu R release and the declared R floor, Windows `--as-cran`, minimal dependencies and Ubuntu coverage |
| Ordinary manual dispatch | Quick or full | Full by default |
| Paired cert push or certification dispatch | Certification | The gates below for one candidate SHA |

Ordinary runs may cancel superseded runs on the same ref, except on main.
The release workflow excludes cert refs, evidence refs and tags from ordinary
push CI. Certification has no path filter and does not cancel in progress.
Nightly also requires G3 from its own verified build. The schedule runs on the
default branch. Manual pkgdown builds are read-only and return a site artifact.

| Gate | Owner | Class | Required result |
| --- | --- | --- | --- |
| G0 | LDG-3471, source build | Blocking | Check out the candidate and build once with normal vignettes. Record original artifact ID and SHA-256. Every consumer verifies the bytes before use. |
| G1 | LDG-3471, lint | Blocking | Existing configuration and tool versions, with `--fail-on-findings=true`. |
| G2 | LDG-3471, Ubuntu checks | Blocking | Pass acceptance before package check. Use the whole suite in both debug modes for acceptance. Run separate Ubuntu R release package checks with debug on and off, setting `LEDGR_INTERNAL_DEBUG` before each check. Keep the declared R floor with current dependencies, README cold start and installed debug comparison. |
| G3 | Cut 73 owns the floor, LDG-3471 owns CI | Blocking | On Ubuntu R 4.6.0 restore and verify the exact committed manifest, including `check_only`. Block on an unavailable source or any manifest difference. Install from the verified archive, run `R CMD check --no-manual --no-build-vignettes`, then run README cold start from that archive. |
| G4 | LDG-3471, Windows check | Blocking | Run `--as-cran` and installed debug comparison. Use the library made by `R CMD check` for comparisons on both Linux and Windows. G2, G3 and G4 must show a collation order that differs from C. |
| G6 | LDG-3471, coverage | Blocking execution and report. Advisory percentage. | Run coverage once in a clean job from the unpacked verified archive. Report the percentage and least-covered files. Review results below 80% or with a large drop. |
| G7 | LDG-3471, certification site | Blocking | Run `tools/render-vignettes-gfm.R --check --all` and build pkgdown once. Record the digest of the complete, unambiguously encoded and deterministically ordered list of relative paths and file hashes, including dotfiles. |
| G9 | LDG-3472 and registered record owners | Blocking | Verify the two-clone terminal pack and each applicable registered record. |
| G10 | LDG-3471, final verdict | Blocking | Always reconcile complete native job and step reads, `needs` and committed expectations. Require a completed successful run and successful G10. |
| G11 | LDG-3471, minimal dependency check | Blocking | On uncached Ubuntu R release, enumerate all visible libraries and refuse Suggests outside the recursive hard dependencies of ledgr, testthat and named check tools. Run `R CMD check --no-manual --no-build-vignettes --ignore-vignettes` with `_R_CHECK_FORCE_SUGGESTS_=false`. The TTR-free native-record copy case must run and stay out of the skip report. |

G5 and G8 are retired. For archive acceptance, inspect actual commands and
digest traces for every G2, G3, G4 and G11 leg, the regular README cold start,
both floor installs and the floor check, and G6 extraction and working directory.
Read `README.Rmd` from the exact checkout. A checkout install, missing trace
or second certification source build fails review.

For G10, inspect jobs in the attempts that ran them. Refuse missing, failed,
cancelled or improperly skipped mandatory results. Allow only listed
conditional skips with a verified false predicate and recorded reason. Mandatory
checks use `fail-fast: false` for matrices and no `continue-on-error`. Keep
native job and attempt IDs, conclusions, links, commands, durations,
environments, toolchains, dependency versions and sources, hashes and the
smallest useful failure block. Upload evidence on failure when the runner can
finish it. Record test time and governance reporting as advisory. Check CRAN
check time only when submitting to CRAN.

## Release Order

### Release checklist

- [ ] Confirm the accepted release sequence and required cuts are integrated.
  Verify Cut 71 close for LDG-3461, LDG-3462 and LDG-3464, and the separately
  reviewed and maintainer-accepted LDG-3463 transition and shared read-only
  constructor. Keep the original pin and historical control immutable.
- [ ] Require Cut 73's qualified independent close for LDG-3469/3470.
  Restore with `build_library.R --restore --manifest=<committed-manifest> --lib=<fresh-library>`,
  verify with `verify.R --manifest=<committed-manifest> --lib=<fresh-library>`,
  then run `run_floor_checks.R --root=<checkout> --tarball=<G0-archive> --lib=<fresh-library> --out=<fresh-logs>`.
  Keep final-candidate local Windows floor proof and hosted Ubuntu G3 proof.
  Obtain fresh qualification if the floor inputs change.
- [ ] Require the lint cleanup and green G1, WS12 close, a clean early site
  check and accepted frozen WS3/WS9 records. Repeat the integrated script and
  export scan after Cuts 65 and 68.
- [ ] Align `release/v0.3.0`, DESCRIPTION, NEWS and routing documents. Check
  that AGENTS.md names the active packet and tickets, keeps the single fold
  core aligned with the contracts, and routes away from completed packets.
  Check that the design index covers new, moved and retired design documents
  and points to the current cycle. Update expiring instructions or schedule
  them as the first prep task of the next cycle.
- [ ] Run the local acceptance suite in both debug modes before package check.
  Set debug before loading ledgr. Build the package, run
  `R CMD check --no-manual --no-build-vignettes`, and compare debug modes on
  the installed package. Run `Rscript --vanilla tools/check-readme-example.R`,
  `Rscript tools/render-vignettes-gfm.R --check --all`, coverage and pkgdown.
  Rerun README cold start after changes to README, public quick-start,
  required arguments or installed behavior. Use release timeouts, for
  example 15 minutes for the full suite and at least 7 for Quarto. If normal
  passing progress hits a short local timeout, rerun once with a release
  timeout and record both results.
- [ ] Run the local WSL/Ubuntu gate when triggered by the release-gates
  contract. Keep the Linux suite and package check, and the narrow DuckDB
  and documentation checks when triggered.
- [ ] Confirm the standing Sharadar carried-bars disclosure and its
  documentation-contract test. Resolve triggered records and complete the
  exact-candidate two-clone terminal proof below.
- [ ] Complete the independent second-machine handoff with the installed
  candidate, a clean session and the public example, without the sender's
  paths or scripts. Verify the macro plan's inspection and explicit rerun.
  A failure returns to the owning cut and voids the candidate.
- [ ] Complete the disposable rehearsal separately. Bring the authorized,
  reviewed workflow-only bootstrap into candidate ancestry before freezing.
  It installs the publisher and removes the old Pages trigger and deployment.
  Keep the January 4 to 5 product freeze objective and its current definition.
  The tooling completion date remains open pending bounded assessment.
- [ ] Certify only after candidate readiness passes. Include reviewed tooling
  in the candidate SHA. Any later SHA change requires fresh certification
  and candidate-bound proof, including terminal qualification. Carry forward
  registered records only under D5.
- [ ] Record the successful run and G10 in the
  [qualification record](ledgr_v0_2_3_spec_packet/qualification_record_template.md).
  Obtain explicit maintainer approval for production publication and follow
  the publication and read-back steps below.
- [ ] If submitting to CRAN, check CRAN check time and submit the exact G0
  bytes to win-builder for release, devel and oldrel. Wait for the mailed
  results before CRAN submission.

### Candidate and terminal evidence

Use matching write-once `refs/heads/cert/v0.3.0-<n>` and
`refs/heads/evidence/v0.3.0-<n>`, or the matching `cert/scratch-<case>-<n>`
and `evidence/scratch-<case>-<n>` branches. Push evidence first. On cert push,
resolve the paired evidence SHA once. On dispatch, both SHAs must match the
selected cert ref, candidate checkout and paired evidence ref. Refuse missing
or mispaired inputs. Scratch runs are development evidence only. Use screened
synthetic or authorized inputs, read-only Actions and contents permissions, and
no persisted checkout credentials.

In two fresh clones of the exact candidate, use separate checkout paths and
separate fresh output directories outside the checkouts. In each, run
`run_release.R --release terminal <clone> <out>`, then
`check_terminal_record.R <out>/terminal_release.json --repo=<clone> --self-test`.
Capture stdout, stderr and both exit codes. Require zero exits and markers
`LEDGR_TERMINAL_RELEASE_OK` and `LWREG_TERMINAL_CHECK_OK`. Refuse `--accept`
and `LEDGR_TERMINAL_PIN_UPDATED`. Keep the local proof of clean inputs, native
files, loaded library, interruption, rollback and economic assertions. The
whole payloads must agree exactly.

Put the complete outputs, including `terminal_release.json`, `build.json`,
`build.log` and captures, under `dev/release_evidence/terminal/clone-1/` and
`clone-2/`. Screen paths, files and logs before hashing or pushing. Cover
every payload and capture file in `manifest.csv`. Use one write-once,
additions-only evidence commit with the candidate as its sole parent.

G9 verifies the parent, scope, complete manifest, immutable pin and accepted
transition blobs, candidate SHA and version, distinct paths, commands, exits
and markers. Use the shared LDG-3463 read-only constructor in the fixture,
standalone checker and G9. For each clone require `check_provenance()` to
pass and `check_terminal()` to return no errors. Compare whole payloads.
G10 and publication must bind both SHAs, all evidence file hashes including
the manifest, both compilers and native output digests, both blobs and every
G9 outcome. Missing or mismatched bindings block.

### Registered records

| Record | Owning review | Trigger and proof |
| --- | --- | --- |
| H1 revision 3 | WS3/WS9 frozen-build review | History preparation, worker transport or fold memory changes. Check the screened paired Windows Sharadar record against the local observer output and measurement rules. Require five raw-byte median limits, parity, staging referral and read-side evidence. |
| Installed rule 5 | Snapshot installed-gate review | Encoder, verifier, engine or declared inputs change. Use matched installed tiny/default and one-thread evidence, original verdict and any separate disposition. Use the owning Cut 33 or Cut 57 `check-pairs.R`. Refer one-thread losses to the maintainer. |
| Rule-4 golden roots | Snapshot and causal-history review, with release lead currency check | Golden inputs, encoding or engine change. Check the Cut 16 WS40 Sydney/New York corpus and Windows and hosted Ubuntu proof against the pins and platform outputs. Keep the encoder's separate platform pins. |
| Sharadar | WS3/WS9 or owning real-data review | Declared input, workload or affected path changes. Use screened aggregate continuity, scale or WS4b proof and the corresponding `check_record.R` or `check_realdata_accepted_differences.R`. Keep source data local. |
| Triggered WSL | Affected ticket's owning review | The contract or playbook triggers Linux checks. Check the committed proof against local logs and the exact source SHA. |

Require current accepted proof or rerun. Missing, stale or corrupted applicable
proof blocks. Where there is no hosted checker, use the independent owning
review and record the checked proof and verdict. Stop for maintainer disposition
if the owner cannot validate it. Record the owner, invalidation set, source SHA,
environment, reproduction, checker or local proof and disposition. Put D5
`rerun`, `reuse` or `not_applicable` in the owning workstream's
`release_evidence`. Give reasons for reuse and non-applicability. Undeclared
dependencies require rerun.

### Rehearsal checklist

- [ ] Obtain separate authorization for the reviewed bootstrap and for the disposable repository and its
  bounded writes. Screen contents and record material differences from
  production and what they leave unproven. Retain the non-public dry run and
  compare production refs, Releases and Pages deployments before and after.
- [ ] Prove D11 at setup and again on change. Allow a fast-forward of main and
  creation of a new `v*` tag. Refuse force-push and deletion of main, and
  update and deletion of an existing `v*` tag. Main has no required status
  check. Record the effective configuration. Test the publisher's workflow
  token for complete reads of inherited rules and bypass actors. An incomplete
  read stops publication. The maintainer decides whether a read-only credential
  is needed for that call.
- [ ] Prove bootstrap discovery, exact selected-ref publisher provenance,
  fast-forward eligibility and absence of old Pages deployment. Verify Pages
  policy admits the actual eligible dispatch ref. Fast-forwarding main leaves
  that ref unchanged.
- [ ] Show the protected job waiting before its first step. Require the
  maintainer as reviewer, with self-approval allowed. Record G10 review and
  explicit approval. In Claude Code and Codex prove confirmation for approval,
  tag push and Release creation under auto mode and allowlists. Removing
  each applicable ask rule must fail its witness.
- [ ] Use the real publisher and real certification input. Show refusal without
  writes for scratch, unsuccessful and foreign runs, changed workflow and
  changed helper separately, altered archive or site, dropped Pages dotfile,
  mismatched evidence parent, missing G10 terminal binding, changed or incomplete
  ruleset, non-fast-forward main, an existing tag and denied Pages admission.
- [ ] On the disposable default branch, manually dispatch the nightly entry.
  Show G3 restores, verifies and checks as in certification.
- [ ] Prove ordered writes and interrupt after the Release exists and before
  Pages succeeds. Show the always-run record of completed writes and outstanding
  deployment. Read back the refs and assets. After explicit maintainer
  disposition, complete only the outstanding deployment with certified
  contents. Verify deployment and protection against repeated writes. Install
  the released archive in a clean library and run the candidate README example.
- [ ] Read back the Markdown, bundle and complete terminal attachment without
  Actions logs or artifacts. Reconstruct the run, identities, outcomes and
  dispositions. Retain diagnostics from a planted gate failure. Record remote
  critical path, total and attended time, queues, cold and warm setup, Windows
  check and artifact transfer. Every exercise and measurement is required.

## Design Index Maintenance

`inst/design/README.md` is the canonical map of design documents once it exists.
Keep it current as part of ordinary work, not only at release time.

When adding, moving, renaming, or retiring any cross-cycle design document:

1. Update `inst/design/README.md` in the same change, or record why the document
   is intentionally not indexed.
2. Update `AGENTS.md` if the active packet, current-cycle pointer, or agent
   startup reading order changes.
3. Update path references in affected design documents.
4. At the latest, verify the design README during the release gate before merge
   and tagging.

Versioned spec packet internals do not need every file listed individually, but
the active packet directory itself should be discoverable from the design index.

### Ticket-cut design-memory duties

When a ticket cut promotes a `horizon.md` entry into committed scope, the cut
must remove that entry from active parking in the same change. Preserve its
body in `horizon_archive.md`, keep the exact old heading in `horizon.md`, and
make that heading a redirect to the owning packet or ticket. A copied backlog
entry is not a redirect and leaves two apparent owners.

### Release-closeout design-memory duties

Before a release closes:

1. Update `inst/design/README.md` and `AGENTS.md` to name the next current
   release, packet and normal navigation routes.
2. Remove a row from `inst/design/decisions.md` only after its rule has an exact
   replacement heading in `contracts.md` or another standing binding document;
   link that replacement in the closeout.
3. Verify that no obligation owned by a ticket remains under `Obligations open`
   in `inst/design/rfc/README.md`.
4. Reconcile every horizon reference in the release packet. It must resolve to
   either a deliberately parked active entry or an exact-heading redirect whose
   disposition is promoted, refuted, dropped or retained as measured evidence.
   Stale active prose is a
   closeout defect.

## Release-Gate Ticket Requirements

Every final release-gate ticket must point future maintainers and agents at
this playbook before local verification starts. The ticket should include:

- `inst/design/release_ci_playbook.md` in its source references;
- a task to read this playbook before running or updating release gates;
- an explicit local-gate checklist naming:
  - full package tests;
  - `Rscript --vanilla tools/check-readme-example.R`;
  - `R CMD check --no-manual --no-build-vignettes`;
  - `Rscript tools/render-vignettes-gfm.R --check --all`;
  - `tools/check-coverage.R` when coverage behavior changed or coverage is part
    of the release evidence;
  - pkgdown build when documentation, vignettes, README, examples, or pkgdown
    references changed;
  - the local WSL/Ubuntu gate when executable R code, persistence, snapshots,
    vignettes, pkgdown, file paths, time zones, or CI changed;
- a closeout note recording which exact gates ran, which gates were skipped,
  and the accepted reason for every skipped or failed-then-rerun gate.

Do not leave this as an implicit convention. If a release-gate ticket does not
name the playbook and the exact local gates, update the ticket before starting
the gate. This makes the process inspectable in code review and keeps agent
context from depending on memory.

### Standing release-claim gates

A standing claim gate holds for every release until its named evidence lands.
The release-gate ticket checks each one before tagging and records the result
in its closeout note.

- **Reference Sharadar carried bars** (registered 2026-10-05 by v0.2.2
  LDG-2961; v0.2.2 macro plan, release definition of done item 9). No
  release note, README, article or record may claim that the reference
  Sharadar workflow ages halted or untraded carried prices, or prevents fills
  on them, until accepted upstream untraded-bar evidence (ledgr-research
  LFB-027) and a passing end-to-end record are linked. Until then the release
  notes state this boundary verbatim, as the Documentation Contract of
  `inst/design/contracts.md` does: "Halts and untraded sessions that a data
  source encodes as zero-volume bars carrying the previous close, as the
  reference Sharadar data does, are still read as observed prices: they can
  fill and they bypass valuation ageing and freezing." The documentation
  contract test in `tests/testthat/test-documentation-terminal-disclosure.R`
  must pass. Removing the sentence or the test is allowed only in the change
  that links that evidence.
- **Terminal-outcome release fixture** (registered 2026-10-05 by LDG-2961).
  Run `dev/bench/v0_2_2_long_window_regression/run_release.R --release
  terminal <repo> <out_dir>` on the committed release candidate and record
  `LEDGR_TERMINAL_RELEASE_OK`. A semantic change to its checked-in
  `evidence/terminal_release/expected.json` needs the accepted ticket that
  authorizes it, as for the ordinary long-window record.

## Tag Handling

A release tag is valid when it names the candidate of a completed successful
certification run with successful G10 and the approved publication workflow
created it. The publisher requires the release tag to be absent before any
write. Existing release tags cannot be updated or deleted.

## GitHub Release Entry

After approval and before any write, the protected publisher verifies the
reviewed bootstrap on the default branch and in candidate ancestry. Require
`github.workflow_ref` to equal
`<repository>/.github/workflows/publish.yaml@<eligible-full-dispatch-ref>`
and `github.workflow_sha`, checkout and every directly invoked helper to
match the candidate SHA. Verify the repository, certification workflow, eligible
cert ref, head SHA, completed successful named attempt and its successful G10.
Verify the evidence commit's sole parent. Compare the archive, complete site
identity and terminal bindings with the reviewed qualification and run evidence.
Verify the actual Pages package, including dotfiles. Compare the complete
effective ruleset with the recorded configuration. Require a fast-forward of
main, an absent release tag and Pages admission for the actual dispatch ref.
Any incomplete or failed check blocks publication.

After preflight, fast-forward main, create the tag at the candidate SHA, create
the curated Release, then deploy the certified site. The coordinator screens
and supplies the archive, Markdown qualification record and evidence
attachments. The publisher attaches them, including the complete screened
terminal pack. Keep the evidence ref through closeout. Curate the notes around
the user-facing theme, the most important compatibility note and any headline
measurement or migration point. Keep full detail in NEWS and the closeout.

Read back the exact refs, Release assets and Pages deployment against the
certified identities. Install the released archive in a clean library and run
the candidate README example. An always-run step records completed writes and
outstanding work. A failed or unconfirmed deployment stays outstanding until
explicit maintainer disposition. Recovery uses certified assets and completes
only the outstanding actions. The normal publisher still refuses an existing
tag.

At release closeout, read and record the first scheduled run on the production
default branch. Refer a missing or failing G3 to the maintainer.

## Ubuntu and DuckDB Triage

When Ubuntu CI fails around experiment-store behavior:

1. Pull the failed job log with `gh run view --log-failed`.
2. Identify whether the failure is:
   - an R assertion failure;
   - a DuckDB native abort;
   - a coverage-only abort after `R CMD check` passed.
3. Reproduce locally under WSL/Ubuntu with the same class of command:
   - targeted `testthat::test_file()` for a named failing test;
   - the whole suite for cross-test interactions, as in CI: set
     `LEDGR_INTERNAL_DEBUG=1` before loading ledgr;
   - `rcmdcheck::rcmdcheck()` for installed-package behavior;
   - `Rscript tools/check-coverage.R` for coverage-only failures.
4. If fresh connections miss writes, inspect checkpoint placement. User-facing
   metadata mutations that must be visible to later reads should checkpoint
   strictly before returning.
5. If a query crashes in native DuckDB code, simplify the SQL shape before
   trying to tune timing. Prefer simple reads plus R-side enrichment over a
   release-blocking complex query.

Do not weaken tests just because Ubuntu exposed the issue. If the assertion is
about ledgr's persistence contract, fix the persistence path.

### Local WSL/Ubuntu DuckDB Gate

For changes touching DuckDB persistence, schema creation or validation,
snapshots, low-level CSV workflows, executable vignettes, pkgdown, file paths,
time zones, or release CI, run a narrow Linux gate before pushing when WSL or
another local Ubuntu environment is available.

The minimum DuckDB-sensitive gate is:

```sh
LEDGR_INTERNAL_DEBUG=1 Rscript -e "pkgload::load_all('.', quiet=TRUE); testthat::test_file('tests/testthat/test-persistence-current-format.R')"
LEDGR_INTERNAL_DEBUG=1 Rscript -e "pkgload::load_all('.', quiet=TRUE); testthat::test_file('tests/testthat/test-persistence-connections.R')"
```

If the ticket touched executable documentation or pkgdown-sensitive examples,
also run the narrow documentation path that owns the changed example, or a local
pkgdown build when the example owner is not obvious.

Use the local Linux result as early evidence alongside hosted CI and
certification.

### Release-Gate Debugging Guardrails

Remote CI logs define the initial scope. Before editing, record the first
package stack frame and the smallest owning file. The first fix attempt should
stay inside that file and its direct tests unless a minimal reproduction proves
the issue lives elsewhere.

Use this sequence for release-gate failures:

1. Fetch the failed remote log before changing code:

   ```sh
   gh run view <run-id> --repo blechturm/ledgr --log-failed
   ```

2. Write down a one-sentence hypothesis:

   ```text
   The failure is caused by X because Y.
   ```

3. Run the narrowest reproduction first:
   - the exact failing test file;
   - the exact failing test file under targeted `covr` if coverage failed;
   - then the related subsystem tests;
   - only then broader gates.
4. Keep release-gate fixes small. A typical release-gate correction should touch
   one production file and one direct test file. If the fix expands beyond three
   production files, stop and request review before continuing.
5. Do not make broad DuckDB persistence, snapshot, or runner changes unless the
   failed stack points there directly or a minimal reproduction proves that
   subsystem owns the failure.

Full local WSL runs are useful evidence, but they can be noisy. A broad local
failure should not override the first remote stack frame unless the local run
reproduces the same failing path.

### Ubuntu CI Surgery Stop Rule

Ubuntu CI doing its job is not a reason to perform live release-gate surgery.
If making Ubuntu green appears to require broad changes to schema creation,
schema validation, snapshots, persistence, runner behavior, or other core
infrastructure, stop immediately. Do not continue editing toward a green run.

Create a blocker ticket before touching more production code. The ticket must
include:

- the failed CI run id and first package stack frame;
- the exact failing command or narrow local reproduction;
- the smallest known evidence for the suspected root cause;
- the files believed to own the problem;
- a definition of done, including the targeted tests and remote gate that must
  pass;
- a rollback or containment plan if the fix expands.

The release gate should verify release readiness. If it uncovers a design issue,
the correct response is deliberate design work with review, not speculative
editing across the codebase. The release tag is not valid until the blocker is
resolved and the required release gates are green.

### DuckDB Constraint Probe Rule

Runtime schema validators must be read-only. They inspect table and constraint
metadata; they do not intentionally write invalid rows into ledgr tables to
prove constraints are enforced. Constraint enforcement belongs in isolated
tests that own their disposable database connection.

If a test or isolated development helper intentionally triggers a DuckDB
constraint violation, it must leave the connection usable for the next probe. On
Ubuntu under `covr`, a caught constraint violation can leave the connection in a
dirty transaction state unless it is cleared explicitly.

Use an isolated disposable connection, or issue a safe rollback before the error
handler returns:

```r
try(DBI::dbExecute(con, "ROLLBACK"), silent = TRUE)
```

The rollback may fail harmlessly when no transaction is active. The important
contract is that an expected failed probe must not contaminate later DML on the
same connection. Runtime validators should avoid this pattern entirely.

### Stop Rule

If a release-gate debugging session starts producing edits outside the initially
failing subsystem, pause and ask for review. Do not continue accumulating
speculative fixes while the root cause is still uncertain.

## Coverage Triage

Run coverage once per job. Review a result below 80% or a large drop.
Missing output, execution failure and test failure block certification.

### Retry checklist

- [ ] Before the one native **Re-run failed jobs**, record the run, attempt,
  affected job, failure class, original evidence and time.
- [ ] Confirm runner loss, network or mirror failure, or an accepted native-abort
  signature. Through the first rehearsal retain the coverage-only exception
  for a native abort or instrumentation read failure. Require green README
  cold start, acceptance suite, package check and pkgdown, and keep the original
  failure evidence.
- [ ] Refuse product or test failures and ambiguity without maintainer
  disposition. A passing rerun cannot establish first-failure eligibility.
- [ ] Require the same candidate, evidence input and original G0 artifact ID
  and SHA-256 for both attempts. Refuse unavailable or changed original bytes.
- [ ] Preserve both attempts and their dispositions. G10 checks retained
  results in their original attempt and rerun results in the new attempt.
  A second failure blocks release.

## What Counts as Green

Candidate readiness, triggered local and registered evidence, and the
disposable rehearsal must pass. Require both a completed successful
certification run and successful G10 for the exact candidate. Record product,
test and infrastructure failures, unavailable environments, advisory misses
and authorized exceptions separately. Explain each scoped skip and failure
disposition. Ordinary superseded runs and planned docs-only skips are expected.

### Independent census and close

Inventory affected workflow jobs, step IDs, matrices, dependencies and
conditions, playbook prerequisite IDs and stable contract clauses from their
sources before reading the mapping. Reconcile ordinary, nightly, certification,
publication and pkgdown workflows with the gate table. Map every obligation to
an owner or explicit retirement. On a scratch copy, omit Windows debug
comparison and require the census to find it even with a green workflow.
Retain the independent inventory and finding in `dev/audit/ws138/census_review.md`
with `witnesses.md` and `rehearsal.md`.

Independent Type 1 close checks the integrated SHA, actual runs and attempts,
gate and evidence bindings, current settings, readiness and authorized
rehearsal. Reject missing census rows, bindings, rehearsal exercises or
measurements, and obsolete force-tag or tag-CI instructions. The maintainer
writes each operative brief and names its mode. Keep LDG-3463 acceptance
separate. Return `NEEDS_TYPE_2` for a design concern and refer a third
correction to the maintainer. Record verdicts, dispositions and ratios.
Ratios are advisory.
