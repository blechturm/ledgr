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

`R-CMD-check.yaml` tiers its work instead of running the full matrix on every
push. A `plan` job decides, and its step summary names the event, the ref, the
tier, and whether the run was skipped.

| Event | Tier | What runs |
| --- | --- | --- |
| Branch push touching code | quick | Ubuntu with R release and the minimal-dependency job |
| Branch push touching only `inst/design/**` or `docs/**` | none | plan only; check jobs do not run |
| Push to `main`, tag `v*`, any pull request, nightly 04:17 UTC | full | Ubuntu (R release and the declared R floor), Windows with `R CMD check --as-cran`, minimal-dependency check and coverage on Ubuntu R release |
| `workflow_dispatch` | chosen | the `tier` input, defaulting to full |

Each package-check job runs the whole ordinary suite. The platform matrix
runs the README cold-start check and compares outputs and refusals with
internal debug off and on in fresh processes. The Ubuntu minimal-dependency
job checks the package with hard dependencies and direct test/check
dependencies, with unrelated suggested packages absent. This is not a
separate test profile. See [running the suite](../../tests/README.md#running-the-suite).

Three consequences for the release gate:

- **Quick CI does not prove the full tier.** A green branch run means the
  Ubuntu package and minimal-dependency checks passed. Windows, the R floor and coverage
  are not exercised until the branch reaches `main`, opens a pull request, or
  gets a dispatched full run. Do not treat a quick run as the merge gate for a
  release branch.
- **A design- or site-only push can stop after planning.** That is not a stuck queue. Read the
  `plan` job summary before waiting on a run that will never appear.
- **Cancelled branch runs are expected.** Concurrency supersedes an in-flight
  run when the same branch is pushed again. `main` and release tags are never
  cancelled.

Record test time without a local or hosted test-time gate; check CRAN check
time before submission. Existing product performance obligations are separate.
Report coverage with an 80% review target, not a pass/fail threshold. Test
failures, including actual failures during coverage, are not waived by this.

The nightly schedule fires only from the default branch, so a release branch
gets no nightly coverage of its own. The tiering is deliberately asymmetric
about risk: every failure class recorded above was an ubuntu failure class, and
ubuntu still runs on every code push, while windows is the platform the
maintainer and the agents already develop on locally.

The pkgdown site is no longer built inside `R-CMD-check`; `pkgdown.yaml` owns it
on `main`. The local pkgdown build in the release order below is therefore the
first place a documentation break surfaces.

## Release Order

1. Finish the release ticket on the release branch.
2. Run the local gates before merge:
   - the whole suite with debug on before load, as in
     [running the suite](../../tests/README.md#running-the-suite);
   - README cold-start under installed-package semantics:
     `Rscript --vanilla tools/check-readme-example.R`;
   - `R CMD check --no-manual --no-build-vignettes`;
   - `Rscript tools/render-vignettes-gfm.R --check --all`, which re-renders
     every article into a temporary directory and fails if a committed `.md`
     render is stale; the documentation-contract pins read those renders;
   - `tools/check-coverage.R` when coverage behavior changed;
   - pkgdown build when documentation, vignettes, or pkgdown changed.
   Use release-gate timeouts, not short exploratory command timeouts. Full
   package tests can legitimately run for more than seven minutes on Windows,
   and full Quarto/pkgdown documentation renders can exceed two minutes. Start
   release-gate commands with a timeout budget large enough for the expected
   gate, for example 15 minutes for full `testthat::test_local()` and at least
   7 minutes for a full Quarto render. If a command times out while printing
   normal passing progress, rerun it once with the release-gate timeout before
   treating the result as a failure. Record both the timeout and the successful
   rerun in the release-ticket closeout notes.
   The README cold-start check is cheap relative to the rest of the release
   gate and catches installed-package example drift that ordinary source tests,
   vignette renders, and `R CMD check --no-build-vignettes` can miss. Run it
   unconditionally during the final release gate, and rerun it after any README,
   public quick-start, required-argument, or installed-package-semantics change.
3. Verify agent-facing release context:
   - `AGENTS.md` names the current active spec packet and tickets;
   - `AGENTS.md` does not point agents at a completed packet as the active
     source of truth;
   - `AGENTS.md` keeps the one-execution-path/fold-core invariant aligned with
     `inst/design/contracts.md`;
   - `inst/design/README.md`, when present, lists any new, moved, or
     retired design files and keeps the current-cycle pointer accurate;
   - any cycle-specific instructions that will become stale after release are
     either updated during the release gate or explicitly scheduled as the first
     prep task for the next cycle.
4. Run the local WSL/Ubuntu gate for any change touching executable R code,
   DuckDB persistence, snapshots, file paths, time zones, vignettes, pkgdown, or
   CI.
5. Push the branch and wait for branch CI. The quick tier runs the Ubuntu
   package and minimal-dependency checks when applicable.
6. Dispatch the full tier on the release branch and wait for it, so Windows,
   the declared R floor and coverage are exercised before the merge rather
   than after it:

   ```sh
   gh workflow run R-CMD-check.yaml --repo blechturm/ledgr \
     --ref <release-branch> -f tier=full
   ```

7. Merge to `main` only after both the branch run and the dispatched full run
   are green.
8. Wait for `main` CI to be green on both workflows.
9. Move the release tag only after `main` is green.
10. Wait for the tag-triggered CI. The tag is not release-valid until its own CI
    is green.
11. Create or update the GitHub Release for the existing tag and mark it
    latest. Do this only after tag CI is green. Do not recreate or force-push the
    tag just to update release notes.
12. For a release that goes to CRAN, check it on CRAN's own Windows machines
    through win-builder before submitting: `devtools::check_win_release()`,
    `devtools::check_win_devel()` and `devtools::check_win_oldrelease()`, and
    wait for their mailed results. CI's windows job approximates CRAN's check;
    win-builder is CRAN's check.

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

Use tags deliberately. A tag push is a release candidate, not a proof of
release readiness.

```sh
git rev-parse HEAD
git rev-parse vX.Y.Z
git tag -f vX.Y.Z <green-main-commit>
git push --force origin vX.Y.Z
```

After pushing the tag, check the tag run directly:

```sh
gh run list --repo blechturm/ledgr --limit 8
gh run view <run-id> --repo blechturm/ledgr
```

Avoid open-ended polling. Prefer periodic status checks, or use
`gh run watch <run-id> --exit-status` only when you are prepared to wait through
the whole run.

## GitHub Release Entry

The GitHub Releases page is separate from git tags. Creating or editing a
GitHub Release for an existing tag does not push code and does not trigger the
current ledgr CI workflows, because the workflows listen to `push`,
`pull_request`, `schedule`, and `workflow_dispatch`, not `release`.

After tag CI is green, create or update the release entry from the existing
tag:

```sh
gh release create vX.Y.Z \
  --repo blechturm/ledgr \
  --title "vX.Y.Z Short Release Title" \
  --notes "Short release summary." \
  --latest
```

If the release entry already exists, update it instead:

```sh
gh release edit vX.Y.Z \
  --repo blechturm/ledgr \
  --title "vX.Y.Z Short Release Title" \
  --notes "Short release summary." \
  --latest
```

Prefer curated release notes over dumping the whole `NEWS.md` file. The release
notes should name the user-facing theme, the most important compatibility note,
and any headline measurement or migration point. Leave full detail in `NEWS.md`
and the release-ticket completion notes.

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

This local Linux gate is early warning only. It does not replace branch CI,
`main` CI, or tag-triggered CI. A local WSL pass is useful evidence; it is not a
release certificate.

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

Coverage reruns tests under instrumentation. Its percentage is reported;
below 80% or a large drop raises a review question, not a failing build.
For v0.1.7.2, Ubuntu occasionally aborted in native code during
this coverage run even when:

- README cold-start passed;
- acceptance tests passed;
- `R CMD check` passed;
- pkgdown passed;
- local Ubuntu coverage passed.

Coverage runs only on the full tier's ubuntu leg, so a coverage failure is a
`main`, tag, pull-request, nightly, or dispatched-full signal, never a quick
branch run. The CI coverage step should run one coverage collection attempt per
workflow job. If a coverage-only native abort or instrumentation read failure
happens after README, acceptance tests, `R CMD check`, and pkgdown have passed,
rerun
the failed job once and record the evidence. Do not hide three expensive
coverage attempts inside one CI job by default; that makes failures slower and
less legible.

If the rerun fails too, treat the execution failure as a release blocker and
inspect the log. A low reported percentage is not that failure.

## What Counts as Green

A release tag is ready only when all of the following are true:

- local Windows or primary development checks passed;
- local WSL/Ubuntu gate passed when the ticket touched OS-sensitive behavior;
- `AGENTS.md` points to the active design context for the release or the next
  prep cycle, and does not contain stale active-cycle instructions;
- `inst/design/README.md`, when present, reflects all design-document additions,
  moves, removals, and current-cycle context;
- the dispatched full-tier run on the release branch is green, or the branch
  reached `main` through a pull request whose run was full tier;
- `main` `R-CMD-check` workflow is green, which is always the full tier;
- `main` pkgdown workflow is green;
- tag `R-CMD-check` workflow is green;
- no failed run remains unexplained as a real package failure. Cancelled branch
  runs and skipped docs-only pushes are not failures.

Old failed runs can remain in the GitHub history. They are acceptable only when
a newer run on the same intended release commit or tag is green and the failure
mode is understood.
