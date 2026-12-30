# Codex tasks, campaign preparation 26 to 28: the night-2 commands on synthetic inputs

Role: one brief for three Codex runs, each in its own checkout (a worktree
branched from `audit/ws3-ws9-campaign`) and each with its own files. The
run prompt says which part is yours. Preparation only: nothing you run is a
measurement result, nothing is registered, no night sheet is edited.

## Read first, all parts

1. `dev/audit/ws3_ws9/night/measurement_scope.md`: the row of your step,
   the conventions above the table, and "Reuse found, and limits".
2. `dev/audit/ws3_ws9/night/measurement_decisions.md`, section 1 "Settled
   by the campaign owner": the rows that name your step. They fix what the
   scope left open.
3. The maintainer's decisions on those questions, verbatim: `git show
   origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_campaign_revision4.md`.
   Where this brief or the two files above differ from that record, the
   record wins.
4. `dev/audit/ws3_ws9/night/reuse_inventory.md`, the blocks of your step:
   what exists, what failed in the smoke runs and why.
5. `dev/audit/ws3_ws9/protocol_draft/ws3-integrated-1/workloads.R` and
   `corrections_answer.md`: the corrected economic helpers and work checks
   (revision 3). Reuse them; do not write a second set.
6. `dev/audit/ws3_ws9/night/measure/common.R` if your checkout has it: the
   shared dispatcher (fresh process per observation, build and dependency
   check, completeness check). It is a draft under review; use it as it
   is and report anything you needed that it lacks, instead of changing it.

The maintainer's reuse-first instruction binds: the shared timing harness
(`dev/bench/timing/`) as it is for every paired clock; no new framework; no
copy of harness code; historical protocol folders and spikes are not
edited and not sourced at run time. Exported ledgr functions only. No
function is assigned into a package namespace, and no timed process is
traced: counts and profiles run in separate processes.

## Part 26: short books (step `short_book_split`, campaign C)

Files, yours alone: `dev/audit/ws3_ws9/protocol_draft/ws3-short-split-1/`
(the four protocol files; `workloads.R` 100 to 160 lines) and
`dev/audit/ws3_ws9/night/measure/short-book-audit.R` (100 to 160 lines).

- The paired clocks: eight cross-build pairs of a 100-book series with a
  clock per book in the sidecar, so that books 1 to 10 and 91 to 100 can
  be compared and milliseconds per book reported with their spread; and
  two reset series per build with a fresh store at book 51. Every book is
  checked with the revision-3 work check; every intended trading book has
  fills; the work string is equal across books and arms.
- The audit companion, separate processes, never timed: operation counts
  (connections, marker reads, appends by table, transactions, checkpoints
  and the other items the settled row lists) by non-mutating tracing of
  DBI calls in the measuring session; rows by evidence category and store
  bytes with used and free blocks at books 0, 10, 50 and 100; the list of
  actual commit boundaries on each build.
- Interruption controls on both sides of every commit boundary are owed
  but are not part of this run: list the boundaries you found and say, for
  each, how it could be interrupted through public means or that it cannot.
  Do not build fault injection.
- Builds: v0.2.2 `7539be45` and the integrated tree `5bec69a3e`, with the
  pinned DuckDB 2.0.0 library, as the corrected draft's README names them.
  If a library is missing, report it; install nothing.

## Part 27: the grid worker and its phases (steps `synthetic_grids`, `worker_startup`, campaigns D and J)

Files, yours alone: `dev/audit/ws3_ws9/night/measure/grids.R` (180 to 260
lines) and `dev/audit/ws3_ws9/night/measure/grid-phases.R` (110 to 170).

- `grids.R`: the nine synthetic cells (the dense 100 x 756 fixture of
  `dev/audit/ws3_ws9/tools/cut43_dense_input.R`; 10, 100 and 1,000
  candidates on 1, 2 and 4 workers; five fresh processes each), with the
  frozen `cut33_momentum` recipe and one prepared experiment, and a check
  mode that compares the whole candidate result across worker counts:
  exact economics, seeds and order, with every excluded product-generated
  identity or time field named and explained. It must take the input and
  the grid as arguments, because the private grids will reuse it
  unchanged.
- `grid-phases.R`: the one-worker phase profile on the synthetic input
  (preparation, candidate start, the pulse stages, diagnostics, result
  construction; fixed per-candidate cost against per-pulse and
  per-diagnostic cost) and, as a second mode, daemon launch, input
  replication, dispatch, first and later jobs at two and four workers on
  the production route. Use `Rprof` and timing around public calls. Where
  a required split cannot be had without instrumenting the package, stop
  that split and report the seam: the function, why no public route
  reaches it, and the smallest instrumentation that would. Do not build
  it.
- The Cut 56 assembly recheck and the memory sampler are not part of this
  run: the first waits for a maintainer decision, the second for private
  code.
- Rehearse on 10 and 100 candidates only. The 1,000-candidate cells and
  anything expected to run longer than two minutes or to hold more than
  2 GB are listed for a booked slot, not run. Two and four workers are the
  one exception to "one process of your own at a time", and nothing else
  of yours runs beside a worker cell.

## Part 28: reads, walk-forward and the reconstruction peak on synthetic inputs (steps `reads`, `walk_forward`, `reconstruction_peak`, campaigns G, F, J)

Files, yours alone: `dev/audit/ws3_ws9/night/measure/reads.R` (160 to 240
lines), `read-counts.R` (100 to 160), `walk-forward.R` (120 to 180),
`reconstruction-peak.R` (90 to 140).

- `reads.R`: summary and the focused reads, cold then repeated, each cold
  surface as the first reader of a fresh process on its own copy of the
  store, with the process peak read at cold completion before the repeat;
  the stopped-run and no-action controls; warm reads on the fill-heavy
  100 x 756 fixture. Every focused answer is compared with the
  corresponding part of the full public result.
- `read-counts.R`: statements, proofs, and rows decoded against rows used
  for the readers, by tracing DBI calls in a separate, untimed process.
- `walk-forward.R`: a fresh rolling synthetic study per observation;
  extraction and promotion at 100 candidates with the repeated promotion
  on the same reviewed view; the checks the settled row lists (fold
  sequence, seeds, held-out economics, persisted and reopened equality,
  same-view reuse). Mind Cut 68: test runs are fold-aligned and a fold gap
  is refused.
- `reconstruction-peak.R`: reconstruction and a large cold read through
  public readers on a synthetic ledger whose size is an argument, two
  fresh processes per workflow, lifetime peaks read in the live process,
  the reconstructed result compared with the durable public result. Output
  rows and bytes are recorded beside the peaks. No claim about a bound.
- The private runs (largest private run, 26-fold study, real lifecycle
  clocks) are not part of this run. Each script takes its input as an
  argument so the same command serves them later; say what a private
  input must provide.
- Rehearse on small sizes (at most 200 x 1,000). List the larger recipes
  for a booked slot.

## All parts: rehearsal, report, rules

- Rehearse on the integrated tree, installed read-only at
  `../ws3-ws9-env/lib-5bec69a3`. Scratch under
  `E:/ledgr-tmp/night-prep/<part number>/`. Balanced power plan as it is.
- One R process of your own at a time (part 27's worker cells excepted).
  Other sessions on this machine run their own R all day; that is expected
  and no reason to stop or to wait.
- Show that every check can fail: for each one, a planted defect in a copy
  of the output that it refuses. Keep those outputs.
- Report, at most 60 lines, as
  `dev/audit/ws3_ws9/night/codex_report_prep_<part number>.md`: what each
  clock calls, by function name; which required figure could not be
  reached and the seam; the rehearsal's wall time per cell and
  observation (sizing only, not a finding about ledgr); the refusals
  shown; the exact command lines that would replace the PENDING entries,
  written out but not put into a night sheet; what waits for a private
  input, a decision or a booked slot.
- Lines are a stop signal: if a script would pass its upper bound, stop and
  say why.
- No power-plan or affinity change, no shared-runner window, no
  registration. Do not edit `night1.csv`, `night2.csv`, `night.R`,
  `common.R`, the scope or decisions files, another part's files,
  historical protocol folders or anything under `R/`, `src/`, `tests/`.
- No path that names a user in any file; take paths as arguments. Do not
  commit, push, create branches or change git configuration. Install
  nothing.
