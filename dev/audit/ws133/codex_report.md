# Cut 70 WS133 execution report

2026-12-29. Observed HEAD: `7e1d1a1c9`, branch
`fix/ws133-shared-settings`. The task names `54222a8c`; the intervening
commit changes only handoff/audit artifacts, not production code.

No intentional production edits, commits, pushes, branch/worktree changes,
power-plan changes or whole-suite runs. `pkgload::load_all()` left
`R/cpp11.R` and `src/cpp11.cpp` marked modified; left for the owner as
instructed. Git's content diff for `R/`, `src/`, `man/` is empty.
`R/derived-state.R` was not edited. No new protected-arm product defect was
found. The deferred recovery guard was not implemented.

## T1: statement inventory

Produced [inventory.md](inventory.md), starting from the audit inventory,
with current issue/builder locations, effects, single dispositions, reasons,
expanded availability reads and init DDL. Dispositions are proposals.
Transaction/append driver operations and private admission/reference paths
are included; unrelated import/quarantine/discovery readers are distinguished.

All OPEN rows concern the already-deferred recovery pre-commit guard:

| Location | OPEN statement |
| --- | --- |
| `R/derived-state.R:276` | Repair equity DELETE |
| `R/run-finalize.R:354` | Publication equity DELETE |
| `R/derived-state.R:121` | Terminal status UPDATE |
| `R/derived-state.R:126` | Telemetry ON CONFLICT upsert |

Entry checks exist; a complete supplied-connection effect guarantee after
those checks cannot be assigned at this commit. No production change was
made to resolve these rows.

## T2: regression controls

Added three rule-named tests beside their defect/ticket comments in
`tests/testthat/test-persistence-connections.R`, using existing fixture
helpers. They cover case-distinct ASCII/non-ASCII run IDs, recovery
publication sentinels, exact snapshot marks, chronological axes and two-event
ledger replay, literal cash/equity/positions, and supplied/lazy refusals.
The final topic runs each report 13 tests, zero failures/errors/skips.

Produced [controls.R](controls.R), [controls_2.0.1.csv](controls_2.0.1.csv)
and [controls_2.0.0.csv](controls_2.0.0.csv), 27 observations each. Namespace
replacement/call-removal follows `removal_check.R`; persistent effects in
producer controls are rolled back.

- All three isolated SQL-producer controls: (a) pin gives exact reference;
  (b) removing pin gives `ledgr_duckdb_setting_unsupported`; (c) removing
  pin and gate restores the defect; (d) a between-statement change with pin
  absent restores it; (e) supplied entry refuses with gate, reproduces
  without gate.
- Identity: without protections, the equity read includes both books;
  status UPDATE and telemetry upsert affect `Alpha` and `alpha`; the equity
  DELETE removes both. The non-ASCII sentinel books survive physically.
- Marks: protected matrix is `10,11,12`; unprotected matrix is `40,41,42`.
- Order: protected axis ascends, replay is `1,2`; unprotected axis descends,
  replay is `2,1` and equity order reverses.
- (f) is demonstrated on the exported list entry: a lazy `status` changes
  the order, the return check refuses, and removing that call returns the
  reversed list.

Limits: producer observations are explicitly labelled, not presented as
successful public recovery. With the gate removed, complete public recovery
instead raises `ledgr_invalid_args` for case-distinct run IDs,
`ledgr_run_snapshot_mismatch` for sibling snapshots, and
`ledgr_invalid_accounting_event` for the two-event reversed ledger.
These are not controls demonstrating wrong public recovered economics.
The original producer defects do reproduce.

The identity/marks (f) arms are recorded `UNREACHABLE_ARM`: reconstruction
forces its arguments before the gate, and the deferred recovery pre-commit
check does not exist to remove. No artificial callback/check was added to
production to manufacture those arms. Full six-mechanism coverage for each
economic control therefore remains incomplete on this checkout.

## T3: DuckDB floor

The floor library is first on `.libPaths()` inside the scripts before package
loading; the printed version is `2.0.0`. Repeated the connections topic,
`defect_repro.R` and controls, also running the counterparts on `2.0.1`.
No behavioral difference: final 27 CSV rows compare exactly excluding the
version column. In the reproducer, owned snapshot/run and init succeed in
all five setting cases; validation of the handed-over connection succeeds
only under defaults and otherwise gives the named settings refusal.
No floor-only product defect appeared.

## T4: preparation cost

Produced [open_cost.R](open_cost.R) and its `open_cost_*.csv` /
`open_statements_*.csv` outputs. `powercfg /GETACTIVESCHEME` reported Balanced.
Serial, shared machine, preparation only; **not a timing gate**.

