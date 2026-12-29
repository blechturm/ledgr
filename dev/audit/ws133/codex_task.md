# Cut 70 (WS133): execution and evidence task for Codex

Role: task handoff from the WS3/WS9 agent, who owns Cut 70 and accepts or
rejects what you return. Not a review brief. 2026-12-29.

You work in the checkout `C:/Users/maxth/ledgr-wt/ws133-shared-settings`
(branch `fix/ws133-shared-settings`, commit `54222a8c` plus uncommitted
files under `dev/audit/ws133/`). ledgr is an R package for deterministic
backtesting on DuckDB.

## Read first

1. `AGENTS.md` and `tests/README.md` in this checkout.
2. `dev/audit/ws133/handoff.md`: what LDG-3459 part 1 built and what is owed.
3. The approved proposal, revision 3, sections 1 to 6:
   `C:/Users/maxth/ledgr-wt/ws3-ws9/dev/audit/ws3_ws9/correctness_b_proposal.md`.
4. The statement inventory it refers to:
   `C:/Users/maxth/ledgr-wt/ws3-ws9/dev/audit/ws3_ws9/correctness_b_inventory.md`.
5. The code: `R/store-gate.R` (pin, check, gate), `R/public-api.R`
   (`ledgr_db_init()`), `R/snapshots-seal.R`, `R/snapshots-list.R`,
   `R/snapshots-info.R`, `R/db-schema-validate.R`, and the new cases in
   `tests/testthat/test-persistence-connections.R`.

What is already built: on every connection ledgr opens, three DuckDB settings
(`default_order`, `default_null_order`, `default_collation`) are pinned for
the session. A supplied connection with another value is refused at the
store gate, and again before a return or a commit. `ledgr_db_init()` resets
the session values before handing its connection over.

## Tasks

Do them in this order. Each has a file to produce. Stop a task and report
if it would need a change to a file under `R/`.

### T1. LDG-3460: the statement inventory with dispositions

Produce `dev/audit/ws133/inventory.md`. Start from the audit-branch
inventory (item 4 above). For every SQL statement issued on the six entries
(`ledgr_snapshot_create()`, `ledgr_snapshot_seal()`, `ledgr_snapshot_list()`,
`ledgr_snapshot_info()`, `ledgr_validate_schema()`,
`ledgr_state_reconstruct()`) and on `ledgr_db_init()`, give: file and line
at this commit, the statement's effect, and exactly one disposition from
the proposal's section 3 (PIN, CHECK, INVARIANT, HASH, REKEY, EXAMPLE,
ISOLATED), with one line of reason checked against the code as it is now.
Mark a row OPEN if you cannot justify a disposition; do not force one.
These are proposals: the owner accepts them. No SQL statement is edited in
this cut.

### T2. LDG-3460: the regression controls

The proposal's section 3 names three controls (case-distinct identity,
cross-snapshot marks, reversed order) and four arms.

- **Standing tests.** Add the protected arm of each control to the suite as
  rule-named tests, following `tests/README.md`: small inputs, expectations
  from independent arithmetic or literal values, the defect and the ticket
  (Cut 70 LDG-3460) named beside each test, placed in the topic file of the
  contract they witness (start with `test-persistence-connections.R`; use
  another existing topic file where the contract group fits better; no new
  helper family). Compare exact axes, positions, cash, equity, ledger rows,
  identities and written row scope, as far as each control reaches.
- **Arms that remove a protection.** These are one-off evidence, not suite
  tests. Write `dev/audit/ws133/controls.R` (argument: an installed ledgr
  library or a checkout, like `dev/audit/ws133/defect_repro.R`). For each
  control it records, into `dev/audit/ws133/controls_<duckdb version>.csv`,
  what is observed in each arm: (a) owned connection, setting in force
  before the call, with the pin; (b) the same with the pin removed, where
  the gate must refuse with `ledgr_duckdb_setting_unsupported`; (c) the
  same with the pin and the gate check both removed, where the original
  defect must return; (d) owned connection, setting changed between two
  statements, pin removed; (e) supplied connection with the setting in force
  at entry, with and without the gate check; (f) supplied connection with a
  setting left changed by a lazy argument, with and without the check before
  the return or the effect. `dev/audit/ws133/removal_check.R` shows how to
  replace a function in the loaded namespace and how to remove one call
  from a function body; reuse that pattern. A control that cannot show its
  defect in the unprotected arm is not a control: say so.

