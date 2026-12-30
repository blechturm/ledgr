# WS13: a minimum-sufficient alternative

Role: proposal for the maintainer's consideration. Release lead, 2026-12-30,
revision 3. Commissioned by `maintainer_instruction_ws13_minimum.md`.
Decision 4 stays open. This binds nothing, authorizes nothing, and assumes
no amendment is accepted. All hours and line counts are guesses.

**Standing of this revision.** Two independent checks (fresh Codex
sessions, read-only) returned NOT SOUND, on revision 1 and on revision 2.
Revision 3 applies the second check's four corrections and changes the
recommendation because of them. It has not been checked a third time: a
third round is the maintainer's to order. Section 10 gives the account.

Sources: the certification synthesis ("S",
`inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md`),
the accepted amendment ("A",
`inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md`),
the playbook ("L", `inst/design/release_ci_playbook.md`), the two
workflows, the draft `ws13_tooling_proposal.md` and the reuse assessment
`ws13_tooling_simplification.md`. Read on integration `7a1f1beeb`.

## Summary

- **The saving is in reuse, and it needs no amendment.** Building floor
  and certification on the checks, scripts and workflows that exist, and
  dropping the draft's extra files, takes about 91 to 154 hours in total
  against 125 to 223. Nothing accepted is given up.
- **Manual publication is close to a false economy.** It saves about 7 to
  18 further hours. It costs two accepted guarantees (GitHub's pause before
  any write; GitHub as the executor) and needs three amendments. Both
  checks found that each attempt to keep the guarantees by hand added
  specification back.
- **What does simplify publication:** one script that holds all of its
  logic, used unchanged as the rehearsal. Whether the maintainer runs it
  or a 40-line protected workflow runs it is then a small, separable
  choice.
- **Recommendation:** reuse-first for floor and certification; the
  publication script inside one thin protected workflow. No amendment to
  D9 or D10. Section 7.
- **Not simplified:** the single build, the measured floor, the terminal
  evidence chain, a certificate that validates its fields, the hard hash
  check, the planted failures, the ruleset.

## 1. Rule of reading

Every clause of S and A stands as written unless section 4 or 5 names it.
This document describes mechanisms; where it does not mention a clause,
the clause is kept, and the cut's census must show its owner as S requires.
That includes D5 and D6 in full, A's rows 12 to 29, the registered local
records (H1, rule 5, golden roots, Sharadar, the conditional WSL gate), the
conditional win-builder rule, the second-host portability rehearsal, T5
and T8.

## 2. Reuse inventory

"Reuse": used as it is. "Adapt": a change to an existing file. "New": a
file that does not exist today. The first check opened each file; its
corrections are in the last column.

| Component of the draft | Verdict | In the alternative | Size of the change |
| --- | --- | --- | --- |
| **A. Floor** | | | |
| Floors in `DESCRIPTION`, manifest regenerated | Adapt | The same substantive work | Edits small; re-resolving and qualifying the frozen graph is the work |
| `restore_library.R` | Adapt | A restore path in `build_library.R` that installs the committed versions from the recorded sources and never resolves | Not small: today the script resolves, rewrites its files and installs by name |
| Installed-version verifier | Reuse | `verify.R` | None |
| Floor checks | Adapt | `run_floor_checks.R`, archive only | Small |
| `measured-floor.yaml`, snapshot search file, separate coherence file | Drop | One floor job, called by certification and by the nightly schedule beside the existing matrix | |
| **B. Certification** | | | |
| Lint, Ubuntu, R-floor, Windows, minimal, coverage lanes | Adapt | One definition of each lane for ordinary CI and certification, taking the G0 tarball | Not small: today's jobs hang on the event planner, build their own tarballs and run coverage inline |
| Debug-off leg, debug comparison, article freshness | Reuse | `tools/debug-comparison.R`, `tools/render-vignettes-gfm.R` | One matrix entry |
| README cold start | Adapt | `tools/check-readme-example.R` with an archive install | Small; `README.Rmd` comes from the checkout |
| Coverage | Reuse | `tools/check-coverage.R`, own job, unpacked G0 source | Small |
| Site bundle | Adapt | The build steps of `pkgdown.yaml`, once | Small |
| `certify.yaml` | New | Trigger, SHA-keyed concurrency, G0, lanes, G9, G10 | About 150 lines |
| Per-job records | New, small | One shared script each job runs last: gate, class, owner, SHA, tarball hash, command, environment manifest, outcome, duration | About 40 lines |
| `terminal-evidence.R`, `registered-evidence.R` | One adapter | One G9 script around the existing terminal functions and record checkers | Not small; the same under every route; waits for LDG-3463's constructor |
| `certificate.R` and `certificate-schema.json` | One script, no schema file | G10 reads the per-job records against the gate list and the run's job list from GitHub's API (conclusions and log links), checks every required field of D1 and D7, writes one JSON with a schema version | About 100 to 150 lines |
| Retry driver and `retry-policy.md` | Drop the driver | GitHub's "re-run failed jobs"; the transient class is recorded before the rerun; G10 binds both attempts and refuses a rerun without that record, a deterministic failure retried, and a second occurrence | Rule in the playbook |
| Census files and checker | One-off | The independent inventory and set comparison of S section 5 item 1, run at the cut, kept as cut evidence | Not a maintained tool |
| **C. Publication** | | | |
| `publish.yaml`, `verify-publication.R`, `rehearse-publication.R` | One script, thin workflow | `tools/publish.sh` holds the logic; `publish.yaml` is a dispatch, the protected environment and one call. `--dry-run` is the rehearsal | Script about 200 to 280 lines; workflow about 40 |
| Disposable repository | Drop | Section 4 | |
| Ruleset on `main` and `v*` | Keep | One-time setting, plus write-once `evidence/**` refs | |
| Site deployment | Adapt | `pkgdown.yaml`: dispatch only, with an input for the certified bundle | Not small: cross-run download, unchanged transfer, digest check in the deploying run. The least certain item; section 8 |
| Five publication record files | One | The script's log, attached to the Release | |

