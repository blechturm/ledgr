# Codex task, campaign preparation 18: six corrections to the parity table

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparation 17; its rules, paths,
libraries and the digest condition apply unchanged. Not to be started
while a timing window holds the machine.

## Why

The independent check of the repair says it holds where it was aimed and
names six corrections before the table goes to the maintainer. Read it
first, verbatim (`git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md`, last
part). Where this brief and the check differ, the check wins. The
maintainer's direction stays: prefer direct comparison of recorded and
current values; do not grow the replay into a second engine.

## The six corrections

1. **Ledger `position_delta`.** A ledger `position_delta` changed by one
   alone (`s2_cost_spread/run`, event 1) still passes on both arms: the
   replay derives fill deltas from quantity, and the direct comparator
   checks `position_delta` only for opening lots. Compare `position_delta`
   directly, pin against current, for every ledger event of every
   workload. The older port CSV already holds a literal comparison of all
   313 for that workload; reuse what exists.
2. **Class 2 kinds that still rest on the earlier bounds:** some of K19,
   and K32, K34, K38, K40; K26's agreement at eight decimals does not
   establish the cash-delta rule; the twelve supplementary kinds need
   field-specific evidence (`maintainer_table.md:168-195` at `137a942e`).
   Give each a direct comparison or the exact reproduction of its rule, or
   move it to class 5.
3. **Class 3.** K115, K117 and K118 align candidate labels by grid row
   without regenerating them: regenerate, or say so in the table. The six
   `feature_union_hash` rows reuse a hash after checking its inputs; the
   reviewer regenerated all six and they match: regenerate them in the
   record too.
4. **Class 4.** K3 and K4 cite no owning cut: find the owner (commit,
   ticket, contract rule group) or say none is established. K83 has shape
   evidence; its 52 price and four target leaves need a literal comparison.
5. **The discrete count.** The table still says 15 differences. With fill
   quantity included the run flags 128 of 46,458: the 15 seed-rule
   differences and 113 quantity differences in the workloads with sizing
   feedback. State both and where the 113 are attributed.
6. **Direct before replay.** 3,602 numeric pairs and 24 price pairs that
   the replay covers are directly equal between the pin's record and the
   current build. The reviewer's keyed lists are
   `E:/ledgr-tmp/parity-repair-check/directly_equal_replay_rows.csv` and
   `directly_equal_price_rows.csv` (read-only; regenerate the lists
   yourself and compare with them). They need no reconstructed arithmetic:
   move them to class 1 and let the replay carry only rows that differ.

Add to class 5 whatever of points 2 to 4 stays open.

## The table's last section

Do not build any of the following; list each as an option with a price
(what would be written, what would be run, roughly how long), for the
maintainer to decide which assertions remain release obligations:

- the publication fault reused with the recorded fixture, for recovery
  after durable completion;
- the existing private fold-list constructor, for the recorded 24-hour
  two-fold windows;
- the worker sink observed for the named fields, for full two-worker
  traces;
- a read-only keyed comparison of stored pin and current tables, for the
  values the port does not read.

Take the reviewer's table of the 46 uncovered engine-internal workloads
(section 5 of the check: per group, the current test that covers the
behaviour and what stays open) into the record, attributed to the check,
after confirming for each named test that it exists at the path given.

## What to produce

1. `dev/audit/ws3_ws9/parity/maintainer_table.md`, corrected in place.
2. `dev/audit/ws3_ws9/parity/repair_check_answer.md`, at most 60 lines:
   one row per correction: done with the result, or not done and why; and
   the class counts before and after.
3. The scripts you correct, each with its usage line. Earlier result files
   other than the table are not edited.

## Rules that stay

- One R parent session at a time. Outputs under
  `E:/ledgr-tmp/pin-port-all/`.
- The pin library, the pin source tree and the recorded outcomes are
  read-only. The pin and the current build run in separate sessions.
- Nothing is called equal that was not compared. Do not judge
  acceptability and do not write PASS.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration.
