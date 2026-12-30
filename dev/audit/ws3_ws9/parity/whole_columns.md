# The 499 residual whole columns - preparation 34

Reviewer's note (WS3/WS9, 2026-12-30). Read "unresolved" below as "not yet
examined beyond matching against witnesses that already existed", not as
"examined and found without an owner". The first pass only joined the 499
columns to earlier evidence; it replayed nothing new and stopped at the
threshold my brief set. The cash-delta examples differ in the last digits
of a double, which is what Cut 44's removal of price rounding would
produce downstream of a changed price, but that is a supposition until a
replay under each build's rule reproduces both sides. I commission that
second pass by kind (cash deltas, diagnostic and decision prices, targets,
then typed members, then the K83 payloads). At that point the count was
176 attributed, 303 observed and not attributed, 20 unavailable. The
second pass and its independent check (check 9) have since returned; the
section below holds the current count. Of the 363 confirmed columns, 35
are conditional witnesses (34 from the second pass and the `tight_cash`
diagnostic-price column): their arithmetic is consistent given each
side's recorded operands, which is weaker than an independent attribution
of cause.

## Second pass

The independent check's sentence for the maintainer (`origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_check9.md`): "No product defect was established. The seeded strategy changes researcher-visible decisions, and the contracted posting order changes ledger sequence. Both deserve explicit compatibility disclosure."

**All 499 columns: 363 confirmed, 116 unresolved observed differences and 20 unavailable.** Confirmation includes conditional field witnesses. The unresolved columns are K79 provenance (47), K82 attribute values (47) and K83 payloads (22). The keyed [unresolved list](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/unresolved.csv) and [examples](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/examples.csv) retain those differences.

