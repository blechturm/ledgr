# Test lanes: Type 1 final review

Reviewer: Claude (clean context; wrote none of this cycle's documents).
Mode: Type 1, under a brief drafted by the seed author (provisional until the
maintainer accepts it).
Reviewed: `inst/design/rfc/rfc_test_lanes_v0_2_x_synthesis.md` in `rfc-lanes`
at `577cc56e`.

## Verdict: PASS_WITH_PATCHES

The synthesis records all three maintainer decisions of 2026-12-02 correctly.
It supersedes the old rules explicitly (the implicit `fast` default in
testing-architecture 2.1, and D2's registered-host timing authority). Every
code citation I checked holds. One claim is false: that extending the review
step to pull requests gives a merge backstop. This repository merges cuts
without pull requests. Four smaller patches follow. None of them reopens the
design.

## How I checked the inputs

- **Code is the same in all three places.** The cited files are identical at
  `68756f43`, at `rfc-lanes` HEAD and at the current Cut 29 integration head
  (`l98-int` `063cc915`). So the citations also hold on the tree the
  implementation will start from. Files checked: `tests/test-control-plane.R`,
  `tools/run-test-profile.R`, `tools/check-test-gate.R`, `tests/test-gates.yml`,
  `tests/README.md`, `tools/check-coverage.R`, `tests/testthat.R` and the
  workflow.
- **Citations verified:**
  - `test-control-plane.R`: `:208` (no `profile` argument), `:376` (implicit
    `fast`), `:641` (detecting blocks must match the promised profile),
    `:813-825` (the runner clock) and `:834-835` (coverage relaxes the
    all-skipped check).
  - `run-test-profile.R:57`: `load_all`.
  - `test-gates.yml:6`: "non-gating".
  - `check-test-gate.R:20`: fast only, so there is no review ceiling.
  - `check-test-gate.R:44`: the required columns include no host conditions.
  - `check-coverage.R:80`: coverage runs `fast,review`.
  - `R-CMD-check.yaml:259-260`: review runs nightly and at tags only.
  - The workflow's design-only push filter: `:68-87`.
- **The "installed-package method" exists.** Cut 29 decision 10 uses it
  (`dev/test_cut/local_times.R`). It calls the same
  `ledgr_test_run_profile()` with `load_package = "installed"` and debug 0, so
  the synthesis's "existing runner clock" and "installed-package method" fit
  together. The Cut 29 driver records one fast run, not three. The synthesis
  already plans for that case ("If its close records lack these...", lines
  96-98).
- **The reference-host conditions match the manual.**
  `benchmark_methodology.qmd:188-214` gives the same i9-12900K, High
  performance plan and 0xFFFF affinity.
- **Seed v2's marker count comes from the integration tree.** Seed v2 says
  "about 457 markers and 7 file-level declarations". That matches `l98-int`
  (444 block and 6 file markers, plus fixture strings). It does not match
  `rfc-lanes` (588 and 54). The synthesis does not repeat the number, so no
  patch is needed.

## Findings

1. **The pull-request "merge backstop" does not exist for cut work**
   (synthesis:158-165).
   - The synthesis says that running review on pull requests "supplies the
     intended merge backstop".
   - In this repository, cuts reach `release/v0.2.3` by local merges and
     branch pushes, not pull requests. Examples: `72d633bf`, `3e9c7c87`,
     `48a68e7c`. All seven "Merge pull request" commits merge a release branch
     into main.
   - A push to the release branch gets the quick tier
     (`R-CMD-check.yaml:58-66`).
   - The nightly schedule tests the default branch. `origin/main` is still at
     `53e16488` (v0.2.2 close).
   - So before the release tag, no CI run executes review on cut work. The
     proposed change would not alter that.
   - The correction of seed v2 / response review ("PRs already run the full
     tier") is right. Only the remedy's premise is wrong.

   Patch: replace "This supplies the intended merge backstop; local
   affected-file evidence still precedes handoff." with:

   > This covers pull requests, which this repository opens only to merge a
   > release branch into main. Cut work reaches the release branch by branch
   > pushes (quick tier, `R-CMD-check.yaml:58-66`), and the scheduled run tests
   > the default branch, so before the release tag no CI run executes review on
   > cut work. For cut work the local affected-file evidence above is the
   > pre-handoff check; whether a cut close also runs the whole review profile
   > is maintainer decision M2.

   Then add M2 to Section 5 and change "This is the only unresolved..." (line
   174) to name M1 and M2. If the maintainer prefers not to add M2, delete the
   last clause of the patch and keep the factual part.

2. **The routing should cite the macro plan** (synthesis:22-23, 176-177).
   - The synthesis says "one small workstream after Cut 29" and "cut one
     control-plane workstream after Cut 29".
   - Macro plan revision 19 (`macro_plan.md:75-78`, `:1635-1659`) already
     routes it. The WS14a governance chore becomes a governance cut that also
     implements this synthesis. It comes after the product cleanup cut and
     before WS14. If the synthesis is not accepted by then, the cut has a
     fallback.
   - The macro plan owns order within the release (`rfc_cycle.md:21-23`).

   Patch, line 22-23: "in the governance cut that the v0.2.3 macro plan routes
   (revision 19, WS14a: after the product cleanup cut, before WS14)". Patch,
   line 176-177: "implement it in that governance cut; `tickets.yml` alone
   assigns its tickets and order".

3. **Which values the `profile` field takes is not stated** (synthesis:41-52,
   16-20).
   - The suite has a third profile token today: `heavy_protocol`
     (`tests/test-control-plane.R:8-10`).
   - It is used heavily: 161 block markers and 6 file markers at `68756f43`,
     65 and 1 on `l98-int`, and `promised_profile: "heavy_protocol"` claims in
     `tests/claims.yml`. It runs through `tools/run-heavy-protocol.R`.
   - "Migration writes each block's current effective profile" therefore
     writes `heavy_protocol` too. Next to "two memberships", that is easy to
     misread as either a third membership or a refused token.

   Patch, after the first sentence of Section 2 (line 42): "The field takes
   the existing tokens (`tests/test-control-plane.R:8-10`): `fast` and
   `review`, the two ordinary memberships, and `heavy_protocol`, which stays
   outside ordinary membership and runs only through its named protocol
   (`tools/run-heavy-protocol.R`)."

4. **"The cut's registered integration branch" names a registry that does not
   exist** (synthesis:122-123). Nothing in `tickets.yml` or the workflow
   registers one. Cut 29 decision 12 names the target branch only in prose.

   Patch: "the release branch the cut merges into (today `release/v0.2.3`)".

5. **Two small wording fixes.**
   - "This is the only unresolved Section 5 decision" (line 174) reads as this
     synthesis's own Section 5. Patch: "seed v2 Section 5 question".
   - `rfc_cycle.md:247-249` puts final-review patches in place "with the
     revision note updated". The synthesis has no revision history. Add one
     when applying these patches.

## Consistency checks that passed

- **Decision 1 (CRAN runs the push set):** lines 17-20. This matches
  `tests/testthat.R:19-24`, which defaults to `fast`.
- **Decision 2 (explicit profile, missing fails closed):** lines 41-57. The
  existing converted-file rule makes every converted block carry exactly one
  `ledgr_test_claim()` as its first statement (`test-control-plane.R:279-300`).
  So the profile field has exactly one home per block.
- **Decision 3 (local ceiling binds, CI reports):** lines 76-117. This also
  makes the 105 s isolated-CRAN bound advisory, because it is a hosted clock.
  That fits decision 1's "CRAN time is bounded by bounding fast".
- **Seed v2 P2, P4, P6 and the optional-package rule** are carried forward.
  The P4 qualification is correct: there is no review ceiling.
- **Cut 29 decisions 6, 10 and 11** are cited for what they say.
- **The `tests/README.md` sixty-line limit** comes from
  `rfc_testing_architecture_v0_2_0_2_synthesis.md:98`. The file is 51 lines
  today.
- **No design concern found.** No `NEEDS_TYPE_2`.
