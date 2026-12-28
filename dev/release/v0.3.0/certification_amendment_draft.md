# Draft: WS13 certification amendment

Role: record; draft amendment for the maintainer.
Status: draft. Nothing here binds until the maintainer accepts it.
Authority: none. Agent-drafted by Claude (release lead), 2026-12-28. It
changes no gate, workflow, test, script, contract or ticket.
Sources read at `integration/v0.3.0` (`6ee0b7b0`); the CI, tools and
long-window files there are identical to `origin/release/v0.3.0`. Readiness
input: `dev/audit/ws13_prep/readiness.md` and `certification.md` on
`audit/ws11b-v0.3.0`. Paths are repository-relative.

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

Gate IDs after this amendment: G0 identity and build; G1 formatting lint;
G2 Ubuntu current (debug on, debug off, R-floor leg); G3 measured floor
environment; G4 Windows; G6 coverage; G7 documentation and site; G9
registered records; G10 certificate; G11 no-Suggests check. G5 and G8 are
retired and their IDs are not reused.

"Synthesis" below is `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md`;
"seed v2" is `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_seed_v2.md`;
"plain suite" is `inst/design/rfc/rfc_test_suite_plain_v0_2_x_synthesis.md`.

### 2.1 Retired machinery

| # | Current clause | Disposition | Proposed text | Reason |
| --- | --- | --- | --- | --- |
| 1 | Synthesis §1:45-47, "no correctness, coverage, platform, documentation or registered-record gate is removed" | Amend | "No correctness, platform, documentation or registered-record gate is removed. The test-profile gates (G5, G8), profile completeness, the coverage threshold and the local test budget are retired by the plain suite; this amendment lists each one and its replacement." | The plain suite removed them on 2026-12-03. The sentence would otherwise be false |
| 2 | Synthesis D3:103-105, DAG node "G5 isolated CRAN" | Retire | Delete G5 from the DAG. CRAN-mode evidence (`NOT_CRAN` unset) comes from the conditional win-builder gate on the G0 tarball, only for a CRAN submission (row 27) | Plain suite §3:94-102 deleted `prepare-cran-test-library.R` and the profiles; §4:116-118 has every job run the whole suite. G4 already runs `--as-cran` |
| 3 | Synthesis D3:105-106, DAG node "G8 review profile and profile completeness" | Retire | Delete G8 from the DAG | Plain suite §2:74-75 forbids a completeness checker; §4:116-118 replaces tiers with the whole suite in every job |
| 4 | Seed v2 §4.2 census rows "Ordinary fast profile" (:194), "Isolated-CRAN preparation/profile" (:195), "Review profile" (:200), "Profile completeness" (:201), "v0.1.x acceptance tests" (:189) | Retire | Mark each "Retired: plain suite §3-4; the whole suite runs in G2, G3, G4 and G11" | Their tools and suites are deleted (plain suite §3:94-102). The tests they held were mined into topic files |
| 5 | Synthesis D4:128-129, "Isolated CRAN preparation and coverage are separate jobs" | Amend | "Coverage is a separate job." | No isolated CRAN preparation exists. Coverage stays separate, as the playbook's coverage-abort lesson needs (`inst/design/release_ci_playbook.md:29-32`) |
| 6 | Synthesis D5:158-163 and seed v2 §6.3:328-333, example `id: fast-profile-reference` | Amend | Example becomes `id: h1-resource-check`, `action: rerun`, `reason: worker transport changed` | The fast profile is gone. The readiness note suggested `terminal-release-fixture`, but that record may never be reused across commits (it runs on the committed candidate, row 21), so it is a misleading example of `reuse` |
| 7 | Synthesis D6:171-174, binding remote list naming "test-profile completeness, isolated CRAN, the coverage threshold" | Amend | "Binding remote: candidate identity; formatting lint; the whole suite on Ubuntu current with debug on and debug off; the debug comparison on Ubuntu and Windows; the measured floor environment; the no-Suggests check; the Windows check; a completed coverage run with its percentage reported; documentation freshness; the pkgdown build; and every registered record checker the release requires." | Plain suite §2 and §4; contract release gates `inst/design/contracts.md:4450-4452` already says coverage is reported, 80 % is a review target and nothing fails on it |
| 8 | Synthesis D6:180-184, "The registered local host owns the fast-profile budget in `tests/test-gates.yml` …; the workflow comment … is corrected" | Amend | Delete the first two sentences. Keep: "A maintainer exception records the failed bound and its reason without relabelling the measurement." Add: "No gate times the test suite. Product timing obligations (rule-5, H1) keep their own contracts." | The file and the comment no longer exist. Plain suite §2:74-76 bans test-time thresholds. The exception rule still serves rule-5 and H1 |
| 9 | Synthesis D7:192-194, outputs come from "… the test control plane …" | Amend | "Outputs come from the existing owners: testthat, `R CMD check`, `covr`, lintr, registered checkers and GitHub job summaries." | The control plane is deleted (plain suite §3:95) |
| 10 | Seed v2 §4.2:187, census row "Formatting and semantic lint \| G1" | Amend | "Formatting lint \| G1 \| Binding. Semantic lint retired." | Commit `464ea74f` (2026-11-29) dropped the semantic job: it never applied its own rules, and run with them it found no real defect. No accepted text recorded that retirement. **The maintainer confirms or rejects it here** |
| 11 | Synthesis D3:110-115, "Seed v2's census table (Section 4.2) is binding as the initial mapping" | Amend | "Seed v2's census table, as amended by the 2026-12 WS13 amendment, is binding as the initial mapping." Everything else in the paragraph stays, including the mechanical census check | Rows 4, 10 and 12-17 change the table |

