# RFC Seed: Test Lanes That Do Not Grow With Features

- Status: Seed v1. Type 2 response by Codex is next.
- Author: Claude
- Date: 2026-12-02
- Target window: the release after v0.2.3's Cut 29 (test governance; the
  WS14a governance rules the macro plan routed on 2026-11-30)
- Baseline reviewed: Cut 29 integration branch `l98-int` at `b4d4a680`
  (LDG-3298 rounds 1 and 2; not yet landed on `cut29-tests`)
- Evidence: the Cut 29 records (`dev/test_cut/evidence/ldg3294/`,
  `ldg3297/`, `dev/test_cut/ldg3298/`), the quiet-host censuses of the
  integrated suite (`C:/Users/maxth/ledgr-wt/l98-out/verify1/`, `verify2/`;
  copied into LDG-3298's evidence when it lands), `tests/test-gates.yml`
- Binding inputs: the accepted testing-architecture synthesis
  (`rfc_testing_architecture_v0_2_0_2_synthesis.md`), the Cut 29 entry's
  decisions (4) form, (6) fixtures, (10) speed and (11) budgets

## 1. Question and Boundary

The `fast` lane runs on every push, and it is also exactly what CRAN runs.
New features add blocks, and the default profile is `fast`, so the lane grows
with the feature count. No change has to decide anything when it adds cost;
the cost surfaces later, as a bound reset or as a pruning cut. How should
lane membership be governed so that push and CRAN time stay bounded as the
package grows?

**In scope:** lane memberships, their ceilings and how the ceilings are
enforced, the admission rule for the cheapest lanes, what the control plane
checks and reports, and how CRAN mode selects its blocks.

**Unchanged:** one runner; the census reconciliation; the claims view and
the declared form (decision 4); the fixture lifecycle (decision 6); heavy
protocols as named scripts; no `skip_on_cran`.

## 2. Evidence

**The lane grew about fourfold between two governance decisions.**

| When | Fast lane | Bound |
| --- | --- | --- |
| Synthesis, 2026-09-21 | 70.8 s candidate | 90 s, called a hard ceiling (D2) |
| Workstream 19 record | 79.5 s local, 103 s hosted | reset to 112 s (median plus 8.871 s) |
| Cut 29 start (`48a68e7c`) | 306 s local, 417 s hosted, 647 blocks | 112 s, failing |
| Cut 29 after LDG-3298 round 2 | 99.5 s local, 360 blocks | 112 s, likely over hosted |

The "hard ceiling" was reset upward once, then failed for months: a ceiling
that is reset to the measurement is a record, not a limit.

**The cost is spread thin.** In the final census, 24 blocks over 1 s take
35.7 s; the median block takes 0.1 s. Most of a block's cost is building its
own snapshot (about 0.2 s against about 0.05 s for a shared fixture copy;
LDG-3298 round 2, bundle N4, measured 2.9 s saved by sharing on nine blocks).

**Claims do not bound the lane.** The declared form gives most blocks their
own claim. In the final suite, 353 fast claims have 353 cheapest detectors
taking 97.8 s, so "one detector per claim" would remove only 7 blocks
(1.6 s). Claims grow with features as tests do.

**Contract rule groups do.** contracts.md has 82 anchored rule groups; the
fast lane covers 64. Cheapest fast detector per rule group:

| Selection | Blocks | Local s |
| --- | --- | --- |
| one per rule group | 64 | 9.0 |
| one per rule group and oracle kind (reference, invariant, negative) | 126 | 26.0 |
| three per rule group | 161 | 24.2 |

A rule group changes only when contracts.md changes, which already needs a
decision. A lane keyed to rule groups grows with the contract, not with
tests.

## 3. Proposal

**P1. Three memberships, one runner.** `cran` is a declared subset of
`fast`; `review` stays. CRAN mode runs `cran`; pushes run `fast`, which
includes `cran`; nightly and release run `review`. This reopens the
synthesis's rejection of "CRAN as separate membership" (Section 5, from seed
v2). The rejection assumed `fast` stayed a small canonical core; the record
above shows that assumption failed. It keeps what the rejection protected:
one runner, one profile authority per block, no `skip_on_cran`, a reconciled
census in every mode.

**P2. The `cran` admission rule.** For each contract rule group and each
oracle kind, at most one `cran` block: the cheapest that detects the group's
smallest violation for that kind. Offline, no Suggests package, no workers, no
durable run unless the rule is about durability. Estimated today: about 126
blocks, about 26 s local.

**P3. Fixed ceilings, enforced on the change.** Each lane has a ceiling in
`tests/test-gates.yml`: for example `cran` 45 s local, `fast` 90 s local
(hosted bounds derived once by measured ratio). CI fails a change that takes
a lane over its ceiling. The change itself then does one of:

- make something cheaper (share a fixture, shrink an input);
- demote a block whose rule group keeps another detector in that lane;
- carry a maintainer decision that raises the ceiling, with its reason.

Raising a ceiling is a decision recorded in `test-gates.yml`'s basis, never a
re-measurement.

**P4. New blocks default to `review`.** A block enters `fast` or `cran` by a
declaration the control plane checks against P2 and P3. Today's default
(`fast`) is the mechanism of growth; flipping it makes admission a decision
in the change that adds the test.

**P5. Cost is visible per change.** The census already records seconds per
block. CI reports, per change, the lane totals against their ceilings and
the ten largest per-block deltas. The control plane reports `cran` coverage:
rule groups without a `cran` detector, and groups with more than one per
kind.

**P6. Sharing is the default path.** A block that builds its own snapshot or
run states why (decision 6 already says so for fixtures); a lint flags fast
blocks that call a snapshot constructor without a stated reason.

## 4. Alternatives

- **A. One lane, pruned per release (status quo).** Rejected: Cut 29 shows
  the cost, about three days of agent work and several maintainer decisions
  to recover from 306 s to about 100 s.
- **B. Membership by measured time** (a block over 1 s moves itself to
  review). Rejected: host-dependent, flaky at the edge, and it removes the
  only cheap detector of a rule group without a decision.
- **C. `skip_on_cran` for slow blocks.** Rejected by the synthesis: hidden
  membership the census cannot reconcile.
- **D. Ceilings only, no `cran` tier.** Keeps CRAN time tied to push time;
  every push-lane addition then spends CRAN's budget too.

## 5. Questions for the Response

1. The ceilings: values, local or hosted reference, and how the hosted
   bound follows from the local one without re-basing on each measurement.
2. P2's unit: rule group times oracle kind, or rule group only, or a named
   list of "release-critical" groups. What about groups no cheap block can
   detect (durability, workers)?
3. Suggests packages (TTR): may a `cran` block skip when the package is
   absent if another `cran` block covers the group, or must the group's
   `cran` detector be package-free?
4. P4's default flip: does it fight the declared form (decision 4), or
   should `fast` require the claim's rule group to have headroom instead?
5. Migration: select the initial `cran` set mechanically from the census
   (cheapest per group and kind), then review it once; who owns the review?
6. Does `fast` keep a ceiling of its own, or only `cran` plus a soft push
   budget?

## 6. Out of Scope

The fault-check machinery (Cut 29's one-off runs), the heavy protocols, the
release-gate DAG (the release-candidate CI RFC owns it), and any product
performance work.
