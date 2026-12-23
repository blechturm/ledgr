# Bytecode prerequisite extension

Role: record, [charter review](charter_review.md) F1–F5, WS90.
Status: working observation, 2026-12-23. [Original probe](probe_findings.md).
Authority: [spike protocol §1](../../../inst/design/spike_protocol.md). No gate or fork.

With the [original environment](probe_findings.md), run `Rscript --vanilla`
separately on `dev/spikes/strategy_bytecode/probe.R` and
`dev/spikes/strategy_bytecode/probe_extension.R` from the repository root.
[Captured output](probe_output.txt) retains both sessions in order.
Windows x64, R 4.6.1, optimize 2, installed WS90 `22613550`, debug off.

[The extension](probe_extension.R) repeats the sourced rule and loads
the pinned short `plain` rule into a child environment as the timing
harness does. Each original ran on a fresh synthetic sealed snapshot
with nonempty fills. For both admitted and trusted recovered callables,
the original was interpreted. The copy compiled with `compiler::cmpfun()`
retained bytecode after a same-process R serialization round trip,
checked before invocation. Its environment stayed locked with base as
parent. The provider attribute, formals, body, deparsed source and
non-hold targets at the February 4 pulse matched. Serialized size grew
from 637 to 2,147 bytes for the script and 389 to 1,243 for plain.
This does not show what a remote worker receives.

Four alternating batches of 200 standalone compilations per rule in a
single process took 1.40–1.55 ms elapsed per script and 0.70–0.85 ms per
plain compilation. These are descriptive component costs. No admission,
recovery, worker or execution code used a substituted function.

The final three output lines recompute historical per-operation medians
from [the frozen slots](../../bench/timing/records/cut52-helpers-1/ws90-final/attempt-1/raw.csv).
For plain, preflight went from 1.828 to 1.030 ms, construction from
49.323 to 43.152 and trusted recovery from 24.542 to 22.864. Compiling
in shared preparation could consume the entire preflight difference.
Those numbers come from different sessions and cannot establish the net
effect. Price construction and recovery directly in the proposed spike.
