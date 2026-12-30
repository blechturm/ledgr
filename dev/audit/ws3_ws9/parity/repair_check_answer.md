# Preparation 18 correction answer

Pin 7f65733f; compared installed build 40343f75. No acceptability judgement.

| Correction | Done / not done and why |
| --- | --- |
| 1. position_delta | Done for available captures and reusable literal port witnesses. All 235 workloads inventoried; 1,987 equal / 113 different / 37 unavailable capture occurrences. Both delta-only injections flagged. All 313 s2_cost_spread deltas compare equal. 603 original recorded ledger/memory events remain unavailable for lack of a complete keyed capture or literal port witness, explicitly in class 5. |
| 2. Supplementary numeric kinds | Done by reclassification: all twelve move from class 2 to class 5. Earlier bounds, generic price citations and K26 eight-decimal agreement are not credited as full field-specific evidence. No new engine arithmetic was built. |
| 3. Identity | Six feature_union_hash values regenerated from original-grid fingerprints, all six match; full identity join rerun. K115/K117/K118 were not regenerated: grid-row alignment is now stated explicitly and all three are in class 5. |
| 4. Structure | K3/K4: no owning semantic cut/ticket/rule group established; extraction commit 321e78d6c does not supply one. Both move to class 5. K83 shared numeric leaves literally compared; 52 price and four target leaves differ, with exact attribution still open in class 5. |
| 5. Discrete count | Rerun: 128 / 46,458 differences = 15 seed-branch + 113 feedback fill quantities. Each feedback workload/count and Cut 44 attribution are recorded in the table; all quantity keys in discrete_quantity_differences.csv. |
| 6. Direct before replay | Fresh endpoint comparison: 3,602 numeric and 24 price pairs moved to class 1. Both independently regenerated key lists and endpoint values match the read-only reviewer lists. Replay carries 9,696 differing inventory pairs and 2,709 differing price pairs; 1,061 both-missing inventory rows stay separate. |
| Last section | Done: attributed the check's ten groups covering 46 uncovered workloads, confirmed every named test path/title, and priced all four options. None of the four proposed routes was built or run. |

| Class | Kinds before | Kinds after | Workloads before / after |
| --- | ---: | ---: | ---: |
| 1 | 8 | 8 | 92 / 92 |
| 2 | 48 | 36 | 63 / 63 |
| 3 | 11 | 8 | 5 / 5 |
| 4 | 30 | 27 | 0 / 0 |
| 5 | 21 | 39 | 75 / 75 |

Mixed kinds retain one inventory home; their direct leaves are credited solely in class 1 (row_homes.csv). Direct numeric 3,602 + direct text 286 + conditional 9,696 + both missing 1,061 = 14,645.

Verification: fresh substitution rerun flags all 44 applicable cases; four fee/lot cases are inapplicable. Both new delta-only cases are flagged, and all four lookup guards refuse. Python syntax, table homes/shape, UTF-8 reads, personal-location exclusion and git diff whitespace checks were also verified.

## Review by the WS3/WS9 agent (2026-12-30)

Read from the evidence files with my own script, not from the report:

| Checked | Result |
| --- | --- |
| The 3,602 direct numeric rows, recorded against current as doubles | 3,602 equal |
| Their keys and both values against the reviewer's read-only list | Key sets equal; 3,602 recorded and 3,602 current values equal |
| The 9,696 conditional rows: does any have recorded equal to current | None: the replay carries only rows that differ |
| The conditional rows: replay against its own target, both arms | 9,634 numeric and 62 text rows equal on each arm |
| The 1,061 both-missing rows | No value on either side (1,019 NA pairs, 42 empty pairs) |
| Captured ledger deltas | 1,987 equal, 113 different, 37 unavailable; equal rows equal and different rows different as doubles |
| The two delta-only injections | Flagged on both arms |

One figure the table does not state: over the recorded tables of all 235
workloads, 198,486 of 199,089 position deltas are compared, 198,377 equal
and 109 different. The 113 of the captures are those 109 plus four on the
two sweep paths of `dense_risk_features`. In 52 workloads recorded events
exist and none is compared; they are inside the 603 unavailable.

Not checked by me: the identity regeneration, K83's leaves, the test
locations and the scripts' code. The independent check reads those.

Files in checkout: maintainer_table.md, repair_check_answer.md; corrected scripts pin_check_report.py, pin_exact_replay.R, pin_port_attention.py, pin_port_inventory.R, pin_identity_replay_compare.py and pin_owed_surfaces.R (all have usage lines). Scratch evidence: E:/ledgr-tmp/pin-port-all/prep18/. Earlier result files were not edited; no product/test/design changes, commit or gate-directory work.

