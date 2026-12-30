# The 499 residual whole columns: first pass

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

303 unresolved observed column differences remain. The first pass stopped at the brief's more-than-ten threshold.

The [complete unresolved list](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/unresolved.csv) identifies every case, table, column and kind. [Examples](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/examples.csv) give three differing keys per unresolved column where available. Nineteen columns contain only two unresolved keys; both are retained.
The [full leaf list](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/leaves.csv) preserves every compared difference with its two values, state and witness. No owner is assigned to an unresolved column.

| Unresolved kind | Columns | Observed field or record |
| --- | ---: | --- |
| K19 | 52 | Ledger cash delta |
| K20 | 50 | Diagnostic price |
| K28 | 48 | Decision price |
| K79 | 47 | Typed provenance |
| K82 | 47 | Typed attribute values |
| K83 | 22 | Retained diagnostic payload |
| K32 | 11 | Diagnostic target |
| K34 | 11 | Target before risk |
| K38 | 6 | Decision target |
| K40 | 6 | Decision target before risk |
| K26 | 2 | Ledger cash delta |
| K46 | 1 | `s4_acq_held/run` ledger price |

These are observed differences whose complete rule attribution remains unresolved. In `dense_cost/run`, three cash-delta examples are `open_end/1` (−102.02525 versus −102.02525000000001), `partial/1` (−405.101 versus −405.10100000000006) and `partial/2` (−103.02549999999999 versus −103.02550000000001).
No magnitude threshold, rounding comparison or owner inferred from a field name closes these columns.

## First-pass results

The [runner](pin_parity_34_columns.py) reads the historical 523-column inventory after excluding the 24 label columns verified in preparation 31. It uses integrated 5bec69a3e endpoints against the saved pin, without replaying product workloads.
It checks all 499 in the prescribed priority. It then records [the stop](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/stop.csv). No deeper investigation followed.

| Priority | Columns | Confirmed attribution | Unresolved observed difference | Unavailable evidence |
| --- | ---: | ---: | ---: | ---: |
| Numeric economics and boundaries | 316 | 129 | 187 | 0 |
| Compound records by typed member | 141 | 47 | 94 | 0 |
| Shifted diagnostics by diagnostic key | 20 | 0 | 0 | 20 |
| K83 payloads | 22 | 0 | 22 | 0 |
| Total | 499 | 176 | 303 | 20 |

The [499 records](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/columns.csv) and [state counts](E:/ledgr-tmp/pin-port-all/prep34/checks/final/counts.csv) preserve this partition. None is credited as independent agreement or paired absence merely because its difference has an owner.

## Confirmed attribution and its limits

| Owner | Columns | Witness |
| --- | ---: | --- |
| Cut 44 LDG-3346/3347, tickets.yml lines 22926–22936 and 23011–23022 | 129 | [Complete event prices](E:/ledgr-tmp/pin-port-all/prep22/replay/complete_event_prices.csv), each differing event matched on workload, path, run, event and action, with both endpoints equal to their exact replay |
| Cut 52 LDG-3377 line 25692; Cut 54 LDG-3398 lines 27143–27149; Cut 55 LDG-3409 line 28232 | 47 | [Attribute shapes](E:/ledgr-tmp/pin-port-all/prep22/identity/attribute_shapes.csv), complete canonical name vectors, counts, added and removed names with named owners |

The 129 comprise 50 K18 ledger-price, 50 K21 fill-price, 27 K23 trade-price and two K46 ledger-price columns. All differing event keys in those columns have the two-sided exact price witness. Quantity and event construction remain separate questions.
The 47 K81 confirmations establish attribute names and their canonical alphabetical order. They do not establish the compound attribute values.
K79 and K82 retain typed member classes, names and vector order in the leaf evidence. Thirty-one encoded differences have invalid retained codec lengths following earlier capture sanitization. Their full text is retained with `$encoded`, and their typed attribution stays unresolved.
All 20 unavailable columns are in `failures/run`. The current capture lacks diagnostic key `a0-failures-bad/1`. Rejoining the shared rows cannot supply that failed-strategy row. Every missing field stays unavailable, including fields missing on the pin itself.
K83's 52 price and four target witnesses remain valid, but they do not discharge the 22 whole-payload obligations. This pass did not claim a partial numeric witness as a whole-column result.

## Verification and execution

[Input hashes](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/inputs.csv) identify 91 read-only evidence files. The [verifier](pin_parity_34_verify.py) checked the saved partition and hashes and planted defects without expanding the investigation.
[Eight probes](E:/ledgr-tmp/pin-port-all/prep34/checks/final/guards.csv) rejected a changed price, removed endpoint, duplicate key, changed attribute-name witness, two changed refusal classes and two changed union members.
The first column command stopped at a codec parse assertion after 1.307 seconds. A diagnostic parse check took about one second. The corrected first pass retains such encoded differences as unresolved and took 1.428 seconds. Verification took 1.183 seconds.
The baseline is pin 7f65733f against installed integrated 5bec69a3e. No additional product execution, namespace change or store read was needed for these column witnesses. Earlier result CSVs remain historical.
The applicable release-candidate comparison is still mandatory. The commissioned pass has ended with the unresolved list above.
