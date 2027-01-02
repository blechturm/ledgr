# Release candidate certification: v0.3.0 amendment (maintainer decisions)

Role: record; operative maintainer acceptance amending the
[release-candidate synthesis](rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md).
Status: accepted
Authority: accepted by the maintainer on 2026-12-29 at draft revision 2
(`91a79df3` on `plan/release-v0.3.0`). It binds the clauses it amends,
retires or keeps. Acceptance does not claim implementation.

## Acceptance and conditions (maintainer, 2026-12-29)

The maintainer accepted the amendment below, including:
- the semantic-lint retirement;
- the revised G11 definition;
- the reconciliation with registered Cuts 61 and 71.

The maintainer explicitly accepted that the candidate-parented, write-once
evidence commit is transport under the existing certification design. G10
remains the authoritative certificate. Conditions:

1. **Binding.** The evidence commit is bound to the certificate by its exact
   SHA.
2. **Parent and diff.** G9 verifies that the candidate is the evidence
   commit's only parent, and that the diff is restricted to the declared
   evidence path.
3. **Screening.** Evidence outputs are screened for sensitive local
   information (local user paths, credentials, private data) before any
   public push.
4. **Retention.** Evidence retention is defined through release closeout
   and after it. The tooling cut (T7) states the retention rule and its
   enforcement.
5. **Two kinds of evidence.** Locally verified build provenance stays
   distinct from the checks G9 can perform independently.
6. **LDG-3463.** It keeps its separate independent review and the
   maintainer's explicit acceptance.

No publication, credential or remote-protection change is authorized by this
acceptance.

## Amendments of 2026-12-30 (maintainer)

