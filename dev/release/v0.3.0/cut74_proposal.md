<!--
Status (release lead, 2026-12-30, 13:29): cut proposal for the certification and publication workflows of WS13
(Cut 74, WS138, LDG-3471 to LDG-3474), revision 2, amended by a fresh Codex session after the independent cut review
(cut74_review.md: CHANGES_REQUIRED twice, fourteen blocking patches). Focused confirmation of the amendments pending.
Local home-directory prefixes replaced by <home>/. Binds nothing until accepted.
-->

# Cut 74 · WS138 · ledgr v0.3.0 certification and publication

Draft, revision 2, after the independent cut review; binds nothing until accepted.

## 1. Summary

Extend the existing check workflow to certify one candidate SHA, one source tarball and one site build. Keep the two-clone terminal qualification and the registered release records. Require a completed successful certification run and a successful G10 completeness verdict. Publish the exact candidate and its artifacts through one protected workflow.

“Ledgr is the product. Release engineering should remain conventional, dependable, inexpensive to operate and straightforward to maintain.” Use native jobs, artifacts, logs and reruns. Use a checklist for coordinator judgement, owning reviews, the census and rehearsal.

## 2. Measured inputs

The certification synthesis stands as amended by **both** “Amendments of 2026-12-30” sections. The first settles publication order, publisher provenance and terminal transition paths. The second settles the simplified design and evidence directory. The Sixth maintainer message governs scratch runs. The Eighth and Tenth settle the architecture. The Eleventh accepts Cut 73 subject to qualification. See `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md`, `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md:40–85,87–183` and `maintainer_decisions_2026-12-30.md:418–458,650–674,819–1081,1173–1289`.

| Input | Current state by inspection |
| --- | --- |
| Check triggers and planner | Push, PR, nightly at 04:17 UTC and manual quick/full dispatch, defaulting to full. A quick push stops after planning only when a usable diff gives a nonempty file list entirely under `inst/design/` or `docs/`. Ordinary workflow/ref concurrency cancels in progress except on `main` and `v*` tags. `.github/workflows/R-CMD-check.yaml:3–22,33–109`. |
| Checks and coverage | Blocking formatting lint is separate. Regular legs check the checkout and compare debug modes on the installation made by the check. Full adds Windows `--as-cran` and the `DESCRIPTION` R floor with current dependencies. Full Ubuntu R release runs coverage from source. The uncached minimal job builds its own archive. `.github/workflows/R-CMD-check.yaml:111–286`, `tools/check-coverage.R:9–72`. |
| README and measured floor | The README cold start installs `.`. The floor runner probes library isolation, installs `.`, checks its supplied archive, then invokes the README script. `README.Rmd` is excluded from that archive. `tools/check-readme-example.R:15–55`, `dev/bench/v0_2_3_install_floor/run_floor_checks.R:30–117`, `.Rbuildignore:2`. |
| Site | Manual dispatch or a push to `main` builds the site. Deployment uses `github-pages` and is limited to `refs/heads/main`. A bootstrap push can therefore deploy the old way unless the same commit removes the trigger. `.github/workflows/pkgdown.yaml:3–68`. |
| Terminal and registered records | The terminal checker exposes payload, provenance and exact comparison functions. Full on-disk and loaded-library proof stays local. Installed and Sharadar record checkers exist. The independent review found no standalone hosted checker for H1 revision 3, rule-4 records or WSL. The owning proof routes are listed in Section 3. `dev/bench/v0_2_2_long_window_regression/check_terminal_record.R:1–85,107–148`, `terminal_build.R:13–72` in that directory, and `cut74_review.md`. |
| Register | Cut 71 and WS134 own the preparation and separate transition acceptance. Cut 73 and WS137 own the measured floor. `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:12457,14752,30110` and `:12576,14819,30295`. |

Hosted triggers, retained attempts, ruleset visibility, approvals and rehearsal results remain to be demonstrated.

## 3. Scope by ticket

