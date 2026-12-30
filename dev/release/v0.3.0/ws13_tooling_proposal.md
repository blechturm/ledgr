# WS13 tooling (T6 and T7): cut proposal, draft

Status: draft by a Codex session for the release lead, 2026-12-30, read
only, on `integration/v0.3.0` at `c9ee62fb`. **It binds nothing and
registers nothing.** The maintainer writes every operative brief; this is
input for that.

Read by the release lead (2026-12-30, about 04:50). Confirmed: the
amendment's acceptance and its six conditions, the macro plan's WS13 text,
and that no certification or publication workflow exists. The three-part
split, the owner-only lists and the decisions (a) to (e) are consistent
with the accepted amendment as the release lead drafted it. **Not
checked:** the line citations one by one, the witness lists against
synthesis section 5, and every effort figure (all guesses). An independent
cut review by a reviewer other than the drafter is owed before
registration.

Companion: `ws13_tooling_sizing.md`.

---

**Draft, 30 December 2026.** This proposal binds nothing. It puts v0.3.0 certification tooling beside the remaining product work.  
**Three parts.** A delivers the measured dependency floor. B certifies one build. C publishes that build through the approved workflow.  
**Total effort, guessed.** 82–144 agent hours, 34.5–62.5 independent review hours and 8.25–16.5 attended maintainer hours. About 125–223 person-hours, plus the final release window.  
**Owner work.** Author the operative briefs, authorize the rehearsal and settings, accept the terminal transition separately, and confirm publication.  
**Start now.** Prepare the restore, census, certification jobs and publisher against scratch inputs. Resolve the final floor at dependency freeze and certify after the product freeze.  
**First decision.** Use the accepted design in full for v0.3.0, or explicitly carry the tooling obligations to the next release and use the playbook in force.

### Basis and registration

I checked the sizing against `integration/v0.3.0` at `c9ee62fb`. The accepted amendment binds the tooling direction. T6 and T7 are proposed. The checked-in promotion gates stay in force until the authorized cutover. No build, test, workflow or settings change was performed for this draft. [Amendment 3–38, 355–379]

Source references below use these repository-relative paths. `dev/release/v0.3.0/` planning records are on the release-lead branch.

| Reference | Path |
| --- | --- |
| Amendment / Synthesis / Seed | `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md` / `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md` / `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_seed_v2.md` |
| Cycle / Tickets / Plan | `inst/design/rfc_cycle.md` / `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` / `inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md` |
| Contract / Playbook | `inst/design/contracts.md` / `inst/design/release_ci_playbook.md` |
| Check CI / Site CI | `.github/workflows/R-CMD-check.yaml` / `.github/workflows/pkgdown.yaml` |
| Sizing / Lint | `dev/release/v0.3.0/ws13_tooling_sizing.md` / `dev/release/v0.3.0/lint_cleanup_proposal.md` |
| Checklist / Runbook / Forecast | `dev/release/v0.3.0/certification_checklist.md` / `dev/release/v0.3.0/rehearsal_runbook.md` / `dev/release/v0.3.0/forecast_2026-12-29.md` |

Use **next free number** for each cut, workstream and ticket as the maintainer registers it. Give A, B and C separate workstream claims and close points. Following Cut 71, record authority, acceptance, independent cut verdict, order, scope and identity impact. Each ticket names dependencies, a failing witness and its evidence pointer. Register the synthesis §5 witnesses and the amendment controls before coding. Reconcile all three in `tickets.yml`, the sole sequencing authority. Finding-bearing reviews go in the packet, with verdict and pointer in Tickets. Record review ratios without gating and return a third correction to the maintainer. [Tickets 12457–12472, 14711–14716, 30053–30089. Cycle 284–334, 354–387]

**Identity impact.** Package floors and source, archive and site digests can change. No product semantics, execution paths, public API, store formats or snapshot, configuration or run identities are expected to move from this tooling. Cut 71 owns the separate terminal identity transition. [Amendment 159–189, 365–377. Tickets 30079–30089]

