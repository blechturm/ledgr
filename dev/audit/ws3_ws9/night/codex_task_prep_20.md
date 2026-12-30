# Codex task, campaign preparation 20: the four authorized direct comparisons

Role: task brief for Codex runs in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparations 17 to 19; their
rules, paths, libraries and the pin digest condition apply unchanged. Not
to be started while a timing window holds the machine.

## Why

The maintainer authorized all four priced options of
`dev/audit/ws3_ws9/parity/maintainer_table.md` ("Questions for the
maintainer", the last table), in this order. Read his words first,
verbatim: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`,
section 5. Where this brief and that record differ, the record wins.

1. Previously unread stored values.
2. Recovery after durable completion.
3. Recorded two-fold selection.
4. Full two-worker traces.

Each comparison is what its row in the priced table says, no more. The
prompt that starts a run names the comparisons that run covers; do those
only, in the order above.

## What binds every comparison

- Reuse the existing harnesses, recorded inputs and evidence. Write an
  adapter only where the priced row names one, and keep it thin. No second
  engine, no new framework.
- The pin digest condition holds for every pin value read. The pin and the
  compared build run in separate sessions and separate libraries. The
  compared build is the installed `40343f75`, as in preparations 17 to 19.
- Economic values are compared exactly: literal equality of the recorded
  and current values by key. No tolerance, no rounding, no bound.
- Keep the five evidence classes of the table as they are.
- Every compared key ends in exactly one of four states, and the result
  files and the table keep them apart:
  1. **independently established agreement**: both sides read, literally
     equal;
  2. **attributed difference**: both sides read, different, and an owning
     cut, ticket or contract rule is named with its line;
  3. **unavailable evidence**: one side was never recorded or cannot be
     read; say which side and why;
  4. **untested behaviour**: the comparison was not reached or not run;
     say why.
  A difference with no owner is none of these. It is a **possible
  behavioural difference**: stop the run at once, write the keyed rows and
  what you checked, and end with a report whose first line says so. Do not
  explain it away and do not continue to the next comparison.
- Private functions: comparison 2 may reuse the existing publication fault
  and comparison 3 the existing private fold-list constructor, as their
  priced rows say. Nothing else private is called on either build, and no
  stored table is changed.

## The comparisons

1. **Unread stored values.** A read-only inventory of table, key and field
   for the stored pin and current tables, and a comparator with type and
   missing-side records. Scope: the recorded P&L values (K1, K2: 5,017
   each), the unread original rows of K13, K14 and K15 (10, 18, 69), the
   failed-attempt and failed-strategy rows, the stored equity K3 and K4
   need, and every other field the port omitted
   (`E:/ledgr-tmp/pin-port-all/prep13/inventory-complete/omissions.csv`).
   No persistent write on either side; open stores read-only, and work on
   a scratch copy where a reader would otherwise write.
   Also in scope, as its own result line: the 47 recorded
   `feature_union_hash` values in 45 unported workloads that
   `pin_union_census.R` lists as uncompared. Compare what this harness can
   reach without running an unported recipe. For the two non-empty ones
   (`witness_prefix_reads_sweep`, `witness_sweep`), say whether the
   current value can be regenerated from recorded inputs with this
   harness; if it cannot, they stay listed as open, by name. Do not port a
   workload to reach them.
2. **Recovery after durable completion.** A recorded-fixture adapter that
   reuses the existing publication fault. Keyed comparison of completion,
   run status and economics for both recorded recovery attempts of
   `s5_recover_completion`, and a no-refold observation on the compared
   build, with the recorded run identity. Scratch stores only.
3. **Recorded two-fold selection.** A thin adapter that calls the existing
   private fold-list constructor with the recorded 24-hour gap and the
   recorded unequal windows (test spans of three and five days). Exact
   recorded folds, candidates, seed and parameters. Keyed scores, winners
   and test-run rows, pin against current.
4. **Full two-worker traces.** A worker-sink observation adapter limited
   to ledger events, all fills and lots, the cash and position parts of
   equity, and all-pulse diagnostics, for the five named workloads
   (`fe_bar_native` and `fe_declared` implicit_w2/reuse_w2,
   `s5_workers_sizing`, `s5_workers_missing`, `witness_sweep_workers`).
   The parent recipe may launch its two prescribed workers; that is the
   one exception to "one R process at a time", and nothing else runs
   beside it. Where the pin holds no actual worker record, the key is
   unavailable evidence; an expanded committed trace is not a worker
   observation and is not substituted.

## What to produce, per comparison

1. Scripts in `dev/audit/ws3_ws9/parity/`, each with its usage line, named
   `pin_direct_<n>_*.R` or `.py`. Scratch outputs under
   `E:/ledgr-tmp/pin-port-all/prep20/<n>/`; earlier scratch folders are
   read-only.
2. `dev/audit/ws3_ws9/parity/direct_comparisons.md`: one section per
   comparison of at most 40 lines: what was read on each side, the counts
   in the four states by kind and workload, the keyed evidence files, and
   what stays open. Plain words and short sentences.
3. In `maintainer_table.md`: only the rows the comparison changes, and a
   consolidated closing section "After the direct comparisons" with the
   class counts before and after, the union hash line, and the remaining
   unpriced obligations. No recorded count of an earlier preparation may
   change silently: if one must, say which and why.
4. A closing report: per comparison, done or not done and why; the four
   state counts; whether any possible behavioural difference appeared.

## Rules that stay

- One R parent session at a time (comparison 4's two workers excepted).
  The pin library, the pin source tree and the recorded outcomes are
  read-only. Original research stores are never written and never
  exercised with a destructive retry.
- Nothing is called equal that was not compared. Do not judge
  acceptability and do not write PASS.
- No private market data, no private adapter code and no path that names a
  user in any file. Do not commit, push, create branches or change git
  configuration. Do not touch `dev/audit/ws3_ws9/cut43_gate/`,
  `checkpoint_2026-12-30.md` or anything outside
  `dev/audit/ws3_ws9/parity/` in this checkout.
- Stop line (the maintainer's): the consolidated results and the remaining
  unpriced obligations go to him before the investigation expands. Do not
  start anything this brief does not name.
