Verdict: **PASS**

Mode: **Type 1 focused close re-review 1 of workstream 48, Cut 28**. Independent fresh session; I wrote none of the reviewed changes. Reviewed detached `bc7d4adda3b85ff78549b8c58644db0554ceb3db` on 2026-11-28, against `d962d101`.

| Finding | Status | Result |
| --- | --- | --- |
| C1 | Resolved | The filter is the review's exact patch; all four source controls pass under the startup locale warnings, and their CSV is byte-identical to the committed evidence. |
| C2 | Resolved | R086 has both requested replacements, preserves the fixture representation, terminal assertions, witness and LDG-3288 gate, and reproduces in the final inventory. |
| C3 | Resolved | R214 is a named LDG-3291 gate after LDG-3288, with a concrete general-kernel sign mutation and arithmetic detector; both READMEs count it among the gates, and the regenerated artifacts match. |

New findings D1 onward: **none**. No design concern requires NEEDS_TYPE_2.

I read `inst/design/ledgr_v0_2_3_spec_packet/ws48_close_review_round1.md` first, then inspected the correction diff. The accepted inputs withstand an independent check: R086's actual strategy buys AAA and BBB on its first pulse and holds thereafter, while the lean loop calls the planner only for nonempty actionable work. Its exact one-call predicate agrees with accepted seam seed v3 Section 7.2 R086. R214 protects the independent arithmetic claim LCL-0016, whose detecting block is LTB-0019; its expected values come from that unchanged block, not from the mutant. The relevant contract groups remain `contracts.md#contract-execution-cost-model` and `contracts.md#contract-execution-fold-carrier`.

C1's only executable change is the requested filter plus its explanatory comment. I ran placement controls first to construct the model tree. All 22 placement records pass. Then all four source records pass, including the unchanged expected refusal differences and the 55-problem model. Both CSVs match their committed counterparts byte for byte. Locale startup warnings occurred in these runs, exercising the environment that exposed C1.

C2 changes only R086 in the reconciliation and its generated inventory: the operative text now requires exactly one resolve in total, preceding the first pulse's two P4 fill records, with no resolve on later holds. It explicitly gives accepted seed v3 priority and requires the per-candidate-row witness to make two calls and fail the one-call predicate. The zero-cost package resolver, S1/S2 observations, two terminal rows in one block, event_seq 1:2, witness and named gate remain. The row evidence records the correction.

C3 preserves the positive remap result as preparatory evidence and explicitly says that no negative demonstration has been run. `new/build_new.R` and `new/new_rows.csv` define the gate and witness; `new_rows_blocks.csv` retains the witness and preparatory status; `inventory.csv` retains the operative gate, joined to that block record by R214. The gate requires the full remapped LTB-0019 on the final merged kernel with debug off and on, preserving opening, reversal, deep-book, fractional, realized-PnL and cost-basis assertions. The main README now counts 30 gates; the new-row README counts the other 29 plus R214.

The named mutation changes the general kernel's consumption expression at today's `dev/lean_core/fifo.R:351` from `* -s` to `* s`. The name map moves `lean_lot_general` to `ledgr_lot_general`. I independently exercised the unchanged deep-book inputs and PnL predicate from LTB-0019 against today's lean body, using validators from the installed pin. The general kernel serves 511 of the 512 closes with debug off; the final single-lot close uses the simple path. With debug on, the general kernel also runs for that final close as the comparator. Thus the mutation reaches the claimed arithmetic in both modes.

| Small deep-book probe | General close calls | Mutation hits | Result |
| --- | ---: | ---: | --- |
| Baseline, debug off | 511 | 0 | PnL 329472; existing predicate passes. |
| Mutant, debug off | 511 | 511 | PnL -328696; existing predicate fails. |
| Baseline, debug on | 512 | 0 | PnL 329472; existing predicate passes. |
| Mutant, debug on | 512 | 512 | The simple/general comparator refuses on the final close, before the terminal PnL assertion. |

