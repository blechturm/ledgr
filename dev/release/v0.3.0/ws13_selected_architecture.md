# WS13: the selected architecture

Role: design summary for the focused third review and for the operative
briefs that follow. Release lead, 2026-12-30. It restates revision 3 of
`ws13_minimum_alternative.md` for the route the maintainer selected, with
his two corrections applied. The rejected manual-publication route is not
discussed here.

Authority: the maintainer's decisions of 2026-12-30
(`maintainer_decisions_2026-12-30.md`, "Fifth message", plan `7268c2b69`),
installed in the accepted certification amendment on `integration/v0.3.0`
at `8459f56b0` ("Amendments of 2026-12-30"). "S" is the certification
synthesis, "A" the accepted amendment, both under `inst/design/rfc/`.

**What is and is not authorized.** The architectural direction is approved.
Part A may proceed through brief, cut review, registration and
implementation. Parts B and C wait for this review's outcome and their own
briefs, registration and authorization. No publication, production
setting, credential or protection change, and no external repository, is
authorized. All hours are guesses.

## 1. Rule of reading

Every clause of S and A stands as written, with the amendments of
2026-12-30. This document describes mechanisms. Where it does not mention
a clause, the clause is kept, and the cut's census must show its owner.

## 2. Part A: the measured floor

Reuse `dev/bench/v0_2_3_install_floor/`. Regenerate the manifest against
the settled `DESCRIPTION`; apply the measured floors; add a restore path
to `build_library.R` that installs the committed versions from the
recorded sources and never resolves; verify with `verify.R`; run
`run_floor_checks.R` on the archive. Evidence on Ubuntu with R 4.6.0 and
locally on Windows. Witnesses that must fail: one wrong installed version
fails the floor check; an unavailable source is reported as unavailable
and blocks. The `DESCRIPTION` change is integrated and qualified before
the product freeze.

## 3. Part B: certification

One run on one commit. A candidate may have several certificates;
publication names one by run ID and attempt.

1. **`certify.yaml`** starts on a push to `cert/**` or by dispatch with the
   candidate SHA and the evidence SHA. Concurrency is keyed on the SHA and
   does not cancel. No path filter. A checkout that differs from the
   requested SHA refuses.
2. **G0** runs `R CMD build` once, on the normal path that builds
   vignettes, records the SHA-256 and uploads the tarball.
3. **One definition of each check** serves ordinary CI and certification
   where their requirements coincide: lint; Ubuntu current with debug on
   and off; the R-floor leg; Windows; the minimal-dependency job with its
   visible-library check; coverage in its own job. In certification each
   downloads the G0 tarball, verifies its hash and runs in a clean job.
   Jobs do not cancel each other.
4. **G3** restores the manifest exactly and verifies it; the same job runs
   nightly beside the existing matrix.
5. **G7** runs article freshness and builds the site bundle once; the hash
   is taken over the archive that will be deployed.
6. **G9** verifies the terminal evidence item for item as A section 2.3
   lists it, with the path set taken from the accepted LDG-3463 record and
   from nowhere else, and the registered records with their own checkers.
7. **Per-job records.** Each job's last step writes a small record: gate,
   class, owner, SHA, tarball hash, command, environment manifest (runner
   image, R, package versions and sources, compiler, Quarto and Pandoc
   where used), outcome, duration.
8. **G10** reads the records against the gate list, and the run's job list
   from GitHub's API for conclusions and log links. A job without a record
   is an infrastructure failure or unavailable. Only a conditional gate
   with a recorded reason may be absent. It checks every required field
   of D1 and D7 in code (no separate schema file), writes
   `certificate.json` with a schema version and the status table with S's
   failure classes, and fails on anything missing or incomplete.
9. **Retry (D8).** GitHub's "re-run failed jobs", once, and only after a
   retry declaration: a small commit on `retry/<name>`, with the candidate
   as its only parent, that names the run, the failed job, the declared
   transient class (runner loss; network or mirror failure; an accepted
   native-abort signature) and who declared it. G10 in the second attempt
   requires that declaration to predate the attempt, the class to be one
   of the accepted ones, and the first attempt's own record and native
   failure block to be consistent with it: a product or test failure in
   the first attempt cannot be retried. A failure in the second attempt
   blocks certification; a third attempt is refused. Both attempts' job
   lists, records and native references are bound in the certificate, on
   the same candidate and the same G0 tarball. A maximum attempt count
   alone establishes nothing.
9a. **Native failure evidence (D7).** Each record carries the smallest
   failing block the owning tool exposes, copied from that tool's own
   output (testthat's failure summary, the `R CMD check` log's failing
   section, lintr's findings, the checker's refusal line), and the link to
   the native log. Nothing parses logs after the fact, and no second
   evidence store is kept.
