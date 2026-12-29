# Cut 70 (WS133, LDG-3459 and LDG-3460): independent Type 1 close review

Role: record. Independent reviewer, clean context, 2026-12-29. Reviewed
`git diff 3e47ed89 9011e79d` on `fix/ws133-shared-settings` against the
registered cut, revision 3 of the proposal (`aa4fb8fc`), the maintainer's
boundary decision, the Type 2 response and the revision 3 coverage check.

## Verdict

**PASS_AFTER_PATCHES.**

The product change does what revision 3 says. I found no statement that
runs without the pin or a check before its effect, on owned or supplied
connections, and no design concern. One piece of LDG-3460 evidence cannot
fail and has to be replaced before close (finding 1). It needs no product
change: the corrected witness passes on both DuckDB versions.

Close also still waits for what the handoff lists as owed: the whole suite
with debug on, the debug comparison and the package checks. `tickets.yml`
still shows both tickets `pending`.

## Findings

### 1. The insertion-order witness cannot fail for the reads it is about. Medium. Blocks close.

- **Evidence.** `dev/audit/ws133/insertion_order.R:24-38` inserts
  instrument A's three bars first, then 250,000 filler bars of instrument F.
  The consumers at `:79-94` run with `universe = "A"`. Every unordered read
  they make returns A's three rows, which sit together in one row group. A
  parallel scan cannot reorder them. The sensitivity control at `:30-31`
  scans all 250,003 rows, so it shows the table can come back out of order,
  not that a consumer's read can.
- **Probe.** Same layout, `threads = 2`, `preserve_insertion_order = false`,
  DuckDB 2.0.1: the whole scan was out of order; a scan of A's rows alone
  was out of order in 0 of 200 tries. With A's bars spread over row groups
  it was out of order in 200 of 200.
- **Also.** `insertion_order.csv` holds DuckDB 2.0.1 rows only. Revision 3,
  section 5, asks for both versions.
- **Why it blocks.** This is the same weakness the Type 2 challenge found
  (finding 5, "could not fail"), and the witness is the only basis for not
  pinning `preserve_insertion_order`.
- **Patch, evidence only.** Insert one A bar, half the filler, one A bar,
  the other half, the last A bar. Make the sensitivity control the
  consumer-shaped scan (`snapshot_id = 'large' AND instrument_id IN ('A')`).
  Record the run on 2.0.1 and 2.0.0.
- **What to expect.** I ran that variant from a scratch copy, writing
  nothing to the checkout. On 2.0.1 and on 2.0.0: five row groups, the
  A-only scan out of order in 50 of 50, the cold run, the recovered state
  and the hydrated substrate identical under `true` and `false`, cash
  100, 89, 89 and equity 100, 100, 101. Both cold verifications of the
  250,003-row root passed.

### 2. The refusal names a remedy most entries do not have. Low. Advisory.

- **Evidence.** `R/store-gate.R:184` and `NEWS.md:37-38` say "pass ledgr
  the store's path". Only `ledgr_snapshot_list()` accepts a path
  (`R/snapshots-list.R:32`). Seal and info accept a snapshot handle.
  `ledgr_snapshot_create()`, `ledgr_validate_schema()` and
  `ledgr_state_reconstruct()` accept a connection only. The other remedy,
  "Reset the setting", changes the peer's instance when the value is
  instance-wide. `ledgr_db_init()` does not help either: its connection
  follows the instance.
- **The remedy that always works is not named.** Setting the three with
  `SET SESSION` on the connection that is passed. I ran it: under an
  instance with `DESC`, `NULLS_FIRST` and `nocase`, a supplied connection
  with the three session values is admitted and lists correctly.
- **Patch.** Message and NEWS: "Set the three for this connection with
  `SET SESSION`, or reset the setting. `ledgr_snapshot_list()` also accepts
  the store's path." No test pins the message text.

### 3. A snapshot proof is registered in memory before the settings check. Low. Advisory, no patch.

- **Evidence.** `R/snapshots-seal.R:102-108` and `R/derived-state.R:30-36`:
  `ledgr_snapshot_ensure_verified()` registers the proof in the process
  registry before the check refuses, and the refusal does not remove it.
- **Why it is harmless.** The proof is the recomputed root, and the hash
  statements do not follow the three settings. I recomputed the root on a
  supplied connection under `DESC`, `NULLS_FIRST` and `nocase`, in a store
  holding snapshots `Book` and `book`: both equal their stored roots.
  Moving the check into the shared helper is what revision 3 rules out.

## The questions

1. **Completeness.** No hole found. Every persistent open goes through
   `ledgr_store_open()` (`R/store-gate.R:344`); the only other
   `dbConnect` calls are the three private in-memory instances. The two
   statements before the pin (`R/snapshot-source.R:18`, the Roaring `SET`)
   do not depend on the settings. On supplied connections each of the six
   entries has its gate, and every statement after it is followed by a
   check before the return or commit, or is byte-keyed (create: a lazy
   `snapshot_id` that leaves `nocase` in force still wrote exactly `BOOK`
   beside `Book` and `book`). The inventory's write rows match the code
   (`R/derived-state.R:131`, `:136`, `:286`, `R/run-finalize.R:354`, seal
   `:161` and `:198`). Workers never open the store, and would be pinned if
   they did.
2. **Scope of SET and RESET.** Confirmed on 2.0.0 and 2.0.1 by behaviour,
   not only by `current_setting`: order, null placement in both directions,
   text equality with literals and bound values, grouping, distinct, joins,
   `IN`, window partitions, `UPDATE`, `DELETE` and the upsert. A peer's
   later `SET GLOBAL` does not reach a pinned session. `RESET SESSION`
   leaves the connection following the instance and leaves a peer's own
   session values alone. Plain `SET` and `RESET` are instance-wide, as the
   code comment says. The release is not in an exit handler and need not
   be: any error between pin and release closes ledgr's connection
   (`R/public-api.R:125`), and session values end with it.
