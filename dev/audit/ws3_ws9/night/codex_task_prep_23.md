# Codex task, campaign preparation 23: direct comparisons 3 and 4 on the integrated build

Role: task brief for a Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). It follows preparation 22 and starts only when
that task has ended without a possible behavioural difference. Not to be
started while a timing window holds the machine.

## Why

The maintainer authorized comparisons 3 and 4 of preparation 20 directly on
the integrated Cut 64 build. Read his words first, verbatim: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`,
"Eleventh message", section 2. Where this brief and that record differ, the
record wins.

So `codex_task_prep_20.md` applies as written, sections "What binds every
comparison", "The comparisons" (items 3 and 4), "What to produce" and
"Rules that stay", with these changes:

- **The compared build is the installed `5bec69a3e`**
  (`../ws3-ws9-env/lib-5bec69a3`, store schema 137), not `40343f75`.
- **`40343f75` is a second arm only where a difference needs attributing.**
  If pin and integrated build differ at a key, run the same adapter on
  `lib-40343f75` in its own session and say whether the difference was
  already there. A difference that is there on both builds needs an owner
  from before `40343f75`; one that is new needs an owner among the changes
  integrated since (`git log --first-parent 40343f75..5bec69a3e`). A
  difference with no owner is a possible behavioural difference: stop and
  report, as the brief says.
- The pin `7f65733f`, its recorded inputs and the digest condition are
  unchanged. Pin and integrated build run in separate sessions and
  libraries. Economic values are compared exactly.
- Cut 68 (fold-aligned walk-forward test runs and refusal of a fold gap) is
  among the integrated changes and touches what comparison 3 exercises. If
  the recorded folds now meet a classed refusal, that is the product's
  rule: record the condition, its owner and its ticket line, and report
  what of the recorded selection can and cannot be compared because of it.
  Do not alter the recorded folds to get around it.

## The comparisons

3. **Recorded two-fold selection**, as item 3 of preparation 20.
4. **Full two-worker traces**, as item 4 of preparation 20, including its
   one exception to "one R process at a time".

Do 3 first. Start 4 only when 3 has ended without a possible behavioural
difference.

## What to produce

1. Scripts `pin_direct_3_*` and `pin_direct_4_*` in
   `dev/audit/ws3_ws9/parity/`, each with its usage line. Scratch under
   `E:/ledgr-tmp/pin-port-all/prep23/<n>/`.
2. Two sections in `parity/direct_comparisons.md`, each at most 40 lines,
   in the form the corrected sections 1 and 2 now have: value agreements,
   both-missing pairs, attributed differences, unavailable evidence and
   untested behaviour as separate counts, by kind and workload, with the
   keyed evidence files.
3. For each comparator, the planted-defect check: one substituted economic
   value, one removed key, one duplicated key, each flagged. Keep the
   outputs and name them.
4. In `maintainer_table.md`: only the rows the comparisons change, and the
   closing sections brought up to date. State for each comparison that it
   ran on `5bec69a3e` and that its applicability to the later release
   candidate is still to be assessed. No recorded count of an earlier
   preparation may change silently.
5. A closing report: per comparison, done or not done and why; the counts;
   the wall time of each run; whether any possible behavioural difference
   appeared.

Do not commit. Do not start anything this brief does not name.
