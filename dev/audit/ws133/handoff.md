# Cut 70 (WS133, LDG-3459): implementation handoff, part 1

Role: record. From the WS3/WS9 agent, 2026-12-29, for the independent Type 1
close review and the release coordinator. Branch
`fix/ws133-shared-settings`, based on `integration/v0.3.0` at `a4813f38`.
Not merged. I do not review this myself.

Authority: the registered cut (`tickets.yml`, Cut 70) and revision 3 of the
proposal with its dispositions (`dev/audit/ws3_ws9/correctness_b_proposal.md`
on `audit/ws3-ws9-v0.3.0`).

**Part 1 is LDG-3459 without its recovery hunk.** The pre-commit check in
`ledgr_recover_run()` (`R/derived-state.R`) waits for WS123, as the
coordinator ordered. LDG-3460 (inventory and controls) is not started.

## What changed

| File | Change |
| --- | --- |
| `R/store-gate.R` | The three setting names; the pin (`SET SESSION`, three statements) called in `ledgr_store_open()` right after the Roaring statement; the release (`RESET SESSION`); the refusal; the one-statement check. The store gate's existing statement also reads the three values, and the gate refuses after its format refusals |
| `R/public-api.R` | `ledgr_db_init()` releases the pin before it returns the connection |
| `R/snapshots-list.R` | One check before each return: the empty list and the full one |
| `R/snapshots-info.R`, `R/db-schema-validate.R` | One check before the return |
| `R/snapshots-seal.R` | A check before an already-sealed return; a check as the last statement before the commit; the FAILED-marker guard |
| `R/condition-reference.R`, `man/ledgr_condition_classes.Rd` | The new class |
| `inst/design/contracts.md` | Connections and cross-connection durability |
| `NEWS.md` | A short section for users |
| `tests/testthat/test-persistence-connections.R` | Four rule-named cases |

No SQL statement is edited. No format, identity or signature change. No
statement is added to the gate or to the warm run path: the gate reads the
values in the statement it already issued.

## As built

- **Pin.** Three `SET SESSION` statements, sent to the driver in one call,
  on every connection `ledgr_store_open()` opens, before the store-existence
  probe and the first format read. Part 2 below has the measured cost and
  why it is one call.
- **Check.** Accepted values: `ASC` or `ASCENDING`, case-insensitively;
  `NULLS_LAST` only; the empty collation. The first refused setting, in the
  order order, null order, collation, is reported with its value.
- **Seal.** The FAILED-marker guard runs one check with the seal error as
  parent. If a refused setting is in force it raises the settings class and
  writes no marker. If the check itself cannot run, the marker is written
  as before: it stays best-effort.
- **Handover.** `RESET SESSION` for the three settings, before
  `ledgr_db_init()` returns. A failure closes ledgr's connection.

## Things the reviewer should rule on or know

1. **The class name and its parent.** `ledgr_duckdb_setting_unsupported`,
   inheriting from `ledgr_invalid_con`. The proposal asks for one public
   class with the setting and the value and names neither. A handler for
   `ledgr_invalid_con` now also catches a refused setting; I think that is
   right, since both say the connection cannot be used as it is.
2. **Where seal's checks can fire.** Seal's helpers call the store gate
   again after `snapshot_id` is evaluated. A setting left changed by a lazy
   `snapshot_id` is therefore refused at that later gate, before the
   transaction. The pre-commit check and the marker guard cover a change
   after those gates, inside seal's own transaction. The test reaches them
   by changing the setting at the hash boundary with a mock; I found no
   ordinary caller input that reaches that window. They are the proposal's
   checks and I built them; the reviewer may judge whether both earn their
   place.
3. **`ledgr_snapshot_create()` has no check beyond the gate,** as the
   proposal says.

## The defect the cut fixes, with its reproduction

[`defect_repro.R`](defect_repro.R), one argument: an installed ledgr library
or a checkout. A peer connection opens an empty store file and sets one
setting for the instance. ledgr then builds a snapshot in that store by
path and runs a strategy on two instruments, `alpha` and `Alpha`;
`ledgr_db_init()` opens a second such store; and `ledgr_validate_schema()`
is called on the connection it returned. DuckDB 2.0.1.

