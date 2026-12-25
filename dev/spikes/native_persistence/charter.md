# Spike 2 · Native persistence of saved candidate parameters

2026-12-22 · [Stage D](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order)
· [Spike protocol](../../../inst/design/spike_protocol.md)

**One question.** Can typed DuckDB rows preserve the strategy parameters
of a selected saved candidate and its economic result on a closed copy,
without reading every candidate or decoding an opaque object?

**Cheaper prerequisite answered.** Does saving change an actual supported
selection? [The probe](probe_findings.md) found two opposite trade
changes after reopening and a third input change invisible to economics.
The live candidate is the reference. The stored JSON has lost information.

**One seam.** Vary only the representation of [candidate strategy
parameters](../../../R/sweep-persistence-schema.R#L153). Compare the
package's JSON writer and nested reader with one bounded, queryable
typed relation preserving names, type and order. Feed both from the same
real sweep. Use matching selection keys. Isolate the two representations
in disposable DuckDB files, close, copy, reopen read-only and select by
sweep and candidate ID. No production table changes or proposed sidecar.
Use a fresh reader process. Do not recover values from live inputs or
a second copy of the grid. Check equality directly and use ordinary
committed runs with the selected inputs, recorded seeds and distinct
explicit IDs on the same verified snapshot to compare full fills and
equity. These are execution controls. The probe owns actual promotion.

**Kill condition.** Stop and recharter if the two representations cannot
be compared on the same live values and selection keys without changing
execution or admission. A loss of fidelity in either arm is a finding.

Build and exercise one path before fixing expectations. Use at most ten
initial cases. Report matched preparation, write, closed size, repeated
point and full parameter reads separately. Count rows returned and values
materialized. Do not infer physical IO from result counts. Keep timing
out of deterministic diffs. These are isolated storage observations,
with no release performance gate or ranking from tiny fixtures.

**Verdict.** Green if the typed projection restores the selected inputs
and economics exactly over the exercised domain on the copy, independently
of physical row order and without materializing other candidates in R.
Red on a counterexample, otherwise inconclusive if evidence is incomplete.
Report unsupported shapes. Full sweep restoration, safety on hostile
files, production promotion, run identity, diagnostic bytes, completion
and sealed facts remain with the [RFC](../../../inst/design/rfc/README.md#native-representation).

Deliver a CSV runner, a scratch rerun and diff checker guarding package
scope and a one-page inventory demonstrating one gutted path, demotions,
deletions and limits. Follow protocol sections 3–9 including the local
evidence freeze naming the independent reviewer. No new dependencies,
production changes or second execution engine.
