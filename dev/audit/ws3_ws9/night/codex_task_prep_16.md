# Codex task, campaign preparation 16: inventory of existing tooling per measurement area

Role: task brief for one Codex run in this checkout (branch
`audit/ws3-ws9-campaign`, the worktree for campaign preparation). It comes
before any further script drafting.

## Why

The maintainer asked for a reuse-first preparation: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_instruction_campaign_reuse.md`.
Read it whole first; it is the authority, and its table of areas and
directions is the frame of this task. Then read his measurement decisions
(`.../maintainer_decisions_campaign_revision4.md`), the independent
protocol review (`.../protocol_review_ws3_integrated_1.md`),
[measurement_decisions.md](measurement_decisions.md) revision 4,
[measurement_scope.md](measurement_scope.md) and
[../campaign_minimum.md](../campaign_minimum.md) revision 3.

The earlier plan of sixteen new scripts predates that instruction. This
task finds out, by reading and by short smoke runs, what already exists
and whether it runs on the retained product as it is.

## What to do

### 1. Inventory, one block per area

The areas are the eleven rows of the maintainer's table, plus the later
decisions he names: the historical signal comparison, the separate sampler
compatibility record, the second reconstruction size, the complete
cold-reader inventory (every applicable surface and scale), the snapshot
rebuild and allocation commands, and the protocol review's corrections.

For each area list the existing tooling: path; what it does in one line;
which builds and schema it was written for; whether it loads the package
from source, replaces a namespace binding, uses a prototype dispatcher or
assumes an old schema (quote the line); what private tooling, rebuilt
input or candidate build it depends on.

### 2. Does it run as it is

For every piece that needs no private data and finishes in about two
minutes, run it once against the installed build
`<home>/ledgr-wt/ws3-ws9-env/lib-40343f75` (the run prompt gives the real
path) and record: ran and its work check passed; ran and failed (the first
error); not run and why. These are smoke runs: one R process at a time, no
timing is recorded as a result, Balanced power plan untouched, outputs
under `E:/ledgr-tmp/night-prep/inventory/`. Do not adapt anything to make
it run; a failure is the finding.

### 3. Classify, per area

The maintainer's six distinctions, as columns:

1. existing tooling usable unchanged (only if it ran in step 2, or say
   "not verified" and why);
2. existing tooling needing bounded adaptation (what, how many lines
   roughly);
3. new implementation, and why nothing existing serves;
4. deliberate duplication required for immutable protocol registration
   (the four-file layout, frozen inputs, commit verification);
5. remaining rehearsal, qualification, registration and independent review
   effort, in hours, with what the estimate rests on;
6. dependencies on private tooling, rebuilt inputs or the joint Cut 64
   candidate.

Also say, per area, whether the reused comparator covers what is owed:
quantities, economic outcomes, execution seeds, ordering and identities.
The protocol review found gaps in the `ws3-integrated-1` work checks;
list which areas derive from those checks and so wait for their
correction.

Look specifically at whether the Schur comparison and the historical
signal comparison can share one protocol folder or one workload file,
given their common baseline `19c05266`, with separate cells, clocks,
records and dispositions.

### 4. Unit times still unknown

List every runtime the budget needs and does not have: the growth
companion, the historical signal workload, each cold-reader surface and
scale, the warm and forced verification clocks, the second reconstruction
size, the sampler compatibility record, the store rebuilds. For each: the
rehearsal that would give it, whether that rehearsal needs the machine
alone, its expected duration, and whether the figure must be repeated on
the joint candidate. Do not run these rehearsals.

### 5. Basis for a calibration noise margin (no proposal)

The protocol review found that all eight thresholds of `ws3-integrated-1`
are the validity sentinel 1000, so `check.R --aa` judges nothing; a margin
must be predeclared, and naming it is the maintainer's decision. Collect
the basis only: from every same-build calibration record in the repository
(`dev/bench/timing/records/**` and the bench folders), per cell: the ratio
of arm medians, each arm's spread ((largest - smallest) / median), the
pairs, the build and the DuckDB version; what
`inst/design/manual/benchmark_methodology.qmd` says about calibration; and
the single-call exercise figures of `../protocol_draft/README.md`. One
table. No recommendation.

## What to produce

1. `dev/audit/ws3_ws9/night/reuse_inventory.md`: the blocks of step 1 in
   short tables, the classification table of step 3 (one row per area),
   the unknown unit times of step 4, the calibration basis of step 5, and
   at the top five lines: how many areas reuse existing tooling unchanged,
   how many need bounded adaptation, how many need new implementation, the
   total of new and adapted lines against the earlier 1,520 to 2,330, and
   the largest remaining uncertainty.
2. `dev/audit/ws3_ws9/night/reuse_inventory_smoke.csv`: one row per smoke
   run of step 2: path, command, outcome, first error.
3. Nothing else is written or edited: no script, no protocol, no plan file.

## Rules

- Plain words, short sentences; say each label once in words.
- Every statement about a file cites its path and line.
- Private data, the private repository and the pin library are not
  touched. `E:/ledgr-bench-dev` is read-only.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration. Do not install or modify any
  library.
