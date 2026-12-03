Verdict: CHANGES_REQUIRED
Mode: Type 1 focused close re-review, workstream 50 (Cut 29), re-review 1.
Reviewed: 2e54778b..73be706d; checkout HEAD 73be706d34854f8bb66711654c89de91d10e2524.

The corrected run-1 results reconcile. Remaining blockers concern the driver/tool hand-off and one recorded count. The accepted disposition table, decisions 1 to 9 and the maintainer's no-supplemental-run decision remain settled. A further correction round belongs to the maintainer.

Paths below are relative to C:/Users/maxth/ledgr-wt/cut29-review. Bare tool-script names mean `dev/test_cut/`; `evidence/` means `dev/test_cut/evidence/`; README.md means evidence/ldg3294/README.md. Packet documents and `tickets.yml` are under `inst/design/ledgr_v0_2_3_spec_packet/`. Test filenames mean `tests/testthat/`.

Finding 1's settled disposition is recorded in LDG-3294's evidence at tickets.yml:10628: "No supplemental run", with the omitted debug-on conditions, item-6 records, control bound/detector and 34 fold_core rows in 19 files, their stated reasons, and the run-2 obligation. selection_gap.csv reproduces those 34 frozen rows. I have not reconsidered that decision.

**Findings 2 to 12**

| Round-1 finding | Result and place |
| --- | --- |
| 2 | **Not resolved.** fault_run.R:73 now installs non-default bounds for clean runs. README.md:155 correctly says the original references "did not install their requested bound and do not yet qualify those conditions". The three bounded reference metadata rows record `installed = ledgr_fold_envelope_plain`. However, neither named driver implements clean-before-mutation; see R1. The new gate also has the exclusion defect R4. |
| 3 | **Not fully resolved; the remaining limitation is disclosed.** fault_run.R:82-83 resets setup reach only at file start and preserves `self$setup_reach || reached()` across blocks; the second-block negative case passes. summary.R:36-42 rebuilds earlier setup flags. README.md:222-228 now says "observed-hit counts, not a complete entry partition" and explicitly identifies test-rng-isolation.R:869. trace.R and that inventory row still do not observe its within-block envelope calls; the envelope supplement requested in round 1 is not recorded. The interim qualification is accurate, however: 275/267 are only observed-hit counts. This disclosed gap adds no blocking false claim under the focused brief. |
| 4 | **Not resolved.** summary.R:65,78 excludes aborted/incomplete fault measurements from detector credit; the supplied aborted-run, missing-block and bad-clean-status cases pass. combine.R:15-16 requires supplemental metadata. But required raw portions and clean censuses are still not validated; R2 demonstrates incomplete measurements receiving credit. |
| 5 | **Not resolved in claims_disposition.R.** dispose.R:104-117 now refuses lost detector sets, unresolved merges and undecided rows before writing; its supplied deletion, dangling-target and cycle cases pass. claims_disposition.R:15-16 refuses missing detectors and unresolved merges, but does not reject undecided decisions; see R3. The accepted real tables themselves reproduce and pass the structural checks. |
| 6 | **Resolved under the settled selection disposition.** inventory.R:81-94 uses every top-level scope definition; :113-121 closes helper dependencies transitively. inventory_census_corrected.csv names both `other` to `fold_core` changes and 26 additional direct-name corrections. helpers_corrected.csv and the 544-block/39,004-line census reproduce exactly. Both newly classified core blocks are in selected files. The 34 frozen selection omissions are explicitly recorded and dispositioned, rather than claimed executed. |
| 7 | **Not fully resolved: the maintained-source correction is correct, but the new tool-size number is stale.** inventory.R:130-133 adds both named checkers; counts_corrected.csv records 618 runner lines and 98,037 maintained-source lines, which reproduce. Frozen counts remain historical. Round 1's 1,355-line historical tool measurement remains recorded in that review. The new current-tool total needs R5. |
| 8 | **Resolved.** README.md:244-247 says "its violation list has length zero" and "its phase-ownership detection remains unqualified". The processed-count faults remain separately qualified. run1_corrected/fault_outcomes.csv marks hold_in_loop missed with zero detections. suite_disposition_29.md:243-258 retains its rebuild placement and explicitly preserves the accepted D2 keep pending a maintainer change. |
| 9 | **Resolved.** claims_disposition.R:22, evidence/ldg3295/claims_disposition.csv:17 and suite_disposition_29.md:231-234 all name "test-strategy-authoring-ws16.R:93 [LTB-0530], via the assertions transferred from test-strategy-context-entrances.R:109 [LTB-0085]". The latter retains the assertion-level preservation obligation. |
| 10 | **Resolved.** suite_disposition_29.md:206-230 appends all thirteen required mappings under "Recorded detecting case(s)" and "Source", preserving the historical review. They match round 1's exact case/source mappings; the text explicitly retains extraction, digest and transformation-provenance obligations. |
| 11 | **Resolved.** dispose.R:16-23 documents the complete accepted-table recipe, including `--corrected` and the combined detector table. :29-32 checks matching overlay keys/titles and overlays only the three trace columns. Executing that recipe reproduces both accepted disposition CSVs exactly; the claims CSV also reproduces exactly. |
| 12 | **Resolved.** summary.R:119-122 counts distinct block keys across conditions. README.md:173 says "122 product runs; 127 total fault runs"; :177-178 says "23 faults (22 product and one control)" have one unique detector. The first-pass, combined and corrected results remain separately identified. |

