# Proposed C10 decision: ledgr core and companion boundary

**Status:** proposal for maintainer acceptance; not binding. Drafted by
Claude (WS11b orchestrator) from the WS11b evidence. Type 2 material, open to
challenge ([challenge brief](challenge_brief.md)).

**Inputs** (roadmap `#companion-boundary`): export census
([inventory/census.md](inventory/census.md)), coupling and size map
([boundary/coupling.md](boundary/coupling.md)), private adapter seam audit
([surfaces/README.md](surfaces/README.md), E3), public extension inventory
([inventory/extension_points.md](inventory/extension_points.md)), and the
mandatory indicator case study ([boundary/README.md](boundary/README.md#e6--indicator-case-study)).

## Forces

- Researchers need one place where sealing, point-in-time eligibility,
  execution, accounting, reconstruction and evidence-bearing selection hold
  together; splitting them would duplicate conformance work and weaken the
  evidence chain (the [validation and diagnostics row](boundary/coupling.md#source-verified-boundaries)
  needs candidate order, completion, retention, panel hash and promotion checks).
- Vendor, framework and presentation work changes on its own schedule and
  carries licences, credentials and dependencies that core must not carry.
- ledgr is pre-CRAN with no backward compatibility: public breaking changes
  already broke both private adapters ([E3](surfaces/README.md)), without a
  NEWS line naming the removed argument.
- A single maintainer pays for every package boundary in releases, CI,
  documentation and version coordination.

## Decision

1. **Core responsibilities.** Keep in ledgr core: canonical inputs and fact
   families, sealing and verified reopen; point-in-time eligibility and
   causal history; the single execution fold, accounting and reconstruction;
   run, sweep and walk-forward evidence and their readers; evidence-bearing
   validation diagnostics, return panels, business objectives and selection
   (review, candidate, promotion); the first-screen prints, summaries and
   the one convenience plot; certified optional indicator integrations (TTR
   now, talib as proposed) with optional dependencies; the research
   utilities that teach or enforce core semantics (synthetic PIT inputs,
   signal and sizing helpers).
2. **Supported public extension points** (the [E4 inventory](inventory/extension_points.md)):
   documented fact frames and `ledgr_facts_*()` into the snapshot
   constructors; `function(ctx, params)` strategies with declared state,
   features and named helpers; `ledgr_indicator()` definitions with declared
   history, fields, warm-up and series callbacks, plus `ledgr_adapter_r()` /
   `ledgr_adapter_csv()`; public cost and risk constructors and composition;
   grids and sweeps; `ledgr_return_panel()` over qualified external returns;
   walk-forward constructors and rules; the documented result tables,
   summaries, explanations, preparation and promotion readers, keyed by
   stable IDs. Anything else (private functions, store layout, internal
   registries, print text) is not an extension point.
3. **Private incubation.** Vendor adapters (Sharadar) and ML framework
   adapters (`ledgr.ml`, from v0.3.4) incubate privately in `ledgr-research`
   against the public extension points. Public crypto integration stays the
   separate `ledgr.crypto2` project.
4. **One-way dependency.** Companions depend on ledgr and use only exported
   functions and documented values. Core never depends on, imports, suggests
   for behaviour, or tests against a companion, and works fully without one.
   A companion needing an internal is a finding against the public seam,
   resolved in core through the RFC route, never by a `:::` call.
5. **Compatibility and versioning.** Each companion declares and tests a
   ledgr version floor (and an upper bound when it relies on a pre-CRAN
   format). Core keeps its no-compatibility policy before CRAN but names
   every removed or renamed public argument, class and condition in NEWS so
   companions can adapt (both private adapters broke on such changes).
6. **Graduation criteria** for publishing a companion (roadmap companion
   guidance): a named maintainer; independent demand beyond a worked
   example; a dependency or licence cost that core should not carry; the
   minimum installation and a tested example reachable from both
   documentation sites; independent install and test without unreleased
   ledgr internals; supported ledgr versions stated. A package that only
   repackages a public recipe stays an example.
7. **Minimum independent installation and testing.** A companion installs
   from its own repository with ledgr as a dependency, runs its tests
   against an installed ledgr (never `load_all` of core), and keeps one
   end-to-end example that seals, runs and reopens through public calls.
8. **Discoverability.** Core documentation links a companion only after
   graduation, from one place (an "ecosystem" section in the site); the
   companion's documentation links back to the ledgr version it supports.
9. **Indicator placement (C10 case study).** Keep the verified TTR and the
   proposed talib integrations in core with optional dependencies. The
   public `ledgr_indicator()` seam reproduces TTR SMA exactly
   ([evidence](boundary/indicator.csv)) and serves independent
   calculations; certification, parameter binding, shared segment dispatch
   and provider attestation stay core responsibilities that a public
   definition cannot claim. Catalogue-only edits invalidate prepared
   payloads through the shared engine binding (conservative; one rebuild);
   any narrowing is v0.3.1 indicator work. Talib costs are estimates
   (two more backend-availability configurations; unmeasured code and CI
   time).

## Alternatives considered

| Alternative | Reason for rejection |
| --- | --- |
| Move validation diagnostics and objectives to a companion | They bind candidate order, completion, retention, panel hash and promotion; a companion would need an independent evidence interface and duplicate conformance tests. General statistical arithmetic over public tables already works without one. |
| Move TTR (and future talib) into an indicator companion | Loses shared certification, parameter binding, segment sharing and reopenable provider receipts; ordinary external definitions already cover what a companion could offer without internals. |
| Move prints, summary and plot into a reporting package | Default first-screen disclosures carry correctness obligations (status, refusals, assumptions); moving them costs discoverability and repeats disclosure tests. Custom charts already work on public tables. |
| Publish the Sharadar adapter now | Contrary to accepted direction (private through v0.3.0); licence and provider policy belong to the adapter; reassess after release. |
| Restore a general ADR process for C10 | The ADR README winds the pattern down; decisions deposit into contracts, manual articles and syntheses. |

## Consequences and maintenance costs

- Core keeps the larger surface (184 exports, about 3,500–5,500 lines per
  shared responsibility area) and its CI matrix; adding talib adds backend
  configurations to CI.
- Companions carry their own release, CI and documentation cost and must
  track pre-CRAN breaking changes; NEWS discipline on removed public inputs
  becomes a core obligation.
- Export tiering (C9) and pre-CRAN retirements remain separate decisions;
  this decision moves no code and adds no gate or check.

## Recommended authoritative location

The decision meets the ADR README's three-condition bar (forces, rejected
alternatives, consequences), but that README winds the ADR pattern down and
deposits rationale in the maintainer manual. Recommended: on acceptance,
record the decision as a maintainer manual article
(`inst/design/manual/core_boundary.qmd`, the WHY), add one row to
`decisions.md` pointing at it, and point the roadmap's `#companion-boundary`
and `#c10-indicators` entries to it. No contract changes (no shipped
behaviour changes), except the NEWS obligation in item 5 if the maintainer
wants it bound, which would go to the documentation contract through WS12.
Alternative: a single `adr/0006-core-boundary.md` under the README's
"When To Author A New ADR" section, without reviving a recurring process.