| Ticket | Files and smallest change |
| --- | --- |
| **LDG-3471** | Own all shared workflow wiring. Add thin `.github/workflows/certify.yaml` and `.github/workflows/certify-expected-jobs.txt`. Extend `.github/workflows/R-CMD-check.yaml` with the reusable certification tier, G9 wiring, and nightly G3 alongside the current nightly matrix. Exclude `cert/**`, `evidence/**` and tags from ordinary push runs. Keep ordinary concurrency. Budget about 120–170 workflow lines and about 15 lines for expected results. |
| **LDG-3472** | Own G9's checks. Add `tools/check-terminal-evidence.R`, about 100 lines, using the candidate's existing functions and accepted LDG-3463 constructor. Supply a few workflow lines per existing record checker. Document terminal transport in `dev/bench/v0_2_2_long_window_regression/README.md`. |
| **LDG-3473** | Add `.github/workflows/publish.yaml`, about 90–120 lines of plain steps in one protected publication job. Reduce `.github/workflows/pkgdown.yaml` to a manual, read-only site build with a downloadable result. Own bootstrap and the real publication rehearsal. |
| **LDG-3474** | Own the gate table, retry and release checklists, rehearsal checklist, independent census and qualification template. Edit `inst/design/release_ci_playbook.md`, `inst/design/contracts.md#contract-verification-release-gates` and the obsolete Pages instruction in `AGENTS.md`. Add `inst/design/ledgr_v0_2_3_spec_packet/qualification_record_template.md`. |

Retain the proposal and independent cut review in the release-lead tree. Retain `dev/audit/ws138/witnesses.md`, `census_review.md` and `rehearsal.md` in the integrated tree, plus implementation and close reviews as the record rule requires. Register and close in `tickets.yml`.

**LDG-3471 acceptance.** G0 checks out the selected SHA and runs the normal `R CMD build` with vignettes once. Record the original artifact ID and SHA-256. Every package consumer verifies those bytes before use.

| Gate | Required result |
| --- | --- |
| G1 | Blocking formatting lint with the existing configuration, tool versions and `--fail-on-findings=true`. Any finding fails. |
| G2 | Ubuntu R release runs the whole suite in separate debug-on and debug-off checks, setting `LEDGR_INTERNAL_DEBUG` before check. Keep the Ubuntu `DESCRIPTION` R-floor leg with current dependencies. Keep README cold start and installed debug comparison. |
| G3 | Ubuntu R 4.6.0 restores and verifies the exact committed Cut 73 manifest, including its `check_only` set, in certification and nightly. An unavailable source or any manifest difference blocks. Run the floor install, `R CMD check --no-manual --no-build-vignettes`, then README cold start. Nightly G3 takes its verified archive from its build job. |
| G4 | Windows runs `--as-cran` and the installed debug comparison. On Linux and Windows, compare against the library produced by `R CMD check`. G2, G3 and G4 must visibly prove a locale sorts differently from C. |
| G6 | Run the existing coverage command once in a clean job from the unpacked verified G0 archive. Report the percentage and least-covered files. Execution or missing output fails. The 80% target and large drops go to review. |
| G7 | Run `tools/render-vignettes-gfm.R --check --all` and build the site once. Identify it by the complete, unambiguously encoded, deterministically ordered list of relative paths and file hashes, including dotfiles. |
| G9 | Require the terminal and applicable registered evidence below. |
| G10 | Run with `if: always()`. Require complete native job and step reads and reconcile `needs` and the committed expected jobs, matrix legs and mandatory steps. Inspect each job in the attempt that ran it. Fail missing, failed, cancelled or improperly skipped results. Allow only listed conditional skips with a verified false predicate and recorded reason. Use `fail-fast: false` and no `continue-on-error` on mandatory checks. A completed successful run **and** successful G10 are required. |
| G11 | Ubuntu R release, uncached. Enumerate packages in every library visible to the check. Refuse any Suggests outside the recursive hard-dependency closure of ledgr, `testthat` and other named check tools. Run `R CMD check --no-manual --no-build-vignettes --ignore-vignettes` with `_R_CHECK_FORCE_SUGGESTS_=false`. The TTR-free native-record copy case must execute and stay out of the skip report. |

G5 and G8 remain retired. For archive acceptance, inspect actual commands and digest traces for every G2/G3/G4/G11 leg, the regular README cold start, the floor runner's own install and README cold start, and G6's extraction and working directory. Edit `tools/check-readme-example.R` to take an explicit archive for certification and smoke checks while retaining its ordinary invocation. Pass the floor runner's existing `--tarball` to both installs and the check. Read `README.Rmd` from the exact candidate checkout. A checkout install, missing trace or second source build fails certification wiring review.

