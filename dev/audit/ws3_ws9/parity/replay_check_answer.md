# Answer to the exact-replay check

Preparation 17, 2026-12-29. Pin 7f65733f; current installed 40343f75. Capture-level injections only. No disposition of parity gaps.

| Item | Status | Result / evidence under E:/ledgr-tmp/pin-port-all/prep17/ |
| --- | --- | --- |
| 1. Fill quantities / opening lots | done; unavailable sides counted | All 235 workloads inventoried from captures and literal port-column/key records. All 57 supplied-quantity workloads: 1,859 ledger + 1,859 reader quantities literally equal; zero opening lots observed there. Across 87 captures: 3,899 equal, 226 different, 61 unavailable quantity occurrences. pin_quantity_comparison.csv; direct/event_rows.csv, event_scope.csv, quantity_port_rows.csv. Fill quantity added to the discrete comparison. |
| 2. K53 reason text | done | 286 nonempty strings directly equal, 62 rebuilt from bars under each rule, 42 both empty. Zero neither equal nor rebuilt. replay/exact_rows.csv. |
| 3. Both missing | done | 1,019 numeric + 42 empty-text pairs counted separately: 1,061 both missing, excluded from exact. |
| 4. Stale targets | done | All 14,645 endpoints read from captured tables on every run, saved inventory checked against them; discrepancies refuse. Injections retain the stale-target refusal and rerun with refreshed table targets. |
| 5. Previously passing fields / lookups | done | complete_event_prices.csv literally checks risk event 4 and cost-chain event 7 prices on both arms; direct/event_rows.csv checks cost-chain event 1 qty. All three injected defects now flagged. Duplicate/unmatched keys and invalid indices refuse, with lookup_injections.csv. |
| 6. Other arm differences | done | Current live-lot re-sum: Cut 44 / LDG-3353. Copied disposition-price round: no independent input established it; no disposition occurs here, so unused branch removed and future dispositions refuse. Intended price owners LDG-3346/3347; no unused rule credited. |
| 7. Locator fields | done | Preserve mixed separator spelling at <recorded location>: overflow 90/90 tables and K54 388/388 tables reproduce under unchanged digest condition. All 650 pin identity occurrences now match; 603 current matches + 47 port effects. All 54+54 fact references join; 23 economic multisets equal. No locator exclusions. |
| 8. Injections | done | All applicable scenarios below flagged. Fee-free risk and no eligible cost-chain two-lot close marked inapplicable. Complete keys, stale refusals and per-comparison flags: injections/injections.csv; helper refusals: injections/lookup_injections.csv. |

The five-class table gives every one of the 118 kinds and 235 workloads one reporting home; it states remaining stored-value, public-path, internal, worker and joint-build gaps explicitly. Arithmetic: 13,298 conditional exact + 286 direct-text + 1,061 both missing = 14,645, zero not established within that inventory.

Injection counts below are replay / complete-event-price / targeted-direct-quantity flags. Both arms are listed separately. Every defect location is retained in the linked CSV; fee deferral uses the first two charged events, lot swap the first eligible partial two-lot close, mark the first held pulse with a next bar, and cash the final row. Previous prices use risk/batch/combo event 4 and cost-chain event 7; quantity uses event 1. These are explicitly located reruns of the reviewer's defect classes, not a claim of identical unspecified scratch edits.

