# Cut 30: Type 2 cut review

Verdict: **CHANGES_REQUIRED**.

Reviewed read-only at `ca3f34b601a433169c1bed063f6626e343ad115a`, independently of the cut's author. No tests, installations, fault runs or benchmarks were run. The findings below concern the operative brief, not a reopening of the accepted rebuild, release order or Section 8 decisions. Paths and lines refer to that commit.

1. **Decision 1 authorizes turning a discovered product failure into a green rebuild.**

   Evidence: `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:5618` automatically skips a new contract test when it exposes a product defect. `AGENTS.md:26` instead says to fix the product or stop and report. The accepted synthesis, `inst/design/rfc/rfc_test_suite_plain_v0_2_x_synthesis.md:62`, routes a missing necessary dependency boundary; it does not authorize skipping arbitrary contract violations. Its lines 68-71 specify legitimate workload/dependency skips. A named future route is not an accepted exception to current behavior.

   Failure allowed: the rebuild can delete the old suite and close green with a newly discovered contract violation untested, without the maintainer ever deciding whether that particular omission is acceptable. The product freeze is a reason to report and obtain a disposition, not an automatic waiver.

   Replace Cut 30 decision (1) with:

   > (1) The product is frozen: no change under R/, src/, vignettes/, DESCRIPTION or NAMESPACE. A test that exposes a product defect retains its contracted expectation. Stop the affected ticket and report the smallest reproducer and the proposed route to the maintainer immediately; independent work may continue. Do not add a skip, change the expectation or mark the ticket complete to obtain a green rebuild. A missing necessary dependency boundary is also reported and routed under synthesis Section 2. Any deferral requires the maintainer's explicit disposition of that particular case, recorded in its ticket evidence with the receiving owner and what remains unverified; a route alone does not authorize acceptance. Product repairs remain outside this cut.

2. **The bundle partition omits a Verification group and narrows Documentation to text pins. Its group counts are also wrong.**

   Evidence: `tickets.yml:11103` assigns Documentation only its required text pins and Verification only terminal cases and runtime store/version/fingerprint/worker refusals. `inst/design/contracts.md:3600` has `contract-verification-diagnostic-inputs`: incomplete/failed candidates must be refused as diagnostic inputs, and a mixed sweep's diagnostics must equal its completed-only counterpart. Neither this scope nor another ticket assigns that group. `contracts.md:3495` explicitly requires the authored context table to be compared in both directions with actual callbacks; lines 3508-3535 also require executed examples. Those are not merely text pins. The relevant existing sources include `tests/testthat/test-result-validation-diagnostics.R`, `test-result-fills-and-sweep-restoration.R` and `test-promotion-selection-status.R`; the last two already contain incomplete-candidate refusals.

   Independently enumerating the headings gives 9 Availability groups, 9 Persistence groups and 10 Result groups, rather than the 10/10/11 at `tickets.yml:11063`, `:11103` and `:11089`. There are still 82 groups overall. Calling the missing groups gaps at LDG-3310 is later than assigning their authoring work, and a header/read count is not a substitute.

   Failure allowed: all seven bundles can satisfy their stated scopes while nobody rebuilds the mixed-sweep diagnostic admission/equality tests or the required documentation/runtime comparison. Incorrect cardinalities also make the scope impossible to reconcile literally.

   Replace LDG-3306's scope with:

   > Codex bundle. Availability Contract: all nine rule groups.

   Replace LDG-3308's scope with:

   > Codex bundle. Result Contract: all ten rule groups. Public Naming Contract: all three groups, tested through exported names and their behaviour, not by parsing source. Verification Contract: Diagnostic Input Gates (contract-verification-diagnostic-inputs), including incomplete/failed-candidate refusal and equality of mixed-sweep diagnostics to the completed-only sweep. Mine the relevant result and promotion tests, including test-result-validation-diagnostics.R, test-result-fills-and-sweep-restoration.R and test-promotion-selection-status.R; this ticket owns the Verification diagnostic-input group.

   Replace LDG-3309's scope with:

   > Codex bundle. Persistence Contract: all nine groups. Documentation Contract: all five groups; retain the explicitly required documentation/runtime checks, including the authored context table against real bar-native and declared-session callbacks, and required executed examples. Keep only the text pins the contract requires, including contract-documentation-terminal-disclosure. Verification Contract: Release Gates, Terminal And Snapshot Gates, and Store And Codebase Gates. Release-gate obligations are discharged through the CI/check/coverage evidence and LDG-3311 wording, not new test-governance tests. Retain the eight terminal cases and runtime store, version, fingerprint and staged-worker refusals; no source census. Diagnostic Input Gates belongs to LDG-3308. Mine cross-topic archived files and helpers where needed; old filenames do not define the contract partition.

   Append to LDG-3303's scope:

   > This ticket owns completion of the fold-accounting topic begun by the pilot; extend that file for the remaining clauses, without a second accounting file or repeated pilot cases.

