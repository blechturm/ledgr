# WS13 tooling (T6 and T7): sizing

Status: sizing by a Codex session for the release lead, 2026-12-30, read
only, on `integration/v0.3.0` at `c9ee62fb`. Preparation only; it registers
nothing. Every effort figure is a guess, as the text says.

Checked by the release lead (2026-12-30, about 04:15), three facts only:

- the certification amendment is accepted and binds
  (`inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md`,
  "Status: accepted", 2026-12-29; T5 to T8 "proposed here, not registered");
- the macro plan's WS13 text requires one build, one certificate, a
  rehearsed non-public promotion and publication without rebuilding;
- `.github/workflows/` holds `R-CMD-check.yaml` and `pkgdown.yaml` only:
  no certification or publication workflow exists.

Not checked: the per-row citations and the estimates.

**Why this exists.** The forecast of 2026-12-29 prices a three-hour
rehearsal and half a day of certification. It does not price T6 or T7.
That is an omission in the forecast.

---

**Smallest route.** Register and land T6 and T7, rehearse off production, then certify one frozen SHA and publish its verified tarball and site through the approved workflow. [A 319–332, 355–363]  
**Total effort.** About **125–223 person-hours** for T6 and T7, including review and rehearsal. This is a sizing guess. The final release window is separate. [F 23–34, 57–69]  
**Owner only.** Configure production rulesets and environments, authorize the cut and settings changes, separately accept the terminal transition, and confirm publication. [S 256–288; A 17–38]  
**Start now.** Draft the cut, census, workflows, scripts and controls. Exercise them on scratch candidates while the dependency set and release build settle. [S 319–353, 374–387; A 355–363]  
**Biggest uncertainty.** The publisher must prove that its exact workflow and dispatch ref can pass the live ruleset and Pages checks. That production configuration is **not confirmed**. [S 235–254, 332–352; P 58–68]

## 1. What binds

Citations use these repository-relative paths. `F`, `K` and `U` refer to the release records on the planning branch.

| Key | Path |
|---|---|
| S | `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md` |
| A | `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md` |
| C / L | `inst/design/contracts.md` / `inst/design/release_ci_playbook.md` |
| M / T | `inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md` / `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` |
| W / P | `.github/workflows/R-CMD-check.yaml` / `.github/workflows/pkgdown.yaml` |
| F / K / U | `dev/release/v0.3.0/forecast_2026-12-29.md` / `dev/release/v0.3.0/certification_checklist.md` / `dev/release/v0.3.0/rehearsal_runbook.md` |
| B / J | `dev/bench/v0_2_3_install_floor/` / `dev/bench/v0_2_2_long_window_regression/` |

The revision 2 draft labels itself nonbinding. The maintainer accepted that text on December 29 with six overriding conditions and gave no authority to change publication, credentials or remote protection. The amended synthesis binds WS13. The checked-in contract and playbook govern promotion until T7 replaces them. [`dev/release/v0.3.0/certification_amendment_draft.md` 3–6; A 3–8, 17–46, 365–379; M 2438–2455]

