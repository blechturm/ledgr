# Reuse spike · Can R's serializer and typed DuckDB rows carry one candidate record?

2026-12-22 · Draft by the independent charter author, from a brief Codex
drafted for the maintainer. Provisional until the maintainer accepts that
framing. Research only under the [spike protocol](../../../inst/design/spike_protocol.md).
It binds nothing and feeds the [representation RFC](../../../inst/design/rfc/README.md#parameter-decisions).

**One question.** For one normalized candidate parameter record, do a
SHA-256 fingerprint from `digest` over R's version 2 XDR serialization
with the header skipped, and a typed DuckDB relation, together preserve
its identity, its value and its ledgr trades after the file is copied to
the other R patch, with no ledgr-owned byte writer?

**Cheaper prerequisite answered.** Is there an economic reference that
avoids today's lossy saved-candidate reader? [The probe](probe_findings.md)
ran direct `ledgr_run()` with the picked parameters, feature parameters
and execution seed under a fresh ID. It matched `ledgr_promote()` on full
fills and equity. The [library probes](../parameter_identity/prior_art.md)
ran each leg alone. [Header skipping](../parameter_identity/probe_reuse.R)
gave equal digests on both patches. [Typed columns](../native_persistence/probe_reuse.R)
restored a column list in both transfer directions. No record from a live
sweep has gone through both legs and back into execution.

## One seam

Take the strategy and feature parameter lists that `ledgr_candidate()`
returns from a live sweep, as in [probe.R](probe.R#L8-L12). Normalize once
in the harness and give that single record to three consumers.

- **Execution.** Public `ledgr_run()` with the recorded execution seed
  and an explicit distinct ID.
- **Fingerprint.** `digest::digest(x, algo = "sha256", serializeVersion = 2L, skip = "auto")`,
  with no other route to identity bytes. Label the result `proto:` once.
- **Storage.** One typed relation in a disposable DuckDB file without
  ledgr tables, with the fingerprint as text beside the record.

Close and copy the file. A fresh process under the other R opens the copy
read-only, selects by key, rebuilds the value from rows alone, recomputes
the fingerprint and runs it. Each runtime seals its own five bars. Opening
a sealed ledgr store under the other patch is unprobed and out of scope.

**Normalization.** Start with decision 1's top-level key order, using
bytewise collation as the fork's choice, and the two rules the identity
probe needed: a fixed factor attribute order and UTF-8 text. Preserve
order, names, type, container and zero sign inside each value. Add a rule
only when a failing observation forces it, and record that observation.
Refuse values outside [decision 3](../../../inst/design/rfc/rfc_native_representation_v0_2_3_maintainer_decisions.md)
with a field path. Decision 5 name stripping is not exercised. If the
live candidate and its normalized form trade differently, report the
effect decision 1 discloses and do not score it.

**Reuse.** Extend the [Spike 2 projection](../native_persistence/projection.R)
and the storage probe's names-presence flag. Use the [Spike 1 observation](../parameter_identity/observe.R)
to confirm that the admitted strategy value equals the normalized record.
Deserialize nothing read from the file and store no R object. No sliced
bytes, new dependency, compiled code, production change or write to a
package table. Leave registration, reuse, reading and promotion alone.
All execution goes through public entry points.

**Kill condition.** Stop and recharter if one normalized record cannot be
the single input to all three consumers through public arguments because
the package alters or refuses it before the strategy and only a change to
admission or delivery would align them. Record the smallest forcing
example. A lost value, a changed fingerprint or a changed trade is a
finding for the verdict.

## Current admission limits

Decision 3 is wider than the package admits today. Typed double NA
refused with `ledgr_invalid_strategy_params`. Integer NA, empty character,
NULL, an empty list and Date ran. [Stage 4](../parameter_identity/probe_stage4_findings.md)
ran factor, UTC POSIXct and a nested list on direct and named routes,
while frame columns refused both classes. [Spike 3](../canonical_bytes/README.md)
saw Latin-1 text refused. A value still refused after normalization gets
fingerprint and storage evidence only, labelled value-only. Never bypass
or coerce it. A trade counts only where the rule reads the tested field,
as [this one](../parameter_identity/probe_choices.R#L4-L12) does.
Otherwise the row is value-only.

## Running it

Take one probe candidate through the whole loop in both directions
before fixing any expectation. Let its failures choose at most ten
initial cases, aimed at where the three consumers can disagree. The
probe's candidates are starting material. They are not an expected table.
Include equal records built by different routes and an independent
rebuild of each original in the receiver. Record the R, package and
library versions loaded, locale and build warnings. No timing.

## Decision rule

Judge the exercised records inside decision 3 in both transfer directions
and one same-patch repeat.

- **Green.** Every restored value is `identical(num.eq = FALSE, single.NA = FALSE)`
  to its normalized original. The fingerprint recomputed from restored
  rows equals the stored one and the independent rebuild's. Unequal
  normalized records never share a fingerprint. Equal ones from different
  routes always do. Every admitted record with a field-reading rule
  reproduces full fills and equity in the receiving runtime.
- **Red.** One reproducible counterexample that no stated field-level
  normalization removes without changing what a strategy can observe.
  Name the failing leg. A storage loss does not condemn the fingerprint,
  nor the reverse.
- **Inconclusive.** A direction or comparison is missing, or an equality
  dispute is unresolved. Name the smallest missing observation.

Green lets seed v2 propose this pair first, with the [Spike 1 writer](../parameter_identity/encoding.R)
kept as the alternative. Red returns the failing leg and its
counterexample to the RFC. Either way, report the ledgr-owned normalizer
and projection lines beside that writer, as burden without ranking.

## Evidence and limits

Follow protocol sections 3–9. Deliver a runner writing evidence CSVs from
both runtimes, a scratch rerun and diff checker guarding package scope,
and a one-page inventory with one gutted path failing, demotions,
deletions and lessons. Freeze expectations in git naming the independent
reviewer. Size budgets are stop signals.

The result covers two installed Windows R patches, 4.6.0 and 4.6.1, on
one machine and locale in UTC. It makes no claim about other platforms,
locales, or future serialization or `digest` behaviour. It makes no claim
about config, run or session identity, seed derivation, duplicate
candidates, walk-forward, precomputation, custom indicators, reopened
promotion, hostile files or any package schema. [PARAM-1](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#param-1)
stays open and no verdict here clears it.