The eight numerical follow-ups use [check 9's replay](E:/ledgr-tmp/parity-check-9/replay.R) and [ordered events](E:/ledgr-tmp/parity-check-9/events.csv), and the independent targeted derivation in `origin/audit/ws3-ws9-campaign:dev/audit/ws3_ws9/parity/two_visible_differences.md`. Our [recorded-value replay](E:/ledgr-tmp/pin-port-all/prep34/second/visible-notes/cells.csv) reproduced all 146 side values.

| Column | Both sides reproduced by our replay | Owner and disposition |
| --- | --- | --- |
| K19 `s4_acq_held/run` | Yes, 2 keys | Confirmed under Cut 57 posting order |
| K19 `s4_dividend_mixed/run` | Yes, 7 keys | Confirmed under Cut 57 posting order |
| K46 `s4_acq_held/run` | Yes, 2 keys | Confirmed under Cut 57 posting order |
| K32 `dense_risk_features/run` | Yes, 8 keys | Confirmed under Cut 54 for the five loose decisions and Cut 44 for the three tight execution targets |
| K34 `dense_risk_features/run` | Yes, 5 keys | Confirmed under Cut 54 |
| K38 `dense_risk_features`, loose decisions | Yes, 5 keys | Confirmed under Cut 54 |
| K40 `dense_risk_features`, loose decisions | Yes, 5 keys | Confirmed under Cut 54 |
| K20 `tight_cash/run` | Yes, 39 keys including four insufficient-cash rejections | Confirmed under Cut 44 LDG-3346/3347. The price witness is conditional on the recorded rejection keys. |

For Cut 57 posting order, LDG-3417 qualifies the baseline and specifies the order, LDG-3419 implements the approved posting disposition, LDG-3422 checks ledger order on the read paths, and LDG-3426 qualifies the rebuilt store against that baseline (integration tickets.yml lines 28699, 28873, 29036 and 29240).
Commit `e8287b3bd` changes the sequence within a tied entitlement block. The same dispositions and dividends post on both builds. Pin sorts the tied rows by fact ID and integrated uses parent ID first in these blocks. See contracts.md economic posting order lines 1445 to 1450 and cut57_design.md lines 110 to 132.

For `tight_cash/run`, the four diagnostic prices come from the recorded next open. Pin rounds imported OHLC to eight decimals and rounds the booked price under the zero-cost recipe (`7f65733f:R/snapshot_adapters.R:123-127` and `R/cost-model.R:415-432`). Integrated keeps the input double (`5bec69a3e:R/snapshot_adapters.R:127-129,153-156` and `R/cost-model.R:401-416`). Each replay matches the recorded binary64 value. The price attribution is conditional on the recorded execution time, instrument and rejection key.

| Diagnostic sequence | Instrument | Raw open and integrated replay | Pin replay |
| --- | --- | ---: | ---: |
| 9 | C | 30.288051085995107 | 30.28805109 |
| 20 | C | 29.956349989857419 | 29.95634999 |
| 30 | B | 19.817773947623067 | 19.81777395 |
| 31 | C | 29.748278541277063 | 29.74827854 |
Cut 54 `b41c7aeea`, LDG-3394/3398 (tickets.yml lines 26892 and 27127 to 27147, contracts.md native parameter identity), changes candidate seed derivation. Pulse rule 2 and the authored loose BBB branch reproduce the five changed requests. Both post-risk targets are zero. Cut 44 LDG-3346/3347 (tickets.yml lines 22926 to 22936 and 23011 to 23022) accounts for the tight variant's last-bit changes through the price and equity inputs.

The [303 second-pass column results](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/counts.csv) update the original [499-column partition](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/columns.csv). States are column counts. All differing keys must reproduce on both sides before a numeric column is confirmed.

| Kind examined | Confirmed attribution | Unresolved observed difference | Unavailable evidence | Failed replay columns |
| --- | ---: | ---: | ---: | ---: |
| K19 cash delta | 52 | 0 | 0 | 0 |
| K26 cash delta | 2 | 0 | 0 | 0 |
| K20 diagnostic price | 50 | 0 | 0 | 0 |
| K28 decision price | 48 | 0 | 0 | 0 |
| K32 target | 11 | 0 | 0 | 0 |
| K34 target before risk | 11 | 0 | 0 | 0 |
| K38 decision target | 6 | 0 | 0 | 0 |
| K40 decision target before risk | 6 | 0 | 0 | 0 |
| K46 ledger price | 1 | 0 | 0 | 0 |
| K79 typed provenance | 0 | 47 | 0 | Not numeric |
| K82 typed attribute values | 0 | 47 | 0 | Not numeric |
| K83 whole payloads | 0 | 22 | 0 | No new numeric rule replay |
| Second-pass population | 187 | 116 | 0 | 0 |

Check 9 reproduced the original 179 confirmations. Of those, 34 consume differing non-price operands. They are six K19 columns, nine each of K32 and K34, and five each of K38 and K40. The exact column IDs, cases and changed operands are in [check 9's 1,247 input joins](E:/ledgr-tmp/parity-check-9/inputs.csv). The 34 establish arithmetic consistency given each side's recorded operands. Independent causal attribution for those columns would require establishing the upstream operands.

- K19: `dense_risk_features`, `s2_risk_chain`, `s2_sizing_batch`, `s2_sizing_combo`, `s2_sizing_risk`, `s3_stale_reduction`.
- K32 and K34: `s2_risk_chain`, `s2_sizing_batch`, `s2_sizing_combo`, `s2_sizing_notice`, `s2_sizing_reasons`, `s2_sizing_rebalance`, `s2_sizing_risk`, `s3_sizing_unpriced`, `s3_stale_reduction`.
- K38 and K40: `s2_risk_chain`, `s2_sizing_batch`, `s2_sizing_combo`, `s2_sizing_risk`, `s3_stale_reduction`.

The regenerated [report labels](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/conditional_witnesses.csv) identify these 34 separately from the additional `tight_cash` conditional witness. Counting attached but unused equity gives 36 within the original population. The two additional columns are K32 and K34 for `s2_sizing_adjust/run`. K20 prices are quantity-independent. The historical [first-pass partition](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/first_pass_columns.csv) is kept apart, and historical leaf counts in the combined report carry the `first_pass_` prefix.

### Numeric rules and checks

The [numeric runner](pin_parity_34b_numeric.R) loads no ledgr namespace. It reads recorded captures only. [27,142 side checks](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/numeric_cells.csv) give 27,142 literal reproductions after the focused replay, across 13,571 differing keys.
Cash delta uses the session open under each import rule, the recipe's spread and booking rule, own recorded quantity and fee. BUY is `-(qty * price + fee)`; SELL is `qty * price - fee`. Dividend cash uses recorded entitlement times amount. Dispositions use the recorded mark-source time and own quantity.
Diagnostic execution prices use the linked ledger event's execution time. Decision, sizing, risk and valuation prices use the last nonmissing input close. Pin import and booking round to eight decimals. Integrated keeps the recorded double.
Helper targets use each side's own equity and mark, authored weights and invest fraction, with requested quantities before flooring and authored adjustment amounts. Risk targets apply the cap to the recorded raw input. Holdings and scheduled quantities are recorded inputs.
Sources are `7f65733f:R/cost-model.R:415-432`, `R/accounting-replay.R:246-288`, `R/strategy-helpers.R:641-714`, `R/risk-model.R:430-438` and the recorded slice-2/slice-3 recipes. No arithmetic tolerance is used.

### Typed records and retained payloads

The [retained-data reader](pin_parity_34b_retained.R) reads the corresponding historical RDS exports only, then the [member checker](pin_parity_34b_members.py) compares classes, names, order and leaves.
[Typed results](E:/ledgr-tmp/pin-port-all/prep34/second/typed-ordered/members.csv) attribute K79 260 of 1,760 members and K82 1,469 of 3,488. All 94 typed columns retain residue. The 171 attributed K82 order members match ordered sequences from raw strings. For 20 worker-path members, the local order witness uses the retained capture and check 9 supplies independent verification against the generator strings.
The original 31 malformed encoded differences remain unresolved. The RDS attempt did not supply a validated replacement for those encodings. It also exposed other undecodable retained cells; [recovery attempts](E:/ledgr-tmp/pin-port-all/prep34/second/typed-ordered/recovered.csv) record 109 side cells across 78 cells, with no successful decode. Full retained text stays in the evidence.
[K83 member results](E:/ledgr-tmp/pin-port-all/prep34/second/payload-guarded/members.csv) reuse the 52 price and four target witnesses, confirming 56 of 312 changed members while leaving 256 without a complete rule. No whole payload closes from partial leaf evidence.
[Retained typed strings](E:/ledgr-tmp/pin-port-all/prep34/second/typed-retained/retained.csv) and [payload strings](E:/ledgr-tmp/pin-port-all/prep34/second/payload-retained/retained.csv) preserve their source and SHA-256. No installed package or original record was modified.

### Verification and timing

[One planted field or member change per kind](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/guards.csv) failed its endpoint or member-witness comparison, for all 12 kinds. [Input hashes](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/inputs.csv) bind the aggregate to its evidence.
Wall seconds were K19 4.352, K26 3.075, K20 27.505, K28 19.465, K32 3.148, K34 3.532, K38 1.520, K40 1.546 and K46 0.357. Typed retention took 1.536, its final member pass 0.500, payload retention 0.261 and its member pass 0.193.
Two K32 harness defects were corrected within that kind. The first skipped equity attachment (1.310 s). The second fell through into the price handler and compared prices to targets (3.768 s). Those 584 invalid comparisons are superseded by the valid target run, which had zero failed side checks.
An initial K28 command stopped at a population assertion (0.235 s); the corrected join handles the run-ID suffix. Typed-tool syntax, missing-member serialization and member-set assertions were corrected before the final passes. Earlier scratch attempts remain visible.
No valid numeric failure triggered the new stop rule. The release-candidate comparison is still mandatory.

## Historical first pass

The [first-pass inventory](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/columns.csv) recorded 176 confirmed, 303 unresolved and 20 unavailable columns after matching existing witnesses only. Its threshold was lifted for this pass.
Those 176 confirmations were 129 price columns under Cut 44 and 47 canonical attribute-name columns under Cuts 52/54/55. The attribute-name owner for the readable record, tier and native cost/risk plans is Cut 55 LDG-3409, tickets.yml line 27780. Regenerated [K81 owner rows](E:/ledgr-tmp/pin-port-all/prep34/columns/check9-corrected/columns.csv) and the typed member evidence use that citation.
The 20 unavailable comparisons pair pin storage with an integrated completed-run reader capture that skipped diagnostics when the opener refused. In the fresh runs reported in `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_check8.md`, both builds stored `a0-failures-bad/1`, and both openers returned `ledgr_run_not_complete`. These retained comparisons lack comparable endpoints; the capture asymmetry does not establish a product difference in diagnostic-row retention.
The original [union sweeps](union_sweeps.md) remain pin digest matches and integrated admission refusals. Original integrated sweep execution remains untested. Earlier CSVs retain their historical scope.