**Corrected run 1 and the clean exclusions**

All 4,847 combined failing rows remain, with the same fault/condition, block, message, reach and signal fields. Exactly 27 rows change from detected to unrelated because the corresponding bounded clean block fails. There are no unexplained classification changes. Each corrected per-run detection/wrong-signal/unrelated count and the entire block-by-fault table reconcile with those rows.

The only outcome changes are expand_extra d0/b1, expand_whole d0/b1 and hold_in_loop d0/b8, each detected to missed. Product totals are 80 detected, 34 missed and 3 unreached by distinct fault; 84/35/3 by product run. There are 542 detecting blocks and 25 faults with exactly one distinct detecting block. The accepted disposition retains a structurally surviving detector for every corrected credited product/value fault. This does not claim the later assertion-level retirement proof.

Each bounded clean reference contains 970 distinct blocks. d0/b1 and d1/b1 each fail five; d0/b8 fails two. Reading the excluded tests supports excluding these blocks at those measured conditions:

| Block | Why the bounded clean failure is a test assumption |
| --- | --- |
| test-risk-fold.R:114, "pulse plan resolves same-pulse fills before emitting events" | :174 requires `blocks_written` to equal 1 for two fills. Bound 1 correctly produces two writes; the clean failure is exactly 2 versus 1. |
| test-risk-fold.R:241, LTB-0136 | :287-288 requires one block and one flush for two fills. Bound 1 yields two of each, exactly as recorded. |
| test-risk-fold.R:443, LTB-0280 | :494-495 replaces the literal `bound <- 65536L` with 1. A harness-installed bound of 1 or 8 removes that anchor; the recorded error is "anchor matches 0 time(s)". It precedes this test's product exercise. |
| test-ws4a-carrier.R:2821, V-publication/V-leg | :2853-2860 builds its validator fixture from the first published call and expects two BUY rows. Bound 1 supplies one. Its later shortened-source control (:2895) also becomes an unchanged one-row value, explaining the second recorded assertion failure. |
| test-ws4a-carrier.R:3648, D2 | The ordinary runtime checks at :3664-3668 pass; :3671-3679 fails an injected-corruption self-control. The capture catches run errors (:3519-3522), while ws4a_d2_runtime (:3558-3572) iterates only recorded coverage. Smaller writer buffers can flush the deliberately duplicated rows and refuse before loop_publish reaches record_coverage (R/fold-loop.R:835-847; R/availability-diagnostic-writer.R:161-179). Empty coverage then yields no violations. This is the control's observation-timing assumption, not a clean product-output defect. |

Those explanations justify the recorded lower-bound exclusions. They do not justify excluding the same tests at the default bound; R4 addresses that distinction.

**Remaining and new blocking findings**

R1. The committed drivers do not implement the claimed two-phase execution (remaining finding 2; new dangling interfaces).

Place: run1_driver.sh:5-6, run1b_driver.sh:6-8, plan_runs.R:69, README.md:262-264 and tickets.yml:10629.