G10 records gate owners, classes and outcomes. Distinguish product, test and infrastructure failures, unavailable environments, advisory misses and authorized exceptions. Use native outputs to retain job and attempt IDs, conclusions and links, commands, durations, environments, toolchains, dependency versions and sources, hashes and the smallest useful failure block. Upload the bundle even on failure when the runner can finish it.

**LDG-3472 acceptance.** In two fresh clones of the exact candidate, use separate checkout paths and separate fresh output directories outside the checkouts. In each, run `run_release.R --release terminal <clone> <out>`, then `check_terminal_record.R <out>/terminal_release.json --repo=<clone> --self-test`. Capture stdout, stderr and the exit code of each command. Require both exits zero and both markers, `LEDGR_TERMINAL_RELEASE_OK` and `LWREG_TERMINAL_CHECK_OK`. Refuse `--accept` and `LEDGR_TERMINAL_PIN_UPDATED`. The local checker proves the clean inputs, native files and loaded library, and the interruption, rollback and economic assertions. The two payloads must agree exactly.

Use `dev/release_evidence/terminal/` in fixtures, verification and playbook. Put each complete output directory, including `terminal_release.json`, `build.json` and `build.log`, and both commands' captured evidence under `clone-1/` and `clone-2/`. Screen paths, files and logs before hashing or pushing. `manifest.csv` covers every payload and capture file. Transport it in one write-once, additions-only evidence commit with the candidate as sole parent.

G9 verifies the parent, scope, complete manifest, immutable pin and accepted transition blobs, candidate SHA and version, distinct paths, commands, exits and markers. Use the same read-only target constructor in the fixture, standalone checker and G9. Require `check_provenance()` to pass and `check_terminal()` to return an empty error vector for each clone. Compare whole payloads. G10 and publication both refuse a missing or mismatched binding for candidate SHA, evidence SHA, every evidence file hash including the manifest, both compilers and native output digests, both blobs or any G9 outcome.

| Registered record | Owning review, trigger and accepted proof |
| --- | --- |
| H1 revision 3 | WS3/WS9 frozen-build review, when history preparation, worker transport or fold memory changes. Use the accepted paired registered-Windows Sharadar record with five raw-byte median limits, parity, staging referral and read-side evidence. The owner checks the screened committed record against the private revision 3 observer output and measurement rules. |
| Installed rule 5 | Snapshot workstream's installed-gate review, when the encoder, verifier, engine or declared inputs change. Use the accepted matched installed evidence for tiny/default and one-thread cases, with the original verdict and any separate disposition. Use `dev/bench/v0_2_3_cut33_snapshot/check-pairs.R` or `dev/bench/cut57/check-pairs.R` for the record each owns. Route one-thread losses to the maintainer. |
| Rule-4 golden roots | Snapshot and causal-history review, with the release lead checking currency when registered golden inputs, encoding or engine change. Use the accepted Cut 16 WS40 Sydney/New York corpus and its Windows proof and hosted Ubuntu result. The owner checks the committed record against the pinned corpus and platform outputs. Keep the current encoder's separate platform pins. |
| Sharadar | WS3/WS9 or the owning real-data workstream reviews when its declared input, workload or affected path changes. Use the accepted screened aggregate continuity, scale or WS4b record. Run its corresponding existing `check_record.R` or WS4b `check_realdata_accepted_differences.R`. Keep source data local. |
| Triggered WSL | The affected ticket's owning review checks changes covered by the release-gates contract and playbook, including executable R, metadata, persistence, snapshots, OS-sensitive paths and release CI. Use the accepted Linux suite and package-check evidence, plus narrow DuckDB and documentation checks when triggered. Review the committed proof against the local logs and exact source SHA. |

For a row without a hosted checker, use the existing independent owning review and record the checked proof and verdict in the qualification checklist. If that route cannot validate the committed record, stop for maintainer disposition. Require a current accepted record or rerun. Missing, stale or corrupted applicable evidence blocks. Record owner, invalidation set, source SHA, environment, reproduction, checker or local proof and disposition. Put D5 `rerun`, `reuse` or `not_applicable` in the owning workstream's `release_evidence`, with reasons for reuse and non-applicability. Undeclared dependencies require rerun.