### Part A · T6 measured floor

**Scope.** Change `DESCRIPTION`, `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` and, under `dev/bench/v0_2_3_install_floor/`, `manifest.csv` and `coherence.csv`. Create `restore_library.R`, dated records `resolution_v0_3_0.md` and `qualification_v0_3_0.md`, and `snapshot_search_v0_3_0.csv` if the floor inputs change. Reuse `build_library.R` for resolution, `verify.R` for the isolated library and `run_floor_checks.R` for qualification. Keep their historical records linked to their original commit. Retain the new run outputs `floor_checks.csv`, `floor_checks.log` and the four step logs with the qualification record. [Sizing 86–91. `dev/bench/v0_2_3_install_floor/build_library.R` 56–93, 95–147. `dev/bench/v0_2_3_install_floor/verify.R` 23–53. `dev/bench/v0_2_3_install_floor/run_floor_checks.R` 9–17, 51–63]

Resolve the frozen dependency graph. Drop the stale direct `yyjsonr` row and revalidate the measured floors for codetools, DBI, digest, rlang, tibble and cpp11. Keep R 4.6.0 as the declared floor. Record the hard and `check_only` closures, exact versions and recoverable sources. The old Windows measurement is a starting point. The restore reads the committed manifest and installs from its listed sources without resolving newer versions or rewriting it. [Amendment 146, 360. `DESCRIPTION` 17–55. `dev/bench/v0_2_3_install_floor/manifest.csv` 1–10. `dev/bench/v0_2_3_install_floor/proposed_description_floors.md` 8–40, 57–58. `dev/bench/v0_2_3_install_floor/closeout.md` 75–97]

**Out of scope.** Product code, tests, new dependency policy, the certification workflow and publication. G11 belongs to B.

**Register these proofs.**

- Resolve against frozen `DESCRIPTION`. Require every direct floor and both closures to agree with the manifest, with zero unmet constraints. Plant a stale direct entry and an unmet constraint in scratch copies. The reconciliation must fail. [Amendment 146, 360. `dev/bench/v0_2_3_install_floor/find_snapshot.R` 1–13. `dev/bench/v0_2_3_install_floor/build_library.R` 95–138]
- Restore in a fresh Ubuntu R 4.6.0 library. Record the effective library paths, exact versions, sources, toolchain, input digests, install, whole-suite package check and README cold start. Repeat the Windows floor qualification on a trial archive. Substitute an installed version and make one declared source unavailable. The first must fail verification. The second must report unavailable and block G3. Run all controls on disposable libraries and scratch archives. [Synthesis 125–142, 330–331. Amendment 146, 324. Tickets 30066–30078]

**Owner only.**

1. No GitHub settings action is needed. The maintainer authorizes the cut and accepts the floor record. The agent prepares the resolved diff, constraints and both host records.

**Earliest start.** Restore and refusal controls now. Resolve, apply and qualify the real floors at dependency freeze after Cuts 64–65, using the completed LDG-3462 runner. Close A before the final candidate is pinned. B then uses the same restore for candidate and nightly G3. [Amendment 319–324, 355–361. Tickets 30066–30078]

**Review and effort.** Independent Type 1 close before B relies on the manifest. The A author cannot review A. **Guesses:** 10–18 hours agent, 4.5–8.5 hours independent review, 1–2 hours attended maintainer. The resolver and checker exist. The range covers Linux source recovery, system dependencies and independent graph verification. [Cycle 274–295. Sizing 86–91, 134–142]

### Part B · T7 certification

**Scope.**

