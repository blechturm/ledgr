# Prepared feature records · WS94 · 2026-12-22

Windows x64, R 4.6.1, DuckDB 2.0.1, TTR 0.24.4. Use the installed
[WS93 build](../ldg3388/README.md) as the before arm. The after arm changes
only R/backtest-runner.R, R/history-features.R, R/run-resume.R,
R/db-schema-current.R and R/experiment-store-schema.R in the package code.

## Reopening without the provider

Run [portable.R](portable.R) via Rscript --vanilla in three fresh processes
with LEDGR_INTERNAL_DEBUG=1. Pass the mode and the same absolute scratch
directory, initially empty. Use separate libraries and synthetic stores.

1. `before` with WS93 first on R_LIBS. Save a real WMA(1) definition.
2. `after` with WS94 first. Run that definition on the same inputs.
   Verify the original schema-131 files refuse without changing bytes.
   Close each schema-132 file, check for no WAL and copy just the file.
3. `read` with R_LIBS unset, R_LIBS_SITE=NULL and R_LIBS_USER pointing to
   a clean library of the WS94 installation and its recursive hard dependencies
   only. Copy the installed package directories returned by
   `tools::package_dependencies("ledgr", db = installed.packages(), recursive = TRUE)`
   plus ledgr, omitting packages in .Library. Check TTR is absent before
   opening. Verify the copied seal, open the run and its eight equity values
   and compare the stored fields exactly. RDS files provide independent
   process inputs and comparison values. Opening uses only the DuckDB file.

Both clocks passed. Engine e8174fc9 became 9f37ab94 and the format
fingerprint changed with schema 132. Saved-sweep format stays at 8.
The identical before and after hash prefixes were

| Clock | Snapshot | Config |
| --- | --- | --- |
| Bar-native | 01a44e68db87 | b72eadb9f91b |
| Declared sessions | ba5c0c404700 | c5979623dcf1 |

A separate call-count control repeated before and after with trace counters
on ledgr_history_compute_feature_series, ledgr_feature_certify and
ledgr_ttr_raw_call in the installed namespaces. Match construction too by
constructing one WMA(1) in the after process before sourcing portable.R.
Each arm made 2 preparations, 6 classifications including admission and
16 raw calls including constructor validation. Without the matching
constructor the after arm made 15 raw calls, since it read the saved
definition. Tracing changes engine identity, so only the untraced creation
runs supply the hashes above. During the provider-free read, error tripwires
on those three functions and ledgr_call_strategy_fn stayed silent.

## What survives

`run_features` records the effective history, canonical comma-separated
OHLCV fields and input carry for each resolved ID. The preparation result
determines native, verified_adapter or custom. Each attempt writes one
batch with the opening transaction. It retains no matrices or functions.
The engine binds the changed preparation function. The downstream
projection into rows affects storage only. The census replacement check
covers 163 bound and 166 excluded helpers.

Join to runs by run_id, then to the definitions in config_json by feature_id.
The config supplies aliases, fingerprints, requested arguments, output,
readiness, history policy and the adapter version at resolution. The installed
environment at registration is in run_provenance.dependency_versions_json.
A verified adapter matched its provider version at preparation. For custom
code the provider-like parameters remain author claims. Preparation records
say nothing about which signals a strategy used.

## Checks

The [schema reference](../../../../tests/testthat/fixtures/persistence-current-format/PROVENANCE.md)
explains all 44 added properties and the count and marker changes.
The state reconstruction test now shadows all 36 tables. Debug-on tests
cover both clocks, concrete and parameterized IDs, a multi-output adapter,
native returns, a custom lookalike with a fictitious version, zero features,
precompute and sweep, transaction rollback, terminal repeats and interrupted
publication at both entry points. The 20 topic files passed 5,112
expectations with no warnings or skips.
Run testthat::test_local with LEDGR_INTERNAL_DEBUG=1 and this filter
(join the lines without spaces). WS95 owns the integrated cut checks.

```text
persistence-|snapshot-open-and-trust|verification-store-and-codebase-gates|state-reconstruction|
snapshot-identity-and-verification|context-(feature-path|strict-features|feature-resolution|ttr-adapter)|
execution-and-feature-identity|strategy-feature-maps|json-feature-map-objects
```
