<!--
Independent cut review of cut74_proposal.md (plan draft of 13:16). Fresh Codex session, read-only, 2026-12-30.
Verbatim below, with the local home-directory prefix in its links replaced by <home>/.
Verdict: Type 1 CHANGES_REQUIRED, Type 2 CHANGES_REQUIRED; fourteen blocking patches to the proposal text, one advisory.
No finding asks for machinery the settled design excludes.
-->

Cut 74: independent cut review

Reviewed by an independent Codex session that did not draft the proposal.

> **Type 1:** does every requirement of the settled design and of the maintainer's conditions have an owner (a ticket and an acceptance line that can fail) and a witness that can fail in this proposal; are its "Measured inputs" true (check them in the files)?  
> **Type 2:** are the grouping into four tickets, the scratch-run boundaries as mechanisms, the witnesses, the dependency and freeze sequencing, the owner-only actions and the review points right?

**Type 1 — CHANGES_REQUIRED.** Several binding checks lack a decisive acceptance line or witness.  
**Type 2 — CHANGES_REQUIRED.** Keep the four tickets and the settled architecture. Fix the bootstrap, scratch refusal witness, and dependency handoffs before registration.

1. **Blocks registration — Gate coverage.** `cut74_proposal.md:49,155–159`. Add LDG-3471 acceptance for the amended gate matrix. Name blocking lint with its existing settings, both Ubuntu debug modes, the current-dependency R-floor leg, Windows `--as-cran`, installed debug comparison on Linux and Windows, and collation on G2/G3/G4. Require the exact G3 manifest and `check_only` set in certification and nightly, and the G11 flags, full visible-library check and unskipped copy case. Use the hosted positive run and deliberately skipped mandatory step to verify the matrix. [Accepted rows 12–20](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md:281>)

2. **Blocks registration — Exact archive wiring.** `cut74_proposal.md:41,47,70,157`. One corrupt download proves one consumer checks its bytes. Add a command and digest trace for each G2/G3/G4/G11 leg, both README install paths, and G6 from the unpacked archive. Require the trace to fail if any consumer falls back to checkout installation or a second build. Keep the candidate checkout for `README.Rmd`, which `.Rbuildignore:2` excludes. [Settled design, correction 3](<<home>/ledgr-wt/release-lead/dev/release/v0.3.0/ws13_design.md:22>)

3. **Blocks registration — Completeness and attempt evidence.** `cut74_proposal.md:51,69,158`. Put the committed expected jobs, legs and mandatory steps, `if: always()`, and successful run **plus** successful G10 in the acceptance line. Require the verdict to fail on an incomplete native jobs read. In the rerun witness, show that G10 checks retained successes in their original attempt and rerun jobs in the new attempt. Require a G10 diagnostic row and completed siblings in the planted failure. [Settled design, corrections 1 and 5](<<home>/ledgr-wt/release-lead/dev/release/v0.3.0/ws13_design.md:20>)

4. **Blocks registration — Procedural retry.** `cut74_proposal.md:44,70,157,189–192`. Give LDG-3474 an acceptance line for the coordinator's record before the rerun, with run, job, class, original evidence and time. Limit eligibility to runner loss, network or mirror failure, and accepted native-abort signatures, including the coverage exception through rehearsal. Keep both attempts on the same candidate, evidence input and G0 artifact. Add checklist refusals for product or test failures, ambiguity without maintainer disposition, a second failure, and missing original G0 bytes. A passing rerun cannot establish first-failure eligibility. [Second amendment set, item 6](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md:121>)

5. **Blocks registration — Terminal transport and checker verdict.** `cut74_proposal.md:42,53,73,169–170`. Specify the two complete clone directories, both commands and captured streams and exits, and `manifest.csv` under `dev/release_evidence/terminal/` in fixtures, verification and playbook. Require an empty `check_terminal()` error vector. The function returns mismatches as data. Add refusals for shared clone paths, changed pin or transition blobs, a bad exit or missing marker, and a missing G10 binding passed to publication. Use screened paths and logs before hashing and pushing. [Terminal checker](<<home>/ledgr-wt/int-v030/dev/bench/v0_2_2_long_window_regression/check_terminal_record.R:19>) · [Section 2.3](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md:337>)

6. **Blocks registration — Registered records.** `cut74_proposal.md:33–34,42,45,53,170`. Give LDG-3472 a named row for H1 revision 3, installed rule 5, rule-4 golden roots, Sharadar, and triggered WSL. For each, name the owning review, trigger, accepted record and existing checker or local proof. Show one current record passing and a missing, stale or corrupted applicable record blocking. Keep private inputs local. Where a hosted checker is missing, name the accepted route for validating the committed record or obtain a maintainer disposition. Record D5 reuse reasons in the owning workstreams. [Section 2.3](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md:396>) · [Synthesis D5](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md:144>)