| Decision | Binding for v0.3.0 certification |
|---|---|
| D1 | **Yes.** One full candidate SHA. One named successful run certificate per publication. Record version, schema, gate owners/classes/outcomes, run/attempt/job IDs, environments, hashes and dispositions. [S 77–92; A 255–265] |
| D2 | **Yes.** One normal G0 build with vignettes. Every package-check job consumes it. Win-builder, CRAN-mode evidence, check time and submission of those exact bytes apply only if submitting to CRAN. [S 94–101; A 152–155] |
| D3 | **Yes, amended.** Amended DAG and independently checked census. Siblings finish after a failure. G10 waits for every applicable result. Terminal evidence has its own transport. [S 103–123; A 124–134, 149, 156, 159–265] |
| D4 | **Yes, amended.** Clean jobs and environment manifests. Coverage has its own job. Exact Ubuntu/R 4.6.0 measured floor per candidate and nightly, with unavailable blocking certification. [S 125–142; A 128, 146] |
| D5 | **Yes, amended.** Reuse the certificate on the same SHA and archive only. Heavy local records have named owners, invalidation sets, reproduction and checking. Use `release_evidence` where applicable. Terminal evidence is candidate-keyed. [S 144–169; A 129, 151, 191–218] |
| D6 | **Yes, amended.** Coverage execution and reporting bind. The 80% target and hosted clocks advise. No suite time gate. Formatting lint and applicable product and local evidence still bind. [S 171–186; A 130–133, 148, 151, 157] |
| D7 | **Yes, amended.** Per-gate diagnostics from native tools. G10 distinguishes failed, unavailable, advisory and authorized exception outcomes. [S 188–196; A 132, 141] |
| D8 | **Yes.** One clean retry for declared transients. Record both attempts. Keep the coverage-abort retry through rehearsal. Stop on deterministic failure, a second transient or a candidate change. [S 198–211; A 147] |
| D9 | **Yes.** Approved run-ID publisher, verified artifacts and workflow provenance, exact fast-forward and new tag, unchanged Pages bundle, curated Release and closeout. Bootstrap is part of the proof. [S 213–254; A 154] |
| D10 | **Yes.** Maintainer is the required reviewer. Self-review allowed. Agent release commands always ask. The maintainer confirms approval. [S 256–278; A 154] |
| D11 | **Yes.** Protect `main` and existing `v*` tags. Allow fast-forwards and new tags. Record six outcomes at setup and on change. Compare live configuration before mutation. No required check on `main`. [S 58–73, 280–288, 332–336] |
| D12 | **Yes.** Full non-public tooling rehearsal before publication. Time targets bind after measurement. Independent installed second-host portability is also required. [S 290–304, 344–353, 411–426; A 153; M 2408–2428] |

**Current disagreements.** C requires separate green main and tag CI. L adds a main-push pkgdown build and still gives a force-tag recipe. D5/D9/D11 replace that with evidence reuse, certified site deployment and immutable existing tags. The original synthesis still contains profiles, a binding coverage percentage, a suite time budget and semantic lint. A supersedes those clauses and agrees with C/L on the plain suite and advisory coverage percentage. S §4 also refers to an acceptance-before-check step. Current C and W use the whole suite in package check. L's coverage triage still mentions acceptance tests. [C 4602–4617; L 46–76, 141–149, 252–262, 457–468; S 306–317; A 124–157; W 217–238]

## 2. What exists

