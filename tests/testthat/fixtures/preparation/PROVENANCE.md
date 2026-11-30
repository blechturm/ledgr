# Preparation reference values

Frozen outputs of the old engine at pin `7f65733f`, never regenerated with
ledgr under test. From a neutral directory, extract with:

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla C:/Users/maxth/ledgr-wt/ws52-b/tools/extract-pin-reference.R --pin=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f --topic=preparation
```

`tools/pin-reference/preparation.R` uses only the extractor's verified
reader. Before writing, the extractor checks the source file against
`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` and each complete
selected table against `oracle_tables.csv`. It loads no ledgr.

Source: `gate/witness_surface_seeded.rds`, SHA-256
`69e2f12088570d6f790cb0b9c7879b07911a0bcbfc0a3329c09dc6a7f7009b47`,
path `run`. Inputs are `lw_witness_db()`, `lw_surface_strategy()` and
`lw_surface_exp()` in `dev/lean_core/parity/loop_workloads.R`: 14 daily
wave bars, A/B/C, opening cash 5000, zero costs, SMA(3)/SMA(5), run
`lw-surface-seeded`, seed 5. The self-contained scenario
`ledgr_test_references$context_surface` repeats these inputs. The original
`params$k %||% 1` is spelled as 1 because this recorded run supplies no k.
The shared fixture `context_wave` supplies the identical sealed bars.

| File | Selection from the frozen record |
| --- | --- |
| `feature-columns.csv` | `run_diagnostics`: strategy_intent rows whose reasons contain `#`; first digest group, semicolon fields 16/17, the fast alias and concrete sma_5 vectors, with their timestamp. These are the five recorded read-bearing intents, including warmup and later valid values. Other return forms carry no read-bearing intent and are not inferred. |
| `surface-fills.csv` | `fills`: all 32 rows; event_seq, ts_utc, instrument_id, side, qty, price, fee, realized_pnl, action. |
| `surface-equity.csv` | `equity_curve`: all 14 rows; ts_utc, cash, positions_value, equity. |

Canonical form is the pin's recorded text: doubles `%.17g`, ISO 8601 UTC
times and unquoted NA. No tolerance, recomputed expectation or rounding.
The embedded vector digests retain their original spelling and names.

Accepted differences: none in these selected tables or cells.
`dev/lean_core/parity/evidence/ldg3292/o1_final/accepted.csv` has only
`runs` and `run_telemetry` changes for this workload (execution-mode
removal, rule-6 identity, paths and schema). Neither table is selected.
`o1_final/check_d0.csv` and `check_d1.csv` record the selected source tables
as IDENTICAL. No transformation is applied.

The alias-ownership negative case uses hand-built primitives and attempts
to contaminate one context with a second resolver and a mutated returned
column. Its oracle is isolation of those primitives, not a new numerical
reference run. Unconverted history, inspection and certification scopes
remain explicitly retained in `dev/test_cut/ws52/mapping/preparation.csv`.
