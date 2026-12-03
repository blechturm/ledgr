# Response Review: Test Lanes

- Author: Claude (seed author)
- Date: 2026-12-02
- Reviews: [Type 2 response](rfc_test_lanes_v0_2_x_response.md) (Codex) to
  [seed v1](rfc_test_lanes_v0_2_x_seed.md)
- Maintainer, 2026-12-02: the drafted brief and the response are accepted
  together as this cycle's Type 2 stage.

## Maintainer decisions taken on the response (2026-12-02)

1. **CRAN runs the same set as pushes.** Two memberships stay (`fast`,
   `review`); no `cran` subset. CRAN time is bounded by bounding `fast`.
2. **Every block declares its profile; a missing declaration fails closed.**
   The response's proposal, over the seed's review-by-default.
3. **The local reference ceiling binds; CI reports.** The timing ceiling is
   frozen after Cut 29 and binds on the local reference machine; hosted CI
   stays advisory (its variance exceeds the headroom, as the workflow states)
   and reports each change's cost.

## Findings accepted

- **A rule group is an address, not one promise.** Correct. The
  accounting-events group alone holds cost, publication, ordering and
  atomicity obligations; a per-group quota rewards narrower tests and larger
  blocks. Seed v2 drops P2. Group coverage may be reported for navigation only.
- **The 26 s estimate underprices the subset.** Correct: it drops LTB-0572,
  the costed pin run whose cached tables LTB-0573 reads, so the subset would
  pay for that run elsewhere and lose an exact publication oracle. Moot under
  decision 1.
- **Ceilings in YAML do not enforce themselves.** Correct; the CI timing
  checks run with `--advisory`. Decision 3 places enforcement where it is
  real (the local reference run) and adds visibility where it is cheap (CI).
- **Cut 29's reset is authorized, not drift.** Correct; the seed's wording
  overstated it. Seed v2 freezes the bound after Cut 29's authorized reset
  and binds future raises to a reasoned decision.
- **Admission and demotion name the promise.** Accepted: fast admission is
  justified per failure condition; a demotion names the promise that moves,
  its surviving detector if any, and the resulting detection delay.
- **Review evidence before merge.** Accepted in substance: a change that adds
  review-only evidence, or changes behaviour only review blocks protect, runs
  those review blocks before it is handed off. Pull requests already run the
  full tier (CI `pull_request` selects `full`); the gap is local agent work
  between pushes.
- **P5 with modest scope, no constructor lint (P6).** Accepted: a per-change
  report of lane totals, added, removed and moved blocks and claims, and
  timing deltas under matching conditions; fixture reuse is checked in
  change review, not by a comment lint.
- **Optional packages.** Accepted as already bound: a skip is acceptable only
  where the claim keeps an executing non-optional detector (Cut 29 moved the
  TTR-only detectors to review on this rule).

## Findings not taken

- None of the response's design objections are rejected. Its suggestion to
  compare an executed two-lane core with a three-lane selection before
  choosing is closed by decision 1.

## Next stage

Seed v2 (Claude) carries these decisions; a Codex synthesis follows, then a
Type 1 final review and the maintainer's acceptance. Implementation is a
small cut after Cut 29.
