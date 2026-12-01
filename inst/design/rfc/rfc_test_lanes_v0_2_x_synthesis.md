# Test lanes: decision synthesis

Author: Codex. Mode: Decision synthesis.
Status: accepted by the maintainer on 2026-12-02, together with the three
agent-drafted briefs (response, synthesis, final review). Acceptance binds
the pending scope below; it does not claim implementation. M1 is due at
Cut 29's close.

Inputs: seed v2, response review, Type 2 response and seed v1 of this cycle;
the accepted testing-architecture synthesis; Cut 29 decisions 4, 6, 10 and
11. Source citations below resolve in `rfc-lanes` at `68756f43`, under
`inst/design/rfc/` for the RFCs and relative to the repository otherwise.
This is a source review; no tests or timings were rerun.

## 1. Decision and scope

Adopt seed v2 with the resolutions below. The maintainer's three decisions
of 2026-12-02 stand: two memberships, `fast` and `review`; explicit profile
authority for every block, with omission refused; binding local reference
timing and advisory hosted timing. CRAN executes exactly the push `fast`
membership in its isolated mode. Heavy protocols remain named scripts.

After acceptance, this binds test governance and its control-plane
implementation in the governance cut that the v0.2.3 macro plan routes
(revision 19, WS14a: after the product cleanup cut, before WS14). Cut 29 closes under
its existing decisions, including its authorized ordinary-bound reset.
Product behavior, product performance, the release-gate DAG and heavy
protocol design are outside this scope. Snapshot identity, run configuration
identity and store format are unchanged.

This replaces any implicit block-profile default under testing-architecture
Section 2.1, and D2's registered-host timing authority with Section 3 below.
The runner's default *selection* remains `fast`. Cut 29 decision 10 governs
its one reset; neither the old 90 s nor today's 112 s is reinstated after
that reset. The earlier synthesis otherwise survives, including independent
source/reporter census reconciliation, claims of independently falsifiable
promises, canonical ordinary evidence, optional-package safeguards and
unconditional extended release evidence. Cut 29's declared form, normalized
claims view, fixture lifecycle and counting rule survive.

## 2. Profile authority and coverage decisions

Resolve seed v2 question 1 in favor of a required literal `profile` field
in `ledgr_test_claim()`. The field takes the existing tokens
(`tests/test-control-plane.R:8-10`): `fast` and `review`, the two ordinary
memberships, and `heavy_protocol`, which stays outside ordinary membership
and runs only through its named protocol (`tools/run-heavy-protocol.R`).
Converted blocks keep their membership beside
their other maintained metadata. Comment markers remain the authority for
unconverted blocks: one per block, or one homogeneous-file declaration.
They retire as those files convert. Converted files do not also carry
profile comments, even agreeing ones; there is one selector authority.
`claims.yml`'s promised profile remains a consistency check in the one
normalized view, not an alternative selector.

Migration writes each block's current effective profile explicitly and
preserves membership, IDs, assertions, fixtures and oracles. It does not
demote tests. Preflight rejects missing, unknown, malformed or competing
authority before execution. Today the claim declaration lacks `profile`
and the scanner supplies implicit `fast`
(`tests/test-control-plane.R:208,376`); both need implementation. Preserve
the existing requirement that a claim's detecting blocks agree with its
promised profile (`:641`).

A fast admission names the failure condition existing fast evidence misses,
or the required integration path it supplies. A demotion names the promise
that moves, its surviving fast detector if any, and its detection delay.
Put these reasons beside the change's membership report for review. A
contract rule-group address supports navigation; another block under the
same heading does not prove detection. No quota by group, claim or count,
and no automatic membership changes based on measured time.

Review fixture lifecycle under Cut 29 decision 6, including its exceptions
for creation tests, odd inputs, tampering and changed execution contexts.
No constructor/comment lint. Optional-package skips cannot leave the
promised claim without an executing non-optional detector. Moving a
package-specific promise to review exposes its delay; a broad group-level
stand-in does not preserve it.

## 3. Timing authority

Freeze Cut 29's closing ordinary hosted bound and the separate 105 s
isolated-CRAN bound. Keep their clocks independent. Hosted timing is
advisory; test failures and invalid or unreconciled evidence still fail.

Create a separate local ordinary-fast ceiling, equal to the closed Cut 29
local median plus fixed seconds of headroom. Resolve question 2's form in
favor of fixed seconds: a share would increase the absolute tolerance with
the workload. The headroom's numerical value is maintainer decision M1
below; hosted headroom of 8.871 s does not establish local noise tolerance.

Register the existing reference-host conditions: Windows i9-12900K,
High performance power plan, P-core affinity `0xFFFF` inherited before R
starts, R 4.6.1, no competing R process or substantial background workload.
Use Cut 29's installed-package method and recorded debug setting, and
retain the dependency versions. These conditions follow
`inst/design/manual/benchmark_methodology.qmd`, "Timing Gates On The
Maintainer Host". Do not mix Balanced/unpinned records or development-load
and installed-package clocks. The current CLI calls `pkgload::load_all()`
(`tools/run-test-profile.R:57`); it cannot silently stand in for that method.

Initialize from three comparable fresh-process measurements of the closed
Cut 29 tree. If its close records lack these, collect them on that tree in
the follow-up workstream; do not reopen Cut 29 or substitute this RFC's
roughly 100 s estimates. Store the values, method, conditions, commit,
dependency versions, selection and reconciled censuses with the local
ceiling's basis in `tests/test-gates.yml`.

