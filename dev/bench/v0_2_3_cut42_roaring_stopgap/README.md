# Cut 42 evidence: stopgap for the DuckDB Roaring storage fault (LDG-3338)

Windows R 4.6.1, duckdb R package 2.0.1, DBI 1.3.0. Product commit
`5b3e6b79` on the Cut 41 branch (the Cut 41 candidate `81dee06b` plus this
change). The same change on the release build is B, `0b2525b1` (`fb4b2113`
plus the cherry-picked product commit). Counts and sizes only; raw rows, logs
and stores are private and stay on the maintainer's machine.

## The change

`ledgr_store_open()` executes one statement on the connection it has just
opened, after its cleanup handler is registered and before the store is
created or checked:

```sql
SET disabled_compression_methods = concat_ws(',',
  nullif(current_setting('disabled_compression_methods'), ''), 'roaring')
```

At `5b3e6b79`, `R/store-gate.R` is the only changed file under `R/`; the
final tree also includes `131f0c71`'s formatting-only correction to
`R/fold-loop.R`, disclosed below. `inst/design/contracts.md` gains the
accepted sentence in `contract-persistence-connections`,
`tests/testthat/test-persistence-connections.R` two expectations and one
small reader of the setting, and `NEWS.md` one entry.

`ledgr_store_open()` is the only place under `R/` that opens a file
database: it is the only caller of `ledgr_open_duckdb_with_retry()`, which
also returns a joined caller instance. The two other drivers
(`R/csv-utils.R`, `R/db-schema-validate.R`) are in-memory, and the one
`ATTACH` (`R/snapshot-source.R`) is read-only.

## The two expectations

`test-persistence-connections.R`, 6 tests and 29 expectations, passes on the
candidate. `fault42.R` (scratch) patches the loaded namespace and runs the
file; no fault is kept.

| Product statement | Failed tests |
| --- | --- |
| as committed | none |
| removed | the owned-connection case and the joined case, one expectation each |
| replaced by the literal `SET ... = 'roaring'` | the joined case, one expectation |

The joined case sets the caller's exclusion to RLE before the run and reads
`rle, roaring` from the caller's connection after ledgr has closed.

## Exact outputs and identity

Cut 34's method on Cut 41's six cells, between `81dee06b` and `5b3e6b79`:
two runs of the first and one of the second per cell in fresh processes, one
digest per stored column and per public result column.

| Cell | Columns compared exactly | Excluded as unstable between the two runs of the first build |
| --- | --- | --- |
| scheduled full-history run | 191 of 195 | three timestamps, elapsed seconds |
| short-window run | 191 of 195 | the same |
| dense run | 191 of 195 | the same |
| short-window sweep | 32 of 34 | `t_engine`, `t_results` |
| dense sweep | 33 of 34 | `t_engine` |
| unscheduled full-history run | 191 of 195 | three timestamps, elapsed seconds |

The first attempt at the sixth cell stopped in its first run of `81dee06b`,
the build without the setting, with the Roaring error itself. The comparison
was restarted and resumed at that cell; no run of the candidate failed.

`ledgr_feature_engine_version()` is `ecf366fe` and
`ledgr_store_current_fingerprint()` is the same string on both builds.

## Store size and compression inventory

Each working store after the run, closed and checkpointed, read by
`inventory.R` in a fresh process. "Inherited" are the three Roaring segments
the registered Sharadar input already holds in
`snapshot_equity_corporate_actions`; the setting does not rewrite them. The
dense input holds none. A sweep that is not saved adds no table.

| Cell | Input MiB | After the run, without / with the setting, MiB | Roaring segments in tables the run wrote, without / with | Inherited |
| --- | ---: | ---: | ---: | ---: |
| scheduled full-history run | 597.8 | 620.5 / 620.5 | 24 / 0 | 3 |
| short-window run | 597.8 | 604.5 / 604.5 | 8 / 0 | 3 |
| dense run | 10.8 | 20.3 / 20.3 | 8 / 0 | 0 |
| short-window sweep | 597.8 | 597.8 / 597.8 | 0 / 0 | 3 |
| dense sweep | 10.8 | 10.8 / 10.8 | 0 / 0 | 0 |
| unscheduled full-history run | 597.8 | 905.0 / 907.5 | 160 / 0 | 3 |

Without the setting the run's Roaring segments are in
`run_diagnostic_implicit` (145 on the unscheduled run), `ledger_events` (10)
and `run_diagnostics` (5). The complete file of the unscheduled run grows by
2.5 MiB (0.3%) with the setting; the other cells are equal to 0.1 MiB.

The required inventory on made-up data: `inventory_synth.R` creates an empty
store through each installed build's `ledgr_db_init()`, appends the rows of
`duck_synth.R` (irregular blocks, 3,621,600 rows, 79,727 filled) to one extra
table, checkpoints and closes; `inventory.R` then reads the file in a fresh
process.