3. **Checks before effects.** As revision 3 places them. In recovery the
   check is the last statement before the commit (`R/derived-state.R:36`);
   a refusal rolls back, the run stays `FAILED` with no equity or telemetry
   rows, and the same recovery then publishes. The marker guard raises the
   settings class with the seal error as parent and writes nothing; a
   genuine failure still marks `FAILED`.
4. **Refusal order.** As accepted. Observed on `ledgr_state_reconstruct()`:
   an active transaction refuses first with `ledgr_invalid_con`; the
   settings refusal precedes an unknown run, and so a missing source or a
   conflicting binding. No contract promises those first.
5. **One driver call.** Not atomic: a failing second statement leaves the
   first applied. Nothing proceeds: the open fails and the connection is
   closed, for the pin and for the release (both observed).
6. **Tests and controls.** 14 tests, 192 expectations pass. With the
   recovery check removed, lines 323, 324 and 331 fail. With pin and gate
   check removed, the collation, marks and order tests fail (lines 401,
   443, 475). Note: the identity and marks tests then stop at their first
   expectation, so their hand values are never the failing line; the defect
   itself shows in `controls.R` and at line 475. Values are hand-derivable.
   The 27 control observations are as claimed and equal on both versions.
   Limits: the seal mock is acceptable, since no caller code runs in that
   window; one process for the worker consumers is acceptable; the public
   reconstruct limit is closed by part 3's committed-defect arms. The
   insertion-order witness is not acceptable as built (finding 1).
7. **Contract, reference, help, NEWS.** Accurate and minimal, except the
   remedy wording (finding 2). `ledgr_invalid_con` is the right parent: the
   connection cannot be used as it is, and the class is raised only for
   supplied connections.
8. **Format, identity, signatures.** None changed. Seven runtime files, 128
   lines added and 5 removed, plus 5 documentation lines. About 40 are
   comments and the message. Nothing I would remove.
9. **Seven shapes and cost.** No loop and no per-row or per-pulse work. One
   driver call per open, one statement per public return or commit, none
   added to the gate.
10. **Scope and merge.** Nothing outside the cut. The merge `94ffa794` has
    an empty combined diff; its content against `3e47ed89` is the Cut 70
    first parent only. No local user path in `dev/audit/ws133/`.

## What I ran

DuckDB 2.0.1 unless said; scratch scripts, not committed; debug on.

- An engine-level scope probe on 2.0.1 and 2.0.0 (question 2).
- `test-persistence-connections.R` unchanged; with pin and gate check
  removed; with every settings protection removed; with only the recovery
  check removed.
- Probes through ledgr: the root under the three settings, a peer change
  after the pin, session values on a supplied connection, create after a
  lazy change, refusal order in reconstruction, failing pin and release,
  null-order aliases.
- The row-group probe and the spread-fixture variant of the insertion-order
  witness, the latter on both versions.
- Read both control records and compared them.

`pkgload::load_all()` left ignored build files in the checkout's `src/`.

## Confirmation of the close-review patches

**PASS**

1. **Finding 1.** The fixture puts 125,000 filler rows between successive A bars, placing all three in separate row groups. The unsorted A-only scan is the sensitivity control, and the script stops at zero out-of-order scans. Both records report seven row groups and a positive control, with 35 of 50 on DuckDB 2.0.1 and 42 of 50 on 2.0.0. A positive count establishes the required sensitivity, so fewer than 50 does not weaken this witness. Cold equity, recovered state, pulse axis, snapshot root and the full staged-worker substrate are identical under both settings on both versions. Cash is 100, 89, 89 and equity is 100, 100, 101. The insertion-order script was not rerun.
2. **Finding 2.** The refusal and NEWS name `SET SESSION` on the supplied connection. The condition classes and fields are unchanged. The test sets instance-wide `DESC`, checks the refusal for the literal `SET SESSION`, and confirms admission with session `ASC` while the instance retains `DESC` by session scope. Removing the remedy text fails the literal match, and omitting the session setting leaves the call refused. `ledgr_snapshot_list()` accepts a store path and opens its own connection (`R/snapshots-list.R:32`). The debug-on run on DuckDB 2.0.1 passed all 195 expectations across 14 tests, with R startup locale warnings and two encoding warnings in an existing test.
3. **Scope.** The patch changes only the refusal text and the corresponding test in product code and tests. The handoff records finding 3 as advisory with no patch.

## Confirmation of the amended Cut 57 seal test

**PASS**

1. With `DESC`, `NULLS_FIRST` and `NOCASE` active, the public seal expects `ledgr_duckdb_setting_unsupported`. The full snapshot row is identical before and after, with status `CREATED` and both the root and hash-rule marker missing.
2. The internal hash and the independent reference match the baseline under all three hostile settings, the `sha256` macro and the operator shadows. Both connections still assert two threads. The attached-source block is unchanged and passed in the debug-on topic run on DuckDB 2.0.1 (20 tests, 281 expectations, zero failures, errors or skips).
3. The second public seal uses the same connection after the three `SET SESSION` statements, with the macro and operator shadows still active, and returns the canonical baseline root.
4. The control confirms the live refusal leaves the row identical. With the refusal helper disabled, the typed-refusal and full-row expectations each raise `expectation_failure`. The reported row goes from `CREATED` to `SEALED` and gains a root and hash-rule marker.
5. The single test hunk is confined to the first block of the named test. The diff stat from `f02c889a` to `2aba700e` lists that test file and three audit files. Product code is untouched.

No remaining items or patch needed.