| Peer's setting | Integration build `b5f06b03` | This branch |
| --- | --- | --- |
| none | all three succeed | all three succeed |
| `default_order = 'DESC'` | Snapshot and run: stops with "Schema catalogue mismatch", an unclassed error that blames the store. Validation of the returned connection: the same | Snapshot and run succeed, equity 100, 100, 103. Validation of the returned connection is refused with `ledgr_duckdb_setting_unsupported`, naming `default_order` and `DESC` |
| `default_null_order = 'NULLS_FIRST'` | all three succeed | Snapshot and run succeed. Validation of the returned connection is refused, naming the setting |
| `default_collation = 'nocase'` | Snapshot is built; the run stops with `ledgr_diagnostic_corrupt` ("Diagnostic codec association evidence is corrupt"), which blames the run's record | Snapshot and run succeed. Validation of the returned connection is refused, naming the setting |
| all three | as for the descending order | as above |

So on the unpatched build ledgr's own connections fail, with messages that
point at the store or the run, because of a setting another connection made.
The silent differences of investigation B (28 surfaces: reversed lists,
merged case-distinct IDs, another run's rows) are LDG-3460's controls and
are not shown by this script.

## Verified

ledgr at this branch, loaded from the worktree with debug on, DuckDB 2.0.1.
Topic runs only.

| Check | Result |
| --- | --- |
| `test-persistence-connections.R` | 10 tests, all expectations pass |
| Six further store, snapshot and recovery topic files | 1,017 expectations pass, none fail |
| The same connections file against the installed integration build `b5f06b03` | The four new tests fail, as they should |
| How DuckDB 2.0.1 reports the settings | Default order reads `ASCENDING`, a set one `ASC`. `SET SESSION` leaves a peer's values alone. `RESET SESSION` makes the connection follow the instance again. Extra select items beside the gate's wildcard work |

New test cases, by rule:

- **Pin.** A peer sets descending order, nulls first and `nocase` on the
  instance. A snapshot built and a run made through ledgr's own connections
  give the same root, fills and equity as on a clean store (case-distinct
  instruments `alpha` and `Alpha`). The owned connection reads the pinned
  values and the peer reads its own. A list by path is in creation order.
- **Check.** Five refused values on a supplied connection, across list,
  info, validate, seal and create: the class, its parent, the setting and
  the value. An argument refusal after the gate follows the settings
  refusal. Nothing is written. The other accepted spellings pass. An
  unmarked store still says to rebuild.
- **Before an effect.** A lazy argument that leaves a setting changed: list
  (full and empty), info, validate, seal. A change inside seal's transaction:
  refused before the commit. The same with a hash failure: the settings
  class with the seal error as parent, and the snapshot stays `CREATED`. A
  genuine failure under admitted settings still marks `FAILED`.
- **Handover.** `ledgr_db_init()` succeeds under a peer's settings; the
  peer's values are unchanged; the returned connection reads the peer's
  values, is refused like any supplied connection, and follows a later
  change.

Each protection removed in turn, once, in one process (a one-off, not a
standing check). Every removal makes at least one expectation fail:

| Removed | Failing test lines |
| --- | --- |
| Pin | 150 |
| Gate check | 191, 295 |
| List, empty-result check | 236 |
| List, return check | 233 |
| Info, return check | 238 |
| Validate, return check | 240 |
| Seal, already-sealed check | 268 |
| Seal, FAILED-marker guard | 260 |
| Seal, pre-commit check | 252, 256, 260 to 262 |
| Handover reset removed | 18 lines: the returned connection stays pinned, so nothing is refused |
| Handover with a plain `RESET` | The same and line 292: the peer's values change |

## Footprint

Six runtime files: 123 lines added, 5 removed, net 118 (after part 2's
one-call pin). The estimate was 50 to 70 in seven files. About 38 of the
lines are comments and the refusal's message in `R/store-gate.R`. The
recovery hunk will add about 2.

## Owed

- The recovery hunk in `ledgr_recover_run()`, after WS123 lands, with its
  witness.
- LDG-3460: the inventory with dispositions and the controls with their four
  arms.
- The same checks on DuckDB 2.0.0.
- The per-open cost of the pin on normal and joined opens, in the short-book
  comparison, and the confirmation that the gate's statement count is
  unchanged.
- The insertion-order witness with its sensitivity control.
- One witness that a peer's settings do not reach the three private
  in-memory connections. Building a snapshot and initialising a store under
  a peer's settings exercise two of them today; the CSV reader is not
  covered yet.
- The whole suite with debug on, the debug comparison and the package
  checks, through the machine queue.

## Left alone

- `tickets.yml`: the tickets stay `pending`.
- `R/derived-state.R`: WS123 first.
- The Roaring statement: unchanged.
- The two findings routed elsewhere by the maintainer (section 9 of the
  proposal).

## Part 2: LDG-3460 and the owed evidence

Execution and evidence work was handed to Codex on the coordinator's
instruction, under my ownership ([task](codex_task.md),
[its report as received](codex_report.md)). I reviewed everything it
returned, reran it, and changed what is listed under "My corrections". The
close review is independent of both of us.

### What exists now

| Item | File | Result |
| --- | --- | --- |
| Statement inventory with one disposition per statement (LDG-3460) | [inventory.md](inventory.md) | 106 statements on the six entries and on init, and the init DDL. I accept the dispositions as proposed. **Four rows are OPEN**, all recovery writes: the two equity deletes, the terminal status update and the telemetry upsert. Their entry checks exist; the check before the recovery commit does not until the recovery hunk lands. They close with it |
| Three standing control tests (LDG-3460) | `tests/testthat/test-persistence-connections.R` | Case-distinct run identities (`Alpha`, `alpha`, and two non-ASCII IDs) with surviving other-book rows for the status update, the equity delete and the telemetry upsert; marks of a snapshot whose ID differs only in case; ascending pulse and ledger axes under a descending default. Exact cash, equity, positions and ledger from hand arithmetic |
| The arms that remove a protection | [controls.R](controls.R), [2.0.1](controls_2.0.1.csv), [2.0.0](controls_2.0.0.csv) | For each of the three controls: with the pin, the exact reference; pin removed, the gate refuses with the settings class; pin and gate check removed, **the defect returns** (both books' rows read and written; the sibling snapshot's marks 40, 41, 42; a reversed axis and replay); a change between two statements without the pin, the defect returns; a supplied connection, refused with the gate and wrong without it. A lazy argument that leaves a setting changed: the list's return check refuses, and without it the reversed list is returned |
| DuckDB 2.0.0 | the same scripts with `--duckdb-lib=` | The connections topic passes on both versions (13 tests). The 27 control observations are equal on both. The defect reproduction gives the same outcomes on both |
| Per-open cost | [open_cost.R](open_cost.R) and its CSVs | Below |
| Insertion order | [insertion_order.R](insertion_order.R), [2.0.1](insertion_order_2.0.1.csv), [2.0.0](insertion_order_2.0.0.csv) | A's three bars are separated by two batches of 125,000 filler bars, giving 250,003 rows in seven row groups on both versions. With a peer's `preserve_insertion_order = false`, two threads and a 768 MB limit, the unordered A-only scan (`snapshot_id = 'large' AND instrument_id IN ('A')`) came back out of insertion order in 35 of 50 tries on DuckDB 2.0.1 and 42 of 50 on 2.0.0. On each version, the cold run, recovered state, pulse axis, snapshot root and complete staged-worker substrate are identical under true and false; cash is 100, 89, 89 and equity is 100, 100, 101. The script stops if the control count is zero |

### Limits, as Codex states them and I confirm

- **Two arms are unreachable today** for the identity and marks controls: a
  lazy argument on reconstruction. Its arguments are forced before the gate,
  and the check before the recovery commit does not exist yet. They become
  reachable with the recovery hunk.
- **Where the defects show.** With the gate removed, the public
  `ledgr_state_reconstruct()` does not return wrong economics for these
  fixtures; it stops with other refusals (`ledgr_invalid_args`,
  `ledgr_run_snapshot_mismatch`, `ledgr_invalid_accounting_event`). The
  defects return in the statements' producers, which the controls call
  after the real gate, with every write rolled back. That is what the
  controls show, and it is labelled so in the record.
- **Workers.** The insertion-order witness calls the worker stage and take
  consumers in one process. No worker process was started; workers read the
  parent's staged substrate, not the store.
- **The three private in-memory connections.** Initialising a store and
  building a snapshot under a peer's settings exercise the schema reference
  and the admission connection. The CSV reader has no witness yet.

### Per-open cost

Preparation only: Balanced plan, shared machine while two qualification
runs were active. Not a timing gate.

| Measure | Result |
| --- | --- |
| Calls into the driver during the store gate | 1, on this branch and on the integration build `b5f06b03`: unchanged |
| Calls into the driver per open and close | 5 with the pin, 4 without, 4 on integration: one more call, carrying three statements |
| The pin alone, 2,000 repetitions, DuckDB 2.0.1 and 2.0.0 | One call with three statements: 1.0 to 1.4 ms. Three calls: 2.2 to 2.6 ms. Same effect on the session, the peer untouched |
| Per open, 300 alternating pairs, pin against a no-op | Median paired difference 1.5 ms on a normal open and 2.1 ms on a joined one, on opens of 44 to 49 ms and 33 to 35 ms |
| Per short durable book (three pulses), 40 alternating pairs | Median paired difference 14 ms on books of about 0.83 s: about 2% |

So the pin costs one to two milliseconds per open, and about 2% on a very
short durable book, which opens the store several times. That belongs to
the short-book question the release campaign measures against v0.2.2; it is
recorded here and not gated.

### My corrections to what Codex returned

- **One call for the pin.** Codex's first measurement used a clock with a
  10 ms step and showed no difference. With a fine clock the three separate
  calls cost 2.2 to 2.9 ms per open. I changed `ledgr_store_settings_pin()`
  to send the three statements in one call, and the release likewise. The
  statements, their order and their effect are the same; the cost is about
  halved. Topic tests and all 27 controls were rerun after the change.
- **No home-directory path in the scripts.** The DuckDB 2.0.0 library is now
  the `--duckdb-lib=` argument.
- **The scripts find the checkout from their own location**, so they run from
  any working directory.
- **A fine clock, paired differences and 40 books** in the cost script.

Commands, each one fresh R process, from any directory:

```
Rscript dev/audit/ws133/topic.R . 2.0.1 persistence-connections
Rscript dev/audit/ws133/topic.R . 2.0.0 persistence-connections --duckdb-lib=<DuckDB 2.0.0 library>
Rscript dev/audit/ws133/controls.R . 2.0.1
Rscript dev/audit/ws133/controls.R . 2.0.0 --duckdb-lib=<DuckDB 2.0.0 library>
Rscript dev/audit/ws133/defect_repro.R <checkout or library> [--duckdb-lib=<library>]
Rscript dev/audit/ws133/open_cost.R . 2.0.1
Rscript dev/audit/ws133/insertion_order.R . 2.0.1
```

### Verified after part 2

Seven store, snapshot and recovery topic files, loaded from the worktree
with debug on, DuckDB 2.0.1: 62 tests, 1,203 expectations, none fail.

### Still owed

- The recovery hunk in `ledgr_recover_run()` after WS123 is integrated,
  with its witness; then the four OPEN inventory rows and the two
  unreachable control arms close.
- A witness for the CSV reader's private connection.
- The whole suite with debug on, the debug comparison and the package
  checks, through the machine queue.

(Part 3 closes the first two.)

## Part 3: the recovery check, on WS123

The coordinator had me merge the published WS123 branch
(`origin/fix/m1-ws123`, `3e47ed89`) into this branch, a merge and no
rebase, and build the recovery check on its moved code. The merge was
clean. WS123 is being qualified separately; if it changes, this branch
merges it again.

### What changed

| File | Change |
| --- | --- |
| `R/derived-state.R` | `ledgr_recover_run()` calls `ledgr_store_settings_check(con)` as its last statement inside the recovery transaction: after `ledgr_rebuild_derived_state()`, before the commit. A refusal rolls the transaction back. `ledgr_state_reconstruct()` and a resumed `ledgr_run()` both pass through it |
| `inst/design/contracts.md` | Recovery named among the checks before an effect |
| `tests/testthat/test-persistence-connections.R` | The recovery witness; the CSV-reader witness |
| `dev/audit/ws133/` | The removal check gains the recovery arm; controls, inventory and the worker-path note from Codex's second task ([task](codex_task_2.md), "Second task" in [its report](codex_report.md)) |

Order of refusals in recovery, as M1 asked me to recheck: the store gate,
and with it the settings refusal, runs in `ledgr_state_reconstruct()`
before the source is bound, so a refused setting is reported before a
missing source or a conflicting binding when both apply. That is the
ordering the maintainer approved for the other entries. WS123's own cases
for the missing source and the conflicting binding run under admitted
settings and pass unchanged.

### Witnesses

- **Standing test.** A setting changed after recovery's last write, inside
  its transaction, is refused with the setting and its value; the run stays
  `FAILED` with no equity and no telemetry rows; the same recovery then
  publishes under admitted settings (one share bought at 11: equity 100,
  100, 101). The change is made through a replacement of
  `ledgr_publish_status()`, an existing internal boundary, because
  `ledgr_state_reconstruct()` has no lazy argument after its gate.
- **The two control arms that were unreachable are real now**, on the
  public `ledgr_state_reconstruct()` with a supplied connection, on DuckDB
  2.0.1 and 2.0.0:

  | Control | With the check | With only the recovery check removed |
  | --- | --- | --- |
  | Case-distinct identity: the collation changes just before the publication writes | Refused, naming `default_collation` and `nocase`; everything rolls back | **Committed:** both books, `Alpha` and `alpha`, are set to `DONE`; the upsert rewrites the other book's telemetry and leaves the recovered book without any |
  | Cross-snapshot marks: the collation changes after the source is proved, before the marks are read | Refused; everything rolls back | **Committed:** equity 100, 130, 131 from the sibling snapshot's marks instead of 100, 100, 101 |

  No other refusal fires first in either removed arm. These are the cases
  the check exists for.
- **Removal check**, one-off, rerun on the merged branch: every protection
  removed in turn fails at least one expectation; removing only the
  recovery check fails the recovery test.

### Inventory

No row is OPEN. The four recovery writes are CHECK: the check at the end of
the recovery transaction refuses a setting left changed and rolls back the
repair, the publication, the status and the telemetry writes. Codex
re-verified every line number in the files the merge moved; no other
disposition changed.

### Workers and insertion order

No worker process was started, and that is deliberate: no built-in public
call reads the store from a worker process. The parent hydrates the
history and stages it to the workers as a value; a worker takes that value
and runs the fold against a memory sink. [worker_path.md](worker_path.md)
traces it with file and line for sweep and walk-forward. So a peer's
`preserve_insertion_order` can only reach the parent's reads, which the
witness covers after its sensitivity control. If a later change makes a
worker read the store, this witness has to be extended.

### Verified on the merged branch

DuckDB 2.0.1 unless said, worktree loader, debug on, topic runs only.

| Check | Result |
| --- | --- |
| `test-persistence-connections.R` | 14 tests, 192 expectations, none fail; the same 14 tests pass on DuckDB 2.0.0 |
| Eight recovery, lifecycle, promotion and store topic files, WS123's among them | 817 expectations, none fail |
| The 27 control observations | Equal on DuckDB 2.0.1 and 2.0.0; rerun by me |

### Footprint

Seven runtime files against `a4813f38`, WS123's merged lines not counted:
130 lines added, 5 removed, net 125. Estimate 50 to 70.

### Owed now

- The whole suite with debug on, the debug comparison and the package
  checks, in the combined qualification.
- The independent close review.

## Part 4: the close review's patches

The independent close review ([close_review.md](close_review.md), committed
verbatim) is PASS_AFTER_PATCHES: no hole, no design concern, one evidence
item blocking the close.

| Finding | Disposition |
| --- | --- |
| 1. The insertion-order witness could not fail for the reads it is about (blocks close) | Replaced, evidence only, by Codex under [task 3](codex_task_3.md); [its report](codex_report_3.md). A's three bars now sit in different row groups, the sensitivity control is the consumer-shaped A-only scan, and both DuckDB versions are recorded. The insertion-order row of the evidence table above states the new observations: seven row groups, out of order in 35 of 50 scans on 2.0.1 and 42 of 50 on 2.0.0, every consumer result identical under `true` and `false`, cash 100, 89, 89 and equity 100, 100, 101. The script stops if the control count is zero. The reviewer's own variant saw five row groups and 50 of 50; the count is a property of the run, and any count above zero makes the witness valid |
| 2. The refusal named a remedy most entries lack (advisory) | Applied. The message and NEWS now say: set the three for this connection with `SET SESSION`, or reset the setting; `ledgr_snapshot_list()` also accepts the store's path. Class and fields unchanged. The refusal test asserts that the message names `SET SESSION` and that a supplied connection with the session value is admitted while the instance keeps `DESC` |
| 3. A snapshot proof is registered in memory before the settings check (advisory, no patch) | Recorded, unchanged. `ledgr_snapshot_ensure_verified()` registers the proof before the check refuses (`R/snapshots-seal.R`, `R/derived-state.R`). The reviewer found it harmless: the proof is the recomputed root and the hash statements do not follow the three settings. Moving the check into the shared helper is what revision 3 rules out |

Also from the review, no change needed: with the pin and the gate check
removed, the identity and marks tests stop at their first expectation, so
their hand values are never the failing line. The defect itself shows in
`controls.R` and in the order test.

Verified after the patches, worktree loader, debug on, DuckDB 2.0.1:
`test-persistence-connections.R`, 14 tests, 195 expectations, none fail.
The message change joins the next combined qualification run.