| Store created by | Disabled methods after open | File MiB | Tables | Segments | Roaring segments |
| --- | --- | ---: | ---: | ---: | ---: |
| release build's product (`5811b926`) | none | 56.5 | 34 | 995 | 150, all in the made-up table |
| B (`0b2525b1`) | Roaring | 59.0 | 34 | 995 | 0 |

Run with the committed scripts at `3b014c92`; an earlier run of the scripts
before two cosmetic edits gave the same counts.

This shows that the setting excludes the compression path for what is
written after it applies. It does not show repair of old segments, and there
is none.

## Exposure check

Not proof that the DuckDB fault is gone. The registered unscheduled
full-history cell of protocol `cut41-reading-removals-1`, 200 fresh
processes in the order of `exposure_plan.csv` (100 pairs, the first arm
alternating), under the timing driver's power plan, affinity and
environment. `exposure.ps1` calls the shared harness's `measure.R` for each
slot and not the timing runner, which stops at the first dead slot. Arm
"base" is the release build's product (`5811b926`, as installed for Cut 41's
windows), arm "candidate" is B (`0b2525b1`). Plan, controller and rule were
committed at `df67f78b` before the first slot; a two-slot smoke run of the
controller preceded it and is not part of the record. No timing is read.

**Outcome of the two runs together: PASS under the rule of the second
disposition** (below): the base arm failed 5 of 200 runs with the Roaring
error, the candidate arm 0 of 200.

**First run: UNINFORMATIVE.** Run 2026-12-12 16:19 to 18:31 UTC, harness
checkout `bfe34d08`. Every slot's raw row annotates three foreign R process
identities (two `ark.exe`, one `Rterm.exe`). Their CPU use is not recorded,
so these annotations do not establish idleness. All 200 slots were attempted
and every row matches the plan.

| Arm | Commit | Attempted | Completed | Roaring error | Other error |
| --- | --- | ---: | ---: | ---: | ---: |
| base (no setting) | `5811b926` | 100 | 98 | 2 (slots 68, 137) | 0 |
| candidate (setting) | `0b2525b1` | 100 | 100 | 0 | 0 |

One library path, one power plan (High performance) and one affinity
(`65535`) per arm; the work identity is the same string on all 198 completed
rows. Aggregates: [exposure_aggregates.csv](exposure_aggregates.csv).

The frozen rule needs at least three matching failures in the base arm to
call the check informative. It got two, so the check is recorded as
uninformative and returned to the maintainer without extension, exclusion or
a rerun. Acceptance item 2's exposure clause, which names one run, is
therefore not met as written; it is met only under the maintainer's second
disposition.

The base arm's 2 of 100 is lower than the same cell's rate inside Cut 41's
timing windows (5 of 84). Nothing here explains the difference.

### Second run, ordered by the maintainer

Told this result, the maintainer ordered one more run ("rerun it"; cut 42's
second disposition in `tickets.yml`). It repeats the same plan, builds,
cell, controller and host settings into a new records folder. The rule for
the two runs together is `exposure_check_combined.R`, committed before the
second run started: RETURN on any missing or mismatched row, candidate
failure or other control error in either run; PASS with at least three
Roaring failures among the 200 control runs and none among the 200
candidate runs; otherwise uninformative, returned without a further run. No
slot of either run is excluded. The second run was ordered after the first
run's result was known, and any pass is to be read with that.

Second run: 2026-12-12 19:45 to 21:58 UTC, rule committed at `ab4f7cb3`
before its first slot, same harness checkout. Raw rows annotate the same
three foreign R process identities in slots 1-196 and none in slots 197-200;
their CPU use is not recorded. All 200 slots were attempted and every row
matches the plan.

| Arm | Commit | Attempted | Completed | Roaring error | Other error |
| --- | --- | ---: | ---: | ---: | ---: |
| base, second run | `5811b926` | 100 | 97 | 3 (slots 8, 33, 153) | 0 |
| candidate, second run | `0b2525b1` | 100 | 100 | 0 | 0 |
| base, both runs | `5811b926` | 200 | 195 | 5 | 0 |
| candidate, both runs | `0b2525b1` | 200 | 200 | 0 | 0 |

`exposure_check_combined.R` prints PASS. The second run alone would also
pass the original rule. One library path, power plan and affinity per arm
across both runs. Aggregates:
[exposure_run2_aggregates.csv](exposure_run2_aggregates.csv),
[exposure_combined_aggregates.csv](exposure_combined_aggregates.csv).

What this supports: zero observed candidate failures in 200 runs of this
cell under this exposure check, beside five in the control. If the setting
did nothing and the candidate failed at the control's observed rate (2.5%),
200 clean runs would occur about 0.6% of the time. It does not establish a
failure rate for the setting, and it excludes neither faults in other
compression methods or tables nor faults under other load.

