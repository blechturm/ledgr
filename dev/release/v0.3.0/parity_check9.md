# Parity check 9: second pass of the 499 whole columns (2026-12-30)

Role: record. Release lead. A fresh Codex session (Astra, high), verbatim, local home prefix redacted. Subject: `audit/ws3-ws9-v0.3.0` at `c13754300`. Verdict HOLDS WITH LIMITS, four corrections. The check derived the posting-order rule, its commit and the contract lines independently of the owner's separate investigation of the two researcher-visible differences. Its closing statement for the maintainer: no product defect was established; the seeded strategy changes researcher-visible decisions and the contracted posting order changes ledger sequence, and both deserve explicit compatibility disclosure.

HOLDS WITH LIMITS

Checked `c13754300` against installed pin `7f65733f` and integrated `5bec69a3e`. No checkout files changed. No build, test suite or timing run. Neither excluded location was opened.

**1. The 179 new attributions**

I independently replayed **all 179 columns across 52 fixtures**, comprising 13,498 differing keys and 26,996 side values. Every value matched bitwise. I used the installed import transformations and cost resolvers, recorded gate outcomes, retained integrated captures and independently reconstructed target arithmetic. [Replay script](E:/ledgr-tmp/parity-check-9/replay.R), lines 36–168.

| Kind | Columns | Differing keys | What the reproduction establishes |
|---|---:|---:|---|
| K19 cash | 50 | 797 | 44 direct price effects, six conditional on differing quantities or fees |
| K26 cash | 2 | 317 | Price effects with equal quantities and fees |
| K20 diagnostic price | 49 | 6,308 | Import or booking effect at the matched bar or event |
| K28 decision price | 48 | 5,021 | Import effect at the matched close |
| K32/K34 targets | 10/10 | 424/365 | Nine each conditional, one each explained with equal economically relevant non-price inputs |
| K38/K40 targets | 5/5 | 133/133 | Conditional on differing holdings |

Largest absolute differences included `s2_sizing_combo` event 16 cash, 3.87219×10⁻⁷, and `s3_sizing_unpriced` diagnostic 14 target, 8.83749×10⁻⁸ (`report-verified/numeric_cells.csv:782–783,25718–25719`).
**34/179 consume a differing non-price operand.** Counting attached equity even where unused gives 36. The two additional columns are `s2_sizing_adjust`, where the changed equity is unused in the adjustment calculation.
The overlapping inputs comprise 109 quantities in six columns, 81 fees in two, 417 equity uses in 16, 586 holding uses in 20 and 54 raw-risk inputs in three. All matched earlier conditional K30/K47/K17/K36/K42 evidence or the new K34 replay. [All 1,247 input joins](E:/ledgr-tmp/parity-check-9/inputs.csv). See `maintainer_table.md:170–176,210–227`.
Four K20 columns link to 41 differing quantities, but the price transformation itself is quantity-independent. In `dense_risk_features/tight` event 6 the price is identical, 107.0535, while quantity and cash differ (`numeric_cells.csv:12–13`).
The conditional matches establish consistency. They do not independently establish the entire economic chain. Relevant sources are pin/integrated `R/snapshot_adapters.R:123–127/127–129`, `R/cost-model.R:415–432/401–416`, both `R/ledger-writer.R:7–16`.

**2. K32 harness**

The first attempt omitted equity attachment, leaving all 864 checks without a rule. The second attached equity but let helper targets fall through to price dispatch. All 584 failures compared the target with the recorded price. The correction joins equity by run and timestamp and returns the target result before price dispatch (`pin_parity_34b_numeric.R:43–93,134–151`).
All 864 keys and sides were recomputed. The final run has 854 reproductions, ten missing rules and zero failures. All 584 invalid comparisons were replaced. The aggregate uses `K32-target` exclusively (`pin_parity_34b_report.py:15–25`). I replayed all 11 K32 columns.

**3. The eight open numeric columns**

All eight have unresolved status and blank owner in `report-verified/unresolved.csv:2–9`. None receives whole-column attribution.

| Fixture | Kind and field | Changed keys | Recorded gap |
|---|---|---:|---|
| `s4_acq_held` | K19 cash delta | 2 | Order |
| `s4_acq_held` | K46 ledger price | 2 | Order |
| `s4_dividend_mixed` | K19 cash delta | 7 | Order |
| `tight_cash` | K20 diagnostic price | 39 | Four unlinked rejections |
| `dense_risk_features` | K32 target | 8 | Five seeded decisions |
| `dense_risk_features` | K34 target before risk | 5 | Seeded decisions |
| `dense_risk_features/loose` | K38 decision target | 5 | Same decisions |
| `dense_risk_features/loose` | K40 decision target before risk | 5 | Same decisions |

