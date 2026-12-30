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
then typed members, then the K83 payloads). Until it returns, the honest
count is: 176 attributed, 303 observed and not attributed, 20 unavailable.

## Second pass

For `s4_acq_held` event 5, the second pass reproduces integrated price 10.5 and pin price 21 at their own instrument and time with different events at that position, and the `dense_risk_features` targets of integrated 0 and pin -5 remain unresolved because the authored branch was not rebuilt.
A separate targeted investigation of exactly these two differences is in progress, and its result is not yet in this file.

124 observed column differences remain unresolved. No valid numeric replay failed to reproduce a side. All requested kinds were reached in order.
The [unresolved list](E:/ledgr-tmp/pin-port-all/prep34/second/report-verified/unresolved.csv) identifies each column. [Examples](E:/ledgr-tmp/pin-port-all/prep34/second/report-verified/examples.csv) retain up to three differing keys; columns with fewer keys retain all of them. The 20 first-pass unavailable comparisons pair pin storage with an integrated completed-run reader capture; they remain separate.

| Still unresolved | Columns | Reason |
| --- | ---: | --- |
| K19, `s4_acq_held/run` and `s4_dividend_mixed/run` | 2 | Both sides reproduce arithmetically. Differing event order has no complete attribution here. |
| K20, `tight_cash/run` | 1 | Four changed execution rows have no linked fill event; their price rule was not rebuilt. |
| K32/K34, `dense_risk_features/run`; K38/K40, its loose run | 4 | Authored seed and feature branch was not rebuilt for every raw target. |
| K46, `s4_acq_held/run` | 1 | Both disposition prices reproduce at their own recorded instrument and time. Event-order owner remains open. |
| K79 provenance | 47 | Some members match earlier generated witnesses. Other members have no complete rule witness. |
| K82 attribute values | 47 | Exact member witnesses do not cover every changed member. |
| K83 retained payloads | 22 | Numeric witnesses cover 56 changed leaves. Remaining member changes stay open. |

The [303 second-pass column results](E:/ledgr-tmp/pin-port-all/prep34/second/report-verified/counts.csv) update the original [499-column partition](E:/ledgr-tmp/pin-port-all/prep34/second/report-verified/columns.csv). States are column counts. All differing keys must reproduce on both sides before a numeric column is confirmed.

| Kind examined | Confirmed attribution | Unresolved observed difference | Unavailable evidence | Failed replay columns |
| --- | ---: | ---: | ---: | ---: |
| K19 cash delta | 50 | 2 | 0 | 0 |
| K26 cash delta | 2 | 0 | 0 | 0 |
| K20 diagnostic price | 49 | 1 | 0 | 0 |
| K28 decision price | 48 | 0 | 0 | 0 |
| K32 target | 10 | 1 | 0 | 0 |
| K34 target before risk | 10 | 1 | 0 | 0 |
| K38 decision target | 5 | 1 | 0 | 0 |
| K40 decision target before risk | 5 | 1 | 0 | 0 |
| K46 ledger price | 0 | 1 | 0 | 0 |
| K79 typed provenance | 0 | 47 | 0 | Not numeric |
| K82 typed attribute values | 0 | 47 | 0 | Not numeric |
| K83 whole payloads | 0 | 22 | 0 | No new numeric rule replay |
| Second-pass population | 179 | 124 | 0 | 0 |
| All 499, including prior results | 355 | 124 | 20 | 0 |

The 179 new attributions increase 176 to 355 and reduce 303 unresolved to 124. The unavailable count stays 20. No missing side receives agreement credit.
All new confirmed columns cite Cut 44 LDG-3346/3347, tickets.yml lines 22926 to 22936 and 23011 to 23022. This is arithmetic conditional on each side's recorded quantities, fees, equity, holdings and authored schedule inputs.

### Numeric rules and checks

