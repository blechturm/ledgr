# Spike 1 · Parameter identity and R types

Draft, 2026-12-22 · [Stage D](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-56)
· [Spike protocol](../../../inst/design/spike_protocol.md)

**One question.** Which of two bounded encodings, if either, gives
admitted R parameters repeatable identity bytes while preserving their
execution meaning across a round trip?

**Cheaper prerequisite answered.** Can two inputs with identical recorded
parameters change real trades and silently reuse a completed run?
[PARAM-1](probe_findings.md) demonstrated this twice on the installed
package. The [probe](probe.R) is the observed baseline. Current canonical
JSON has already lost the distinction before hashing. It is not a third
candidate in this comparison.

**One seam.** In a disposable research fork, isolate the parameter value
at [admission](../../../R/strategy-provenance.R#L35). Compare only base R
serialization with explicit settings and a small typed binary encoding
using existing facilities. Feed both the same admitted R values from real
ledgr calls. Preserve the value the strategy received, including observable
order and type. Never sort or coerce one side just to obtain equal bytes.
Use fresh run IDs on the same sealed bars to compare fills and equity
for original and restored inputs. A cache hit could mask a changed input.
Compare the bytes before hashing. Use ledgr's own run evidence and label
experimental identities `proto:`. This does not repair run-ID reuse.

**Kill condition.** Stop and recharter if the comparison requires a change
to what ledgr admits or hands to the strategy. Record the smallest forcing
example for the RFC. An encoding that loses information or varies across
the tested environments has supplied evidence against itself.

## Execution and interpretation

Build and run the smallest fork first. Let observed failures select up to
ten initial cases. Only then freeze needed expectations in git with the
reviewer named in the commit message. Keep unsupported shapes visible.
Build the same value independently in fresh processes. Exchange the
encoded output across available R versions or platforms and compare both
the bytes and the restored R values, including order and types. Record
versions, locale and limits on coverage. Only decode bytes made by this
experiment. A successful read alone cannot establish byte stability.

Report encoding and decoding work separately from execution. Use
representative parameter payloads to describe bytes, time, allocations and
implementation burden. Keep volatile timings out of deterministic CSV
diffs. No speed ranking from the tiny trade examples or claim about
end-to-end performance. No new dependency or general R object format.

**Verdict.** Report each alternative against the same rule. A viable
candidate distinguishes observed execution differences, restores the
admitted R values and economics, and produces identical bytes for the same
input across fresh processes and at least one runtime or platform change.
Green if at least one meets that rule, red if counterexamples eliminate
both, otherwise inconclusive. If both qualify, prefer the simpler one to
maintain and explain the trade-off. Limit claims to the tested domain.
The verdict cannot authorize deserialization of untrusted files or decide
the durable format.

## Handoff

Follow [sections 3–9](../../../inst/design/spike_protocol.md#3-runnable-core-before-expected-answers).
Deliver a runner writing derived CSVs, a scratch rerun and diff checker
guarding package and design scope, and an inventory showing a gutted path
failing and what was demoted, deleted and learned. Include the one-page
verdict in the inventory. No hash ledger. Stop and discuss at the protocol
budgets. An independent reviewer reruns, guts one path and diffs evidence.

The [representation RFC](../../../inst/design/rfc/README.md#native-representation)
owns equivalence, admission, recovery and whether one isolated JSON use
earns its keep. [Spike 2](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order)
owns persistence. No schema, engine, dependency, public API or production
change here.
