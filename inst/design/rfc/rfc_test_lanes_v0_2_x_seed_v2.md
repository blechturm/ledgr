# RFC Seed v2: Test Lanes That Do Not Grow With Features

- Status: Seed v2. Codex synthesis is next.
- Author: Claude
- Date: 2026-12-02
- Supersedes: [seed v1](rfc_test_lanes_v0_2_x_seed.md) (its Section 2
  evidence stands; its P1, P2 and P4 are withdrawn)
- Inputs: [Type 2 response](rfc_test_lanes_v0_2_x_response.md) (Codex),
  [response review](rfc_test_lanes_v0_2_x_response_review.md) with the
  maintainer's three decisions of 2026-12-02
- Binding inputs: the accepted testing-architecture synthesis
  (`rfc_testing_architecture_v0_2_0_2_synthesis.md`); Cut 29 decisions (4),
  (6), (10) and (11)

## 1. Question

The `fast` lane runs on every push and in CRAN mode. Today an undeclared
block is `fast`, a change that adds cost meets no limit, and the cost
surfaces at a release as a bound reset or a pruning cut (Cut 29: 306 s to
about 100 s locally, three days of work). How do we keep `fast` bounded as
features are added, without hiding which promises lose fast detection?

## 2. Decided (maintainer, 2026-12-02)

- **Two memberships.** `fast` and `review`, plus heavy protocols as named
  scripts; CRAN mode runs `fast`, as the synthesis's Section 2.2 binds. No
  `cran` subset.
- **Explicit profile, fail closed.** No block has an implicit profile.
- **The local reference ceiling binds; CI reports.** Hosted timing stays
  advisory; each change's cost is reported where it is made.

## 3. Proposal

**P1. Every block declares its profile.** The scanner fails closed when a
block has neither its own nor a file-level profile, instead of defaulting to
`fast` (`tests/test-control-plane.R`, `ledgr_test_scan_file`). In the
declared form, the profile becomes a field of the block's claim declaration,
`ledgr_test_claim(..., profile = "fast")`; the comment markers stay valid
for unconverted files and retire with them. Migration is mechanical: write
today's effective profile into every declaration once (the suite has about
457 markers and 7 file-level declarations today; every unmarked block is
`fast`).

**P2. Fast admission and demotion name the promise.** A change that admits a
block to `fast` states which failure condition the existing fast blocks miss.
A change that demotes one names the promise that moves, its surviving fast
detector if any, and the detection delay (push to nightly). Both appear in
the change report (P4) and are checked in the change's review. No quota by
rule group, claim or count.

**P3. One frozen ceiling that actually binds.**

- After Cut 29's authorized reset (decision 10), the ordinary hosted bound
  and the separate 105 s CRAN bound are frozen.
- The local reference ceiling becomes a gate: `tests/test-gates.yml` today
  calls it a "non-gating reference" while the CI workflow calls the local
  check the binding one. Seed v2 resolves that: the local reference run is
  binding. It runs with the registered one-run-plus-two-confirmation median
  protocol and a retained census, on the reference machine, at every cut
  close and before every release. Its ceiling is Cut 29's closing local
  median plus fixed headroom.
- Raising either ceiling needs a reasoned maintainer decision about feedback
  cost and lost coverage, recorded in the gate's basis. A slower measurement
  is not a reason.

**P4. A per-change cost report in CI (non-gating).** For each push and pull
request: the `fast` and `review` totals against their ceilings; blocks and
claims added, removed or moved between profiles; the ten largest per-block
timing deltas, compared only under matching conditions, with cold-cache
attribution flagged. It reads the census the runner already writes and the
base commit's census; no new timing service.

**P5. Review evidence before handoff.** A change that adds review-only
evidence, or changes behaviour that only review blocks protect, runs those
review blocks (the affected files, not the whole profile) before it is
handed off. Pull requests already run the full tier in CI; this closes the
gap for local agent work between pushes.

**P6. Shared setup is reviewed, not linted.** Decision 6's fixture rules and
exceptions stand. The change review checks fixture lifecycle; no comment
lint.

**Unchanged:** one runner, census reconciliation, claims view, declared form,
no `skip_on_cran`, optional-package skips only where the claim keeps an
executing non-optional detector.

## 4. Rejected, with reasons

| Option | Why not |
| --- | --- |
| A `cran` subset (seed v1 P1, P2) | Maintainer: CRAN runs the push set. A per-rule-group quota rewards narrow tests and underprices cached runs (response). |
| Review as the default profile (seed v1 P4) | A forgotten declaration silently moves a check to nightly; fail-closed declaration makes admission visible without a default. |
| A blocking hosted gate | Hosted variance exceeds the headroom (CI workflow comment); either noisy failures or headroom that hides growth. |
| Membership by measured time | Host-dependent and removes detectors without a decision. |
| `skip_on_cran` | Hidden membership; rejected by the synthesis. |
| A constructor or comment lint | Produces boilerplate reasons without proving safe reuse (response). |

## 5. Questions for the Synthesis

1. P1's form: a `profile` field in `ledgr_test_claim()`, or keep comment
   markers only and require one per block or per file?
2. P3's headroom for the local ceiling: a fixed number of seconds (as the
   hosted bound's 8.871 s) or a fixed share; and the reference machine's
   registered conditions (power plan, affinity, R version), which Cut 29's
   timing records already capture.
3. P4's base for deltas on a branch with several commits: the merge base,
   or the previous push.
4. P5's "affected review blocks": the review blocks of changed test files
   and of the claims a changed product file's tests declare, or a simpler
   rule.

## 6. Out of Scope

Product performance; the release-gate DAG (release-candidate CI RFC); the
heavy protocols; Cut 29's own close, which proceeds under decision 10.
Implementation is a small cut after Cut 29.