**LDG-3473 acceptance.** After approval and before any publication write, verify the reviewed bootstrap is present on the default branch and in candidate ancestry. Require `github.workflow_ref` to equal `<repository>/.github/workflows/publish.yaml@<eligible-full-dispatch-ref>`, `github.workflow_sha` to equal the candidate SHA, and the checkout and every directly invoked helper to come from that SHA. Verify the named repository, certification workflow, eligible cert ref, head SHA, successful named run attempt and that attempt's successful G10. Compare the downloaded tarball, complete site identity and terminal bindings with the reviewed qualification record and the run's evidence. Check the evidence commit's sole parent. Compare the complete effective ruleset with the recorded configuration. Require a fast-forward of `refs/heads/main`, an absent `refs/tags/v0.3.0` and Pages admission for the actual dispatch ref. Any failed or incomplete check refuses publication. Verify the contents actually packaged for Pages, including dotfiles, before the first publication write.

After preflight, fast-forward `main`, create the tag at the candidate SHA, create the curated Release, then deploy the certified site. The coordinator screens and supplies the source archive, Markdown qualification record and evidence attachments. The protected publisher attaches them. Include candidate and artifact identities, job and gate outcomes, commands and environments, exceptions, failure dispositions, retry history and evidence hashes or durable references. Retain the evidence ref through closeout and attach the complete screened terminal pack to the Release for later retrieval.

Read back the exact refs, Release assets and Pages deployment against the certified identities. Install the released archive in a clean library and run the candidate README example. An always-run step retains completed writes and outstanding work for the closeout record. A failed or unconfirmed deployment stays outstanding until explicit maintainer disposition. Recovery uses the certified assets and only completes the outstanding actions. The normal publisher continues to refuse an existing tag.

**LDG-3474 acceptance.** Use a checklist for retry. Before the one native **Re-run failed jobs**, the coordinator records the run, affected job, failure class, original evidence and time. Only runner loss, network or mirror failure, or an accepted native-abort signature qualifies. Keep the existing coverage-only exception through the first rehearsal, with its prerequisite checks green and original failure evidence recorded. Both attempts use the same candidate, evidence input and original G0 artifact ID and hash. Refuse product or test failures, ambiguity without maintainer disposition, a second failure, or unavailable original G0 bytes. A passing rerun cannot establish first-failure eligibility.

Reconcile CI Tiers, Release Order, Tag Handling, GitHub Release Entry, Coverage Triage and What Counts as Green. Preserve G7 article freshness and site checks, agent-context and design-index closeout checks, and the standing Sharadar carried-bars disclosure and its documentation-contract test. Preserve Ubuntu/DuckDB triage, the local WSL trigger, and the surgery stop and blocker-ticket rules. Keep win-builder and CRAN check time conditional on CRAN submission, using the exact G0 bytes. Record gate classes and owners. Treat governance reporting as advisory. Restate acceptance-before-check in G2 and in the playbook, using the amended whole-suite gates.

Replace the old tag gate at `#contract-verification-release-gates`. A release tag is valid when it names the candidate of a completed successful certification run with a successful G10 and was created by the approved publication workflow. Remove force-tag, tag-triggered CI and main-push Pages instructions.

## 4. Out of scope and not built

No per-job record script, certificate script or schema, retry machinery, publication script or harness, rehearsal driver, interface contract, permanent census checker or attestations. No edits under `R/`, `src/` or `tests/`. Cut 73 owns floor selection and restoration. LDG-3463 owns the accepted transition and shared constructor. Keep the original pin and historical control immutable. This cut changes certification and publication evidence identity only.

## 5. Witnesses written before the behaviour

Register each positive and refusal before implementing its check. Record ref, candidate and evidence SHAs, run, attempt, job, expected result and actual result. Use native outputs and the cut checklist to retain the evidence.

