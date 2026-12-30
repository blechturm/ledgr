<!--
Status (release lead, 2026-12-30, 13:16): DRAFT cut proposal for the certification and publication workflows of WS13
(Cut 74, WS138, LDG-3471 to LDG-3474), in the architecture the maintainer settled on 2026-12-30 (ws13_design.md).
Drafted by a fresh Codex session, read-only. Not yet read in full by the release lead and not yet reviewed:
the independent cut review is running. Binds nothing until accepted.
-->

# Draft · Cut 74 · WS138 · ledgr 0.3.0 certification and publication

This proposal binds nothing. The findings come from read-only inspection. No files, repository settings, or hosted runs were changed.

## 1. Summary

Extend the existing check workflow with a certification tier that builds one source tarball.  
Run every package check on those verified bytes and build the site once.  
Keep hosted terminal verification and the existing registered-record obligations.  
Require a successful run and an explicit completeness verdict, backed by durable evidence.  
Publish the exact candidate and its artifacts through one protected workflow.  
Keep LDG-3471 through LDG-3474 as assigned. Each owns a distinct result that can fail review.

## 2. Measured inputs

The latest authority is the Eighth and Tenth messages and their installed amendment. The Fifth message still governs publication order and publisher provenance. The Tenth settles the evidence path as `dev/release_evidence/terminal/`. The Sixth governs scratch runs. See `maintainer_decisions_2026-12-30.md:418–458,650–674,819–1081,1173–1218` and `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md:87–183`.

| Input | What exists today |
| --- | --- |
| Check triggers and planner | Push, PR, nightly at 04:17 UTC, and manual `quick` or `full` dispatch, defaulting to full. A branch push is quick, and a design/docs-only quick push stops after planning. `main`, `v*` tags, PRs and nightly get full. Quick has Ubuntu R release and the separate minimal job. Full adds Windows and Ubuntu at the `DESCRIPTION` R floor with current dependencies. Concurrency is workflow/ref keyed and cancels in progress except on `main` and `v*` tags. `.github/workflows/R-CMD-check.yaml:3–22,33–109,250–258`. |
| Package checks and coverage | Blocking formatting lint is separate. Each regular matrix leg runs the README install and `rcmdcheck` against its checkout, then debug comparison against the checked installation. Windows adds `--as-cran`. The full Ubuntu R-release leg also runs coverage from source after check and comparison. The script defaults to one collection, fails on execution failure, and reports the advisory 80% target. The uncached minimal job checks visible Suggests and builds its own archive without vignettes. `.github/workflows/R-CMD-check.yaml:111–168,174–286`, `tools/check-coverage.R:9–48,51–72`. |
| README and measured floor | The README script installs `.` into a temporary library and knits the candidate README. The floor runner probes library isolation, installs `.`, checks the supplied archive, then invokes the README script. Only its check step currently consumes the archive. `tools/check-readme-example.R:15–55`, `dev/bench/v0_2_3_install_floor/run_floor_checks.R:30–75,89–117`. |
| Site | Manual dispatch or push to `main` builds `docs` and uploads a Pages artifact. Deployment is gated to `refs/heads/main` and uses `github-pages`. The file grants Pages and OIDC writes and has non-cancelling `pages` concurrency. `.github/workflows/pkgdown.yaml:3–18,20–68`. |
| Terminal functions available to G9 | `terminal_payload()` extracts snapshot, native identities and outputs. `check_terminal()` compares the full payload and validates the four arms. `check_provenance()` checks consistency between the two received JSON records. These functions can be sourced without entering the standalone CLI. Today the CLI and fixture child read the pin directly. The historical LDG-3363 update function is a different path. `dev/bench/v0_2_2_long_window_regression/check_terminal_record.R:1–85,107–148`, `terminal_release.R:513–548` in that directory. |
| Terminal proof that stays local | The CLI calls `terminal_verify_build()` against the original built checkout. It checks tracked inputs, native files on disk and the recorded loaded-library relationship. G9 can check the received digests and command evidence for consistency. The local runs supply the actual clean-checkout, native-file, loaded-library, interruption, rollback and economic proof. Same directory, `terminal_build.R:13–34,42–72`, `run_release.R:8–20`, `README.md:34–88`. |
| Registered-record scripts | Rule-5 installed evidence has `dev/bench/v0_2_3_cut33_snapshot/check-pairs.R` and `dev/bench/cut57/check-pairs.R` for their own records. Match the checker to the accepted record and preserve the original verdict and any separate disposition. Sharadar aggregate checkers include `dev/bench/v0_2_2_real_data_continuity/check_record.R:1–17`, `dev/bench/v0_2_2_real_data_scale/check_record.R:1–13,49–60` and `dev/bench/v0_2_3_ws4b/check_realdata_accepted_differences.R:1–5,50–52`. The owning review determines which record applies. The long-window `check_record.R:1–2,623` is a separate suite checker. |
| Record checks needing an owner | A hosted H1 revision 3 checker and standalone hosted rule-4 and WSL record checkers: **source not found**. Searched `tools/`, `dev/bench/`, `dev/audit/`, both release packets and the workflow files. `dev/audit/ws3_ws9/evidence_bench.md:193–195,467` locates H1 tooling in the private research repository. The historical rule-4 corpus and Ubuntu step are recorded in `inst/design/ledgr_v0_2_2_spec_packet/causal_facts_history_identity_closeout.md:64–74`. WSL is a local procedure in `inst/design/release_ci_playbook.md:333–353`. Preserve their binding obligations through current accepted records and owning reviews. |