- Create `.github/workflows/certify.yaml` and `.github/workflows/measured-floor.yaml`, shared by certification and the nightly lane. Change `.github/workflows/R-CMD-check.yaml`, `.github/workflows/pkgdown.yaml` and `tools/check-readme-example.R`. Reuse the lint, coverage, article, site and parity drivers. Add an exact-archive install option to the README driver for certification and release smoke. [Amendment 140–157, 296–310, 361. Check CI 111–156, 169–244, 250–286. Site CI 3–6, 24–68. `tools/check-readme-example.R` 17–55]
- Create `tools/release/certificate.R`, `tools/release/terminal-evidence.R`, `tools/release/registered-evidence.R` and `tools/release/check-census.R`. Create `dev/release/v0.3.0/certification/certificate-schema.json`, `release-census.csv`, `release-census-inventory.csv` and `retry-policy.md` under that same certification directory. Change Tickets for the witness registrations and `release_evidence` convention. Update `dev/release/v0.3.0/certification_checklist.md` with the evidence owners. [Synthesis 86–92, 112–123, 144–211, 319–343. Amendment 156, 255–265, 361]
- The evidence commit adds only `dev/release/v0.3.0/certification/terminal/manifest.csv` and `clone-1/` and `clone-2/` beneath that directory. Each clone contributes `terminal_release.json`, `build.json`, `build.log`, `run.stdout.log`, `run.stderr.log`, `checker.stdout.log`, `checker.stderr.log` and `exit-codes.csv`. The commit has the candidate as its only parent. It stays on its write-once evidence ref. [Amendment 191–218]

**Out of scope.** Lint cleanup, terminal pin edits, authoring or accepting LDG-3463, rerunning other workstreams’ campaigns, production deployment and product changes.

**Gate scope and proofs.** Run the positive and failing cases on scratch refs or in the disposable repository. Use clean jobs and separate libraries. Each gate reports the command, environment, duration and native log pointers. [Synthesis 103–142, 188–196. Amendment 124–157]

| Gate | Witness to register before coding |
| --- | --- |
| G0 | Push and dispatch resolve the same full candidate SHA and exact evidence SHA. Refuse a wrong SHA or missing evidence mapping. Build once with vignettes, hash the source archive, and verify that every package-check job consumes it. Reject substituted bytes. Test competing runs with non-cancelling candidate-SHA concurrency and no path filter. |
| G1 | Reuse the blocking formatting configuration. A clean tree passes and a planted finding fails. Final green depends on T5. |
| G2 | Log three Ubuntu checks on G0: current debug on, current debug off, and R 4.6.0 with current dependencies. Prove real non-C collation, installed-library debug parity and the README cold start. A missing leg, locale, parity result or README result blocks G10. |
| G3 | Run A’s exact restore on Ubuntu R 4.6.0, then locale, plain package check and README. Exercise mismatch and unavailable controls in candidate CI and prove the nightly invocation uses the same restore contract. |
| G4 | Run Windows `--as-cran`, locale and debug comparison on the installed G0 package. Plant a skipped comparison and require G10 to refuse it. Win-builder, CRAN-mode evidence with `NOT_CRAN` unset and CRAN check time apply only if submitting those exact bytes to CRAN. |
| G6 | Run coverage separately from unpacked G0 source. A completed report below 80% remains advisory. An aborted run blocks. Record the percentage, least-covered files and HTML. |
| G7 | Run article freshness, the standing documentation and governance review, and one pkgdown build. A stale article fails. Transfer and verify the Pages-ready bundle. The governance reporter remains advisory. WS12 supplies the site repair and final documentation evidence. |
| G9 | Exercise the terminal controls below. For H1, rule-5, golden roots, Sharadar and the conditional WSL record, refuse missing, stale or corrupt applicable evidence. Record the owner, invalidation set, source, environment, command, checker and disposition. Keep restricted runs and data local. |
| G11 | Inventory every visible library. Permit the hard, testthat and named check-tool closures. Reject a stray Suggests package outside them. Check G0 with `--no-manual --no-build-vignettes --ignore-vignettes` and `_R_CHECK_FORCE_SUGGESTS_=false`. Prove the LDG-3461 copy case executed without TTR. |
| G10 | Inject a failing gate and a missing binding result. Siblings finish, the table identifies the affected gate and G10 refuses certification. Test failure, unavailable, advisory and authorized exception dispositions separately. |