| Named witness | Pass and refusal criteria |
| --- | --- |
| `scratch-gates` and `scratch-artifact` | A hosted positive run shows the amended matrix, exact command and digest trace for every consumer, both README install paths, and G6's unpacked source. Observe the same committed manifest and `check_only` set in nightly G3. Alter a downloaded byte and require refusal before use. Plant a checkout install or second build in the trace and require review to reject it. |
| `scratch-completeness` | Separately fail a mandatory leg, cancel a leg, skip a mandatory step while its job is green, omit an expected leg, and present an incomplete native jobs read. Each blocks. The planted failure leaves a G10 diagnostic row and completed siblings. A named inapplicable conditional passes. A run-wide cancellation makes the run ineligible. If needed, replay the cancelled result through the same check with a fixture local to the witness. |
| `scratch-rerun` | Record an eligible planted transient from its original evidence before rerunning. Preserve both attempts. G10 checks retained successes in the original attempt and rerun jobs in the new attempt. Recover the exact original G0 ID and hash with no second build. Missing, expired or changed G0 bytes block. The checklist rejects a planted product failure, unresolved ambiguity and a second failure. |
| `scratch-ref` | Push paired evidence first and then cert. Observe zero runs on evidence push, one certification run on cert push and zero duplicate ordinary runs. Match the selected candidate and resolved evidence SHAs to the pushed refs. Confirm `github.workflow_ref` and `github.workflow_sha`. Missing or mispaired evidence refuses. |
| `scratch-site` | The complete tree with a dotfile passes. Change, add, remove and rename one file in separate cases. Every mutation fails. The disposable publisher also refuses a changed site and a dropped dotfile in the actual Pages package before writes. |
| `scratch-terminal` | A screened complete pack at `dev/release_evidence/terminal/` passes. Refuse a wrong parent, boundary or manifest, changed pin or transition blob, wrong SHA or version, shared checkout or output path, bad exit, missing marker, pin update, and clone disagreement. Refuse wrong base, missing, extra or out-of-scope edit, wrong old value and alteration outside the approved paths. For each clone, refuse all six provenance mutations, changed identity, changed event and the T10 price mutation from `0` to `1`. Remove a G10 terminal binding and show refusal in both G10 and real publisher preflight. |
| `registered-records` and `scratch-floor` | Record a current passing example for each applicable record route and show missing, stale or corrupted applicable proof blocks at its owning check. After Cut 73, the exact floor passes, a wrong installed version fails, and an unavailable recorded source blocks as unavailable. Keep final-candidate local Windows floor proof separately. |
| `disposable-preflight` | Use the real publisher and real certification input. Refuse a scratch certification run specifically because of `cert/scratch-*`, plus unsuccessful and foreign runs, changed workflow and changed helper in separate cases, altered tarball and site, mismatched evidence parent, changed or incomplete effective ruleset, non-fast-forward `main`, existing tag and denied Pages admission on the actual dispatch ref. Confirm no publication writes in each refusal. |
| `disposable-bootstrap-and-approval` | Demonstrate default-branch discovery, selected-ref publisher provenance, fast-forward eligibility, and no deployment from the retired trigger. Show the real job waiting before its first step. Record maintainer review of G10 and explicit approval. Show Pages admission and deployment on the actual eligible ref. For both clients, capture confirmation for approval, tag push and Release creation under auto mode and allowlists. Removing the applicable ask rule makes the witness fail. |
| `disposable-publish-and-recover` | Prove all six D11 results and the ordered writes. Interrupt after the Release exists and before Pages succeeds. The always-run step must retain completed `main`, tag and Release writes and the outstanding deployment. Read back the exact refs and assets. After explicit maintainer disposition, complete only the outstanding deployment with the certified contents under the approved procedure. Verify the deployment, confirm completed writes were protected from repetition, then install the released archive in a clean library and run the README example. |
| `disposable-closeout` | Read back the Markdown, bundle and terminal attachment with Actions logs and artifacts treated as unavailable. Reconstruct the run, identities, outcomes and dispositions from durable evidence. Retain a non-public dry run and useful diagnostics from the planted gate failure. Compare before-and-after production inventories of refs, Pages deployments and Releases for equality. Record remote critical path, total and attended time, queues, cold and warm setup, Windows check and artifact transfer. Any missing exercise or measurement fails rehearsal. |

## 6. Scratch boundaries

Pair `refs/heads/cert/v0.3.0-<n>` with `refs/heads/evidence/v0.3.0-<n>` and `refs/heads/cert/scratch-<case>-<n>` with `refs/heads/evidence/scratch-<case>-<n>`. Push evidence first. On cert push, resolve that paired evidence ref once and bind the SHA. On explicit dispatch, require both SHAs to match the selected cert ref, checkout and paired evidence ref. Refuse a missing or mispaired input. Keep the refs write-once. Certification has no path filter and uses full candidate SHA concurrency with cancellation disabled.