The [numeric runner](pin_parity_34b_numeric.R) loads no ledgr namespace. It reads recorded captures only. [27,142 side checks](E:/ledgr-tmp/pin-port-all/prep34/second/report-verified/numeric_cells.csv) give 27,094 literal reproductions and 48 cases with no reconstructed rule, across 13,571 differing keys.
Cash delta uses the session open under each import rule, the recipe's spread and booking rule, own recorded quantity and fee. BUY is `-(qty * price + fee)`; SELL is `qty * price - fee`. Dividend cash uses recorded entitlement times amount. Dispositions use the recorded mark-source time and own quantity.
Diagnostic execution prices use the linked ledger event's execution time. Decision, sizing, risk and valuation prices use the last nonmissing input close. Pin import and booking round to eight decimals. Integrated keeps the recorded double.
Helper targets use each side's own equity and mark, authored weights and invest fraction, with requested quantities before flooring and authored adjustment amounts. Risk targets apply the cap to the recorded raw input. Holdings and scheduled quantities are recorded inputs.
Sources are `7f65733f:R/cost-model.R:415-432`, `R/accounting-replay.R:246-288`, `R/strategy-helpers.R:641-714`, `R/risk-model.R:430-438` and the recorded slice-2/slice-3 recipes. No arithmetic tolerance is used.

### Typed records and retained payloads

The [retained-data reader](pin_parity_34b_retained.R) reads the corresponding historical RDS exports only, then the [member checker](pin_parity_34b_members.py) compares classes, names, order and leaves.
[Typed results](E:/ledgr-tmp/pin-port-all/prep34/second/typed-guarded/members.csv) contain 1,729 members matched to prior own-rule generators and 3,519 without complete attribution. All 94 typed columns retain an unmatched residue.
The original 31 malformed encoded differences remain unresolved. The RDS attempt did not supply a validated replacement for those encodings. It also exposed other undecodable retained cells; [recovery attempts](E:/ledgr-tmp/pin-port-all/prep34/second/typed-guarded/recovered.csv) record 109 side cells across 78 cells, with no successful decode. Full retained text stays in the evidence.
[K83 member results](E:/ledgr-tmp/pin-port-all/prep34/second/payload-guarded/members.csv) reuse the 52 price and four target witnesses, confirming 56 changed leaves while leaving 256 member changes without a complete rule. No whole payload closes from partial leaf evidence.
[Retained typed strings](E:/ledgr-tmp/pin-port-all/prep34/second/typed-retained/retained.csv) and [payload strings](E:/ledgr-tmp/pin-port-all/prep34/second/payload-retained/retained.csv) preserve their source and SHA-256. No installed package or original record was modified.

### Verification and timing

[One planted field or member change per kind](E:/ledgr-tmp/pin-port-all/prep34/second/report-verified/guards.csv) failed its endpoint or member-witness comparison, for all 12 kinds. [Input hashes](E:/ledgr-tmp/pin-port-all/prep34/second/report-verified/inputs.csv) bind the aggregate to its evidence.
Wall seconds were K19 4.352, K26 3.075, K20 27.505, K28 19.465, K32 3.148, K34 3.532, K38 1.520, K40 1.546 and K46 0.357. Typed retention took 1.536, its final member pass 0.500, payload retention 0.261 and its member pass 0.193.
Two K32 harness defects were corrected within that kind. The first skipped equity attachment (1.310 s). The second fell through into the price handler and compared prices to targets (3.768 s). Those 584 invalid comparisons are superseded by the valid target run, which had zero failed side checks.
An initial K28 command stopped at a population assertion (0.235 s); the corrected join handles the run-ID suffix. Typed-tool syntax, missing-member serialization and member-set assertions were corrected before the final passes. Earlier scratch attempts remain visible.
No valid numeric failure triggered the new stop rule. The 124 residues remain observed differences with incomplete attribution. The release-candidate comparison is still mandatory.

## Historical first pass

The [first-pass inventory](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/columns.csv) recorded 176 confirmed, 303 unresolved and 20 unavailable columns after matching existing witnesses only. Its threshold was lifted for this pass.
Those 176 confirmations were 129 price columns under Cut 44 and 47 canonical attribute-name columns under Cuts 52/54/55. The attribute-name owner for the readable record, tier and native cost/risk plans is Cut 55 LDG-3409, tickets.yml line 27780.
The 20 unavailable comparisons pair pin storage with an integrated completed-run reader capture that skipped diagnostics when the opener refused. In the fresh runs reported in `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_check8.md`, both builds stored `a0-failures-bad/1`, and both openers returned `ledgr_run_not_complete`. These retained comparisons lack comparable endpoints; the capture asymmetry does not establish a product difference in diagnostic-row retention.
The original [union sweeps](union_sweeps.md) remain pin digest matches and integrated admission refusals. Original integrated sweep execution remains untested. Earlier CSVs retain their historical scope.