## Preparation 19

Pin 7f65733f; compared installed build 40343f75. No product or pin workload was run. Preparation 18 is read-only.

| Correction / guard gap | Result |
| --- | --- |
| 1. Overlaps | Regenerated keyed lists: 134 price/inventory cells (81 K49, 53 K51); 1,624 diagnostics/projection repeats (872 direct, 752 conditional). Named K33/K39, K35/K41, K36/K42 and K37/K43. |
| 2. K3/K4 | Identified inherited LDG-302 reader projections on both builds. Pin storage was compared with the current reader. Both remain in class 5; both readers on keyed recorded equity is the named, unrun comparison. |
| 3. Delta and quantity attribution | Joined 109 original delta differences to exact K31 rows, plus four witness repeats. All 113 discrete quantities join K30 and K44 (226 rows). The repeats are dense_risk_features/tight events 6/8 on sweep_w1/w2 committed witnesses. Cut 44 owns feedback; these rows do not establish LDG-3353's lot re-sum effect. The 15 seed branches remain Cut 54 / LDG-3398. |
| 4. Substitution counter | Baseline differences earn no new direct flag. Rerun: direct 2, inventory replay 39, price replay 8, either replay 43; direct and replay 1. All 44 applicable cases remain caught; four fee/lot cases are inapplicable. Six removed direct flags retain replay flags. |
| Numeric parsing | Closed with pin_audit_invalid_numeric. Invalid text refuses; missing tokens remain missing. Replay standings unchanged. |
| Price census | Closed for populated tables with pin_audit_price_population: both path/key sets checked; duplicate or one-sided keys/tables refuse. Baseline has no one-sided price rows. Empty versus absent run_abort tables earn no equality credit. Price counts unchanged. |
| Duplicate grid mapping | Closed with PinAuditPopulationError; negative probe refuses. No duplicate raw grids in the baseline. Direct/discrete reruns unchanged. |
| Current-only committed IDs | Closed with PinAuditPopulationError; negative probe refuses. Baseline has none. Direct/discrete reruns unchanged. |
| Discrete population filter | Stated limit: 46,458 checks cover 64 selected price-affected workloads from 87 captures. Widening the filter changes scope; unchanged rerun retains 128 differences. |
| Duplicate base-key pairing | Stated limit: older bounds pair occurrences by order. New semantic keys need field-specific work. The baseline has no duplicate raw grids or current-only committed ledger IDs; this does not prove all base keys unique. No old bound closes the twelve supplementary kinds. |
| Mixed-source port witness | Closed with PinAuditWitnessError; negative probe refuses. All 53 credited port records have one coherent source. Evidence-only report rerun unchanged. |
| Capture credit by count/standing | Stated limit: no independent join to every original key. Needs stored-table access. Baseline captures remain 1,987 equal / 113 different / 37 unavailable; 603 original events remain unavailable. |
| Absent fingerprints | Closed with pin_audit_fingerprint_input; negative probe refuses. Both arms supplied the fields in the six baseline cases; current union rerun still matches all six. |
| Both-missing rows | Table now says row_homes.csv puts 1,061 in class 2 with no arithmetic credit. |
| Maintainer questions | Replaced with the fifth check's eight questions, attributed to it and linked to the four retained priced options where applicable. None was built. |

Recomputed inventory 3,602 / 286 / 9,696 / 1,061; prices 24 / 2,709; overlaps 134 / 1,624; original deltas 199,089 / 198,486 / 198,377 / 109 / 603; capture deltas 1,987 / 113 / 37; discrete 46,458 / 128 / 113 / 15; six unions; identity 650 / 603 / 47; class kinds 8 / 36 / 8 / 27 / 39 and workloads 92 / 63 / 5 / 0 / 75. None of these counts changed. Only the requested direct-credit correction changes eight flags to two; 44 case outcomes and four lookup refusals are unchanged.

Review by the WS3/WS9 agent: read the whole diff. From the scratch files: the K31 join has 109 original events and four witness repeats; the K30/K44 join 218 and eight; the overlap lists 134 (81 K49, 53 K51) and 1,624 (872 direct, 752 conditional); the substitution file 44 flagged and four inapplicable of 48. The two cited ticket lines exist and say what the table says. Not rerun by me: the guard probes and the unchanged-output comparison.

Files: maintainer_table.md, this appended section, pin_exact_replay.R, pin_port_attention.py, pin_check_report.py, pin_owed_surfaces.R and pin_replay_injections.R. Scratch lists, joins, reruns, probes and file index: E:/ledgr-tmp/pin-port-all/prep19/. No commit or protected-path changes.
