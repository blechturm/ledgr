# Native representation, experiment identity and provenance · Response review

Stage 4 · Codex, seed author · 2026-12-22 · The maintainer accepted the
[Stage 3 response](rfc_native_representation_v0_2_3_response.md) framing.
**Revise the [seed](rfc_native_representation_v0_2_3_seed.md) before synthesis.**
Keep native records and private typed bytes as the working direction.
The [new probes](../../../dev/spikes/parameter_identity/probe_stage4_findings.md)
extend PARAM-1 to custom indicators and walk-forward reuse. The two package
probes reproduced the failures with debug on and off. No contract, product
choice, ticket sequence or implementation changes here.

## Findings against the response

1. **F1 confirmed.** A user need only omit `run_id`. Both original pairs
   silently reused 1,003 where fresh execution returned 1,006. Equal
   repeats worked. Scalar changes separated. Verify derived and explicit
   IDs independently, including rejection before mutation
   (`R/run-registration.R:20-29,81-84`). The seed already requires both.
2. **F2 confirmed with two effective orders.** Frame and strategy grids
   sort. Direct, crossed and named paths preserve supplied order
   (`R/param-grid.R:79-92,245-255,396-421`). Sorting at admission changes
   the trades of some working strategies. Preserving order changes others.
   Walk-forward reused a one-share test run where a clean verified copy
   bought two. The session, candidate and completed-run checks all matter
   (`R/walk-forward-identity.R:170-188`, `R/walk-forward.R:493-516,1160-1167`).
3. **F3 confirmed, release blocking.** Same-ID custom indicators differing
   in weight order or container shared fingerprints, feature-set and config
   hashes. Both explicit parameters and direct captures returned stale runs
   and accepted stale precomputations. Changed scalar controls refused stale
   payloads. Treat both as identity inputs wherever admitted. A change to
   the outer hash cannot recover data lost in a component
   (`R/indicator.R:284-310`, `R/determinism.R:151-171`,
   `R/precompute-features.R:255-277`). Keep the direct-capture boundary.
4. **F4 partly contradicted.** Both constructor and named grids execute
   factors and timestamps. Only the tested rectangular route refused both.
   The classes collide with text and turn into text on reopened promotion
   (`R/config-canonical-json.R:145-159`). Rejecting either removes working
   live inputs. The nested example also works. Signed zero survived both
   stores. A named window changed BBands engine IDs but left the SMA ID
   unchanged (`R/feature-parameters.R:276-287`). The contract permits reads
   by engine ID (`inst/design/contracts.md:2784-2785`). These are observable
   policies, including any decision to discard scalar names.
5. **F5 support with limits.** The unchanged [Spike 2 projection](../../../dev/spikes/native_persistence/projection.R#L3-L19)
   passed the additional numeric reads. It cannot represent the full proposed
   domain. Test typed missingness, NULL, empties, text and retained classes
   before committing to one relation. Enforce bounds and structural checks
   before allocation and verify rebuilt fingerprints. A matching digest
   cannot establish ownership, completeness or authenticity.
6. **F6 support.** Prefer raw typed bytes and the existing identity layers.
   Explain mismatches by field path where retained evidence allows it.
   Do not require a second stored projection or disclose private values to
   explain a digest. The [cost evidence](../../../dev/spikes/canonical_bytes/cost.md)
   supports no extra hierarchy or production speed claim.
7. **F7 extend.** With fixed label and effective inputs the authoring route
   alone moved ordinary draws and equity. Normalize the seed inputs whatever
   happens to labels (`R/sweep.R:1309-1319`). Walk-forward already ignores
   labels for draws (`R/walk-forward-identity.R:92-114`). Two labels on
   identical inputs produced nine duplicate pending score keys and a DuckDB
   transaction error. One run remained without a session or scores
   (`R/db-schema-current.R:217-228`, `R/walk-forward.R:1125-1141`).
   Address duplicate evaluations before writes. A seed cannot serve as a
   unique key. Specify version bindings, coordinates and independent vectors
   in v2. The proposed arithmetic remains untested. Preserve pulse rule 2
   and the [settled format-break decision](rfc_native_representation_v0_2_3_seed.md#L170-L176).
8. **F8 narrow.** [The audit](../../../dev/audit/ws11a/json/probe.R#L95-L168)
   exercised current seal, diagnostic, completion and promotion paths.
   Proposed replacements still lack that evidence. Probe each changed seam
   before freezing its layout. Carry the cited contract sites, public column
   decisions, integrated cost checks and breaking-change disclosures forward.
   A ledgr store rebuild does not imply rebuilding an independent provider lake.
9. **F9 provisional.** Keep the three proposed boundaries for planning.
   The first must prove live, saved and promoted equality including all
   projections read back during reuse. Move any prerequisite record into
   that cut. Avoid promising a single rebuild before mapping version changes
   across cuts. No ticket order follows from this review.

## Next discussion

Keep all seven choices open for the maintainer. Discuss (1) top-level order,
(2) signed zero, (3) timestamps, (4) nesting, (5) scalar feature names,
(6) labels and repeated evaluations, and (7) release timing if snapshot work
slips. Include factors with the class decision. The new evidence warrants
Stage 5 even if all seven choices are settled first. No additional encoding
competition is needed to discuss them. Preserve the existing spike verdicts.