| Gate | Binding text | Evidence in the tree |
|---|---|---|
| G0 | **Yes.** Candidate and single build. [S 77–101; A 152] | **Partial.** W checks out and builds per job. Minimal explicitly builds separately without vignettes. Prior local SHA/digest records are examples. No G0 artifact handoff. [W 175–225, 260–286; K 30] |
| G1 | **Yes.** Blocking formatting only. [A 133, 148] | **Mechanism exists.** Blocking linter and upload. T5 cleanup and final zero-findings record are open. [W 111–156; K 31] |
| G2 | **Yes.** Ubuntu current debug on and off, current dependencies at R floor, README, locale and parity. [A 140–145] | **Partial.** Matrix, locale, README and parity exist. The hosted full debug-off check and shared archive are missing. [W 89–102, 204–232; `tests/testthat.R` 9–15] |
| G3 | **Yes.** Measured floor, including nightly. [S 125–142; A 143, 146] | **Partial.** Old Windows manifest and repaired floor runner exist. W's Ubuntu R-floor job resolves current dependencies. Exact Ubuntu restoration and nightly G3 are missing. [B `closeout.md` 3–46, 75–97; T 30066–30078; W 89–99, 175–197] |
| G4 | **Yes.** Windows `--as-cran`, locale and debug parity. [A 141, 143–144] | **Partial.** W runs these on its own build. Parity is skipped if the prior check fails. `NOT_CRAN=true` remains set. The earlier Windows fix is registered complete. [W 169–172, 204–232; T 29965–29979] |
| G5 / G8 | **Retired.** Isolated CRAN profile and review/completeness profiles. [A 114, 125–127, 155] | No such jobs in W or P. CRAN-only evidence stays conditional. [W 27–286; P 20–68] |
| G6 | **Yes.** Clean standalone coverage, execution and report. [A 128, 130, 157] | **Partial.** `tools/check-coverage.R` reports percentage, least-covered files and HTML. W runs it at the end of one matrix leg. [W 234–244; `tools/check-coverage.R` 51–73] |
| G7 | **Yes.** Fresh articles, standing documentation and governance review, one site bundle. [A 151, 154, 363; S 105–110] | **Partial.** Local freshness script and review exist. P builds and deploys after a main push. No certified bundle handoff. WS12 site readiness is still owed in the records. The governance reporter is advisory. [L 94–126, 182–197, 231–244; P 3–6, 48–68; K 42–46; `dev/governance_guard/README.md` 3–8, 23–29] |
| G9 | **Yes.** Terminal, H1, rule-5, golden roots and Sharadar checks. WSL is locally conditional. [A 149–151, 159–253; S 119–123] | **Partial.** Terminal runner, pin and standalone checker exist. LDG-3462 is complete. LDG-3463 is pending and its registered scope grew from eight to 25 paths. Existing local evidence routes include the timing checker, installed snapshot gates and standing disclosure test. Final applicable records and hosted composition are owed. [J `README.md` 32–59; T 30066–30089; `inst/design/manual/benchmark_methodology.qmd` 378–391; C 4610–4648, 4677–4683; L 231–250; K 47–51] |
| G10 | **Yes.** Aggregate and refuse missing or failed binding evidence. [S 86–92, 105–117, 188–196; A 255–265] | **Missing.** W has plan and lint summaries. Neither workflow issues a certificate or binds the terminal evidence SHA. [W 104–109, 135–156; P 20–68; K 55–56] |
| G11 | **Yes.** Minimal library, permitted closures and executed copy case on G0. [A 142, 152] | **Partial.** Uncached hard-dependency and testthat setup, with a testthat-only Suggests guard and separate build. LDG-3461 has prior no-TTR proof. The full closure and final case witness still need wiring. [W 250–286; T 30053–30065] |

For certificate/publisher workflows, the release census checker, hosted record composition, and the D11 setup/D12 rehearsal records, **source not found** in `.github/workflows/`, `tools/`, `dev/release/v0.3.0/` and the T7 entries sought in `T`. The current branch dispatch and coverage retry procedure give partial D5/D8 evidence. The draft checklist and runbook give preparation for D9–D12. [A 277–294, 355–363; L 457–468; K 3–12, 53–60; U 3–6, 68–81]

## 3. T6 itemized

All effort cells in §§3–4 are **guesses**, in hours as **agent implementation / independent review / attended maintainer**. Proposed files and groupings are sizing choices.

| File or record | Change, proof and dependency | Hours and basis |
|---|---|---|
| `DESCRIPTION` | Apply proven hard floors once Cuts 64–65 settle dependencies. Revalidate M4's proposals for codetools, DBI, digest, rlang, tibble and cpp11. Keep the supported R floor. Match the regenerated manifest and prove the installed build checks. [A 146, 360; `DESCRIPTION` 17–30; B `proposed_description_floors.md` 8–40] | **2–3 / 1–1.5 / .25–.5**. Small diff, independent dependency review. |
| B `manifest.csv`, `coherence.csv`, new dated resolution record with `snapshot_search.csv` | Resolve from frozen metadata. Remove the stale direct `yyjsonr` entry, recompute hard and `check_only` closures, record exact sources and prove zero unmet constraints. Reuse `find_snapshot.R`. Refresh the search if the floor inputs change. Preserve historical proof. [A 146, 360; B `manifest.csv` 1–10, `find_snapshot.R` 1–13, `build_library.R` 56–93, 127–138] | **2–4 / 1–2 / .25–.5**. Existing resolver, fresh graph and provenance review. |
| B `build_library.R` and `verify.R` | Add a restore path that consumes the committed manifest. The current builder re-resolves and rewrites it. Reuse `verify.R` unchanged if it suffices with the isolated library. On Ubuntu/R 4.6.0 prove exact recovery from declared sources, a version mismatch refusal and an unavailable source refusal. [S 134–142, 330–331; B `build_library.R` 129–191, `verify.R` 23–53, `closeout.md` 75–97] | **4–8 / 1.5–3 / .25–.5**. Linux system libraries, source or binary restore, negative cases. |
| New dated B qualification record and logs, `T` evidence | Use the repaired `run_floor_checks.R` on a trial archive. Record toolchain, inputs, install, plain check, README, exit codes and hashes. Repeat the prescribed Windows proof and produce Ubuntu/R 4.6.0 proof before certification. Update `T` at registration and close. Existing floor-runner code needs no rewrite if the proof passes. [A 146, 324, 355–360; B `run_floor_checks.R` 41–75; T 30066–30078] | **2–3 / 1–2 / .25–.5**. Existing runner and record format. |

