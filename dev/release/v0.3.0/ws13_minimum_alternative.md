# WS13: a minimum-sufficient alternative

Role: proposal for the maintainer's consideration. Release lead, 2026-12-30.
Commissioned by `maintainer_instruction_ws13_minimum.md`. Decision 4 stays
open. This binds nothing, authorizes nothing, and assumes no amendment is
accepted. All hours and line counts are guesses.

Sources: the certification synthesis ("S",
`inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md`),
the accepted amendment ("A",
`inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md`),
the playbook ("L", `inst/design/release_ci_playbook.md`), the two workflows,
the draft `ws13_tooling_proposal.md` and the reuse assessment
`ws13_tooling_simplification.md`. Read on integration `7a1f1beeb`.

## Summary

- **Proposal:** keep every gate and every piece of evidence; build
  certification as a thin layer over the checks that exist; replace the
  publication workflow with a short procedure the maintainer runs, backed
  by one verification script and GitHub's own facilities.
- **Effort:** about 40 to 68 agent hours, 18 to 30 review hours and 5.5 to
  10 attended hours, against 82 to 144, 34.5 to 62.5 and 8.25 to 16.5 for
  the draft. Roughly half.
- **What the project then owns:** one new workflow file of about 130 lines,
  about 80 changed lines in the two existing workflows, and about 200 to
  300 lines of script. The draft: three new workflows and 500 to 850 lines
  of script.
- **Price:** four amendments to D9 to D12, about 45 to 60 attended minutes
  per release instead of the planned 30, and one publication step that
  cannot be rehearsed without a public effect (stated in section 5).
- **Not simplified:** the single build, the measured floor, the terminal
  evidence chain, the certificate that refuses a missing result, and the
  hard hash check before publication.
- **First decision needed:** whether to pursue this route. Part A is the
  same under every route and touches `DESCRIPTION`, so it is on the freeze
  path and should start first.

## 1. What is preserved

Nothing in section 1 of the instruction is weakened. By item:

| Requirement | How the alternative keeps it |
| --- | --- |
| Every gate (G0, G1, G2 with three legs, G3, G4, G6, G7, G9, G10, G11) | All run, as jobs of one certification run, each on the G0 tarball |
| Independent review and qualification | Unchanged: registration, cut review, close reviews, combined qualification |
| Dependency-floor verification | Part A unchanged in substance |
| Exact candidate and artifact integrity | One build; SHA-256 of tarball and site in the certificate; hard check before every use |
| Provenance, reproducibility, retention, invalidation | The six accepted conditions on terminal evidence kept; `release_evidence` convention kept |
| Terminal identity and LDG-3463 | Kept whole; see section 6 for the path count |
| Compute once, reuse evidence | One certificate per candidate; publication consumes it and rebuilds nothing |
| Maintainer authority over publication | The maintainer performs the publication himself |
| Protection against accidental publication | Ruleset on `main` and `v*`; agent commands that publish always ask |

## 2. Reuse inventory

"Reuse" means used as it is. "Adapt" means a small change to an existing
file. "New" means a file that does not exist today.

