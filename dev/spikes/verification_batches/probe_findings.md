# WS113 verification experiments

[Probe](probe.R) with the installed setup patch at 5359b7d3, Windows R
4.6.1 and DuckDB 2.0.1. A 20,001-bar store gave identical roots at
10k and 400k batch sizes. NaN volume refused as
`ledgr_snapshot_hash_encoding_invalid`. Simultaneous non-finite volume
and fractional time refused as `ledgr_snapshot_hash_invalid_timestamp`.
The installed predicates separate time from numbers. Lifetime has one
text key and 24 projected fields. The earlier [held profiles](../../bench/cut57/README.md#ws113-focused-diagnostics)
isolate numeric checks and wide windows.

## Two independent comparisons

1. Can checking bar numbers in the ordered encoder reduce combined
   count and encoding time on W1? Prerequisite satisfied by separate
   predicates. Keep the time scan before boundary planning, including
   fractional and infinite endpoints. Keep the ordinary path when key
   proof fails or the section is small. Stop if bad numbers can pass,
   refusal precedence changes or any block changes.
2. Can numbering only lifetime keys before joining their payload reduce
   the 800k section cost? The installed unique key is sufficient for the
   join. Compare against identical rows in both physical orders with
   sparse and populated values. Stop if counts, positions or bytes differ.

A direction needs repeatable component savings on the intended inputs
without a material loss on the other tested shapes to recommend adoption.
No gate, change of grammar, caller settings, persistent layout or production
code. These components do not reach research iteration or end-to-end clocks.
