<!-- Proposed destination: inst/design/rfc/rfc_core_boundary_v0_3_0_maintainer_decisions.md. Reason: rfc_cycle.md names operative maintainer acceptances rfc_<topic>_<window>_maintainer_decisions.md in rfc/, and decisions.md already cites such files by section (documentation roles M1-M7, inspection D2-D3). Links below are written from that destination. -->

# Core boundary · Maintainer decision (C10)

2026-12-28 · the maintainer accepted the revised C10 decision, items 1–11,
with the independent challenge dispositions
([acceptance, Section 2](../../../dev/audit/ws11b/maintainer_acceptance.md#2-accepted-c10-decision)).

**Status:** accepted by the maintainer on 2026-12-28. Operative for the
scope below.

**Authority:** This record binds the items and boundaries below.
[contracts.md](../contracts.md) still binds shipped behaviour, and this
decision changes none of it. The reasoning, evidence and rejected
alternatives are in the maintainer manual article
[core_boundary](../manual/core_boundary.md), which does not bind. This
record replaces the core-boundary ADR named in the roadmap and macro plan.
No ADR is written and no ADR process is revived.

**Inputs:** the WS11b [C10 proposal](../../../dev/audit/ws11b/c10_decision_proposal.md)
as revised at `84b542ec` after the independent Type 2
[challenge](../../../dev/audit/ws11b/challenge_review.md) and its
[disposition](../../../dev/audit/ws11b/challenge_disposition.md). Item 9
follows the maintainer's clarification in the acceptance.

## Decision

<a id="item-1"></a>
**1 · Core responsibilities.** Keep these in ledgr core:
- canonical inputs and fact families, sealing and verified reopen;
- point-in-time eligibility and causal history;
- the single execution fold, accounting and reconstruction;
- run, sweep and walk-forward evidence and their readers;
- evidence-bearing validation diagnostics, return panels, business
  objectives and selection (review, candidate, promotion);
- the first-screen prints, the summaries and the one convenience plot;
- certified optional indicator integrations (TTR now, talib as proposed),
  with optional dependencies;
- the research utilities that teach or enforce core semantics (synthetic
  PIT inputs, signal and sizing helpers).

<a id="item-2"></a>
**2 · Supported public extension points.**
- Documented fact frames and `ledgr_facts_*()` into the snapshot
  constructors.
- `function(ctx, params)` strategies with declared state, features and
  named helpers.
- `ledgr_indicator()` definitions with declared history, fields, warm-up
  and series callbacks, plus `ledgr_adapter_r()` and `ledgr_adapter_csv()`.
- Public cost and risk constructors and their composition.
- Grids and sweeps.
- `ledgr_return_panel()` over qualified external returns.
- Walk-forward constructors and rules.
- The documented result tables, summaries, explanations, preparation and
  promotion readers, keyed by stable IDs.

Nothing else is an extension point. That includes private functions, the
store layout, internal registries and print text.

<a id="item-3"></a>
**3 · Private incubation.** Vendor adapters (Sharadar) and ML framework
adapters (`ledgr.ml`, from v0.3.4) incubate privately in `ledgr-research`
against the public extension points. Public crypto integration stays the
separate `ledgr.crypto2` project.

<a id="item-4"></a>
**4 · One-way dependency.** Companions depend on ledgr and use only
exported functions and documented values. Core's installation, behaviour
and qualification never depend on a companion. A companion may own
integration checks against an installed ledgr. If a companion uses an
internal, assess that use as evidence about the public seam, through the
RFC route where it affects public semantics. It does not by itself
require a new export.

<a id="item-5"></a>
**5 · Compatibility and versioning.** Each companion states the ledgr
versions or range it has tested, not only a minimum. Core keeps its
pre-CRAN no-compatibility policy. NEWS names every removed or renamed
public function, argument, class and condition, and every documented
result-shape break, with the replacement or migration direction where
there is one. The standing rule lives in the release-notes guidance of
[release_ci_playbook.md](../release_ci_playbook.md#github-release-entry)
(P4, delivered by WS12). It adds no automated compatibility gate, no
mandatory deprecation period and no compatibility guarantee.

<a id="item-6"></a>
**6 · Graduation criteria.** These criteria apply before a companion is
published:
- it has a named maintainer;
- independent demand, any relevant dependency or ownership cost,
  documentation and long-term maintenance are weighed against keeping a
  worked example;
- its supported ledgr versions are stated;
- its minimum installation and a tested example are reachable from both
  documentation sites.

A package that only repackages a public recipe stays an example.

<a id="item-7"></a>
**7 · Minimum independent installation and testing.** A companion
installs with ledgr as a dependency. It runs its tests against an
installed ledgr, never a development load of core. It has one worked
public example that exercises its actual seam: seal, run and reopen for
an ingest adapter, or verified ledgr outputs for a reporting companion.

<a id="item-8"></a>
**8 · Discoverability.** A companion's supported ledgr versions, minimum
installation and tested example are reachable from both documentation
sites. The site navigation layout stays with its publication owner.

<a id="item-9"></a>
**9 · Indicator placement.**
- Keep the verified TTR integration and the proposed talib integration
  in core. Each dependency stays optional.
- Custom `ledgr_indicator()` definitions already take part in supported
  parameter binding and in the shared segment dispatch. They bind
  parameters through their own `params` record and through
  `function(params)` feature factories. Like certified definitions, they
  are calculated on the shared segments and windows, with the same
  readiness and carry rules.
- Certified provider integration also owns certification and provider
  attestation, which a public definition cannot claim. Two conveniences
  come from the package-owned adapter list, not from the shared path. The
  first is the adapter's own segment calculation, which shares one raw
  provider call across compatible outputs. The second is `ledgr_param()`
  placeholders, which only package constructors accept.
- Public custom definitions remain the route for external and
  independent calculations.
- Extracting a certified integration from core requires, first, a public
  certification and attestation seam that keeps those guarantees.
- Catalogue-only edits keep invalidating prepared payloads through the
  shared engine binding. Any narrowing is v0.3.1 indicator work.

<a id="item-10"></a>
**10 · Validation stays in core.** Keep evidence-bearing validation in
core. A numerical kernel may be delegated inside core, for example to
`pbo`. Delegation does not move the evidence binding: verified panel
identity, members and splits stay in core. The typed, hashed hand-off
into business objectives is DSR and MinTRL. PBO is not an input to the
threshold criterion. A compact promotion audit records neither the
ranking expression nor the objective hash. This decision does not change
that.

<a id="item-11"></a>
**11 · Vendor-shaped fields.** The closed `source_metadata` vocabulary
came from the Sharadar lineage. Before widening it, test it against a
second provider.

<a id="retained"></a>
## Additional retained decisions

- **A1.** Companion-owned integration checks against an installed ledgr
  are permitted.
- **A2.** Core installation, execution and qualification remain
  independent of companions.
- **A3.** A missing public extension capability is evidence to assess. It
  does not automatically require another export.
- **A4.** Companions state the ledgr versions or range they have
  actually tested.
- **A5.** Graduation remains a case-by-case decision that considers
  demand, ownership, maintenance, documentation and dependency costs.
- **A6.** Evidence-bearing validation remains in core.
- **A7.** Preserve the distinction between PBO and the typed DSR/MinTRL
  business-objective hand-off.
- **A8.** Preserve private incubation and the existing roadmap schedules.
- **A9.** Test the vendor-shaped metadata vocabulary against another
  provider before widening it.

<a id="boundaries"></a>
## Boundaries

- C10 acceptance moves no production code and authorizes no package
  extraction or publication.
- It adds no release gate, test or check.
- C10 precedes export tiering (C9). C9 and the pre-CRAN retirements
  remain separate decisions.
- Existing modular constraints stay in their operative roadmap, synthesis
  and contract sections.