## 4. T7 itemized

**PR** means an agent with repository write access. **Owner** means production GitHub settings or the maintainer's own approval. Tests use scratch branches or a disposable repository. Production `main`, tags, Pages and Releases are untouched during rehearsal. New workflow and helper names below are proposed. [S 319–353, 374–387]

| Item and who | Dependencies and proof off production | Hours and basis |
|---|---|---|
| `.github/workflows/certify.yaml` entry and G0, **PR** | `cert/**` push and dispatch. Resolve candidate and evidence SHAs on both events, verify checkout and version, use non-cancelling SHA concurrency and no path filter. Build once with vignettes, hash and upload. Use scratch pushes, competing runs and wrong-SHA controls. [S 77–101; A 296–310] | **4–7 / 1.5–2.5 / .25–.5**. New triggers, two input paths and artifact handoff. |
| G1, **PR** | Port the blocking lint job. Exercise clean and failing scratch trees. Final green needs T5. [W 111–156; A 148, 361] | **1–2 / .5–1 / 0**. Existing lane. |
| G2 and `tools/check-readme-example.R` as needed, **PR** | Three Ubuntu legs: current debug on/off and R floor with current dependencies. Verify locale, G0 digest, package check, installed-library parity and cold start. Reuse the README driver with an exact-archive install option for release smoke. Scratch logs prove all legs. [A 140–145, 332; W 204–232; `tools/check-readme-example.R` 10–15, 35–55] | **3–5 / 1–2 / 0**. Matrix reuse plus debug-off and archive input. |
| G3, **PR** | Use T6's exact restore, locale, full check and README on G0. Prove matching, changed and unavailable dependencies. Share the job with the nightly lane. [S 125–142, 330–331; A 143, 146] | **3–5 / 1–2 / 0**. T6 handles restoration. T7 handles hosted execution. |
| G4, **PR** | Reuse Windows setup, locale, `--as-cran` and parity on G0. Prove a skipped comparison blocks G10. Final green needs the integrated LDG-3464 repair. [A 141, 143–144, 361; W 169–232] | **2–3 / 1–1.5 / 0**. Existing Windows lane and artifact input. |
| G6 and coverage driver invocation, **PR** | Run separately in a clean library, from unpacked G0 source. Reuse `tools/check-coverage.R`. Prove a low reported percentage is advisory and a failed run blocks. [S 125–132; A 128, 157; `tools/check-coverage.R` 19–45, 51–73] | **3–5 / 1–2 / .25–.5**. Isolate instrumentation and prove both outcomes. |
| G7, **PR** | Run article freshness and record governance/claim review. Build one Pages-ready bundle and hash the bytes to be deployed. Test a stale article and transfer the bundle in scratch. Final green needs WS12. [A 151, 361–363; P 24–56; L 116–126, 182–197] | **3–5 / 1–2 / 0**. Reuse render and site tools, add bundle handoff. |
| G9 terminal and evidence pack/check helper, **PR** | Two isolated candidate clones run the fixture and checker with both markers and identical payloads. Screen before public push, then package outputs/logs/exit codes and hashes in a write-once candidate-parented evidence commit. Define retention through and after closeout. Scratch controls cover parent, diff, manifest, pin, transition, target mutations, provenance, outcomes and markers. Reuse LDG-3463's separately accepted constructor. Keep local build provenance distinct from hosted checks. [A 17–35, 159–265; T 30079–30089] | **7–12 / 3–5 / .5–1**. Evidence boundary, screening and refusal matrix. |
| G9 registered-record helper, **PR** | Wire existing H1, rule-5, golden-root and Sharadar checks and current/local WSL dispositions. Use shareable records and validate invalidation, provenance and checker results. Test stale, corrupt and missing applicable records. [S 119–123, 151–168; A 151, 253; K 48–51] | **4–7 / 2–3 / .5–1**. Several record owners; raw runs are separate. |
| G11, **PR** | Inventory every visible library, allow the hard and named tool closures, reject stray Suggests. Check G0 with the minimal flags. Prove the LDG-3461 case executed without TTR and reject a stray Suggests package. [A 142, 152; W 250–286; T 30053–30065] | **3–5 / 1.5–2 / 0**. Existing minimal setup, stronger proofs. |
| G10 and common certificate/manifest helper, **PR** | Record identities, artifact and evidence hashes, full environments, commands, durations, native logs and all gate outcomes. Always aggregate applicable results. Inject a failed gate and a missing result. Siblings finish and G10 refuses. [S 86–92, 105–117, 188–196, 342–343; A 255–265] | **5–9 / 2–4 / .25–.5**. New schema and cross-job validation. |
| Retry and stop handling, **PR** | Pin declared transient classes and coverage-abort signature. Record one clean retry and both attempts. Exercise transient, repeated and deterministic failures in scratch. [S 198–211, 385; A 147; L 457–468] | **2–4 / 1–2 / .25–.5**. Reuse native logs and job reruns. |
| `.github/workflows/publish.yaml` and verification helper, **PR** | Protected dispatch by run ID. Verify origin, candidate, run/attempt, successful G10 and evidence binding. Verify tar/site SHA-256, workflow provenance, exact Pages ref and live ruleset before mutation. Scratch controls change both artifacts, use foreign/failed runs, change publisher bytes or policy, and supply existing tags or divergent refs. [S 213–254, 327–336; A 255–265] | **5–8 / 2–3 / .25–.5**. Cross-run lookups and fail-closed checks. |
| Publication mutation steps and smoke helper, **PR** | After approval, fast-forward the full main ref, create the full new tag ref, deploy the same Pages bundle, attach certificate/tarball to the curated Release, emit URLs and hashes. Verify remote refs, assets, deployed site and clean install/README. Rehearse exact requests with a verifier or a disposable target. [S 221–233, 344–353; A 329–333] | **5–9 / 2–4 / .5–1**. Four write surfaces, exact bytes and recovery review. |
| Bootstrap PR and branch sequence, **PR** | Rehearse on a disposable default branch. Land publisher code on production `main` only after authorization. Include that history in the candidate before freeze and prove identical workflow provenance and an admitted dispatch ref. [S 235–254; A 304–306] | **2–4 / 1–2 / .5–1**. Default-branch and candidate ordering. |
| W and P changes, **PR** | Keep ordinary CI and existing concurrency. Exclude `cert/**` and `evidence/**` pushes, retire tag full tier, add nightly measured G3 beside nightly current. Make P manual site-only. Exercise the trigger matrix in scratch with deploy writes disabled. [S 231–233, 313–317; A 307–310, 361] | **2–4 / 1–2 / .25–.5**. Existing workflow edits plus trigger controls. |
| Ref ruleset and setup record, **Owner** settings; **PR** record | Allow main fast-forward and new `v*` tags. Refuse main force-push/deletion and existing tag update/deletion. Exercise all six on mirrored disposable refs, then match the live configuration to the named record. Repeat after any change. [S 60–73, 280–288, 332–336] | **3–5 / 1–2 / 1–2**. Setup, six proofs and live comparison. |
| Publication environment and `github-pages` policy, **Owner** | Require maintainer review with self-review allowed. Admit the exact publisher dispatch ref to Pages. Mirror both in scratch and observe pending, rejection and approval without production deploys. [S 235–273; P 58–68] | **1–3 / .5–1 / .5–1**. Settings and deployment-policy verification. |
| Agent `ask` configuration and briefs, **PR** draft; **Owner** enables and confirms | Cover pending deployment approval, tag push and Release creation in each release agent. Prove the prompt works in auto mode and removing it fails the rehearsal. [S 265–274, 337–341, 383–384] | **2–4 / 1–2 / .5–1**. Two agent configurations and a live prompt test. |
| Release census, independent inventory and checker, **PR** | Register §5 proofs before coding. Independently enumerate both old workflows, playbook and contract. Map every item to a new owner or retirement. Delete an entry and prove the check fails. [S 112–117, 319–326; A 134, 156] | **4–7 / 2–3 / .25–.5**. Three source sets and an independent negative control. |
| Contract, playbook, ticket and release records, **PR**; **Owner** approves | Update C tag validity and whole-suite wording. Reconcile L order, green criteria, CI tiers, tags, Release entry, retry and standing duties. Register the cut, witnesses and `release_evidence` in T. Update K/U, ruleset and retention records, and route the decisions/RFC indexes at closeout. Review against the census. [S 306–326; A 29–31, 355–363; L 182–197; K 53–59] | **3–5 / 1–2 / .5–1**. Several linked documents and a cut review. |
| D12 rehearsal driver and record, **PR**; **Owner** confirms approval | Execute lookup, download, hash, approval wait, bootstrap, policy and would-write requests. Require unchanged production inventories. Include tamper and failed-gate controls, Windows, queue, cold/warm cache, transfer, total, critical path and attended time. Run on a rehearsal candidate. [S 290–299, 337–353; U 80] | **5–8 / 2–4 / 1–2**. New end-to-end exercise; forecast's 3 h was a Windows/minimal-CI practice. [F 68] |

