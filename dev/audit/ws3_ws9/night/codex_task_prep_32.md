# Codex task, campaign preparation 32: the Cut 56 assembly recheck with the approved expectation

Role: task brief for one Codex run in its own checkout (a worktree branched
from `audit/ws3-ws9-campaign`). Preparation only: nothing you run is a
measurement result, nothing is registered, no night sheet is edited.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`.

## Why

Night 2 rechecks the Cut 56 assembly comparison: a sweep cell and a
walk-forward cell, eight pairs each, 32 slots, the Cut 56 base `ed259ed0`
against the candidate, on the shared timing harness with both bounds at
1.000. The historical sweep cell stops on current builds because its
result digest contains the generated candidate labels, which Cut 58
changed.

The maintainer approved a replacement expectation on 2026-12-30. Read his
words first, verbatim: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`,
"Fifteenth message", section 4. Where this brief and that record differ,
the record wins. In short: the replacement is approved "limited to the
generated candidate-label change attributable to Cut 58, LDG-3437"; the
historical baseline and its original expectation, the walk-forward
expectation, the common useful-work comparison, all performance thresholds
and "the refusal of any further unexplained difference" are preserved; and
the record must say that "this fixture primarily qualifies the assembly
workload and provides limited independent economic assurance because none
of its candidates closes a trade."

Read also: `dev/audit/ws3_ws9/night/cut56_digest_difference.md` (the
decision paper, with the per-candidate evidence in `night/cut56_fields/`),
`dev/audit/ws3_ws9/night/measurement_decisions.md`, section Q6 part b (how
the port must treat the digest), `dev/bench/timing/protocols/cut56-assembly/`
and `dev/bench/cut56/` (historical records: not edited, not sourced at run
time).

## What to write

A draft protocol folder
`dev/audit/ws3_ws9/protocol_draft/ws3-assembly-1/` with the four files the
harness expects (`workloads.R` 90 to 130 lines).

- The two cells of the historical protocol, the same fixture, quantities,
  seeds 12 and 42, row order and the 46-column check. Copy the historical
  definitions that are needed, unchanged, and say in `protocol.md` which
  lines came from where.
- **The expectation is selected by the build that runs.** For the base
  `ed259ed0`: the historical expected digest, unchanged. For the
  integrated tree and later candidates: the approved replacement, which is
  the digest of the same four per-candidate vectors with the candidate
  labels the build generates. The workload validates the actual digest
  against the expectation selected for its own build before it returns
  work, keeps the actual digest in the record's sidecar, and refuses any
  other difference. An unknown build has no expectation and refuses.
- **The label change is checked, not assumed.** The replacement is approved
  for labels only. So on a build that uses the replacement the workload
  also verifies, against the frozen per-candidate reference of the base
  (`night/cut56_fields/base-sweep.csv`, frozen into the protocol folder by
  digest), that execution seed, final equity, trade count, candidate row
  and strategy parameter are equal at all 1,000 positions, and that the
  only differing vector is the candidate id. A difference anywhere else
  refuses.
- **One common work string on both arms**, as the shared checker requires:
  it identifies the workload and carries a digest of the label-independent
  vectors (seeds, final equity, trade counts, order), which must be equal
  across arms. The label-bearing digest stays in the sidecar and is
  validated per build as above.
- The walk-forward cell keeps its historical expectation. Mind Cut 68:
  test runs are fold-aligned and only live handles are closed; if the
  historical handle cleanup no longer applies, change only that and say
  so.
- `thresholds.csv`: both bounds 1.000, as in the historical protocol.
- `protocol.md`: plain words; what each cell runs; the rule for selecting
  the expectation; the maintainer's approval with its limits; and his
  sentence on limited economic assurance, quoted.

## Rehearsal, untimed

Base `ed259ed0` is installed read-only at
`E:/ledgr-tmp/night-prep/libs/ed259ed0-prep25`; the candidate for rehearsal
is the integrated tree at `../ws3-ws9-env/lib-5bec69a3`. With
`dev/audit/ws3_ws9/tools/run_workloads.R --one`, each cell once on each
arm; the work strings equal across arms. Scratch under
`E:/ledgr-tmp/night-prep/32/`. Then show the checks can fail, on copies:
one changed final equity, one changed seed, two candidates swapped, a
changed label on the base, a build with no expectation, and the base's
historical digest offered on the candidate.

## What to produce

1. The draft folder.
2. `dev/audit/ws3_ws9/night/codex_report_prep_32.md`, at most 40 lines:
   what each clock calls; the expectation rule as implemented; the
   rehearsal's wall time per cell and arm (sizing only); the refusals
   shown; the exact command lines for the 32-slot window, written out but
   not put into a night sheet; anything that would stop a registration.

## Rules

- Every clock you read uses `as.numeric(Sys.time())`. One R process of your
  own at a time; other sessions on this machine run their own R, which is
  expected and no reason to stop or wait. Stop instead of waiting if one
  run of yours exceeds five minutes.
- No power-plan or affinity change, no shared-runner window, no
  registration. Do not edit historical folders, night sheets, the decision
  paper or anything under `R/`, `src/`, `tests/`.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration. Install nothing.