G5 and G8 are retired. Coverage execution binds. Hosted clocks advise. No suite time gate. The certificate records schema, repository, version, candidate, workflow/run/attempt/job IDs, archive and site digests, environment manifests, gate owners/classes/outcomes, evidence hashes and authorized dispositions. Reuse it for the same SHA and archive only. [Amendment 102–157, 255–265. Synthesis 77–101, 144–196]

**Terminal transport.** Run the fixture and checker with `--self-test` in two fresh clones of the exact candidate, with different checkout and output paths. Require both exit codes zero per clone, `LEDGR_TERMINAL_RELEASE_OK`, `LWREG_TERMINAL_CHECK_OK` and equal payloads. Screen the complete pack before any public push. Use clean neutral paths and plant sample user paths, credentials and private data to prove screening blocks transmission. If screening finds real sensitive content, rerun in a clean environment. Local checks own on-disk native digests, clean inputs, loaded-library provenance and in-process assertions. G9 verifies the transported records independently where it can. [Amendment 17–35, 191–253. `dev/bench/v0_2_2_long_window_regression/README.md` 32–59. `dev/bench/v0_2_2_long_window_regression/terminal_build.R` 13–34, 42–72]

G9 refuses a wrong or extra parent, an out-of-path diff, an unlisted/changed file, a changed pin or transition blob, a mismatched candidate/version, inconsistent provenance, unequal payloads or reused paths, a missing marker, a nonzero exit, `--accept` or a pin-update marker. Exercise the shared constructor with wrong base, missing, extra or out-of-scope edits, a wrong old value and an altered untouched original. Use the separately accepted LDG-3463 record. Tickets widen the review from eight to 25 observed identity paths. For each clone repeat the six provenance mutations and the identity, event and T10 price mutations. G10 binds every file hash, both compilers and native output digests, both blobs and every G9 outcome to the exact evidence SHA. Omit a field and prove refusal in G10 and the publisher. Exercise retention by attempting to update or delete a disposable evidence ref and by checking retrieval by SHA after simulated closeout. [Amendment 159–189, 220–265. Tickets 30079–30089. `dev/bench/v0_2_2_long_window_regression/check_terminal_record.R` 128–147]

**Census, triggers and retry.** Independently enumerate job/step IDs in both old workflows, playbook prerequisite IDs and contract clause IDs. Compare that inventory to the literal amended census, including standing claims and conditional external checks. Delete a row from each source family and require failure. Keep ordinary CI and its concurrency expression, exclude `cert/**` and `evidence/**` pushes, add nightly G3 beside nightly current, retire the tag full tier and make pkgdown manual site-only at cutover. Exercise the trigger matrix in scratch with production writes disabled. Exercise one clean retry for a declared transient on the same candidate and record both attempts. A deterministic failure, a second transient or a changed candidate stops the release. Preserve the accepted coverage-abort retry through rehearsal. [Seed 177–241. Synthesis 198–211, 231–233, 319–343. Amendment 147, 156, 296–310. Playbook 457–468]

**Owner only.**

1. After the scratch retention proof, authorize creation of a rule for `evidence/**` that allows new refs and refuses updates and deletion, if decision (d) is accepted. Do this before the first public evidence push. The agent prepares the exact scope, export and six-condition evidence checklist.
2. Separately accept the independently reviewed LDG-3463 transition before final G9. The agent prepares the exact-build linkage, original pin provenance and the 25-path review. No publisher credentials or publication settings are needed for B’s scratch close.

**Earliest start.** Build B now against scratch inputs. G3 needs A, G9 needs LDG-3463, and final green needs LDG-3461, LDG-3464, T5, WS12 and applicable frozen records. Run T8 after Cuts 65 and 68 under its own scope. Stage the production trigger retirements for C’s cutover. [Amendment 319–329, 357–363. Tickets 29965–29979, 30053–30089]

**Review and effort.** Independent Type 1 close before relying on G10 or retiring any fallback. The B author cannot review B or supply the independent census inventory. **Guesses:** 46–80 hours agent, 19.5–34 hours independent review, 2.5–5 hours attended maintainer. Existing lanes cut setup work. Terminal transport, negative controls and cross-job validation account for the range. [Cycle 274–295. Sizing 99–110, 114, 118]

