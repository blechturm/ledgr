# Membership RFC: the final-review brief, as given

RFC stage 8 brief. **Agent-drafted by the release lead (Claude, Opus 5.5)**
on 2026-12-29, because the cycle needed a final review and the maintainer had
supplied no brief text. It was the prompt handed to a clean-context reviewer
(a fresh general-purpose Claude agent). Reproduced verbatim for the
maintainer's framing confirmation.

````text
You are the independent final reviewer (RFC stage 8) of one design synthesis in the R package ledgr. You wrote none of the documents under review.

Brief provenance: the maintainer authorized the cycle; this brief was drafted by the release lead (Claude), not by the maintainer. Say so in your review header and mark the review provisional until the maintainer has reread brief and review together and accepted the framing.

MODE: Type 1 (verification, not design).

QUESTION: Does the synthesis faithfully bind what seed v2, the independent response and the maintainer's recorded decisions settled, and do its load-bearing claims hold against the source and the recorded evidence? Standing question for every Type 1 review: are the inputs the right inputs, and how do you know independently of the authors? If you find a design problem, return NEEDS_TYPE_2 and stop; do not redesign.

Under review: <release-lead worktree>/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_synthesis.md (commit c837ac8f on plan/release-v0.3.0).

Inputs:
- The response: same folder, rfc_membership_authority_evidence_correspondence_v0_3_0_response.md, and dev/spikes/membership_axis/response/.
- Seed v2, seed v1, representation addendum and investigation A: `git show f357e3ad:<path>` for inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_v2.md, _seed.md, _seed_addendum_representation.md, dev/audit/ws3_ws9/correctness_a_membership.md and dev/spikes/membership_axis/ (commitment*.R and observations).
- Maintainer decisions: A4 (commit-time verification plus a stored per-epoch commitment as the preferred direction; committed evidence must correspond to the axis given to the strategy and every later read, including selective and point reads, must independently detect wrong reconstruction); A6 (rebuild without historical inference; no migration or compatibility reader); one coordinated Cut 64 format transition with WS126; the order-independent ambiguity rule as the preferred authority direction; and "explicitly assess incremental publication cost, including additional database appends and validation queries. Preserve the full correctness requirements under either representation." The operative synthesis brief: `git show 57628104:dev/release/v0.3.0/briefs_for_approval.md` (Brief 3).
- Rules: AGENTS.md and inst/design/rfc_cycle.md ("Final review scope", "Briefs", "Open questions vs future obligations").
- Source: R/ in the integration worktree (integration build; R/ equal to the response's a6fe82d0 build for these files — check that).

Minimum checks (report each as verified, not verified, or wrong, with what you read or ran):
1. Every R file:line citation shows what the sentence claims.
2. Every relative link and anchor resolves.
3. Every number quoted appears in the cited evidence (costs, ms figures, the 7.5 million row result, fixture counts).
4. The digest test vectors reproduce: recompute them independently (in R with digest or openssl if installed, or DuckDB's sha256).
5. Each maintainer decision above is reflected and not weakened or widened. In particular: the rejection of a per-epoch relation in favour of a per-header column must still satisfy A4's "every later read independently detects" and the selective and point read requirements; say whether the synthesis shows that.
6. The incremental publication-cost comparison is stated for both representations, with appends and validation queries, and is consistent with seed v2's measurements.
7. Nothing forbidden is authorized (no stored holds, no second fold, no execution on read, no migration, no new gate, no production implementation).
8. Each obligation has an owner and route (Cut 69 for MA1; Cut 64 / WS132 with WS126 for MA2–MA4) with closure evidence.
9. The cost risk the synthesis names (SHA-256 over ordered member lists on reads) has a concrete qualification obligation before format freeze.

Execution, if needed: the installed build (integration a6fe82d0), debug on, scratch on E:, small serial jobs only; another agent's package qualification is running on this machine.

OUTPUT: the only file you may create is <release-lead worktree>/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_final_review.md, plus any script under dev/spikes/membership_axis/final_review/. Structure: header (stage 8, Type 1, reviewer, date, verdict, provisional note); what you read and ran; findings FR1, FR2, … each with severity, the text or citation at fault, the evidence, and the smallest patch for the synthesis author; a table of the checks; a closing line on what still needs the maintainer. Verdicts: PASS, PASS_AFTER_PATCHES, CHANGES_REQUIRED, or NEEDS_TYPE_2. Plain short sentences, under 200 lines. No local user paths in the output. Do not commit or edit anything else.

Final message: the verdict, each finding in one line, and the review path.
````

Redaction note: local machine paths in the original prompt (the worktree and
library locations and the R executable) are written here as placeholders
such as `<release-lead worktree>`. Commands are abbreviated to `git show`.
Nothing else differs.
