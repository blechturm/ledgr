# Which R functions ran this experiment? Maintainer decisions

Role: record, WS11 helper bundles RFC stage 6, v0.3.0 in the retained v0.2.3 packet.
Status: accepted 2026-12-21.
Authority: maintainer product decisions for synthesis. No implementation authorized.

The maintainer accepted one readable block and the [composition spike
review](../../../dev/spikes/strategy_helpers/composition/review.md) framing,
endorsed the capture and random draw recommendations in discussion, then
accepted the three remaining recommendations on packages, saved sweeps and
publication. These decisions govern where they differ from [seed v2](rfc_strategy_helper_bundles_v0_2_3_seed_v2.md).
The [second response](rfc_strategy_helper_bundles_v0_2_3_response_v2.md)
challenged a summary. Its recommendations beyond these choices remain input.
The [contracts](../contracts.md) still describe the package as built.

## D1. Reuse explicitly declared functions

Use a named list of ordinary R helpers. A researcher may source a trusted
script locally and reuse the list across strategies. Freeze the reachable
definitions and their meanings at experiment construction. A list alone
retains live lexical references. Preflight should explain missing, stale
and conflicting bindings before a run. Re-sourcing must leave a constructed
experiment unchanged.

Compose into one readable strategy function. Preserve each helper's lexical
meaning, including under a same-named caller local. Flat insertion changed
the trades in the [spike](../../../dev/spikes/strategy_helpers/composition/README.md).
Use existing execution and trusted recovery. No second resolver, separate
helper store, automatic script execution or ambient workspace capture.
The spike established feasibility for one pair. Synthesis must bound the
supported surface and remaining verification.

## D2. Refuse implicit user data consistently

This replaces seed v2 Section 4's ordinary Tier 2 data exception. Refuse
implicit user-data captures in both ordinary functional strategies and
declared helpers, including apparently harmless external scalars. A size or
type limit cannot tell a fixed setting from a full-sample estimate. Freezing
an arbitrary table would preserve a potential leak and disclose hidden data.

Use `params` for settings, causal snapshot inputs for time-dependent research
data, and explicit helpers or packages for logic. Keep literals, local
calculations, supported package dependencies, declared strategy state and
ledgr-managed wrapper settings. Wrappers must not conceal a user's implicit
data dependencies. Explain the offending reference and a usable remedy.
Explicit arguments improve transparency but cannot prove when user-supplied
values became known. Preserve ledgr's no-lookahead boundary.

Refuse ambiguous bindings actually used, including masks from attached
packages. Preserve valid local meanings and qualified calls. Keep
[MASK-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-mask-1) and
[SOURCE-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-source-1)
independent of bundle support. The [capture promotion case](../../../dev/spikes/strategy_helpers/response_evidence/promotion.csv)
now calls for refusal at admission. Still establish correct promotion
auditing for different *valid* experiments.

## D3. Separate evidence identity from random draws

This replaces seed v2 Section 6's source-based walk-forward draws. Keep
effective code, reachable helpers, providers and applicable dependency
versions in execution identity. Carry that identity through selection,
promotion and walk-forward verification. Changing what ran must remain
visible even where two candidates receive the same random inputs.

Use a new versioned walk-forward candidate-seed rule based on the master
seed, fold number, train or test role and candidate parameter coordinates.
Keep candidate-specific draws. Exclude implementation details including
strategy or generated text, package versions, metric configuration, cost
model and risk policy. Do not feed the full evidence key back into the seed.
Keep single-run, ordinary sweep and pulse-seed rules, unseeded behavior and
promotion's reuse of the recorded execution seed. The new walk-forward rule
can intentionally change previously seeded results. Version it explicitly
with its affected records and checks. No compatibility path.

In a local discussion probe on Cut 51 with master seed 42, moving a seeded
draw into a local function left the ordinary sweep seed at 677725037.
The walk-forward test seed changed from 1957874668 to 1339016302 and final
equity from 1,002 to 1,005. This illustrative run was separate from the
composition spike. See `R/sweep.R:1287-1293`, `R/walk-forward-identity.R:33-62,128-158`
and `R/fold-loop.R:87-90`. Equal seeds do not ensure equal draw consumption,
aligned pulse positions across different windows or independent replications.

## D4. Require exact direct research package versions

For ordinary and composed strategies, require the recorded direct external
package versions for trusted recovery and execution, including fresh workers,
nonterminal retries and completed-ID execution requests. Check loaded
namespaces. A mismatch or absence must refuse before changing run evidence.
Direct researchers to historical reads when they only want results.
Teach optional personal packages, preserving their source and bumping
versions. A [private edit](../../../dev/spikes/strategy_helpers/evidence/retry.csv)
changed the economics on retry. Exact labels cannot detect a same-version
rebuild or certify the transitive environment. Disclose that limit. No
general package fingerprinting or blanket development-package ban this cycle.

## D5. Include source with saved sweeps

Save readable strategy source and direct requirements once per saved sweep.
A researcher can inspect a sweep-only file without promoting a candidate
or remembering to commit a representative run. Keep candidate rows compact.
Disclose that source and literals travel with the file. Text-only inspection
must neither parse nor execute source or require research packages. Explicit
trust and verification precede reconstruction. No claim of environment archival.

## D6. Separate finishing publication from execution

| Operation | Direct research packages |
| --- | --- |
| Execute, request execution again or restart without terminal proof | Required and exact |
| Finish interrupted publication from verified committed terminal evidence | Unnecessary |
| Reopen historical results, explain or inspect stored text | Unnecessary |
| Reconstruct executable code through explicit trust | Required and exact |

Finishing publication must be idempotent and preserve the stored identity.
Require applicable source, config, calendar and completion checks. Never
execute strategy code, mix attempts, bypass a conflicting request or make
a read mutate the store. A nonterminal restart requires full admission
before replacement. See `inst/design/contracts.md:2097-2102,2119-2130`.
Synthesis must distinguish the operations without presupposing a new API.

## Boundaries

[Shared draws](../horizon.md#h122), [repeated-seed studies](../horizon.md#h123)
and [same-version package detection](../horizon.md#h124) are exploratory.
No cut numbers or workstream sequence have been accepted. Stage 7 weighs
the remaining design questions. Stage 8 verification and maintainer
acceptance precede consolidation.
