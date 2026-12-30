# Two visible parity differences
**A. The integrated order is correct.** At `s4_acq_held/run`, `ledger_events.price` for `(s4-s4_acq_held, 5)` changed from 21 (B) to 10.5 (A).
Cut 57 deliberately reordered simultaneous actions. The same dispositions and dividends posted on both builds. That change explains both cash-delta columns too.

**B. The integrated target is correct.** At `dense_risk_features/run`, `run_diagnostics.target` for `(a0-dense_risk_features-loose, 14)` changed from -5 to 0.
Cut 54 changed the candidate seed, so the strategy held zero BBB on January 4. Both post-risk targets are zero. Cut 44's fill prices explain the three tight execution differences.

Values below run from pin `7f65733f` to integrated `5bec69a3e`. Differences are integrated minus pin, using the recorded doubles.

## A. Same events in a different order

`e8287b3bd` changed `ledgr_corporate_action_rows()` in `R/corporate-action-settlement.R:1-17`. The pin sorts by entitlement time then stored fact ID.
Integrated sorts within the due stage and pulse by entitlement, parent ID in byte order, subtype and economic terms, with fact ID last. Both posting functions keep that order.
Cut 57 WS111 LDG-3419 implements the change. LDG-3417 and LDG-3426 qualify it (`tickets.yml:12080-12086,28909-28915,29273-29280`).
`contracts.md#economic-posting-order` (1445-1450) binds `cut57_design.md` §3. Both groups tie on entitlement and have distinct parents, so parent ID decides.

The pin's `dev/lean_core/parity/loop_workloads_slice4.R` defines `s4_acq_facts`, `s4_facts_closes`, `s4_acq_held` and `s4_mixed`.
Four opening positions precede two dispositions at 2020-01-05T16:00:00Z. Pin B's `fact_7be5…` precedes A's `fact_c1c1…`. Integrated puts A before B even though its `fact_f642…` sorts after B's `fact_c791…`.
Both `R/terminal-outcomes.R` versions use the permissible mark in `ledgr_terminal_resolve_scheduled()` (`#contract-availability-valuation`, 1970-1978).
The current closes give A = 10 + 5/10 = 10.5 and B = 20 + 5/5 = 21. Each disposition credits 10 units × mark with zero fee, giving 105 and 210.

| ledger_events key (run_id, event_seq) | K46 price (change) | K19 cash_delta (change) |
|---|---|---|
| s4-s4_acq_held, 5 | 21 → 10.5 (−10.5) | 210 → 105 (−105) |
| s4-s4_acq_held, 6 | 10.5 → 21 (+10.5) | 105 → 210 (+105) |

In `s4_dividend_mixed/run`, run `s4-s4_dividend_mixed`, the eight credits at 2020-01-03T16:00:00Z occupy events 10–17 after eight openings and the M6 fill.
Pin fact ID prefixes after `fact_` are 1b18, 1da8, 1e72, a847, aeac, b848, d2f0, d434, giving M4, M1, M6, M3, M2, M8, M7, M5. Integrated gives M1 through M8.
Each Mk has 10 entitled units, including M6 before its sale. Both builds credit 10 × (k/10) = k. The block totals 36 on each.
K19 cash_delta at events 10–17 goes from (4,1,6,3,2,8,7,5) to (1,2,3,4,5,6,7,8). Changes in sequence are (−3,+1,−3,+1,+3,−2,0,+3). Only event 16 stays fixed in this block.

## B. The authored seed and feature branches

Pin `dev/lean_core/parity/loop_parity.R` calls `a0_run_workload` in `dev/bench/v0_2_3_output_freeze/lib.R`. It and `pin_port_all_adapters.R:50-53` pass the sweep execution seed to the run.
`fixtures.R:55-76` sets master seed 77, empty feature parameters and (qty, qty_b, cap) = (30, −5, 0.6) loose or (30, 40, 0.3) tight.
Pin `R/sweep.R` and `R/rng.R:21-31` hash canonical JSON of base_seed and salt (run_id = candidate label, params = feature_params and strategy_params).
Weighting the first six 6-hex-digit SHA-256 chunks by 1, 17, 257, 4099, 65537, 104729 gives 1478138463310 loose and 2170194733267 tight.
`b41c7aeea` (Cut 54 LDG-3394/3398, `tickets.yml:27381,27629-27652`) replaces this with candidate rule 1 (`#contract-native-parameter-identity`, 2594-2597).
`R/identity-encoding.R:7-20,69-80` hashes the XDR v2 body of (ledgr.candidate_seed, 1L, sweep, 77L, NULL, NULL, strategy fingerprint, feature fingerprint).
The first four bytes give unsigned 1789470331 and 3018918731. Reducing each build's numbers modulo 2147483647 then adding 1 reproduces loose 669714175 → 1789470332 and tight 1236249798 → 871435085.
Both `R/rng.R` versions use pulse rule 2, `fmix32(fmix32(seed) XOR pulse) mod 2147483647 + 1` (`#contract-strategy-reproducibility`, 3132-3141). Pulse 1 is January 1.
Loose BBB starts flat. Even pulse seeds request −5 and odd seeds keep zero. Long-only applies max(0, request). Both decision fields retain the request (`#contract-persistence-fold-evidence`, 2255-2274).
These are all K32/K34 loose keys and the same K38/K40 decision keys for `a0-dense_risk_features-loose`, BBB, at midnight UTC in January 2020.

| diagnostic_seq | Day | Pulse seed, pin → integrated | target and target_before_risk (change) |
|---|---|---|---|
| 3 | 1 | 1816908975 → 1720286744 | 0 → −5 (−5) |
| 7 | 2 | 953188059 → 2034312188 | 0 → −5 (−5) |
| 14 | 4 | 1786797726 → 1243599073 | −5 → 0 (+5) |
| 18 | 5 | 491291254 → 693842369 | −5 → 0 (+5) |
| 25 | 7 | 381152458 → 2120423757 | −5 → 0 (+5) |

For `a0-dense_risk_features-tight`, BBB requests 0 then 40 and stays at 40 on both builds. AAA closes 100,102,103,102,105,107,106,108 beat the three-close mean only on days 3,5,6,8, requesting 30.
Execution rows use min(30, 0.3 × equity / close) on days 5,6,8 (`R/risk-model.R` pin 437, integrated 426). Replaying cash from 10000 and marking recorded holdings reproduced both equity paths.
At ledger event 4, 102 × (1 + 10/20000) books at 102.051 rounded to eight places versus 102.05099999999999 unrounded. Cut 44 LDG-3347, `aa2b7902e`, removed rounding (`R/cost-model.R`, `#contract-execution-cost-model`).
K32 diagnostic 20 at close 105 gives equity 10480.657499999998 → 10480.657499999999 and target 29.944735714285706 → 29.944735714285713 (+2⁻⁴⁷).
Diagnostic 24 at 107 gives equity 10559.055456639282 → 10559.055456639286 and target 29.604828383100791 → 29.604828383100799 (+2⁻⁴⁷).
Diagnostic 32 at 108 gives equity 10626.703701869959 → 10626.703701869961 and target 29.518621394083219 → 29.518621394083222 (+2⁻⁴⁸).

Evidence under `E:/ledgr-tmp/pin-port-all/` uses `prep22/capture/*_tables.json`, `prep34/columns/verified/leaves.csv` and `prep34/second/report-verified/{unresolved,numeric_cells}.csv` IDs 10,11,13,14,272–274. Ticket lines refer to `origin/integration/v0.3.0`, contracts to integrated.