### T3. DuckDB 2.0.0

Repeat on DuckDB 2.0.0, with the library
`C:/Users/maxth/ledgr-wt/ws3-ws9-env/lib-duckdb-2.0.0` put first on
`.libPaths()` inside the script before anything loads `duckdb` (no
environment-variable prefix on the command): the connections topic file,
`defect_repro.R`, and `controls.R`. Each output must print the `duckdb`
version it ran on. Report any difference from 2.0.1.

### T4. Per-open cost

Write `dev/audit/ws133/open_cost.R` and run it once, serially, as
preparation (Balanced power plan, shared machine: not a timing gate, and
say so in the output).

- Per open: the time of `ledgr:::ledgr_store_open()` plus close, pin on
  against pin replaced by a no-op, on a normal open and on an open that
  joins an instance another connection in the process holds. Alternate the
  two arms; several hundred opens each; report medians and the difference.
- Statements: confirm by counting that the store gate still issues one
  statement (count calls that reach DuckDB during
  `ledgr:::ledgr_store_assert_current()` on this checkout and on the
  installed integration build `C:/Users/maxth/ledgr-wt/ws3-ws9-env/lib-b5f06b03`),
  and that an open issues three more than before.
- End to end: a short-book workload (many short runs in one process, which
  opens the store often), pin on against off, the difference in total time.

### T5. Insertion-order witness

Proposal section 4, row `preserve_insertion_order`, and section 5 item 6.
Write `dev/audit/ws133/insertion_order.R`. On one store and with a peer
connection that sets `preserve_insertion_order = false` and `threads`
above 1 on the instance:

- **Sensitivity control first.** An unordered filtered scan of the largest
  table that ledgr's cold, recovery and worker reads touch must be observed
  out of insertion order. If it is not, enlarge the fixture (more than one
  row group) until it is; the witness does not count before that.
- **Witness.** The cold run read, the recovery read and the worker reads
  return the same results under that setting as under the default.

If one process would need more than 4 GB or 3 minutes, do not run it: write
the script, estimate the cost from a smaller size, and report it for
booking.

## Rules

- **No production change.** Do not edit anything under `R/`, `src/` or
  `man/`, and do not touch `R/derived-state.R` at all. Tests, scripts and
  documents under `dev/audit/ws133/` only. If a control or a 2.0.0 run
  exposes a product defect, keep the failing expectation, stop that task
  and report the smallest reproducer.
- **Commands.** Run R only as
  `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" <script file> <literal arguments>`,
  one process at a time, nothing before or after it on the line: no `cd`,
  no pipes, no `&&`, no shell variables, no environment prefixes. Put
  multi-step work in a script file. Scripts create their own directories
  and set their own temporary directory to `E:/ledgr-tmp/ws133` with
  `Sys.setenv(TMPDIR = , TMP = , TEMP = )` before starting child processes.
  Topic tests on this checkout: load it with `pkgload::load_all()` after
  `Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")` and run
  `testthat::test_dir(<checkout>/tests/testthat, filter = <topic>, load_package = "none")`.
  Never run the whole suite.
- **Machine.** Light runs only: at most 3 minutes and 4 GB per process.
  Anything larger is written, not run, with a cost estimate. Do not change
  the power plan or processor affinity. Other agents share this machine.
- **Git.** No commit, no push, no branch or worktree change, no `git clean`,
  no `git reset`. Loading the package may modify `R/cpp11.R` and
  `src/cpp11.cpp`; leave them, the owner reverts them. Other checkouts
  under `C:/Users/maxth/ledgr-wt/` are read-only for you.
- **Text.** UTF-8 or ASCII. No machine user names or home paths in files you
  write under `dev/audit/`; `E:/ledgr-tmp` and the library paths above are
  fine in scripts.

## Return

Write `dev/audit/ws133/codex_report.md`: per task, what you produced, the
exact commands you ran with their results, what you could not do and why,
every row you marked OPEN, every difference between DuckDB 2.0.0 and
2.0.1, the cost estimate of anything you did not run, and any product
finding with its reproducer. Short and factual; no recommendation on
whether the cut should close.
