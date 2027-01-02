1 LINE FAILED

| Line | Debug off | Debug on | Script and line | Deciding comparison |
|---|---|---|---|---|
| 63.10 | Pass | Pass | `cut63.R:23` | Ordered session and snapshot rows, original audit, zero retry execution |
| 63.36 | Pass + expected red | Pass + expected red | `cut63.R:5` | Direct position and ID match ranked extraction. Baseline refuses both. |
| 65.03 | Pass | Pass | `cut65.R:48` | Populated return, equity and trade tables survive verified copy |
| 65.06 | Pass | Pass | `cut65.R:57` | Single-ID wide timestamps and cells |
| 65.07 | Pass | Pass | `cut65.R:68` | Reversed INCOMPLETE and DONE long rows |
| 65.11 | Pass | Pass | `cut65.R:73` | Exact typed zero-row long table |
| 65.18 | Pass | Pass | `cut65.R:110` | Second base subset drops an owner after filter/arrange and slice |
| 65.20 | Pass | Pass | `cut65.R:184` | Swapped known IDs refuse subset, export and save |
| 65.22 | Pass | Pass | `cut65.R:184` | Wholly unknown ID/row pairs refuse all three paths |
| 65.25 | Pass | Pass | `cut65.R:212` | Interior pulse removed, both endpoints intact, open refuses |
| 65.29 | Pass | Pass | `cut65.R:194` | Open refuses return and trade children of a mapping-only owner |
| 65.30 | Pass | Pass | `cut65.R:141` | Raw surviving child keys, counts and cells |
| 65.32 | Pass | Pass | `cut65.R:184` | Ordered native rows identical after refused saves |
| 65.53 | Pass | Pass | `cut65.R:225` | Retained-sweep PBO equals explicit-panel PBO across six cases |
| 65.56 | Pass + expected red | Pass + expected red | `cut65.R:9` | Candidate refuses the damaged owner. Format-137 baseline silently drops it. |
| 65.58 | Pass | Pass | `cut65.R:243` | Seven retained projection and fault fixtures |
| 65.61 | Pass | Pass | `cut65.R:88` | Reversed completed IDs, exact wide headers and cells |
| 68.18 | Pass | Pass | `cut68.R:51` | Copied scores and comparisons for withholding and both scoring faults |
| 68.21 | Pass | Pass | `cut68.R:84` | Copied recorded run ID reports INCOMPLETE |
| 68.24 | Pass | Pass | `cut68.R:142` | Copied ordinary retry keeps first audit and native rows, zero executions |
| 68.25 | Pass | Pass | `cut68.R:142` | Three walk-forward audit readers agree, zero executions |
| 68.27 | Pass | Pass | `cut68.R:100` | Recorded-ID return rows equal live rows on original and copy |
| 68.28 | Pass | Pass | `cut68.R:100` | Recorded-ID equity rows equal live rows on original and copy |
| 68.29 | Pass | Pass | `cut68.R:101` | Exact stopped trade rows and typed zero-trade tables |
| 68.32 | Pass | Pass | `cut65.R:101` | Both wide values refuse named stopped and failed IDs |
| 68.33 | Pass | Pass | `cut65.R:88` | Explicit reversed subset preserves headers and cells |
| 68.37 | Pass | Pass | `cut68.R:63` | Carry fill and ordered ledger and equity through recorded ID |
| 68.38 | Pass | Pass | `cut68.R:71` | Pre-repair and post-repair tables match by recorded ID on both clocks |
| 68.40 | Pass | Pass | `cut68.R:13` | Verified-copy fills, equity and ledger match live rows |
| 68.46 | Pass | Pass | `cut68.R:163` | Removing one untried coordinate yields the incomplete-grid condition |
| 68.47 | **Fail** | **Fail** | `cut68.R:182` | One derived trial triggers `ledgr_validation_dsr_invalid_effective_trials` |
| 68.48 | Pass | Pass | `cut68.R:198` | Omitted cadence refuses, explicit 252 matches panel output |

**Possible defect.** The DSR contract documents automatic trial derivation. In the completed-only `clean`/`frozen` fixture from `test-diagnostic-input-gates.R`, return correlation is 0.7869. `ledgr_effective_trials(done)` reports one trial, then `ledgr_dsr(done)` tells the caller that `effective_trials` must be at least two. This reproduces the WS11b guidance finding in both modes.

**Scripts and wall times**, debug off / on

- `cut63.R`, 66 lines. Candidate 11.21 / 11.15 s. Earlier build 3.67 / 3.64 s.
- `cut65.R`, 251 lines. Candidate 30.78 / 30.95 s. Earlier build 2.25 / 2.27 s.
- `cut68.R`, 207 lines. Candidate 71.86 / 71.83 s.
- `audit-common.R`, 95 lines. Included in the times above.
