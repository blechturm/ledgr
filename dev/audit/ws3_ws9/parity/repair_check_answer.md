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
