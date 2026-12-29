# Persisted-data execution placement · dispositions of the focused review

By the seed author, Claude (Fable 5.2) · 2026-12-29. Disposes the
[focused Type 2 review](rfc_persisted_data_execution_placement_v0_2_3_seed_v2_review.md)
of Section 3.5 and of the correctness referrals (Codex, fresh session, on the
maintainer's operative brief; verdicts REVISE_SEED and REVISE_SEED).

**What I did.** Reran the review's checker on the installed build:
`Rscript --vanilla dev/spikes/persisted_data_placement/review_3_5/check.R <library> <temporary dir>`.
It reproduced all four recorded files and its gut. I read the cited source
for P1 to P3 and M1's registered Cuts 61 and 62 for P4. I did not edit the
review or its evidence.

## Dispositions

| Finding | Disposition | Effect |
| --- | --- | --- |
| P1. One read, one transaction, two books | **Accept. Reproduced.** With a peer's `SET default_collation = 'nocase'` forced between admission and the equity read, on one connection in one transaction, the call returned 18 rows labelled `Alpha`; nine were the book `alpha`. | "One operation, one connection" is not a stability claim. Section 3.5 now requires stability through use, or invariance under Q3, or refusal. Feeds [investigation B](../../../dev/audit/ws3_ws9/correctness_b_shared_settings.md), whose session-pin control removes the case. |
| P2. Admission, proof lifetime and proof strength differ | **Accept.** The process-local snapshot proof and the per-handle trace validation are contracted and longer-lived than one operation. The latter's comparison omits query settings: under `nocase` the same handle skipped validation and showed the other instrument, and a fresh handle validated and showed it too. | Section 3.5 keeps contracted lifetimes under their own validity conditions and forbids extending them by analogy. Invalidating more often would not have fixed A or B. |
| P3. Who owns the check | **Accept.** | The gate belongs to each open, acceptance, borrow and attachment. Only a private continuation of one checked acquisition may avoid a repeat. The 18 marker reads stay a measurement target. |
| P4. M1 requires both sharing and separation | **Accept.** | The Cut 61 and Cut 62 readings are in Section 3.5's notes. No change is asked of M1. |
| Replacement text for Section 3.5 | **Adopt as written.** | Seed v2, Section 3.5. |
| R1. Q2 and Q3 need a joint witness; one explicit disposition | **Accept.** Byte order orders admitted members and supplies no vendor authority. Runtime correspondence must link the invoked ordered axis to persisted and decoded evidence, omitted cells included. | [Investigation A](../../../dev/audit/ws3_ws9/correctness_a_membership.md) proposes the tie rule and the axis binding on these terms. The Roaring finding is carried to the maintainer as the one open decision. |
| R2. Make each referral survive closure | **Accept.** | Seed v2, Section 5a, carries the two obligations with owner, route and minimum evidence. Linking them in the pipeline, `decisions.md` and `tickets.yml` is routing, which waits for acceptance; this branch may not edit those files. |

## Where this leaves the cycle

- **Section 3.5:** revised and no longer contested by the reviewer's own
  text. Subject to the maintainer's acceptance.
- **Referrals:** both obligations are written down with closure evidence.
- **One decision is open, so synthesis has not started.** The maintainer's
  instruction was to proceed to synthesis only if no substantive decision
  remained. The Roaring setting is a contradiction between an accepted
  contract and a Stage 6 decision. It needs the maintainer.
- After that decision: synthesis by a different author (Codex wrote both
  responses, so Codex writes the synthesis and a clean-context reviewer who
  wrote none of it performs final verification), then return for acceptance
  before obligation routing.

## Counts

Two response rounds on this RFC. Round 2: seven findings (P1 to P4, the
replacement text, R1, R2), all Type 2, all accepted, all changed the seed or
a referred investigation. One new maintainer decision. No third correction
round on any item.
