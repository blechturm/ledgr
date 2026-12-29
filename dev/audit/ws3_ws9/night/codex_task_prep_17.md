# Codex task, campaign preparation 17: parity evidence by direct comparison, and the table in five classes

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparations 13 and 15; their
rules, paths, libraries and the digest condition apply unchanged.

## Why

The independent check of the exact replay reads "does not stand" as
independent proof for all 14,645 rows, and the maintainer has given the
direction for the repair. Read both first, verbatim:

- the check: `git show
  origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md`
  (last part);
- the maintainer: `git show
  origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-29.md`
  (last section, its part 5 on parity).

His direction, which governs this task: "The exact replay is useful
conditional arithmetic evidence." "Prefer direct comparison of recorded
historical and current values wherever available. Avoid developing another
independent implementation of the economic engine where simpler evidence
discharges the obligation." No relaxation and no acceptance of gaps.

So: where the pin recorded a value and the current build returns it,
compare the two directly and stop. Do not extend the replay into a second
engine. The replay stays what it is: arithmetic that is exact given the
current build's event sequence.

## What to do

1. **Fill quantities and opening lots, compared directly.** The replay
   reads them from the current build's ledger (6,154 rows, 57 workloads),
   and the discrete comparison checks fill instrument, side and time but
   not quantity (`pin_port_attention.py:165-175`). For every workload:
   compare every fill quantity and every opening lot of the pin with the
   current build's by literal equality, from the port records and the
   captured traces. Add fill quantity to the discrete comparison. Report
   per workload: quantities compared, equal, different, not available on
   one side.
2. **Reason text (K53).** 328 of 390 checks copy the current reason into
   both arms, 42 of them empty strings. Compare each recorded reason text
   with the current one directly where the pin recorded it; where the two
   differ, the 62 rebuilt-from-bars rows show how the numbers inside are
   attributed. A row that is neither directly equal nor rebuilt is "not
   established".
3. **Both sides missing.** 1,061 rows are equal because both sides are
   missing (1,019 numeric, 42 empty strings). Count them as "both
   missing", apart from "exact".
4. **Stale targets.** The replay compares with the saved `recorded` and
   `current` columns of the inventory. Read the targets from the tables
   inside the run and fail if the inventory and the tables disagree.
5. **Defects that passed.** A previous-bar fill price in `s2_sizing_risk`
   (event 4) and `s2_cost_chain` (event 7), and a pin-side quantity error
   in cost-chain event 1, passed because those fields lie outside the 36
   kinds. For each such field name the comparison that covers it with
   literal equality (file and key), or add the direct comparison. Make
   `match()` on a duplicated key and an indexed lookup that yields NA
   refuse instead of passing.
6. **Two more differences between the arms** (replay line 131: live lot
   quantities re-summed, Cut 44 / LDG-3353; line 107: a copied disposition
   price rounded): name each with its owner in the table.
7. **The locator fields.** 50 identity occurrences and 50 fact references
   are withheld because the reruns differ from the recorded tables only in
   `runs.config_json` fields `db_path` and `data.snapshot_db_path`. Find
   out what the recorded locations are and whether the same absolute
   locations can be recreated on this machine for the rerun, so that the
   tables match literally. If they can, rerun there, apply the unchanged
   digest condition and release what it then permits. If they cannot, say
   exactly why (which path, what prevents it). Do not write a recorded
   location that names a user into any committed file; refer to it as
   `<recorded location>`.
8. **Rerun the reviewer's injections** after the changes (one unit, one
   bar, one fee, one lot, one cent, on each side, and the three that
   passed) and keep the table: injected defect, where, flagged by which
   comparison, or passed.

## The table, rebuilt in the maintainer's five classes

Rewrite `dev/audit/ws3_ws9/parity/maintainer_table.md` so that every kind
and every workload sits in exactly one of:

1. **Independently compared economic events**: values the pin recorded and
   the current build returns, compared directly (fills with their
   quantities, sides, times and instruments; decisions; discrete
   outcomes).
2. **Arithmetic conditional on those events**: the replay's rows, worded
   "exact, given the current build's event sequence; in N workloads also
   given its fill quantities, which are compared separately in <record>".
   Both-missing rows counted apart.
3. **Identity reconciliation**: the 650 occurrences, the port effects, what
   is withheld and why.
4. **Structural differences**: added, removed and renamed fields with
   their owners.
5. **Outstanding coverage**: the values the pin recorded that the port
   does not read, with counts; the two public paths (recovery after
   durable completion: no exported way to inject the fault; two-fold
   walk-forward selection: the exported fold makers cannot produce the
   recorded folds); the 63 engine-internal workloads (0 covered, 17 partly,
   46 uncovered, from `internal_workload_map.csv`); full two-worker traces
   (no exported reader); what stays withheld.

Then the questions that are the maintainer's, each with the options the
evidence leaves and no recommendation the evidence does not support.

## What to produce

1. The rewritten table.
2. `dev/audit/ws3_ws9/parity/replay_check_answer.md`, at most 80 lines:
   one row per item above: done with the result, or not done and why; and
   the injection table of item 8.
3. `dev/audit/ws3_ws9/parity/pin_quantity_comparison.csv`: per workload,
   the counts of item 1.
4. The scripts, each with a usage line; reuse and correct the existing
   ones instead of copying them.
5. Earlier result files other than the table and the scripts you correct
   are not edited.

## Rules that stay

- One R parent session at a time; a recorded recipe may launch the workers
  it itself asks for. Outputs under `E:/ledgr-tmp/pin-port-all/`, except
  where item 7 needs the recorded location itself.
- The pin library, the pin source tree and the recorded outcomes are
  read-only. The pin and the current build run in separate sessions.
- Nothing is called equal that was not compared. Do not judge
  acceptability and do not write PASS.
- If this is more than one run can finish, keep the order above and say
  exactly what remains.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration.