10. **Census.** The independent inventory of both workflows, the playbook
    and the release-gates contract, and its set comparison with the
    literal census, run at the cut as S section 5 item 1 requires, with one
    planted omission per source family. Kept as cut evidence.

**Terminal evidence before the run** (A's six conditions): the two local
clones and their checks; the complete pack screened for local paths,
credentials and private data before any push; pushed once as
`evidence/v0.3.0-<n>` with the candidate as its only parent; protected
from update and deletion through closeout; attached to the Release for
retrieval by hash afterwards; locally verified build facts kept apart from
G9's own checks in the certificate.

## 4. Part C: publication

**One implementation.** `tools/publish.sh` holds all publication logic.
`publish.yaml` is a `workflow_dispatch` with the certification run ID and
attempt as input, one job in the protected environment whose required
reviewer is the maintainer, and one call of the script. Rehearsal and
production run the same script and workflow; only the target repository
and the mutation mode differ.

**Sequence** (S D9 as accepted: "After approval it" downloads and
verifies). GitHub evaluates an environment's protection rules before the
job is sent to a runner, so nothing inside the protected job can run
before the approval. There is no separate pre-approval stage.

1. The maintainer reads the certification record (the certificate and its
   status table).
2. The maintainer dispatches `publish.yaml` and approves the protected job.
3. The script verifies everything below against the state at that moment.
4. Only when every verification has succeeded do the mutations begin.

**After approval and before any write, changing nothing,** the script
establishes:

1. the run is this repository's certification workflow at the candidate
   SHA, the named attempt succeeded and G10 passed;
2. the downloaded certificate names that same repository, workflow, run,
   attempt, candidate and version and carries every terminal binding;
   anything missing refuses;
3. tarball, site bundle and evidence pack match the certificate's hashes;
4. **provenance:** the executing `publish.yaml`, `tools/publish.sh`, the
   site-deployment workflow and every helper the script calls that
   determines verification or mutation are byte-identical to the
   candidate's versions (compared by blob hash against the candidate
   commit); any difference refuses;
5. `main` can fast-forward to the candidate and the tag does not exist;
6. the live ruleset equals the recorded configuration; the Pages policy
   admits the deployment's ref;
7. the current refs, Releases and Pages deployment, as the inventory.

All refs are read and written by full name.

**Then the mutations, in this order** (D9 as amended):

1. fast-forward `refs/heads/main` to the candidate;
2. create `refs/tags/vX.Y.Z` at that commit;
3. create the curated Release with the tarball, the certificate and the
   evidence pack;
4. deploy the certified site bundle unchanged: the deploying job verifies
   the bundle's hash and uploads that same archive before it deploys;
5. read back the remote refs, the Release assets' hashes, the deployment
   and the served site against the bundle; install the released tarball in
   a clean library and run the README example; write the publication
   record with URLs and hashes.

**Partial publication.** The script writes a publication record after
every completed mutation. If a step fails or cannot be confirmed, the
record says exactly what was written and what is outstanding, and the run
ends as failed. A failed or unconfirmed site deployment stays outstanding
until the maintainer disposes of it. Nothing is rebuilt, no artifact is
substituted, no completed mutation is repeated blindly, and publication is
not declared successful. A later run for the same certificate continues
only from that record and only with the maintainer's approval in the
environment; a tag or Release found without the record refuses.

**Workflow changes S requires:** remove the tag-triggered full tier and
the main-push site build; keep a manual site-only dispatch; exclude
`cert/**` and `evidence/**` from ordinary pushes.

**One-time settings (owner, each needing separate authorization):** the
ruleset of D11; the publication environment; the Pages policy for the
dispatch ref; `ask` rules in the agent clients for dispatch, approval, tag
push and Release creation, also under auto mode; the bootstrap of the
publisher on `main`.

## 5. Ruleset verification and the rehearsal

D11 stands with all six outcomes. The plan below is an outline; the
bounded rehearsal plan itself is a separate deliverable for the
maintainer's authorization.

**A disposable repository** with synthetic or screened content: a small
package that builds, a `main`, the same workflows, the same ruleset,
publication environment and Pages setting as production will have. On it,
with real writes:

| Exercised | Shows |
| --- | --- |
| A certification run, then one with a planted failing gate | The certificate, the status table, G10's refusal |
| Fast-forward of `main` and creation of a `v*` tag by the publisher | Two permitted outcomes of D11 |
| Force-push and deletion of `main`; update and deletion of an existing `v*` tag | The four refusals of D11, on real refs |
| The protected-environment wait; an agent stopped at the prompt; the maintainer's approval releasing the job; the witness failing with the rule removed | D10 and S section 5 item 6 |
| A changed `publish.yaml`; a changed `tools/publish.sh`; a foreign run; an unsuccessful run; altered tarball, site bundle and certificate digests | The refusals before any write |
| Download of the site bundle from the certification run and its unchanged deployment | The least certain technical step |
| A publication interrupted after the tag and after the Release, then continued from the record | Partial publication and controlled recovery |
| Timings: queue, cold and warm setup, Windows, transfer, total, attended | D12's measurements |

