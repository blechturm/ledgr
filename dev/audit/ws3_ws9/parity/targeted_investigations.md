# Preparation 31 · targeted parity investigations

Pin 7f65733f against installed 5bec69a3e. Counts apply to the named keys only. Repeated projections and witnesses overlap.
The tables distinguish actual value agreements from paired absences. A missing side is unavailable. Times are elapsed seconds including process startup.
No additional unowned change appeared in these checks. The applicable release-candidate comparison is still mandatory.

Reviewer's note (WS3/WS9, 2026-12-30). I accept the five results as
attributions with the limits the sections state. For section 1 I checked
the endpoint record myself: 278 rows, 139 per build, every one reproduced
to the last printed digit, so the 139 downstream values now have an owner
(Cut 44, LDG-3346 and LDG-3347). Two limits stay open and are not
agreement: the training events of section 1 are inferred from the fixed
targets, not read from a ledger, and 3,225 integrated endpoints per reader
field in section 4 are unavailable. The evidence files are local; an
independent check has not yet been made.

## 1. Walk-forward arithmetic

The [replay](pin_parity_31_walk.R) extends `pin_exact_replay.R` in memory. It loads no ledgr namespace. It reads the [139 frozen differences](E:/ledgr-tmp/pin-port-all/prep23/review-2/walk/downstream.csv) only for keys and endpoint checks.
Both arms use the fixture bars, cash 5,000, a 10 bps spread, a fixed fee of 1 and a 5 bps notional fee. The pin rounds at import and booking. The fee uses the transformed price before booking.
The test ledger gives two buys. The next fold receives closing cash and each lot's total basis divided by quantity. Its opening positions have no new fee. Decision marks price exposure. The 0.4 weight cap never binds.
Training stored scores without ledgers. The two fixed targets imply buys of 2 and 1 or 6 and 3 at the second open of each training window. The calculation uses that pattern and the recorded fold boundaries. It does not independently verify training events.
Sources are `7f65733f:dev/lean_core/parity/loop_workloads_slice5.R:287-310`, `loop_workloads_slice2.R:38-39`, `R/fold-engine.R:1571-1582` and `R/walk-forward.R:1229-1232`.

| Pin against integrated | Agree | Both missing | Attributed | Unavailable | Untested | Not reproduced |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [Downstream fields](E:/ledgr-tmp/pin-port-all/prep31/1/single/keyed_values.csv) | 0 | 0 | 139 | 0 | 0 | 0 |

[Both sides](E:/ledgr-tmp/pin-port-all/prep31/1/single/endpoints.csv) reproduced 139/139 literally. These comprise 39 equity fields, four ledger fields, 60 reconciliation fields and 36 metrics. Cut 44 LDG-3346/3347 owns the price changes (tickets.yml lines 22926–22936 and 23011–23022).
The first run took 0.799 s. Its fee probe changed both fees. The final run took 1.028 s and changed just the first fee. A changed [open](E:/ledgr-tmp/pin-port-all/prep31/1/single/price.csv), [quantity](E:/ledgr-tmp/pin-port-all/prep31/1/single/quantity.csv) and [fee](E:/ledgr-tmp/pin-port-all/prep31/1/single/fee.csv) broke 85, 113 and 64 integrated endpoint checks respectively.

## 2. Execution seeds

The [seed check](pin_parity_31_seeds.R) used the original public walk-forward recipe, master seed 3 and the existing explicit fold-list constructor in separate installed sessions. The pin took 4.405 s and integrated took 4.128 s.
I checked the [15 original table digests](E:/ledgr-tmp/pin-port-all/prep31/2/pin/digest.csv) against preparation 23. The regenerated pin score table also matched its full digest. No other regenerated pin outcome supplied evidence.
Each build regenerated four training and two test seeds. The checks use each build's own candidate key, fold, role and metric. Cross-build joins use authored training settings and the selected test run per fold.

| Pin against integrated | Agree | Both missing | Attributed | Unavailable | Untested | Not reproduced |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [Pin](E:/ledgr-tmp/pin-port-all/prep31/2/pin/draws.csv) and [integrated](E:/ledgr-tmp/pin-port-all/prep31/2/integrated/draws.csv) draws | 0 | 0 | 6 | 0 | 0 | 0 |
| [Repeated score fields](E:/ledgr-tmp/pin-port-all/prep31/3/run/seed_join.csv) | 0 | 0 | 54 | 0 | 0 | 0 |

[Pin fields](E:/ledgr-tmp/pin-port-all/prep31/2/pin/fields.csv) and [integrated fields](E:/ledgr-tmp/pin-port-all/prep31/2/integrated/fields.csv) each reproduced 54/54. A seed increased by one failed both [pin](E:/ledgr-tmp/pin-port-all/prep31/2/pin/guard.csv) and [integrated](E:/ledgr-tmp/pin-port-all/prep31/2/integrated/guard.csv) checks.
The pin uses the unseeded candidate key. Cut 52 LDG-3378, `36d210b87`, switched to parameter coordinates (tickets.yml lines 25843–25846). Cut 54 LDG-3394/3398, `b41c7aeea`, uses the two admitted fingerprints with fold and role (lines 26892 and 27143–27149).
This replaces the provisional seed attribution. All 233 comparison 3 differences now have evidence, including the 40 previously demonstrated prices. The recorded strategy draws no randomness.

## 3. K83 diagnostic leaves

The [leaf check](pin_parity_31_leaves.py) took 0.289 s including the seed join. It matched preparation 18 by workload, path, candidate and diagnostic sequence. It excluded exactly the [26 worker prices](E:/ledgr-tmp/pin-port-all/prep23/4/comparison/price_sources.csv) already traced.