## 3. Scope by ticket

| Ticket | Files and smallest change |
| --- | --- |
| **LDG-3471** | Add `.github/workflows/certify.yaml` and `.github/workflows/certify-expected-jobs.txt`. Edit `.github/workflows/R-CMD-check.yaml` for the reusable certification tier, a nightly G3 lane beside the existing nightly matrix, and ordinary push exclusions for `cert/**`, `evidence/**` and tags. Keep ordinary workflow/ref concurrency. Add about 120–170 workflow lines across the certification changes and about 15 lines for expected jobs, legs and mandatory steps. |
| **LDG-3471** | Edit `tools/check-readme-example.R` to accept an explicit archive for certification and release smoke checks. Keep its ordinary checkout invocation. Edit `dev/bench/v0_2_3_install_floor/run_floor_checks.R` to use its existing `--tarball` input for both install and README as well as check. Run the existing coverage script from the unpacked verified archive. |
| **LDG-3472** | Add `tools/check-terminal-evidence.R`, about 100 lines. Source the candidate's existing functions and the accepted LDG-3463 constructor. Add G9 steps to `R-CMD-check.yaml`, a few lines per applicable existing record checker. The other records keep their independent owning reviews. Edit `dev/bench/v0_2_2_long_window_regression/README.md` to document the hosted evidence layout alongside the local procedure. |
| **LDG-3473** | Add `.github/workflows/publish.yaml`, about 90–120 lines of plain steps in one protected publication job. Reduce `.github/workflows/pkgdown.yaml` to a manual, read-only site build with a downloadable result and no Pages deployment. |
| **LDG-3474** | Edit `inst/design/release_ci_playbook.md` for the gate table with classes and owners, retry rule, release and rehearsal checklists, and the agreed evidence directory. Reconcile CI Tiers, Release Order, Tag Handling, GitHub Release Entry, Coverage Triage and What Counts as Green. Edit `inst/design/contracts.md` at `#contract-verification-release-gates`. Edit `AGENTS.md:138` to remove the obsolete deployment instruction. Add `inst/design/ledgr_v0_2_3_spec_packet/qualification_record_template.md`. |
| **Registration and cut evidence** | Edit `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` after acceptance and at close, including the D5 `release_evidence` convention for owning workstreams. Retain `dev/release/v0.3.0/cut74_proposal.md` and `cut74_review.md` in the release-lead tree. Retain `dev/audit/ws138/witnesses.md`, `census_review.md` and `rehearsal.md` in the integrated tree. If reviews have findings, retain `dev/audit/ws138/implementation_review.md` and `close_review.md` per the record rule. |

