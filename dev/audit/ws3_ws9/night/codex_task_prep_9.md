# Codex task, campaign preparation 9: the shared dispatcher and the V2 command

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). It writes the first two of the sixteen scripts
scoped in [measurement_scope.md](measurement_scope.md). The design is the
one the maintainer approved on 2026-12-29 (`git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md`,
"Verification clocks"), against question Q15 of
[measurement_decisions.md](measurement_decisions.md) revision 4. Read
both, then [campaign_minimum.md](../campaign_minimum.md) section 4 (H) and
section 9, and `inst/design/spike_protocol.md`.

This is preparation. Nothing you run is a measurement result: the
rehearsal below only shows that the command works and how long it takes.

## What to write

Both under `dev/audit/ws3_ws9/night/measure/`.

1. `common.R`, 80 to 120 lines. Sourced by every measurement script. It
   holds only what the eleven commands share:
   - run one worker as a fresh `Rscript` process, serially, with `TMPDIR`,
     `TMP` and `TEMP` set for the child to a folder passed in (on `E:`),
     and the library path passed in; return exit status, wall seconds and
     the child's own result file;
   - refuse to start when the named library does not hold a ledgr build
     whose `SOURCE_COMMIT.txt` equals the commit passed in, or when DuckDB
     is not the version passed in;
   - a completeness check: the expected cells and repetitions against the
     result files present; a missing result is an error, never a pass.
   Reuse `dev/audit/ws3_ws9/tools/guarded_run.R` where it already does the
   job; do not copy it. No framework: plain functions.
2. `verified-open-v2.R`, 70 to 110 lines, with three modes in the one file:
   parent (dispatch), worker (one observation), check.
   - Fixtures: the two tiny fixtures of `dev/bench/cut57/build-public.R`,
     built once before any clock, into the scratch folder.
   - **Seven fresh processes per fixture, fourteen in all** (the accepted
     budget). Each process takes three clocks, in this order:
     1. `first`: the first verified open of the store in that process, from
        the open call to the first useful result;
     2. `warm`: a new experiment on the unchanged verified handle,
        rebuilding preparation and features and completing one whole
        durable book through fills, cash, holdings and equity;
     3. `forced`: a batch of 20 forced reopens, each of which must verify
        again; the batch is one clock, reported per reopen too.
     Close is clocked beside the clocks and reported separately.
   - The three clocks share a process, so a later clock may be faster or
     slower for having followed the earlier ones. The summary must say so,
     and the rehearsal must show what can be shown about it: run two extra
     processes per fixture that take `forced` first and `first`-then-`warm`
     after, clearly labelled as an order control outside the fourteen, and
     report both orders side by side.
   - Exported ledgr functions only. Find how a first and a forced open are
     made in `dev/bench/timing/protocols/cut57-snapshot/workloads.R` and
     `dev/spikes/tiny_open/measure.R` and probe the installed build before
     writing: if a clock cannot be reached through exported functions,
     stop and say so; do not reach into the namespace.
   - Check mode: every expected file present; the snapshot identity equal
     across all observations of a fixture; the warm book's fills, cash,
     holdings and equity equal across processes; and, from one separate
     traced process per fixture that is not clocked, evidence that
     `forced` hashes the snapshot and `warm` does not. State how the trace
     is taken (tracing DBI calls in the measuring session is allowed;
     assigning into the package namespace is not).
   - Output: one CSV row per process and clock (fixture, process, clock,
     seconds, build commit, DuckDB version) and a summary with median,
     minimum and maximum per fixture and clock. No ratio is judged: V2 has
     no gate.

## Rehearsal

One rehearsal on the installed build
`<home>/ledgr-wt/ws3-ws9-env/lib-40343f75` (the run prompt gives the real
path), outputs under `E:/ledgr-tmp/night-prep/v2/`. One R process at a
time. Balanced power plan as it is; do not change host settings. Run the
check mode on its output. Then break one thing on purpose in a copy of the
output (remove one result file; alter one identity) and show the check
refuses each.

The unit times this gives must be repeated on the joint Cut 64 candidate;
say so in the report.

## What to produce

1. The two scripts, each with a usage line at the top.
2. `dev/audit/ws3_ws9/night/codex_report_prep_9.md`, at most 60 lines: what
   each clock calls (the exported functions, by name); whether every clock
   was reachable; the rehearsal's wall time in total, per process and per
   clock (this replaces the eight-minute estimate; it is not a finding
   about ledgr); what the order control showed; the two refusals shown;
   anything in the design that could not be built as written.
3. Do not edit `night1.csv`, `night.R`, the scope or decisions files, or
   anything outside `dev/audit/ws3_ws9/night/`.

## Rules

- Lines are a stop signal: if either script would pass its upper bound,
  stop and report why instead of writing more.
- No path that names a user in any committed file; write `<home>/` or take
  paths as arguments. The library path above is an argument, not a
  constant in the script.
- R only, no Python. Do not commit, push, create branches or change git
  configuration. Do not install or modify any library.