### Part C · T7 publication

**Scope.** Create `.github/workflows/publish.yaml`, `tools/release/verify-publication.R` and `tools/release/rehearse-publication.R`. Create `dev/release/v0.3.0/certification/{ruleset-setup.md,retention.md,agent-approval.md,d12-rehearsal.md,publication-closeout.md}`. Change `inst/design/contracts.md`, `inst/design/release_ci_playbook.md`, Tickets, `dev/release/v0.3.0/{certification_checklist.md,rehearsal_runbook.md}` and, at closeout, `AGENTS.md`, `inst/design/README.md`, `inst/design/decisions.md` and `inst/design/rfc/README.md` where the release routing changes. The owner applies the recorded Claude Code and Codex session rules. The record names the actual settings files or policy locations once verified. [Synthesis 213–288, 306–317. Playbook 182–197. Sizing 111–120]

Bootstrap the publisher and its runtime files on the default branch and include that ancestry in the candidate before pinning it. Dispatch by certification run ID. After approval, verify origin, run/attempt, candidate, successful G10, terminal binding and actual downloaded archive and site bytes. Prove the executing publisher matches the candidate, the exact dispatch ref is admitted to Pages, the live ruleset matches and the release tag is new. Fast-forward `refs/heads/main`, create `refs/tags/v0.3.0`, deploy the unchanged site bundle and create the curated Release with certificate and tarball. Verify refs, asset and site digests, and a clean install and README smoke. Replace the contract’s tag-validity sentence and the playbook’s release order, green definition, CI tiers, tag and Release instructions. Keep the whole-suite wording and the standing, WSL, DuckDB, surgery and coverage-triage duties. [Synthesis 213–254, 306–317. Amendment 154, 329–333. Contract 4599–4617. Playbook 40–85, 141–154, 225–290, 308–468]

**Out of scope.** Product changes, automatic CRAN submission, a second approver or credential model, and production publication during rehearsal. Independent second-host portability is a separate release obligation.

**Register these proofs.**

1. Refuse altered tarball and site bytes independently, a foreign run and a non-successful run. Also refuse missing terminal bindings, changed publisher bytes or Pages policy, divergent `main` and an existing release tag. Exercise actual artifact transfer in the disposable repository. [Synthesis 213–254, 327–329. Amendment 255–265]
2. Record six real ruleset outcomes against the named disposable configuration. A fast-forward and new `v*` tag succeed. A force-push or deletion of `main`, and an update or deletion of an existing `v*` tag, fail. Change the ruleset and prove the publisher refuses a mismatch before mutation. Repeat setup verification whenever the ruleset changes. [Synthesis 280–288, 332–336]
3. An agent dispatch reaches pending environment approval. The actual command prompts even in auto mode. The maintainer’s confirmation releases the job. Removing the `ask` rule makes the witness fail. Also exercise the tag-push and Release-create prompts in both release clients. [Synthesis 256–278, 337–341]
4. Run D12 end to end using the real lookup, artifact transfer, hash checks, approval wait, bootstrap, provenance and Pages-policy checks. Execute or capture the exact ref, Pages and Release mutations against the disposable target. Compare read-only before/after inventories of production refs, Pages deployments and Releases. Inject a failing gate and inspect G10. Record Windows, queue, cold/warm cache, transfer, total, remote critical path and attended time. Missing a measurement or mutation trace fails the rehearsal. The 45-minute certification and 30-minute release-day attendance figures are hypotheses until measured. [Synthesis 290–304, 342–353. Runbook 80–81]

**Owner only, in order.**