Production scratch jobs use only Actions and contents read permissions, with checkout credential persistence disabled. Use screened synthetic fixtures or authorized content. Mark results as development evidence. Production scratch authorization grants no publisher dispatch, protected approval, deployment, Release, release tag, other production ref mutation, or change to settings, credentials or permissions. Scratch jobs receive no publication credentials, Pages or OIDC permissions. Exercise the real scratch-run refusal only in the separately authorized disposable repository, using its own scratch certification run as input.

## 7. Owner actions, in authorization order

1. Authorize and record D11. A fast-forward of `main` and creation of a new `v*` tag succeed. A force-push or deletion of `main` and an update or deletion of an existing `v*` tag fail. Verify at setup and again on change. No required status check on `main`. Name the maintainer's approved repository-owner GitHub identity for the effective-rule read. Verify it can see inherited rules and bypass actors. An incomplete read or changed configuration blocks preflight.
2. Authorize the protected publication environment with the maintainer as required reviewer and self-approval allowed. The maintainer reviews G10 and confirms approval in the UI or in the client prompt before the first job step.
3. Authorize the `github-pages` policy for the exact eligible dispatch ref. Fast-forwarding `main` leaves the dispatch ref unchanged.
4. Configure and verify Claude Code `ask` and its Codex equivalent for pending-deployment approval, tag push and Release creation, including under auto mode and allowlists. Record each confirmation boundary and the removed-rule failure.
5. Separately authorize the reviewed workflow-only bootstrap on `main`. The same commit installs `publish.yaml` and removes the old Pages push trigger and deployment from `pkgdown.yaml`. Bring that commit into candidate ancestry before freezing the candidate. Verify discovery, provenance, admission and absence of an old deployment in rehearsal.
6. Separately authorize creation and configuration of the disposable repository and its bounded remote mutations. Screen its contents and record material differences from production and what they leave unproven. Complete rehearsal before production publication. Production publication still needs explicit maintainer approval.

## 8. Dependencies and sequencing

The accepted exception permits bounded scratch scaffolding, synthetic fixtures and dry verification. Register witnesses before behaviour. LDG-3471 owns the shared workflow wiring and LDG-3472 supplies the G9 checks. LDG-3473 can prepare the publisher in parallel against the reviewed inputs. LDG-3474 can draft the playbook and checklists in parallel. Integrate after acceptance and registration. Census and close follow integration.

The candidate readiness checklist must pass before final certification.

- Confirm the accepted release sequence and required cuts are integrated. Verify the Cut 71 close, including LDG-3461, LDG-3462 and LDG-3464, and LDG-3463's separately reviewed and maintainer-accepted transition and shared constructor.
- Require Cut 73's qualified independent close for LDG-3469/3470. Restore with `build_library.R --restore --manifest=<committed-manifest> --lib=<fresh-library>`, verify with `verify.R --manifest=<committed-manifest> --lib=<fresh-library>`, then use `run_floor_checks.R --root=<checkout> --tarball=<G0-archive> --lib=<fresh-library> --out=<fresh-logs>`. Retain the local Windows proof on the final candidate and hosted Ubuntu G3. If the floor inputs change, obtain fresh qualification.
- Require the lint cleanup and green G1, WS12 close and a clean early site check, and acceptance of the frozen WS3/WS9 records. Repeat the integrated script/export scan after Cuts 65 and 68.
- Align `release/v0.3.0`, `DESCRIPTION`, NEWS and routing documents. Confirm the local closing checks, triggered records and exact-candidate two-clone proof. Keep the local suite in both debug modes, installed debug comparison, package build and check, README, article freshness, coverage and site checks in the playbook.
- Complete the independent second-machine handoff with the installed candidate, clean session and public example, without the sender's paths or scripts. Verify the inspection and explicit rerun steps in the macro plan. A failed handoff returns to its owning cut and voids the candidate before certification. Complete the disposable publication rehearsal separately.