This probe establishes reach and a nonvacuous arithmetic detector on today's lean body. It does not discharge the final installed-kernel gate or claim a run of the complete remapped LTB-0019. The correction appropriately leaves that work to LDG-3291 after LDG-3288.

I copied ldg3286 and its sibling ldg3280/census/inventory.csv into the output directory, ran build_new.R and then supplement.R there, and compared raw bytes without normalizing encoding or line endings:

| Artifact | Bytes | Byte-identical |
| --- | ---: | --- |
| ldg3285/source_controls.csv | 1163 | Yes |
| ldg3285/placement_controls.csv | 9272 | Yes |
| ldg3286/new/new_rows.csv | 41751 | Yes |
| ldg3286/new/census_dispositions.csv | 86639 | Yes |
| ldg3286/inventory.csv | 264480 | Yes |
| ldg3286/new_rows_blocks.csv | 12714 | Yes |

The nine changed files contain only C1, R086, R214, their two README summaries, and the preserved original close review. The census dispositions reproduce unchanged. `git diff --check` passes; the package-scope diff is empty. No fixture, oracle, tolerance, product implementation or ticket sequencing changed. The maintainer acceptance already identified by the close review remains a separate prerequisite; this PASS does not record that acceptance.

Commands run for Git verification:

```powershell
git -C C:/Users/maxth/ledgr-wt/ws48-close status --short
git -C C:/Users/maxth/ledgr-wt/ws48-close rev-parse HEAD
git -C C:/Users/maxth/ledgr-wt/ws48-close diff d962d101 bc7d4add
git -C C:/Users/maxth/ledgr-wt/ws48-close diff --stat d962d101 bc7d4add
git -C C:/Users/maxth/ledgr-wt/ws48-close diff --numstat d962d101 bc7d4add
git -C C:/Users/maxth/ledgr-wt/ws48-close diff --check d962d101 bc7d4add
git -C C:/Users/maxth/ledgr-wt/ws48-close diff --name-only d962d101 bc7d4add -- R tests src vignettes DESCRIPTION NAMESPACE
```

I also ran path-filtered versions of that diff for the checker, generator, READMEs and CSVs. Read-only inspection used absolute-path Get-Content/Select-Object, rg/rg --files, Import-Csv/Where-Object/Format-List and Get-ChildItem. This included the original review, seed R086, original test blocks, fifo dispatcher/simple/general code, loop planner admission, name map, LCL-0016, LDG-3286/3291 acceptance and the relevant contract and review-process text. One initial claims search omitted the ID's quotes and was corrected; an initial name-map lookup omitted its list/ directory and was corrected. Git required no ownership override; status warned about the inaccessible user ignore file.

Copy commands:

```powershell
New-Item -ItemType Directory -Path 'C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/copy/ldg3280/census' -Force
Copy-Item -LiteralPath 'C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/evidence/ldg3286' -Destination 'C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/copy/ldg3286' -Recurse
Copy-Item -LiteralPath 'C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/evidence/ldg3280/census/inventory.csv' -Destination 'C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/copy/ldg3280/census/inventory.csv'
```

R commands, each using one literal script:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/switch_list/placement_sites_controls.R' --repo=C:/Users/maxth/ledgr-wt/ws48-close --scratch=C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/placement_scratch --out=C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/placement_controls.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close/dev/lean_core/parity/switch_list/switch_check_source_controls.R' --repo=C:/Users/maxth/ledgr-wt/ws48-close --model-tree=C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/placement_scratch/model_tree --scratch=C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/source_scratch --out=C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/source_controls.csv
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/copy/ldg3286/new/build_new.R' C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/copy/ldg3286
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/copy/ldg3286/supplement.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/audit.R'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/ws48-close-out/rereview1/witness_probe.R'
```

Retained comparison and probe records are `reproduction.csv` and `witness_probe.csv`, with their scripts beside this report. All six R commands exited zero. No timing, full gate, full suite, package check or source-tree pkgload ran. No E:, research tree or vendor data was accessed. All writes stayed under rereview1; the tracked worktree remains clean and no commit was made.