| Open mode | Opens per arm | Pin median | No-pin median | Difference |
| --- | ---: | ---: | ---: | ---: |
| Normal | 300 | 50 ms | 50 ms | approximately 0 ms |
| Joined fallback, peer held | 300 | 30 ms | 30 ms | 0 ms |

Arms alternate, reversing the starting arm each pair. The elapsed clock is
coarse at this scale; equal medians do not establish zero pin cost.
For 12 three-pulse books per arm in one process, total pin time was 9.90 s,
no-pin 11.07 s, difference -1.17 s. This noisy preparation result establishes
no speedup. The complete successful measurement took 66.66 s after loading.

Counted calls reaching DuckDB's `rapi_prepare`, with original calls executed:
gate = 1 statement on both checkout and installed integration build
`b5f06b031c65112e4e44c28c0a65a568029c308d`. Open-plus-close = 7 with pin,
4 without, against 4 on integration: exactly three additional statements.

## T5: insertion order

Produced [insertion_order.R](insertion_order.R) and
[insertion_order.csv](insertion_order.csv). On the same store, peer sets
`preserve_insertion_order = false`, `threads = 2`. The unordered filtered
`snapshot_bars` scan returned insertion ordinals out of order at 250,003 rows
across three physical row groups, before the result witness ran.

Under default and changed insertion order, exact cold equity, recovered
state, axis, snapshot root and staged-worker substrate values match.
The book has three traded A bars and 250,000 filler F bars; the cold hash
checks the whole snapshot. This is a large-table witness with a small traded
universe, not a 250,003-pulse fold. Worker evidence invokes the actual
`ledgr_history_worker_stage()` / `take()` consumers in this process;
no parallel worker processes were launched and no cross-process qualification
is claimed. Workers consume the parent's staged substrate rather than issue
a separate store read in these functions.

Final seal calibration: 0.43 s; projected script work 23.38 s. Default
consumer work took 4.41 s; changed-setting consumer work 4.67 s. DuckDB's
memory limit was 768 MB; estimated additional R/driver memory below 1 GB.
No size/time-budget workload needed booking; larger fixture sizes were not
needed after sensitivity succeeded. Worker consumers ran directly to keep
the one-R-process-at-a-time rule; parallel-process execution is unverified.

## Exact R commands and corrections

Commands below ran from the checkout, one R process at a time. Repeated
identical commands are counted in the result column. No environment prefix,
inline R, pipeline or command chain was used. Scripts set the required
`E:/ledgr-tmp/ws133` temporary environment before child-capable topic work.

| Command | Invocations and results |
| --- | --- |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/topic.R . 2.0.1 persistence-connections` | 3: initial cleanup error, then two passes; final 13 tests, 0 errors/failures/skips |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/topic.R . 2.0.0 persistence-connections` | 2 passes; final 13 tests, 0 errors/failures/skips |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/controls.R . 2.0.1` | 3: initial harness column error, then two successful 27-row runs |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/controls.R . 2.0.0` | 2 successful 27-row runs |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/defect_repro.R . 2.0.1` | 1 success, five setting cases |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/defect_repro.R . 2.0.0` | 1 success, same five outcomes |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/open_cost.R . 2.0.1` | 3: two counter setup errors before sampling, then one complete timing run |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/open_cost.R ../ws3-ws9-env/lib-b5f06b03 2.0.1 count` | 1 success, statement count only; an earlier successful invocation used the task's absolute spelling of this same approved library argument (home-path spelling omitted under the text rule) |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/insertion_order.R . 2.0.1` | 3: two cache-address comparison errors, then exact value comparison passes |

Harness corrections: moved the final test reset before helper teardown;
used the full equity-prefix producer to create a typed empty repair frame;
replaced a faulty trace counter with a reversible driver-boundary wrapper;
compared the `history_memo` environment's bindings instead of its address.
The diagnostic comparison before that correction reported `all.equal = TRUE`.
No contracted failing expectation was skipped or relaxed. The reversed
control was strengthened from one ledger event to two, and sentinel counts
were grouped by encoded identity before final reruns on both versions.

R startup emitted four pre-existing `LC_*=C.UTF-8` warnings. The first topic
run additionally warned translating the two non-ASCII IDs; later scripts
set the process character locale to UTF-8. `defect_repro.R` also prints the
driver's shared-home notice. None caused a floor-specific difference.

Read-only file inspections followed the required reading list and SQL call
chains. Ordinary Git discovery refused the checkout owner; read-only checks
then used the metadata location from `.git`, without changing configuration.
Final `git diff --check` passed; `git status --short` shows the audit/test
changes and the two generated files already noted. No full-suite/package
check, debug-comparison campaign or production fix was run under this task.
