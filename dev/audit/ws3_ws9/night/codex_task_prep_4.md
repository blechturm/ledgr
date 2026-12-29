# Codex task, campaign preparation 4: scope the eleven missing measurement commands

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). Scoping only: reading and one document. No
measurement script is written in this task, and nothing is run.

## Why

The two night plans ([night1.csv](night1.csv), [night2.csv](night2.csv))
list eleven steps as `PENDING`: the command that would measure them does not
exist ([report](codex_report_prep_1.md), "PENDING commands"). Neither night
can launch until they do. Before anything is written, the release
coordinator needs to know how much work that is, and the campaign owner
needs to see what each script will reuse. Writing scripts that duplicate an
existing tool, or that measure something the decided campaign does not ask
for, is the failure to avoid.

## Sources, in this order

1. [campaign_minimum.md](../campaign_minimum.md), revision 3: the decided
   campaign. Its sections 4, 5, 9 and 12 say what each campaign measures,
   how often and with which stop rules. This is the specification.
2. [measurement_matrix.md](../measurement_matrix.md) and
   [obligations.md](../obligations.md): what each number is for and which
   obligation it discharges.
3. [campaign.md](../campaign.md), section 6: the pieces listed as drafts to
   prepare.
4. What exists: the shared harness `dev/bench/timing/` (runner, checker,
   protocols), `dev/bench/` (the earlier cuts' tools, for example
   `v0_2_3_cut33_snapshot/run-growth.R`, the Cut 56 protocol, the H1
   observer where it is in this repository), `dev/audit/ws3_ws9/tools/`,
   `dev/audit/ws3_ws9/protocol_draft/`, and `dev/spikes/`.

Where the sources disagree, `campaign_minimum.md` revision 3 decides, and
your document says where they disagreed.

## What to produce

One file, `dev/audit/ws3_ws9/night/measurement_scope.md`, at most 200
lines:

1. **A table, one row per PENDING step** (eleven rows, in plan order):
   step; what it measures in one sentence; the obligation or gate it serves;
   what already exists that it can use unchanged, with the path; what is
   missing; the script or scripts to write, each with a proposed path and a
   size in lines (a range); the inputs it needs (synthetic, private store,
   which builds); its check (what makes a run valid, and what it compares
   against); whether it has to wait for something that does not exist yet
   (the joint Cut 64 candidate, a registered protocol, a private input).
2. **Totals:** the number of scripts and the sum of the line ranges; how
   many steps can be written and rehearsed now on the current integration
   build, and how many must wait and for what.
3. **Reuse you found**, where a PENDING step turns out to need little or
   nothing new, with the evidence.
4. **Doubts:** every place where the specification is not precise enough to
   write the script without a decision (a missing repetition count, an
   undefined check, an input nobody has named). One line each, with the
   section that leaves it open. Do not resolve them by guessing.
5. **A proposed order** for writing them, shortest path to a rehearsal
   first.

## Rules

- Read-only on everything except the one file named above. Do not write
  any measurement script, protocol folder or plan file. Do not edit the
  campaign documents.
- Nothing is run: no R process, no workload, no test. Reading files and git
  history is enough.
- Rules the scripts will have to follow, so the sizes are honest: one fresh
  R process per measurement; serial; stores and temporary files on `E:`;
  the shared harness for anything that is a paired timing; no speed
  threshold invented beyond what the campaign states; private rows, paths
  and identifiers never in a committed file; exported ledgr functions
  unless the campaign names an internal one.
- Budget the tooling small. If a step can be a protocol folder for the
  shared harness instead of a new runner, say so and prefer it.
- No path that names a user in the file. Search for `Users/` before you
  finish.
- Do not commit, push, create branches or change git configuration.
- Plain sentences. Lead with the totals.