### 2.2 Qualification and gates kept or named

| # | Current clause | Disposition | Proposed text | Reason |
| --- | --- | --- | --- | --- |
| 12 | Macro plan §7, Release (`macro_plan.md:5172-5173`), "Verify the whole suite in both debug modes and debug parity"; census has no row | Amend (add row) | Census row: "Whole suite, debug off \| G2 \| Binding. `R CMD check` of the G0 tarball on Ubuntu current with `LEDGR_INTERNAL_DEBUG=0` set before the check." The existing debug-on check stays as G2's main leg | `tests/testthat.R:12` honours a caller-set mode, so one extra leg delivers it. CI today runs the suite debug-on only; the DoD needs both. Cut closes already do both locally |
| 13 | Plain suite §4:130-138 and `tests/README.md:99-102`, debug comparison on Linux and Windows; census has no row | Keep (add row) | Census row: "Debug comparison \| G2 and G4 \| Binding. `tools/debug-comparison.R` on the library `R CMD check` installed. A skipped comparison is a missing binding result." | Today it is skipped on Windows when the check fails first (readiness §4); G10 must not read a skip as a pass (D7) |
| 14 | Plain suite §4:124-128, no-Suggests job; census has no row; D4 and G3 do not cover it | Amend (add gate) | New gate G11: "Ubuntu, R release, hard dependencies plus testthat, no other suggested package visible; `R CMD check --no-manual --no-build-vignettes --ignore-vignettes` of the G0 tarball with `_R_CHECK_FORCE_SUGGESTS_=false`; fails on a stray suggested package." G3 does not cover it | Answers the open D4/G3 question. The macro plan's "minimum-dependency rules" (`macro_plan.md:2424-2425`) and the playbook's "minimal-dependency job" (`release_ci_playbook.md:55-58`) mean this job; G3 is the measured floor. Two gates, two names |
| 15 | Plain suite §4:139-140, locale ordering on both platforms; census has no row | Keep (add row) | Census row: "Collation locale provision \| G2, G3, G4 \| Binding. Fails visibly if no locale sorts differently from C." | It exists as the step at `.github/workflows/R-CMD-check.yaml:204-215`. The census must own every existing step (D3) |
| 16 | Synthesis D3:103-104 G2 and G4; contract `contracts.md:4453-4454` | Keep | Unchanged. G2 Ubuntu current and G4 Windows `--as-cran` check the G0 tarball, with the README cold-start check in G2 | Contract and macro plan (`macro_plan.md:2427-2428`) |
| 17 | Workflow full-tier R-floor leg (`R-CMD-check.yaml:89-99`: Ubuntu, R 4.6.0, current dependencies); census has no row | Keep (add row) | Census row: "R floor with current dependencies \| G2 \| Binding." | It is the only R-floor evidence until G3 is green. Dropping it would need a reason; none exists |
| 18 | Synthesis D4:132-140, M4 manifest and G3 | Amend | Keep D4's G3 rules as written (exact manifest, fail on any difference, unavailable blocks, nightly lane). Add: "The manifest is regenerated against the frozen `DESCRIPTION` before the candidate and proven on Ubuntu with R 4.6.0. G3's floor checks are the plain suite: `R CMD check --no-manual --no-build-vignettes` of the G0 tarball, then the README cold-start check. Suggests come from the manifest's `check_only` set." | The current manifest is stale: `dev/bench/v0_2_3_install_floor/manifest.csv:9` lists `yyjsonr` as an import that `DESCRIPTION` no longer has, and its floor command `run_floor_checks.R:44-47` calls the deleted `tools/run-test-profile.R`. D4 also requires the measured floors in `DESCRIPTION`; `proposed_description_floors.md` was never applied. M4 closeout open points 1-3 (`closeout.md:90-97`) are answered here |
| 19 | Synthesis D8:198-203, one retry, coverage-abort retry kept through the first rehearsal | Keep | Unchanged | Matches `release_ci_playbook.md:457-468` |
| 20 | Synthesis D6:171 "lint"; G1; `R-CMD-check.yaml:133` `--fail-on-findings=true` | Keep | Unchanged: G1 is blocking, with no advisory mode, no ratchet and no blanket suppression. One bounded mechanical cleanup lands after M1 and WS11b integrate and before the candidate (ticket T5) | Maintainer decision, 2026-12-28. Today 387 findings keep G1 red (readiness §3) |
| 21 | Seed v2 §4.2:204, "Terminal-outcome release fixture \| G9 \| Binding registered release fixture"; playbook `release_ci_playbook.md:245-250`; macro plan `macro_plan.md:2411-2415`; contract `contracts.md:4514-4517` | Amend | "Terminal-outcome release fixture \| candidate-keyed local evidence plus G9 \| Binding. Run both README commands (`run_release.R --release terminal`, then `check_terminal_record.R --self-test`) in two fresh clones of the exact candidate SHA, without `--accept`. Require `LEDGR_TERMINAL_RELEASE_OK` and `LWREG_TERMINAL_CHECK_OK`. G10 records the hashes of both output directories and refuses without them. G9 runs the checker self-test on the committed `expected.json`." | The fixture installs from a clean checkout, not from the tarball, and its output cannot be committed into the candidate it certifies (D1:89-90). D3's "hosted CI validates committed records" cannot cover it as written. The rule itself is unchanged |
| 22 | Synthesis D3:117-121 and D5:149-153, pre-candidate local evidence (registered-host timing, private Sharadar records, WSL gate) and its reuse rules; seed v2 census rows :202-207 | Keep | Unchanged. This includes the H1 resource check (`contracts.md:4463-4493`, "Incomplete evidence blocks certification"), the rule-5 installed gates (`contracts.md:4522-4528`), rule-4 golden roots and the standing Sharadar claim | All are standing guarantees; nothing in the plain suite touches them |
| 23 | Synthesis D6:173-174 "documentation freshness, the pkgdown build"; census rows :197-199 (article freshness, pkgdown, agent-context and design-index checks) | Keep | Unchanged. G7 runs `tools/render-vignettes-gfm.R --check --all` and builds the site bundle once. The agent-context and design-index row is the playbook's release-closeout review (`release_ci_playbook.md:116-126, 182-197`); `tools/governance-report.R` is report-only and advisory | The accepted Cut 58 pkgdown home-page exception means G7 cannot pass until WS12 repairs it (readiness §7) |
| 24 | Synthesis D1 and D2 (:77-99), candidate, certificate, one build | Keep | Unchanged. Every package-check job, G11 included, consumes the G0 tarball | Today the no-Suggests job builds its own tarball without vignettes (`R-CMD-check.yaml:285`); the tooling cut changes that (T7) |
| 25 | Macro plan WS13 portability (`macro_plan.md:2388-2402`) and synthesis D12:290-297 | Keep | Unchanged. The independent portability rehearsal and the D12 rehearsal are separate obligations | DoD Release and Teaching items (`macro_plan.md:5170-5171`) |
| 26 | Synthesis D9, D10, D11 (:213-286); macro plan `macro_plan.md:2430-2433` | Keep | Unchanged: promote the exact certified SHA to `refs/heads/main` by fast-forward, create `refs/tags/v0.3.0` at it, deploy the certified site bundle and attach certificate and tarball, all through the approved publication workflow | The playbook's force-tag recipe (`release_ci_playbook.md:257-262`) contradicts D11 and is replaced by the tooling cut (synthesis §4) |
| 27 | Seed v2 §4.2:208, "Win-builder \| Conditional publication prerequisite" | Amend | "Win-builder and CRAN-mode check \| conditional, CRAN submission only \| exact G0 tarball on win-builder; CRAN check time checked before submission." | Takes the one CRAN guarantee G5 held. Plain suite §2:75 already asks for the CRAN check time before submission |
| 28 | Synthesis §5 item 1 (:320-324), mechanical census check | Keep | Unchanged; it checks the census as amended | The census grows by rows 12-15 and 17 |

