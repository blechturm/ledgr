# Membership authority and evidence correspondence: maintainer decisions

Role: record; operative maintainer acceptance (RFC stage 9).
Status: accepted
Authority: accepted by the maintainer on 2026-12-29. Binds the
[synthesis](rfc_membership_authority_evidence_correspondence_v0_3_0_synthesis.md)
at `a6c3bc83` (MA1–MA4) as amended below. Acceptance does not claim
implementation.

## Cycle

| Stage | Document | Author |
| --- | --- | --- |
| Seed v1, addendum, seed v2 | [seed v2](https://github.com/blechturm/ledgr/blob/f357e3ad/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_v2.md) | Claude (Fable 5.2), WS3/WS9 |
| Response | [response](rfc_membership_authority_evidence_correspondence_v0_3_0_response.md) | Codex, on a maintainer-approved brief |
| Synthesis | [synthesis](rfc_membership_authority_evidence_correspondence_v0_3_0_synthesis.md), patched after the final review | Codex, on a maintainer-approved brief |
| Final review | [final review](rfc_membership_authority_evidence_correspondence_v0_3_0_final_review.md), PASS_AFTER_PATCHES | Clean-context Claude, on an [agent-drafted brief](rfc_membership_authority_evidence_correspondence_v0_3_0_final_review_brief.md) whose framing the maintainer confirmed |

## Decisions

1. **MA1, authority.**
   - The order-independent admission rule is accepted, including refusal of
     contradictory declarations outside the run window.
   - Attribution goes to all applicable declarations.
   - Vendor priority is deferred to a separate future design decision.
2. **MA2–MA4, representation and verification.**
   - A required `member_digest` column on decision pulse headers: SHA-256
     over the ordered, length-framed UTF-8 member IDs.
   - Verified at commit against the actual strategy inputs, on full,
     selective and point reads, in the R availability projection and in
     committed recovery.
   - Identity semantics and one coordinated Cut 64 transition are kept.
3. **Ownership.** WS126 owns the combined format marker and fixtures. WS132
   owns capture, encoding, verification and its independent evidence.
4. **Performance.** All eight Cut 43 gates apply; no new gate. Integrated
   read-side performance and memory evidence is due before format freeze.
   Material regressions return to the maintainer.
5. **Sequencing, as amended 2026-12-29.** The earlier decision to keep
   LDG-3457 as an interim commit check in Cut 69 is superseded.
   - Cut 69 holds MA1 only.
   - Cut 64 / WS132 holds MA2–MA4 in full, including the mandatory
     commit-time comparison.
   - The equal-width substitution reproduction and its positive control are
     WS132 acceptance evidence.
   - **Interim limitation:** development builds before Cut 64 must not
     establish authoritative membership-correspondence evidence.
6. **Unchanged.** Correctness requirements, gates and pre-freeze
   obligations. Investigation B stays separate.

## Routing

| Obligation | Receiver | Trigger |
| --- | --- | --- |
| MA1 | Cut 69 / WS131 / LDG-3456 (proposed; cut review, then registration) | Before freeze |
| MA2–MA4 | WS132 / LDG-3458 inside Cut 64 (proposed; with M1's agreement) | Before Cut 64 fixes its format |
| Read-side cost evidence | WS132 with the WS3/WS9 campaign | Before format freeze |