7. **Blocks registration — Durable Release evidence.** `cut74_proposal.md:51,159,181,192`. Say the coordinator screens and supplies the attachments and the protected publisher attaches them. Rehearse reading back the Markdown record and bundle with Actions logs and artifacts treated as unavailable. Require candidate and artifact identities, job and gate outcomes, environment and commands, exceptions, dispositions, retry history, and evidence hashes or durable references. Identify where the screened terminal pack stays retrievable after closeout. [Settled design, correction 5](<<home>/ledgr-wt/release-lead/dev/release/v0.3.0/ws13_design.md:24>)

8. **Blocks registration — Production preflight and site identity.** `cut74_proposal.md:55,72,76,180`. State the comparisons explicitly. Require the expected `github.workflow_ref` and `github.workflow_sha == candidate SHA`, the same checkout for helpers, and the successful named certification attempt and G10. Require artifact and terminal identities to match the reviewed record. Test changed workflow and helper separately, plus non-fast-forward `main`, an existing tag, mismatched evidence parent, and denied Pages admission on the actual dispatch ref. In the real publisher, refuse an altered site and a dropped dotfile in the Pages package before publication writes. [Settled design, corrections 4 and 5](<<home>/ledgr-wt/release-lead/dev/release/v0.3.0/ws13_design.md:23>)

9. **Blocks registration — Scratch ref mechanism.** `cut74_proposal.md:47,71,74,80`. Name the exact production and scratch ref pairing. Push evidence first, resolve it once, and refuse a missing or mispaired input. Verify the selected SHA and the zero, one, zero workflow counts for evidence push, cert push and duplicate ordinary CI. Exercise `cert/scratch-*` refusal through the real publisher in the separately authorized disposable repository, with the scratch certification run as input. Keep production scratch runs read-only and keep any cancellation replay fixture local to the witness. [Sixth message, section 2](<<home>/ledgr-wt/release-lead/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md:650>)

10. **Blocks registration — Bootstrap side effect.** `cut74_proposal.md:43,90`. A workflow-only push to `main` can trigger today's Pages deployment. Include the reviewed removal of the old Pages trigger in the separately authorized bootstrap and bring that commit into candidate ancestry. Rehearse discovery, the selected-ref publisher, actual Pages admission with protected approval, and absence of an old deployment. [Current pkgdown workflow](<<home>/ledgr-wt/int-v030/.github/workflows/pkgdown.yaml:3>) · [Synthesis D9](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md:235>)

11. **Blocks registration — Ordered publication and recovery.** `cut74_proposal.md:55,76,181`. Keep the stated order and make the rehearsal interrupt after the Release exists and before Pages succeeds. Require the always-run step's retained state to show completed writes and outstanding deployment. Read back the exact refs, Release assets and Pages deployment. Install the released archive in a clean library and run the README example. Require explicit maintainer disposition and recovery using the certified assets, with completed mutations protected from repetition. [Fifth message, section 2.1](<<home>/ledgr-wt/release-lead/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md:418>)

12. **Blocks registration — Owner settings and rehearsal.** `cut74_proposal.md:76,84–91,181`. Name the approved read identity that can see the effective ruleset, including inherited rules and bypasses. Require the maintainer to review G10 and confirm approval before the first job step. Record both clients' confirmation boundary for approval, tag push and Release creation under auto mode and allowlists. Make removed-rule failure, all six ruleset outcomes, before-and-after production inventories, and the listed measurements explicit rehearsal checks. [Synthesis D10–D12 and detecting evidence](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md:256>)

13. **Blocks registration — Documents and census.** `cut74_proposal.md:44,57,103,191–192`. Keep the independent inventory and planted Windows debug-comparison omission. Reconcile all affected workflows, playbook prerequisite IDs and stable contract clauses against the amended gate table. Name G7 article freshness, site and agent-context/design-index checks, the standing Sharadar disclosure, Ubuntu/DuckDB and surgery rules, and CRAN-only win-builder and check time on G0 bytes. State that G6 must report percentage and least-covered files and that 80% is advisory. Require the close review to reject missing rows and obsolete force-tag or tag-CI instructions. [Accepted rows 22–29](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md:295>) · [Synthesis section 4](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md:306>)

14. **Blocks registration — Dependencies, freeze and reviews.** `cut74_proposal.md:95–104,138,146,154,188`. Make LDG-3471 own the shared workflow wiring and LDG-3472 own G9's checks. Allow playbook and checklist drafting in parallel, with census and close after integration. Put Cut 73's qualified close, LDG-3463's separate acceptance, lint, WS12, frozen WS3/WS9 records, the integrated export scan and the second-machine handoff in the candidate readiness checklist. A failed handoff returns to its owner before certification. Preserve the maintainer's open freeze decision and require fresh candidate-bound proof after any later SHA change. [Accepted procedure](<<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md:458>) · [Tenth message](<<home>/ledgr-wt/release-lead/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md:1208>)

15. **Advisory — Measured-input citations.** `cut74_proposal.md:23,27,126`. Cite both installed amendment sets. Describe the planner's narrow `inst/design/` and `docs/` filter and its usable-diff requirement. Update the register pointers to Cut 71 and WS134 at `tickets.yml:12457,14752,30110` and Cut 73 and WS137 at `:12576,14819,30295`. [Current planner](<<home>/ledgr-wt/int-v030/.github/workflows/R-CMD-check.yaml:68>)

