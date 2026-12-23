# Bytecode for admitted strategies

Role: record, proposed bounded spike for Cut 52 WS90, LDG-3385.
Status: draft by Codex at the maintainer's request, 2026-12-23.
Authority: [spike protocol](../../../inst/design/spike_protocol.md) and
[Cut 52](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).
No spike execution, production change, gate attempt or exception authorized.

## One question

Can compiling the verified strategy once per executable construction
recover the small script's lost per-call performance without moving a
regression into setup or changing any supported result or evidence?

**Cheaper prerequisite.** Can R compile a copy in the existing private
environment and preserve source and targets on one real pulse?
[Yes for the sourced rule](probe_findings.md). The compiled copy was
larger and default `identical()` could not detect the difference.
[WS90](../../bench/v0_2_3_cut52_helpers/README.md#ws90-independent-review-correction-1)
observed bytecode in the earlier top-level script and its absence on
the admitted callable. Loading workloads in a child environment hid
this difference. The choice of remedy remains open.

## Smallest experiment

Compare exactly two forms of the same installed WS90 source at
`22613550`. Keep one untouched. In a disposable copy make one change
in how a verified executable is produced, using R's existing compiler
on the private definition. Keep normal R settings and record them.
Use separate fresh processes and installed libraries outside the source
tree, including the workers. No change to package files in this checkout.

Start with the sourced rule from the probe. Observe the actual callable
at a live strategy invocation and compare its work with the untouched
form. Keep tracing out of measured runs. Observe bytecode directly.
Default function equality and a compiler return value cannot establish
what the live callback received. If that path cannot demonstrate
the original interpreted state and a compiled intervention, stop as
inconclusive. Build this runnable comparison before expected rows,
later cases or a checker. Freeze only observations it can falsify,
naming the reviewer in the evidence commit.

**Kill condition.** Stop and return to the maintainer if this requires
a new identity or evidence rule, persisted bytecode, ambient bindings,
a cache, a second execution path or weaker checks. A design change
belongs in Type 2 review under the [RFC routes](../../../inst/design/rfc_cycle.md).
Do not expand the fork to solve it.

## What would make the comparison meaningful

Follow [reproducibility](../../../inst/design/contracts.md#contract-strategy-reproducibility)
and [provenance](../../../inst/design/contracts.md#contract-strategy-provenance).
Keep preflight and untrusted inspection free of the proposed compilation.
Never execute user code to warm a strategy before its first causal pulse.
No change to the caller's RNG, strategy schedule, private providers,
supported warnings and refusals, data visibility or trust boundary.

Let observed behavior determine the smallest further cases. Address
ordinary and composed functions and the inner user callback of a
signal wrapper. A compiled wrapper alone tells us nothing about its
callback (`R/signal-strategy.R:100,214-224`). Include an already
JIT-compiled workload to expose redundant setup cost. Keep at most
ten initial cases. For the paths exercised, follow the same sealed
inputs, seed and parameters through execution, two-worker dispatch
and trusted fresh execution from a closed copy. Verify the callable
that reached the worker, not only the one sent. Keep ordinary inspection
inert. Compare exact public economics and decision evidence, readable
source, identity and provider records between forms and against each
form's own fresh execution. Account for fresh IDs and invocation metadata.
Use ledgr's own evidence. Do not equate serialized functions with identity.

Report direct-call CPU separately from setup, preflight, trusted recovery,
worker transfer size and the complete research iteration. Include any
compiler work wherever incurred. Distinguish cold preparation through
fills and equity from a warm iteration over the same verified snapshot,
including construction, execution and those reads. Changed data invalidates
reuse. Alternate fresh processes on matched inputs, report spread and
investigate slower paths under M1. Keep measured calls separate from
the instrumented evidence. For the sourced case use the same direct-call
batch and matched live context as WS90. Report the paired change against
the original observed gap and its uncertainty. Historical times supply
context only. If improvement is smaller than the gap or recovery cannot
be resolved, report partial recovery or uncertainty. Do not rank engines
from this fixture or claim release certification.
Leave the frozen protocol, H1 and release thresholds untouched.

## One decision and handoff

Green supports a proposed correction only if the real script path
recovers bytecode and the lost call cost, the checked behavior agrees,
and no regression or unexplained cost shift remains. Red means a demonstrated
semantic divergence, a confirmed cost regression or the kill condition.
Partial recovery, unresolved noise, a blind control or a missing path is
inconclusive. None authorizes implementation or closes M1. The maintainer
sets the separate acceptance witness and decides any new gate attempt.

Deliver a runner writing evidence CSVs, a scratch rerun and diff checker
that names variable fields and guards `R`, `src`, `tests`, `NAMESPACE`,
`DESCRIPTION`, `man` and `inst/design` including existing edits, and an
inventory of one deliberately gutted path, its detected failure and what
was demoted, deleted and learned. Independently rerun, gut one path and
diff. Keep the reviewer separate from the executor. Limit the review
brief to five verifiable items and the review to one page. Stop for discussion
at 1,500 R lines, a correction over 500 lines or a third review round.
In a one-page closeout name the deciding clause, evidence, limits and
remaining questions. The maintainer retains final disposition.