## 5. Smallest route that meets the accepted design

- Land the T7 jobs, helpers, controls, settings, documentation and rehearsal above with T6. Reuse the current gate tools and registered checkers. Keep the ruleset proof as a one-time setup record, refreshed on change. One executable dry run can supply several §5 proofs. Keep the separate installed portability rehearsal. [S 71–73, 319–353, 370–387; A 153, 319–332, 360–363]
- For a GitHub-only release, win-builder and CRAN check time are conditional. G5/G8, semantic lint, suite timing and the 80% failure threshold are already retired. Triggered local obligations still need a valid record or rerun. [A 114, 124–133, 151, 155–157; S 119–123, 151–168]
- An explicit maintainer decision is required to omit any binding gate or census proof, drop G3 or its nightly lane, relax G11, skip terminal transport or retention, omit the publisher, protections, prompt or bootstrap, or skip D12 or the independent portability rehearsal. Keeping main/tag release gates or rebuilding the site for release would also set aside accepted text. [S 103–142, 213–317, 319–353; A 17–35, 140–157, 159–265, 361; M 2408–2428, 5269–5276]

## 6. The in-force route

1. Close the release ticket and local gates. Run the suite, package check, installed README, article freshness, site and applicable coverage and WSL checks. Keep the terminal and standing claim evidence, triggered product records, and macro-plan debug-off and portability qualification. Run quick branch CI plus dispatched full CI, or use the full PR witness where the playbook allows. A write-once `cert/**` branch preserves a full dispatch at the intended SHA. [C 4602–4648, 4662–4683; L 88–142, 199–250, 470–486; A 277–294; M 2408–2437, 5269–5276]
2. Promote the intended SHA to `main`. Wait for full main CI and main pkgdown build/deploy. Create the new tag at that SHA, wait for full tag CI, then create the curated Release and record smoke and closeout. The playbook has a force-tag recipe. A fresh v0.3.0 tag can follow the draft runbook's ordinary creation path. [L 141–154, 252–290, 470–490; W 58–65; P 3–6, 48–68; U 81–99]
3. That sequence can satisfy the checked-in promotion gates. It leaves D1/D2 certificate and one-build requirements, D3 amended DAG/census and D4 exact isolated floor/nightly setup unmet. It leaves D5 reuse, D6's missing hosted gate obligations, D7 aggregate diagnostics and D8's full candidate-keyed retry/stop record unmet. It leaves D9–D12 approved publication, protection proofs and tooling rehearsal unmet. Local proofs cover parts of those decisions. Using this route for v0.3.0 in place of WS13 needs a recorded maintainer disposition. [S 75–353; A 140–157, 255–265, 365–379; M 2445–2464, 5269–5276]