Keep the January 4–5 product freeze objective and its current definition. The maintainer's decision on a separate tooling completion date remains open pending a bounded assessment. The certified SHA includes reviewed tooling. Any later SHA change requires fresh certification and candidate-bound proof, including terminal qualification. Carry registered records forward only under existing D5 rules. See the Tenth and Eleventh messages, Cut 73 proposal Section 12, and the accepted certification procedure in Section 4 of the amendment.

## 9. Review

- **Independent cut review before registration.** Type 1 and Type 2 both returned `CHANGES_REQUIRED`. An independent reviewer checks this revision's dispositions, acceptance lines, witnesses and measured inputs before registration.
- **Independent implementation review and census.** Enumerate affected workflow jobs, step IDs, matrices, dependencies and conditions, playbook prerequisite IDs and stable contract clauses from their sources before reading the mapping. Reconcile all affected workflows, including ordinary, nightly, certification, publication and pkgdown, against the amended gate table. Map every obligation to an owner or explicit retirement. Plant the Windows debug-comparison omission on a scratch copy. The census must detect it even with a green workflow. Retain the independent inventory and finding.
- **Independent Type 1 close.** Check the integrated SHA, actual runs and attempts, complete gate and evidence bindings, current settings, readiness list and authorized rehearsal. Reject any missing census row, missing exercise, missing measurement or obsolete force-tag or tag-CI instruction. The maintainer writes each operative brief and names its mode. Keep LDG-3463 acceptance separate. Return `NEEDS_TYPE_2` for a design concern and refer a third correction to the maintainer. Record verdicts, dispositions and ratios without gating on ratios. `inst/design/rfc_cycle.md`, Briefs and record rule.

## 10. Effort

| Ticket | Agent hours | Review hours | Maintainer-attended hours |
| --- | ---: | ---: | ---: |
| LDG-3471 | 11–15 | 3.5–5 | 0.5–1 |
| LDG-3472 | 5–8 | 2–3 | 0.5–1 |
| LDG-3473 | 9–13 | 3.5–5 | 2–3.5 |
| LDG-3474 | 5–8 | 2.5–4.5 | 1–1.5 |
| **Cut 74 estimate** | **30–44** | **11.5–17.5** | **4–7** |

The cut estimate uses the settled design total less Cut 73. It includes 5–8 hours for rehearsal, including 2–3 attended. Record hosted queue and run time separately. Service targets bind after rehearsal.

## 11. Decisions for the maintainer

1. Accept the revised four-ticket cut after the independent dispositions are confirmed.
2. Authorize the owner actions and bounded disposable rehearsal separately when their records are ready.
3. Keep the freeze decision open until the bounded assessment shows the identity, requalification and scheduling effects of tooling after product freeze.

## 12. Proposed register text

Insert under the existing keys after acceptance. Replace bracketed fields with actual records. See `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:12457,14752,30110,12576,14819,30295`.

```yaml
cuts:
  - id: 74
    name: "Certify and publish the exact ledgr release candidate"
    cut: "<registration date>"
    status: "open"
    workstreams: [138]
    accepted: "<maintainer acceptance and revision 2 pointer>"
    cut_review: "<independent verdict and dispositions>"
    authority: "WS13 T7, both 2026-12-30 amendments, and the release CI playbook."
    sequencing: "Register witnesses first. Scratch preparation and drafting may overlap. Integrate after registration. Census and close follow integration and authorized rehearsal."
    identity: "Binds the candidate SHA, exact G0 tarball, site contents and terminal evidence."
workstreams:
  - id: 138
    name: "WS13 certification and protected publication"
    cut: 74
    status: "pending"
    requires_review_acceptance: true
    review: {mode: "Type 1", point: "After integrated witnesses and authorized rehearsal, before final certification", reason: "Verify gate coverage, exact inputs, durable evidence, readiness and publication refusals."}
tickets:
  - id: "LDG-3471"
    title: "Certify one build in the existing check workflow"
    workstream: 138
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3461", "LDG-3462", "LDG-3464", "LDG-3470"]
    scope: "Shared workflow wiring, amended gate matrix, G0 artifact, site identity, G10 and evidence bundle."
    acceptance:
      - "The hosted matrix and nightly G3 satisfy Section 3. Every package consumer traces to the verified original G0 bytes."
      - "A completed successful run and successful G10 are both required. Incomplete native results and missing mandatory results fail. The rerun witness proves attempt-aware checks and original artifact retention."
  - id: "LDG-3472"
    title: "Verify terminal and registered release evidence"
    workstream: 138
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3463"]
    scope: "G9 checks using the existing functions, accepted constructor and owning record reviews."
    acceptance:
      - "The complete two-clone pack passes all Section 2.3 checks. The named transport, constructor and per-clone mutations fail."
      - "Absent, stale or corrupted applicable records and incomplete terminal bindings block certification."
  - id: "LDG-3473"
    title: "Publish from the protected candidate ref"
    workstream: 138
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3471", "LDG-3472"]
    scope: "Protected publisher, reviewed bootstrap, manual site-only pkgdown and disposable rehearsal."
    acceptance:
      - "The real publisher refuses every named preflight defect before writes."
      - "Rehearsal proves protected approval, ordered writes, durable attachments, exact read-back, installed smoke and controlled recovery."
  - id: "LDG-3474"
    title: "Document and independently reconcile the release gates"
    workstream: 138
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3471", "LDG-3472", "LDG-3473"]
    scope: "Playbook, qualification record template, retry checklist, tag-validity rule and independent census. Drafting may overlap."
    acceptance:
      - "The coordinator's original-failure record precedes any eligible rerun. The checklist refuses every ineligible case in Section 3."
      - "The independent inventory accounts for every binding obligation and detects the planted omission. Missing bindings, rehearsal evidence or measurements fail close."
```

