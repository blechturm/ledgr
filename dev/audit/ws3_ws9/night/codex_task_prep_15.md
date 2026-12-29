# Codex task, campaign preparation 15: what the parity answer left owed

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparation 13; its rules, paths,
libraries and the digest condition apply unchanged. Read
[../parity/parity_check_answer.md](../parity/parity_check_answer.md) (the
rows marked "not done") and
[../parity/maintainer_table.md](../parity/maintainer_table.md) section 5
first, then the independent check itself (`git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md`).

## What to do, in this order

1. **The two public paths with no ported cover.** Port through exported
   functions and compare with the recorded outcomes:
   - recovery after a failure that follows durable completion;
   - two-fold walk-forward selection. The recorded recipe builds an
     explicit fold list with unequal test windows through an unexported
     constructor. First establish by execution whether the exported fold
     makers can produce the recorded folds exactly. If they can, port and
     compare. If they cannot, say which recorded fold they cannot produce
     and stop there for this path; do not compare substitute windows.
2. **K85.** The six repaired `params` records against the original closure
   captures: evaluate the original closures on the pin, take their
   captured values, and compare them value by value with the six added
   `.pin_port` parameter records.
3. **K77.** Both seed formulas on every effective candidate record of all
   44 differing paths, the port's captures included.
4. **K54.** Every old and new fact ID regenerated under its own rule and
   joined to its economic fact, across the 23 differing paths.
5. **The 63 engine-internal workloads.** One row each: the public
   behaviour the workload asserts; the ported workload that covers that
   behaviour, by name, with the compared table that witnesses it; what
   stays uncovered. A cover counts only if the named ported workload
   exercises the same behaviour and was compared; "similar" is not a
   cover. Where there is none, say none.
6. **Full current two-worker traces** for the priority workloads
   (`fe_bar_native`, `fe_declared`, `s5_workers_sizing`,
   `s5_workers_missing`, `witness_sweep_workers`): compare the complete
   two-worker traces of the current build with the pin's captured ones
   through exported readers, or say exactly which trace no exported reader
   returns.

## What to produce

1. `dev/audit/ws3_ws9/parity/maintainer_table.md`, updated in place: the
   standings of K54, K77 and K85, the two paths, the mapping's totals
   (covered, partly covered, uncovered) and the worker-trace statement.
   Every other standing stays as it is unless this work changes it.
2. `dev/audit/ws3_ws9/parity/internal_workload_map.csv`: the 63 rows.
3. `dev/audit/ws3_ws9/parity/parity_owed_answer.md`, at most 80 lines: per
   item above, done with the result, or not done and why.
4. The scripts, each with a usage line. R where practical; reuse existing
   scripts instead of copying them.
5. Earlier result files other than the table are not edited.

## Rules that stay

- One R parent session at a time; a recorded recipe may launch the workers
  it itself asks for. Outputs under `E:/ledgr-tmp/pin-port-all/`.
- The pin library, the pin source tree and the recorded outcomes are
  read-only. The pin and the current build run in separate sessions.
- Exported functions only on the current build. Strategy admission is not
  worked around.
- Nothing is called equal that was not compared. Do not judge
  acceptability and do not write PASS.
- If this is more than one run can finish, keep the order above and say
  exactly what remains.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration.