| Component of the draft | Verdict | What the alternative does |
| --- | --- | --- |
| **A. Floor** | | |
| Measured floors in `DESCRIPTION`, manifest regenerated | Adapt | Same substantive work on `manifest.csv` and `DESCRIPTION` |
| `restore_library.R` | Adapt, not new | A restore-only mode in `build_library.R`: install the committed versions from the recorded sources, never resolve |
| Installed-version verifier | Reuse | `verify.R` |
| Floor checks | Reuse | `run_floor_checks.R` (repaired by LDG-3462) |
| `measured-floor.yaml`, snapshot search file, separate coherence file | Drop | One floor job, called by certification and by the nightly schedule; resolver output saved with the qualification record |
| **B. Certification** | | |
| Lint, Ubuntu, R-floor, Windows, minimal-dependency, coverage jobs | Adapt | The job bodies in `R-CMD-check.yaml` become callable (`workflow_call`) and take a tarball; ordinary CI and certification call the same bodies |
| Debug-off leg | Adapt | One more matrix entry with `LEDGR_INTERNAL_DEBUG=0` |
| Debug comparison, coverage, article freshness, README check | Reuse | `tools/debug-comparison.R`, `tools/check-coverage.R`, `tools/render-vignettes-gfm.R`; `tools/check-readme-example.R` gains an archive argument |
| Site bundle | Adapt | The build job of `pkgdown.yaml`, called once |
| `certify.yaml` | New | About 130 lines: trigger, concurrency, G0, calls, G9, G10 |
| `terminal-evidence.R`, `registered-evidence.R` | Mostly reuse | G9 is a job of about 40 lines: three git checks (single parent, diff confined to the evidence path, manifest hashes), then the existing `check_terminal_record.R` and the existing record checkers |
| `certificate.R` and `certificate-schema.json` | Drop both | G10 is one job with `if: always()` that reads every gate's result from GitHub's `needs` context and writes one JSON file with a `schema_version` field; it fails when any result is missing or not a success |
| Retry driver and `retry-policy.md` | Drop | GitHub's "re-run failed jobs", once; the certificate records the attempt number; the rule goes into the playbook |
| Census files and checker | One-off | A set comparison run once at the cut, as S asks ("checked mechanically at the cut"), kept as cut evidence, not as a maintained tool |
| Evidence retention record | Drop the file | The evidence pack is attached to the GitHub Release; its hash is in the certificate |
| **C. Publication** | | |
| `publish.yaml` | Drop | A playbook section and one script, section 3 |
| `verify-publication.R` | New, small | `tools/publish-check.sh`, about 100 to 150 lines of `gh`, `git` and `sha256sum` |
| `rehearse-publication.R` and a disposable repository | Drop | The script's own `--dry-run` |
| Protected publication environment | Drop | See amendment 2 |
| Default-branch bootstrap and provenance check | Not needed | See amendment 1 |
| Ruleset on `main` and `v*` | Keep | One-time setting; verification in amendment 3 |
| Site deployment | Adapt | `pkgdown.yaml` gains one optional input, about 20 lines |
| Five publication record files | Drop | One publication record: the script's output, attached to the Release |

## 3. The architecture

**A. Floor.** As the instruction prefers. Regenerate the manifest against
the frozen `DESCRIPTION`, apply the measured floors, add the restore-only
mode, prove it on Ubuntu with R 4.6.0 and locally on Windows, with two
planted failures (one wrong installed version; one unavailable source,
reported as unavailable and blocking).

**B. Certification.** One run on one commit.

1. `certify.yaml` starts on a push to `cert/**` or by dispatch with the
   candidate SHA and the evidence SHA. It refuses a checkout that differs
   from the requested SHA.
2. G0 builds the tarball once, records its SHA-256 and uploads it.
3. Every check job downloads that tarball, verifies the hash and runs the
   same job body ordinary CI runs.
4. G9 verifies the terminal evidence commit and the registered records with
   the checkers that exist.
5. G10 writes `certificate.json` (commit, version, both hashes, the evidence
   SHA, each gate's result, run and attempt, each job's session record) and
   a status table in the run summary. A skipped or missing gate is a
   failure.
6. Optional and cheap: GitHub's artifact attestation on the tarball
   (`actions/attest-build-provenance`), so that `gh attestation verify`
   later proves which workflow run and commit produced those bytes. It adds
   to the hash check and does not replace it.

**C. Publication.** The maintainer runs it. About 45 to 60 minutes.

1. Read the G10 table of the certification run.
2. `tools/publish-check.sh <run-id> <version>`: downloads certificate,
   tarball and site bundle from that run; refuses a run that is not this
   repository's successful certification of the candidate; recomputes both
   hashes and stops on any difference; checks that `main` can fast-forward
   to the candidate and that the tag does not exist; compares the live
   ruleset with the recorded one; prints the four commands below with the
   values filled in. It changes nothing.