## 7. Effort

| Scope | Agent implementation | Independent review | Attended maintainer |
|---|---:|---:|---:|
| T6 | 10–18 h | 4.5–8.5 h | 1–2 h |
| T7, including D12 practice and settings | 72–126 h | 30–54 h | 7.25–14.5 h |
| Combined | **82–144 h** | **34.5–62.5 h** | **8.25–16.5 h** |

These are bottom-up guesses, not elapsed time. The forecast observed 50–60 minutes for combined qualification, 20–45 minutes for a review/re-check and 6–8 hours to close a small cut. Existing lanes drive the low estimates. New evidence and publication interfaces drive the upper ends. The forecast prices 3 h for the narrower rehearsal and half a day for release execution. It does not price this engineering. Do not double-count the narrower rehearsal if D12 absorbs it. Final certification/publication, product repairs and frozen-build campaigns are outside these sums. [F 23–34, 38–69; K 3]

## 8. Order and parallelism

- **Now, beside product work.** Prepare the maintainer brief and Type 1 cut review, register pre-coding witnesses, draft the census, CI and publisher against scratch inputs, and rehearse settings and bootstrap in a disposable repository. Prepare the T6 restore path and evidence template. These items touch no `R/`, `src/` or `tests/`. [S 319–353, 374–387, 398–406; A 355–363; `inst/design/rfc_cycle.md` 276–293, 356–362]
- **At dependency freeze.** Regenerate T6 after Cuts 64–65 and qualify the exact library. Finish G3 and nightly integration. Green G1/G4/G7/G11 need T5, the registered repairs and WS12 as applicable. Run T8 after Cuts 65 and 68. Run D12 on a rehearsal SHA before final certification. Bootstrap production workflow ancestry before pinning the final candidate. [A 319–329, 357–363; S 235–254, 290–304]
- **On the frozen build.** Accept applicable WS3/WS9 records and the exact LDG-3463 transition. Run terminal qualification twice, screen and push the evidence, and finish local and independent portability qualification. Then run final G0–G10 on the pinned candidate and evidence SHA. Approve, promote and smoke-check that result. [A 17–35, 191–265, 319–333; T 30079–30089; M 2408–2428, 5250–5276]

