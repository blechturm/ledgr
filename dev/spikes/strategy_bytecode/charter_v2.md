# Bytecode for admitted strategies, revision 2

Role: record, proposed bounded spike for Cut 52 WS90, LDG-3385.
Status: accepted for execution with B1, 2026-12-23.
Authority: [spike protocol](../../../inst/design/spike_protocol.md) and
[Cut 52 M1](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).
[Original](charter.md) and [independent review](charter_review.md).
The maintainer accepted the review framing and [B1](charter_v2_review.md)
and authorized the spike. No product change, gate attempt or exception.

## Question

Is explicit compilation at the handoff of a verified executable a
viable remedy for the sourced-script bytecode loss under M1, with
unchanged economics, identity, warnings, refusals and trust boundaries?

**Cheaper prerequisite.** Can a compiled copy preserve the private
definition, targets and bytecode through R serialization at a plausible
cost? [The probe](probe_findings.md) and [extension](probe_extension.md)
say yes for two short rules on one pulse. They establish neither worker
receipt nor net performance. Default function equality misses bytecode.
The [WS90 profiles](../../bench/v0_2_3_cut52_helpers/README.md#ws90-independent-review-correction-2)
show why both the load environment and the live callable matter.

## One intervention (F3)

Codex executes in a disposable copy of `22613550`. Give its
installed library a distinct `proto:strategy-bytecode` timing_arm.txt
stamp. Verify loaded paths and builds in fresh parent and worker
processes outside the source tree. No edits to this checkout's package,
registered arms, frozen protocol, thresholds or H1 records.

Compile once at admission with `compiler::cmpfun()` in
`R/strategy-identity.R:85-90`, after preparing identity and evidence,
immediately before sealing `prepared$fn`. Leave the shared builder,
preflight, inspection, trusted recovery, worker validation and loop alone.
[Re-admission discards a compiled recovery copy](charter_v2_review.md).
Keep recovery as a cost and correctness control. Do not compile there.

For a composed strategy compile the complete private function. For a
signal take the checked inner function and quantities from the existing
settings reader, compile only that function and rebuild the normal
wrapper with unchanged quantities (`R/signal-strategy.R:191-224`).
Preserve the schedule, locked environments, composition metadata,
RNG and provider rules. No user-code warmup before a causal pulse.
No changes to compiler options or suppression of user diagnostics.
Record any compiler error, warning or note, including printed output.
Stop that case and retain the evidence. A new diagnostic or refusal
on supported code is a divergence. Do not mask it or silently fall back.

**Kill condition.** Stop and return to the maintainer if the intervention
needs a new identity or evidence rule, persisted bytecode, ambient
bindings, a cache, a second execution path or weaker checks. Route any
design change through [Type 2](../../../inst/design/rfc_cycle.md).

## Smallest comparison and scope (F2, F4)

Start with the probe's top-level sourced script on the same sealed inputs.
Compare untouched WS90 against the disposable fork. Observe the actual
user function before its first live call and later in the fold. Use
direct bytecode inspection, not wrapper state or default equality.
If the control cannot show the interpreted case or the observation
cannot distinguish the forms, stop as inconclusive. Build and run this
one comparison before deriving further cases, expected rows or a checker.
Freeze only evidence the fork can falsify, naming the independent reviewer
in the evidence commit.

Keep the extension small. Cover the short child-environment `plain`
rule that stayed interpreted on base, separately from a larger rule
that base JIT compiled during execution. The former pays entirely new
work. The latter can move work between clocks. Include the signal
callback and a declared helper strategy. Aim for five strategy shapes,
at most ten initial cases. Reuse cases across paths. Observe the actual
script callback before use in both daemons of a two-worker sweep and
in the fresh run after re-admission. Record the recovered function
before re-admission separately, with no bytecode requirement there.
Verify the signal's inner function. Report
transfer size and any recompilation. Serialization alone is insufficient.

Compare exact public results including fills, equity and decision
evidence between WS90 and fork, with the same schedules, inputs, seeds
and parameters. Verify readable source, identity and provider records.
Compare each original with its own trusted fresh execution under a new
ID in a clean recipient session from a closed copy without the script.
Account for invocation metadata. Check inert inspection. Use ledgr's
own evidence under [reproducibility](../../../inst/design/contracts.md#contract-strategy-reproducibility)
and [provenance](../../../inst/design/contracts.md#contract-strategy-provenance).

## Cost attribution (F1, F2)

Keep each comparison pairwise. The first pair isolates the intervention.
For comparable costs only, separately compare the same fork with the
fixed `19c05266` reference on the same host during this exercise.
No three-way comparison, alternative remedy or change to a comparator.
Use the registered scope-equivalent ordinary reference for composed
work. Separate new actions without an equivalent baseline. Cross-version
identity changes are outside the same-version equality comparison.

Alternate matched fresh processes, at least two per side per comparison.
Record settings, work, batch sizes, clock resolution and spread. Separate
trace runs from timing. For direct calls use the same live input and
60,000-call CPU batches as WS90. Declare resolution before measuring
(0.167 microseconds per call for a 10 ms tick). Include repeated same-state
controls. Report direction and uncertainty against contemporary controls.
Do not require reproducing a historical one-microsecond gap.

Measure preflight, construction, trusted recovery, first use and worker
execution including transport separately. Charge compilation where it
runs. Any confirmed regression against the fixed base on a comparable
operation blocks, even when execution gets faster. Report incremental
cost against WS90 too. Investigate slower paths under M1. Use a warm
iteration from an unchanged verified snapshot through construction,
execution and fills and equity reads. No ingestion change or cold-start
claim. If reuse fails, label the warm clock incomplete. No gate retries.
If the intervention reaches preparation, also report cold end to end
from source preparation through the same reads (protocol §10).

## One disposition

Green supports proposing the remedy when live bytecode reaches the
required callbacks, checked behavior agrees and there is no confirmed
regression or unexplained slowdown. Bytecode presence decides the
mechanism only. Unresolved sub-tick timing cannot establish equal speed.
Red means a demonstrated failure of the intervention, semantic divergence,
confirmed regression or kill condition. Missing observations or unresolved
adverse evidence are inconclusive. The maintainer retains the separate
acceptance witness, new gate decision and M1 disposition.

Deliver a runner producing evidence CSVs, a scratch rerun and diff checker
naming variable fields and protecting existing edits in `R`, `src`,
`tests`, `NAMESPACE`, `DESCRIPTION`, `man` and `inst/design`, and an
inventory of one deliberately gutted path, its failure and what was
demoted, deleted and learned. A fresh independent Claude CLI reviewer
will rerun, gut one path and diff. Keep roles fixed. At most five
review items and one page each for review and closeout. Cite the deciding
clause, evidence, limits and remaining questions. Stop for discussion at
1,500 R lines, a correction over 500 lines or a third review round.