3. `git push origin <sha>:refs/heads/main` (an ordinary push: anything
   other than a fast-forward is refused by git and by the ruleset).
4. `git push origin <sha>:refs/tags/vX.Y.Z` (creation; the ruleset refuses
   an update).
5. `gh workflow run pkgdown.yaml --ref main -f certified_run=<run-id> -f
   site_sha256=<hash>`: the workflow downloads the certified bundle instead
   of building, stops if the hash differs, and deploys it.
6. `gh release create vX.Y.Z --verify-tag` with tarball, certificate,
   evidence pack and the publication record attached.
7. Smoke check: install the released tarball in a clean library and run
   the README example; compare the served site with the bundle.

**One-time settings (owner):** the ruleset; `ask` rules for the commands of
steps 3 to 6 in the agent clients; optionally a required reviewer on the
existing `github-pages` environment, which puts GitHub's own pause on the
one step that runs in Actions.

**Recurring per release:** steps 1 to 7, and a manifest refresh when
dependencies changed.

**Where automation remains, and why:**

| Automated | Why it must be |
| --- | --- |
| The certification run | The gates need clean hosted machines on two operating systems and must all consume one build; that cannot be done by hand reproducibly |
| G10 | A human reading ten job pages can miss a skipped job; a job that fails on a missing result cannot |
| The hash check in `publish-check.sh` and in the site deployment | "Artifact bytes disagree with the certificate" must stop the release (S, D8); a visual comparison of digests is not a stop |
| The site deployment | GitHub Pages deploys only from a workflow run under the current setting; changing the Pages source would be a larger change than 20 lines |

## 4. Amendments this route needs

None is assumed accepted. "Saved" is agent plus review hours, a guess.

**Amendment 1: D9, publication workflow, bootstrap and provenance.**
- *Accepted:* "One `workflow_dispatch` workflow; input = the certification
  run ID" performs download, verification, fast-forward, tag, site
  deployment and Release (S:213-229); it must exist on the default branch
  first and prove it is the candidate's own publisher (S:235-254).
- *Guarantee:* the public bytes are the certified bytes; only a successful
  certificate of this candidate can be published; `main` only moves
  forward; a tag is never moved; durable copies exist.
- *Replacement:* the procedure of section 3C.
- *Guarantee kept?* Preserved for bytes, certificate, refs and durable
  copies: the same checks run, in a script instead of a job. The bootstrap
  and provenance requirements fall away rather than being weakened: no
  publisher lives on the default branch, and the one workflow that runs
  (site deployment) runs from `main` after the fast-forward, so it is the
  candidate's own file by construction. **Changed:** the publication is no
  longer one Actions run with one log; the script's output is the record.
- *Residual risk:* the maintainer can stop between steps (for example a
  tag without a Release). Each step is idempotent or refusing, and the
  playbook states how to resume. A hand-typed command could differ from the
  printed one; the smoke check and the Release hashes would show it.
- *Saved:* about 25 to 40 hours, and a workflow nobody runs between
  releases.
- *Also amended:* the contract sentence of S section 4, to "a release tag
  is valid when it names a commit with a successful certificate and was
  created under the publication procedure, with the publication record
  attached to its Release".

**Amendment 2: D10, the protected environment.**
- *Accepted:* "The publication job runs in a protected environment whose
  required reviewer is the maintainer"; agent commands that approve, push a
  tag or create a release "always ask" (S:256-278).
- *Guarantee:* "a release happens only by the maintainer's conscious act"
  (S:67-70). S calls it "process enforcement, not a security boundary".
- *Replacement:* the maintainer runs steps 3 to 6 himself or confirms each
  in an agent's prompt. The `ask` rules stay and gain the push to `main`
  and the site dispatch.
