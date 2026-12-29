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

- **Pin.** Three `SET SESSION` statements per open, on every connection
  `ledgr_store_open()` opens, before the store-existence probe and the first
  format read. That is three more statements per open; the per-open cost is
  owed (below).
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

Six runtime files: 119 lines added, 5 removed, net 114. The estimate was 50
to 70 in seven files. About 35 of the lines are comments and the refusal's
message in `R/store-gate.R`. The recovery hunk will add about 2.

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
