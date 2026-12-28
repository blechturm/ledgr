# Terminal-fixture migration probe
ledgr 0.3.0; R 4.6.1
release tip: 4168ab82

## 1. Names the fixture and its helpers call
- ledgr_snapshot_from_df: exported=TRUE defined=TRUE
- ledgr_facts: exported=TRUE defined=TRUE
- ledgr_facts_sessions: exported=TRUE defined=TRUE
- ledgr_facts_lifetime: exported=TRUE defined=TRUE
- ledgr_snapshot_close: exported=TRUE defined=TRUE
- ledgr_target_rebalance: exported=TRUE defined=TRUE
- ledgr_experiment: exported=TRUE defined=TRUE
- ledgr_opening: exported=TRUE defined=TRUE
- ledgr_valuation_stale: exported=TRUE defined=TRUE
- ledgr_corporate_actions: exported=TRUE defined=TRUE
- ledgr_cost_zero: exported=TRUE defined=TRUE
- ledgr_run_info: exported=TRUE defined=TRUE
- ledgr_results: exported=TRUE defined=TRUE
- ledgr_run: exported=TRUE defined=TRUE
- ledgr_run_open: exported=TRUE defined=TRUE
- ledgr_snapshot_info: exported=TRUE defined=TRUE
- ledgr_valuation_summary: exported=FALSE defined=FALSE
- ledgr_corporate_action_summary: exported=FALSE defined=FALSE
- ledgr_result_assumption_warning (internal): defined=TRUE
- ledgr_snapshot_connection (internal): defined=TRUE
- ledgr_diagnostic_decode (internal): defined=TRUE
- ledgr_backtest_valuation (internal): defined=TRUE
- ledgr_backtest_corporate_actions (internal): defined=TRUE
- ledgr_target_rebalance formals: ctx, weights, keep, index_leavers, invest_fraction, capital_base

## 2. Producer source
- ledgr_valuation_summary at 29152b8c^ vs installed ledgr_backtest_valuation: formals and body identical = TRUE
- ledgr_corporate_action_summary at 29152b8c^ vs installed ledgr_backtest_corporate_actions: formals and body identical = TRUE

## 3. Fixture flow on the installed release
- strategy as written admitted: FALSE; refused with class ledgr_strategy_tier3: Strategy preflight classified this strategy as tier_3, so ledgr will not execute it. Reason: Direct workspace or option access: getOption Use params for research settings. Move external values into `params`, qualify package calls with `pkg::fn()`, or use ledgr's exported helpers. There is no force override on `ledgr_run()` or `ledgr_sweep()`.
- straight and reopened captures identical (fixture line 159): TRUE
- interrupt caught: TRUE; status FAILED; error_msg "Run interrupted before completion."; completion_evidence_available FALSE
- diagnostic trace rows after rollback: 0
- partial rows in ledger_events: 0
- partial rows in equity_curve: 0
- partial rows in run_completion: 0
- equity columns: run_id, ts_utc, equity, cash, positions_value, running_max, drawdown
- straight vs resumed, fixture comparable() as written (line 190): FALSE
- straight vs resumed, comparable() also dropping equity$run_id: TRUE
- columns the fixture reads: ledger has event_type, instrument_id, side, ts_utc, qty, price, position_delta, cash_delta, event_id, event_seq, run_id; diagnostics has stage, outcome, reason_code, instrument_id, ts_utc, quantity, run_id

## 4. Old export against summary(bt, what = ) on the same handle
- straight: valuation identical TRUE; actions identical TRUE; warning identical TRUE; fixture-normalized fields identical TRUE
- reopened: valuation identical TRUE; actions identical TRUE; warning identical TRUE; fixture-normalized fields identical TRUE
- resumed: valuation identical TRUE; actions identical TRUE; warning identical TRUE; fixture-normalized fields identical TRUE

Valuation value: class ledgr_valuation_summary/list; 26 fields.
| field the fixture reads | type | length | value |
| --- | --- | --- | --- |
| valuation_state | character | 1 | frozen |
| stale_instrument_sessions | integer | 1 | 13 |
| frozen_instrument_sessions | integer | 1 | 14 |
| frozen_instruments | integer | 1 | 3 |
| longest_freeze_sessions | integer | 1 | 8 |
| max_frozen_gross_value | double | 1 | 142478.5142 |
| max_frozen_equity_weight | double | 1 | 0.161714123819 |
| frozen_at_end_count | integer | 1 | 1 |
| frozen_at_end_value | double | 1 | 142478.5142 |
| frozen_at_end_weight | double | 1 | 0.160370873019 |
| total_return | double | 1 | -0.1115686314 |
| total_return_if_frozen_worthless | double | 1 | -0.2540471456 |

Actions value: class ledgr_corporate_action_summary/list; terminal_outcomes class tbl_df/tbl/data.frame, 3 rows.
| column the fixture reads | type |
| --- | --- |
| instrument_id | character |
| source | character |
| terminal_event | character |
| choice | character |
| assumption_label | character |
| price | double |
| quantity | double |
| proceeds | double |

Normalized terminal outcomes (straight):
    T10|lifetime_terminal|bankruptcy|write_off|default: assumed worthless|0|2582|0
    T15|lifetime_terminal|acquisition|last_mark|declared: last observed mark|39.0048|3158|123177.1584
    T20|lifetime_terminal|merger|last_permissible|default: last permissible mark|55.0157|2273|125050.6861
Warning lines: 7