## Findings not adopted as written

None. The review findings fit the settled workflow and checklist scope.

## Disposition of the review's findings

| Finding | Resolved where |
| --- | --- |
| 1 | Sections 3 and 5, gate matrix and hosted positive and skipped-step witnesses |
| 2 | Sections 3 and 5, exact archive commands and digest traces |
| 3 | Sections 3 and 5, G10 completeness and attempt-aware witnesses |
| 4 | Sections 3, 5 and 12, coordinator retry checklist and acceptance |
| 5 | Sections 3 and 5, two-clone transport, empty error vector and refusals |
| 6 | Sections 3 and 5, five registered records, owning proof and D5 |
| 7 | Sections 3 and 5, screened Release attachments and read-back without Actions retention |
| 8 | Sections 3 and 5, real publisher preflight and Pages package identity |
| 9 | Sections 5 and 6, exact pairing, trigger counts and real scratch refusal |
| 10 | Sections 5 and 7, bootstrap removes the old Pages trigger |
| 11 | Sections 3 and 5, ordered publication, interruption and controlled recovery |
| 12 | Sections 5 and 7, owner identity, approval, ruleset and rehearsal measurements |
| 13 | Sections 3 and 9, documents, independent census and close refusals |
| 14 | Sections 8, 9 and 12, ownership, readiness, freeze and reviews |
| 15 | Section 2, both amendment sets, planner predicate and corrected register citations |
## Amendments after the focused confirmation (release lead, 2026-12-30)

The focused confirmation (`cut74_review.md`, last section) found twelve of
fifteen findings resolved, three partly, no excluded machinery and sizes
within the design. What remained is two points. This section governs where
it differs from the text above.

1. **The nightly G3 witness (findings 1 and 14, and the confirmation's new
   issue).** A scheduled run exists only on a default branch, and the
   production default branch receives the new workflow only at
   publication. So the witness is split and placed where it can run:
   - **Before close, in the rehearsal:** on the disposable repository's
     default branch, the floor job is started through the same entry the
     nightly schedule uses (a manual dispatch of that entry stands in for
     waiting for the clock) and must restore, verify and check as in
     certification. This is a line of the rehearsal checklist.
   - **After publication, in the release closeout:** the first scheduled
     run on the production default branch is read and recorded; a floor
     job that is missing or failing there is a closeout finding that
     returns to the maintainer.
   `scratch-gates` and LDG-3471's acceptance no longer require a nightly
   observation on the production repository before close.
2. **The identity that reads the effective ruleset (finding 12).** The
   publication job reads the rulesets with its own workflow token. The
   rehearsal shows whether that token returns the effective rules
   including inherited rules and bypass actors. If it does, nothing else is
   configured. If it does not, the read is incomplete and publication
   stops, as the design requires; the maintainer then decides, as one of
   the owner-only actions of section 7, whether to give the publication
   environment a read-only credential for that one call. No credential is
   created or configured by this cut.