G10 cannot see a lane whose runner was lost, because that lane wrote no
record. It therefore reads the job list from the API as well: a job
without a record is an infrastructure failure or unavailable, and only a
conditional gate with a recorded reason may be absent.

## 3. The architecture

**A. Floor.** Regenerate the manifest against the frozen `DESCRIPTION`,
apply the measured floors, add the restore path, prove it on Ubuntu with
R 4.6.0 and locally on Windows. Registered witnesses: a wrong installed
version fails G3; an unavailable source is reported as unavailable and
blocks.

**B. Certification.** One run on one commit. A candidate may have more
than one certificate; publication names one by its run ID.

1. `certify.yaml` starts on a push to `cert/**` or by dispatch with the
   candidate SHA and the evidence SHA. No path filter. It refuses a
   checkout that differs from the requested SHA.
2. G0 runs `R CMD build` once, on the normal path that builds vignettes,
   records the SHA-256 and uploads the tarball.
3. Every lane downloads that tarball, verifies the hash, runs in a clean
   job and writes its record. Lanes do not cancel each other.
4. G9 verifies the terminal evidence as A section 2.3 lists it, item for
   item, and the registered records with their own checkers.
5. G10 writes `certificate.json` and the status table with S's failure
   classes, and fails on anything missing or incomplete.