1. Authorize the disposable repository and its Actions and Pages settings. The agent prepares the mirror, isolated credentials, settings diff and production inventory commands.
2. Configure the disposable publication environment with the maintainer as required reviewer and self-review allowed. Set Pages to admit the chosen exact dispatch ref. Configure the branch and tag rules, with no required check on `main`. The agent prepares the settings values and the six-outcome exercise.
3. Enable the always-ask rules in the actual release clients and personally confirm the rehearsal prompt. The agent prepares the exact command matches and the removed-rule control.
4. After independent rehearsal review, authorize the publisher bootstrap and matching production settings. Configure the `main` and `v*` rules, the protected publication environment and the Pages policy. The agent prepares the bootstrap PR, settings export and comparison against the rehearsed configuration. Land the publisher and manual-only pkgdown trigger together so the bootstrap push does not deploy Pages. Merge the bootstrap ancestry into the release line before pinning the candidate.
5. On the frozen candidate, review G10 and explicitly confirm the protected deployment. The agent prepares the run ID, digests, intended ref updates and closeout record. [Synthesis 58–73, 235–288, 327–353. Amendment 17–38, 329–333]

**Earliest start.** Draft now against B’s agreed interface. Exercise D12 on a rehearsal SHA before production cutover. Production approval waits for reviewed A/B/C, the frozen build and the separate installed second-host portability pass. [Amendment 153, 319–332. Plan 2408–2428, 5269–5276]

**Review and effort.** Independent Type 1 close before production settings or promotion. The C author cannot review C. For all three parts, the independent cut review checks requirement ownership first and challenges grouping and review points second. A Type 1 design concern returns `NEEDS_TYPE_2`. A change to accepted authority or the evidence boundary takes Type 2 first. The maintainer writes and names the mode of every operative brief. **Guesses for C:** 26–46 hours agent, 10.5–20 hours independent review, 4.75–9.5 hours attended maintainer. The range covers bootstrap, settings and real end-to-end proofs. The forecast’s three-hour practice covered Windows and minimal CI. [Cycle 267–295, 342–367. Sizing 111–120, 134–142. Forecast 63–69]

### Decisions for the maintainer

