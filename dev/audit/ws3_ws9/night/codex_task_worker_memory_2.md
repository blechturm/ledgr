# Follow-up: worker identity in the observer's check (correction round 1)

An independent review found the whole-command peak and the ending sound,
and one real weakness: `check` and `aggregate` accept "at least w" R
descendants, so an extra R helper process can stand in for a worker that
was missed, and in serial mode an extra R child is ignored. Same worktree,
same boundary and rules as the first brief. Do not commit; I commit.

## Changes, in `observe/report.py` only (and the README and the tests)

1. Exact count. For a cell declared with w > 1 workers, the distinct R
   descendants of the cell parent seen over the cell must be exactly w.
   More or fewer refuses the record (`workers`). For w = 1 (serial), any R
   descendant of the cell parent refuses it.
2. Presence. Each counted worker must be seen alive in at least half of the
   cell's samples and active in at least one. Otherwise refuse with a new
   label `worker_presence`. (A worker that lived for a fraction of a second
   then cannot pass, and a helper that replaced it cannot either.)
3. `aggregate` applies the same validation before it writes, as now.
4. README: say that the count is exact, that a helper R process under a cell
   parent refuses the record, and that the caller's kill of the process tree
   is what ends a run whose root was created but not yet assigned.

Do not change `capture.py`, `observe.py`'s interface, `memory_window.csv`
or `measure_private/common.R`.

## Tests

- Add planted cases to `test_observe.py`: one extra R descendant in a
  two-worker cell (refused `workers`); an R descendant in a serial cell
  (refused `workers`); a worker present in a quarter of the samples (refused
  `worker_presence`). Keep the existing seven.
- Replay `check` and `aggregate` on the three real synthetic records
  `E:/ledgr-tmp/worker-memory/trial-2/worker_memory_g1/raw1`, `raw2`, `raw4`
  (100 candidates on 1, 2 and 4 workers; read-only, write your outputs under
  `E:/ledgr-tmp/worker-memory/dev-2`). They must still pass. If one does not,
  say exactly which rule refused it and what the record shows (counts and
  shares only); do not loosen the rule to make it pass.

The only reasons to stop: a step needs a forbidden path; free memory below
8 GiB. Otherwise skip, say so, carry on. Final message, at most 12 lines:
what changed, the planted refusals with their labels, the replay results.
