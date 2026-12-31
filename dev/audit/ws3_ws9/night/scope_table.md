# Campaign scope reconciliation

M = campaign_minimum.md. B = night/budget_blocks.csv, P = night/budget_2026-12-31.md, C = night/budget_correction_2026-12-31.md and Amd = night/budget_amendment_references.md, as recorded on origin/audit/ws3-ws9-v0.3.0 (637519b0a). Command counts below describe the current sheet. A booked block or accepted trigger alone does not establish a runnable command.
Decision 3 is in force. The maintainer approved the non-workspace deferrals of the reconciled amendment on 2026-12-31 (thirty-second and thirty-fourth messages, verbatim on the plan branch). Every row below that names decision 3 is deferred by decision, 2026-12-31, and its investigation is kept in Horizon. Preserved by the same decision: representative profiles, existing feasible operation counts, all binding performance and memory gates, economic correctness, worker parity, user-facing timings, and every durability, interruption, recovery, retry and refusal requirement. A deferred item needed for a correctness finding or a substantive qualification requirement returns to the maintainer with the gap and the smallest remedy.

| Item | Where it is | Source line |
| --- | --- | --- |
| A parity P1 | Daytime candidate parity and independent attribution, outside the nights. | M:81,123-126,268-269 |
| A parity P2 | Daytime candidate parity, same approximately 30-process block. | M:81 |
| A parity P3 | Daytime candidate parity, same block. | M:81 |
| A parity P4 | Daytime candidate parity, same block. | M:81 |
| Cut 43 candidate gate | cut43_gate, 3 commands, 10 cells x 8 pairs x 2 arms = 160 slots. | M:82 |
| Cut 43 base A/A screens | Separate completed same-build 160-slot calibration from 2026-12-31, bound via cut43-aa-record and cut43-aa-observations. | M:82, P:24-29,68, C:28 |
| B A/A sweeps | b_aa, 2 commands, 8 pairs on one build with DuckDB 2.0.0. | M:83 |
| B A/A short book | b_aa, same command pair and 8 pairs. | M:83 |
| B A/A shape | b_aa, 8 pairs, approved run_10x7200 cell through aa-shape-cell; 48 slots across the three cells. | M:83, Amd:857-865 |
| B comparison | b_compare, 2 commands, 8 cells x 8 pairs x 2 arms = 128 slots, v0.2.2 vs retained with DuckDB 2.0.0. | M:84 |
| C operation counts on both builds | Daytime C audit, representative operation counts and rule 16. | M:85, B:68 |
| C bytes/book and representative profiles | Daytime C audit, include storage and representative profiling. Exact exclusive phases and exhaustive interruption experiments deferred by decision 3 only. | M:85, P:39-46, B:68 |
| C early/late clocks | short_book_split, 8 commands total, 16 paired 100-book series. | M:85 |
| C fresh store at book 51 | short_book_split, 2 resets/build plus companion check; 20 observations with paired series. | M:85 |
| D G1 10 candidates, 1/2/4 workers | synthetic_grids, 26 commands overall, 5 fresh observations per worker setting. | M:86,123-126 |
| D G1 100 candidates, 1/2/4 workers | synthetic_grids, 5 each. Four-worker group provides the sampler reference range. | M:86,128-134, P:143-154 |
| D G1 1000 candidates, 1/2/4 workers | synthetic_grids, 15 booked commands. All G1 cells total 45. | M:86 |
| D G2 assembly sweep | synthetic_grids, archive and installed-library preflights plus runner/checkers; 8 pairs. | M:86 |
| D G2 assembly walk | synthetic_grids, 8 pairs. G2 totals 32 slots. | M:86 |
| D G4 synthetic profile | synthetic_grids, two one-worker profile processes at 100 candidates plus reference check. | M:86, measurement_decisions.md:111 |
| D G4 private profile | synthetic_grids_remaining, two planned one-worker processes at 10 candidates. Operator input and qualification pending. | M:86, measurement_decisions.md:111, C:51-54 |
| D G4 dedicated phase instrumentation | Decision 3 defers dedicated experiments. Representative public/private profiles stay. | P:39-46, Amd:1008-1013 |
| E G3 10 candidates, 1/2/4 workers | sharadar_grids, five each. | M:87 |
| E G3 five-year 10, four workers | sharadar_grids, five. | M:87 |
| E G3 100, 1/2/4 workers | sharadar_grids, one per setting, labelled single observations. | M:87 |
| E G3 five-year 1000, four workers | sharadar_grids, one. E totals 24 processes. | M:87 |
| F fresh synthetic rolling | walk_forward, 5 combined commands at 100 candidates. | M:88 |
| F private 26-fold study | walk_forward_private, two guarded observations from the qualified 26-fold descriptor. | M:88 |
| F extraction, promotion, repeated promotion | walk_forward, same 5 commands combine all three with rolling. Section 4 prices 5 separate launches, 12 F launches total with private. | M:88 |
| G R1 cold and repeated summary/focused | reads, 75 commands across three public sizes. reads_private adds the five selectors x five on the operator-held largest run per the task 40 owner disposition. Full inventory/price still Q17. | M:89, B:61 |
| G R2 stopped runs | reads, 8 commands. | M:89,143 |
| G R2 no-action decisions | reads, 8 commands. | M:89,143 |
| G R2 completed-run full diagnostics | Five extra synthetic commands removed. Completed real interval belongs to cut43_gate. | M:89,185 |
| G R2 completed-run point | Five extra synthetic commands removed. Completed real interval belongs to cut43_gate. | M:89,185 |
| G R2 completed-run history | Five extra synthetic commands removed. Completed real interval belongs to cut43_gate. | M:89,185 |
| G R2 successive points | Wired in the reads row: five timed commands on the 200x1000 input, restored on 2026-12-31 after the confirmation (they had been removed with the extra diagnostics in the first correction round). The daytime successive SQL command below stays. | M:89,185, measurement_matrix.md:180 |
| G real cold preparation | reads_private, five real lifecycle observations. | M:89,143 |
| G real feature preparation | reads_private, same five. Exact in-run split optional only with sufficient independent preparation evidence. | M:89, P:39-46 |
| G real durable run through results | reads_private, same five. | M:89 |
| G real reopening | reads_private, same five. | M:89 |
| G warm fill-heavy | reads, five commands also capture cold read. With six builds and one inventory, trimmed chain totals 103. | M:89 |
| G original process allocation | 19 timed processes and five daytime count processes. The public command inventory and independent cold price still need retained-build qualification. | M:89, B:61,69 |
| G R1-R7 statement counts | Daytime, five-process original price; 14 moved public commands below. Match Cut 58 with designed Cut 64/70 deltas. | M:89,174,188, B:69 |
| G R1-R7 proofs | Exact proof-cache counter instrumentation deferred by decision 3. Retain integrity and refusal evidence. | P:39-46, B:69, Amd:388 |
| G R1-R7 decoded versus used rows | Exact logical-decode counters deferred by decision 3. Retained SQL rows are distinct evidence. | P:39-46, B:69, Amd:388 |
| G R3 held-out session and folds/scores counts | Daytime plan, use qualified walk-forward .counts.rds with independent answers and retained manifest validation. | B:69, night/codex_report_prep_28.md:38-39 |
| G R5 held-out grid count | Same daytime plan. Current evidence prerequisite remains open. | B:69, night/codex_report_prep_28.md:39 |
| G R4 held-out promotion and by-ID counts | Same daytime plan. Opener excluded from promotion trace. | B:69, night/codex_report_prep_28.md:39 |
| G R6 accumulation | Single list/info commands below are daytime. MISSING scale-series commands for accumulation/replays. Timings conditional under R3-R7 trigger. | M:89,174, measurement_matrix.md:184 |
| G R7 empty/one/large batch counts | MISSING command coverage for the separate batch cases. Timings conditional under R3-R7 trigger. | M:89,174, measurement_matrix.md:185 |
| H V1 calibration | verified_open_calibration, 3 sheet commands, six cells x 12 pairs x 2 arms. Fresh preflight included. | M:90,110-117 |
| H V1 comparison | verified_open_comparison, 3 sheet commands, same 144 slots against be7c1d87 after valid calibration. | M:90,110-117 |
| H V1 tiny bars and tiny facts | Both V1 rows, tiny validity/noise and comparative gates intact. | M:96-106 |
| H V1 real default threads | Both V1 rows, noise and peak gate. | M:98-106 |
| H V1 real one thread | Both V1 rows, positive slowdown referral. | M:99-106 |
| H V1 real four threads | Both V1 rows, report-only. | M:101-106 |
| H V1 800k facts | Both V1 rows, report-only. | M:101-106, P:108-112 |
| H dense cold and four warm cells | Dense cold is outside V1. Cut 43 carries the warm committed run and three-candidate sweep on the same inputs. | M:101-108,185 |
| H V2 first/forced/warm | verified_open_v2, 2 commands, 14 main + 4 controls + 2 untimed traces. H originally 302 observation slots. | M:90, B:46 |
| H V3 create and seal | Daytime stage record during rebuild after Cut 64. | M:90, B:66 |
| H V5 mixed-store allocation counts | Daytime reconciliation of rows/blocks/shared bytes. | M:90, B:67 |
| H V4 direct driver | Conditional deferral, obligation 16 behavior comparison first. No direct-driver investigation authorized. | M:90,175, Amd Q12 |
| H separate 1.10 growth companion, accepted Q6a | Reserve provisionally, 66 launches (4+4+3 sizes x 3 x 2 arms). Rebuild registry, qualify and price before booking. | M:116-117, B:60, P:176-178 |
| I M1 H1 | h1_record PENDING, three processes per arm. Observer controls, registration and approved attempt. | M:91, P:52,128 |
| I M2 H1 | h1_record PENDING, three processes per arm. M1 and M2 total 12 processes. | M:91, P:52,128 |
| J M8 reconstruction | reconstruction_peak, two runs per size, four commands across both sizes. | M:92, P:64-65 |
| J M8 large cold read | reconstruction_peak, two runs per size, four commands across both sizes. | M:92, P:64-65 |
| J second realistic size, accepted Q11 | Both workflows twice on second size are accepted. Eight commands cover both synthetic shapes in rehearsal. Realistic second size and separate 20-minute booking still owed. Workspace-proof waiver only under decision 4. | P:64-68, C:35-39 |
| J M4 startup totals | Removed from the sheet on 2026-12-31 under decision 3 (owner judgement, as the maintainer asked). The row called `grid-phases.R startup`, which runs `grid_observe`, the same function and the same fresh-process observation as the G1 cells (`grid-phases.R` phase_run). G1 already records the 10-candidate cell at two and four workers five times each with worker parity, so the retained grid measurements cover the end-to-end worker evidence. Night 2 is 334 in the sheet, 366 with the two accepted additions. | M:92, thirty-second message decision 3 |
| J M4 isolated launch, replication, dispatch, first/later jobs | Deferred by decision, 2026-12-31; row worker_startup_remaining removed from the sheet. An unmeasured dispatch cost stays unresolved; no conclusion about dispatcher defaults. Materiality triggers and M5 stay. | M:92, P:39-46, Amd:242, thirty-second and thirty-fourth messages |
| J neutrality | sampler_neutrality PENDING, four alternating observations after five unsampled G1 references. | M:92,128-132 |
| J compatibility, accepted Q3 | MISSING sheet row. Separate 16-slot, 12-minute record after neutrality and before sampled grids, waits for slot-bound observer. | P:57,67,150-161, C:35-39 |
| J M3 worker and parent peaks, G1 | Pending qualified sampler with D at 1/2/4 workers. Separate fallback on neutrality or compatibility failure. | M:92,128-134, P:143-154 |
| J M3 worker and parent peaks, G3 | Pending qualified sampler with E at 1/2/4 workers. Same fallback. Original J prices ten observations outside these concurrent peaks. | M:92,128-134, P:143-154 |
| J M3 fallback, accepted Q14 | Conditional reserve, six cells on G1/G3 at 100 and 1/2/4 workers, proposed five each, about 65 minutes. Demonstrate overlap and fit. | M:133-134, P:143-154 |
| J M7 payload bytes and action use | Daytime staged-object census and referral retained. Exact wire/action-access counts deferred by decision 3. Staged bytes are not wire bytes. | M:92, B:70, Amd:296 |
| J eight-worker feasibility | Daytime assessment from 2/4-worker runs with qualified peaks, free memory and effective threads. MISSING completed assessment. Eight-worker execution needs a separate decision and shared-memory research stays deferred. | M:92,177, B:79 |
| K M9 handwritten | schur_fold, 4 commands total, two builds and 32 slots. | M:93 |
| K M9 composed | schur_fold, 10 fresh processes. Total 42 observations. | M:93 |
| L PMwR stored block | Separate benchmark record, four non-gating rows. | M:94, P:179-180 |
| L fresh ledgr on frozen build | Separate benchmark plan. Stored PMwR comparison plus 24 benchmark processes as booked. | M:94, P:179-180 |
| L same-session control | Separate benchmark plan, about 25 minutes, no stored result. | M:94 |
| Worker result parity | D wired in synthetic_grids. E checked by sharadar_grids across all booked matching work. Separate five-year parity remains in Q9. | M:123-126 |
| RNG equivalence | Daytime retained-candidate qualification suite. | M:123-126 |
| Historical signal setup/promotion, accepted Q5 | Reserve 64 slots, 7.2 minutes overhead plus unknown workload. Separate daytime connection profiles and script verification. MISSING reviewed command. | B:59, P:177-178 |
| Remaining cold-reader inventory, accepted Q17 | Staged reserve, 125 total summary launches vs initial five. Independent inventory, price and other diagnostic work still due. | B:61, P:162-164 |
| Five-year grid parity, accepted Q9 | Daytime four launches, one/two workers on both identical private inputs. Qualification pending. | B:62, P:179-180 |
| Second memory interval, accepted Q1 contingency | Conditional reserve, 12 processes/45 minutes if attribution needs it. Separate controls, registration and approval. | B:71, Amd remaining trigger entries |
| Schur repeat/referral, Q2 | Conditional, retain separate repeat and referral after initial qualified record. | B:72, P:132 |
| Unexpected memory/dispatch and triggered M5 | Conditional investigation remains mandatory if triggered. Remedy, qualification and price still owed. | M:172, P decision 3 |
| R3-R7 reinstatement | Conditional reserve on unexplained SQL counts, changed path or speed claim. R6/R7 gaps remain visible. | M:174, B:75 |
| Night 2 booked order | Park reconstruction after F and E. G campaign failure remains recorded across intervening rows. | M:259, night/night.R:342,370 |