| Question | Recommended option and consequence | Strongest alternative and consequence |
| --- | --- | --- |
| **(a) Which release procedure should govern v0.3.0?** | Use A+B+C. It implements the accepted design and gives one publishable certificate. Product freeze can hold its forecast window even if tooling pushes publication later. | Explicitly defer tooling to the next release and use the in-force playbook, including branch qualification, green main CI and main pkgdown, then a fresh tag with green tag CI and a curated Release. This sets aside D1’s certificate, D2’s shared G0 archive, D3’s amended DAG and census, D4’s exact floor/nightly tooling, D5’s certificate reuse and registered evidence convention, D6’s amended hosted gate composition, D7’s aggregate diagnostics and D8’s complete candidate-keyed retry/stop record. It also sets aside the six-condition hosted terminal transport and G10 binding, D9’s approved exact-artifact publication and bootstrap, D10’s approval controls, D11’s protections and setup proof, and D12’s tooling rehearsal and measurement. Keep applicable local and standing evidence, the whole suite in both debug modes and parity, blocking lint, coverage reporting, the separate terminal transition and independent portability. This requires a recorded amendment to WS13 and the release definition of done. [Synthesis 77–353. Amendment 17–35, 124–157. Contract 4599–4648. Playbook 128–154, 470–490. Plan 5269–5276] |
| **(b) Is B with playbook publication acceptable as a middle route?** | Use A+B+C. B yields a useful certificate, and C is what carries its exact bytes and approval into the public release. B needs A to pass G3. | Accept A+B with an explicit one-release disposition. Keep D1–D8 certification and all six terminal conditions. Keep the existing main/site/tag gates and defer their trigger retirements. Set aside D5’s reuse of the certificate in lieu of main/tag gates, the D9 publisher, bootstrap and certified-byte deployment, D10, D11 and D12’s end-to-end publication proof and measured targets. The certificate is valid for its named run. Playbook publication can rebuild and does not inherit the certificate’s artifact guarantee. The independent portability proof still applies. [Synthesis 144–169, 213–353. Amendment 153–154, 361. Playbook 141–149] |
| **(c1) Which interfaces should implementation use?** | Approve the workflow paths above, stable G-numbered job IDs and a versioned JSON certificate with the D1 and terminal fields. Dispatch takes both SHAs. A `cert/v0.3.0-<n>` push takes its event SHA and resolves the already-pushed `evidence/v0.3.0-<n>` once to a full SHA, then verifies parent and manifest. This lets B and C build against one interface. | Use a separately maintained candidate-to-evidence mapping. It makes the pairing explicit and adds a source of drift that needs its own validation. [Synthesis 77–92, 378–379. Amendment 207–229, 255–265, 296–310] |
| **(c2) How should G3 restore the floor and how should lanes cache?** | Keep the CSV with exact sources. Cache downloads only. Key by lane, OS image, R and toolchain plus manifest digest for G3 or resolved dependency inputs for current lanes. Keep G11 uncached. Cold and warm paths must verify the same declared inputs. | Use a source-pinned lockfile and initially disable caches. That gives a different restore tool and a clean baseline, with added migration work and longer repeated setup. [Synthesis 125–142, 379–381. Amendment 142, 146] |
| **(c3) Which bootstrap and Pages policy should C use?** | Bootstrap on `main`, merge that ancestry into the release line and dispatch from `refs/heads/main`. Keep Pages admitted to that exact ref and prove the publisher matches the candidate. This uses the last recorded policy. | Bootstrap on `main` and dispatch from the exact release branch. That lets the run use the release branch’s workflow and requires the owner to admit that exact branch to Pages and prove the policy. [Synthesis 235–254, 382. `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_final_review.md` 21–40] |
| **(c4) Which agent commands must prompt?** | Approve exact client rules matching pending-deployment approval, pushes to full tag refs and GitHub Release creation. Exercise the actual commands and accepted forms in Claude Code and Codex, including auto mode. Record the working rules before approving the publisher. | Require browser confirmation for each release action while testing the client configuration. That provides human control in the interim and leaves the D10 agent-prompt proof open. [Synthesis 256–278, 337–341, 383–384] |
| **(c5) What precisely earns the coverage-abort retry?** | Accept a literal native-abort or instrumentation-read signature from a known coverage-only failure, with the job stage and exit status, and pin a sanitized sample before coding the classifier. Keep declared runner/network failures separate and refuse ordinary covr/test failures. | Use the same one-retry limit with a maintainer-classified recorded native signature for the rehearsal, then codify it from the evidence. This costs a human decision on the fault and requires the exact matching rule before unattended use. [Synthesis 198–211, 385. Amendment 147. Playbook 444–468] |
| **(d) What evidence survives closeout?** | Retain the screened evidence refs and their contents indefinitely. Permit creation and deny edits/deletion. At publication and closeout, verify the ref, SHA and manifest and record the retrieval pointer. Preserve the attached certificate and tarball beyond workflow artifact expiry. | Keep the live ref through closeout, then move the verified commit and pack to a named durable archive. Require a restore-by-SHA test and owner authorization before removing the live ref. This introduces an archive owner and a retrieval dependency. [Amendment 17–35, 255–265. Synthesis 225–229] |
| **(e) May the owner create a disposable GitHub repository for D12?** | Yes. Use a disposable target with the relevant production features and screened or synthetic inputs. Exercise actual ref and deployment behavior there and compare read-only production inventories. | Use a read-only request trace for the mutations and a separately authorized existing test target for GitHub enforcement. This can prove the publication path ran. Without an enforcement target, the six ruleset outcomes and live approval behavior remain open. [Synthesis 332–353. Runbook 80–81] |

### Sequence

Dates are proposed work slots. The January 6–7 product freeze is a planning window, not a tooling completion date. The lower estimate needs separate implementation and independent review capacity. Keep local release work out of the exclusive Cut 43 window and campaign nights. [Forecast 9–34, 71–116. Sizing 134–148]