**Certification.** `certify.yaml` starts on `cert/**` pushes and supports explicit dispatch where available. There is no path filter. Key concurrency to the full candidate SHA with `cancel-in-progress: false`. On push, resolve the paired evidence ref once and bind its SHA with G0. On dispatch, take both SHAs and verify the candidate matches the selected ref and checkout. G0 runs the normal `R CMD build` with vignettes once and publishes the original artifact ID and SHA-256. Every package consumer verifies the archive before use.

**Gates.** G1 is blocking formatting lint. G2 checks Ubuntu R release with debug on and off, plus the R-floor/current-dependency leg. Keep README cold start, collation provision and installed debug comparison where required. G3 restores and verifies the exact measured floor under Ubuntu R 4.6.0 and runs the check and README. G4 keeps Windows `--as-cran` and installed debug comparison. G6 is separate and runs coverage once. G7 checks rendered article freshness and builds the site once. G9 checks registered evidence. G11 uses an uncached library and refuses any visible Suggests beyond the permitted hard and named tool closures. The TTR-free native-record copy must run. G5 and G8 stay retired.

**Completeness and durability.** G10 uses `if: always()`, checks `needs`, and compares the committed list with native job and mandatory-step results, including the attempts that actually ran retained jobs. Use `fail-fast: false` and no `continue-on-error` on mandatory checks. Only a listed conditional with a verified false predicate and recorded reason may skip. Certification requires a completed successful run and explicit G10 success. Upload an attempt-aware bundle even on check failure where the runner can finish it. Include job IDs, conclusions and links, exact commands, environment and dependency versions and sources, toolchains, hashes, durations, and the smallest failure block emitted by the tool. The coordinator attaches the screened bundle and Markdown record to the Release, with dispositions, retry history and durable evidence references.

**Terminal and registered records.** Two fresh local candidate clones use separate external output paths. Require both exit codes zero and both success markers in each clone, exact snapshot, native identity and output agreement, and no `--accept` or pin update. Screen the complete pack and put it on write-once `refs/heads/evidence/v0.3.0-<n>`. G9 checks the sole parent, additions-only boundary and complete file manifest under `dev/release_evidence/terminal/`, original pin and transition blobs, candidate SHA and version, per-clone provenance, exact full payload and refusal witnesses. G10 and publication require the evidence SHA, every file hash, both compilers and native output digests, both blobs and every G9 outcome. Keep the evidence ref through closeout and the screened pack retrievable afterward. H1, rule-5, rule-4, Sharadar and triggered WSL need a current accepted record or rerun. Record the owner, invalidation set, source commit, environment, reproduction, checker and disposition under D5. Private inputs stay local.

**Publication.** After approval and before the first write, verify the named repository, workflow, eligible ref, candidate, run, attempt and successful G10. Verify the default-branch bootstrap, `github.workflow_ref`, `github.workflow_sha` and the candidate checkout used by every helper. Verify the tarball hash, site identity, terminal bindings and evidence commit's sole parent. Compare the effective live ruleset with the recorded configuration, including inherited rules and bypass actors. An incomplete read stops publication. Require a possible fast-forward, an absent tag and Pages admission for the actual dispatch ref. Use full refs. Fast-forward `main`, tag that SHA, create the curated Release with the archive, record and evidence, then deploy the certified site. Read back the refs and artifacts and smoke-test the released archive in a clean library. An always-run step records completed and outstanding work for closeout. A failed or unconfirmed site deployment stays outstanding for maintainer disposition.

**Tag validity.** “A release tag is valid when it names the candidate of a completed successful certification run with a successful final completeness job, and was created by the approved publication workflow.” Keep the existing package, coverage and platform obligations. Put the acceptance-before-check sequence in G2 and the playbook.

## 4. Out of scope and not built

No per-job record script, certificate script or schema, retry machinery, publication script or harness, rehearsal driver, interface contract, permanent census checker, or attestations. No edits under `R/`, `src/` or `tests/`. Cut 73 owns floor selection and restoration. LDG-3463 owns the accepted transition and shared constructor. The original pin and historical control stay immutable. This cut changes certification and publication evidence identity, with no change to package semantics, durable product identities or stored formats.

## 5. Witnesses written before the behaviour

Each scratch case records the ref, SHA, run, attempt, job, expected result and actual result. Register the positive controls and each refusal before implementing the check.