| [Newly traced leaves](E:/ledgr-tmp/pin-port-all/prep31/3/run/keyed_values.csv) | Agree | Both missing | Attributed | Unavailable | Untested | Not reproduced |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Prices | 0 | 0 | 26 | 0 | 0 | 0 |
| Target and target after risk | 0 | 0 | 4 | 0 | 0 | 0 |

Fourteen `s3_missing_sweep` and twelve `fe_declared` prices use the last nonmissing close at or before the decision. Pin import rounded to eight decimals. Integrated retained the input double (Cut 44 LDG-3346, tickets.yml lines 22926–22936).
In both `dense_risk_features` paths, sequence 32 is the final no-fill for AAA. Both target leaves match the corresponding recorded tight decision at sequence 30 by instrument and time. The committed decision is a separate witness.
Each side gives exactly `min(30, 0.3 * equity / 108)` with its own equity. See [K35 replay](E:/ledgr-tmp/pin-port-all/prep22/replay/pin.csv), Cut 44 LDG-3346/3347, line 13041.
[Changed price and target](E:/ledgr-tmp/pin-port-all/prep31/3/run/guards.csv) failed the source checks. All 52 prices and four targets have witnesses. Whole payload attribution remains separate.

## 4. K3 and K4 equity readers

The [reader check](pin_parity_31_readers.R) evaluated the installed [pin](E:/ledgr-tmp/pin-port-all/prep31/4/pin/reader.csv) and [integrated](E:/ledgr-tmp/pin-port-all/prep31/4/integrated/reader.csv) projection expressions on equity ordered by workload, run and UTC time. It verified the stored pin table digests. It made no synthetic handles or private calls.
Each reader computes the cumulative maximum and divides equity by that maximum before subtracting one (LDG-302, historical tickets line 938, both `R/backtest-results.R:287-289`). This checks projection logic only where live handles are unavailable.
The 5,017 original inputs gain ten rows from the four openings. The 20 final restart rows were already included. The [join](pin_parity_31_projections.py) checked actual retained integrated returns against projections on their own equity and separately compared both projections on identical pin inputs.

| [Keyed fields](E:/ledgr-tmp/pin-port-all/prep31/4/join/keyed_values.csv) | Agree | Both missing | Attributed | Unavailable | Untested | Not reproduced |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Same pin input, K3 | 5,027 | 0 | 0 | 0 | 0 | 0 |
| Same pin input, K4 | 5,027 | 0 | 0 | 0 | 0 | 0 |
| Own inputs, K3 | 540 | 0 | 1,262 | 3,225 | 0 | 0 |
| Own inputs, K4 | 675 | 0 | 1,127 | 3,225 | 0 | 0 |

All 1,802 retained outputs per field matched the integrated rule. Each differing prefix contains a [previously attributed equity input](E:/ledgr-tmp/pin-port-all/prep22/stored/keyed_values.csv) under Cut 44 LDG-3346/3347, line 13041. Missing current outputs earn no credit.
Pin took 6.318 s, integrated 1.360 s and the join 0.398 s. [Guards](E:/ledgr-tmp/pin-port-all/prep31/4/join/guards.csv) detected a substitution, removal and duplicate.

## 5. K115, K117 and K118 labels

The [grid check](pin_parity_31_labels.R) used public constructors on `feature_bridge.R:207-208` for the pin and `loop_workloads_features.R:30-31` for integrated. The first pin lookup stopped before construction at 0.586 s because its assignment was nested. Reading just the grid expression took 0.564 s. Integrated took 0.613 s.
The [pin labels](E:/ledgr-tmp/pin-port-all/prep31/5/pin-grid/generated.csv) join feature and strategy labels. [Integrated](E:/ledgr-tmp/pin-port-all/prep31/5/integrated/generated.csv) uses c plus seven pair-hash digits for these settings (Cut 58 LDG-3437, `67690c1ee`, tickets.yml lines 29276–29300).
The [join](pin_parity_31_join.py) took 0.364 s. It used the regenerated label on each side to recover the typed RSI, band and strategy settings. Returns join by settings and time. Trades join by settings and both sequences. Grid row is only a compared field.
[Pin digests](E:/ledgr-tmp/pin-port-all/prep31/5/pin-grid/recorded_digests.csv) cover all 32 original tables. Both feature workloads have implicit and reuse paths with one and two workers. No sweep was rerun for labels.

| [Keyed fields](E:/ledgr-tmp/pin-port-all/prep31/5/join/keyed_values.csv) | Agree | Both missing | Attributed | Unavailable | Untested | Not reproduced |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| K115 sweep labels | 0 | 0 | 16 | 0 | 0 | 0 |
| K117 return labels | 0 | 0 | 360 | 0 | 0 | 0 |
| K118 trade labels | 0 | 0 | 340 | 0 | 0 | 0 |
| Other return fields | 752 | 16 | 672 | 0 | 0 | 0 |
| Other trade fields | 1,724 | 0 | 316 | 0 | 0 | 0 |

All 716 label occurrences matched their own generated identities. The 988 economic differences match [existing exact replay](E:/ledgr-tmp/pin-port-all/prep22/replay/pin.csv) at both endpoints under Cut 44, line 13041. The same current fields were present on 40343f75.
[Guards](E:/ledgr-tmp/pin-port-all/prep31/5/join/guards.csv) caught an unknown label, a duplicate, a missing key and a changed P&L.
