# Peer host guard: background observed, not vetoed

Answer: idle R must not block measurement. The old guard rejects two
long-lived jobs despite zero CPU increase across a two-second sample and
zero owned-tree affinity violations. The replacement accepts those same
jobs and records them. No unrelated process was stopped or reconfigured.

Policy follows the already accepted shared timing change0de48f7f; this is
an update to the existing peer runner, not another timing harness. Enforce
High performance/owned-tree0xFFFF, native correctness and all existing
repeat/reset/output/time/memory requirements. Observe background activity;
retain all repeats and spread. Do not certify absence of contention or
rehabilitate historical invalid clocks. New policy: background_observed_v1.

Executed probes (TEMP = C:/Users/maxth/AppData/Local/Temp):

- memory.ps1 -SamplerMode hostwitness, output
  TEMP/ledgr-peer-guard-observed-host-probe-20261030-2: real idle R at both
  boundaries is observed; five native processes complete in each case.
  host_gut.csv and per-boundary attempts/session retain actual outcomes.
- financial_controls.csv: all20 cold/warm PMwR outputs exactly match the
  frozen headline financial control. These guard-probe clocks are not
  promoted as new headline measurements.
- memory.ps1 -SamplerMode witness, output
  TEMP/ledgr-peer-guard-affinity-probe-20261030: real128MiB child attribution
  passes; its deliberately wrong affinity is detected. Child exits naturally.
- Current Get-HostState accepts actual High performance with the old R jobs;
  an injected Balanced response rejects without changing the real power plan.
- suite_validate on an in-memory copy of the stopped headline record accepts
  background observations100; changing power or affinity still rejects.
  Original records were not rewritten.

Runner/checker/gut remain existing suite/run_suite.ps1, memory.ps1 and
check.R. The first host probe stopped with a null-valued annotation error
and is retained at TEMP/ledgr-peer-guard-observed-host-probe-20261030;
a separate five-process debug trial completes at TEMP/ledgr-peer-guard-debug-20261030.
Nullable creation-time formatting was made safe before the full probe above.

Demoted: R-presence and one-core-load rejection. Preserved: power, owned
identity/affinity, descendant attribution, native economics and every timing
attempt. Learned: the peer runner retained a policy already retired by the
shared harness. Independent review is pending before a new headline window.


Independent clean-context Codex /root/host_guard_review: scoped PASS after
one P3 correction, preserved in cut3_host_guard_review.md. Filter zero CPU
increments before retaining the top five; background_increment_probe.json
executes the corrected function on labelled synthetic counters, preserving
positive activity and an empty idle list. Earlier captured host lists are
not rewritten. Independent live guard/reader corruptions and recomputation
of all20 native controls pass. The reviewer did not independently rerun the
full native nine-workflow path or real-child allocation; its scope/approval
limits are explicit in the review. No other job was stopped or modified.

Current source counts: R1498 including38 executable Qmd lines/full forecast
2000; Python582/full1296; PowerShell536. Caps2000/2000/650 unchanged.


After scope clarification, executor fresh all-nine native rerun and existing
guts also complete under994c388a. Scratch:
TEMP/ledgr-peer-guard-final-native-scratch-20261030, exact native diff empty.
Guts: TEMP/ledgr-peer-guard-final-native-guts-20261030; changed fill, false
equivalence, record selector, missing peer, insufficient repeats, prior cash
and completed-run reuse are detected. This is executor evidence; it does not
rewrite the independent review's earlier execution limitation or close WS4.
The two ambient R jobs were left running throughout.