## 3. CI execution policy

The problem (`.github/workflows/R-CMD-check.yaml`): runs share the group
`<workflow>-<ref>` and cancel in progress on every ref except `main` and
`v*` tags (:20-22). A branch push in the quick tier that touches only
`inst/design/` or `docs/` runs nothing (:68-87). So a documentation push to
`release/v0.3.0` cancels a dispatched full run and then runs nothing. This is
how `e062efe0` was left without a result.

**Now, before the tooling cut: a dedicated write-once branch.**

1. Push `refs/heads/cert/v0.3.0-<n>` at the candidate SHA. Nobody pushes
   to it again. A new candidate gets a new `<n>`.
2. Dispatch the full tier on it:
   `gh workflow run R-CMD-check.yaml --ref cert/v0.3.0-<n> -f tier=full`.
3. Record the run ID and check that the run's head SHA equals the candidate.

This works with today's workflow and needs no change. The group is per ref,
so pushes elsewhere cannot cancel it. Dispatch events are never
path-filtered (:71). The branch push starts a quick run in the same group,
which the dispatch cancels; that is expected. Do not use a `v*` name.
Such a run is **pre-certification evidence, not a certificate**: each job
builds its own tarball and no artifact hash is recorded.

**At certification: a commit-keyed workflow (ticket T7, not applied).**