3. **Mining acceptance does not finish the heavy-block triage or preserve useful cases on the synthesis's terms.**

   Evidence: `tickets.yml:5597` merely mentions the 66 heavy blocks. Decision (5), `:5644`, and the final triage item at `:11128` require completion only for the seven named defects and 116 ticket-sourced entries. The repeated bundle acceptance at `:11019` permits any mined entry to be rejected with a reason. The synthesis at lines 98-101 explicitly makes the heavy blocks ordinary tests or reasoned rejections; lines 143-157 require contracts first, short prose lists, public documentation where necessary, and keeping useful behavior unless explicitly changed by the maintainer.

   Failure allowed: an author can mine only the former ordinary files, never consider the 66 heavy blocks, or reject a useful interaction merely because it is inconvenient to rebuild. Conversely, copying every old assertion into a prose checklist can recreate the registry while technically using bullets. The general authority citation does not make these omissions visible in the ticket acceptance.

   Replace decision (5) with:

   > (5) Mining follows synthesis Section 5. Read the contract first, then relevant archived tests/helpers and tickets, including heavy_protocol blocks and cross-topic sources; consult public documentation/examples where the contract omits a default or shape. Before writing, put a short selection of consequential behaviours in the topic's ticket evidence as prose bullets, each naming its input, expected behaviour, source path or ticket and why it matters. Coalesce repeated sources of the same behaviour. Do not inventory assertions, copy bodies, create a separate list file or table, synchronize an index, or introduce identifiers or a record format. Each of the seven named regressions and 116 ticket-sourced entries is kept or rejected with a reason in its topic's mined list. Each of the 66 archived heavy_protocol blocks is considered by its topic and its consequential behaviour becomes ordinary tests or is rejected with a reason in that evidence; repeated behaviours need no repeated bullet. Keep useful behaviours unless explicitly changed by the maintainer. Inability to test a useful behaviour is a reported gap, not by itself a rejection reason.

   Replace LDG-3310's final acceptance item with:

   > The topic evidence finishes the seven named-regression and 116 ticket-sourced-entry triage and accounts for the behaviours of all 66 archived heavy_protocol blocks under decision 5. No useful behaviour is silently dropped, no rejection relies only on inconvenience, and no separate registry or assertion inventory was created.

4. **Workstream 53 must pass a debug workload that is not authored until later workstreams.**

   Evidence: `tickets.yml:10983` requires LDG-3301's script to run the moved pin-fixture scenarios and pass on Linux and Windows; `:6199` makes that a WS53 close condition. But `:5637` moves fixtures only when their topic needs them, the pilot begins at LDG-3302, and the other topics begin only after the maintainer continues. The pilot itself adds its refusals at `:10999`.

   Failure allowed: either the author writes the other topics' economic workloads before the pilot has been read, or WS53 declares a passing comparison over an empty/placeholder workload. The latter can even demonstrate a seeded input difference without validating the required economic comparison. There is also no ticket hand-off requiring later bundles to extend the comparison as they add pin scenarios.

   Make these exact sequencing changes:

   - Change LDG-3301's title to `CI replacement`, its scope to `Synthesis Section 4: the workflow runs the whole suite, a minimal-dependency job and report-only coverage. LDG-3302 owns the debug comparison once its first real workloads exist.`, and delete its current debug-comparison acceptance item.
   - In Cut 30's sequencing replace `LDG-3301 (CI and the debug comparison)` with `LDG-3301 (CI replacement)` and `LDG-3302 (the pilot)` with `LDG-3302 (the pilot and the first debug comparison)`.
   - In WS53's review reason delete `; the debug comparison compares outputs across two fresh processes, fails on a seeded difference and passes on Linux and Windows`.

   Replace LDG-3302's `The pilot's refusal cases join the debug comparison's workload.` item with:

   > tools/debug-comparison.R starts separate installed-package processes with LEDGR_INTERNAL_DEBUG=0 and 1 before load and verifies both observed modes. It directly compares the pilot's deterministic pin-run economic outputs and production refusal classes/messages; any difference exits non-zero. It compares fills, ledger, equity and final positions where the scenario supplies them. Run it as one CI step on Linux and Windows. Demonstrate once that a seeded difference in an economic output or production refusal fails the comparison, record the result, then remove the demonstration. Empty workloads or two independently green runs are not evidence of parity.

   Add to LDG-3303's inherited bundle acceptance list:

   > When a bundle adds a pin-fixture run, add that run to tools/debug-comparison.R using fresh setup under the same test rules; do not source archived tests or transfer a reference engine. The final comparison includes the pin-fixture runs and the pilot's production refusals. The LDG-3311 close reruns that completed workload on Linux and Windows; the pilot's earlier result does not discharge later additions.

