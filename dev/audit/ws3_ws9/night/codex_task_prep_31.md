# Codex task, campaign preparation 31: the authorized parity investigations, and pricing of the rest

Role: task brief for a Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparations 20 to 23; their
rules, the pin library, the pin digest condition, separate sessions and
libraries, and exact comparison apply unchanged. Not to be started while a
timing window holds the machine.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`. Work from
this checkout, the installed libraries beside it, the recorded pin outcomes
and `E:/ledgr-tmp/pin-port-all/`.

## Why

The maintainer decided on 2026-12-30 which of the open parity items are
investigated now and which are only priced. Read his words first,
verbatim: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`,
"Fifteenth message", section 2. Where this brief and that record differ,
the record wins. "No parity requirement is relaxed", and "neither category
is accepted as agreement by this decision".

## Part 1: five investigations, authorized

Compared build: the integrated tree `5bec69a3e`
(`../ws3-ws9-env/lib-5bec69a3`); `40343f75` only where a difference needs
attributing. Do them in this order; stop the whole run at a possible
behavioural difference, as before.

1. **Exact replay of the 139 downstream values of comparison 3**
   (`s5_walk_forward_costs`: cash, equity, exposures, fees, P&L, metrics),
   including the opening, the cost chain and the fold carry. Extend the
   existing exact replay (`pin_exact_replay.R`) to this workload; it is
   arithmetic on the recorded events under each build's rule, loads no
   ledgr namespace and adds no execution engine. Each of the 139 keys ends
   as reproduced under both rules (then its owner is Cut 44, with the
   line), or not reproduced on a named side, which stops the run. Show the
   replay can fail: one changed input price, one changed quantity, one
   changed fee.
2. **The six execution seeds behind the 54 changed seed fields.**
   Regenerate each seed on each build from its own recorded inputs with
   that build's own seed rule (through the product, in separate sessions),
   compare with the recorded value literally, and name the rule change
   with its commit and ticket line. A seed that is not reproduced on its
   own build is a possible behavioural difference.
3. **The remaining K83 prices and targets** (52 prices and four targets in
   the earlier count; 26 prices are already traced in comparison 4): trace
   each price to its input bar under each build's rule and each target to
   its recorded decision, as comparison 4 did.
4. **The K3/K4 reader comparison**: both readers on keyed recorded equity,
   deriving the pin columns from stored equity where needed, as the table's
   open-work entry describes.
5. **The candidate labels** (K115, K117, K118): regenerate each build's
   labels from its own original inputs and join the retained returns and
   trades by the regenerated identity instead of by grid row.

## Part 2: pricing and assessment only

For each of the four groups he names (the 523 whole-column attributions;
internal assertions and unported recipes; missing endpoints, deltas and
worker evidence; the two original union sweeps) write, without running
anything new: the smallest sufficient investigation; its estimated effort
(hours to prepare and review, minutes to run), marked as an estimate; the
existing evidence that can be reused, by file; the assurance it would add;
and the specific release claim that depends on it. Say for each item
whether it is an unresolved observed difference or a limit of what the pin
recorded. Do not call either agreement.

## What to produce

1. Scripts `pin_parity_31_*` in `dev/audit/ws3_ws9/parity/`, each with its
   usage line; scratch under `E:/ledgr-tmp/pin-port-all/prep31/<n>/`.
2. `dev/audit/ws3_ws9/parity/targeted_investigations.md`: one section per
   investigation, at most 30 lines each, in the corrected form of
   `direct_comparisons.md` (value agreements, both missing, attributed
   differences, unavailable, untested, and where it applies "not
   reproduced"), with the keyed evidence files and the planted-defect
   outputs. Plain words, short sentences.
3. `dev/audit/ws3_ws9/parity/remaining_pricing.md`, at most 60 lines: the
   four groups of part 2 as one table and a short paragraph each.
4. In `maintainer_table.md`: only the rows the investigations change and
   the closing sections brought up to date. No count of an earlier
   preparation changes silently.
5. A closing report: per investigation done or not done and why, the
   counts, the wall time of each run, and whether any possible behavioural
   difference appeared.

One R parent of your own at a time; other sessions on this machine run
their own R, which is expected. Nothing is called equal that was not
compared; no tolerance, no rounding. Do not commit. Do not start anything
this brief does not name.