- *Guarantee kept?* Preserved in intent; the mechanism changes from a pause
  on GitHub's side to the act itself plus the prompt rules. With the
  optional reviewer on `github-pages`, one GitHub-side pause remains.
- *Residual risk:* an agent with the maintainer's token and a removed
  `ask` rule could push a tag. The accepted design has the same exposure
  ("not by a required check on `main`", S:287-288).
- *Saved:* about 3 to 5 hours and one environment to keep configured.

**Amendment 3: D11, verification of the ruleset.**
- *Accepted:* six outcomes "verified once at setup" against the named
  configuration; the publisher compares the live ruleset before mutating
  refs (S:280-288, 332-336).
- *Guarantee:* the protection is known to work and has not silently
  changed.
- *Replacement:* the ruleset is kept whole. The six outcomes are verified
  once on probe names added to the same ruleset for the test
  (`refs/heads/ruleset-probe`, `refs/tags/probe-v*`) and then removed. The
  live comparison moves into `publish-check.sh`.
- *Guarantee kept?* Preserved for the rules. **Changed:** the refusals are
  shown on probe names, not on `main` and a real `v*` tag. The two
  permitted outcomes are then also observed on the real refs at each
  publication. Without a disposable repository the only other way is to
  try a force-push on `main`, which I do not recommend.
- *Residual risk:* a pattern error that protects the probe names and not
  the real ones. The live comparison of the recorded patterns bounds it.
- *Saved:* the disposable repository and its mirrored settings, about 4 to
  8 hours.

**Amendment 4: D12, the rehearsal.**
- *Accepted:* "one complete rehearsal" including "a non-public publication
  dry run", tamper rejection, the prompt boundary, the bootstrap and a
  failing gate, with timing measurements (S:290-299, 344-353).
- *Guarantee:* the release path is known to work before it is needed.
- *Replacement:* (a) one real certification run on a `cert/rehearsal`
  branch, with all measurements; (b) one run with a planted failing gate:
  one red row, siblings complete, G10 refuses; (c) `publish-check.sh
  --dry-run` against the rehearsal run: a foreign run, an unsuccessful run
  and an altered tarball are each refused, and the commands are printed;
  (d) the prompt check: an agent's publishing command stops at the prompt,
  and does not when the rule is removed.
- *Guarantee kept?* Preserved for certification, refusals, prompts and
  measurements. The bootstrap item falls away with amendment 1. **Lost:**
  the deployment of a certified site bundle (step 5) is not exercised
  before the first real release, because it can only run on `main` and its
  effect is public. S itself allows recording "the exact ... mutations it
  would request" instead of performing them (S:348-349).
- *Residual risk:* step 5 fails on release day. The tag and the Release
  are then already valid and complete; the site is late until the step is
  fixed and repeated. The fallback is the site build the playbook uses
  today, recorded as a deviation.
- *Saved:* about 10 to 15 hours and the rehearsal script.

## 5. Side by side

| | Draft (A+B+C) | Minimum-sufficient |
| --- | --- | --- |
| Agent hours | 82 to 144 | 40 to 68 (A 8 to 14, B 24 to 40, C 8 to 14) |
| Independent review hours | 34.5 to 62.5 | 18 to 30 |
| Attended maintainer hours, one-time | 8.25 to 16.5 | 5.5 to 10 |
| Total | 125 to 223 | 63.5 to 108 |
| New workflow files | 3 | 1 |
| Workflow lines owned afterwards (354 today) | 690 to 890 | about 500 to 580 |
| Script lines added | 500 to 850 | about 200 to 300, plus a one-off census comparison |
| New record and schema files to keep current | about 10 | 1 (the playbook section) |
| One-time owner settings | Ruleset, publication environment, Pages policy, client rules, disposable repository | Ruleset, client rules; optional reviewer on `github-pages` |
| Attended time per release | 30 minutes planned | 45 to 60 minutes |
| Breaks silently when | The rehearsal helper drifts from the publisher; two inventories or two schemas diverge | `gh` changes an option the script uses (it then stops, it does not publish wrongly) |
| Gates and evidence | All | All, identical |
| Certified bytes are the published bytes | Yes, checked in a job | Yes, checked in a script and in the site workflow |
| Publication is one logged run | Yes | No; a publication record instead |
| GitHub-side approval pause | Yes | Only with the optional `github-pages` reviewer |
| Full publication rehearsed before first use | Yes, on a disposable repository | All but the site deployment |
| Amendments needed | None | Four (section 4), plus the path wording (section 6) |
| Product freeze | Unaffected; part A must land before it | The same |
| Publication forecast (January 11 to 12) | At risk by about four to seven days | Holds if work starts by about January 2 |

