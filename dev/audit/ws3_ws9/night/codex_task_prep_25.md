# Codex task, campaign preparation 25: why the Cut 56 sweep digest differs

Role: task brief for one Codex run in its own checkout (a worktree branched
from `audit/ws3-ws9-campaign`). A read-and-compare task. It prepares a
decision for the maintainer and changes no expectation.

## Why

The Cut 56 assembly comparison is part of night 2 (the recheck of 32
slots). Its sweep cell stops on current builds:
`identical(hash, expected[[kind]]) is not TRUE`
(`dev/bench/timing/protocols/cut56-assembly/workloads.R`; smoke log rows 11
and 27 of `dev/audit/ws3_ws9/night/reuse_inventory_smoke.csv`). The walk
cell passes. The digest is taken over four fields per candidate: candidate
id, execution seed, final equity, number of trades.

A replacement expectation changes the result oracle, so only the maintainer
can approve one, and only after every field difference is explained
(`dev/audit/ws3_ws9/night/measurement_decisions.md`, section Q6, part b;
read it first). This task produces that explanation.

## What to do

1. Install the Cut 56 base `ed259ed0` with
   `dev/audit/ws3_ws9/tools/install_build.R` into a new folder under
   `E:/ledgr-tmp/night-prep/libs/`. The other arm is the integrated Cut 64
   tree `5bec69a3e`, installed read-only at `../ws3-ws9-env/lib-5bec69a3`.
   If the base does not build, stop and report.
2. On each build, in its own session, run the sweep cell's workload up to
   the point where the four fields exist, and write them out per candidate
   in recorded order, with the digest the build computes and the expected
   digest in the file. Do the same for the walk cell and for the
   46-column check the workload makes. Do not edit the historical workload:
   write one small script `dev/audit/ws3_ws9/night/measure/cut56-fields.R`
   (at most 80 lines, usage line on top) that sources the definitions it
   needs from the historical file by name and stops before the assertion.
3. Compare the two builds field by field, by candidate position and by
   candidate id where the ids agree: literal equality, numbers as doubles,
   no tolerance.
4. Explain each differing field: which integrated change owns it (cut,
   ticket, the line in `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`
   or in the v0.3.0 register), and why that change must alter this field.
   Read the change; do not infer the owner from the field's name. Say for
   each field whether it is an identity (a label, a key, a seed derivation)
   or an economic value.
5. **A difference in final equity or in the number of trades is an economic
   difference.** So is a different candidate order that is not explained by
   a label change alone. If one appears and no accepted change owns it,
   stop at once and put that in the first line of your report as a
   possible behavioural difference.
6. If the builds between the two would help to attribute a difference, the
   installed libraries `../ws3-ws9-env/lib-40343f75`,
   `../ws3-ws9-env/lib-b5f06b03` and `../ws3-ws9-env/lib-c9ee62fb` may be
   read as further arms. Install nothing else.

## What to produce

1. `dev/audit/ws3_ws9/night/cut56_digest_difference.md`, at most 40 lines,
   written for the maintainer: the answer first (which fields differ, how
   many candidates, whether economics, seeds and order are unchanged), then
   one row per differing field with owner and reason, then what a
   replacement expectation would and would not change. Plain words, short
   sentences. No recommendation to approve: that is his.
2. The per-candidate field files as CSVs under
   `dev/audit/ws3_ws9/night/cut56_fields/` (synthetic data only, so they may
   be committed), and the script.
3. A closing report: done or not done per step, and whether any possible
   behavioural difference appeared.

## Rules

- No replacement digest is written anywhere. Do not edit
  `dev/bench/timing/protocols/cut56-assembly/`, `dev/bench/cut56/` or
  anything under `R/`, `src/`, `tests/`.
- One R process at a time. Scratch under `E:/ledgr-tmp/night-prep/cut56/`.
  No power-plan change, no timing: seconds are not reported.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration.
