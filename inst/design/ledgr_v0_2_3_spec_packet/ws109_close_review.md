# WS109 independent close review

Role: record, non-binding.
Status: accepted at Cut 56 close on 2026-12-22. Original verdict retained below.
Authority: [Cut 56 and LDG-3414 through LDG-3416](tickets.yml) govern.

Codex drafted the Type 1 brief under the instruction to review until
green. Check the installed product f7ec41ef against ed259ed0, independently
challenge the inputs, the seven optimization shapes and the evidence,
including the supplemental identity discrepancy. Fable reached its limit
before reviewing. Two fresh Claude CLI Opus 5.5 sessions at high effort
reviewed read-only. Codex ran the checks. No private market data or
raw H1 records were shared.

## Round 1 · PASS

The reviewer found one assembly path for training and standalone sweeps,
unchanged casts and worker envelope, correct list-cell handling and
debug-only validation. No new production loop over records. The reviewer
recomputed timing, process and H1 ratios, checked the run order and work
digests and accepted the [fixed-input explanation](../../../dev/bench/cut56/README.md#h1-revision-3).
Two low concerns led to verification work.

- L1. The initial explanation lacked independently checkable digests.
  The registered supplement mistakenly required equal keys for different
  generated snapshot IDs. Recorded the failed assertion and its scope.
  Added the [replay](../../../dev/bench/cut56/keys.R) and all six pairs
  of digests. Both arms on a common source matched. Substitution of
  each original ID explained the complete difference.
- L2. A multi-part custom strategy error might produce more than one
  row. The [public probe](../../../dev/bench/cut56/condition.R) found
  one cell containing both parts on both builds, whether the failure
  was first, alone or in the middle. No product correction warranted.

Retained panel assembly was outside the measured workload. The standalone
H1 run does not exercise this change. Neither gets a speed claim.

## Focused confirmation · PASS

A fresh reviewer verified both dispositions against code, controls and
aggregate evidence. The reviewer could not inspect private inputs or
run code and relied on the recorded executions. Added the three matching
[condition digests](../../../dev/bench/cut56/condition.csv) and spelled
out the common generated sweep ID exclusion. No open review finding.
The maintainer accepted WS109 and closed Cut 56 on 2026-12-22.
