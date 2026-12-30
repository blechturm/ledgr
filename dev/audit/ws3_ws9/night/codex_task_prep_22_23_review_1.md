# Review of preparations 22 and 23: corrections, round 1

Role: review findings of the WS3/WS9 agent on the integrated parity
comparison and direct comparisons 3 and 4
(`parity/integrated_comparison.md`, `parity/direct_comparisons.md`
sections 3 and 4, the edits to `parity/maintainer_table.md`,
`pin_direct_3_*`, `pin_direct_4_*`, `pin_integrated_*`), 2026-12-30. The
rules of preparations 20, 22 and 23 apply unchanged. Read each finding
against the files before changing anything; if a finding is wrong, say so
with the evidence instead of applying it.

Checked by the reviewer and found as stated: the owner of the opened
INCOMPLETE runs (Cut 61, LDG-3444, commit `1305acead`); the owner of the
withheld rates (Cut 64, LDG-3448: volatility and Sharpe ratio become
missing on the integrated build, annualized return was missing on both);
that every one of the 233 attributed keys of comparison 3 has the same
value on `40343f75` and on the integrated build; that quantities, sides and
instruments of its fills agree with the pin.

## Findings

1. **Comparison 4 says "It called no private helper". That hides how the
   observation was made.** `pin_direct_4_observer.R` puts `trace()` on three
   functions that are not exported (`ledgr_sweep_run_candidate`,
   `ledgr_fold_reconciliation_check`, `ledgr_memory_diagnostic_keep`) on
   both worker processes, reads their local variables through
   `sys.frames()`, including the live lot arrays, and reads the event
   buffer through the environment of the output handler. That is
   instrumentation of the package inside the workers. Say so in plain
   words, in the section and in the table's row for the worker traces:
   which functions, what is read from where, on which build. Then say, per
   kind of the section's second table, whether the integrated value comes
   from the worker's own returned result or from a traced local variable.
2. **Show that the tracing changed nothing.** Run the same five workloads
   on the integrated build once without the observer, in the same way, and
   compare what the public sweep readers return with the traced run's
   returns: literal equality by key. Report the counts. If they differ,
   stop and say so in the first line.
3. **Comparison 3 calls 179 differences "attributed" to Cut 44 on the
   strength of a field list.** `pin_direct_3_compare.py` assigns the owner
   when the field name is in `price_fields` or is one of six metrics and the
   integrated value equals the `40343f75` value. No rule is tested. The
   reviewer's own look at the keyed values: the non-seed differences are
   small (largest relative difference below 0.001, median about 1e-10;
   ledger prices differ by at most 6.4e-9), which fits Cut 44, but of the
   four differing ledger prices only two satisfy "pin equals the integrated
   price rounded to eight decimals". So the simple rule does not hold as
   stated, and the attribution is by field and magnitude. Do this:
   - For the root values (the 4 ledger prices, 32 diagnostic prices, 2
     decision prices and 2 fill prices): derive each from the recorded
     input bars under the pin's rule and under the current rule, as
     comparison 4 did for its 26 prices, and compare each derived value
     with its endpoint literally. Report how many are reproduced on each
     side. A price that is not reproduced under its build's rule is a
     possible behavioural difference: stop.
   - For the downstream values (cash, equity, exposures, fees, P&L,
     metrics): if the existing exact replay (`pin_exact_replay.R`) can
     take this workload's capture without new arithmetic, run it and
     report its counts. If it cannot, do not write new arithmetic: report
     these keys in a column of their own, "downstream of the demonstrated
     price differences, not replayed", and add the replay to the remaining
     unpriced obligations.
   - In both documents the count of attributed differences is then split:
     seeds (identity, Cut 54), prices reproduced under both rules,
     downstream replayed, downstream not replayed.
4. **The 54 seed differences.** Say in one sentence why a changed
   execution seed cannot change this workload's economics, with the line
   of the recipe that shows the strategy draws nothing, and state that the
   seed rule itself was not regenerated here (if it was not).
5. **`integrated_comparison.md`, the row "Port records", pin to
   integrated: 398 untested and 2,373 attributed**, beside the sentence
   that historical compound, positional and supplementary discrepancies
   "lack full attribution at column level". An attributed difference needs
   an owner. Split that row: differences with a named owner; differences
   without full attribution (which are then not "attributed", but the
   known open kinds of class 5, to be named); and say what the 398
   untested fields are and why they were not reached. Give the same row
   for `40343f75` from the earlier preparations beside it, so a reader
   sees whether anything moved between the builds.
6. **State the result a reader needs first.** After the Cut 61 paragraph,
   one short paragraph: between `40343f75` and the integrated build, which
   compared values changed at all (the four opened runs, the 16 withheld
   rates, the format fields of schema 137, anything else), and that
   everything else compared equal, with the counts. If that sentence is
   not true as written, say what else changed.

## What to produce

The corrected documents and scripts, new scratch evidence under
`E:/ledgr-tmp/pin-port-all/prep23/review-1/`, and
`dev/audit/ws3_ws9/parity/integrated_review_answer.md` (at most 40 lines):
per finding applied, not applied and why, and the corrected counts. One R
parent of your own at a time (the worker cells excepted); other sessions'
R is expected. No commit. If a correction cannot be done as written, or a
possible behavioural difference appears, stop and say so in the first
line.
