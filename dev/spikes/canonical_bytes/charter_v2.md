# Spike 3 · Does typed JSON earn a place in experiment identity?

Revision 2, accepted, 2026-12-22 · [Stage D](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order)
· [Spike protocol](../../../inst/design/spike_protocol.md)

The maintainer accepted the [first review](charter_review.md) framing
and the recommendations on F1–F6. This revises the [first draft](charter.md).
The [focused review](charter_v2_review.md) framing and revision 2 were
accepted with the five clarifications below. Research only.

**One question · F1.** On the same typed inputs, does a private, write-only
JSON encoder show a concrete advantage over tagged native bytes that
could justify keeping `yyjsonr` solely for identity?

**Cheaper prerequisite answered.** Does ledgr still have the distinction
before encoding? [Two actual runs](probe_findings.md) retained opposite
list orders and bought one and two shares. Their projected inputs differed
only in `strategy_params`, yet the current canonical bytes and config hashes
agreed. [Spike 1](../parameter_identity/README.md) established limited native
feasibility. [Spike 2](../native_persistence/README.md) covered persistence.
Neither answers this comparison.

## One seam and one stop rule · F1, F6

Take the same native slice of [config_hash_payload()](../../../R/config-hash.R#L5-L63)
from ordinary committed runs on the same sealed facts. Give each run a
distinct explicit ID. Fix strategy, settings and seed within each pair
except for the tested input. Retain admitted strategy and feature values
in context with universe, opening cash and execution settings. Name the
fields. Exclude embedded JSON and derived copies, including hashes, of
the tested values. Omit runtime-sensitive fields such as the strategy
source hash. Check the slice against the live values and confirm
that other fields do not distinguish a pair. Feed both writers that slice.

**Kill condition.** Stop and recharter if the common projection itself
masks a live difference or introduces a difference between equivalent
inputs that cannot be isolated without changing admission or execution.
A writer's failure on a shared input counts against that writer.

Label the slice `proto:` once. It omits native [cost and risk plans](../../../R/backtest-config.R#L236-L243),
available here as JSON plus hashes. The inventory must state that this
cannot establish reconstruction from stored rows or parity for complete
config, run, snapshot, seed or session identity. Production stays untouched.

## Independent comparison · F2, F5

Use fixed positions for ledgr-owned fields. Preserve user type, container,
names, position and value. Compare live inputs with base
`identical(x, y, num.eq = FALSE, single.NA = FALSE)` before either writer,
including across repeats. Restrict the comparison to plain admitted data.
Treat equal Unicode text in different declared encodings as equal under
R's text comparison and use UTF-8 bytes. Expose disputed classifications
to the RFC. Do not normalize away an observed execution difference.
Every inequality under the comparator is an established distinction,
even with equal trades. Only claim economic sensitivity from fills or
equity. Compare process inputs via trusted temporary RDS files containing
original values. Never count transport bytes as identity evidence.

- **Typed JSON.** Include explicit shape and type. Use ordered sequences
  for user entries, fixed `yyjsonr` settings and UTF-8 output. No sorting
  user keys, passing through today's encoder or wrapping native bytes.
  Write finite doubles as JSON numbers first. Record a string workaround
  as a demotion and charge its cost.
- **Native bytes.** Use R primitives for explicit tags, lengths, fixed
  byte order and UTF-8 strings. Reuse the [Spike 1 writer](../parameter_identity/encoding.R)
  where useful.

Neither arm may use whole-object R serialization for identity, new compiled
code, a new dependency, decoder, persistence change or general-purpose codec.

Compare raw bytes within each writer before applying the same
`digest::digest(raw_bytes, algo = "sha256", serialize = FALSE)`.
Cross-format byte equality has no meaning here.

Run the smallest pair before fixing cases or writing expectations.
Use at most ten initial cases in total. Keep PARAM-1 order and container
controls to catch lost distinctions. Include equal inputs built by
different routes. Pass a live grid row directly to `ledgr_run()` for
the grid route, avoiding save and reopen. Let the first
run guide the remaining probes toward differences between writers, such
as adjacent doubles requiring 17 digits, signed zero, admitted typed
missing values, non-ASCII and escaped text, or empty and duplicate names.
An admission refusal is a boundary observation. Never bypass it or score
it as a writer failure. Report untested risks.

Repeat in fresh Windows R 4.6.0 and 4.6.1 processes. Record actual locale,
builds and formatter settings. Where another compatible `yyjsonr` is
already available, hold R and inputs fixed and compare JSON bytes across
versions. Report absent version or locale variation as missing evidence.
The [existing formatting rule](../../../inst/design/contracts.md#contract-json-durable-bytes)
and [dependency floor](../../../DESCRIPTION#L29) give no assurance about
future bytes. R patch repeats cannot supply that evidence.

## Practical value · F3, F4

Trace direct and indirect dependency uses by purpose. Separate uses due
to disappear with native storage from remaining validation, identity or
other needs. Identify any independent reason `yyjsonr` would still be
required, and the rules, version checks and maintenance each writer adds.
Keeping the library would still change today's sorting and hashing rules.

Measure matched warm encode and encode-plus-hash costs, allocations and
output size. Charge writer-specific preparation to each arm and show shared
projection work separately. Alternate arms, report repeat spread, and
identify existing compiled library work versus R work. Time outside CSV
diffs. Include a realistic universe from an existing research workload and
state its size. Count actual relevant calls in one run and a bounded sweep,
separating full config from parameter-only work, repeated calls and cache
hits. Match costs to payloads. If observed counts times per-call cost
are negligible against measured workflow time, show that evidence and
stop the scaling work. Otherwise for 1,000 candidates report observed work
or a labelled estimate from measured counts at different sweep sizes.
Do not assume one config hash per candidate. Report unknown if the model
does not hold. No end-to-end speed claim or ranking from tiny fixtures.

## One comparative verdict · F1

For each writer report whether it reproduced equal inputs byte for byte
across required repeats and separated every established distinction.
A counterexample disqualifies that writer on this domain. Missing required
comparisons or a consequential unresolved equality dispute leave the
affected result open. Optional formatter variation limits portability claims.

- **Green · JSON advantage shown.** JSON qualifies and either native has
  a demonstrated fidelity failure or both qualify and JSON demonstrably
  removes maintenance work or saves meaningful workload cost beyond
  observed variation. Name the workflow and weigh the dependency burden.
- **Red · No JSON advantage shown.** JSON fails, or both qualify and
  complete evidence shows no such benefit. If both fail, neither qualifies.
- **Inconclusive.** Missing evidence could change the comparison, including
  an unresolved material trade-off. Identify the smallest missing observation.

The [RFC](../../../inst/design/rfc/README.md#parameter-decisions) owns final
admission, equivalence and dependency decisions. PARAM-1 remains open.
Follow protocol sections 3–9 including the local evidence freeze naming
the independent reviewer, CSV runner, scratch diff and package scope check,
and one-page inventory with a gutted path, demotions, deletions and limits.