5. **The extractor is broken by its move, and refusal capture still loads a helper that will be deleted. Both retain non-temporary output defaults.**

   Evidence: `tickets.yml:10961` specifies moves but no functional adaptation. `tools/extract-pin-reference.R:21` derives the repository root as the script's grandparent; at `dev/pin_reference/extract-pin-reference.R` that becomes `dev/`. Its lines 88 and 94 still find selections under `tools/pin-reference/`; line 99 defaults to writing directly into `tests/testthat/fixtures`. `dev/test_cut/pin_refusals/capture.R:34` sources `tests/testthat/helper-shared-fixtures.R`; line 54 writes a digest beside the tracked case source. That helper leaves with the archive. Synthesis lines 103-104 require on-demand extraction/capture with temporary output and human review.

   Failure allowed: the move passes, provenance commands are changed to the new filename, and both retained provenance tools cease to work or overwrite tracked expectations/digests directly. Routing generic stale references to governance does not repair these live tools, which the rebuild explicitly retains.

   Append this acceptance item to LDG-3300, allowing a separate adaptation commit after the content-preserving move:

   > Adapt the retained dev/pin_reference extractor to its new repository root and selection paths. Keep dev/test_cut/pin_refusals/capture.R on demand, remove its dependency on tests/testthat/helper-shared-fixtures.R, and keep only the small condition-capture code it needs within dev/. Extraction and capture require an explicit temporary output directory and write all generated records and proposed digests there; neither writes into tests/ or beside tracked case sources. Verify path resolution and the absence of archived/test-helper dependencies without changing expected values or captured case authority. A fixture update is a separate human-reviewed value diff with its authority, never the default consequence of running a tool. Preserve the existing source/case/record digest checks. No archived code is edited, executed or copied to repair these tools.

   In decision (4), replace its provenance-update sentence with:

   > Update only the extraction command's relocated paths and explicit temporary output argument in PROVENANCE.md; preserve the pin commit, exact inputs/seeds, projections, recorded digests and accepted differences. Fixture values are unchanged.