- A separate certification workflow, triggered by a push to `cert/**` and
  by `workflow_dispatch` with the candidate SHA as input.
- `concurrency: group: certify-${{ github.sha }}` (or the input SHA),
  `cancel-in-progress: false`.
- No path filter (D5). It checks out the exact SHA and fails if the
  checkout differs from the requested SHA.
- The push trigger avoids the D9 bootstrap for certification: a push
  trigger runs from the pushed ref, while `workflow_dispatch` needs the file
  on the default branch.
- `R-CMD-check.yaml` gains `branches-ignore: ['cert/**']` on `push`, so a
  candidate push does not start a duplicate quick run.
- The existing concurrency expression on `R-CMD-check.yaml` is not changed.
  Changing it is a gate change the maintainer has not asked for.

## 4. Smallest credible certification procedure

"Works" means the tool runs on the release today. "Repair" names the ticket
in Section 5.

| Step | What | Tool or workflow | State |
| --- | --- | --- | --- |
| 1 | Preconditions: this amendment accepted; Cuts 61-68 (and 69-70 if registered) integrated; T1-T6 closed; WS12 complete; product frozen; WS3/WS9 frozen-build records accepted (DoD, Integrated evidence) | `tickets.yml`, macro plan | Open |
| 2 | Prepare the candidate on `release/v0.3.0`: align `DESCRIPTION`, NEWS and routing documents; apply the measured floors | Ordinary commit | Floors need T6 |
| 3 | Local closing qualification on the candidate SHA: whole suite debug on and off (`tests/README.md#running-the-suite`); `tools/debug-comparison.R`; `R CMD build` and `R CMD check --no-manual --no-build-vignettes`; `tools/check-readme-example.R`; `tools/render-vignettes-gfm.R --check --all`; `tools/check-coverage.R`; `dev/build-site.R` | Existing tools | Works, except `dev/build-site.R` (home page fails; WS12) |
| 4 | Pre-certification CI: dedicated branch and full-tier dispatch (Section 3) | `R-CMD-check.yaml` | Works. Red today on the TTR test (T1), Windows source binding (M1 Cut 61 WS123) and lint (T5) |
| 5 | Terminal fixture: both commands, two fresh clones of the SHA, no `--accept`, both markers (row 21) | `dev/bench/v0_2_2_long_window_regression/run_release.R`, `check_terminal_record.R` | Repair: T2 (three caller breaks), T3 (identity transition) |
| 6 | Measured floor, local proof on Windows before G3 exists | `dev/bench/v0_2_3_install_floor/build_library.R`, `verify.R`, `run_floor_checks.R` | Repair: T2 (deleted command), T6 (stale manifest) |
| 7 | Conditional local evidence: H1, rule-5 installed gates, Sharadar records, WSL gate. Find a current accepted record or rerun (D3, D5) | Their registered harnesses | Works; owners named in their contracts |
| 8 | Re-scan certification scripts against the integrated exports | `dev/audit/ws13_prep/terminal/api_scan.R` (on `audit/ws11b-v0.3.0`) | Works; rerun after Cuts 65 and 68 (T8) |
| 9 | Independent portability rehearsal on a second machine, installed candidate, no sender paths (row 25). A failure returns to its owning cut and voids the candidate | Independent agent with the macro-plan checklist | Procedure only; no script needed |
| 10 | D12 rehearsal, once, on a rehearsal candidate: certification run, non-public publication dry run, altered-artifact rejection, approval prompt, D9 bootstrap, a deliberately failing gate | Certification and publication workflows | Repair: T7 |
| 11 | Certification run on the final candidate: G0-G4, G6, G7, G9, G11, then G10 with the step 5 and 7 evidence hashes | Certification workflow | Repair: T7 |
| 12 | Maintainer reviews G10's table and approves in the protected environment (D10) | GitHub environment, prompt-confirmed | Repair: T7 (environment, `ask` rules) |
| 13 | Publication: fast-forward `main`, create `v0.3.0`, deploy the certified site bundle, create the Release with certificate and tarball (D9) | Publication workflow | Repair: T7 (workflow, ruleset, bootstrap) |
| 14 | Publication verification: `main` and `v0.3.0` resolve to the SHA; Release asset and Pages hashes match the certificate; install the released tarball in a clean library and run the README example; then the playbook closeout duties | `git ls-remote`, `gh release view`, `tools/check-readme-example.R` | Works once step 13 exists |
| 15 | CRAN only: win-builder on the G0 tarball and CRAN check time (row 27) | `devtools::check_win_*` | Works; not needed unless v0.3.0 goes to CRAN |

