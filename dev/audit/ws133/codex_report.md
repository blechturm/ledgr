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

## Second task

2026-12-29, HEAD `5001bb0ec`, branch `fix/ws133-shared-settings`.
Read both handoff parts, both tasks, the earlier report and the relevant
current code. This section supersedes the earlier report's recovery-check
and unreachable-arm limitations. No intentional production or standing-test
edit; all deliverables are under `dev/audit/ws133/`.

### T6: recovery arms

Updated [controls.R](controls.R) and regenerated
[controls_2.0.1.csv](controls_2.0.1.csv) and
[controls_2.0.0.csv](controls_2.0.0.csv), preserving the arm names and all
27 observations. Each new arm calls public `ledgr_state_reconstruct()` on
a supplied connection. Each uses a fresh fixture with interrupted
publication, and verifies that the injection boundary was reached inside
the recovery transaction. No lazy-argument reachability is claimed.

| Control | Injection | Check present | Only recovery check removed |
| --- | --- | --- | --- |
| Case-distinct identity | Set session collation to `nocase` immediately before the original `ledgr_publish_status()` writes. `Alpha` is FAILED with equity/telemetry absent; sibling `alpha` is RUNNING with telemetry counts 17/19. | `ledgr_duckdb_setting_unsupported`, naming `default_collation` / `nocase`; complete rollback. | Public return has position A=1, cash 100/89/89 and equity 100/100/101. Commit changes both books to DONE and clears both error messages. The upsert changes sibling telemetry to 3/0 and leaves Alpha telemetry absent. Sibling equity and both non-ASCII books survive unchanged. |
| Cross-snapshot marks | Set session collation to `nocase` at the original `ledgr_derived_state_availability_marks()` boundary, after source proof and before its SELECT. | Marks read are 40/41/42, but the settings refusal rolls back publication completely. | Public return and committed equity are 100/130/131, cash 100/89/89, position A=1, using sibling `book` marks instead of `Book` marks 10/11/12. Run status DONE and one telemetry row commit. |

The removed arm uses exactly
`without_call("ledgr_recover_run", "ledgr_store_settings_check", 1L)`;
the gates, pin and all other checks retain their original definitions.
The boundary replacements leave the changed setting in force through the
public call. Before/after comparisons cover complete runs, equity,
telemetry, ledger, snapshot headers and bars. Both protected arms leave
every captured row unchanged, including all sibling books. Each outcome is
outside a transaction and matches a newly opened connection's readback,
so the removed-arm effects are committed, not staged observations.

No other refusal fires before either new removed arm commits. The recorder
preserves any write error and its actual SQL rather than substituting a
result. The existing `e_supplied_no_gate_public` observations still refuse
first: identity `ledgr_invalid_args`, marks `ledgr_run_snapshot_mismatch`,
order `ledgr_invalid_accounting_event`; they remain labelled as public
observations, separate from the producer controls.

No protected-arm product defect was found. The two deliberate guard-removal
reproducers above demonstrate why the check is needed; they are reproduced
by the controls commands below. The final CSVs compare exactly on control,
arm, surface, observed values and verdict: 27 rows each, zero differences
excluding the DuckDB version.

### T7: inventory

Updated [inventory.md](inventory.md). All four OPEN rows become CHECK:
`ledgr_recover_run()` calls `ledgr_store_settings_check(con)` at
`R/derived-state.R:36`, after rebuilding and before its transaction commits.
It therefore refuses a setting left changed and rolls back repair,
publication, status and telemetry writes. No disposition was otherwise
changed or reopened; the merge did not invalidate the other code reasons.

Every changed inventory row is listed here; numbers are old -> current.

