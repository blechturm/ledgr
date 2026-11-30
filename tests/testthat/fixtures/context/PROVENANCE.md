# Context reference values

Frozen recorded outputs of pin `7f65733f`, the old engine. The extractor
loads no ledgr and never derives expectations from the installed candidate:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla C:/Users/maxth/ledgr-wt/ws52-b/tools/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --topic=context
```

`tools/pin-reference/context.R` reads only through the core's verified
`pin_gate_table()` and `pin_cut18_case()`. Every source file and complete
selected source record is checked against the SHA-256 manifests
`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` and
`oracle_tables.csv` before any output is written.

| Files | Source and selection |
| --- | --- |
| `retained-reads.csv` | `gate/witness_retained_context.rds`, SHA-256 `276b79ba8a26252fba5213a5ec7f7bedde5434ac71e6cb705d2088062f808d27`, `run/run_diagnostics`: all 14 strategy_intent rows, timestamp and reasons. The digest includes reads of contexts retained at pulses 1 and 4, with forced and previously unforced bars, features, cash, positions, declared state, targets and entry facts. |
| `retained-fills.csv`, `retained-equity.csv` | Same source, `run/fills` (all 25 rows, nine economic columns) and `run/equity_curve` (all 14 rows, four public cash/value columns). |
| `s4_moves_growth-diagnostics.csv`, `s4_moves_growth-ledger.csv` | `gate/s4_moves_growth.rds`, SHA-256 `9ce729075e6c6487ba303ed4dd19c2b8618750162994ad5e503bb45b2e08ba8e`, `run/run_diagnostics` (92 rows, 12 quantity/order columns), `run/ledger_events` (17 rows, ten accounting columns). Eight non-fill dispositions over six pulses cross the initial move-buffer capacity of 4; preceding and following implicit holds must retain the installed quantities. |
| `s4_acq_fills-diagnostics.csv`, `s4_acq_fills-ledger.csv` | `gate/s4_acq_fills.rds`, SHA-256 `fe67ba87ea4c2ab0c3d78259a504448a431b225bd7890e5bbda43756146bbf64`, same tables/projections (63 and 4 rows). A starts with 10, targets 14 on day 2, is acquired on day 5, and B targets 5 on day 6. Holds span both fills and the non-fill close. |
| `duplicate-axis-refusal.csv` | `cut18/cut18_pin.rds`, SHA-256 `4a24acc9a7364495d097b0e4b024fb5763dedacada1431a1ea05061601c2c802`, `R3\|helper_axis_invalid`: complete class vector and literal condition message. |

Inputs repeat `lw_retained_strategy()` and `witness_retained_context` in
`dev/lean_core/parity/loop_workloads.R` (run lw-retained, seed 12), and
`s4_moves_run()` / `s4_acq_fills` in `loop_workloads_slice4.R` (s4-prefixed
run IDs, seed 21). The cached retained scenario is self-contained and uses
the shared `witness_daily` fixture. The two odd-input non-fill cases build
their own declared-session snapshots in the block; they are not named
fixtures. Their perturbations change only post-cutoff OHLC values.

Canonical form: all cells text, doubles `%.17g`, UTC timestamps ISO 8601,
missing values unquoted NA. Pin order is preserved. No tolerance is used.

Accepted differences: none in any selected output. The three gate
workloads' `o1_final/accepted.csv` rows affect only `runs` and
`run_telemetry` (execution mode, rule-6 identity, paths, schema), which are
not selected. `o1_final/check_d0.csv` and `check_d1.csv` mark the selected
source tables IDENTICAL. `R3|helper_axis_invalid` has no accepted row in
`o4_final/accepted_cut18.csv`; its class/message are unchanged. No
transformation is applied, including at publication bounds 1 and 65536.

The module ownership witness repeats those eight non-fill closes and adds
a literal reopening of instrument 1 to 10, then a close to zero. This
crosses both move capacities (4 and 8), while ten eight-instrument contexts
cross capacities 32 and 64. These added primitive operations are a negative
growth-isolation witness, not additional recorded pin values.

The shared accounting checker runs completely on the retained reference.
On supplied-opening/non-fill cases its fill-only lot rules do not apply:
they assume every position change has a fill leg. Those cases run its
cash/fee rules and compare the complete economic ledger and all selected
diagnostic quantities with the independent pin. They also check the full
earlier decision/economic prefix after halving future bars. This is an
explicit limitation of the shared lot checker, not evidence of a product
defect or permission to retire broader lot/continuity assertions.