Decided by the maintainer on 2026-12-30
([record](https://github.com/blechturm/ledgr/blob/7268c2b69/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md),
"Fifth message"). They bind the tooling cut (T7) and amend the clauses
named. Acceptance does not claim implementation.

1. **Terminal identity paths (Section 2.3, reference rules).** Both fixed
   references to "the eight paths" now read "the paths approved in the
   accepted LDG-3463 transition record". That record is the single
   authoritative source for the permitted transition set. The constructor,
   the certification checks and the refusal witnesses use that same
   source. The 25 paths observed in the LDG-3462 diagnostic run remain
   the scope of investigation; this amendment does not accept them.
   Whole-payload equality, every other reference rule, the independent
   review and the maintainer's separate acceptance of LDG-3463 stand.
2. **Publication order (synthesis D9, steps 5 to 9).** After successful
   verification and approval the publication workflow: fast-forwards
   `main` to the certified candidate; creates the release tag at that
   commit; creates the curated GitHub Release with the certified source
   archive, the certificate and the required evidence attachments;
   deploys the certified website bundle unchanged; performs the read-back,
   the smoke checks and the publication closeout. The Release now
   precedes the site deployment, so that a failed deployment leaves a
   complete package release. Partial publication is recorded accurately.
   A failed or unconfirmed website deployment stays outstanding and needs
   an explicit disposition; it authorizes no rebuild of the website, no
   substituted artifact, no blind repetition of a completed mutation and
   no statement that publication fully succeeded.
3. **Publisher provenance (synthesis D9, workflow provenance).** The
   requirement covers the publication workflow and the implementation it
   invokes: the publication script and any directly invoked helper that
   materially determines verification or mutation behaviour. Before any
   publication mutation each must be shown to be the certified
   candidate's version; a difference refuses. The detecting evidence
   includes a changed script as well as a changed workflow. Rehearsal and
   production use the same implementation; only the authorized target and
   the mutation mode differ.
4. **Executor and ruleset.** Publication stays one protected
   `workflow_dispatch` workflow (D9, D10), which calls one publication
   script. D11 and its six outcomes stand unamended; a bounded rehearsal
   on a disposable repository is planned, and its creation needs the
   maintainer's separate authorization.

The playbook and the release-gates contract are amended by the
implementation cut, as the synthesis's Section 4 provides, not here.

## Amendments of 2026-12-30, second set: the simplified certification (maintainer)

Decided by the maintainer on 2026-12-30
([record](https://github.com/blechturm/ledgr/blob/a1bb4a453/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md),
"Eighth message", and his acceptance of the focused review's five corrections and of
the directory amendment the same day). The design is summarized in
[ws13_design.md](https://github.com/blechturm/ledgr/blob/c9a2d2d83/dev/release/v0.3.0/ws13_design.md); the focused review is
[ws13_third_review.md](https://github.com/blechturm/ledgr/blob/c9a2d2d83/dev/release/v0.3.0/ws13_third_review.md).
Every clause of the synthesis and of this amendment that is not named here
stands. Acceptance does not claim implementation, and authorizes no
publication, production setting, credential or external repository.

5. **Certificate (synthesis D1 and D7).** The bespoke machine-validated
   certificate and the per-job record architecture are replaced by the
   certification run on GitHub, artifact identity (the source tarball's
   SHA-256 and the site's content identity) and a concise qualification
   record. Conditions:
   - *Completeness.* A successful aggregate job alone does not establish
     that every mandatory job was among its dependencies. The final job
     compares the run's actual jobs and matrix legs with a committed list
     of expected ones; a missing, failed, cancelled or improperly skipped
     mandatory result prevents certification. The independent census
     review reconciles the accepted obligations with the implemented
     workflow, including aggregate dependencies, matrix configurations,
     conditional execution and skipped checks.
   - *Durability.* The qualification record (Markdown is acceptable) and
     the required evidence are attached to the GitHub Release and stay
     useful after GitHub's log and artifact retention ends: candidate and
     artifact identities, gate outcomes, exceptions, failure dispositions,
     retry history and evidence references or attachments.
   - *Terminal and registered evidence.* Section 2.3 and the registered-
     record obligations are preserved in full. The hosted terminal-evidence
     check is retained, using the existing verification functions. The
     record may reference durable outputs of the existing checkers.
6. **Retry (synthesis D8).** One native rerun of failed jobs, after the
   coordinator has established eligibility from the original failure
   evidence and recorded the run, the affected job, the failure class, the
   supporting evidence and the time. Accepted transient classes only; one
   clean retry on the same candidate and the same immutable build
   artifact; both attempts and their evidence preserved; product and test
   failures are never retried; a second failure blocks certification;
   ambiguous cases go to the maintainer. A successful retry does not
   establish that the first failure was transient. Documented coordinator
   judgement and GitHub's attempt history replace machine enforcement of
   the declaration's chronology.
7. **Census (synthesis Section 5, item 1).** The permanent mechanical
   checker is replaced by an independent review at the cut: an
   independently enumerated inventory of workflow steps, playbook
   prerequisites and binding contract requirements, reconciled with the
   implemented gate structure, with one bounded deliberate omission to
   show that the method detects a missing obligation.
8. **Website identity (synthesis D1 and D9, step 7).** Archive-byte
   identity of the site bundle is replaced by content identity: the
   complete, deterministically ordered set of relative file paths with
   their content hashes, computed and verified on both sides of the
   transfer, detecting changed contents, additions, removals and renames.
   The site is built once; publication deploys the certified contents
   without rebuilding or substitution. The source package stays
   byte-identical.
9. **Rehearsal (synthesis D12 and Section 5, item 8).** The self-checking
   rehearsal driver is replaced by a documented execution of the real
   publication workflow against a disposable repository, recorded on a
   checklist: refusal of altered artifacts and of unsuccessful or foreign
   certification runs; publisher provenance and detection of a changed
   publication implementation; protected approval and the agent-client
   confirmation boundary; all six ruleset outcomes; actual promotion, tag
   creation, Release creation and certified website deployment;
   interrupted publication and controlled recovery; failure diagnostics
   and the required measurements; confirmation that production state is
   unchanged. A missing mandatory exercise or measurement leaves the
   rehearsal incomplete. Creating and configuring the disposable
   repository needs the maintainer's separate authorization.
10. **Publication verification and provenance.** Publication is one
    protected `workflow_dispatch` workflow of plain steps. After approval
    and before any write it establishes: the named run is this
    repository's certification workflow on an eligible ref at the
    candidate commit, and the named attempt and its final job succeeded;
    the executing workflow's commit (`github.workflow_sha`) is the
    candidate, and every directly invoked helper runs from a checkout of
    that commit; the tarball's hash and the site's content identity equal
    the recorded values; the evidence commit exists with the candidate as
    its sole parent; the effective ruleset equals the recorded
    configuration, an incomplete read stopping publication; `main` can
    fast-forward and the tag does not exist; the Pages policy admits the
    run's ref. Artifact attestations are not required. On any failure the
    workflow records what was completed and what is outstanding.
11. **Evidence directory (Section 2.3, "What G9 receives").** The
    evidence commit adds files only under `dev/release_evidence/terminal/`,
    in place of `dev/release/v0.3.0/certification/terminal/`. The same
    location is used for the declared evidence boundary, manifest
    handling, hosted verification, fixtures and the playbook. A directory
    amendment only: the version-specific evidence branch convention, the
    candidate as sole parent, write-once additions-only transport,
    candidate and evidence commit identity, manifest verification,
    screening, retention and every terminal qualification and refusal
    requirement are unchanged, as are the economic identity transition
    and LDG-3463.

## Amendments of 2026-12-31: publication structure and rehearsal evidence (maintainer)

Approved by the maintainer on 2026-12-31 on the independently checked
[reassessment](https://github.com/blechturm/ledgr/blob/4619b01db/dev/release/v0.3.0/cut74_reassessment_2026-12-31.md), whose section 3 maps every
rehearsal obligation to its evidence. They amend the clauses named. Every other
clause stands. Acceptance does not claim implementation and authorizes no
disposable repository, setting, credential or publication.

12. **Job structure (item 10; Cut 74 sections 3 and 4).** One workflow holds a
    read-only check job, a protected release job and a protected website job,
    and one check script.
    - The release job fetches everything afresh and runs the script again after
      approval, before its first write. It uses no files from the check job.
    - Before its first write it also builds, checks and uploads the Pages
      package, with dotfiles and 30 days' retention.
    - The website job uploads nothing. Before deploying it checks that `main`,
      the tag, the Release and the package match the certified identities. It
      runs in the `github-pages` environment. It waits for approval once the
      release job's first write has happened, even if that job then failed.
    - Only the release job may write contents. Only the website job may write
      Pages.
13. **Refusal evidence (item 9; Cut 74 sections 5 and 6; LDG-3473).** Refusals
    may be shown by the production check script on genuine saved records with
    one change each; the unchanged records must pass. Hosted or live proof
    stays where the reassessment's section 3 says so.
14. **Ruleset (item 10; synthesis section 5 item 5; Cut 74 section 7 item 1 and
    closing amendment 2).** The coordinator reads and records the complete
    ruleset under the maintainer's login just before approval. The publisher
    compares every part its token can read, including the time of last change,
    requires that its own token cannot bypass the rules, and stops on a
    difference or an incomplete read of those parts. The bypass list itself is
    not compared. No credential is added.
15. **Interruption and recovery (Cut 74 section 5; synthesis D10 and D11).**
    The rehearsed interruption is a rejected website approval. Recovery is
    GitHub's re-run of that job, after the maintainer's disposition and with
    their approval. A re-run of a publication run joins the commands that
    always ask in both clients. After the maintainer's decision the coordinator
    may create a missing Release from the certified files; never the tag.
16. **Website approval (Cut 74 section 7 items 2 and 3).** The maintainer is
    also required reviewer of the `github-pages` environment. The policy still
    admits only the exact dispatch ref.
17. **Certification evidence (Cut 74 section 5, `scratch-completeness`,
    `scratch-site`, `scratch-terminal`).** Saved records for the listed
    omissions and changes, with one green hosted run and one hosted retry.

---


## Accepted amendment text (draft revision 2, agent-drafted by the release lead)

The text below is the accepted draft verbatim, apart from this heading.
Where it says "draft" or "proposed", read "accepted". The conditions above
take precedence. Sources read at `integration/v0.3.0` (`6ee0b7b0`); the CI, tools and
long-window files there are identical to `origin/release/v0.3.0`. Cut 71
and LDG-3464 as registered at `7e4f1d81`; the accepted Cut 71 proposal at
`4696b4f1`. Readiness input: `dev/audit/ws13_prep/readiness.md` and
`certification.md` on `audit/ws11b-v0.3.0`. Paths are repository-relative.

**Revision 2 (2026-12-28), after the maintainer's review.** The direction
and gate structure are accepted, subject to three corrections, all applied:

- **4.1 Terminal fixture and G9.** Row 21 now points to a new Section 2.3.
  It defines what runs locally, what G9 receives, what G9 verifies by itself
  and how G10 binds the result to the candidate. It requires the immutable
  original pin, the separately accepted LDG-3463 transition record and one
  shared target construction. No reference change is authorized.
- **4.2 G11 wording.** Row 14 now permits the hard dependencies, testthat
  and the dependency closure of the permitted tooling. It refuses unrelated
  optional packages, verifies the visible libraries, and keeps LDG-3461's
  unconditional copy case.
- **4.3 Registered tickets.** The earlier proposals T1-T4 are withdrawn.
  Section 5 now cites Cut 71 (WS134, LDG-3461-3463) and LDG-3464 in WS123
  (Cut 61). T5-T8 keep their labels.

Also recorded: semantic lint is retired, as the maintainer confirmed (row 10).
Formatting lint stays blocking, followed by one bounded cleanup cut (row 20
and T5). Coverage means a run that completes and reports, with the advisory
80 % target (rows 7 and 29).

## 1. Purpose

The certification design still names test machinery that the plain suite
deleted. This amendment retires that machinery, names the existing checks
that the design never listed, and keeps every other release guarantee.
It amends:

- the [certification synthesis](../../../inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md):
  [Section 1](../../../inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#1-decision),
  [D3](../../../inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#d3-gate-census-and-dag),
  [D4](../../../inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#d4-isolation-and-the-minimum-environment),
  [D5](../../../inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#d5-evidence-reuse),
  [D6](../../../inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#d6-gate-classes) and
  [D7](../../../inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md#d7-diagnostics);
- the census table and DAG of [seed v2, Sections 4.2 and 4.3](../../../inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_seed_v2.md#42-complete-disposition-of-current-release-gates),
  which D3 makes binding.

It resolves the conflict routed in
[decisions.md, release-candidate-ci-evidence](../../../inst/design/decisions.md#release-candidate-ci-evidence)
and the pipeline row [release-candidate-ci-evidence](../../../inst/design/rfc/README.md#release-candidate-ci-evidence),
as the [macro plan WS13 section](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-release-candidate-certification-r1-m4)
and the [release definition of done](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#7-release-definition-of-done)
require ("Resolve the WS13 amendment"). The replacement rules come from the
[plain-suite synthesis, Sections 2-4](../../../inst/design/rfc/rfc_test_suite_plain_v0_2_x_synthesis.md#4-ci-and-debug-comparison)
and the [release-gates contract](../../../inst/design/contracts.md#contract-verification-release-gates).

## 2. Clauses

Gate IDs after this amendment:
- G0 identity and build;
- G1 formatting lint;
- G2 Ubuntu current (debug on, debug off, R-floor leg);
- G3 measured floor environment;
- G4 Windows;
- G6 coverage;
- G7 documentation and site;
- G9 registered records;
- G10 certificate;
- G11 minimal dependencies.

G5 and G8 are retired, and their IDs are not reused.

"Synthesis" below is `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md`;
"seed v2" is `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_seed_v2.md`;
"plain suite" is `inst/design/rfc/rfc_test_suite_plain_v0_2_x_synthesis.md`.

### 2.1 Retired machinery

| # | Current clause | Disposition | Proposed text | Reason |
| --- | --- | --- | --- | --- |
| 1 | Synthesis §1:45-47, "no correctness, coverage, platform, documentation or registered-record gate is removed" | Amend | "No correctness, platform, documentation or registered-record gate is removed. The test-profile gates (G5, G8), profile completeness, the coverage threshold, the local test budget and the semantic lint job are retired; this amendment lists each one and its replacement or reason." | The plain suite removed the test machinery on 2026-12-03, and the maintainer confirmed the semantic-lint retirement (row 10). The sentence would otherwise be false |
| 2 | Synthesis D3:103-105, DAG node "G5 isolated CRAN" | Retire | Delete G5 from the DAG. CRAN-mode evidence (`NOT_CRAN` unset) comes from the conditional win-builder gate on the G0 tarball, only for a CRAN submission (row 27) | Plain suite §3:94-102 deleted `prepare-cran-test-library.R` and the profiles; §4:116-118 has every job run the whole suite. G4 already runs `--as-cran` |
| 3 | Synthesis D3:105-106, DAG node "G8 review profile and profile completeness" | Retire | Delete G8 from the DAG | Plain suite §2:74-75 forbids a completeness checker; §4:116-118 replaces tiers with the whole suite in every job |
| 4 | Seed v2 §4.2 census rows "Ordinary fast profile" (:194), "Isolated-CRAN preparation/profile" (:195), "Review profile" (:200), "Profile completeness" (:201), "v0.1.x acceptance tests" (:189) | Retire | Mark each "Retired: plain suite §3-4; the whole suite runs in G2, G3, G4 and G11" | Their tools and suites are deleted (plain suite §3:94-102). The tests they held were mined into topic files |
| 5 | Synthesis D4:128-129, "Isolated CRAN preparation and coverage are separate jobs" | Amend | "Coverage is a separate job." | No isolated CRAN preparation exists. Coverage stays separate, as the playbook's coverage-abort lesson needs (`inst/design/release_ci_playbook.md:29-32`) |
| 6 | Synthesis D5:158-163 and seed v2 §6.3:328-333, example `id: fast-profile-reference` | Amend | Example becomes `id: h1-resource-check`, `action: rerun`, `reason: worker transport changed` | The fast profile is gone. `terminal-release-fixture` would be a misleading example: that evidence is never reused across commits (Section 2.3) |
| 7 | Synthesis D6:171-174, binding remote list naming "test-profile completeness, isolated CRAN, the coverage threshold" | Amend | "Binding remote: candidate identity; formatting lint; the whole suite on Ubuntu current with debug on and debug off; the debug comparison on Ubuntu and Windows; the measured floor environment; the minimal-dependency check; the Windows check; successful execution of the coverage run with its percentage reported against the advisory 80 % target; documentation freshness; the pkgdown build; and every registered record check the release requires." | Plain suite §2 and §4. The release-gates contract (`inst/design/contracts.md:4450-4452`) already says coverage is reported, 80 % is a review target and a low percentage fails nothing |
| 8 | Synthesis D6:180-184, "The registered local host owns the fast-profile budget in `tests/test-gates.yml` …; the workflow comment … is corrected" | Amend | Delete the first two sentences. Keep: "A maintainer exception records the failed bound and its reason without relabelling the measurement." Add: "No gate times the test suite. Product timing obligations (rule-5, H1) keep their own contracts." | The file and the comment no longer exist. Plain suite §2:74-76 bans test-time thresholds. The exception rule still serves rule-5 and H1 |
| 9 | Synthesis D7:192-194, outputs come from "… the test control plane …" | Amend | "Outputs come from the existing owners: testthat, `R CMD check`, `covr`, lintr, registered checkers and GitHub job summaries." | The control plane is deleted (plain suite §3:95) |
| 10 | Seed v2 §4.2:187, census row "Formatting and semantic lint \| G1"; DAG node "G1 formatting and semantic lint" (seed v2:221) | Amend | Census: "Formatting lint \| G1 \| Binding, blocking, existing configuration." and "Semantic lint \| Retired \| `464ea74f`." DAG node: "G1 formatting lint" | **Retired, confirmed by the maintainer on 2026-12-28.** Commit `464ea74f` (2026-11-29) was justified: the old job never applied its intended `.lintr-semantic` configuration, and no defect was ever shown from it |
| 11 | Synthesis D3:110-115, "Seed v2's census table (Section 4.2) is binding as the initial mapping" | Amend | "Seed v2's census table, as amended by the 2026-12 WS13 amendment, is binding as the initial mapping." Everything else in the paragraph stays, including the mechanical census check | Rows 4, 10, 12-17, 21, 27 and 29 change the table |

### 2.2 Qualification and gates kept or named

| # | Current clause | Disposition | Proposed text | Reason |
| --- | --- | --- | --- | --- |
| 12 | Macro plan §7, Release (`macro_plan.md:5172-5173`), "Verify the whole suite in both debug modes and debug parity"; census has no row | Amend (add row) | Census row: "Whole suite, debug off \| G2 \| Binding. `R CMD check` of the G0 tarball on Ubuntu current with `LEDGR_INTERNAL_DEBUG=0` set before the check." The existing debug-on check stays as G2's main leg | `tests/testthat.R:12` honours a mode the caller sets, so one extra leg delivers it. CI today runs the suite debug-on only; the definition of done needs both. Cut closes already do both locally |
| 13 | Plain suite §4:130-138 and `tests/README.md:99-102`, debug comparison on Linux and Windows; census has no row | Keep (add row) | Census row: "Debug comparison \| G2 and G4 \| Binding. `tools/debug-comparison.R` on the library `R CMD check` installed. A skipped comparison is a missing binding result." | Today it is skipped on Windows when the check fails first (readiness §4). G10 must not read a skip as a pass (D7) |
| 14 | Plain suite §4:124-128, minimal-dependency job; `.github/workflows/R-CMD-check.yaml:250-286`; census has no row; D4 and G3 do not cover it | Amend (add gate) | New gate G11, minimal dependencies: "Ubuntu, R release. **Permitted:** the package's hard dependencies (Depends, Imports, LinkingTo) with their recursive closure; testthat; and the required recursive closure (Depends, Imports, LinkingTo) of testthat and of any other test or check tool the job names. Some of those packages, such as withr, brio and pkgload through testthat, are also listed in Suggests. **Required absent:** every other suggested package. **Verified:** before the check, list the packages visible in every library on the library path the check uses; fail if any suggested package outside the permitted closure is visible. `R CMD check --no-manual --no-build-vignettes --ignore-vignettes` of the G0 tarball with `_R_CHECK_FORCE_SUGGESTS_=false`. The native-record copy case runs unconditionally (LDG-3461) and must not appear in the job's skip report." G3 does not cover this gate | Plain suite §4:124-128 and the current workflow logic: `setup-r-dependencies` with `dependencies: '"hard"'` plus `testthat`, no cache (:270-275), then a refusal of any suggested package outside testthat's recursive closure (:279-281). Uncached installs keep the visible set honest. The macro plan's "minimum-dependency rules" (`macro_plan.md:2424-2425`) and the playbook's "minimal-dependency job" (`release_ci_playbook.md:55-58`) mean this job. G3 is the measured floor: two gates, two names |
| 15 | Plain suite §4:139-140, locale ordering on both platforms; census has no row | Keep (add row) | Census row: "Collation locale provision \| G2, G3, G4 \| Binding. Fails visibly if no locale sorts differently from C." | It exists as the step at `R-CMD-check.yaml:204-215`. The census must own every existing step (D3) |
| 16 | Synthesis D3:103-104, G2 and G4; contract `contracts.md:4453-4454` | Keep | Unchanged. G2 Ubuntu current and G4 Windows `--as-cran` check the G0 tarball, with the README cold-start check in G2 | Contract and macro plan (`macro_plan.md:2427-2428`) |
| 17 | Workflow full-tier R-floor leg (`R-CMD-check.yaml:89-99`: Ubuntu, R 4.6.0, current dependencies); census has no row | Keep (add row) | Census row: "R floor with current dependencies \| G2 \| Binding." | It is the only R-floor evidence until G3 is green. Dropping it would need a reason; none exists |
| 18 | Synthesis D4:132-140, M4 manifest and G3 | Amend | Keep D4's G3 rules as written: exact manifest, fail on any difference, unavailable blocks, nightly lane. Add: "The manifest is regenerated against the frozen `DESCRIPTION` before the candidate and proven on Ubuntu with R 4.6.0. G3's floor checks are the plain suite: `R CMD check --no-manual --no-build-vignettes` of the G0 tarball, then the README cold-start check. Suggests come from the manifest's `check_only` set." | The current manifest is stale. `dev/bench/v0_2_3_install_floor/manifest.csv:9` lists `yyjsonr` as an import that `DESCRIPTION` no longer has. LDG-3462 repairs the floor runner's deleted command (`run_floor_checks.R:44-47`) and leaves frozen-manifest qualification to T6. D4 also requires the measured floors in `DESCRIPTION`; `proposed_description_floors.md` was never applied. This answers M4 closeout open points 1-3 (`closeout.md:90-97`) |
| 19 | Synthesis D8:198-203, one retry; the coverage-abort retry is kept through the first rehearsal | Keep | Unchanged | Matches `release_ci_playbook.md:457-468` |
| 20 | Synthesis D6:171 "lint"; G1; `R-CMD-check.yaml:133` `--fail-on-findings=true` | Keep | "G1 stays blocking with its existing configuration. No suppression, no relaxation, no ratchet and no advisory mode. One bounded mechanical cleanup cut (T5) follows integration of the overlapping M1, WS11b and correctness changes. It recounts the findings on the integrated tree, resolves the full inventory, and verifies the whole suite and the debug comparison." | Maintainer decision, 2026-12-28. Today 387 findings keep G1 red (readiness §3); the count will change before integration |
| 21 | Seed v2 §4.2:204, "Terminal-outcome release fixture \| G9 \| Binding registered release fixture"; playbook `release_ci_playbook.md:245-250`; macro plan `macro_plan.md:2411-2415`; contract `contracts.md:4514-4517`; fixture README `dev/bench/v0_2_2_long_window_regression/README.md:34-59` | Amend | "Terminal-outcome release fixture \| candidate-keyed local qualification, G9 and G10 \| Binding, as Section 2.3 defines." | The standalone checker needs the built checkout and its build record (`terminal_build.R:63-72`). The fixture's output cannot be committed into the candidate it certifies (D1:89-90). So D3's "hosted CI validates committed records" cannot cover it as written. The rule itself is unchanged |
| 22 | Synthesis D3:117-121 and D5:149-153, pre-candidate local evidence (registered-host timing, private Sharadar records, WSL gate) and its reuse rules; seed v2 census rows :202-207 | Keep | Unchanged. This includes the H1 resource check (`contracts.md:4463-4493`, "Incomplete evidence blocks certification"), the rule-5 installed gates (`contracts.md:4522-4528`), the rule-4 golden roots and the standing Sharadar claim | All are standing guarantees; nothing in the plain suite touches them |
| 23 | Synthesis D6:173-174, "documentation freshness, the pkgdown build"; census rows :197-199 (article freshness, pkgdown, agent-context and design-index checks) | Keep | Unchanged. G7 runs `tools/render-vignettes-gfm.R --check --all` and builds the site bundle once. The agent-context and design-index row means the playbook's release-closeout review (`release_ci_playbook.md:116-126, 182-197`); `tools/governance-report.R` is report-only and advisory | Under the accepted Cut 58 pkgdown home-page exception, G7 cannot pass until WS12 repairs it (readiness §7) |
| 24 | Synthesis D1 and D2 (:77-99), candidate, certificate, one build | Keep | Unchanged. Every package-check job, G11 included, consumes the G0 tarball | Today the minimal job builds its own tarball without vignettes (`R-CMD-check.yaml:285`); T7 changes that |
| 25 | Macro plan WS13 portability (`macro_plan.md:2388-2402`) and synthesis D12:290-297 | Keep | Unchanged. The independent portability rehearsal and the D12 rehearsal are separate obligations | Definition of done, Release and Teaching items (`macro_plan.md:5170-5171`) |
| 26 | Synthesis D9, D10, D11 (:213-286); macro plan `macro_plan.md:2430-2433` | Keep | Unchanged: promote the exact certified SHA to `refs/heads/main` by fast-forward, create `refs/tags/v0.3.0` at it, deploy the certified site bundle and attach certificate and tarball, all through the approved publication workflow | The playbook's force-tag recipe (`release_ci_playbook.md:257-262`) contradicts D11; T7 replaces it (synthesis §4) |
| 27 | Seed v2 §4.2:208, "Win-builder \| Conditional publication prerequisite" | Amend | "Win-builder and CRAN-mode check \| conditional, CRAN submission only \| exact G0 tarball on win-builder; CRAN check time checked before submission." | This keeps the one CRAN guarantee G5 held. Plain suite §2:75 already asks for the CRAN check time before submission |
| 28 | Synthesis §5 item 1 (:320-324), mechanical census check | Keep | Unchanged; it checks the census as amended | The census gains rows 12-15, 17 and 29 |
| 29 | Seed v2 §4.2:196, "Coverage \| G6 \| Separate clean job" | Keep | "Coverage \| G6 \| Binding on successful execution: the coverage run completes and reports its percentage and least-covered files. 80 % is an advisory review target. A low percentage or a large drop is raised in review and fails nothing." | Contract `contracts.md:4450-4452`, `tests/README.md:103-105`, plain suite §4:140-144. A failed run is still a failure (`release_ci_playbook.md:75-76, 467-468`) |

### 2.3 Terminal evidence: local runs, G9 and G10

This section is the amended text of row 21. It assumes LDG-3462 and
LDG-3463 as registered (Cut 71, WS134). It authorizes no reference change.
If LDG-3463 has not been separately reviewed and accepted by the
maintainer, the fixture cannot match its target, and certification stops at
G9.

**Reference rules.** These bind the fixture, the standalone checker and G9.

- The original `evidence/terminal_release/expected.json` stays immutable:
  same path, same Git blob. The LDG-3363 rebaseline record and its
  historical control stay as they are.
- The comparison target is the original pin plus the dated LDG-3463
  transition record, and only that. The maintainer accepts the record
  separately; it binds the original pin's path, commit and blob, the
  reviewed strategy change, the exact integrated build and the paths
  approved in the accepted LDG-3463 transition record.
- One read-only target constructor, defined once in the long-window suite,
  builds the target in the fixture child, in the standalone checker and in
  G9. No copy may diverge.
- The constructor refuses, each as an explicit error:
  - a wrong base (the original pin blob differs from the one the transition
    names);
  - a missing edit, an additional edit or an out-of-scope path;
  - an old value that does not match the original pin;
  - an altered original value anywhere outside the paths approved in the
    accepted LDG-3463 transition record.
- The comparison is exact over the whole payload. Any economic, snapshot or
  output difference fails, and no transition absorbs it.
- `--accept` keeps refusing on this pin. A run that prints
  `LEDGR_TERMINAL_PIN_UPDATED` cannot certify.

**Local, on the exact candidate (binding; unchanged from the fixture README).**

1. Make two fresh clones of the candidate SHA, each with a fresh output
   directory outside the checkout.
2. In each clone, run `run_release.R --release terminal <clone> <out>`
   without `--accept`, then
   `check_terminal_record.R <out>/terminal_release.json --repo=<clone> --self-test`.
3. Require for each clone: both exit codes 0, `LEDGR_TERMINAL_RELEASE_OK`,
   and `LWREG_TERMINAL_CHECK_OK`. Across clones: identical snapshot,
   native identities and outputs.
4. Only the local checker can verify the build provenance in full: clean
   tracked inputs, the native outputs on disk against `build.json`, and the
   loaded library (`terminal_build.R:13-34, 63-72`). It also checks the
   interruption, rollback and economic assertions inside the run. This is why
   the qualification stays local.

**What G9 receives.** The local evidence travels as one write-once
evidence commit, on `refs/heads/evidence/v0.3.0-<n>`.

- Its only parent is the candidate SHA.
- It adds files only under `dev/release_evidence/terminal/`:
  - `clone-1/` and `clone-2/`, each holding the complete output directory
    (`terminal_release.json`, `build.json`, `build.log`) plus the captured
    stdout and stderr and the exit codes of both commands;
  - `manifest.csv`, giving the SHA-256 of every file.
- The certification run takes the evidence SHA as an input. The candidate
  itself stays free of its own evidence (D1:89-90). Publication promotes the
  candidate SHA, never the evidence commit.

**What G9 verifies by itself.** It runs on a checkout of the candidate and
reads the evidence commit. It sources the candidate's own
`check_terminal_record.R` functions and target constructor. These checks
need no build outputs.

1. The evidence commit's only parent is the candidate. Its diff from the
   candidate touches only the evidence path. Every file matches
   `manifest.csv`.
2. The original pin blob at the candidate equals the blob the accepted
   LDG-3463 record names. The transition record is present and unchanged.
3. The shared constructor builds the target from the candidate's pin and
   transition record. The four refusal witnesses hold, run on in-memory
   copies: wrong base, missing edit, extra edit, altered original value.
4. For each clone:
   - `record$commit` and `build$commit` equal the candidate SHA;
   - the package version equals the candidate's `DESCRIPTION`;
   - `check_provenance(record, build)` passes on the received JSON;
   - `check_terminal(record, target)` returns no error.
5. The two payloads are identical. The clones have different checkout and
   output paths.
6. The captured outputs show exit 0, both success markers, no `--accept` in
   either command and no `LEDGR_TERMINAL_PIN_UPDATED`.
7. The self-test mutations run against each received record:
   - the six gutted provenance fields;
   - a changed identity;
   - a changed event;
   - the T10 price from `0` to `1`.

   Each must be refused (`check_terminal_record.R:128-146`).

G9 cannot re-verify the on-disk build digests, the clean-checkout state or
the in-process run assertions. For those it relies on the local checker's
`LWREG_TERMINAL_CHECK_OK` in each clone, which it receives and checks.
G9 also runs the H1, rule-5, rule-4 and Sharadar record checks as before.

**How G10 binds it.** The certificate records:
- the candidate SHA and the evidence SHA;
- the SHA-256 of every evidence file;
- each clone's `build.json` `outputs` digests and compiler;
- the original pin blob and the transition record blob;
- the outcome of every G9 check above.

G10 refuses if any of these is missing, if the evidence parent is not the
candidate, or if any G9 check failed. Publication refuses a certificate
that lacks them. The evidence ref is kept, not deleted, until the release
closeout.

## 3. CI execution policy

The problem (`.github/workflows/R-CMD-check.yaml`):
- Runs share the group `<workflow>-<ref>` and cancel in progress on every ref
  except `main` and `v*` tags (:20-22).
- A branch push in the quick tier that touches only `inst/design/` or
  `docs/` runs nothing (:68-87).
- So a documentation push to `release/v0.3.0` cancels a dispatched full run
  and then runs nothing. This is how `e062efe0` was left without a result.

**Now, before the tooling cut: a dedicated write-once branch.**

1. Push `refs/heads/cert/v0.3.0-<n>` at the candidate SHA. Nobody pushes
   to it again. A new candidate gets a new `<n>`.
2. Dispatch the full tier on it:
   `gh workflow run R-CMD-check.yaml --ref cert/v0.3.0-<n> -f tier=full`.
3. Record the run ID, and check that the run's head SHA equals the candidate.

This works with today's workflow and needs no change:
- The group is per ref, so pushes elsewhere cannot cancel it.
- Dispatch events are never path-filtered (:71).
- The branch push starts a quick run in the same group, and the dispatch
  cancels it; that is expected.
- Do not use a `v*` name.

Such a run is **pre-certification evidence, not a certificate**: each job
builds its own tarball, and no artifact hash is recorded. LDG-3461 and
LDG-3464 already name this dispatch as their CI witness.

**At certification: a commit-keyed workflow (T7, not applied).**

- A separate certification workflow, triggered by a push to `cert/**` and
  by `workflow_dispatch`. Its inputs are the candidate SHA and the terminal
  evidence SHA.
- `concurrency: group: certify-<candidate SHA>`, `cancel-in-progress: false`.
- No path filter (D5). It checks out the exact SHA and fails if the
  checkout differs from the requested SHA.
- The push trigger avoids the D9 bootstrap for certification: a push
  trigger runs from the pushed ref, while `workflow_dispatch` needs the file
  on the default branch.
- `R-CMD-check.yaml` gains `branches-ignore: ['cert/**', 'evidence/**']` on
  `push`, so candidate and evidence pushes do not start duplicate quick runs.
- The existing concurrency expression on `R-CMD-check.yaml` is not changed.
  Changing it would be a gate change, which the maintainer has not asked for.

## 4. Smallest credible certification procedure

"Works" means the tool runs on the release today. Otherwise the column names
the ticket that repairs it (Section 5).

| Step | What | Tool or workflow | State |
| --- | --- | --- | --- |
| 1 | Preconditions: this amendment accepted; Cuts 61-68 (and 69-70 if registered) integrated; Cut 71 closed, with LDG-3463 accepted; T5 and T6 closed; WS12 complete; product frozen; the WS3/WS9 frozen-build records accepted (definition of done, Integrated evidence) | `tickets.yml`, macro plan | Open |
| 2 | Prepare the candidate on `release/v0.3.0`: align `DESCRIPTION`, NEWS and routing documents; apply the measured floors | Ordinary commit | Floors need T6 |
| 3 | Local closing qualification on the candidate SHA: whole suite debug on and off (`tests/README.md#running-the-suite`); `tools/debug-comparison.R`; `R CMD build` and `R CMD check --no-manual --no-build-vignettes`; `tools/check-readme-example.R`; `tools/render-vignettes-gfm.R --check --all`; `tools/check-coverage.R`; `dev/build-site.R` | Existing tools | Works, except `dev/build-site.R` (home page fails; WS12) |
| 4 | Pre-certification CI: dedicated branch and full-tier dispatch (Section 3) | `R-CMD-check.yaml` | Works. Red today on the TTR test (LDG-3461), Windows source binding (LDG-3464) and lint (T5) |
| 5 | Terminal qualification: two fresh clones, no `--accept`, both markers; then push the evidence commit (Section 2.3) | `run_release.R`, `check_terminal_record.R`, git | Repair: LDG-3462 (caller breaks), LDG-3463 (shared target and transition record) |
| 6 | Measured floor, local proof on Windows before G3 exists | `dev/bench/v0_2_3_install_floor/build_library.R`, `verify.R`, `run_floor_checks.R` | Repair: LDG-3462 (deleted command), T6 (stale manifest) |
| 7 | Conditional local evidence: H1, rule-5 installed gates, Sharadar records, WSL gate. Find a current accepted record or rerun (D3, D5) | Their registered harnesses | Works; owners named in their contracts |
| 8 | Re-scan the certification scripts against the integrated exports | `dev/audit/ws13_prep/terminal/api_scan.R` (on `audit/ws11b-v0.3.0`) | Works; rerun after Cuts 65 and 68 (T8) |
| 9 | Independent portability rehearsal on a second machine: installed candidate, none of the sender's paths (row 25). A failure returns to its owning cut and voids the candidate | Independent agent with the macro-plan checklist | Procedure only; no script needed |
| 10 | D12 rehearsal, once, on a rehearsal candidate: certification run, non-public publication dry run, rejection of an altered artifact, approval prompt, D9 bootstrap, a deliberately failing gate | Certification and publication workflows | Repair: T7 |
| 11 | Certification run on the final candidate: G0-G4, G6, G7, G9 (including Section 2.3), G11, then G10 | Certification workflow | Repair: T7 |
| 12 | The maintainer reviews G10's table and approves in the protected environment (D10) | GitHub environment, prompt-confirmed | Repair: T7 (environment, `ask` rules) |
| 13 | Publication: fast-forward `main`, create `v0.3.0`, deploy the certified site bundle, create the Release with certificate and tarball (D9) | Publication workflow | Repair: T7 (workflow, ruleset, bootstrap) |
| 14 | Publication check: `main` and `v0.3.0` resolve to the SHA; Release asset and Pages hashes match the certificate; install the released tarball in a clean library and run the README example; then the playbook closeout duties | `git ls-remote`, `gh release view`, `tools/check-readme-example.R` | Works once step 13 exists |
| 15 | CRAN only: win-builder on the G0 tarball and the CRAN check time (row 27) | `devtools::check_win_*` | Works; not needed unless v0.3.0 goes to CRAN |

## 5. Tooling the amendment relies on

`tickets.yml` registers. The operative tickets are cited, not restated.

**Registered work:**

- **Cut 71, WS134** (registered at `7e4f1d81`; scope in the accepted
  [Cut 71 proposal](https://github.com/blechturm/ledgr/blob/4696b4f1/dev/release/v0.3.0/cut71_proposal.md)):
  - LDG-3461: the unconditional TTR-free copy case, with separate optional
    ATR coverage;
  - LDG-3462: the terminal and floor-runner migrations, one diagnostic run,
    and the positive control;
  - LDG-3463: the identity transition record and the shared target
    construction, under its own Type 1 review and maintainer acceptance.

  The amendment depends on that cut's boundaries as accepted.
- **LDG-3464 in WS123** (Cut 61): the Windows missing-source binding
  defect. It keeps its dependency on LDG-3443, WS123's sequencing after
  WS122, and its independent review requirements.

**Proposed here, not registered:**

| Ticket | Scope | Depends on |
| --- | --- | --- |
| T5 | One bounded mechanical lint cleanup (row 20). Recount on the integrated tree and resolve every G1 finding by layout only. No suppression, relaxation or advisory mode. Verify the whole suite and the debug comparison | M1 Cuts 61-65, WS11b Cuts 66-68 and the correctness Cuts 69-70 integrated where they touch `R/` or `tests/` |
| T6 | Regenerate the M4 manifest against the frozen `DESCRIPTION`, which drops `yyjsonr`. Apply the measured floors to `DESCRIPTION` (D4). Prove install and floor checks on Ubuntu with R 4.6.0. Keep `verify.R`'s fail-closed check. Uses LDG-3462's repaired floor runner | LDG-3462; dependency set frozen (after Cuts 64-65); before the candidate |
| T7 | The WS13 tooling cut:<br>- the certification workflow: one G0 build; the amended DAG (G1-G4, G6, G7, G9, G11, G10); the debug-off leg (row 12); G3 from the T6 manifest; G11 per row 14 on the G0 tarball; G9's terminal checks per Section 2.3; the Section 3 concurrency; a certificate;<br>- the publication workflow (D9) with its bootstrap;<br>- `pkgdown.yaml` dispatch-only, the nightly G3 lane and `branches-ignore` on `R-CMD-check.yaml`;<br>- the census check and the other §5 evidence, registered before coding;<br>- the synthesis §4 targets: the contract's tag-validity sentence, the playbook's release order and "What Counts as Green", the `release_evidence` convention, the ruleset, the protected environment and the `ask` rules | This amendment; synthesis §7 questions; T6 for G3; LDG-3463 for G9's target constructor. Green results also need LDG-3461, LDG-3464, T5 and WS12 |
| T8 | Re-scan the certification scripts against the integrated exports; route any new break | Cuts 65 and 68 integrated |
| WS12 | Repair the pkgdown home page and the Cut 47 reference index; then the early site check (`dev/build-site.R` in a clean checkout) | WS12's own cuts; before G7 can pass |

## 6. What the amendment does not change

- Product semantics, identities and store formats.
- The terminal reference: the original pin, its scenarios, the
  `run_release.R --release` entry point and the expected economic outputs.
  Any reference change belongs to LDG-3463 alone.
- D1, D2, D8, D9, D10, D11, D12 and synthesis §4-§7, except the census
  rows and the cross-references above.
- The plain-suite rules, the advisory 80 % coverage target, and the
  absence of any suite time gate.
- Blocking formatting lint and its configuration.
- Registered-host timing, H1, rule-5, rule-4 and Sharadar obligations, the
  WSL trigger and the standing Sharadar claim sentence.
- `R-CMD-check.yaml`, `pkgdown.yaml` and the current playbook. They stay in
  force until T7 replaces them.
