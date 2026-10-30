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