## Daytime statement-count commands

These are the 14 commands moved verbatim from the sheet. Use the retained-qualified
library, validated manifests and dependency pin. Recheck the manifest digest
before consumption and preserve the original manifest and digest. These public
commands do not complete the held-out or batch/accumulation coverage above.

```text
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" overview "<report>/reads/count-overview" "<report>/reads/count-overview.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" completion "<report>/reads/count-completion" "<report>/reads/count-completion.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" valuation "<report>/reads/count-valuation" "<report>/reads/count-valuation.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" actions "<report>/reads/count-actions" "<report>/reads/count-actions.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" sizing "<report>/reads/count-sizing" "<report>/reads/count-sizing.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" diagnostics "<report>/reads/count-diagnostics" "<report>/reads/count-diagnostics.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" point "<report>/reads/count-point" "<report>/reads/count-point.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" history "<report>/reads/count-history" "<report>/reads/count-history.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" successive "<report>/reads/count-successive" "<report>/reads/count-successive.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" fills "<report>/reads/count-fills" "<report>/reads/count-fills.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" equity "<report>/reads/count-equity" "<report>/reads/count-equity.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" ledger "<report>/reads/count-ledger" "<report>/reads/count-ledger.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" list "<report>/reads/count-list" "<report>/reads/count-list.rds"
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/measure/read-counts.R run "<reads-library>" "<report>/reads/200x1000.rds" info "<report>/reads/count-info" "<report>/reads/count-info.rds"
```