## 9. Risks to resolve in rehearsal

| Not confirmed from this checkout | Required proof or decision |
|---|---|
| Current default-branch workflow availability, exact `GITHUB_REF` behavior and Pages environment policy. The October review recorded a main-only policy. | Prove dispatch provenance, admitted ref and changed-policy refusal with the chosen bootstrap. [S 235–254; P 58–68; `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_final_review.md` 21–44] |
| Live ruleset availability, branch/tag scoping, enforcement and bypass actors, including admins and the publisher. | Prove all six outcomes against the named configuration and compare it with live settings. A dry-run request trace alone cannot prove GitHub enforces them. [S 280–288, 332–336] |
| Required-reviewer support, self-review and admin bypass settings, actual credential scopes, Actions approval permissions and agent prompt behavior. | Verify on the owner's settings and the actual release clients. Record a pending deployment and a confirmed prompt. [S 256–278, 337–341] |
| Cross-run artifact read permissions, run-attempt selection, expiry and quotas. Ref writes, Release writes, Pages and OIDC permissions are also unconfirmed. | Test the chosen credentials, hash the actual downloaded bytes, and verify that the Pages handoff preserves them. Define evidence retention after closeout. [S 213–229, 327–352; A 26–33; P 11–14, 52–68] |
| How a `cert/**` push receives the evidence SHA, how queued same-SHA runs behave, and recovery after a partially completed publication. | Pin and test the input mapping, run selection and ordered mutation failure cases before production. Existing-tag refusal remains binding. [A 296–310; S 198–225, 344–353] |
| Ubuntu R 4.6.0 restore availability and runtime on the frozen graph. | Prove exact libraries and failure on unavailability. Price real queue, cache and transfer times from D12. [B `closeout.md` 75–103; S 134–142, 290–299] |