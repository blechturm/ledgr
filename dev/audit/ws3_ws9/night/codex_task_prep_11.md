# Codex task, campaign preparation 11: the four unexplained kinds and the two restart recipes

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparations 7 and 8. Their
rules, paths, libraries and digest condition apply unchanged. Read
[../parity/maintainer_table.md](../parity/maintainer_table.md) first, then
[../parity/pin_capture_priority.md](../parity/pin_capture_priority.md) and
the identity scripts it names.

## Why

Two things are still open in the comparison against the pin outcomes:

1. Kinds K79 to K82 stay unexplained because nine changed identity fields
   were replayed for the feature workloads only: `candidate_features`,
   `execution_assumptions`, `feature_fingerprints`, `feature_set_hash`,
   `feature_union`, `feature_union_hash`, `snapshot_hash`, `strategy_hash`,
   `strategy_preflight`. Their other occurrences lack the original
   strategy, parameter, snapshot or policy inputs. Those inputs are in the
   recorded recipes.
2. `s5_restart_opening` and `s5_restart_plain`: the port moves the option
   the strategy reads into `params`; the restart then refuses with
   `ledgr_run_hash_mismatch`, so the recorded success after restart is not
   reproduced.

## Part 1: replay the remaining identity occurrences

For every occurrence in
`E:/ledgr-tmp/pin-port-all/prep8-complete/identity-analysis/changed_identity_inventory.csv`
that is not yet replayed:

1. Regenerate the original inputs from the recorded recipe, in a pin
   session and in a current session, through public constructors, as
   preparation 8 did for the feature subset. A rerun on the pin counts
   only if its recorded tables reproduce by digest.
2. Recompute the field under the pin's rule and under the current rule and
   compare each with the recorded and the current value by literal
   equality.
3. Where the current value differs because the port changed an input (a
   repaired strategy, added `.pin_port` captures), say so per occurrence:
   that is a port effect, not a rule, and is not called a match.
4. Where an occurrence still cannot be replayed, name the missing input
   and why the recipe does not supply it.

Then restate the class of K79 to K82. A kind leaves "unexplained" only if
every changed leaf in it is regenerated under both rules or tied to a
named port effect with the changed input shown.

## Part 2: the two restart recipes

Read only at first; run only what is needed to confirm a reading.

1. State exactly what the recorded recipe does on the pin: how the first
   attempt fails, what differs at the second, and what the pin recorded.
2. State what v0.3.0 does with a restart when nothing in the run's
   identity changed, and when a parameter changed. Cite the contract rule
   group and the test that witnesses each (search `tests/testthat` and
   `inst/design/contracts.md` for restart, resume and
   `ledgr_run_hash_mismatch`).
3. Decide by execution whether the recorded outcome (first attempt fails
   with the injected strategy error, second attempt completes) can be
   reproduced on the current build through exported functions **without
   changing the run's identity between attempts**. Strategy admission
   refuses options and mutable environments; do not work around it. If a
   faithful port exists, run it and compare with the recorded tables. If
   none exists, say which rule forbids it; do not weaken the recipe to
   make it pass.

## What to produce

1. `dev/audit/ws3_ws9/parity/pin_identity_replay.md`, at most 80 lines:
   per field, occurrences replayed, matched under each rule, port effects,
   still missing; then the class of each of K79 to K82 with the reason;
   then part 2's three answers.
2. `dev/audit/ws3_ws9/parity/pin_identity_replay.csv`: one row per
   occurrence that does not match under a rule, is a port effect, or stays
   unreplayed.
3. The scripts, each with a usage line. R where practical; reuse the
   preparation 8 scripts instead of copying them.
4. Earlier result files are not edited.

## Rules that stay

- One R parent session at a time; a recorded recipe may launch the workers
  it itself asks for. Outputs under `E:/ledgr-tmp/pin-port-all/`.
- The pin library, the pin source tree and the recorded outcomes are
  read-only. The pin and the current build run in separate sessions.
- Nothing is called equal that was not compared. Do not judge
  acceptability and do not write PASS.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration.