6. **The campaign ticket does not turn its complete-suite requirement into a usable plan with the retained runner. It also confuses mutations with condition runs.**

   Evidence: `tickets.yml:11123` and `:11124` require the complete new suite, but `dev/test_cut/plan_runs.R:30` selects only files found in a prior function trace; lines 58-66 create clean and fault jobs from those subsets. Supplying the old trace cannot select new filenames reliably. `fault_run.R:99` consumes the supplied file list; it does not infer a complete suite. None of `fault_run.R`, `plan_runs.R` or `run_driver.sh` sets `NOT_CRAN=true`, although fresh tests may legitimately use `skip_on_cran()`.

   Independently reading the CSVs gives 118 distinct product mutations and 123 product mutation/debug/bound jobs, plus four control jobs: 127 jobs overall. `dev/test_cut/evidence/ldg3294/faults.csv:2` and `:96`, for example, register `fill_price_ulp` at two different bounds. The five clean conditions in run 2 are d0/b1, d0/b8, d0/b65536, d1/b1 and d1/b65536. The cut calls these 123 distinct faults at `:5599` and `:11124` rather than binding the expanded condition set explicitly.

   Failure allowed: implementation reuses the planner as instructed, runs only traced subsets or an incomplete set of bounds, and reports a nominal campaign on the complete suite; CRAN-skipped workloads can also remain unexercised. A probe of one file at the default bound establishes none of these planning conditions.

   Replace LDG-3310's first two acceptance items with:

   > Plan the campaign against the installed frozen product and the complete current tests/testthat file list, not the old trace or old filenames. Adapt the existing planner's file selection only as needed so every clean condition and every fault/control job selects that complete list; keep the existing runner, clean checker, controls and summary, with no second campaign framework. Set NOT_CRAN=true and the registered LEDGR_INTERNAL_DEBUG value before each process loads the package. Record the actual commands and file selection in campaign evidence. The five clean conditions d0/b1, d0/b8, d0/b65536, d1/b1 and d1/b65536 pass before any mutation job starts. Any retained non-default-bound exclusion must have the same specific semantic reason as the run-2 exclusion, translated to the new file/title and recorded; no default-bound failure is excused and excluded failures earn no detection credit.

   > Execute the registered mutation/debug/bound combinations, preserving every bound in each registration: currently 118 distinct product mutations, 123 product condition jobs, plus four control jobs (127 mutation/control jobs), each in a fresh R process. Reconcile this with the run-2 conditions rather than treating 123 as a distinct-mutation count. A detection requires an installed, exercised mutation and a relevant assertion failure or expected refusal; injection errors, unrelated crashes and unqualified clean failures earn no credit. Inspect error-sensitive/weak-only results for the fault's own symptom as in run 2. Preserve the three detected unrelated controls and the unreached control as controls. Workers load the unmutated build; report their evidence separately. The existing miss-correction, targeted confirmation and genuinely-obsolete retirement requirements still apply to every required product condition job.

   Replace measured input (d)'s opening with:

   > (d) The registered product set has 118 distinct mutations and 123 mutation/debug/publication-bound combinations, plus four control jobs, as recorded by dev/test_cut/evidence/ldg3294/faults.csv and the run-2 outcomes. The run-2 product condition jobs all detected their faults. The alias and six worker-channel controls are not additional product mutations.

   This is a clarification of the existing registered set, not permission to drop five cases or add faults.

7. **LDG-3301 can preserve the existing minor-version CI job while claiming to have tested the DESCRIPTION floor.**

   Evidence: `tickets.yml:10979` says the DESCRIPTION R floor remains in the full tier, without changing its specification. `.github/workflows/R-CMD-check.yaml:96` names `4.6`, whereas `DESCRIPTION:18` specifies `4.6.0`. Synthesis lines 114-115 require the DESCRIPTION floor. The ticket also provisions locale differences only for Linux at `:10982`, while synthesis lines 134-135 require actual ordering differences and paths/locks/cleanup on both platforms. Its acceptance should make those observations explicit rather than trusting a matrix label.

   Failure allowed: CI can remain green on the latest patch of the 4.6 series without exercising 4.6.0, or report a locale comparison that never established a distinct ordering on one platform.

   Append to LDG-3301's first acceptance item:

   > The full-tier floor job requests exactly the minimum R version in DESCRIPTION (currently 4.6.0), rather than the minor-series label 4.6, and the standard job log shows the R version actually used. This does not change event tiering.

   Replace its locale item with:

   > Linux and Windows runs exercise locale ordering, paths, locks and resource cleanup. Provision/select supported locales on each platform and show an actual ordering difference against C while the required identity bytes/roots remain equal. Failure to obtain the differing order in these equipped CI jobs is a failure, not a platform skip. Keep standard logs; the minimal-dependency job adds no copied-library manifest.

8. **The cut adds mandatory bundle fault batches without making debloat review explicit.**

   Evidence: `tickets.yml:11021` requires every one of seven bundles to run all faults formerly detected by its mined files, and `:11124` then requires those faults again on the whole suite. The synthesis requires relevant pilot fault evidence (lines 170-172), one complete campaign and targeted corrections (lines 186-195); it does not require the seven additional bundle campaigns. At the same time `tickets.yml:11002` gives the maintainer continue/adjust/stop without the synthesis's decision criteria at lines 172-175: preserved cases, understandable setup/assertions, duplication, omissions, helper growth, and stopping if another framework or excessive cost is needed. WS55's review reason at `:6213` does not explicitly inspect duplication across bundle boundaries.

   Failure allowed: the cut spends repeated fault-running effort that does not decide acceptance, while seven individually readable bundles can duplicate setup and scenarios, grow helpers, and pass their local reviews. A small pilot is no protection against later copies of the old suite or equivalent machinery. This needs ordinary review at the existing review points, not another size limit or automated audit.

   Delete LDG-3303's inherited mandatory bundle-fault acceptance item at line 11021. Targeted investigations remain available on demand; keep the pilot's relevant-fault evidence and LDG-3310's complete campaign.

   Replace LDG-3302's final acceptance item with:

   > After the independent Type 1 review, the maintainer reads the complete pilot record and decides continue, adjust or stop, recording the decision here. Continue requires preserved useful cases and understandable setup/assertions; the read explicitly considers duplication, omissions, helper growth, elapsed cost and old/new lines including helpers. Adjust is followed by a reread; needing another framework or excessive cost stops expansion for the maintainer's decision. No advance size, time or coverage limit is introduced. Only the recorded continue decision authorizes workstream 55.

   Replace LDG-3303's last acceptance item with:

   > The bundle passes with debug off and on. Before merge, its cross-review reads the new code against the contract, mined behaviours and accepted pilot, checks for copied archived bodies and unnecessary repeated setup/scenarios, and checks helpers for a reference engine, cache/invalidation scheme, custom record format, general observer or renamed control plane. Resolve consequential duplication and all findings before merge. The WS55 close review checks these same issues across the merged bundle boundaries using the existing files, helpers and line records; it adds no inventory, checker, framework or numerical gate.