| Row | Location change | Disposition / reason change |
| --- | --- | --- |
| CHECKPOINT | `R/public-api.R:101 -> 92` | INVARIANT retained. |
| Run source SELECT | `R/snapshot-source.R:139 -> 159` | CHECK retained; reason now also cites pre-commit check at derived-state:36. |
| Attached catalogue SELECT | `R/snapshot-source.R:181 -> 193` | INVARIANT retained. |
| DETACH / ATTACH | `R/snapshot-source.R:187,195 -> 202,209` | INVARIANT retained. |
| Stop existence SELECT | `R/derived-state.R:102 -> 112` | CHECK retained; reason includes check at :36. |
| Fill existence SELECT | `R/derived-state.R:138 -> 148` | CHECK retained; reason includes check at :36. |
| Ordered ledger SELECT | `R/derived-state.R:151 -> 161` | CHECK retained; reason includes check at :36. |
| Repair equity DELETE | `R/derived-state.R:276 -> 286` | OPEN -> CHECK; :36 rolls back wrong-scope deletion. |
| Publication equity DELETE | `R/run-finalize.R:354` unchanged | OPEN -> CHECK; producer runs within guarded recovery transaction. |
| Rebuilt equity append | Via `R/derived-state.R:277 -> 287`; rng:246 and run-finalize:359 unchanged | INVARIANT retained; deletion admission now CHECK. |
| Terminal status UPDATE | `R/derived-state.R:121 -> 131` | OPEN -> CHECK; :36 rolls back wrong-book status writes. |
| Telemetry upsert | `R/derived-state.R:126 -> 136` | OPEN -> CHECK; :36 rolls back collation-sensitive conflicts. |
| Availability marks SELECT | `R/derived-state.R:338 -> 348` | CHECK retained; reason includes check at :36. |
| Dense closes SELECT | `R/derived-state.R:286 -> 296` | CHECK retained; reason includes check at :36. |
| Gate metadata/settings SELECT | `R/store-gate.R:213 -> 217` | INVARIANT retained; location refresh after the pin change. |
| Settings check SELECT | `R/store-gate.R:195 -> 199` | INVARIANT retained. |
| Roaring SET | `R/store-gate.R:334 -> 338` | INVARIANT retained. |
| Pin default_order | `R/store-gate.R:144 -> 147` | INVARIANT retained. |
| Pin default_null_order | `R/store-gate.R:145 -> 148` | INVARIANT retained. |
| Pin default_collation | `R/store-gate.R:146 -> 149` | INVARIANT retained. |
| Release default_order | `R/store-gate.R:152 -> 156` | INVARIANT retained. |
| Release default_null_order | `R/store-gate.R:152 -> 156` | INVARIANT retained. |
| Release default_collation | `R/store-gate.R:152 -> 156` | INVARIANT retained. |
| Store occupancy SELECT | `R/store-gate.R:289 -> 293` | PIN retained. |
| Init transaction/marker append | `R/store-gate.R:303-307 -> 306-311`; rng:246 unchanged | PIN retained. |

Reverified the unchanged catalogue query at `R/snapshot-source.R:18` too.
There are no inventory rows naming `R/run-store.R` or
`R/promotion-context.R`; inspected their relevant source/config and
completion handling without finding a reason to reopen a row. The inventory
prologue and recovery-gap paragraph now describe this checkout.

### T8: worker path and insertion order

Applied T8's explicit exception: no built-in public call reads the store
from a worker process. Added [worker_path.md](worker_path.md), tracing the
public sweep and walk-forward paths with current source lines. Sweep
hydrates in the parent (`R/sweep.R:257`, `R/history-prepare.R:113-136`),
stages values (`R/sweep.R:374-381`, `R/parallel-workers.R:402-429`), and
workers take the substrate (`R/sweep.R:1629`) and execute through the
memory sink (`:1668`) and common fold (`:1833`). Walk-forward training
delegates to that same sweep. No worker store reader was constructed;
**no two-worker process run was started**, and no real-worker candidate
comparison is claimed.

Kept the sensitivity control and reran [insertion_order.R](insertion_order.R).
[insertion_order.csv](insertion_order.csv) now explicitly records the T8
scope. The unordered filtered scan was out of insertion order at 250,003
rows in three row groups, with the peer's setting false and threads=2.
Default/changed cold equity, recovered state, complete staged-consumer
substrate, axis and root match exactly. Calibration was 0.32 s, projected
script work 22.56 s, default consumers 3.09 s, changed consumers 3.07 s;
the process completed in about 9.35 s including startup. DuckDB limit
768 MB; additional R/driver memory estimated below 1 GB. No larger fixture
or booking was needed.

### Commands and verification

All R commands ran serially as separate processes, with the temporary
environment and debug mode set by `runtime.R` before loading the checkout.
The only redacted argument value below is `<floor-library>`: the literal
DuckDB 2.0.0 path supplied in this task was passed on the command line and
is not written to any file, as required.

| Command | Result |
| --- | --- |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/controls.R . 2.0.1` | Twice, exit 0 each; printed 2.0.1, 27 observations. First boundary recorder, then final recorder with new-connection visibility checks. |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/controls.R . 2.0.0 --duckdb-lib=<floor-library>` | Twice, exit 0 each; printed 2.0.0, same 27 observations. Same recorder strengthening; no failed run. |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/insertion_order.R . 2.0.1` | Once, exit 0; sensitivity and exact comparisons pass; worker exception recorded. |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/topic.R . 2.0.1 persistence-connections` | Once, exit 0; 14 tests, zero failed/errors/skips, including recovery rollback. |
| `& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws133/topic.R . 2.0.0 persistence-connections --duckdb-lib=<floor-library>` | Once, exit 0; 14 tests, zero failed/errors/skips. |

PowerShell `Compare-Object` on both imported control CSVs, excluding the
version column, found zero differences. Read-only Git checks used the
metadata location in `.git`, without changing configuration: ordinary Git
still refuses checkout ownership. `git diff --check` passes; the content
diff for `R/`, `src/` and `man/` is empty. Package loading again marks
generated `R/cpp11.R` and `src/cpp11.cpp` modified; left for the owner as
instructed. R emitted the same four startup LC_* warnings on each run.
No production fix, whole suite, package check, commit, push, branch/worktree
change or power-plan change was performed.