| Workload | Side | Injected defect / where | Flagged by replay / prices / direct, or inapplicable |
| --- | --- | --- | --- |
| s2_sizing_combo | pin | fill +1; event_seq=1; ledger/fill/trade qty | 2 / 0 / 1 |
| s2_sizing_combo | pin | fee delayed one event; event_seq=1->2; fees/cash/intervening equity | 4 / 0 / 0 |
| s2_sizing_combo | pin | next-bar mark; ts_utc=2021-01-07T00:00:00Z;instrument_id=A; equity/positions next close | 2 / 0 / 0 |
| s2_sizing_combo | pin | FIFO lot swap; event_seq=14; swapped first/latest lot; closed fill/trade P&L | 2 / 0 / 0 |
| s2_sizing_combo | pin | previous-bar fill price; event_seq=4; ledger/fill/trade previous-session open | 2 / 3 / 0 |
| s2_sizing_combo | pin | cash +0.01; ts_utc=2021-02-02T00:00:00Z;cash | 1 / 0 / 0 |
| s2_sizing_combo | current | fill +1; event_seq=1; ledger/fill/trade qty | 2 / 0 / 1 |
| s2_sizing_combo | current | fee delayed one event; event_seq=1->2; fees/cash/intervening equity | 4 / 0 / 0 |
| s2_sizing_combo | current | next-bar mark; ts_utc=2021-01-07T00:00:00Z;instrument_id=A; equity/positions next close | 2 / 0 / 0 |
| s2_sizing_combo | current | FIFO lot swap; event_seq=14; swapped first/latest lot; closed fill/trade P&L | 2 / 0 / 0 |
| s2_sizing_combo | current | previous-bar fill price; event_seq=4; ledger/fill/trade previous-session open | 2 / 3 / 0 |
| s2_sizing_combo | current | cash +0.01; ts_utc=2021-02-02T00:00:00Z;cash | 1 / 0 / 0 |
| s2_sizing_risk | pin | fill +1; event_seq=1; ledger/fill/trade qty | 2 / 0 / 1 |
| s2_sizing_risk | pin | fee delayed one event; none | No fee |
| s2_sizing_risk | pin | next-bar mark; ts_utc=2021-01-07T00:00:00Z;instrument_id=A; equity/positions next close | 2 / 0 / 0 |
| s2_sizing_risk | pin | FIFO lot swap; event_seq=14; swapped first/latest lot; closed fill/trade P&L | 2 / 0 / 0 |
| s2_sizing_risk | pin | previous-bar fill price; event_seq=4; ledger/fill/trade previous-session open | 0 / 3 / 0 |
| s2_sizing_risk | pin | cash +0.01; ts_utc=2021-02-02T00:00:00Z;cash | 1 / 0 / 0 |
| s2_sizing_risk | current | fill +1; event_seq=1; ledger/fill/trade qty | 2 / 0 / 1 |
| s2_sizing_risk | current | fee delayed one event; none | No fee |
| s2_sizing_risk | current | next-bar mark; ts_utc=2021-01-07T00:00:00Z;instrument_id=A; equity/positions next close | 2 / 0 / 0 |
| s2_sizing_risk | current | FIFO lot swap; event_seq=14; swapped first/latest lot; closed fill/trade P&L | 2 / 0 / 0 |
| s2_sizing_risk | current | previous-bar fill price; event_seq=4; ledger/fill/trade previous-session open | 0 / 3 / 0 |
| s2_sizing_risk | current | cash +0.01; ts_utc=2021-02-02T00:00:00Z;cash | 1 / 0 / 0 |
| s2_sizing_batch | pin | fill +1; event_seq=1; ledger/fill/trade qty | 2 / 0 / 1 |
| s2_sizing_batch | pin | fee delayed one event; event_seq=1->2; fees/cash/intervening equity | 4 / 0 / 0 |
| s2_sizing_batch | pin | next-bar mark; ts_utc=2021-01-06T00:00:00Z;instrument_id=A; equity/positions next close | 2 / 0 / 0 |
| s2_sizing_batch | pin | FIFO lot swap; event_seq=14; swapped first/latest lot; closed fill/trade P&L | 2 / 0 / 0 |
| s2_sizing_batch | pin | previous-bar fill price; event_seq=4; ledger/fill/trade previous-session open | 2 / 3 / 0 |
| s2_sizing_batch | pin | cash +0.01; ts_utc=2021-02-02T00:00:00Z;cash | 1 / 0 / 0 |
| s2_sizing_batch | current | fill +1; event_seq=1; ledger/fill/trade qty | 2 / 0 / 1 |
| s2_sizing_batch | current | fee delayed one event; event_seq=1->2; fees/cash/intervening equity | 4 / 0 / 0 |
| s2_sizing_batch | current | next-bar mark; ts_utc=2021-01-06T00:00:00Z;instrument_id=A; equity/positions next close | 2 / 0 / 0 |
| s2_sizing_batch | current | FIFO lot swap; event_seq=14; swapped first/latest lot; closed fill/trade P&L | 2 / 0 / 0 |
| s2_sizing_batch | current | previous-bar fill price; event_seq=4; ledger/fill/trade previous-session open | 2 / 3 / 0 |
| s2_sizing_batch | current | cash +0.01; ts_utc=2021-02-02T00:00:00Z;cash | 1 / 0 / 0 |
| s2_cost_chain | pin | fill +1; event_seq=1; ledger/fill/trade qty | 0 / 0 / 1 |
| s2_cost_chain | pin | fee delayed one event; event_seq=1->2; fees/cash/intervening equity | 6 / 0 / 0 |
| s2_cost_chain | pin | next-bar mark; ts_utc=2020-01-16T21:00:00Z;instrument_id=P03; equity/positions next close | 1 / 0 / 0 |
| s2_cost_chain | pin | FIFO lot swap; none | No eligible two-lot close |
| s2_cost_chain | pin | previous-bar fill price; event_seq=7; ledger/fill/trade previous-session open | 0 / 3 / 0 |
| s2_cost_chain | pin | cash +0.01; ts_utc=2021-02-23T21:00:00Z;cash | 1 / 0 / 0 |
| s2_cost_chain | current | fill +1; event_seq=1; ledger/fill/trade qty | 609 / 0 / 1 |
| s2_cost_chain | current | fee delayed one event; event_seq=1->2; fees/cash/intervening equity | 6 / 0 / 0 |
| s2_cost_chain | current | next-bar mark; ts_utc=2020-01-16T21:00:00Z;instrument_id=P03; equity/positions next close | 1 / 0 / 0 |
| s2_cost_chain | current | FIFO lot swap; none | No eligible two-lot close |
| s2_cost_chain | current | previous-bar fill price; event_seq=7; ledger/fill/trade previous-session open | 0 / 3 / 0 |
| s2_cost_chain | current | cash +0.01; ts_utc=2021-02-23T21:00:00Z;cash | 1 / 0 / 0 |

The three formerly passing fields are included on both sides: risk previous-price event 4, cost-chain previous-price event 7, and cost-chain quantity event 1. Earlier outputs other than maintainer_table.md are unchanged; scripts were corrected in place. No commit was made.