| Hosted exercise | What must happen |
| --- | --- |
| `cert/scratch-completeness-*` | In separate runs, fail a mandatory leg, cancel a mandatory leg, skip a mandatory step while its job is green, and omit an expected matrix leg. G10 must fail each case, name the exact result, and preserve completed sibling results and the available diagnostic. A listed inapplicable conditional is the green skip control. If cancellation ends the entire run before G10 can finish, the run is ineligible. Also replay that native cancelled-leg result through the same final check in a read-only scratch run and require explicit failure. |
| `cert/scratch-artifact-*` | Alter one byte after download. The consumer fails before install or check. For a separate planted transient failure, use native **Re-run failed jobs** and verify the original G0 artifact ID and SHA-256, with no second build. Missing, expired or changed G0 bytes block the retry. Preserve both attempts. |
| `cert/scratch-ref-*` with `evidence/scratch-ref-*` | Print `github.workflow_sha` and `github.workflow_ref` on the non-default ref and compare them with the pushed commit and file. Show one certification run and zero ordinary push runs for the cert push, and zero runs for the paired evidence push. |
| `cert/scratch-site-*` | Transfer a site containing a dotfile. The untouched tree passes. Change, add, remove and rename one file in separate cases. Each must fail. Use complete, unambiguously encoded, deterministically ordered relative paths with file hashes at certification and transfer, and verify the tree actually packaged for Pages. |
| `cert/scratch-terminal-*` with `evidence/scratch-terminal-*` | A screened matching pair passes. Refuse wrong parent or boundary, incomplete or changed manifest, wrong candidate/version, missing command evidence, clone disagreement, and pin-update evidence. Require constructor refusals for wrong base, missing, extra or out-of-scope edit, wrong old value and alteration outside the approved paths. For each clone, refuse all six provenance mutations, changed identity, changed event and the T10 price mutation from `0` to `1`. Missing G9 bindings must also fail G10 and publication preflight. |
| `cert/scratch-publisher-ref-*` | Run the publisher's same eligibility check dry with the scratch run as input. Refuse because of its certification ref before any write. Do not dispatch `publish.yaml`. |
| `cert/scratch-floor-*`, after Cut 73 | The same manifest passes when restored exactly. A wrong installed version fails verification, and an unavailable recorded source blocks with an unavailable verdict. Keep the local Windows evidence separate. |
| Authorized disposable repository | Run the real publisher. Refuse altered artifacts, failed or foreign runs, changed publisher or helper, incomplete or changed ruleset, and an excluded Pages ref before any write. Show default-branch bootstrap, pending approval, the client prompt under auto mode, and failure of that witness with the rule removed. Show all six ruleset outcomes, actual promotion, tag, Release and deployment, read-back and smoke, interrupted recovery, useful diagnostics from a planted failure, and identical production ref, Pages and Release inventories. Record critical path, total, attended, queue, cold/warm setup, Windows and transfer times. Any missing exercise or measurement fails rehearsal. |

## 6. Scratch boundaries

`certify.yaml` and its reusable jobs declare read-only permissions, including only the Actions and contents reads they need, and disable checkout credential persistence. Scratch jobs have no protected environment, inherited publication secrets, write-scoped token, Pages or OIDC permission. `cert/scratch-*` triggers certification and `evidence/scratch-*` only supplies evidence. Use synthetic, screened fixtures and authorized repository content. Mark outputs as development evidence. `publish.yaml` rejects scratch certification refs and never dispatches from a scratch exercise. Scratch authorization covers no publication approval, deployment, Release, release tag, other production ref mutation, or production setting, ruleset, permission or credential change.

## 7. Owner actions, in authorization order

Each item requires separate authorization. Publication itself still requires the maintainer's explicit approval.

