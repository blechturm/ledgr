# Section 3.5 review probe

Can the reader keep one transaction and still change what the same run key
selects? **Yes.** This is an interleaving probe on the installed release
baseline, with no speed claim or production modification.

From the worktree root on Windows with Rscript on PATH, run

```powershell
Rscript --vanilla dev/spikes/persisted_data_placement/review_3_5/check.R ../ws3-ws9-env/lib-4bbd890d ../ws3-ws9-env/tmp
```

[check.R](check.R) runs [probe.R](probe.R) serially twice with an additional
output directory argument, once with `gut`. It reproduced all four CSVs,
detected the intended difference and checked the package and design file
inventory, sizes and modification times across the runs. Windows x64, R 4.6.1,
DBI 1.3.0, DuckDB 2.0.1, ledgr 0.3.0 at
`4bbd890dea8bb6af5346f38cb29ade6b1a1013da`. Startup warned about C.UTF-8.
The tie probe explicitly set LC_COLLATE to C. No workers or package suite.

- [Transaction](transaction.csv) uses the Stage 3 simulator inputs AAA and
  BBB, Jan 2–12 2024, seed 7, sessions only. The two books have disjoint
  equity at every timestamp (opening cash 1M and 2M). The harness registers
  a borrowed reader using the internal hold mechanism and starts a transaction.
  A trace hook schedules a second connection's SET just before the installed
  equity SELECT. It checks connection identity and transaction ID. No SQL or
  result is replaced. All 18 returned rows are labelled Alpha, nine matching
  each control by time and exact equity. Reset restores nine. This isolates a
  possible statement interleaving, without estimating concurrent incidence
  or claiming the public call normally starts a transaction.
- **Gut** removes byte equality only in the scratch reference. Its exact match
  to the original Alpha equity changes from TRUE to FALSE and its row count
  from 9 to 18 only in the interleaved row. [Controls](controls.csv) records
  the separate refusal with nocase already set at entry and the call counts
  for forced snapshot open after the diagnostic reads.
- [Diagnostics](diagnostics.csv) uses the Stage 3 equal-width declarations
  on a second snapshot. Trace counts observe the installed validator, envelope
  and full hash. The same handle under nocase decodes nine BBBs for nine AAA
  invocations. A separately reopened handle validates cold and does the same.
- [Join](join.csv) records the peer's disabled compression methods around
  listing the file by path. The current safeguard adds Roaring.

Discard the assumption that transaction identity fixes query semantics or
that cold trace validation proves correspondence. Nothing deleted or
demoted in the package. These CSVs record defects, never desired results.
Other engines, worker schedules, repairs and pending M1 code were not tested.