| Day | Tooling beside product work | Attended maintainer time |
| --- | --- | --- |
| Dec 30 | Choose the release route. Prepare the cut entries, independent census input and proof list. Resolve the §7 interfaces. | Route, briefs, rehearsal target and retention decision. |
| Dec 31 | Independent cut review. Register accepted entries and witnesses. Begin A’s scratch restore, B’s G0 and census, and C’s bootstrap and settings preparation in parallel. | Cut dispositions and authorization to start. |
| Jan 1 | Exercise A’s restore controls. Wire B’s Ubuntu, Windows, lint and minimal lanes. Prepare the disposable settings and approval rules. | Disposable settings when ready. |
| Jan 2 | Wire G3, standalone coverage and site bundle transfer. Work on the publisher against scratch artifacts. | Resolve the coverage signature with the agent. |
| Jan 3 | Exercise terminal pack screening and refusals, registered-record composition and G10 aggregation. Continue publisher controls in parallel. | Review any evidence-boundary decision. |
| Jan 4 | Run the trigger matrix, census omissions, wrong-run and tampered-artifact cases. Review A when the dependency graph has settled. | Accept A when its proofs pass. |
| Jan 5 | Run D12 if the scratch lanes are ready. Otherwise use this slot for fixes and run D12 at the first green rehearsal candidate. Review B and C independently. | Actual prompt confirmation and rehearsal findings. |
| Jan 6 | Close remaining tooling findings. If D12 and reviews passed, authorize production settings and bootstrap before pinning the final candidate. | Settings, bootstrap and any separate LDG-3463 acceptance then due. |
| Jan 7 | Record product freeze when ready. Complete or verify bootstrap ancestry, WS12 and registered-record readiness. Resolve the real floor here if dependency freeze slipped. | Freeze and outstanding dispositions. |
| Freeze +1 day | Run frozen local qualification and terminal clones. Bind current product records. Run the independent installed handoff and WS12 finish in parallel where capacity allows. | Terminal acceptance if still due, WS12 cold read and evidence dispositions. |
| Freeze +2 days or later | When all prerequisites close, run final G0–G10 on the pinned candidate and evidence SHA. Then approve, publish and smoke-check through C. | G10 review and explicit publication confirmation. |

### Risks and what settles them

- **Default-branch dispatch and Pages.** The October review recorded a main-only Pages policy. The current policy, dispatch ref and workflow revision need confirmation. D12 tests bootstrap and changed-policy refusal. Before production mutation, the publisher checks the live policy and exact workflow bytes. [`inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_final_review.md` 21–46. Synthesis 235–254, 344–353]
- **GitHub settings and credentials.** Ruleset availability, actor and admin bypass behavior, required reviewers, prompt enforcement, cross-run artifact permissions, expiry and quotas, and Pages/OIDC and Release write permissions are unconfirmed for this rollout. The setup exercise and D12 test the actual clients and a matching target. The owner compares production settings before enabling publication. [Synthesis 256–288, 327–353. Site CI 11–18, 52–68]
- **Queueing, bytes and partial publication.** Scratch runs test queued same-SHA pushes, run-attempt selection and retention through closeout. D12 verifies the Pages handoff preserves the bundle and injects a stop after a ref write. A partial write goes to the maintainer with the observed refs and completed steps. An existing tag is never moved or deleted by a retry. [Synthesis 198–229, 290–299. Amendment 296–310]
- **Missing sources.** Certification/publisher workflows, the release census checker, hosted terminal composition, a D11 setup record and an executed D12 record: **source not found** in `.github/workflows/`, `tools/`, `dev/release/v0.3.0/` or the proposed T7 registrations in Tickets. Exact client prompt settings and a literal historical coverage-abort signature: **source not found** in the checked-in workflow and release tooling, the release records, the final review or the playbook triage text. T8’s audit script: **source not found** at `dev/audit/ws13_prep/terminal/api_scan.R` in the integrated checkout. The amendment names the audit ref for its owner to use. [Checklist 12, 54–60. Runbook 3–6, 80. Playbook 444–468. Amendment 325–326, 355–363]