At every subsequent cut close and before release, run once on the reference
host. One valid run within the ceiling passes; otherwise run two fresh
confirmation processes at the same commit and conditions and judge all
three by their median. Retain every value and census. Local overrun blocks
close/release pending cheaper evidence, an explicitly reviewed coverage
tradeoff, or an authorized ceiling increase. Hosted success cannot satisfy
this check. Changing the registered environment requires an explicit
maintainer disposition; it never silently resets the ceiling.

A ceiling increase needs a reasoned maintainer decision about feedback
cost and detection coverage, recorded in its basis. A slower measurement
alone is insufficient. Today's local YAML entry says "non-gating"
(`tests/test-gates.yml:6`); the checker does not require recorded host
conditions (`tools/check-test-gate.R:44`). Making enforcement real requires
both changes, not merely changing the workflow comment.

## 4. Change reports and review evidence

Resolve question 3 with the merge base against the integration target:
the PR target for a PR, the release branch the cut merges into (today
`release/v0.2.3`) for a branch push. Record base and head commits. This keeps accumulated branch
cost visible across pushes. Compare retained base/head records only under
matching platform, R/dependencies, execution/debug method and timing
conditions. If suitable base evidence is unavailable, say so; do not use
the previous push as an unlabelled substitute or invent a timing delta.

Each runnable push/PR reports whole-run elapsed fast time against its
applicable ceiling, review time when measured, blocks and claims added,
removed or moved, and the ten largest comparable per-block timing deltas.
Join stable block IDs and the existing normalized claims view; unregistered
blocks use the existing census key, with uncertain renames shown as
add/remove. Report changed detector links as well as claim membership.
Flag first-use/shared-cache attribution: a cheaper reader can merely have
inherited setup paid by another block.

Two limits qualify seed v2 P4. There is no review ceiling to report against
(`tools/check-test-gate.R:20`); report its cost without inventing a budget.
A quick push does not acquire a full review run solely for this report.
Show review timing as not measured, or explicitly dated prior evidence;
never present it as the current commit's total. Membership changes remain
reportable from source. Keep existing design-only push filtering. The
report uses retained runner records, not a new timing service, and gates
no individual block by time.

Resolve question 4 with an author-scoped file set, checked in review. Before
handoff, run review blocks in changed test files and in files containing
detectors for the promises affected by product changes. Name those promises
and files in the change evidence; declarations map claims to tests, not
product files to claims. Include changed review-only evidence even when no
product file changed. If that affected set cannot be bounded confidently,
run the whole review profile. Use the same runner, with static expected
selection and reporter reconciliation scoped to those files; a partial run
cannot claim full-profile or release acceptance. Retain complete detecting
sets for affected registered claims and their executing-detector checks.

Correct one input premise: a full PR tier is not an ordinary full-review
run. The ordinary review step is nightly/tag-only
(`.github/workflows/R-CMD-check.yaml:259-260`). Coverage executes both
profiles (`tools/check-coverage.R:80`), but relaxes the all-skipped claim
check (`tests/test-control-plane.R:834-835`) and supplies no comparable
ordinary review clock. Extend the ordinary review step to PRs, retaining
nightly and release runs. This covers pull requests, which this repository
opens only to merge a release branch into main. Cut work reaches the release
branch by branch pushes (quick tier, `R-CMD-check.yaml:58-66`), and the
scheduled run tests the default branch, so before the release tag no CI run
executes review on cut work. For cut work the local affected-file evidence
above is the pre-handoff check, and every cut close runs the whole review
profile (maintainer decision M2, Section 5).

## 5. Named maintainer decision and implementation

**M1: local headroom in seconds.** Before cutting implementation tickets,
the maintainer chooses the fixed allowance using comparable closing
measurements, or explicitly accepts a chosen tolerance as a feedback-cost
decision. The supplied records do not justify a numerical local allowance.
Record the number and reason; the implementation writer may not infer it
from a hosted/local ratio. This is the only unresolved seed v2 Section 5
question.

**M2: the review backstop for cut work (decided by the maintainer,
2026-12-02).** Every cut close runs the whole review profile locally with
debug off, through the same runner, and retains its census in the cut's
ticket evidence. No CI workflow change.

After Type 1 final review, maintainer acceptance and M1, implement it in that
governance cut; `tickets.yml` alone assigns its tickets and order.
It implements explicit profiles and membership-preserving migration, the
local gate and evidence validation, affected-file review selection, CI
reporting and the ordinary PR review backstop. Update `tests/README.md`
within its existing sixty-line limit and regenerate the claims index.
Count all maintained additions wherever located under Cut 29 decision 11;
report generated output and fixture bytes separately as that rule requires.

Acceptance demonstrates refusal of a missing/competing profile, unchanged
migration membership, omission detection in a filtered review run, invalid
host/mixed-commit evidence rejection, local overrun and confirmation behavior,
and reports with moved detectors or missing/noncomparable base timings.
Then run full correctness tests with debug off/on, isolated CRAN and package
check, retain the first passing local gate, and review the workstream under
Type 1. Timing uses the existing runner clock, not summed block-seconds
(`tests/test-control-plane.R:813-825`). No second runner or coverage registry
is authorized.

Final review verifies these code claims, explicit supersession and all three
maintainer decisions; a design concern routes to `NEEDS_TYPE_2`. There is
no separate future RFC obligation or speculative deferral from this cycle.

Ready for Type 1 final review.

## Revision history

- 2026-12-02: written (Codex).
- 2026-12-02: Type 1 final review (Claude) `PASS_WITH_PATCHES`
  (`rfc_test_lanes_v0_2_x_final_review.md`); its five patches applied in
  place by the integrator: the M2 correction and decision, the macro-plan
  routing, the `profile` field's tokens, the release-branch base, and the
  seed v2 question wording.
- 2026-12-02: accepted by the maintainer (with the drafted briefs); M1 due at Cut 29's close.