1. Authorize and record the D11 ruleset and sufficient read visibility for its effective configuration. Fast-forward and new `v*` tag creation succeed. Force-push and deletion of `main`, and update and deletion of existing `v*` tags, fail. Repeat the six-outcome verification whenever the ruleset changes. There is no required status check on `main`.
2. Authorize the protected publication environment with the maintainer as required reviewer and self-approval allowed. Confirm before any job step starts, through the UI or a maintainer-confirmed prompt.
3. Authorize the `github-pages` policy for the exact eligible dispatch ref. The fast-forward does not change that ref.
4. Authorize and verify Claude Code `ask` rules and the Codex equivalent for pending-deployment approval, tag push and Release creation, including under auto mode and allowlists.
5. Authorize the default-branch bootstrap of `publish.yaml`. Put the reviewed workflow on `main` in a workflow-only commit and incorporate that commit into the candidate lineage before freezing it. Prove discovery, selected-ref provenance and fast-forward eligibility in rehearsal.
6. Authorize creation and configuration of the disposable repository and its bounded remote mutations. Use screened content, record material differences from production and complete rehearsal before production publication.

## 8. Dependencies and sequencing

- The accepted scaffolding exception permits workflow skeletons, synthetic fixtures and dry verification on scratch while the proposal is reviewed. Exercise triggers, archive identity, completeness, retry retention and site-tree comparison early. Register witnesses before behaviour. Integration and cutover follow independent cut review, acceptance and registration.
- G3 waits for accepted Cut 73, LDG-3469/3470. Run `build_library.R --restore --manifest=<committed-manifest> --lib=<fresh-library>`, then `verify.R --manifest=<committed-manifest> --lib=<fresh-library>`, then `run_floor_checks.R --root=<checkout> --tarball=<G0-archive> --lib=<fresh-library> --out=<fresh-logs>`. Cut 73 proves the floor on the integrated tree. Repeat the final-candidate local Windows proof and hosted Ubuntu G3. See `cut73_proposal.md:54–70,172–193` and the Eleventh message.
- G9 qualification waits for LDG-3463's separately reviewed and accepted transition record and shared constructor. The lint cut gates green G1. WS12 and the clean early site check gate green G7. LDG-3461, LDG-3462 and LDG-3464 are recorded complete. Recheck the integrated script/export scan after Cuts 65 and 68. Keep the second-machine portability handoff separate from the disposable publication rehearsal.
- The frozen candidate SHA must contain the reviewed tooling. If product freeze comes first, adding tooling creates a different SHA, so the earlier SHA's certification and exact-candidate terminal proof cannot cover it. Certify the resulting SHA and repeat candidate-bound qualification. Only existing D5 reuse rules can carry applicable registered records across commits. Keep the January 4–5 freeze objective and its current definition pending the maintainer's bounded assessment. The Tenth and Eleventh messages leave that decision open.

## 9. Review

- **Independent cut review before registration.** A reviewer who did not draft this checks accepted-clause coverage and input provenance as Type 1, then challenges grouping and review points as Type 2.
- **Independent implementation review and census.** Reviewers must be independent of the work they review. The census reviewer enumerates workflow job and step IDs, matrices and conditions, playbook prerequisite IDs and binding contract clauses from their sources before looking at the mapping. Reconcile every item to a gate, owner or explicit retirement. On a scratch copy, omit the Windows debug-comparison row once. The inventory must identify the missing obligation even if the workflow is green. Retain the inventory and the finding.
- **Type 1 close.** An independent reviewer establishes that the integrated SHA, run, attempts, evidence, repository settings and rehearsal target are the right ones. The maintainer writes every operative brief and names its mode. A reviewer does not set the challenge for their own design, review their own implementation, or accept LDG-3463 on Cut 74's behalf. Return `NEEDS_TYPE_2` for a design defect and refer a third correction to the maintainer. Record verdicts, dispositions and ratios without gating on ratios. `inst/design/rfc_cycle.md:267–334,354–387`, `AGENTS.md:40–48`.

## 10. Effort

Hours are estimates. Attended time is maintainer time. Hosted queue and run time are elapsed time and should be recorded separately.

| Ticket | Agent | Review | Attended | Basis |
| --- | ---: | ---: | ---: | --- |
| LDG-3471 | 11–15 | 3.5–5 | 0.5–1 | Reuse current jobs. Allow time for artifact handoff, attempt results and negative hosted cases. |
| LDG-3472 | 5–8 | 2–3 | 0.5–1 | Reuse checker functions. Allow for transport refusals and review of record ownership. |
| LDG-3473 | 9–13 | 3.5–5 | 2–3.5 | Plain preflight, owner setup, disposable publication and recovery. |
| LDG-3474 | 5–8 | 2.5–4.5 | 1–1.5 | Release-lead drafting, independent census and integrated close. |
| **Cut 74** | **30–44** | **11.5–17.5** | **4–7** | Design total of 40–62 / 16–26 / 5–9 less Cut 73's 10–18 / 4.5–8.5 / 1–2, using corresponding endpoints. Allow 5–8 hours for the combined rehearsal, including 2–3 attended, within these estimates. |