## 5. Tooling tickets the amendment implies

Proposed scopes only. `tickets.yml` registers. T1-T3 match the draft
[Cut 71 proposal](cut71_proposal.md) (WS134, LDG-3461-3463).

| Ticket | Scope | Depends on |
| --- | --- | --- |
| T1 (LDG-3461) | Keep the native-record copy test running without TTR: guard it or split a native-indicator case (`tests/testthat/test-native-run-record.R:50-56`). No other expectation changes | None |
| T2 (LDG-3462) | Migrate the terminal fixture's three caller breaks (`terminal_release.R:111, 140-141, 190`). Replace `run_floor_checks.R:44-47` with the plain-suite command of row 18 and retire `fast_profile_summary.csv` as floor evidence. One diagnostic fixture run on `integration/v0.3.0`, without `--accept`, recording every difference. A positive control shows the comparison still fails on a planted economic change. No new reference value is accepted | None for the code; the run needs a machine-queue slot |
| T3 (LDG-3463) | The identity transition for the 8 values the strategy edit must change (`strategy_source_hash` and `config_hash` in four arms). A dated transition record beside the original pin, and a `terminal_update_target()` that names it. Any other difference is a finding, not part of the transition | T2; the integrated product after Cuts 61-68 (Cut 64's format transition and Cut 65's export changes can move identities again) and Cuts 69-70 if registered; maintainer authorization |
| T4 | Windows split-source binding reports the wrong refusal class. Already owned | M1 Cut 61 WS123 |
| T5 | One bounded mechanical lint cleanup of every G1 finding, layout only, no suppressions, gate stays blocking. Whole suite and debug comparison after | M1 Cuts 61-65 and WS11b Cuts 66-68 integrated (26 `R/` files overlap), and Cuts 69-70 if they touch `R/` |
| T6 | Regenerate the M4 manifest against the frozen `DESCRIPTION` (drops `yyjsonr`). Apply the measured floors to `DESCRIPTION` (D4). Prove install and floor checks on Ubuntu with R 4.6.0. Keep `verify.R`'s fail-closed check | Dependency set frozen (after Cuts 64-65); before the candidate |
| T7 | The WS13 tooling cut. Certification workflow: one G0 build, the amended DAG (G1-G4, G6, G7, G9, G11, G10), the debug-off leg (row 12), G3 from the T6 manifest, G11 on the G0 tarball, the Section 3 concurrency, a certificate. Publication workflow (D9) with its bootstrap. `pkgdown.yaml` dispatch-only. Nightly G3. `branches-ignore: ['cert/**']` on `R-CMD-check.yaml`. Census check (§5 item 1) and the other §5 evidence registered before coding. Synthesis §4 targets: the contract tag-validity sentence, playbook release order and "What Counts as Green", the `release_evidence` convention, ruleset, protected environment and `ask` rules. Settle there whether the terminal fixture can run in hosted G9 | This amendment; synthesis §7 questions; T6 for G3. Green results also need T1, T4, T5 and WS12 |
| T8 | Re-scan certification scripts against the integrated exports; route any new break | Cuts 65 and 68 integrated |
| WS12 | Repair the pkgdown home page and the Cut 47 reference index; then the early site check (`dev/build-site.R` in a clean checkout) | WS12's own cuts; before G7 can pass |

## 6. What the amendment does not change

- Product semantics, identities and store formats.
- D1, D2, D8, D9, D10, D11, D12 and synthesis §4-§7, except the census
  rows and the cross-references above.
- The plain-suite rules, the 80 % coverage review target with no threshold,
  and the absence of any suite time gate.
- Blocking formatting lint and its configuration.
- The terminal fixture's scenarios, its `run_release.R --release` entry
  point and its expected economic outputs.
- Registered-host timing, H1, rule-5, rule-4 and Sharadar obligations, the
  WSL trigger and the standing Sharadar claim sentence.
- `R-CMD-check.yaml`, `pkgdown.yaml` and the current playbook, which stay in
  force until T7 replaces them.