**Terminal evidence before the run** (A's six conditions): the two local
clones and their checks as A lists them; the complete pack screened for
local paths, credentials and private data before any push; pushed once as
`evidence/v0.3.0-<n>`, protected from update and deletion through closeout;
attached to the Release afterwards for retrieval by hash; locally verified
build facts kept apart from G9's own checks in the certificate.

**C. Publication.** One script, `tools/publish.sh <run-id> <version>`:

1. **Verifies, changing nothing.** The run is this repository's
   certification workflow at the candidate SHA; the named attempt
   succeeded and G10 passed. The downloaded certificate names that same
   repository, workflow, run, attempt, candidate and version, and carries
   every terminal binding; anything missing refuses. Tarball, site bundle
   and evidence pack match the certificate's hashes. `main` can
   fast-forward. The tag does not exist. The live ruleset equals the
   recorded one. The site workflow on the dispatch ref is the candidate's
   own file and the Pages policy admits that ref. All refs are read and
   written by full name. It records the current refs, Releases and Pages
   deployment.
2. **`--dry-run` stops here.** It writes the exact requests it would make,
   compares the production inventory again, and fails if it changed or if
   a request or a measurement is missing.
3. **Writes:** fast-forward `main`; create the tag; create the Release
   with tarball, certificate, evidence pack and curated notes; dispatch
   the site deployment with the bundle's run ID and hash. The deploying
   run verifies the bundle and uploads it unchanged before it deploys.
4. **Reads back:** remote refs, the Release assets' hashes, the
   deployment's SHA, the served site against the bundle; a clean install
   of the released tarball and the README example. It writes the
   publication record with the URLs and hashes for closeout.

An interrupted publication is resumed only with the log of the interrupted
run, which names what was written. A tag or Release found without that log
stops the script for the maintainer's disposition. No step repairs by
rebuilding.

**Who runs the script** is the one open design choice:

| | Thin protected workflow (recommended) | The maintainer, locally |
| --- | --- | --- |
| How | `publish.yaml`: dispatch with the run ID, the protected environment, one call of the script | The same script from a checkout of the candidate, after a typed confirmation |
| D9 and D10 | Met as accepted | Amendments 1 and 2 |
| Extra work | About 8 to 15 hours: the workflow, the environment, the bootstrap of S D9 and its provenance check | None |
| Owned afterwards | A 40-line workflow and one environment; a workflow-only commit on `main` whenever the publisher changes | Nothing beyond the script |
| Per release, attended | About 30 minutes | About 45 to 60 minutes |

**One-time settings (owner):** the ruleset; the publication environment
(workflow route); `ask` rules in the agent clients for dispatch, approval,
tag push and release creation, also under auto mode; the agent briefs'
prohibition. **Workflow changes S already requires:** remove the
tag-triggered full tier and the main-push site build; keep the manual
site-only dispatch.

**Where automation remains, and why:**

| Automated | Why |
| --- | --- |
| The certification run | Clean machines on two systems must all consume one build |
| Per-job records and G10 | A person reading ten job pages can miss a skipped lane or a missing field |
| Verifying and writing in one script | The values that were verified must be the values that are written |
| The site deployment | Pages deploys only from a workflow run under the current setting |
| The protected workflow around the script | It is the only pause that does not depend on a local prompt rule, and it puts the publication in one log on GitHub |

## 4. Amendments

**Under the recommended route: one, and only without a disposable
repository.**

**Amendment 3: D11 and S section 5 item 5, verifying the ruleset.**
- *Accepted:* six outcomes verified at setup and again whenever the ruleset
  changes, against the named configuration; the publisher compares the
  live ruleset before mutating refs, with a planted mismatch that stops
  (S:280-288, 332-336).
- *Guarantee:* the protection works and has not changed unnoticed.
- *Replacement:* the ruleset whole; the live comparison and its planted
  mismatch in the script; re-verification on every change. The six
  outcomes are shown on sacrificial names placed under the same rules for
  the test, with the release actor and no bypass, each refusal shown to
  come from the intended rule. The effective rules on `main` and `v*` are
  read from the API after the test names have been removed, and that
  final configuration is the recorded one.
- *Changed, not preserved:* the refusals are observed on test names, not
  on the real refs. The two permitted outcomes are observed on the real
  refs at each publication.
- *Residual risk:* a targeting error the API reading misses.
- *Saved:* the disposable repository, about 4 to 8 hours. A disposable
  repository, authorized later, makes this amendment unnecessary.

The rehearsal needs no amendment under the recommended route: S section 5
item 8 already permits recording "the exact ref, Pages and Release
mutations it would request" instead of performing them. What is then not
exercised before first use, under every route without a disposable
repository, is the real writes, including the site deployment from a
certified bundle.

**Only if the maintainer runs the script himself: two more.**

**Amendment 1: D9, the executor.**
- *Accepted:* one `workflow_dispatch` workflow performs the publication
  after approval (S:213-229). Its file must exist on the default branch;
  the run must execute the candidate's own publisher; the Pages policy
  must admit the run's ref (S:235-254). A release tag is valid when it
  "was created by the approved publication workflow" (S:313; also S:44-47,
  287 and A:154, 330-331, 361).
- *Kept:* the script's checks, writes and read-back are the same.
- *Changed:* the record is the script's log, not an Actions run. The
  release order differs from D9's in one place under both executors: the
  Release is created before the site is deployed, so that a failed
  deployment leaves a complete Release.
- *Lost:* GitHub as executor. The script checks that its own file equals
  the candidate's, but a modified script or a wrong local `gh` can defeat
  a check that runs on the same machine. Nothing independent stands
  behind it.
- *Saved:* about 5 to 10 hours and the bootstrap.

**Amendment 2: D10, the protected environment.**
- *Accepted:* the publication job waits in a protected environment for the
  maintainer; agent commands that approve, push a tag or create a release
  always ask, also under auto mode; briefs forbid publishing without
  confirmation; the rehearsal shows an agent stopped at the prompt, the
  maintainer's confirmation releasing the job, and the evidence failing
  with the rule removed (S:256-278, 337-341).
- *Kept:* the conscious act, as the typed confirmation; the prompt rules;
  the briefs; a local form of the three witnesses (the agent's call of the
  script stops at the prompt; confirmed, it proceeds in dry-run; with the
  rule removed it is not stopped).
- *Lost:* the pause on GitHub's side before any write.
- *Residual risk:* an agent session with the maintainer's token and a
  removed rule can run the script. The accepted design has the same
  exposure for a direct push (S:287-288) and one more barrier on the
  workflow path.
- *Saved:* about 3 to 5 hours and one environment.

## 5. The eight and the 25 terminal identity paths

- A names a count twice: "the eight approved paths" (line 175) and "an
  altered original value anywhere outside the eight paths" (line 185). Its
  text is draft revision 2 of 28 December, accepted verbatim on 29
  December.
- The register's LDG-3463 records the maintainer's widening of the review
  scope, the same day, "from eight to all 25 identity paths observed in the
  LDG-3462 diagnostic run". The rehearsal on the Cut 64 candidate observed
  the same 25. Their attribution is LDG-3463's work and is open.

**Proposed reconciliation.** The accepted LDG-3463 transition record is the
only authority for the path set. In A, both places name "the paths
approved in the accepted LDG-3463 transition record" instead of a count.
The same set, from the record and nowhere else, feeds the constructor's
refusals and G9's refusal witnesses. Whole-payload equality and the other
reference rules stay. The record keeps its own independent review and the
maintainer's acceptance (condition 6). The second check judged this
sufficient.

## 6. Side by side

| | Draft (A+B+C) | Recommended: reuse-first, script in a thin workflow | Script run by the maintainer |
| --- | --- | --- | --- |
| Source of the figures | `ws13_tooling_proposal.md` | `ws13_tooling_simplification.md`, size i | This document |
| Agent hours | 82 to 144 | 58 to 97 | 55 to 88 |
| Review hours | 34.5 to 62.5 | 26 to 44 | 23 to 38 |
| Attended hours, one-time | 8.25 to 16.5 | 7 to 13 | 6 to 10 |
| Total | 125 to 223 | 91 to 154 | 84 to 136 |
| New workflow files | 3 | 2 | 1 |
| Workflow lines owned (354 today) | 690 to 890 | 590 to 750 | about 540 to 700 |
| Script lines added | 500 to 850 | 250 to 430 | about 400 to 550 |
| One-time owner settings | Ruleset, publication environment, Pages policy, client rules, disposable repository | Ruleset, publication environment, client rules | Ruleset, client rules |
| Attended time per release | 30 minutes planned | 30 minutes planned | 45 to 60 minutes |
| Gates and certification evidence | All | All, identical | All, identical |
| Published bytes are certified bytes | Checked in a job | Checked in a job | Checked on the maintainer's machine and read back |
| Publication is one logged run on GitHub | Yes | Yes | No |
| Pause on GitHub's side before any write | Yes | Yes | No |
| Publisher must exist on `main` first | Yes | Yes | No |
| Real writes rehearsed before first use | Only with a disposable repository | No | No |
| Amendments | None | None; amendment 3 if no disposable repository | 1, 2 and 3 |
| Section 5 wording | Needed | Needed | Needed |
| Product freeze | Part A must land before it | The same | The same |

The second check found the totals and line counts consistent with their
sources and judged 55 to 88 agent hours plausible only toward the upper
end. The two right-hand columns therefore differ by less than their own
uncertainty. No itemized estimate stands behind the third column.

**Forecast.** The forecast of 29 December priced none of this, and I have
no basis for elapsed days yet: it depends on how many agents work on it
beside the product work and on the live GitHub settings. Part A is on the
freeze path under every route. Publication on January 11 to 12 is at risk
under every route and least under the two reduced ones. I will price it in
the forecast update when the route is chosen.

## 7. Recommendation, and where simplifying is a false economy

1. **Take the reuse-first form of parts A and B.** It carries the saving,
   about a third of the draft, and gives up nothing.
2. **Put all publication logic into one script and run it in a thin
   protected workflow.** The script is what a maintainer reads, runs with
   `--dry-run` and diagnoses with ordinary tools. The workflow around it
   is 40 lines and buys two accepted guarantees for about 8 to 15 hours.
   Running the script by hand instead is possible and I do not recommend
   it for v0.3.0: the saving is inside the estimate's noise, and it trades
   away the only publication safeguard that does not rest on local
   settings.
3. **Start part A first.** It changes `DESCRIPTION` and must be qualified
   before the freeze.

False economies, found while trying them:

- **Reducing the certificate to GitHub's job results** (revision 1). It
  drops most of D1 and D7; a matrix result does not name its legs.
- **Printing commands for the maintainer to type** (revision 1). The
  verified values and the written values are then no longer tied.
- **Rebuilding the site as recovery** (revision 1). It publishes bytes no
  certificate covers.
- **Manual publication to save effort** (revisions 1 and 2). See above.
- Also not to be cut: the single build; G3 with exact restore and the
  verifier; the terminal evidence chain with LDG-3463 accepted separately;
  the planted failures, each run once at the cut; the ruleset.

## 8. Not verified, and residual risks

- **GitHub behaviour,** from general knowledge of two models and no test:
  same-repository reuse of workflow definitions runs the caller's commit;
  artifacts of successful jobs are believed to survive "re-run failed
  jobs"; cross-run artifact download needs the run ID and read permission;
  rulesets and their API are available on the free plan, and effective
  rules include inherited rules and bypass actors; required reviewers work
  on a public repository.
- **Doubtful:** that the ordinary Pages upload action preserves the bytes
  of a bundle it did not build. The certified archive has to be
  transferred unchanged and checked in the deploying run. If that cannot
  be done, the site digest must be defined over the file tree, which would
  need its own amendment. This is the least certain technical item.
- **Not exercised before first use:** the real writes (all routes without
  a disposable repository).
- **If the site deployment's confirmation or read-back fails,** the state
  of the site is unknown until it is checked by hand; the Release is
  complete either way.
- **The live settings:** Pages policy, existing rulesets and bypasses,
  client prompt rules, token scopes.
- **The hours.** No itemized basis yet. The checker names G9 and G10 and
  the site handoff as the items most likely underestimated.

## 9. Decisions for the maintainer

1. The reuse-first form of parts A and B: yes or no.
2. Publication: the script in a thin protected workflow (recommended), or
   the script run by you (amendments 1 and 2).
3. Amendment 3, or a disposable repository authorized later.
4. The path wording of section 5.
5. Whether part A may go through the normal process now (brief,
   independent cut review, registration), ahead of B and C.
6. Whether you want a third independent check of this revision before you
   decide.

## 10. Account of the two checks

**Why revision 1 was judged unsound** (`ws13_minimum_alternative_check.md`):

| Finding | Resolution |
| --- | --- |
| It called losses "preserved": the script only printed commands, so verified inputs and executed writes were not tied; GitHub's pause was described as kept in intent | The script verifies and writes in one invocation; "kept", "changed" and "lost" are separate; the pause is stated as lost on the manual route |
| The certificate was too thin: GitHub's job results cannot carry D1's and D7's fields | Per-job records and a G10 script that validates them and reads the job list |
| Native rerun alone does not meet D8 | Eligibility recorded before the rerun; G10 binds both attempts |
| The terminal conditions were asserted, not shown: screening before push, retention through closeout, the two kinds of evidence | Stated in section 3 |
| The release order contradicted its own risk statement; the fallback rebuilt the site | Release before site; no rebuild |
| Reuse was underpriced in four places; 40 to 68 agent hours and a dated forecast had no basis | Sizes corrected in section 2; hours raised; the forecast left open |
| "Nothing is in dispute" about the 25 paths overstated it | Section 5 |
| Clauses not restated were read as dropped | Answered by the rule of section 1, not by restating S and A |

**Why revision 2 was still judged unsound** (verbatim below the table in
the same record file):

| Required correction | Resolution in revision 3 |
| --- | --- |
| Bind the publisher to the selected certificate and the complete terminal evidence; pre-write Pages checks; unchanged transfer in the deploying run; recovery tied to the interrupted publication | Section 3C, steps 1 and 3, and the resumption rule |
| Correct the amendment summaries; state the real approval, provenance, ordering and ruleset-proof changes; make the rehearsal controls executable | Section 4; the dry run enforces the inventory comparison and fails on a missing request or measurement |
| Give G10 native failure evidence, reasoned skip records and attempt binding; eligibility before rerun | Section 2, the G10 and retry rows and the paragraph below the table |
| Correct the comparison rows and the second quotation; reconcile the savings; substantiate or leave open the forecast | Sections 5 and 6; savings stated as 7 to 18 hours; forecast left open |

**What the checks changed in substance.** Revisions 1 and 2 recommended
manual publication. Each check showed another guarantee that had to be
rebuilt by hand, and the saving shrank from "about half" to less than the
estimate's uncertainty. Revision 3 therefore recommends against it.

**Remaining limitations.** No third check. No itemized estimate. No test
of any GitHub behaviour. The Pages transfer is unproven. Live settings
unread.
