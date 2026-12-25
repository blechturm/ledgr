# Spike 1 · Parameter identity and R types

Revision 2, accepted, 2026-12-22 · [Stage D](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-56)
· [Spike protocol](../../../inst/design/spike_protocol.md)

The maintainer accepted the [first review](charter_review.md) framing
and F1–F6, then the [focused review](charter_v2_review.md) framing and
revision 2 with its three clarifications. This supersedes the
[first draft](charter.md) and authorizes research only.

**One question.** Which of two bounded encodings, if either, gives
admitted R parameters repeatable identity bytes while preserving their
execution meaning across a round trip?

**Cheaper prerequisite answered.** Can equal recorded parameters hide
different trades and silently reuse a completed run? [PARAM-1](probe_findings.md)
demonstrated both order and type failures in [committed runs](probe.R).
Ledgr's [current mapping](../../../R/config-canonical-json.R#L169) loses
information before hashing. It supplies the baseline only.

## One seam and fixed inputs · F2 and F3

In a disposable research fork, observe the `value` returned by the
[unchanged admission function](../../../R/strategy-provenance.R#L35)
at [strategy admission](../../../R/backtest.R#L176) in committed
`ledgr_run()` calls only. Observe `params_info$value` there, excluding
feature parameters and later configuration calls. Let the
existing JSON check run first. Feed that original admitted R value to
both encoders outside the production hash and store paths. Never replace
the package's registration, reader or reuse logic in this experiment.

Compare base R serialization with explicit settings and a small typed
binary encoding using existing facilities. No new dependency or general
R object format. Before comparing, fix the base arm at version 2, binary
XDR, no hooks. Compare both encoders' complete raw output without trimming,
header removal or other post-processing in either runtime. Report any
metadata-only differences separately. Neither arm may drop a case,
change admission, sort the strategy's inputs or coerce them into agreement.
An admitted value an arm cannot represent is a failure of that arm.
A package refusal before the seam supplies no comparison.

**Kill condition.** Stop and recharter only if making the comparison
itself requires changing what ledgr admits or delivers to the strategy.
Record the smallest forcing example. A negative result for either or
both candidates does not trigger rechartering.

## Execution and interpretation · F1, F4 and F5

Build and run the smallest fork first. Let observed failures select up to
ten initial cases, including independent constructions of equal inputs
within that budget. Then freeze only needed expectations in git with the
reviewer named in the commit message. No prewritten expected table.

Use fresh Windows R 4.6.0 and 4.6.1 processes. Both loaded the checked
ledgr 0.3.0, DuckDB 2.0.1 and yyjsonr 0.1.22. R 4.6.0 warned that ledgr
was built under 4.6.1. Record actual versions, settings and locale.
Rebuild values independently, repeat within each runtime, and exchange
the experiment's bytes in both directions. A missing runtime comparison
leaves portability inconclusive. This tests parameter bytes on one OS.
The [version limit on strategy source hashes](../../../inst/design/contracts.md#L2750)
still applies. Do not compare whole configuration hashes across R versions
as a proxy for parameter bytes.

Report two observations per candidate under one decision rule.

- **Identity.** Compare bytes before hashing. Preserve distinctions that
  change execution, including the two observed PARAM-1 differences.
  Require the same bytes across processes and runtimes for unchanged
  inputs, and across genuinely different construction routes yielding
  equal admitted R values. Use base `identical()` with its defaults as a
  working equality rule. Record the routes and check equality before
  comparing their encodings. If this rule conflicts with observed
  strategy behaviour, report the ambiguity to the RFC and withhold a
  green verdict. Never silently collapse an execution difference.
- **Restoration.** Decode only bytes produced by this experiment. Compare
  restored and original R values directly, including type, names and
  order. Re-encoding each restored value must reproduce the source bytes.
  Pass explicit, distinct run IDs to prevent reuse through a derived ID.
  Use the same sealed bars with the same deterministic rule,
  seed and settings. Compare actual fills and equity for original and
  restored parameters within each receiving runtime, excluding run-specific
  identifiers. A matching trade alone cannot establish value fidelity.

**Verdict.** Green if at least one candidate meets both requirements
on the exercised domain with both runtime comparisons complete and no
unresolved equality conflict. Red if observed counterexamples independently
rule out both. Otherwise inconclusive. If both qualify, explain which is
simpler to maintain. Report payload size, encoding and decoding time,
allocations and implementation burden separately from package execution.
Keep volatile measurements out of deterministic diffs. No speed ranking
from tiny fixtures or claim about end-to-end performance.

## Evidence and limits · F6

Use ledgr's own run evidence and label experimental identities `proto:`.
Follow [sections 3–9](../../../inst/design/spike_protocol.md#3-runnable-core-before-expected-answers)
for the runner writing derived CSVs, scratch rerun and diff checker with
package and design scope guards, and inventory showing a gutted path
failing, deletions, demotions and lessons. Include the one-page verdict
in the inventory. No hash ledger. Respect the protocol's stop budgets.
An independent reviewer reruns, guts one path and diffs the evidence.

Inventory [precomputation](../../../R/precompute-features.R#L233),
[grid admission](../../../R/param-grid.R#L253), [sweep storage](../../../R/sweep-persistence-schema.R#L153),
[reopen](../../../R/sweep-persistence.R#L568) and [promotion](../../../R/promotion-context.R#L260)
for the later [PARAM-1 repair trace](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#param-1).
Keep them outside the fork. Reopened promotion remains an open question.

No verdict repairs PARAM-1, authorizes deserialization from a shared file
or selects a storage format. This comparison cannot rank normalization
or rejection at admission, redesigned JSON or a single isolated JSON use.
[Spike 2](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order)
addresses persistence. The [representation RFC](../../../inst/design/rfc/README.md#native-representation)
owns equivalence, recovery and dependency decisions. No production changes.
