# Cut 3 host guard: independent Type 1 review

Clean-context Codex `/root/host_guard_review`, 2026-10-30. Scope:
maintainer-directed host correction at `f85635ce`, then its one-line positive
CPU filter correction. Initial **CHANGES_REQUIRED**; focused correction review
**PASS**. Two invocations, one correction round; no remaining finding or
Type 2 concern. This is not LDG-3143/WS4 close acceptance.

## F1 (P3), closed: zeros entered the positive CPU list

`Background-Load` sorted all matched processes and selected five, including
zero increments, contrary to the active protocol's positive-increment promise.
Committed witness metadata and an independent live two-second sample both
showed zero entries. The correction filters `cpu_sec > 0` before sorting and
selecting five. Independent execution of the actual selection statement on
0,2,7,1,0,5,4,3,6 returns 7,6,5,4,3; zero-only input returns an empty list.
The actual corrected function also returned an empty list on a live zero-load
sample. No fixture/oracle change or background veto was introduced.

## Independent evidence and assessment

Read AGENTS, cut 3 host amendment/LDG-3143, active protocol, host evidence,
reviewed diff and shared `dev/bench/timing/host.R`. An observational desktop
policy is appropriate with every repeat/spread retained, disclosed sampling
limits and no contention-free claim. Historical invalid clocks stay invalid;
package/frozen baseline sources are unchanged.

Executed actual host-state/tree/violation functions in isolation using a
read-only CIM inventory. Ambient Rscript PIDs 61860 and 54644 were observed;
actual High performance accepted. The real inventory with cloned correct
owned-tree affinity accepted/annotated other R; cloned 0xFFFFFF and mocked
Balanced rejected. No process or actual power plan was modified or stopped.

Read both five-attempt host witnesses and independently recomputed all 20
saved PMwR native cold/warm controls using current `suite_read`/`suite_control`
against the frozen headline control: identical. Both boundaries retain complete
status, `background_observed_v1`, R before/during/after and CPU PID/creation
metadata. Executed `suite_validate` on the stopped headline record and cloned
corruptions: background 100 accepted; Balanced and 0xFFFFFF rejected. Disk
records were untouched. Existing real-child/memory evidence was inspected;
that witness was not rerun independently.

## Execution limitation and approval record

Automatic approval review rejected a fresh all-nine native scratch/gut run,
interpreting it as conflicting with an earlier read-only/no-benchmarks request.
No native process started from that call; it was never retried or bypassed.
The safer read-only guard execution and saved-native recomputation cover the
changed seam; native adapters did not change. Fresh all-nine execution remains
an explicit limitation. Missing five-repeat headline measurements keep
LDG-3143/WS4 open. The initial review-file write was also rejected. Scope was
then clarified: the earlier restriction applied to the separate Claude
information request; subsequent maintainer instructions authorized finishing
the workstream and redesigning the guard. This record-only write follows that
clarification. Reviewer changed no implementation or tickets.