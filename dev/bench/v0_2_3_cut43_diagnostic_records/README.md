# Cut 43: frozen trace records, maps and inventories (LDG-3340)

Entry record of [Cut 43](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
(stored diagnostic trace redesign, macro WS17). Nothing under `R/`, `src/` or
`tests/` changes with this folder.

**State.** LDG-3340 is done: items 1 to 5, the registered protocol, and the
base A/A window with the entry measurements (2026-12-16, below). Three of
the 50 families were frozen late (finding 5). LDG-3342 and LDG-3343 are
implemented (codec rule 2, store schema 129; their sections below). The
gate window of LDG-3210 ran on 2026-12-17: a valid record, every gate
passed (its section below, with what got slower or larger). Rounds 1 and 2
of workstream 72's close review then found three gaps in the validation;
they are closed, and the window measured the build before those
corrections (findings 11 and 12). Round 3 passed. The maintainer accepted
the review and the close of the cut on 2026-12-17 and kept the window's
record for the corrected build ("Closed", at the end).

## Files

| File | What it does |
| --- | --- |
| `lib.R` | The canonical text form of a record (a double is its 64 bits) and the comparison of two record directories. |
| `run.R` | Runs every proof family on one installed build through the exported readers and writes its record. |
| `boundary.R` | The boundary map witnessed on each run; its two tables are part of every record. |
| `fieldmap.R` | The field map's claims about a clean hold, counted on a store of the base form (`run.R --base-form`); not part of the frozen records. |
| `check.R` | Reruns `run.R` on a build and diffs against `records/`. `--rule2` also writes each run's stored-form table for `storedform_report.R`. |
| `gut.R` | Shows that the comparison can fail. |
| `report.R` | One line per family; writes `records/aggregates.csv`. |
| `records/` | The frozen records of the pinned base build: one file per family, `manifest.csv` with a digest per table and per column, `aggregates.csv`. |
| `timing/gates.R` | The frozen checker of protocol `cut43-diagnostic-records-1`: the gates of decision (9), the A/A screen, the host rule, and its probes (`--probe`). |
| `timing/marks.R`, `timing/steps_*.txt` | The phase sampler: one untimed run, or one cold full read, with a mark at the entry and exit of named steps and of every validation query; the summary, terminal-write and decode clocks exclusive of validation; its probes (`--probe`). |
| `add_family.R` | Adds a family recorded later to `records/` without touching the records already frozen. |
| `timing/shapes.R` | The made-up scale shapes of the validation memory record (1.5 and 2 million fills, a long held-nonmember case). |
| `ldg3341_witness.R`, `ldg3341_gut.R` | LDG-3341: where the validation before commit runs, on one build, and the scratch removal of its two calls. |
| `compare.R` | Diffs two record directories that are not frozen (`run.R --stored` on two builds of one stored form). |
| `storedform.R`, `storedform_report.R` | LDG-3342: what a run stores under codec rule 2 (rows by table and kind, the holds a read rebuilds) and its anchors against the boundary map, per run (`run.R --rule2`) and summed. Not part of the frozen records. |
| `ldg3342_witness.R`, `ldg3342_gut.R` | LDG-3342: the store's content in each state of a run and the refusal of planted faults before commit, on one build; and the scratch removal of the anchor refusal. |
| `ldg3343_witness.R`, `ldg3343_gut.R` | LDG-3343: the explanation's position read against the ledger replay for a plain and a carried opening; and the scratch removal of its eligibility test. |
| `timing/steps_final.txt` | The phase sampler's steps on the final candidate. |

The base build is product `2fc398a0` (release/v0.2.3 `dfda8552`), installed
in a pinned library outside the repository; Windows R 4.6.1, duckdb 2.0.1.

```
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/check.R --lib=<library> --scratch=<new dir>
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/check.R --lib=<library> --scratch=<new dir> --reopen
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/gut.R --scratch=<new dir>
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/report.R
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/run.R --lib=<library> --out=<new dir> --private=<local input registry> --work=<new dir>
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/check.R --lib=<library> --scratch=<new dir> --frozen=<private record dir> --private=<local input registry> --work=<new dir>
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R --probe
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/check.R --lib=<library> --scratch=<new dir> --rule2
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/storedform_report.R --dir=<that dir>
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/ldg3342_witness.R --lib=<library>
Rscript dev/bench/v0_2_3_cut43_diagnostic_records/ldg3343_witness.R --lib=<library>
```

## What a record holds

Per run, read through exported functions from the handle `ledgr_run()`
returned: the full trace (`ledgr_results(bt, "diagnostics")`), the
availability plane, equity, returns, fills, trades and ledger; the
explanation of one instrument's whole history and of single decisions
(`ledgr_run_explain()`), for up to three instruments at the first, middle
and last pulse, asked forward and again backward; the completion record, the
valuation summary, the corporate-action summary and the metrics. Two reads
have no exported function: the sizing summary
(`ledgr:::ledgr_run_sizing_summary()`) and the stored summary row (table
`run_diagnostic_summary`, whose columns Cut 43 keeps), with the logical row
count. `reopen` records what the store does when the run is closed and
opened again. A refusal is recorded as its condition classes and message.

Row order is kept as returned. A table of more than 500 rows is not written;
its row count and one digest per column are its record. A table of more than
200,000 rows is digested one column at a time, and its table digest is the
digest of its header and column digests (only the private runs have such
tables). No wall-clock column had to be excluded: two runs of the base build
give identical records.

The original 47 families were extracted through the pinned base build's
readers before product edits. `signed_zero_residual`, `signed_zero_stopped`
and `signed_zero_risk_stop` were extracted later from the retained base
library, as recorded below. The comparison reads these files; no build reads the other
stored form.

## Families

Each family names the suite scenario it reuses. `helper` is
`tests/testthat/helper-workloads.R`.

| Family | What it exercises | Reuses |
| --- | --- | --- |
| `quiet` | holds only, no fill | test-result-reads-and-explanations.R:43 |
| `fill_heavy` | fills on every third pulse under a cost chain and a weight cap (risk-changed decisions) | helper `costed_run()` |
| `tight_cash` | cash rejections | helper `tight_cash_run()` |
| `turnover` | 20 instruments trading on each of 120 pulses | new |
| `sizing_mixed` | helper instructions, a pulse with no instruction, raw targets | helper `sizing_notice_run()` |
| `sizing_rounding` | rounded, rounded-to-zero and liquidation instructions | test-strategy-outputs.R:472 |
| `sizing_unavailable` | an instruction without a price | test-execution-and-target-semantics.R:85 |
| `sizing_integer_2`, `sizing_integer_3` | an exact instruction that changes nothing, on pulse two or three | the probe of the per-pulse records synthesis, Section 3 |
| `halted_flat`, `halted_hold` | a halted member, a held nonmember, declared sessions | test-strategy-decision-axis.R:15,254 |
| `stale_marks` | stale and frozen marks, a queued exit | test-valuation-and-terminal-outcomes.R:56 |
| `lifetime_terminal` | a lifetime-terminal disposition in P1 | test-fold-accounting.R:499 |
| `empty_axis` | pulses with no instrument decision, strategy state | test-context-planes-and-strategy-state.R:159 |
| `skip_*` (eight) | due and skipped pulses: no holding, freeze and exit, sold while frozen, a terminal, a held nonmember, re-entry with state, a horizon stop, a refusal for a sold instrument | helper `scheduled_skip_run()` |
| `weekly` | a weekly schedule over missing bars | test-fold-core.R:576 |
| `opening_book`, `opening_sold` | opening positions, one sold to zero and then held | helper `opening_book_run()`, `opening_run()` |
| `opening_zero` | opening positions configured as zero and as negative zero | new |
| `signed_zero_residual` | a raw target of negative zero on a stale-mark decision: the stored decision keeps the target's sign, its position is positive zero | new (close review of workstream 71, finding 1) |
| `signed_zero_stopped` | a reconciliation stop that keeps its decision segment: a current-close target of negative zero beside a position of positive zero | new (the same review, round 2, finding 2); the stop of test-fold-core.R:398 on declared sessions |
| `signed_zero_risk_stop` | a risk-mark stop that keeps its decision segment before the risk chain: a current-close target of negative zero beside a position of positive zero, with no post-risk target | new (the same review, round 3, finding 1) |
| `carried_lot` | a carried lot whose handed-over position is 164 ulps from the lot, then traded | dev/spikes/diagnostic_records/rounding_bound/carried_run.R |
| `carried_lot_disposed` | a carried lot one ulp from its handed-over position, acquired before any trade | new |
| `dividend` | a cash dividend with a fill at the entitlement open | test-persistence-fold-evidence.R:392 |
| `fill_then_acquisition` | a fill and a cash acquisition of one instrument on one day | test-persistence-fold-evidence.R:417 |
| `acquisition`, `spin_off` | the corporate-action composition over eight instruments | test-persistence-fold-evidence.R:8 |
| `continued_window_1`, `continued_window_2` | a window whose final decision executes at the next open, and the window that carries its lots | test-walk-forward-fold-lifecycle.R:51 |
| `reconcile_stop` | INCOMPLETE at the affordability reconciliation | test-fold-core.R:398 |
| `valuation_stop` | INCOMPLETE at the valuation horizon | test-valuation-and-terminal-outcomes.R:90 |
| `fold_raises` | a strategy error on day four with an opening position posted | test-fold-core.R:225 |
| `restart`, `restart_composition` | a failed attempt replaced by a second one | helper `seeded_restart_run()`; test-persistence-fold-evidence.R:8 |
| `recovered` | a committed fold whose run row says RUNNING, finalized by the next call | test-persistence-completion-evidence.R:110 |
| `membership_reentry` | complete sets: an exit, a held nonmember, a re-entry | the E3 prototype's fixture |
| `membership_partial` | a partial set adding a member, a complete set dropping a held one | new |
| `membership_interval` | interval facts: one that ends, one asserting a held instrument out | new |
| `held_nonmembers` | members rotating over 30 instruments, a growing tail of held nonmembers | new |
| `fractional`, `fractional_to_zero` | fractional quantities, sales to exactly zero | the E3 prototype's fixture; new |
| `broad` | 100 instruments over 500 pulses, almost all holds | the E3 prototype's fixture |

Against the proof families of the per-pulse records synthesis, Section 6:
(1) quiet and fill-heavy; (2) sizing; (3) sessions, restrictions, marks,
terminals and empty axes; (4) schedules; (5) openings, carried lots, corporate
actions and continued final fills; (6) stops, rollback, restart and
publication recovery are covered as listed. (7), the two private runs, is
recorded outside the repository; counts and reported comparisons follow
below. The WS17 additions: partial and interval membership, exits and
relisting, tied settlements, high turnover and held nonmembers are covered;
signed-zero residuals by `signed_zero_residual`, `signed_zero_stopped` and
`signed_zero_risk_stop` (finding 5).

Not in the runner, and left with the suite cases that mock product
functions: a transfer that fails inside the terminal write
(test-persistence-fold-evidence.R:343,
test-verification-terminal-and-snapshot-gates.R:14) and an interrupted
equity finalization (test-persistence-telemetry-and-recovery.R:38). A run
store separate from its snapshot store is built only through internals
(test-result-reads-and-explanations.R:201) and is not a family.

## Results on the base build

`records/aggregates.csv` has one line per family.

- **Reproducible.** `check.R` on the base build passes: 987 tables of 50
  families equal the frozen records, on a first read and again with every
  run read after close and reopen (`--reopen`). `reconcile_stop` is the one
  run the store refuses to reopen (finding 2); its record is its first read
  in both modes.
- **The comparison can fail.** `gut.R` alters `fractional/diagnostics` four
  ways (the last bit of one position, one zero sign, two rows swapped, one
  sequence number shifted). Each is reported, with the table's file present
  and from the manifest's digests alone; the unaltered copy is equal.
- **Totals.** 50 families, 987 tables, 58,259 trace rows; 1.81 MB of kept
  records. `fold_raises` has no trace read (finding 3).
- **Three families are frozen late.** `signed_zero_residual`,
  `signed_zero_stopped` and `signed_zero_risk_stop` were recorded from the
  pinned base build after LDG-3341's product commit, when the close review
  of workstream 71 found them missing (rounds 1, 2 and 3). The base library
  they were extracted with was installed before that commit, and all three
  reproduce on it. The other 47 records are as first frozen: `add_family.R`
  only adds.

## The two private runs

The registered month-start reference and the same run without a schedule
(family 7), with the experiment of the timing protocol's cells
(`run.R --private`). Their records hold private values and lie outside the
repository; this section holds counts and results only.

| | Reference (month start) | Unscheduled |
| --- | --- | --- |
| Trace rows | 195,687 | 3,777,701 |
| Ledger rows | 4,981 | 75,183 |
| Fills | 4,459 | 74,640 |
| Pulses | 7,213 | 7,213 |
| Boundaries witnessed | 4,479 | 74,663 |

- **Reproducible.** A second run of the base build, read after close and
  reopen, equals the first record on all 40 tables of the two runs
  (`check.R --private --reopen`: pass). Both runs reopen.
- **Boundary witness, both runs together.** 79,142 boundaries (no opening
  position, 43 dispositions in P1, 79,099 fills in P4), 79,088 of them shown
  by a later decision. Unexplained changes 0; shown positions that are not
  the lot kernel's net 0; boundaries of phase 1 or 4 with more than one
  ledger event 0 and 0; boundaries the rounding rule would refuse 0. The
  boundary counts equal the anchors of the E4 prototype (4,479 and 74,663).
- The field map's counts on the base form were not taken on the private
  runs.

## Field map

Logical row kinds, from `loop_expand` (`R/fold-loop.R:950-1018`) and the
logical union (`R/diagnostic-decoder.R:13-35`). Only the clean hold changes
its stored form.

| Row kind | Stored today | Under codec rule 2 |
| --- | --- | --- |
| Strategy intent disclosure (decision, no instrument) | `run_diagnostics` | unchanged; a single sequence outside the decision block |
| Empty-axis disclosure (decision, no instrument) | `run_diagnostics` | unchanged; the pulse has no block and no header |
| Raw-sizing notice and sizing instructions | `run_diagnostics` | unchanged |
| Valuation, scheduled-skip, evidence and risk rows | `run_diagnostics` | unchanged |
| Instrument decision that is not clean (risk-changed, a mark that is not the current close, a sizing reason, a rejected or restricted change) | `run_diagnostics` | unchanged; a member of its pulse's block |
| Rejection, and a fill that is not clean | `run_diagnostics` | unchanged |
| Clean fill: its decision and its execution | one row of `run_diagnostic_implicit` | unchanged; the decision is a member of the block |
| **Clean hold** | one row of `run_diagnostic_implicit` | **not stored; derived as below** |
| Reconciliation, stop rows, the exception row | `run_diagnostics` | unchanged |

A clean hold's 22 logical fields:

| Field | Derivation |
| --- | --- |
| `run_id`, `ts_utc`, `decision_ts_utc` | the pulse header |
| `diagnostic_seq` | the header's `base_seq` plus the cell's ordinal |
| `instrument_id` | the resolved axis at that ordinal |
| `stage`, `outcome`, `reason_code`, `reasons` | constants: `decision`, `recorded`, `decision_recorded`, `decision_recorded` |
| `target`, `quantity`, `target_before_risk`, `target_after_risk`, `position_before`, `position_after` | one value: the latest P1 anchor through the pulse or P4 anchor before it, the opening anchor first, positive zero where the complete keys show none |
| `price` | the sealed close of the instrument's bar at the pulse |
| `mark_source`, `mark_age` | constants: `current_close`, 0 |
| `execution_ts_utc`, `event_seq`, `feature_identity_json` | missing |
| `detail_json` | the constant `{}` |

Presence: a hold exists for each cell of the header's extent that is not a
stored decision; the header's `holds` is their count. Order: the sequence.
The compact `decision_order` of a hold is no longer stored; stored pairs
keep theirs.

**No stored ordinal is needed.** A decision's sequence is its block's base
plus its context ordinal for stored decisions and compact rows alike
(`R/fold-loop.R:975,1051`). Counted on the base stores of all 50 families
(`fieldmap.R`): 965 decision blocks with 54,118 cells, of which 51,106 are
stored as clean holds; 672 blocks are all holds and 170 have none. No block's
sequences are broken (0 of 965), and no compact row's stored decision order
gives another ordinal than its sequence minus the block's base (0). Of the
51,106 holds none has a target, position before and position after that
differ, zero sign included; none has a mark other than the current close at
age zero; none has a price other than its sealed bar's finite close.

**One consequence for refusals.** Today a hold stores its price, and the
validation compares it with the sealed bar (`R/diagnostic-decoder.R:380-385`),
so a sealed close changed after the run is refused on a diagnostic read.
Under the new form a hold's price is read from the bar. A changed close on a
hold cell then leaves the diagnostic validation with nothing to compare; it
is snapshot verification's to refuse. Stored pairs and stored decisions keep
the comparison. The one suite case that damages a sealed bar
(test-result-reads-and-explanations.R:234) damages the bar of a clean fill
and still refuses. This follows from the accepted synthesis (2.1, "its price
is the sealed close"; 2.2 check 5 counts finite closes); it is stated here
because it narrows what a diagnostic read refuses.

## Boundary map

Where a position changes, with the owner of its exact net, its ledger rows,
its key and the decisions that show it. Each row is argued from the producer
and witnessed by `boundary.R` on every family.

| Path | Exact net owner | Ledger rows and key | Last event | First shown |
| --- | --- | --- | --- | --- |
| Opening (phase 0) | the configured opening positions, which become the fold's first positions (`R/backtest-runner.R:533-538`, `R/fold-loop.R:142,857`) | one CASHFLOW row per lot, source `opening_position`, written by attempt initialization before the fold's transaction (`R/run-resume.R:33-42`, `R/fold-event-buffer.R:88-143`); one boundary per instrument with a posting | the instrument's last opening posting | the first pulse's decisions, until the instrument's first later boundary |
| Disposition in P1 (phase 1), scheduled or lifetime-terminal | the positions each settlement installs (`R/fold-loop.R:296-301`), recorded with the installed net (`R/fold-facts.R:199-214`) | DISPOSITION rows (`R/terminal-outcomes.R:190`, `R/corporate-action-settlement.R:594`); key: instrument and the pulse | the one disposition row | the same pulse's decisions: P1 precedes them |
| Fill in P4 (phase 4), a continued window's final execution included | the book's net after the fill (`R/fold-loop.R:664-665`) | FILL rows; key: instrument and the pulse that decided the fill | the instrument's fill of that pulse | the next pulse's decisions |

Arguments the witnesses do not carry alone:

- **Nothing else changes a position.** The ledger admits three event types
  and four sources (`R/db-schema-current.R:80-83`). Corporate-action cash
  rows carry a position delta of zero
  (`R/corporate-action-settlement.R:498-504`); the research policy reports a
  spin-off without posting a position (`spin_off`: its ledger holds the six
  opening postings and one fill).
- **One P1 change per instrument and pulse.** P1 posts cash, then the plan's
  scheduled dispositions, re-reads the view, and then disposes what is still
  held and lifetime-inactive (`R/fold-facts.R:272-322`). An instrument
  disposed by the first step is no longer held at the second. A disposition
  takes a live position to zero, so its net always changes. Repeated changes
  of one instrument inside one P1 are not reachable through the public
  producers; the two helper calls of the E3 prototype are not a run.
- **A fill's pulse is the pulse that decided it.** That is the time of its
  execution row in the trace. The fills table's `recording_pulse_ts_utc` is
  the pulse the execution falls in, one pulse later; the anchor of decision
  (2) is keyed by the deciding pulse. (`boundary.R` first used the later
  pulse and reported unexplained changes on five of twelve families, which
  is also how it is known that the witness can fail.)
- **The opening's two authorities.** Until an instrument's first later
  event the trace shows the configured position, not the lots' net
  (`carried_lot`: 164 ulps apart, and the configured value is shown). After
  the first fill or disposition it shows the kernel's net. The rounding
  rule's opening rule and the explanation's eligibility test (decision (8))
  rest on this.

Witness over the 49 families with a public trace: 3,008 boundaries (51 openings,
10 dispositions in P1, 2,947 fills in P4), of which 2,994 are shown by a
later decision of the instrument; the other 14 are followed by another
boundary before the next decision, or by none.

| Count | Result |
| --- | --- |
| Shown positions that change between two decisions with no boundary between them | 0 |
| Positions shown after a P1 or P4 boundary that are not the lot kernel's net, bit for bit | 0 |
| Openings shown otherwise than configured, bit for bit | 0 |
| Boundaries of phase 1 or 4 with more than one ledger event | 0 and 0 |
| Boundaries the rounding rule would refuse, with the shown positions as anchors | 0 |

The kernel's net is computed by replaying each instrument's ledger rows
through the product's lot functions, as the rounding spike does.

## Inventories

### Readers of a stored trace table under `R/`

- Ten decode calls: `R/availability-results.R:22,34,42,73`,
  `R/corporate-action-results.R:184`, `R/run-finalize.R:126`,
  `R/valuation-summary.R:81,104,497,639`.
- One direct read of stopped rows in `run_diagnostics`:
  `R/availability-results.R:118`. Stop rows stay stored rows.
- Two summary reads: `R/sizing-evidence.R:166`, `R/valuation-summary.R:622`.
- The summary reduction and the validation themselves:
  `R/diagnostic-codec.R:34-65`, `R/diagnostic-decoder.R:285-463`.
- Writers and sequence allocation: `R/fold-loop.R:838-897,1029-1066`,
  `R/availability-diagnostic-writer.R`, `R/output-handler.R:124-153,534-570`,
  `R/diagnostic-decoder.R:524-537`; clearing: `R/run-resume.R:15-24`;
  schema: `R/db-schema-current.R:318-362,402-404`.

### Tests that read or damage a stored trace table

| Test | Table | What it does and expects | Under codec rule 2 |
| --- | --- | --- | --- |
| test-persistence-fold-evidence.R:74 (line 93) | `run_diagnostics` | reads stage, outcome and reason of failed runs | unchanged |
| test-persistence-fold-evidence.R:198 | `run_diagnostics` | reads risk-changed decision rows; deletes one and expects `ledgr_diagnostic_corrupt` | unchanged: the row is a stored decision; its deletion leaves a hole in the block |
| test-persistence-fold-evidence.R:286 | `run_diagnostic_implicit` | reads the first pulse's compact rows (one hold, one fill pair) with their `decision_order`; five damages: a deleted compact row (coverage), reversed sequences (sequence), a wrong axis position and a wrong context rank (decision order), a changed fill price (association); a duplicate key is refused by the table | the hold row no longer exists. Properties to keep: missing compact evidence, a sequence permuted inside a pulse, an axis position and a context rank that disagree with the resolved axis, a fill that disagrees with its ledger event, duplicate keys. The injections move to the pair row, the header and the anchors |
| test-persistence-completion-evidence.R:32 | `run_diagnostics` | reads, deletes the stop row (`ledgr_diagnostic_corrupt` at run and at open), restores | unchanged; a hold-only prefix now restores headers and anchors too if the test clears them |
| test-persistence-current-format.R:8 | catalogue | pins schema 128 and the frozen catalogue rows | format exception of decision (12): literals and the two catalogue fixtures |
| test-persistence-current-format.R (fingerprint cases, to line 201) | markers | pins the codec rule in the fingerprint | format exception: codec rule 2 |
| test-persistence-current-format.R:229 | `run_diagnostics` | drops the table and expects "Missing table" | unchanged |
| test-result-reads-and-explanations.R:43 (line 77), :246 (line 262) | `run_diagnostics` | reads stored rows before and after reads to show a read writes nothing | unchanged; the new tables join the list of what a read must not change |
| test-result-reads-and-explanations.R:201 | `snapshot_bars`, `run_diagnostic_implicit` | changes the first bar's close, then the first compact row's price; expects `ledgr_diagnostic_corrupt` | unchanged: the first decision is a clean fill, whose row stays |
| test-verification-terminal-and-snapshot-gates.R:14 | `run_diagnostics` | fails the append of that table inside the terminal write and restarts | unchanged; the same failure on the new tables is a new injection point |
| test-fold-core.R:277 | `run_diagnostics` | seven stored rows, a rolled-back write, then the exception row continues the sequence at eight | unchanged. For LDG-3341: the exception path's summary must equal today's with rows already stored |
| test-fold-core.R:304,323 | sink | the diagnostic writer's chunking and retry, through a mock sink | unchanged |
| test-event-staging-and-parallel-sweeps.R:334 | memory sink | the memory sink's keep rule | unchanged; sweeps keep no trace |
| test-context-feature-path.R:243, test-context-inspection.R:27 | `run_diagnostics` | row counts are unchanged by a refused sweep and by pulse inspection | unchanged; counts of the new tables may be added |
| test-context-planes-and-strategy-state.R:145 | `run_diagnostics` | reads the exception row of a failed run | unchanged |

### Refusal witnesses that exist today

All raise `ledgr_diagnostic_corrupt` unless noted.

- Missing or duplicated summary row; a summary whose hash does not match
  (`R/diagnostic-codec.R:158-184`).
- Missing coverage or another codec rule; a logical count, distinct count,
  first or last sequence that disagrees with the coverage row
  (`R/diagnostic-decoder.R:324-373`). Suite: fold-evidence :198 and :286
  ("coverage"), completion-evidence :32.
- Association: a mark that is not the current close at age zero, a missing
  bar, a price that is not the bar's close, a fill that disagrees with its
  ledger event in type, instrument, time, quantity, price or position, a
  decision not before its execution, a hold whose target or position after
  differs from its position before (`:374-409`). Suite: fold-evidence :286
  ("association"), result-reads :201.
- Execution order inside a pulse (`:410-432`); decision order and sequence
  against the resolved axis (`:137-283,433-448`). Suite: fold-evidence :286.
- Backend allocation failure: `ledgr_diagnostic_resource_exhausted`
  (`:41-63`).
- Store gate: an older, newer, unmarked or mismatched store,
  `ledgr_store_rebuild_required` (test-persistence-current-format.R).

### New faults of decision (11)

A missing header; a duplicated header (refused by the key); a gap and an
overlap in the sequence intervals; a missing anchor; an extra anchor; two
anchors for one boundary (refused by the key); an anchor with the wrong
phase; an anchor tied to the wrong ledger event; an omitted block; an
outside-axis bar standing in for a missing close; a fractional anchor
changed by 0.125; and each of these outside the window a filtered read asks
for. The E4 prototype planted eight faults; five of them are representable
today and refuse there too.

## Findings for the maintainer

1. **The disposition refusal of LDG-3339 is reachable through
   `ledgr_run()`.** A carried lot of 0.1 with a handed-over position of
   `(1000 + 0.1) - 1000`, acquired for cash before its first trade, is
   refused with `ledgr_lot_state_invariant` ("Disposition left live lots
   after reaching zero position."). The derivation had this at the lot
   kernel only. `carried_lot_disposed` therefore uses a handed-over position
   one ulp from the lot, which the kernel's tolerance accepts. Nothing is
   changed to route around the defect; it stays with LDG-3339.
2. **A stopped run on plain bars cannot be opened again.** `reconcile_stop`
   returns an INCOMPLETE run from `ledgr_run()`; `ledgr_run_open()` then
   refuses it with `ledgr_run_terminal_evidence_invalid` ("INCOMPLETE
   without an availability-aware terminal contract"). Existing behaviour,
   outside this cut; recorded in the family's `reopen` table.
3. **A failed run has no public trace read.** `ledgr_run_open()` refuses a
   FAILED run, so the exception row of `fold_raises` is recorded from the
   stored tables. Its opening posting remains in the ledger after the
   rollback, as the cut review's F1 says.
4. **Sets and interval facts cannot share a universe** through the public
   constructors ("Fact family scopes must be unique"). The resolver's
   internal input allows both together
   (test-fact-inspection-and-calendar-adapters.R:47). The families cover
   each alone.
5. **Signed-zero residual coverage.** No negative-zero clean hold was
   reached: of 51,106 holds none is at negative zero, a position configured
   as zero or as negative zero posts nothing and is shown as positive zero
   (`opening_zero`), and a sale to exactly zero leaves positive zero
   (`fractional_to_zero`, `opening_sold`). That does not discharge the
   signed-zero residual family: a raw target of negative zero on a
   stale-mark decision is retained as negative zero while its position is
   positive zero. The close review of workstream 71 found this case
   missing. It is now the family `signed_zero_residual`, frozen from the
   pinned base build (four record lines carry the negative zero) and equal
   on the candidate, on a first read and after reopen, in its full read and
   its explanations. A reconciliation stop can also retain a current-close
   negative-zero target beside a positive-zero position: round 2 of the
   review found that route unwitnessed, and it is now the family
   `signed_zero_stopped`, frozen and compared the same way (four record
   lines carry its negative zero at the current close). Round 3 found a
   third route: a risk-mark stop retains a current-close negative-zero
   target with positive-zero positions and a missing post-risk target. The
   maintainer had it applied (a third correction round is his): it is now
   the family `signed_zero_risk_stop`, as the report writes it, frozen and
   compared the same way (four record lines carry its negative zero). The
   report bounds the search: the fold stores a decision segment at three
   call sites only (`R/fold-loop.R:494,573,693`), one per family, and this
   is the third. All three late extractions are for the maintainer's
   disposition.
6. **A changed sealed close on a hold cell** is no longer refused by the
   diagnostic read under the new form (Field map, above).
7. **A cutoff inside a coalesced boundary cannot be asked.** A boundary with
   several ledger events exists only as an opening with several lots; no
   phase 1 or phase 4 boundary has more than one event, on any family or
   private run. All postings of one opening carry one timestamp
   (`R/fold-event-buffer.R:131-133`), and the explanation's economic cutoff
   is a timestamp search (`R/availability-results.R:341`), so a cutoff takes
   every boundary whole. The first condition of decision (8) therefore always
   holds through the public readers; its second condition (an anchor exact
   for the accounting-derived prefix, `carried_lot`) is the one that can
   fail. LDG-3343's scratch demonstration "inside a coalesced boundary" has
   no reachable case and returns to the maintainer before that ticket; the
   timing protocol times no such request.

8. **A test outside the inventory changes its setup.**
   test-corporate-actions-and-valuation.R ("terminal fields after a hundred
   cash events...") renumbers a disposition's ledger event to 102 and pads
   the ledger before it. It does not read a trace table, so the inventory
   did not list it. Under codec rule 2 the disposition's anchor names its
   ledger event, and the renumbered store is refused as a wrong-event
   anchor. The test's setup now renumbers the anchor with the event; its
   expectations are unchanged. For the maintainer's disposition.
9. **No frozen record shows what the eligibility test of LDG-3343
   protects.** On the build without that test `check.R` still passes on
   `carried_lot`: the explanation's outputs do not carry the 164 ulps by
   which the configured opening differs from its replay. The difference
   is shown on the position read itself (`ldg3343_witness.R`). With
   finding 7, neither scratch demonstration of LDG-3343 changes a frozen
   record.
10. **The validation checks the anchors before the axis.** The axis reads
   the anchors for its held nonmembers, so a damaged anchor of a held
   nonmember would otherwise be reported as a header fault. Synthesis 2.2
   lists the six checks without an order.
11. **A second test changes its setup (close review round 1).**
   test-fold-core.R ("an exception diagnostic after a rolled-back pulse
   ...") inserts its run row by hand and never registered the run, so its
   store had no summary row. The validation now checks the summary on every
   call (synthesis 2.2, check 1) and refused that store. The setup now
   initializes the run as registration does
   (`ledgr_diagnostic_initialize_run()`); its expectations are unchanged.
   For the maintainer's disposition.
12. **The gate window measured the build before the close review's
   corrections.** Whether it stands is the maintainer's decision (LDG-3210's
   section, "After the window"). On 2026-12-17 he let it stand.
13. **A physical row's execution time is checked only on a filled
   execution (close review round 3).** The execution time of a sizing,
   reconciliation or no-fill row can be changed in the store and is
   returned as stored; the review planted one on a "no execution on the
   final pulse" row and the run committed. A stored physical row is
   returned as it is; the checks of synthesis 2.2 compare its sequence, its
   two pulse times and, for a filled execution, its ledger event. The
   review passed with this stated as a limit, not as a defect.

## Timing protocol

[cut43-diagnostic-records-1](../timing/protocols/cut43-diagnostic-records-1/protocol.md)
is registered: ten cells (the six invocation cells of Cut 41 and four read
cells on stored full-history runs), eight pairs, the clocks and endpoints,
the frozen requests, the gates of decision (9) with an A/A screen, the host
rule, the phase sampler and the scale shapes. `timing/gates.R --probe`
passes: each gate one step over its limit is a miss, a value at its limit
passes, a noisy A/A returns, a foreign R process returns, and a record with a
missing snapshot, slot or validation time, other requests, other row counts
or a negative, zero or absent measure is refused. `timing/marks.R --probe`
passes: the exclusive clocks are right on made-up marks with the validation
inside the summary and after it, the terminal clock runs from the layout to
the fold's commit, and the work after the commit is apart.

Checked without a window, on a small made-up store registered under the
protocol's fixture names: each workload runs once outside the harness and
writes its sidecar; the phase sampler runs in both modes on the base build
and on the build after LDG-3341, and both shape generators run at a small
scale. No slot of the registered inputs was timed.

On the base build the first diagnostic read validates; `ledgr_run_open()`
does not. The protocol's first-read clock runs from the verified snapshot to
the first read's return, so it holds both.

## Base A/A window and entry measurements

Run once on 2026-12-16 at the maintainer's word, from a checkout at the
protocol's commit, on the pinned base library (product `2fc398a0`) in both
arms. Records, slot copies and logs are outside the repository; the
figures here are medians and counts.

**The window is a valid record.** 160 slots, none dead; no foreign R
process (`timing/gates.R`: host clear, `CUT43_AA_RECORDED`). The base
against itself on the four ratio gates: later full table 1.0003, later
history 1.0155, first full table 1.0040, first history 1.0009. All four are
inside the screen of half the gate's margin (0.975 to 1.025 for the 1.05
gates).

Base medians on the gated cells (unscheduled full-history run unless
named). The gate window measures its own base arm; these are not its
denominator.

| Gate | Base | Limit |
| --- | --- | --- |
| Validation before commit | 2.76 s | 0.75 s |
| Validation on a first read | 2.72 s | 0.75 s |
| Validation peak, unscheduled run | 4,539 MiB | 1,536 MiB |
| Validation peak, scheduled run | 1,229 MiB | 1,536 MiB |
| Later full table | 1.84 s | 1.60 of base |
| Later history | 4.02 s | 1.05 of base |
| First full table | 4.75 s | 1.05 of base |
| First history | 7.14 s | 1.05 of base |
| Later decision | 2.53 s | 1.00 s |
| First decision | 5.68 s | 2.00 s |

The six invocation cells, recorded and not gated:

| Cell | Median | A/A noise | Peak |
| --- | --- | --- | --- |
| `run_sharadar_long` | 12.44 s | 54 ms | 1,815 MiB |
| `run_sharadar_short` | 8.16 s | 53 ms | 1,641 MiB |
| `run_dense` | 1.73 s | 10 ms | 411 MiB |
| `sweep_sharadar_short` | 7.79 s | 45 ms | 1,234 MiB |
| `sweep_dense` | 2.09 s | 10 ms | 297 MiB |
| `run_sharadar_long_unscheduled` | 31.30 s | 98 ms | 5,559 MiB |

On the unscheduled run the validation before commit is 2.77 s and lifts
the process by 3,986 MiB; it sets that run's peak.

**Phase sampler, base build** (`timing/marks.R`, one untimed process
each):

| | Unscheduled | Month start |
| --- | --- | --- |
| Run | 30.8 s, peak 5,105 MiB | 13.3 s, peak 1,814 MiB |
| Validation in the run | 2.64 s in 3 calls | 0.86 s in 3 calls |
| Summary, exclusive of validation | 0.31 s | 0.24 s |
| Terminal build and write, layout to commit | 8.75 s (6.32 s exclusive) | 1.83 s (1.26 s exclusive) |
| After the commit | 0.01 s | 0.01 s |
| First full read | 5.0 s for 3,777,701 rows, peak 4,807 MiB | 0.9 s for 195,687 rows, peak 1,230 MiB |
| Validation in that read | 3.00 s | 0.71 s |
| Decode, exclusive of validation | 1.96 s | 0.13 s |

The largest single rise is the validation's axis query: 2,714 MiB in the
unscheduled run and 3,567 MiB in its first read. Snapshot verification
takes about 1,100 MiB in every process.

**Scale shapes, base build** (`timing/shapes.R`, made-up data, scale 1):

| | `held_nonmembers_long` | `fills_1500k` | `fills_2000k` |
| --- | --- | --- | --- |
| Run | 4.9 s | 23.9 s | 31.4 s |
| Process peak of the run | 1,318 MiB | 1,677 MiB | 1,851 MiB |
| Store | 134 MiB | 332 MiB | 430 MiB |
| Stored rows (`run_diagnostics`) | 5,001 | 15,201 | 20,201 |
| Compact pairs | 200 | 1,499,900 | 1,999,900 |
| Compact holds | 952,300 | 0 | 0 |
| Logical rows | 957,701 | 3,015,001 | 4,020,001 |
| Ledger events | 200 | 1,499,900 | 1,999,900 |
| Validation on a read | 0.78 s (4 calls) | 0.60 s (2 calls) | 0.88 s (2 calls) |
| Process at the validation's entry and exit | 344 and 1,117 MiB | 341 and 865 MiB | 351 and 1,033 MiB |
| One history explanation | 1.64 s, 4,525 rows | 5.97 s, 15,000 rows | 8.15 s, 20,000 rows |

## LDG-3342: pulse headers and anchors in place of hold rows

Codec rule 2, store schema 129. A clean hold is no longer a row. Each pulse
with instrument decisions stores one header (`run_diagnostic_pulses`: its
first sequence, its cells and how many of them are holds), and each position
boundary stores one anchor (`run_diagnostic_anchors`: the exact net its owner
left, keyed to its last ledger event). A read rebuilds the holds it is asked
for. All results below are of the final build.

**Outputs are equal.** `check.R` passes on all 987 tables of the 50 families,
on a first read and after close and reopen, and on all 40 tables of the two
private runs, both ways. That includes the stopped prefixes
(`reconcile_stop`, `valuation_stop`, `skip_horizon_stop`, the three
`signed_zero_*` stops), the explanations and the economic outputs.

**Holds are omitted.** Rows by table and kind (`storedform_report.R`):

| | 49 families | `broad` alone | The two private runs |
| --- | --- | --- | --- |
| `run_diagnostics` rows (unchanged) | 1,381 | 501 | 102,291 |
| of them instrument decisions | 126 | 0 | 997 |
| Pair rows, `run_diagnostic_implicit` (unchanged) | 2,886 | 100 | 79,096 |
| Hold rows stored before | 51,106 | 49,900 | 3,712,905 |
| Hold rows stored now | 0 | 0 | 0 |
| Headers | 965 | 500 | 7,557 |
| Decision cells of the headers | 54,118 | 50,000 | 3,792,998 |
| Holds a full read rebuilds | 51,106 | 49,900 | 3,712,905 |
| Anchors: opening, P1, P4 | 51, 10, 2,947 | 0, 0, 100 | 0, 43, 79,099 |
| Logical rows | 58,259 | 50,601 | 3,973,388 |

Stored rows, two per pair and the rebuilt holds add up to the logical count
on every run (no row unaccounted for). `fold_raises` has no trace read and
no table here. No saving is claimed from these counts.

**Anchors are the boundaries.** On every run the anchor keys (instrument,
time, phase, last ledger event) equal the boundary map's keys in both
directions: 3,008 on the families and 79,142 on the private runs, none on
one side only. Every opening anchor equals the configured position bit for
bit (51 of 51, `carried_lot` with its 164 ulps included), and every P1 and
P4 anchor equals the net the lot kernel gives when the instrument's ledger
is replayed (2,957 and 79,142, none different). That covers the corporate
actions and dispositions (`acquisition`, `spin_off`, `dividend`,
`fill_then_acquisition`, `lifetime_terminal`, `skip_terminal`), the
continued window's final fill, the recovered publication and the restarts.
The validation's rounding rule accepts every one of these runs, the deep
fractional closes of `fractional` and `fractional_to_zero` among them.

**Faults are refused before commit and on a read.** `ldg3342_witness.R`:

| State | Result | What the store holds after |
| --- | --- | --- |
| Complete run, clean | returns | DONE; 4 headers, anchors 1 opening and 1 P4 |
| A header lost in the terminal write | `ledgr_diagnostic_corrupt` (coverage) | FAILED; the opening posting and its anchor, the exception row, nothing of the fold |
| A pair lost in the write | `ledgr_diagnostic_corrupt` (coverage) | the same |
| The fill's anchor lost in the write | `ledgr_diagnostic_corrupt` (anchor evidence) | the same |
| The opening anchor lost at initialization | `ledgr_diagnostic_corrupt` (anchor evidence) | FAILED; the opening posting without its anchor, as planted |
| The fold's summary lost in the write | `ledgr_diagnostic_corrupt` (summary evidence missing) | FAILED; the opening posting and its anchor, the exception row, nothing of the fold |
| The summary's hash changed in the write | `ledgr_diagnostic_corrupt` (summary evidence) | the same |
| A weekly hold over ten days, its header's time moved onto the next day's bar (a scheduled skip) in the write | `ledgr_diagnostic_corrupt` (header evidence) | FAILED; the exception row, nothing of the fold |
| The same run, its first stored row's time moved a day before the run in the write | `ledgr_diagnostic_corrupt` (sequence evidence) | the same |
| Stopped prefix, clean | returns | INCOMPLETE; 1 header, the opening anchor |
| Stopped prefix, its header lost | `ledgr_diagnostic_corrupt` (coverage) | FAILED |
| The strategy raises after a fill | its own strategy error | FAILED; the opening posting and its anchor, no header, no P4 anchor, no fill |
| The same run, second attempt | returns | DONE; one opening posting, one opening anchor, the headers of this attempt only |
| Preparation fails | its own error | FAILED; the opening posting and its anchor |
| Openings of zero, three and negative zero | returns | one opening posting and one opening anchor: nothing is made up for a zero |
| That trace cut after its last block (all holds) | | the next sequence is the last header's tail plus one (13), past the last stored row (9) |
| A fold without a pulse | returns | no header, no anchor |

The refusals on a read are the suite's (test-persistence-fold-evidence.R,
"fixed and membership diagnostic decoders refuse..."): on a fixed and on a
membership universe, the five earlier damages moved to the pair row, and ten
new faults: a missing header, a header one cell too long (an overlap), a
header with one hold too few, a missing opening anchor, an extra anchor, an
anchor with the wrong phase, an anchor tied to another ledger event, a fill
anchor and an opening anchor changed by 0.125, and an outside-axis bar in
place of a held instrument's close. Each refuses the whole trace and a read
of one other instrument at the last pulse. A duplicated header or anchor is
refused by the table's key. In the same case a weekly hold's header is moved
onto the next day's bar, with every count unchanged, and refuses the whole
trace and a read of its decision; so do its first stored row moved a day
before the run and its last moved a day past it (close review rounds 1 and
2, below). The recovered publication and the finalization
after a committed fold are the family `recovered` (equal, anchors complete).

**Three gaps the close review found, closed after the gate window.** Round 1
of workstream 72's close review showed two single faults that the build of
`48c16211` committed: a header moved to another time (the chronology was
checked between headers only), and a fold's summary missing or with a
changed hash (the summary was read only where a read cache exists, which
the fold's connection does not have). Now the recording time may not fall
from one stored item to the next in sequence order, and a header must carry
the time of the stored row after its block: every pulse with instrument
decisions ends in a reconciliation or a stop row, so that row names the
header's pulse. The summary's presence and hash are checked on every
validation. The three rows above and the suite case witness them; on the
build of `48c16211` the two suite expectations fail and the three planted
runs commit.

Round 2 showed a third fault of the first kind: one physical row's recording
time changed (the first row to the day before the run, or the last row to
the day after it) still passed, on a read and before commit. A physical
row's recording time must now equal its decision time; the fold and the
exception writer set both from the one pulse. The fourth weekly row above
and four more suite expectations witness it; those four fail on the build
of round 1's correction. What this does not catch: the pulses of a run are
not stored as a list, so a physical row whose two time fields are changed
together, to a time its neighbours in the sequence allow, passes, and so
does a header moved together with the stored row after its block. That is
several stored facts changed in step, which the validation does not claim
to detect (synthesis 2.2, its last paragraph).

**A detector that is removed is missed.** On a scratch build without the
anchor refusal (`ldg3342_gut.R`) that suite case fails 12 expectations and
errors once, and the witness reports the two lost anchors as returned runs.

**The axis.** One resolver in SQL serves the validation and the decoder: the
provider's rule (sets by effective time, knowledge time and set; eligible at
the later of the two; a member while its latest eligible set is not older
than the latest eligible complete set; an applicable interval fact
overrides; then held nonmembers by instrument). It is checked against the
provider wherever a run commits: the validation before commit compares every
stored decision's sequence and stored order with the resolved axis, so a
difference between the two refuses the run. It refuses none of the 50
families (complete sets with an exit and a re-entry, a partial set, interval
facts, 30 rotating members with a growing tail of held nonmembers, halted
members, empty axes, scheduled skips) and neither private run (7,557 headers,
3.79 million cells), and the rebuilt holds equal the frozen traces row for
row. Sets and interval facts cannot share a universe (finding 4).

**The store gate.** A schema-128 store is an older store and refuses with
`ledgr_store_rebuild_required`, as do a newer, an unmarked and a mismatched
one (test-persistence-current-format.R); no code reads codec rule 1.

**Purity.** A read registers two temporary relations (the run's axis and its
configured openings) for the length of one statement and writes nothing: the
suite's stored-row comparisons around reads now include the two new tables
(test-result-reads-and-explanations.R). The validation builds no hold row:
its relations are per pulse, per span, per anchor and per stored decision,
and the closes of the omitted cells are counted from the bars per pulse. A
filtered read builds the holds of the asked instrument or pulse only; a read
of one cell whose decision is a stored row resolves no axis.

**Tests.** Changed as mapped in the inventory above: the format literals and
the two catalogue fixtures (their value diff against the accepted DDL is in
the fixtures' PROVENANCE.md), the five damages and the ten new faults of the
fold-evidence case, the position-history helper of test-fold-accounting.R
(it now records the ledger event of each change), and the two new tables in
the "a read writes nothing" comparisons. One test was not in the inventory
(finding 8); a second changed its setup after the close review (finding
11).

## LDG-3343: the explanation's position from the anchors

The explanation of a decision read its economic-time position by replaying
the whole ledger. It now reads the run's anchors through their ledger events,
where every opening anchor has exactly one opening posting of exactly that
quantity; any other opening (a carried window's lots) keeps the replay. All
explanation tables of the 50 families and the two private runs equal their
frozen records. `ldg3343_witness.R`:

| Build | Plain opening | Carried opening (configured 164 ulps from its lot) |
| --- | --- | --- |
| Final | the anchors; equal to the replay | the replay |
| Without the eligibility test (`ldg3343_gut.R`) | the anchors; equal to the replay | the anchors; the configured position in place of the replayed one |

Findings 7 and 9 bound this record.

## LDG-3341: the summary from the fold

The candidate equals the frozen records on every family and on both private
runs, on a first read and after reopen; its stored rows equal the base's
table for table (`run.R --stored`, `compare.R`). `ldg3341_witness.R` prints
the same lines on the base and on the candidate, and these on a scratch
build without the two explicit validation calls:

| State | Base and candidate | Without the two calls |
| --- | --- | --- |
| Registered, never executed | empty summary, coverage 0 | the same |
| Fold without a pulse | returns; empty summary | the same |
| Fold without a pulse, a stray stored row | `ledgr_diagnostic_corrupt` | returns |
| Complete run, one hold row lost in the write | `ledgr_diagnostic_corrupt`; the run is FAILED with its exception row only | DONE; refused only by a later read |
| Stopped prefix, one hold row lost | `ledgr_diagnostic_corrupt`; FAILED | INCOMPLETE; refused only by a later read |
| Fold raises | its own strategy error; validated after the exception row | its own error; not validated |
| Fold raises, its row stored under another sequence | its own strategy error; validated | its own error; not validated |

## LDG-3210: the gate window

Run once on 2026-12-17 at the maintainer's word, from a clean checkout at
the protocol's commit: the pinned base library (product `2fc398a0`) against
the installed build of commit `48c16211`, so the change of LDG-3341 is in
the candidate arm too. Records, slot copies and logs are outside the
repository; the figures here are medians and counts.

**The window is a valid record and every gate passed.** 160 slots, none
dead; no foreign R process in this window or in the A/A window
(`timing/gates.R`: host clear, `CUT43_GATES_PASS`, checker exit 0). The four
ratio gates are judged against the A/A ratios of the base window above, all
inside the screen.

| Gate | Base | Candidate | Judged | Limit |
| --- | --- | --- | --- | --- |
| Validation before commit | 2.69 s | 0.32 s | 0.32 s | 0.75 s |
| Validation on a first read | 2.75 s | 0.35 s | 0.35 s | 0.75 s |
| Validation peak, unscheduled run | 4,536 MiB | 1,227 MiB | 1,227 MiB | 1,536 MiB |
| Validation peak, scheduled run | 1,223 MiB | 1,224 MiB | 1,224 MiB | 1,536 MiB |
| Later full table | 1.85 s | 2.24 s | 1.21 | 1.60 |
| Later history | 4.02 s | 2.28 s | 0.57 | 1.05 |
| First full table | 4.78 s | 2.76 s | 0.58 | 1.05 |
| First history | 7.13 s | 3.08 s | 0.43 | 1.05 |
| Later decision | 2.51 s | 0.75 s | 0.75 s | 1.00 s |
| First decision | 5.65 s | 1.34 s | 1.34 s | 2.00 s |

**What got slower or larger.** The unscheduled later full-table read is
gated and passes; the other regressions below are recorded without a gate.
All of it is the cost of rebuilding holds on a read and of one anchor per
fill.

- A later full-table read of the unscheduled run: 1.85 to 2.24 s (1.21,
  inside its gate of 1.60).
- A later full-table read of the month-start run: 0.17 to 0.35 s (2.0
  times). The gate names the unscheduled run only.
- The two made-up fill shapes (a fill on every instrument on every pulse):
  the run is 7% slower, its process peak 19% higher and its store 16% larger,
  and the validation on a read takes 0.70 and 1.00 s against 0.60 and 0.88 s
  (table below). The 0.75 s gate is on the real run; on the 2 million fill
  shape the validation is above that figure, as it was on the base.

**The six invocation cells**, recorded and not gated. No cell is slower
beyond its A/A noise.

| Cell | Base | Candidate | Paired change | A/A noise | Peak, base to candidate | Validation, candidate |
| --- | --- | --- | --- | --- | --- | --- |
| `run_sharadar_long` | 12.39 s | 11.31 s | -1,112 ms | 54 ms | 1,813 to 1,307 MiB | 0.20 s |
| `run_sharadar_short` | 8.17 s | 7.76 s | -394 ms | 53 ms | 1,660 to 1,303 MiB | 0.19 s |
| `run_dense` | 1.72 s | 1.38 s | -332 ms | 10 ms | 411 to 339 MiB | 0.05 s |
| `sweep_sharadar_short` | 7.79 s | 7.74 s | -55 ms | 45 ms | 1,238 to 1,274 MiB | none |
| `sweep_dense` | 2.08 s | 2.10 s | +6 ms | 10 ms | 298 to 296 MiB | none |
| `run_sharadar_long_unscheduled` | 31.27 s | 23.33 s | -8,042 ms | 98 ms | 5,532 to 1,405 MiB | 0.32 s |

The sweeps keep no trace; the 36 MiB on `sweep_sharadar_short`'s peak is
recorded without a noise figure (peaks have none). On the unscheduled run
the validation before commit lifts the process by 99 MiB (3,986 MiB on the
base) and is still the last rise to that run's peak. A run validates once
(three times on the base).

**The four read cells.** The month-start cell is the other read family the
protocol registers; the proof families are not timed.

| Cell | First read | Later read | Validation | Process peak of the slot |
| --- | --- | --- | --- | --- |
| `read_full_unscheduled` | 4.78 to 2.76 s | 1.85 to 2.24 s | 2.75 to 0.35 s | 4,536 to 3,251 MiB |
| `read_history_unscheduled` | 7.13 to 3.08 s | 4.02 to 2.28 s; the other instrument 4.13 to 2.54 s | 2.74 to 0.36 s | 4,533 to 1,224 MiB |
| `read_point_unscheduled` | 5.65 to 1.34 s | 2.51 to 0.75 s | 2.74 to 0.36 s | 4,533 to 1,225 MiB |
| `read_full_scheduled` | 0.71 to 0.60 s | 0.17 to 0.35 s | 0.51 to 0.23 s | 1,223 to 1,224 MiB |

The cold snapshot opening is 3.5 s in both arms and sets about 1,220 MiB of
every read process before any diagnostic work. The full-result peak is the
first row: 3,251 MiB with the 3.78 million rows built.

**Phase sampler, final candidate** (`timing/marks.R` with
`timing/steps_final.txt`, one untimed process each; the base is in the entry
section above):

| | Unscheduled | Month start |
| --- | --- | --- |
| Run | 23.8 s, peak 1,451 MiB | 11.4 s, peak 1,342 MiB |
| Validation in the run | 0.39 s in 1 call | 0.31 s in 1 call |
| Summary, exclusive of validation | 0.08 s | 0.06 s |
| Terminal build and write, layout to commit | 1.86 s (1.43 s exclusive) | 0.90 s (0.58 s exclusive) |
| After the commit | 0.01 s | 0.01 s |
| First full read | 3.0 s for 3,777,701 rows, peak 2,526 MiB | 0.8 s for 195,687 rows, peak 1,243 MiB |
| Validation in that read | 0.56 s | 0.42 s |
| Decode, exclusive of validation | 2.35 s | 0.30 s |
| R heap maximum, run and read | 944 and 740 MiB | 944 and 130 MiB |

Where the memory rises: snapshot verification takes about 1,100 MiB in
every process; the feature series about 107 MiB in a run; the validation's
axis query 106 MiB in the unscheduled run and nothing above the snapshot's
level in a read; the decode query 1,281 MiB in the unscheduled full read,
which sets that read's peak. The validation builds nothing in R. DuckDB's
own memory was not read apart from the process working set.

**Scale shapes, base to final candidate** (`timing/shapes.R`, made-up data,
scale 1; one process each):

| | `held_nonmembers_long` | `fills_1500k` | `fills_2000k` |
| --- | --- | --- | --- |
| Run | 4.9 to 3.3 s | 23.9 to 25.6 s | 31.4 to 33.6 s |
| Process peak of the run | 1,318 to 785 MiB | 1,677 to 2,001 MiB | 1,851 to 2,213 MiB |
| Store | 134 to 87 MiB | 332 to 385 MiB | 430 to 499 MiB |
| Stored rows (`run_diagnostics`) | 5,001 | 15,201 | 20,201 |
| Pair rows | 200 | 1,499,900 | 1,999,900 |
| Hold rows stored | 952,300 to 0 | 0 | 0 |
| Headers | 5,000 | 15,000 | 20,000 |
| Anchors | 200 | 1,499,900 | 1,999,900 |
| Holds a full read rebuilds | 952,300 | 0 | 0 |
| Logical rows | 957,701 | 3,015,001 | 4,020,001 |
| Validation on a read | 0.78 to 0.24 s | 0.60 to 0.70 s | 0.88 to 1.00 s |
| Process at the validation's exit | 1,117 to 559 MiB | 865 to 983 MiB | 1,033 to 1,170 MiB |
| One history explanation | 1.64 to 1.22 s | 5.97 to 1.26 s | 8.15 to 1.74 s |

Every validation exit is below the 1,536 MiB figure.

**Storage of the two real runs.** Rows by table and kind are the third
column of the table under LDG-3342 (3,712,905 hold rows before, none now;
7,557 headers and 79,142 anchors added; stored rows and pair rows
unchanged). Store file after the run, from the phase sampler's stores (the
same runs as the read cells'): unscheduled 907 to 626 MiB, month start 621
to 608 MiB, over a registered input store of about 598 MiB in both forms.
No saving is claimed from a row ratio.

**Buffers** (read from the code, not measured). The terminal transfer
expands at most 65,536 rows per batch. The writer holds one chunk for
stored rows and one for pair rows, each of the smaller of 65,536 rows and
the rows the fold can write; headers and anchors pass through in pieces of
at most 65,536 rows without a buffer of their own. Through them on the two
real runs: 102,291 stored rows, 79,096 pair rows, 7,557 headers and 79,142
anchors; residual hold rows 0.

**After the window.** Rounds 1 and 2 of the close review changed the
validation (three checks, under LDG-3342 above), so the window measured the
build before those changes. Whether the record stands for the corrected
build is the maintainer's decision (the protocol's last paragraph); it was
not rerun. One informal cold validation of the stored unscheduled run on
the measured build and on the corrected one, in one sitting, with every
statement wrapped and a package check running beside them: 0.66 s and
0.69 s, and no rise of the process peak during either. In the corrected
one the summary read takes 0.02 s and the changed interval statement
0.04 s against 0.01 s. A first read read the summary on the measured build
too (twice, where a read cache exists; once now); the validation before
commit gains that read. The decoder is unchanged. These two figures are
not a gate result. On 2026-12-17 the maintainer let the window's record
stand for the corrected build, without a fresh measurement.

## LDG-3344: identity and final verification

**Identity.** On the stored unscheduled full-history run, base against final
candidate: snapshot ids, snapshot hashes and hash rule (5) equal; run
configuration hash equal (the configuration JSON differs in its two store
paths only); feature-engine version equal; ledger event count equal. Every
economic and explanation table of the 50 families and the two private runs
equals its frozen base record, on a first read and after reopen (above).
The store is schema 129 under diagnostic codec rule 2. The store
fingerprint is the canonical JSON of the format bindings; it differs from
the base's in exactly two values, `ledgr_diagnostic_codec_rule_version`
(1 to 2) and `ledgr_experiment_store_schema_version` (128 to 129).

**Final verification**, on a library installed from the product code of
`48c16211`: the whole suite with debug on and with debug off (77 files,
8,300 expectations each, none failed); `tools/debug-comparison.R` identical
on 12 workloads and 57 outputs; package build and `R CMD check` Status: OK;
the blocking lint on 229 files without a finding. Run again on the tree
corrected after rounds 1 and 2 of the close review, with the same results
(8,310 expectations in each mode, none failed), and `check.R` on the 50
families and the two private runs, on a first read and after reopen.

**Contract text.** The three passages of synthesis Section 3 are installed
in `inst/design/contracts.md`. One sentence is not the synthesis's ("It
binds snapshot hash rule 5 and diagnostic codec rule 2.", because "without
changing the table catalogue" is false of schema 129). One is not
installed: private transient preparation or proof reuse, which was not
built. The fold-core passage that sent the certified clean pairs "and
holds" to the codec buffer was outside the three accepted replacements; at
the close the maintainer had it replaced with the review's text.

## Closed

Workstream 72's close review passed in round 3 (reports in the packet:
`ws72_close_review.md`, `_round2.md`, `_round3.md`). On 2026-12-17 the
maintainer accepted it and the close of the cut ("all accepted"). Put to
him and accepted:

- the review, with the three gaps it found in the validation and its two
  stated limits (changes made in step across several stored facts; finding
  13);
- the gate window's record stands for the corrected build (finding 12);
- the fold-core contract sentence is replaced with the review's text;
- the production abort in `ledgr_facts_moved`, the two changed test setups
  (findings 8 and 11), the validation's order and cause words (finding 10)
  and the contract sentence that differs from the synthesis.

Findings 1 to 4 and 6 stay recorded here and were not put to him
separately; findings 7 and 9 were reported to him and are taken as
accepted with the review (Claude's reading). Nothing is pushed.