**Reproduced posting order**, pin then integrated. Fact-ID prefixes below identify the pin ordering keys. [Full ordered events and fact IDs](E:/ledgr-tmp/parity-check-9/events.csv).
- Acquisition, 2020-01-05 16:00 UTC, events 5–6, DISPOSITION, quantity 10 each. Pin B@21 (7be5de), A@10.5 (c1c1b7). Integrated A@10.5, B@21. Cash 210/105 becomes 105/210.
- Dividend, 2020-01-03 16:00 UTC, events 10–17, CASHFLOW, quantity and price missing, entitlement 10 each. Pin M4/M1/M6/M3/M2/M8/M7/M5 (1b1831/1da88f/1e7287/a84714/aeac95/b8484b/d2f065/d43459). Integrated M1–M8. Gross amounts are instrument number divided by ten. Event 16 stays M7.
Pin sorts by entitlement time then fact ID. Integrated sorts by entitlement time, parent instrument, subtype, remaining economic terms and finally fact ID. Both installed queries reproduced the sequences from reversed input rows (`R/corporate-action-settlement.R:1–9/1–18`, `prep22/fact-joins/fact_id_joins.csv:4–9,22–47`).
`git log -G` identifies **e8287b3bd**, Cut 57 WS111. LDG-3417 qualifies the transition, LDG-3419 requires the approved posting disposition, and LDG-3422 records reader and ordering checks (`tickets.yml:28220–28228,28409–28412,28584–28588` in the audit checkout).
Integrated `inst/design/contracts.md:1445–1450` binds the key “within each due stage and pulse” and says “Break ties by fact ID only after all economic terms, never by provider evidence.” See also `cut57_design.md:110–132`.
**Economic state matched at every pulse.** Acquisition pulse cash/equity 10,315/11,022.5, C10 D10. Final 10,463.8/11,032.8, D10 E3. Dividend pulse 100,195.6/102,044, M1–M8 quantities [10,10,10,10,10,4,10,10]. Final 100,442.8/102,164.8, [14,0,10,10,10,4,2,15].

**4. Additional numeric evidence**

I reproduced the missing 48 side checks independently. The owner's 27,094 reproductions and 48 missing rules are accurate for its runner. My expanded replay matched all 27,142 sides.
- Master seed 77 yields loose candidate seeds 669714175 and 1789470332. Pulse parity explains BBB diagnostics 3/7 (0→−5) and 14/18/25 (−5→0). Every post-risk target is zero. SMA controls AAA. See pin `dev/bench/v0_2_3_output_freeze/fixtures.R:55–75`, `R/sweep.R:1237–1256`, integrated `R/rng.R:34–41,86–108`, LDG-3398 `tickets.yml:27127–27147`.
- `tight_cash` diagnostics 9/20/30/31 are insufficient-cash rejections. Replaying the authored orders, next opens and affordability scan reproduced all four prices and refusals under both builds. Pin `R/availability-economics.R:332–353,403–460`, integrated `R/fold-plan.R:67–96,138–190`, `R/fold-loop.R:1027–1030`. [Independent check](E:/ledgr-tmp/parity-check-9/tight.R).

**5. Compound evidence.** K79 47 columns, 260/1,760 members attributed. K82 47, 1,469/3,488. K83 22, 56/312 (52 prices, four targets). I reconstructed all 5,560 member differences and checked the witnesses. Every column retains residue. The 31 malformed paired encodings remain open alongside 47 undecodable added `strategy_source` cells (`whole_columns.md:65–69`, `pin_parity_34b_members.py:99–146`).

**6. Totals.** The 523 unique historical keys less 24 label columns match all 499 keys exactly. **355 + 124 + 20 = 499.** The 176 prior confirmations comprise 129 prices and 47 K81 names. Check 8's three prose corrections appear at `union_sweeps.md:13–15`, `whole_columns.md:83` and `maintainer_table.md:707`, and `whole_columns.md:82` respectively. The 20 unavailable comparisons share the missing failed-run endpoint.

**7. Maintainer table.** `maintainer_table.md:716–727,737–741` separates all three states, qualifies the arithmetic and retains the release-candidate obligation. No extra agreement credit is justified by my additional findings or by the refused original sweeps.

**Corrections**
1. **Substance.** Record the 34 differing-input columns explicitly and distinguish their conditional witnesses from independent causal attribution (`whole_columns.md:52–60`).
2. **Substance.** `pin_parity_34b_report.py:35–42` retains first-pass `unresolved` counts in all 179 newly confirmed rows. Relabel or recompute those fields. Preserve the historical partition separately from this check's new evidence.
3. **Substance.** The 171 attributed K82 order members need ordered witnesses. Dictionary equality discards order (`pin_parity_34b_members.py:38–42,95–103`). I independently verified all 171 against raw generated strings. The three compound guards at lines 154–164 only compare altered tuples.
4. **Wording.** The corrected LDG-3409 citation still reads 28232 in `pin_parity_34_columns.py:21`, all 47 K81 owner rows and 1,595 typed member owner strings. The checkout ticket starts at 27780.

**For the maintainer today.** No product defect was established. The seeded strategy changes researcher-visible decisions, and the contracted posting order changes ledger sequence. Both deserve explicit compatibility disclosure. These fixtures establish neither a general economic equivalence nor permission to relax parity.