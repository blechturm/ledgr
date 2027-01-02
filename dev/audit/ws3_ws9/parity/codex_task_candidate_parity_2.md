# Follow-up: the 16 worker cases and `fe_declared`

Authority: release update 139 (2027-01-02). Your comparison stands as
reported, and the four owners are confirmed. Two parts are still owed. Same
worktree, same boundary, same scratch root (`E:/ledgr-tmp/pin-port-all/prep41`;
put new output under `E:/ledgr-tmp/pin-port-all/prep41/followup`). Do not
commit; I commit.

## 1. The 16 worker-dependent port cases

My first brief said "one R process at a time". That was wrong for these
cases: a sweep that starts its own workers is one process group and is
allowed. Your guard skipped 16 cases that the 2026-12-30 run had covered.

- Remove the worker-launch guard for this rerun. Run the 16 skipped cases
  of the port (and the crossover or other stages that were left unavailable
  or untested only because of the guard) with their workers, one parent
  process at a time.
- Compare them with the recorded `5bec69a3e` results exactly as the other
  cases, and give every difference an owner or `UNOWNED`.
- State what is still untested afterwards and why.

## 2. `fe_declared`

Direct events raised `Retained witness gate differs`, and the replay lacks
104 `fe_declared` trade keys. They look like trades of incomplete candidates
that the default trade reader leaves out since Cut 65 (LDG-3451). Do not
assume that.

- Request those candidates by name through the reader's own public argument
  for incomplete owners (read `R/sweep-retention.R` at `ebc9cb24a` for it)
  and compare their trades, key by key and value by value, with the recorded
  `5bec69a3e` values.
- Report: how many of the 104 keys are recovered that way, whether every
  recovered value equals the recorded one, and any key or value that is not
  explained. Then say whether the direct-events gate difference has the same
  cause, with the evidence.

## Rules

Other sessions share the machine. Before each launch of R, wait while an
`Rscript.exe` that is not yours is running (look every 20 seconds, at most
20 minutes, then go ahead and say so). Never stop a process that is not
yours. Stop your own run if free memory falls below 8 GiB. The only other
reason to stop is a step that needs a forbidden path. Anything else that
cannot be done as written: skip it, say so, carry on.

## Deliverables

- Update `dev/audit/ws3_ws9/parity/candidate_comparison.md`: the counts
  table after the rerun, a short section for each of the two parts, first
  line still the number of `UNOWNED` differences. At most 90 lines now.
- Final message, at most 20 lines: `UNOWNED` count first, then part 1 and
  part 2 results.