9. **Several measured-input descriptions are not measurements of this checkout.**

   Evidence: `tickets.yml:5575` reports 23 helpers under tests/testthat and `:5578` reports 1.6 MB of fixtures. There are 22 top-level helper-*.R files; the other non-test R file is `fixtures/test_bars.R`, not another top-level helper. This checkout has 213 fixture files, 1,166,797 bytes total and 1,165,061 bytes excluding R. These are working-tree byte counts, affected by line endings; the historical close's non-R count is separately recorded as 1,164,929 in `dev/test_cut/evidence/ldg3299/counts_close.csv:11`. `tickets.yml:5612` calls the probe 25 lines; `dev/test_cut/rebuild_probe/test-probe.R` has 38 physical lines. The scope-group and campaign cardinality corrections are specified in findings 2 and 6.

   Failure allowed: the pilot and close compare new work against a misleading baseline, or use the probe's claimed size as evidence it did not provide. The probe proves plain-directory runner compatibility for one default-bound case; it is not a full-suite or debug-comparison feasibility measurement.

   Replace measured input (a) from `(a) The old suite:` through `tools/pin-reference/.`, immediately before `The machinery that leaves with the old suite:`, with:

   > (a) The old suite has 84 top-level test files and 22 top-level helper files under tests/testthat, plus fixtures/test_bars.R. Cut 29's recorded close has 72,365 maintained lines against 66,290 under R/, 20,544 executed expectations and a complete-suite local time of 1,391.68 s (dev/test_cut/evidence/ldg3299/README.md). Independently recounted here: tests/**/*.R has 60,717 physical lines and R/*.R has 66,290. The fixture tree has 213 files and 1,166,797 working-tree bytes (1,165,061 excluding R); the historical close records 1,164,929 non-R fixture bytes. Use one stated line-ending/byte-count convention for old/new comparison. Pin fixture folders carry provenance notes identifying the extraction tool and selections.

   Keep the subsequent machinery list, subject to finding 5's retained-tool repairs. Replace `One plain 25-line test file with no helpers` in measured input (e) with `One plain 38-physical-line test file with no helpers`. Append:

   > This probe measures only plain-directory runner compatibility at debug 0 and the default publication bound. It supplies no forecast for suite size/runtime and no evidence for the other registered conditions, minimal-dependency CI or the cross-process debug comparison.

Checked and found correct:

- The accepted synthesis/final-review amendments, macro revision 21 and required rebuild -> product cleanup -> governance order agree. The explicit maintainer continue dependency prevents WS55 starting merely because the pilot tests pass.
- The 84 test files, 82 rule-group anchors in 13 sections, seven defect declarations, 66 heavy blocks, five named review-only detections, and the probe's clean/detected/missed outcomes are supported by the checkout. The seed's 633/62/116 source split is reproducible by classifying contracts.md sources first, then remaining rfc/synthesis/decision/_design.md sources, then the remainder; these are triage inputs, not coverage counts.
- `git diff 063cc915 ca3f34b6 -- R/ src/ DESCRIPTION NAMESPACE` is empty. The archive/tool list covers the current test control plane, claims/index, profiles/gates, probe helpers and suite-only tools; `.Rbuildignore` excludes dev/. The minimal-dependency and report-only coverage requirements and the prohibition on waving through a campaign miss are otherwise present.

Only this report was written outside the checkout. No repository files were changed.
