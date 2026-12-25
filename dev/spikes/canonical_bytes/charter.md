# Spike 3 · Canonical typed JSON versus native bytes

Draft for independent review, 2026-12-22 · [Stage D](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order)
· [Spike protocol](../../../inst/design/spike_protocol.md)

**One question.** For the same typed experiment inputs, which write-only
encoder, if either, produces repeatable identity bytes while preserving
the differences that matter to execution, and at what cost?

**Cheaper prerequisite answered.** Can the package supply the relevant
distinctions before today's encoding? [The probe](probe_findings.md)
found two distinct live projections that produced identical canonical
text and configuration hashes despite different trades. The loss preceded
hashing. [Spike 1](../parameter_identity/README.md) examined restoration
and [Spike 2](../native_persistence/README.md) examined storage. Neither
settled whether retaining `yyjsonr` for identity alone earns its cost.

## One seam

Observe [config_hash_payload()](../../../R/config-hash.R#L5-L63) from
ordinary committed runs with unique explicit IDs on the same sealed data.
Take one shared native projection for both arms. Include the admitted
strategy and feature values in context, with representative configuration
fields such as universe, execution settings and opening cash. Start small.
Name the included fields and exclusions. Exclude embedded JSON and derived
copies of the tested inputs, including their existing hashes. Keep unchanged
context fixed within a pair. Verify the input values against what ran.
This is a `proto:` identity slice. It cannot certify full config, run,
snapshot, seed or session identity.

Use one explicit working rule for both arms. Give ledgr-owned record
fields fixed positions. Preserve user-observable type, container, element
order, names and values. Do not sort user lists as records. Make any
normalization or rejection visible before encoding and common to both.
Use the same semantic inputs, allowing each writer its natural construction
cost. Neither writer receives the other's output.

- **Typed JSON.** Use explicit type and shape information, ordered sequences
  where order matters, fixed `yyjsonr` settings and UTF-8 bytes. Do not
  reuse the lossy ordering rule or wrap the other arm's bytes in text.
- **Native bytes.** Use R primitives with explicit tags, unambiguous lengths,
  fixed byte order and UTF-8 text. Reuse the [Spike 1 writer](../parameter_identity/encoding.R)
  where useful. No whole-object R serialization or decoder.

Compare bytes directly within each arm before applying the same
`digest::digest(raw_bytes, algo = "sha256", serialize = FALSE)`.
The two formats need not match each other. No production hook, replacement
hash, persistence format, compiled work, new dependency or general R codec.

**Kill condition.** Stop and recharter if the two writers cannot operate
on the same independently observed inputs and equivalence rule without
changing admission or execution. A failure to represent a shared input
in one arm is evidence against that arm.

## Execution and decision

Exercise the smallest runnable pair before choosing cases or expectations.
Use at most ten initial cases. Let observed failures guide them. Include
independently constructed equal inputs and distinctions observed in PARAM-1.
Check the input relation independently of both writers. Use actual fills
and equity where economic sensitivity is claimed. Matching trades alone
cannot establish equality. Report unresolved cases such as signed zero
explicitly. Do not expand the supported domain by implication.

Repeat in fresh processes on Windows R 4.6.0 and 4.6.1 as in Spike 1.
Compare input values before attributing cross-process differences to an
encoder. Record actual builds, locale and library versions. An unavailable
comparison remains missing evidence. Do not infer platform independence.

**Verdict.** Green if at least one writer produces identical bytes for
equal inputs across all required repeats and separates every established
distinction on the exercised domain. Red if counterexamples independently
rule out both. Otherwise inconclusive, including an unresolved input
equivalence that could change the verdict. Report each arm's evidence.
Green establishes feasibility only.

Report warm encoding and encoding plus hashing time, allocations and
output size on matched inputs, including writer-specific preparation.
Account separately for shared projection work. Keep timing outside the
CSV diff. Describe code and maintenance burden, version-sensitive behaviour
and the marginal dependency cost. No end-to-end speed claim or ranking
from tiny fixtures. Explain any concrete advantage of retaining JSON
and what remains uncertain if neither has a clear advantage.

Follow protocol sections 3–9, including the local evidence freeze naming
the independent reviewer. Deliver a CSV runner, a scratch diff checker
guarding package scope and a one-page inventory showing a gutted path,
demotions, deletions and limits. The [RFC](../../../inst/design/rfc/README.md#parameter-decisions)
owns admission, equality, selection and contract changes. PARAM-1 stays open.
