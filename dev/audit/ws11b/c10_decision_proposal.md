# Proposed C10 decision: ledgr core and companion boundary

**Status:** proposal for maintainer acceptance; not binding. Drafted by
Claude (WS11b orchestrator) from the WS11b evidence; revised after the
independent Type 2 challenge ([review](challenge_review.md),
[disposition](challenge_disposition.md)): items 4–8 and the location
section changed; item 9 and the forces gained the challenge's evidence.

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
   functions and documented values. Core's installation, behaviour and
   qualification never depend on a companion. A companion may own
   integration checks against an installed ledgr. A companion's use of an
   internal is evidence about the public seam to assess (through the RFC
   route where it affects public semantics), not a mandate for a new export.
5. **Compatibility and versioning.** Each companion states the ledgr
   versions or range it has tested, not only a minimum, because pre-CRAN
   releases may break public inputs. Core keeps its no-compatibility policy
   before CRAN and names every removed or renamed public function, argument,
   class and condition, and documented result-shape breaks, in NEWS with the
   replacement or migration (P4; standing rule in the release playbook's
   release-notes guidance). Both private adapters broke on such changes.
6. **Graduation criteria** for publishing a companion (roadmap companion
   guidance): a named maintainer; weigh independent demand, any relevant
   dependency or ownership cost, documentation and long-term maintenance
   against keeping a worked example; supported ledgr versions stated; the
   minimum installation and a tested example reachable from both
   documentation sites. A package that only repackages a public recipe
   stays an example.
7. **Minimum independent installation and testing.** A companion installs
   with ledgr as a dependency and runs its tests against an installed
   ledgr, never a development load of core, with one worked public example
   that exercises the companion's actual seam: seal, run and reopen for an
   ingest adapter; verified ledgr outputs for a reporting companion.
8. **Discoverability.** Supported ledgr versions, the minimum installation
   and a tested example are reachable from both documentation sites; the
   site navigation layout stays with its publication owner.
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
   time). Custom definitions already share parameter binding and segment
   dispatch; certification and attestation are the core-only part.
   Extraction would require a public certification and attestation seam to
   keep those guarantees.
10. **Validation in core: evidence, not arithmetic.** Numerical equivalence
   (`ledgr_pbo()` equals `pbo::pbo()` on the same panel and metric) shows
   the calculation could be delegated inside core; it does not move the
   evidence binding (verified panel identity, members, splits). The typed,
   hashed hand-off into business objectives is DSR and MinTRL; neither PBO
   implementation can be supplied to the threshold criterion. Passing a
   diagnostic onward records neither the ranking expression nor the
   objective hash in a compact promotion audit.
11. **Vendor-shaped fields.** The closed `source_metadata` vocabulary came
   from the Sharadar lineage; test it against a second provider before
   widening it.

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

The decision meets the ADR README's bar for a rare genuine choice, but the
README winds the ADR pattern down and the governance lifecycle already
supplies acceptance, dissent and binding scope. Recommended on acceptance:

1. An **operative acceptance record**: the maintainer's acceptance of the
   numbered decision items above (this file's successor, accepted as the
   core boundary decision), so new obligations (items 4–8, 11) have an
   operative source.
2. A **maintainer manual article** (`inst/design/manual/core_boundary.qmd`)
   carrying forces, alternatives and consequences (the WHY).
3. A **`decisions.md` row** pointing at the exact accepted sections while
   obligations remain pending.
4. **Amend the roadmap's `#companion-boundary` and `#c10-indicators` and the
   macro plan's ADR wording** to "the core boundary decision", preserving
   its order before C9.
5. Keep existing modular constraints in their operative roadmap, synthesis
   and contract sections; the standing NEWS rule (item 5) lives in the
   release playbook's release-notes guidance.

A manual article and an index row alone would leave new obligations without
an operative source. No recurring ADR process is revived.