The planner now writes jobs_clean.txt and jobs_faults.txt. Both drivers still consume jobs.txt and neither calls check_clean.R. A fresh plan therefore has no driver input; an old jobs.txt still launches clean and mutant jobs together. run1b_driver.sh also omits combine.R's newly required --added argument. The README's claim, "a driver runs the fault jobs only after check_clean.R accepts the clean ones", is false.

Exact correction: update both drivers to run jobs_clean.txt, stop on job/gate failure, invoke check_clean.R successfully, and only then run jobs_faults.txt. Pass selection_added.csv through --added to combine.R and stop if combination or summary fails. Preserve the old run records as historical; align the current reproduction instructions and claims with the working driver.

R2. Missing raw run portions can still become credited detectors (remaining finding 4).

Place: combine.R:15-16,26-27; summary.R:43-47,57-65.

combine.R requires only _meta.csv files and still filters missing raw CSVs out. summary.R derives its expected population from the clean CSV without reconciling its metadata count or selected files. In a two-block synthetic case, removing block B from both the failing run and its clean CSV changes the supplied missing-block negative case into detected, with one credited detector, despite clean metadata still recording two blocks.

A second probe supplies the required supplemental clean/fault metadata but neither supplemental raw CSV. combine.R exits zero, writes status ok and blocks=4, but concatenates only the original two rows. summary.R then exits zero and credits both detectors although the full selection also requires test-u.R, which has no record. Thus "combine.R refuses a missing record" (README.md:272) remains false for raw records. This is a tool defect; it does not establish that the committed measured run lost records.

Exact correction: require both metadata and raw records for every required original/supplemental portion; reconcile row counts, selected-file/block populations and condition identity before combining or attributing. Validate the clean census independently before using it as the expected fault census. An incomplete clean reference must refuse; an incomplete fault portion must yield no detector credit. Add the two probes above to the refusal demonstrations.

R3. An unresolved claim decision can still be published as an accepted disposition (remaining finding 5).

Place: claims_disposition.R:14-17,54-58; README.md:273-274.

The README says both disposition tools refuse "an undecided row". claims_disposition.R checks missing block IDs and bad merges, but any other decision falls through to lost. A synthetic LCL-0009 whose sole detecting block is conflict exits zero and writes its hard-coded re-registration. An unresolved input has thereby become a purportedly settled claim action.

Exact correction: validate table decisions and keys before claim classification or any output. Reject conflict, missing/unknown decisions and unresolved merge destinations; classify only an explicitly valid delete set as lost. Demonstrate conflict refusal in addition to the existing dangling-merge case.

R4. Wildcard exclusions disable default-bound clean protection (new defect).

Place: clean_exclusions.csv:4,6 and check_clean.R:14-15,25-29.

LTB-0280 and D2 have bound `*`. Their reasons concern lowering the default bound, but the gate therefore excuses any failure of either block at b65536 too. A synthetic d0/b65536 clean record with D2 failing an unrelated assertion exits zero: "1 listed clean exclusion(s)" and "CLEAN_OK 1 clean runs". Both default-bound tests currently pass, so this wildcard can hide a later product regression rather than merely account for the measured bound assumptions.

Exact correction: enumerate the justified non-default bound conditions (1 and 8, with the required debug coverage); do not exclude b65536. Demonstrate that the documented bounded failures pass and a default-bound failure of either block refuses.

R5. The new tool-size record does not describe the reviewed commit (new false number under finding 7).

Place: evidence/ldg3294/counts_corrected.csv:16, "dev/test_cut/ lines (one-off tooling, apart)", 1558.

The committed inventory.R counting rule reproduces 1,578 physical lines across 21 top-level files at 73be706d. Independent file counts agree. Every other corrected-count row reproduces. The 1,558 value has no separate earlier measurement identity recorded.

Exact correction: record 1,578 for 73be706d, or explicitly identify 1,558 as an earlier measurement and add the reviewed-commit count. Recompute the current total if the tool corrections change it; preserve the historical frozen suite baseline.

Verification used static source/CSV reconciliation, the supplied negative_cases.R (11/11 pass, including setup reach), small synthetic tool probes, census regeneration from the frozen trace and installed namespace, and accepted-table regeneration. No suite or fault run was rerun, no source tree was loaded as a package, no tracked file was edited, and nothing was committed. All review writes are under C:/Users/maxth/ledgr-wt/cut29-review-out/ws50_rereview1.