## Verification

- Whole suite on `5b3e6b79`, debug on and debug off: 631 tests, 8,224
  expectations each, none failed or skipped (8,222 before, plus the two
  added).
- `R CMD build --no-build-vignettes` and `R CMD check --no-manual
  --no-build-vignettes` on `949ff816` (the same product): both exit 0; the
  tests step passes 8,224 expectations. Status is 2 warnings, both the
  absence of built vignettes that follows from the build option.
  The same two commands on `3b014c92` (the product with the formatting
  correction below): the same result.
- Blocking lint (`tools/run-advisory-lint.R --fail-on-findings=true`) on
  `949ff816`: 229 files, one finding, `brace_linter` at `R/fold-loop.R:23`.
  The line is Cut 41's scalar cash comparison, not this cut's change. It is
  corrected in `131f0c71`, formatting only, under LDG-3337. On `0257f299`
  (the same `R/`, `src/` and `tests/` as `131f0c71`): 229 files, zero
  findings.

## The Cut 41 handoff (decision 9)

- B is `0b2525b1` on branch `claude/cut42-baseline-stopgap`: `fb4b2113` plus
  this cut's product commit, cherry-picked and not merged.
- C is `131f0c71`, and this is one commit more than decision (9) names.
  Decision (9) says C is `81dee06b` plus the same change, which is
  `5b3e6b79`. The blocking lint then found the brace style of Cut 41's
  scalar cash comparison, so `131f0c71` adds braces to that one expression
  (`R/fold-loop.R`, 5 lines added, 1 removed, no other file). No timing
  record of C existed when it moved. Accepting C as `131f0c71` is the
  maintainer's step at this cut's close.
- B to `5b3e6b79` under `R/`, `src/` and `tests/` is the same patch as
  `fb4b2113` to `81dee06b` (13 files, 156 lines added, 122 removed; equal
  `git patch-id`). B to `131f0c71` is 13 files, 160 added, 122 removed.
- Verification of `131f0c71`: `ledgr_feature_engine_version()` and the store
  fingerprint equal those of `81dee06b` and `5b3e6b79`. Whole suite, debug
  on and debug off: 631 tests, 8,224 expectations each, none failed or
  skipped. Exact outputs against `5b3e6b79` by the method above, all three
  runs of a cell in one work folder: the four run cells 191 of 195 columns
  and the dense sweep 32 of 34, all exact. The short-window sweep compares
  33 of 34 and is flagged on one, `t_results`: the two runs of `5b3e6b79`
  happened to agree on it and the run of `131f0c71` did not. `t_results` is
  elapsed seconds of the sweep's result phase (`R/sweep.R`), and the
  comparison of the same cell above excluded it as unstable. No stored or
  public value other than that wall clock differs.
- A first attempt at that comparison is discarded: it reused the recorded
  digests of `81dee06b` from another work folder, and `runs/config_json`
  holds the working store's path, so every run cell differed on it.
- Successor protocol
  [cut41-reading-removals-2](../timing/protocols/cut41-reading-removals-2/protocol.md):
  matrix, workloads and thresholds are byte-identical to protocol 1; only
  the opening prose differs.
- Two checker routes. Records of the successor:
  `Rscript dev/bench/v0_2_3_cut41_reading_removals/check-pairs.R <attempt>
  <observations> [<A/A attempt> <A/A observations>]` from a tree at or after
  `949ff816`. Records of protocol 1: the same command with that file as it
  was at `5841f5b767e34e3ee14dc3b4ea25b30587b49d01`, run in that tree. The
  updated checker is not a checker for protocol-1 records.
  `check-pairs.R --probe` passes after the locator change.
- Preserved and unused for the new comparison: protocol 1, its A/A record on
  `fb4b2113` and the five incomplete gate windows.
- On a Cut 41 miss the product is restored to B, which keeps the stopgap.
- LDG-3337 owns the new A/A on B and the gate, after this cut's close is
  accepted.

## Limits

As decision (3) states and the code comment and NEWS entry repeat: existing
segments are not rewritten; recovery of a write-ahead log at open runs
before the statement; an instance the caller opened without ledgr, including
a raw connection passed to snapshot creation or sealing, is not covered; a
caller can change the setting afterwards. The DuckDB fault itself is not
fixed here and no report has been filed by this cut.

## Reproduction

- `duck_synth.R <tries> false "" runs_jitter`: the fault on made-up data,
  without ledgr. Its rate rises with machine load; run three or more copies
  at once.
- `inventory_synth.R <library> <new store>` then `inventory.R <store>
  <label>`.
- `exposure.ps1` with a clean harness checkout, the plan, the two installed
  libraries, the private input registry and a new private records folder;
  then `exposure_check.R <plan> <records>`. Two runs together:
  `exposure_check_combined.R <plan> <records 1> <records 2>`.