## 11. Decisions for the maintainer

1. After independent cut review, accept the four-ticket split as one coordinated cut, or return it for a scope amendment if a binding obligation lacks an owner, which holds registration.
2. Authorize the bounded disposable rehearsal separately when its plan is ready, or defer it, which leaves scratch work available but blocks publication readiness.
3. Aim to land the tooling before candidate freeze, or consider freezing product changes first after the bounded assessment, which would require a later candidate SHA and its own candidate-bound qualification.

## 12. Proposed register text

Insert under the existing keys after acceptance. Replace bracketed fields with actual records. Shape follows Cut 71 and WS134 in `tickets.yml:12457–12472,14732–14737,30084–30120`.

```yaml
cuts:
  - id: 74
    name: "Certify and publish the exact ledgr release candidate"
    cut: "<registration date>"
    status: "open"
    workstreams: [138]
    accepted: "<maintainer acceptance and proposal pointer>"
    cut_review: "<independent verdict and dispositions>"
    authority: "WS13 T7, the 2026-12-30 amendments, and the release CI playbook."
    sequencing: "Register witnesses before behavior. Labor may overlap on scratch. Gate integration and close on the named dependencies, independent reviews and authorized rehearsal."
    identity: "Binds the candidate SHA, exact G0 tarball, site content and terminal evidence. Package semantics and durable product and store identities are unchanged."
workstreams:
  - id: 138
    name: "WS13 certification and protected publication"
    cut: 74
    status: "pending"
    requires_review_acceptance: true
    review: {mode: "Type 1", point: "After integrated witnesses and authorized rehearsal, before release certification", reason: "Verify complete gates, exact inputs, durable evidence and publication refusals."}
tickets:
  - id: "LDG-3471"
    title: "Certify one build in the existing check workflow"
    workstream: 138
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3461", "LDG-3462", "LDG-3464", "LDG-3470"]
    scope: "Certification tier, G0 artifact, site content identity, G10 and evidence bundle."
    acceptance:
      - "One G0 build supplies every package consumer. Altered bytes fail and a failed-job rerun recovers the original artifact ID and hash."
      - "Failed, cancelled, improperly skipped and missing mandatory results fail G10. The valid conditional skip passes."
      - "All four site mutations fail. Cert and evidence pushes start no ordinary push runs. The evidence bundle remains usable after native retention expires."
  - id: "LDG-3472"
    title: "Verify terminal and registered release evidence"
    workstream: 138
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3463"]
    scope: "Hosted G9 using existing functions and accepted records."
    acceptance:
      - "A valid two-clone pack passes all Section 2.3 checks. The recorded transport, constructor and per-clone corruptions each fail."
      - "Absent or stale applicable records and incomplete terminal bindings block certification."
  - id: "LDG-3473"
    title: "Publish from the protected candidate ref"
    workstream: 138
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3471", "LDG-3472"]
    scope: "Protected publisher and manual site-only pkgdown workflow."
    acceptance:
      - "Scratch, unsuccessful and foreign runs, changed publisher or helpers, altered artifacts and ineligible repository state are refused before writes."
      - "The disposable rehearsal proves approval, ordered writes, exact read-back, installed smoke, and durable interrupted recovery."
  - id: "LDG-3474"
    title: "Document and independently reconcile the release gates"
    workstream: 138
    status: "pending"
    priority: "P1"
    effort: "M"
    dependencies: ["LDG-3471", "LDG-3472", "LDG-3473"]
    scope: "Playbook, qualification record template, tag-validity rule, census and rehearsal evidence."
    acceptance:
      - "The independent inventory accounts for every binding obligation and detects the planted omission."
      - "A qualification record missing a required binding cannot support publication, and a rehearsal missing an exercise or measurement cannot close."
```