The scope exclusions at `cut74_proposal.md:61` match the settled design. The scratch and disposable witnesses can stay in the cut record with plain workflow steps and native facilities.

I read `ws13_design.md`, the specified maintainer messages, `ws13_third_review.md`, both accepted certification RFCs, `cut73_proposal.md`, the workflows, release tools, floor and terminal sources, registered-record checkers, playbook, contracts and register. The existing CI, README, floor, coverage, Pages and terminal descriptions check out by inspection, subject to the corrections above. I found no standalone hosted checker for H1 revision 3, rule 4 or WSL in the searched sources.

Unverified by this read-only review are hosted trigger and attempt behavior, artifact retention, live protections and client approvals, private records, and rehearsal results. I ran no package tooling or tests and made no changes.
---

<!-- Focused confirmation of revision 2. Fresh Codex session, read-only, 2026-12-30. Verbatim. Two points remained; the proposal's closing section disposes of them. -->

# Cut 74: focused confirmation of the amendments

1. **Partly resolved — Gate coverage.** The amended matrix and skipped-step refusal are explicit. The nightly G3 witness still needs an authorized default-branch run.
2. **Resolved — Exact archive wiring.** Each consumer has a command and digest trace, including both README paths and G6. Checkout installs and second builds fail review.
3. **Resolved — Completeness.** G10 requires complete, attempt-aware reads, rejects missing mandatory results, and preserves diagnostics and completed siblings in the planted failure.
4. **Resolved — Retry.** The checklist records eligibility before the single native rerun, binds both attempts to the original inputs, and refuses the specified ineligible cases.
5. **Resolved — Terminal evidence.** The two clone packs, command captures, manifest, empty checker error vector, and G10 and publisher refusals are explicit.
6. **Resolved — Registered records.** All five routes have owners, triggers, accepted proof, passing and refusal witnesses, and D5 dispositions.
7. **Resolved — Durable evidence.** The coordinator screens the attachments, the protected publisher attaches them, and rehearsal reads them back with Actions evidence treated as unavailable.
8. **Resolved — Publisher preflight.** The provenance, repository-state and identity comparisons are explicit, with separate changed-workflow and changed-helper refusals and a dropped-dotfile witness.
9. **Resolved — Scratch refs.** Exact pairing, evidence-first ordering, trigger counts and the real publisher’s scratch refusal are covered.
10. **Resolved — Bootstrap.** The reviewed bootstrap removes the old Pages trigger, enters candidate ancestry, and is exercised for discovery, approval and dispatch-ref admission.
11. **Resolved — Publication recovery.** Rehearsal interrupts between Release creation and Pages success, records outstanding work, and proves recovery with the certified assets and an installed smoke check.
12. **Partly resolved — Owner settings.** Approval, both client boundaries, all six ruleset outcomes, inventories and measurements are covered. The proposal still defers naming and binding the approved identity the publisher will use for the effective-ruleset read.
13. **Resolved — Documents and census.** The independent inventory, planted Windows omission, retained obligations and close refusals are explicit.
14. **Partly resolved — Dependencies and freeze.** Ownership, readiness, handoff and fresh proof after a SHA change are covered. The pre-certification close still needs a feasible place in the sequence for the nightly G3 witness.
15. **Resolved — Measured inputs.** Both amendment sets, the planner’s usable-diff predicate and the corrected register pointers check out.

**Findings not adopted as written.** Revision 2 lists none. There are no rejection reasons or substitutes to assess.

**(2) Machinery and size.** The proposal adds no excluded machinery. Its estimates match the design at 120–170 certification workflow lines, 90–120 publication workflow lines, and about 100 terminal-script lines.

**(3) New issue.** Revision 2 makes a nightly G3 observation part of `scratch-gates` and LDG-3471 acceptance. The schedule runs on the default branch, and the proposed sequence establishes no default-branch G3 lane before close. Name the authorized default-branch target for that witness and place it before close.

**Type 1 — CHANGES_REQUIRED.**  
**Type 2 — CHANGES_REQUIRED.**
---

<!-- Second focused confirmation, of the proposal's closing amendments. Fresh Codex session, read-only, 2026-12-30. Verbatim. Type 1 PASS, Type 2 PASS. -->

**Nightly G3 — findings 1 and 14 resolved.** D4 requires G3 on each candidate and on the production nightly schedule. The disposable default-branch dispatch exercises the same floor job before cut close. The first clock-triggered production run verifies the schedule during release closeout. A missing or failing G3 goes to the maintainer. `<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md:141`

**Effective ruleset — finding 12 resolved.** The amendment names the publication workflow token and requires a complete read, including inherited rules and bypass actors, that matches the recorded configuration before any write. An incomplete read blocks publication. The owner may later authorize a read-only credential for that check. D11 and §5 item 5 still require the six-outcome record at setup and after any ruleset change. `<home>/ledgr-wt/int-v030/inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md:332`

**Type 1 — PASS. Type 2 — PASS.**