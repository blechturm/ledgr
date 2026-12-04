# Context reference values

Frozen recorded outputs of pin `7f65733f`, the old engine. The extractor
loads no ledgr and never derives expectations from the installed candidate.
From the repository root, regenerate with:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla dev/pin_reference/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --fifo=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-fifo-live --refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals --topic=context --out=<temporary directory>
```

`dev/pin_reference/pin-reference/context.R` reads only through the core's verified
`pin_gate_table()`, `pin_cut18_case()` and `pin_refusals()`. Every source file and complete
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

The shared accounting checker runs every rule on the retained reference
(LTB-0661) and on both supplied-opening/non-fill cases (LTB-0669). Its lot
rules include opening lots and dispositions as well as fills. LTB-0670 uses
the shared lookahead checker with each scenario's own bars and unchanged
facts; the cutoff is session 6. These closure-built scenarios run uncached
through the shared scenario runner for reference, invariant and lookahead
blocks. Each call builds fresh bars and the same facts; no local frame cache
is kept.

`refusals.csv` contains the complete class chains and literal messages for
`unknown_field`, `retired_feature` and `retired_features`. They were recorded
by executing the independent cases in `dev/test_cut/pin_refusals/context.R`
on the installed pin library, from outside the checkout, using the shared
`capture.R` runner with `--topic=context`, `--repo` naming this checkout,
`--pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f` and
`--out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals`.
The adjacent `context.digest.csv` binds the captured RDS and case source;
the extractor verifies both. No message is copied from source, every case
refuses on the pin, and the candidate matches the pin without accepted
differences. Negative primitive calls need no lookahead run.

The existing duplicate-axis refusal is already captured in cut18. Its
witness uses the fold form, including `ledgr_targets_axis_ok(axis)` and
`axis_attr = list(names = axis)`, under `contract-strategy-outputs`.

The field refusal selection also records seventeen additional retired or
unknown field reads used by the independent context witnesses. Each case
builds the same one-instrument primitive context through `field_context()`
in `dev/test_cut/pin_refusals/context.R`. The twenty-case capture uses the
same installed pin, capture command and verified extractor above. All twenty
cases refuse on the pin; none requires a newer-than-pin fallback. The tests
compare both the complete condition class chain and the literal message.
No numerical run reference or accepted difference was added.