The forecast rows are estimates from the hours at the rate the other
workstreams have run this week; the forecast of 29 December priced neither
route.

## 6. The eight and the 25 terminal identity paths

- A names "the eight approved paths" twice (lines 175 and 185). Its text is
  draft revision 2 of 28 December, accepted verbatim on 29 December.
- The register's LDG-3463, the same day, records the maintainer's widening
  "from eight to all 25 identity paths observed in the LDG-3462 diagnostic
  run". The rehearsal on the Cut 64 candidate found the same 25
  (`identity_rehearsal_cut64.md`).
- So the amendment's count is stale; nothing is in dispute about content.

**Proposed reconciliation:** in both places replace "the eight approved
paths" with "the paths approved in the accepted LDG-3463 transition
record". No document other than that record then carries a count. The
record stays the single authority, with its own independent review and the
maintainer's acceptance, as condition 6 requires. The constructor's refusals
are unchanged in kind: anything outside the record's paths refuses.

## 7. Where simplifying would be a false economy

1. **The single build.** Every later hash rests on it. A job that rebuilds
   "the same" tarball breaks the chain without failing.
2. **G3 with exact restore and the verifier.** A floor that is declared and
   not installed is the failure this gate exists for.
3. **The terminal evidence chain** from the two local clones through G9
   into the certificate, with LDG-3463 accepted separately.
4. **G10 as a job that fails on a missing result.** This is the cheapest
   component and the one that makes the rest trustworthy.
5. **The hard hash check before publication,** in a script and not by eye.
6. **The planted failures,** each run once at the cut. A gate that has
   never been seen failing is not evidence.
7. **The ruleset.** It is native, costs nothing to keep and is the only
   protection that does not depend on anyone's attention.

## 8. Recommendation

Pursue the minimum-sufficient route, with one order of work:

1. Part A first, under every route. It changes `DESCRIPTION` and must be
   qualified before the freeze.
2. Part B next, beside the product work.
3. Part C last and smallest; the four amendments are needed only for it.

If amendment 1 is not acceptable, the next-best form keeps a publication
workflow reduced to the same script run inside one job, at about 15 to 25
more hours and the bootstrap problem back.

## 9. Not verified

- GitHub behaviour this rests on, taken from general knowledge and not
  tested here: artifacts of successful jobs survive "re-run failed jobs";
  one run can download another run's artifacts by run ID; an artifact
  attestation can be verified with `gh attestation verify`; the rulesets
  API returns the configuration in a comparable form; Pages accepts a
  bundle that the deploying run downloaded and uploaded again unchanged.
  The rehearsal settles the first four. The last is the residual risk of
  amendment 4.
- The hour figures. Planted failures and reviews dominate them, not the
  lines of YAML.
- The live repository settings (Pages policy, existing rulesets).

## 10. Decisions for the maintainer

1. Pursue this route, or the draft, or the draft simplified without
   amendments (`ws13_tooling_simplification.md`, size i: about 91 to 154
   hours in total)?
2. Each of amendments 1 to 4: accept, change or reject.
3. The path wording of section 6.
4. Whether the `github-pages` environment gets a required reviewer.
5. Whether part A may be put through the normal process now (brief,
   independent cut review, registration), ahead of B and C.
