# Cut 57 · Focused re-review of revision 2

Role: record, independent ticket-cut review, Type 1 then Type 2
Status: accepted. The maintainer accepted the review framing, revision 2 and early duplicate refusal on 2026-12-22.
Authority: Codex drafted the brief under [Briefs](../rfc_cycle.md#briefs). Only [tickets.yml](tickets.yml) sequences work.
Reviewer: fresh Codex session `cut57_focused`, 2026-12-22

**PASS on the revision.** [F1–F4](cut_review_57.md) have owners and
appropriate review points. One proposed refusal needs a maintainer ruling
under the existing gate. The base defects still block close. This verdict
does not accept the cut, freeze the manifest or authorize implementation.

## Type 1 · Controls

- **F1 resolved in LDG-3417/3422.** On the first review's input, family
  and bundle both returned the Jan 3 header for CCC and AAA on Jan 2.
  Venue `XN|YS` on Jan 2, open 09:00–17:00 UTC and known at 08:00,
  printed missing knowledge at 16:00 despite the correct evidence.
  The [resolver](../../../R/availability-provider.R#L164-L206) has the
  separate references before formatting. Carrying them through both
  [selection](../../../R/availability-inspection.R#L105-L125) and
  [printing](../../../R/availability-inspection.R#L193-L210) lets the
  input keys and clocks independently test [cutoff support](../contracts.md#contract-availability-fact-inspection)
  across all four routes, including scoped metadata.
- **F2 resolved in LDG-3417/3419.** Changing only the family or child
  marker to `0L` or `2L` still allowed history. Removing it gave
  `simpleError`. Bundles accepted `1.9` and `"1"`. Genuine saved objects
  and marker-only variants test different failures. Verify the exact
  integer check precedes [civil resolution](../../../R/availability-facts.R#L1122-L1142)
  and [rehashing](../../../R/availability-facts.R#L1513-L1548). A hash
  mismatch alone cannot establish that order. LDG-3420 separately owns
  the [store gate](../contracts.md#contract-persistence-current-format).
- **F3 resolved in LDG-3417/3426.** The installed [worker traps and
  parent count](../../../dev/bench/v0_2_3_cut33_snapshot/worker-isolation.R#L22-L76)
  directly detect worker verification and opens. Keep the separately
  assigned [caller, sibling and split-store observations](../../../tests/testthat/test-snapshot-identity-and-verification.R#L659-L688)
  around real seal and verification. Together these cover the
  [isolation obligation](../contracts.md#contract-verification-terminal-and-snapshot-gates).

## Type 2 · F4 resolved in WS110

LDG-3418 puts the populated manifest, controls, link costs and independent
oracle before fresh Type 2 review and acceptance, then freezes predictions
for Type 1 verification before WS111. Keep the atomic switch, WS112
handoff and WS113 installed comparison.

The [proposal](cut57_design.md) preserves note ownership through positional
pairing and explicit set fields. The [adapter census](../../../dev/spikes/sealed_inputs/evidence/adapters.csv)
supports scoped typed links. Actual character widths and envelope limits
still need the planned probes. The economic key covers the
[eligibility fields](../../../R/corporate-action-settlement.R#L138-L173)
and keeps [stage precedence](../../../R/corporate-action-settlement.R#L394-L434)
and the [cash scan](../../../R/corporate-action-settlement.R#L486-L516).
The independent raw-byte reference can challenge the writer because
its inputs, field order and expected bytes come from outside production.
Retain the unchanged bar pins and wrong-link control.

**Ruling owed before adoption.** Repeat the Jan 2 row twice with set ID
`full`, instrument AAA and provenance notes `a` and `b`. History kept
both assertions. Reversing them changed the fact cited by resolution.
Validation with two daily AAA bars returned `can_seal = TRUE`, yet
[seal](../../../R/availability-persistence.R#L392-L412) rejected unequal
header provenance and separately guards duplicate member identity.
I favor rejecting conflicting notes for the same set/member during
construction because [selection currently takes the first](../../../R/availability-provider.R#L128-L139).
That removes an admitted direct-family input. LDG-3418 already requires
explicit disposition. Preserve mixed notes for *different* members under
[Section 16](../rfc/rfc_native_representation_v0_2_3_synthesis.md#16-membership-evidence).

## Evidence and limits

Reviewed `release/v0.3.0` at `be7c1d873846ff886f0a34719b5d038ce62e952c`
plus working design. Windows R 4.6.1, DuckDB 2.0.1, WS109 candidate
library, `Rscript --vanilla -`, UTC, debug off, disposable synthetic
inputs. R warned that C.UTF-8 was unavailable. I inspected the isolation
witness and recorded adapter and ordering evidence. I did not rerun
workers, private inputs or a successor. [Rule 11](macro_plan.md#1-planning-rules)
still requires the pinned unchanged build and applicable later-day checks.

| Reviewed file | SHA-256 |
| --- | --- |
| `tickets.yml` | `1fa76987febccb7c0b0b83d6849860d50a1eca7a61ed40b73eab5f59d5fa45d1` |
| `cut57_design.md` | `04f0676222437fda1e2620b10be048d8fd7f2129589405ef0f21eee9cd9159a3` |
| `cut_review_57.md` | `beb6693cd366fedd96850680dd326cb7c3c95d66b4b98e807fb1d21c34044410` |
| `../contracts.md` | `84495a65047be10aaf0afbf710fdc6365450b60993d1892a4314542a96473982` |
| `../rfc/rfc_native_representation_v0_2_3_synthesis.md` | `65d480b6db2b5c9c80bdf2abf66ec89787cd9aaa5f6bcba04bdb83c62d32fa23` |