**On production, without writes:** the same script in its non-mutating
mode against a rehearsal certification run, with the exact requests
recorded and the inventory compared before and after; and the comparison
of the live ruleset with the recorded configuration, including a planted
difference.

**Differences the rehearsal cannot remove:** the repository's name, age,
plan and history; the real package's size and build time; the real Pages
site and its custom settings; inherited or organization-level rules, if
any; token scopes of the real sessions. **What it cannot establish:** that
the production settings were entered identically (the comparison of
configurations covers that), and the first real deployment of the real
site.

## 6. Itemized estimate

Hours as agent / independent review / attended maintainer. Guesses, taken
item by item from `ws13_tooling_sizing.md` and adjusted for the selected
route. The provisional 91 to 154 hours is low at its lower end: sharing
the checks saves maintained lines more than first effort, and the
disposable rehearsal is now included.

| Item | Hours | Main driver |
| --- | --- | --- |
| **A.** `DESCRIPTION` floors and regenerated manifest | 4 to 7 / 2 to 3.5 / 0.5 to 1 | Re-resolving the frozen graph |
| **A.** Restore path, verifier, two failure witnesses | 4 to 8 / 1.5 to 3 / 0.25 to 0.5 | Linux system libraries; sources |
| **A.** Ubuntu and Windows qualification record | 2 to 3 / 1 to 2 / 0.25 to 0.5 | Existing runner |
| **Part A** | **10 to 18 / 4.5 to 8.5 / 1 to 2** | |
| **B.** `certify.yaml`, G0, triggers, concurrency | 4 to 7 / 1.5 to 2.5 / 0.25 to 0.5 | Two entry paths, artifact handoff |
| **B.** Shared checks: lint, Ubuntu legs, Windows, minimal, coverage | 12 to 20 / 5 to 8.5 / 0.25 to 0.5 | Untangling the jobs from the event planner |
| **B.** G3 hosted and nightly; G7 with the bundle | 6 to 10 / 2 to 4 / 0 | Bundle format for the later deployment |
| **B.** G9 terminal: pack, screening, evidence ref, refusal matrix | 7 to 12 / 3 to 5 / 0.5 to 1 | The refusal matrix; waits for LDG-3463 |
| **B.** G9 registered records | 4 to 7 / 2 to 3 / 0.5 to 1 | Several record owners |
| **B.** Per-job records, G10, retry rule | 5 to 9 / 2.5 to 4 / 0.5 | Field validation, both attempts |
| **B.** Census, contract, playbook, register | 6 to 10 / 3 to 5 / 0.75 to 1.5 | Independent inventory |
| **Part B** | **44 to 75 / 19 to 32 / 2.75 to 5** | |
| **C.** `tools/publish.sh`: verification, provenance, writes, record, read-back | 9 to 15 / 4 to 6.5 / 0.5 to 1 | Four write surfaces; recovery |
| **C.** `publish.yaml`, environment, bootstrap, site-deployment input | 5 to 9 / 2 to 4 / 1 to 2 | Unchanged transfer of the bundle |
| **C.** Ruleset, client `ask` rules, briefs, setup record | 4 to 8 / 2 to 3.5 / 1.5 to 3 | Owner settings and prompt witnesses |
| **C.** Disposable repository: setup, the exercises of section 5, record | 8 to 14 / 3 to 5 / 2 to 4 | Mirroring settings; interrupted runs |
| **Part C** | **26 to 46 / 11 to 19 / 5 to 10** | |
| **Total** | **80 to 139 / 34.5 to 59.5 / 8.75 to 17** | **123 to 216 in all** |

Against the draft's 125 to 223 hours this is nearly the same effort. What
the selected route changes is what the project owns afterwards: two new
workflow files instead of three, one publication implementation instead of
a publisher and a rehearsal driver, no schema file, no separate record
files, about 250 to 450 fewer lines of script. The five largest items
(shared checks, G9 terminal, the publication script, the disposable
rehearsal, the census with the document changes) are all bound by an
accepted requirement.

## 7. Assumptions to settle by witness or rehearsal, not by design

- Same-repository reuse of a workflow definition runs the caller's commit.
- Artifacts of successful jobs survive "re-run failed jobs".
- One run can download another run's artifacts by run ID with read
  permission.
- The Pages deployment accepts an archive the deploying job downloaded and
  uploaded again unchanged. If not, the site digest has to be defined over
  the file tree, which would return to the maintainer.
- The rulesets API returns the effective rules, including inherited rules
  and bypass actors, in a comparable form.
- Required reviewers and self-approval behave as S assumes on this plan.
